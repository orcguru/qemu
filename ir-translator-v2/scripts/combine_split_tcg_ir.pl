#!/usr/bin/perl
# ---------------------------------------------------------------------------
# combine_split_tcg_ir.pl - build a mixed-policy .splits folder for bisecting
#                           TCG-IR mis-compilation.
#
# Two TCG IR dumps of the SAME guest program, produced by two QEMU cflags
# policies:
#   <default>.tir  "default" policy  -> fewer / larger translation blocks
#   <1s1b>.tir     one-shot 1-insn TB -> many / tiny translation blocks
#
# Take the first N functions (ordered from 0x0) from <default>.tir, then fill
# the remaining address range with functions from <1s1b>.tir. With ALL_EXTERNAL
# semantics this yields a .splits folder that can be fed to
# native_link_obj.pl / elf_add_maps exactly like split_tcg_ir.pl's output.
# Binary-searching N over PASS/FAIL isolates which block introduces the bug.
#
# Usage:
#   combine_split_tcg_ir.pl <default.tir> <1s1b.tir> <N> [out-dir] [dump-regs]
#   combine_split_tcg_ir.pl --count <default.tir> [<1s1b.tir>]
#
#   N          number of functions taken from <default.tir>, starting at 0x0.
#              0 = all functions come from <1s1b>.tir;
#              >= number of default functions = all from <default>.tir.
#   out-dir    default: <default.tir>.splits
#   dump-regs  default: 0 (same as `split_tcg_ir.pl <tir> 0 ALL_EXTERNAL`)
#   --count    print DEFAULT_FUNCS=<n> (and ONES1B_FUNCS=<n>) for the search
#              driver; does not create any output folder.
#
# ALL_EXTERNAL is always used (there is no qemu-legacy sample-file mode).
# A COMBINE_SUMMARY line is always printed so each trial's parameters and the
# resulting split layout can be recorded in the bisect history log.
# ---------------------------------------------------------------------------
use strict;
use warnings;
use File::Basename;
use Cwd qw(abs_path);

my $script_file = basename($0);
# Absolute so update_alignment.pl is found next to THIS script even when the
# combine splitter is invoked with a relative path from inside scratch/.
my $script_folder = dirname(abs_path($0)) . "/";

sub usage {
    print "Usage: $0 <default.tir> <1s1b.tir> <N> [out-dir] [dump-regs]\n";
    print "   or: $0 --count <default.tir> [<1s1b.tir>]\n";
}

# Same ELF identification as split_tcg_ir.pl: walk the dot-separated prefixes
# of the realpath and remember the last x86-64 ELF. In the test scratch dir the
# guest ELF sits next to <name>.tir, so this is what makes it discoverable.
sub check_elf {
    my ($tir) = @_;
    my $elf_file = "";
    my $last_elf = "";
    my $argv0_path = `realpath $tir`;
    chomp($argv0_path);
    my @fields = split(/\./, $argv0_path);
    foreach my $f (@fields) {
        if ($elf_file eq "") { $elf_file = $f; }
        else { $elf_file = $elf_file.".".$f; }
        if (-e $elf_file) {
            my $file_info = `file $elf_file`;
            if ($file_info =~ /x86\-64/ and
                ($file_info =~ /executable/ or $file_info =~ /shared object/)) {
                $last_elf = $elf_file;
            }
        }
    }
    # The dot-prefix walk works for a relative <name>.tir inside the case
    # scratch dir. With an ABSOLUTE path (used by --count) the case directory
    # itself is named <name>, so the first prefix is a directory, not the ELF.
    # Fall back to scanning the .tir's own directory for the staged guest ELF.
    if ($last_elf eq "") {
        my $dir = dirname($tir);
        opendir D, $dir or die "Cannot open $dir!\n";
        foreach my $e (sort readdir D) {
            my $cand = "$dir/$e";
            next if not -f $cand;
            my $file_info = `file $cand`;
            if ($file_info =~ /x86\-64/ and
                ($file_info =~ /executable/ or $file_info =~ /shared object/)) {
                $last_elf = $cand;
                last;
            }
        }
        closedir D;
    }
    die "ELF file not identified for $tir!\n" if $last_elf eq "";
    return $last_elf;
}

# Parse one TCG IR dump into the same structures split_tcg_ir.pl builds.
# Returns { xmms, funcs, names, last_offset, is_jit }.
sub parse_tir {
    my ($tir) = @_;

    # Check if TCG IR comes from JIT, then skip jump_table opt for now.
    my $is_jit_ir = 0;
    open IN, "< $tir" or die "Cannot open $tir for read!\n";
    while (<IN>) {
        my $line = $_;
        chomp($line);
        if ($line =~ /icount/) {
            if (not $line =~ /^\s*\$0x0:/) { $is_jit_ir = 1; }
            last;
        }
    }
    close IN;

    my @xmms = ();
    my @funcs = ();
    my @funcs_name = ();
    my $current_func = "";
    my $current_func_offset = "";
    my $current_func_offset_raw = "";
    # Why ignore the first half???
    # During TCG IR generation, the first run does not have any idea if
    # a particular instruction is jump destination, so we have to wait
    # until the second turn for BB translation.
    my $ignore_first_half = 2;
    if ($is_jit_ir) { $ignore_first_half = 0; }
    my $current_block_x86_offset = "";
    open IN, "< $tir" or die "Cannot open $tir for read!\n";
    while (<IN>) {
        my $line = $_;
        chomp($line);
        if ($line =~ /^\s*\$0x0:icount/) { $ignore_first_half = $ignore_first_half - 1; }
        if ((not $line =~ /^XMM/) and $ignore_first_half) { next; }
        if ($line =~ /Restarting code generation with smaller translation block/) { next; }
        if ($line =~ /^\s+\$(0x[0-9a-f]+):/) {
            # Track the LAST block offset seen (including "middle" offsets),
            # exactly like split_tcg_ir.pl does for END.hex.
            $current_block_x86_offset = $1;
            if ($current_func_offset eq "") {
                $current_func_offset = $current_block_x86_offset;
                $current_func_offset_raw = $current_func_offset;
                $current_func_offset_raw =~ s/^0x//;
            } else {
                # A middle-of-function block offset: not a new function start.
                next;
            }
        }
        if ($line =~ /^\s*exit_tb\s+/ or $line =~ /^\s*goto_ptr\s+/) { next; }
        if ($line =~ /call\s+lookup_tb_ptr,/) {
            $line = " call jmp_ind,\$0x1,\$0,env,rip";
        }
        if ($line =~ /^\s*ret\s+\$0x0$/) {
            $line = " ret rip";
        }
        if ($line =~ /^XMM/) {
            push @xmms, $line;
        } elsif ($line =~ /^$/) {
            if ($current_func ne "") {
                if (not $current_func =~ /^\s+\$(0x[0-9a-f]+):/) {
                    die "BUG1 in $tir:\n$current_func!\n";
                }
                $current_func =~ s/^\s+//;
                push @funcs, $current_func;
                push @funcs_name, $current_func_offset_raw;
                $current_func = "";
                $current_func_offset = "";
                $current_func_offset_raw = "";
            }
        } else {
            $current_func = $current_func.$line."\n";
        }
    }
    close IN;
    if ($current_func ne "") {
        if (not $current_func =~ /^\s+\$0x[0-9a-f]+:/) { die "BUG2 in $tir!\n"; }
        $current_func =~ s/^\s+//;
        push @funcs, $current_func;
        die "" if $current_func_offset_raw eq "";
        push @funcs_name, $current_func_offset_raw;
    }
    return {
        xmms        => \@xmms,
        funcs       => \@funcs,
        names       => \@funcs_name,
        last_offset => $current_block_x86_offset,
        is_jit      => $is_jit_ir,
    };
}

# Globals used by add_dump_stats (mirrors split_tcg_ir.pl's file-scoped state).
our $WITH_DUMP_REGISTERS = 0;
our $CURRENT_FUNC_GROUP_CNT = 0;
our %FUNC_GROUP_SIZE_STAT = ();

sub add_dump_stats
{
    my ($input) = @_;
    my $type;
    my $current_func_offset;
    my $icount;

    if ($input =~ /^EXTERNAL/) {
        if ($CURRENT_FUNC_GROUP_CNT > 0) {
            if (not exists $FUNC_GROUP_SIZE_STAT{$CURRENT_FUNC_GROUP_CNT}) {
                $FUNC_GROUP_SIZE_STAT{$CURRENT_FUNC_GROUP_CNT} = 0;
            }
            $FUNC_GROUP_SIZE_STAT{$CURRENT_FUNC_GROUP_CNT} =
                $FUNC_GROUP_SIZE_STAT{$CURRENT_FUNC_GROUP_CNT} + 1;
            $CURRENT_FUNC_GROUP_CNT = 0;
        }
    }
    $CURRENT_FUNC_GROUP_CNT = $CURRENT_FUNC_GROUP_CNT + 1;
    if ($input =~ /^(INTERNAL|EXTERNAL):\$0x([0-9a-f]+):icount:([0-9]+):/) {
        $type = $1;
        $current_func_offset = $2;
        $icount = $3;
    } else {
        die "add_dump_stats: malformed function header:\n$input";
    }
    my $icount_hex = sprintf("0x%x", $icount);
    my $add_for_stats = " x86_inst_cnt \$$icount_hex\n";
    if ($WITH_DUMP_REGISTERS) {
        $input =~ s/^$type:\$0x$current_func_offset:icount:$icount:\n/$type:\$0x$current_func_offset:\ncall dump_registers,\$0x0,\$0,env,\$0x$current_func_offset\n$add_for_stats/;
    } else {
        $input =~ s/^$type:\$0x$current_func_offset:icount:$icount:\n/$type:\$0x$current_func_offset:\n$add_for_stats/;
    }
    return $input;
}

# Emit the combined function list as a .splits folder (ALL_EXTERNAL always).
sub write_splits
{
    my ($outdir, $xmms, $funcs, $last_offset) = @_;

    my $split_func_cnt = 400;
    my $split_func_cnt_backup = $split_func_cnt;
    my $restore_count_down = 0;
    my $all_external = 1;
    my $current_func_group_cnt_mirror = 0;

    `rm -rf $outdir`;
    `mkdir -p $outdir`;

    my $idx = 0;
    my $file_idx = 0;
    my $cnt_in_current_ir = 0;
    open OUT, "> $outdir/$file_idx.tcg.ir"
        or die "Cannot open $outdir/$file_idx.tcg.ir for write!\n";
    $file_idx = $file_idx + 1;
    foreach my $x (@$xmms) { print OUT "$x\n"; }
    print OUT "\n";

    my @out_buffer = ();
    while ($idx < @$funcs) {
        if ($cnt_in_current_ir >= $split_func_cnt) {
            if ($split_func_cnt == 1) {
                if ($restore_count_down == 0) {
                    $split_func_cnt = $split_func_cnt_backup;
                } else {
                    $restore_count_down = $restore_count_down - 1;
                }
            }
            # ALL_EXTERNAL: every IR file starts with an EXTERNAL function.
            foreach my $in (@out_buffer) {
                print OUT &add_dump_stats("EXTERNAL:$in->{'OUT'}\n");
            }
            close OUT;
            @out_buffer = ();
            open OUT, "> $outdir/$file_idx.tcg.ir"
                or die "Cannot open $outdir/$file_idx.tcg.ir for write!\n";
            $file_idx = $file_idx + 1;
            foreach my $x (@$xmms) { print OUT "$x\n"; }
            print OUT "\n";
            $cnt_in_current_ir = 0;
        }
        my %buf_info = ();
        $buf_info{'OUT'} = $funcs->[$idx];
        push @out_buffer, \%buf_info;
        $cnt_in_current_ir = $cnt_in_current_ir + 1;
        $idx = $idx + 1;
        my $info_ptr = \%buf_info;
        # Keep functions containing push_ret_addr together with the next one.
        while ($all_external and $info_ptr->{'OUT'} =~ /\spush_ret_addr\s/
               and $idx < @$funcs) {
            my %buf_info2 = ();
            $buf_info2{'OUT'} = $funcs->[$idx];
            push @out_buffer, \%buf_info2;
            $cnt_in_current_ir = $cnt_in_current_ir + 1;
            $idx = $idx + 1;
            $info_ptr = \%buf_info2;
        }
    }
    if (@out_buffer) {
        foreach my $in (@out_buffer) {
            print OUT &add_dump_stats("EXTERNAL:$in->{'OUT'}\n");
        }
        close OUT;
    } else {
        close OUT;
        $file_idx = $file_idx - 1;
        `rm -f $outdir/$file_idx.tcg.ir`;
    }

    # Same post-processing as split_tcg_ir.pl (non-fatal if the helper is
    # absent, just like the original backtick invocation).
    `ls $outdir/*.ir | parallel $script_folder/update_alignment.pl`;

    open OUT, "> $outdir/END.hex"
        or die "Cannot open $outdir/END.hex for write!\n";
    print OUT "$last_offset\n";
    close OUT;

    my @ir_files = glob("$outdir/*.ir");
    return scalar(@ir_files);
}

# ---------------------------------------------------------------------------
# main
# ---------------------------------------------------------------------------
if (defined $ARGV[0] and $ARGV[0] eq '--count') {
    die "Usage: $0 --count <default.tir> [<1s1b.tir>]\n" if not defined $ARGV[1];
    check_elf($ARGV[1]);
    my $d = parse_tir($ARGV[1]);
    my $dn = scalar(@{$d->{funcs}});
    print "DEFAULT_FUNCS=$dn\n";
    if (defined $ARGV[2]) {
        check_elf($ARGV[2]);
        my $o = parse_tir($ARGV[2]);
        print "ONES1B_FUNCS=" . scalar(@{$o->{funcs}}) . "\n";
    }
    exit 0;
}

if ($#ARGV < 2) { usage(); exit 1; }
my ($default_tir, $ones1b_tir, $n_arg) = @ARGV[0..2];
my $outdir = defined $ARGV[3] ? $ARGV[3] : "$default_tir.splits";
$WITH_DUMP_REGISTERS = defined $ARGV[4] ? $ARGV[4] : 0;

if (not $n_arg =~ /^[0-9]+$/) { die "N must be a non-negative integer (got '$n_arg')\n"; }
check_elf($default_tir);
check_elf($ones1b_tir);
my $d = parse_tir($default_tir);
my $o = parse_tir($ones1b_tir);
my @dfuncs = @{$d->{funcs}};
my @dnames = @{$d->{names}};
my @ofuncs = @{$o->{funcs}};
my @onames = @{$o->{names}};
my $nd = scalar(@dfuncs);
my $no_total = scalar(@ofuncs);
die "No functions found in $default_tir\n" if $nd == 0;
die "No functions found in $ones1b_tir\n" if $no_total == 0;

my $n = $n_arg;
$n = $nd if $n > $nd;

# The default policy's functions partition the address range from 0x0.
# The boundary after the first N of them is the START offset of function N+1.
# 1s1b functions at or beyond that boundary fill the remaining IR blocks.
my $boundary = -1;
if ($n == 0) { $boundary = 0; }
elsif ($n < $nd) { $boundary = hex("0x".$dnames[$n]); }

my @funcs = ();
my @names = ();
for my $i (0 .. $n - 1) {
    push @funcs, $dfuncs[$i];
    push @names, $dnames[$i];
}
my $used_ones1b = 0;
if ($boundary >= 0) {
    for my $i (0 .. $#ofuncs) {
        next if hex("0x".$onames[$i]) < $boundary;
        push @funcs, $ofuncs[$i];
        push @names, $onames[$i];
        $used_ones1b++;
    }
}
die "Combined IR is empty (N=$n, boundary=$boundary)\n" if not @funcs;

# XMM header should be identical for both dumps (it is independent of cflags).
if (join("\n", @{$d->{xmms}}) ne join("\n", @{$o->{xmms}})) {
    print STDERR "WARNING: XMM headers differ between $default_tir and $ones1b_tir; using default's\n";
}
my @xmms = @{$d->{xmms}};

# END.hex comes from whichever source supplies the tail of the program.
my $last_offset = ($used_ones1b > 0) ? $o->{last_offset} : $d->{last_offset};
$last_offset = "0x0" if $last_offset eq "";

my $split_files = write_splits($outdir, \@xmms, \@funcs, $last_offset);

my $boundary_str = ($boundary < 0) ? "none" : sprintf("0x%x", $boundary);
print "COMBINE_SUMMARY default_tir=$default_tir ones1b_tir=$ones1b_tir N=$n " .
      "default_funcs=$nd ones1b_funcs=$no_total used_default=$n " .
      "used_ones1b=$used_ones1b boundary=$boundary_str " .
      "total_funcs=" . scalar(@funcs) . " split_files=$split_files " .
      "outdir=$outdir END.hex=$last_offset\n";
print "$default_tir func group size stat:\nsize count\n";
my @sorted_key = sort {$a <=> $b} keys %FUNC_GROUP_SIZE_STAT;
foreach my $k (@sorted_key) { print "$k $FUNC_GROUP_SIZE_STAT{$k}\n"; }
exit 0;

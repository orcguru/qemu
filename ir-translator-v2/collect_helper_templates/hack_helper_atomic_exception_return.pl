#!/usr/bin/perl
# FIXME: copyright
use strict;
use warnings;
use IO::Handle;
use File::Basename;
use IO::Select;
use Cwd 'abs_path';

# For all those helper_atomic_* helpers, add guard to check against
# exception status before execute those intended atomic operations
if ($#ARGV < 1) {
  print "Usage: ./script <antlr-in> <antlr-out>\n";
  exit 1;
}

my $file_size = -s $ARGV[0];
open FDIN, "< $ARGV[0]" or die "Cannot open $ARGV[0] for read!\n";
my $bytes;
my $br = read FDIN, $bytes, $file_size;
if ($br != $file_size) {
  die "Failed to read $ARGV[0]\n";
}
close FDIN;
my $str = unpack "a*", $bytes;
my @file_content = split(//, $str);

# Collect function definitions
my %funcs = ();
my %func_lookup = ();
my %func_lookup_map = ();
my %function_def_at_name_start = ();
$func_lookup{'MAP'} = \%func_lookup_map;
open FD, "< $ARGV[1]" or die "Cannot open $ARGV[1] for read!\n";
while (<FD>) {
  my $line = $_;
  chomp($line);
  if ($line =~ /^<FunctionDefinition/) {
    my @fields = split(/\$\$/, $line);
    my $nameStart;
    my $nameStop;
    my $bodyStart;
    my $bodyStop;
    my $fullStart;
    my $fullStop;
    if ($#fields == 6) {
      my @f1 = split(/:/, $fields[1]);
      my @f2 = split(/:/, $fields[2]);
      my @f3 = split(/:/, $fields[3]);
      my @f4 = split(/:/, $fields[4]);
      my @f5 = split(/:/, $fields[5]);
      my @f6 = split(/:/, $fields[6]);
      $nameStart = $f1[1];
      $nameStop = $f2[1];
      $bodyStart = $f3[1];
      $bodyStop = $f4[1];
      $fullStart = $f5[1];
      $fullStop = $f4[1];
    } elsif ($#fields == 5) {
      my @f1 = split(/:/, $fields[1]);
      my @f2 = split(/:/, $fields[2]);
      my @f3 = split(/:/, $fields[3]);
      my @f4 = split(/:/, $fields[4]);
      my @f5 = split(/:/, $fields[5]);
      $nameStart = $f1[1];
      $nameStop = $f2[1];
      $bodyStart = $f3[1];
      $bodyStop = $f4[1];
      $fullStart = $f1[1];
      $fullStop = $f4[1];
    } else {
      die "function definition info error!\n";
    }
    my %info = ();
    $info{'NAME_START'} = $nameStart;
    $info{'NAME_STOP'} = $nameStop;
    foreach my $i ($nameStart .. $nameStop) {
      $function_def_at_name_start{$i} = 1;
    }
    $info{'BODY_START'} = $bodyStart;
    $info{'BODY_STOP'} = $bodyStop;
    $info{'FULL_START'} = $fullStart;
    $info{'FULL_STOP'} = $fullStop;
    $info{'LOOKUP_START'} = $info{'BODY_START'};
    $info{'LOOKUP_STOP'} = $info{'BODY_STOP'};
    my $func_name = &GetText($nameStart, $nameStop);
    $func_name = &extract_func_name($func_name);
    $info{'NAME'} = $func_name;
    $info{'FUNC_FULL'} = &GetText($bodyStart, $bodyStop);
    my %calls = ();
    $info{'CALLS'} = \%calls;
    $funcs{$info{'NAME'}} = \%info;
    $func_lookup{'MAP'}->{$info{'LOOKUP_START'}} = \%info;
  }
}
close FD;
my @sorted_func_addr = sort {$a <=> $b} sort keys %{$func_lookup{'MAP'}};
$func_lookup{'SORTED_ADDR'} = \@sorted_func_addr;

# Collect call sites 
open FD, "< $ARGV[1]" or die "Cannot open $ARGV[1] for read!\n";
while (<FD>) {
  my $line = $_;
  chomp($line);
  if ($line =~ /^<FUNCTION_CALL[0-9]*>/) {
    my @fc_fields = split(/\$\$/, $line);
    my %info = ();
    my @f1 = split(/:/, $fc_fields[1]);
    my @f2 = split(/:/, $fc_fields[2]);
    my @f3 = split(/:/, $fc_fields[3]);
    my @f4 = split(/:/, $fc_fields[4]);
    $info{'TYPE'} = "CALL";
    $info{'NAME_START'} = $f1[1];
    if (exists $function_def_at_name_start{$info{'NAME_START'}}) {
      next;
    }
    my @comma_list = ();
    foreach my $i (5 .. $#fc_fields) {
      my @misc = split(/:/, $fc_fields[$i]);
      push @comma_list, $misc[1];
    }
    $info{'NAME_STOP'} = $f2[1];
    $info{'PAREN_START'} = $f3[1];
    $info{'PAREN_STOP'} = $f4[1];
    $info{'LOOKUP_START'} = $info{'PAREN_START'};
    $info{'LOOKUP_STOP'} = $info{'PAREN_STOP'};
    if (($info{'NAME_STOP'} + 1) < $info{'PAREN_START'}) {
      my $check_call = &GetText(($info{'NAME_STOP'} + 1), $info{'PAREN_START'});
      if (not $check_call =~ /^\s*\(/) {
        next;
      }
    }
    $info{'CALL_TARGET'} = &GetText($info{'NAME_START'}, $info{'NAME_STOP'});
    my ($func_idx, $ptr) = &lookup($info{'NAME_START'}, \%func_lookup);
    if ($func_idx != -1) {
      $info{'PARENT'} = $ptr->{'NAME'};
      $funcs{$ptr->{'NAME'}}->{'CALLS'}->{$info{'NAME_START'}} = \%info;
    }
  }
}
close FD;

# Loop through all helper_atomic_* helpers
my %target_body = ();
foreach my $f (keys %funcs) {
  if ($f =~ /^helper_atomic_cmpxchgo_/) {
    next;
  }
  if (not $f =~ /^helper_atomic_/) {
    next;
  }
  my @sorted_callsite_addr = sort {$a <=> $b} sort keys %{$funcs{$f}->{'CALLS'}};
  my $hack_target = $funcs{$f}->{'CALLS'}->{$sorted_callsite_addr[0]}->{'CALL_TARGET'};
  die "" if not exists $funcs{$hack_target};
  if (not $funcs{$hack_target}->{'FUNC_FULL'} =~ /do \{ clear_helper_retaddr\(\); \} while \(0\);/) {
    die "$hack_target";
  }
  my $new_body = "";
  if ($funcs{$hack_target}->{'FUNC_FULL'} =~ /atomic_mmu_lookup\(([^;]+)\);/) {
    my $call_args = $1;
    my @segments = split("atomic_mmu_lookup", $funcs{$hack_target}->{'FUNC_FULL'});
    if (@segments != 2) {
      die "";
    }
    $new_body = $segments[0]."atomic_mmu_lookup($call_args);\n";
    $new_body = $new_body."#ifdef STRESS_EXCEPTION\n";
    $new_body = $new_body."if (*trigger_exception_ptr || stress_exception) { do { clear_helper_retaddr(); } while (0); return 0; }\n";
    $new_body = $new_body."#else\n";
    $new_body = $new_body."if (*trigger_exception_ptr) { do { clear_helper_retaddr(); } while (0); return 0; }\n";
    $new_body = $new_body."#endif\n";
    @segments = split(/;/, $segments[1]);
    if (@segments < 2) {
      die "";
    }
    foreach my $i (1 .. $#segments) {
      if ($i == 1) {
        $new_body = $new_body.$segments[$i];
      } else {
        $new_body = $new_body.";".$segments[$i];
      }
    }
  } else {
    die "$hack_target";
  }
  my %info = ();
  $info{'CONTENT'} = $new_body;
  $info{'END'} = $funcs{$hack_target}->{'BODY_STOP'};
  $target_body{$funcs{$hack_target}->{'BODY_START'}} = \%info;
}

# Collect all
my $current_pos = 0;
my $full_text = "";
foreach my $pos (sort {$a <=> $b} keys %target_body) {
  die "" if ($current_pos >= ($pos - 1));
  my $txt = &GetText($current_pos, ($pos - 1));
  $full_text = $full_text.$txt;
  $full_text = $full_text.$target_body{$pos}->{'CONTENT'};
  $current_pos = $target_body{$pos}->{'END'} + 1;
}
my $total_size = -s $ARGV[0];
my $txt = &GetText($current_pos, ($total_size - 1));
$full_text = $full_text.$txt;
open OUT, "> $ARGV[0].update" or die "Cannot open $ARGV[0].update for write!\n";
print OUT $full_text;
close OUT;
`mv $ARGV[0].update $ARGV[0]`;

sub GetText
{
  my ($posStart, $posEnd) = @_;
  my @sub_array = @file_content[$posStart..$posEnd];
  my $ret = join("", @sub_array);
  return $ret;
}

sub lookup
{
  my ($loc, $lookup_info) = @_;
  # An empty lookup table (e.g. %env_lookup when the only <ENV> token sits in
  # the function declarator, outside every function body) must fail fast.
  # Otherwise $high_idx becomes -1 and the binary search below dereferences
  # SORTED_ADDR->[-1] -> MAP->{undef} -> undefined LOOKUP_START/STOP, which
  # emits a burst of "uninitialized value" warnings for every caller.  All
  # callers already treat -1 as "not found", so an early -1 is behaviour-safe.
  return -1 if not exists $lookup_info->{'SORTED_ADDR'}
              or @{$lookup_info->{'SORTED_ADDR'}} == 0;
  my $low_idx = 0;
  my $high_idx = $#{$lookup_info->{'SORTED_ADDR'}};
  if ($lookup_info->{'MAP'}->{$lookup_info->{'SORTED_ADDR'}->[$high_idx]}->{'LOOKUP_START'} <= $loc and $lookup_info->{'MAP'}->{$lookup_info->{'SORTED_ADDR'}->[$high_idx]}->{'LOOKUP_STOP'} > $loc) {
    return ($high_idx, $lookup_info->{'MAP'}->{$lookup_info->{'SORTED_ADDR'}->[$high_idx]});
  }
  while (($high_idx - $low_idx) > 1) {
    if (!($lookup_info->{'MAP'}->{$lookup_info->{'SORTED_ADDR'}->[$low_idx]}->{'LOOKUP_START'} < $loc and $lookup_info->{'MAP'}->{$lookup_info->{'SORTED_ADDR'}->[$high_idx]}->{'LOOKUP_START'} > $loc)) {
      return -1;
    }
    my $middle_idx = int(($high_idx + $low_idx)/2);
    if ($lookup_info->{'MAP'}->{$lookup_info->{'SORTED_ADDR'}->[$middle_idx]}->{'LOOKUP_START'} < $loc) {
      $low_idx = $middle_idx;
    } else {
      $high_idx = $middle_idx;
    }
  }
  if ($lookup_info->{'MAP'}->{$lookup_info->{'SORTED_ADDR'}->[$low_idx]}->{'LOOKUP_START'} < $loc and $lookup_info->{'MAP'}->{$lookup_info->{'SORTED_ADDR'}->[$low_idx]}->{'LOOKUP_STOP'} > $loc) {
    return ($low_idx, $lookup_info->{'MAP'}->{$lookup_info->{'SORTED_ADDR'}->[$low_idx]});
  } elsif ($lookup_info->{'MAP'}->{$lookup_info->{'SORTED_ADDR'}->[$high_idx]}->{'LOOKUP_START'} < $loc and $lookup_info->{'MAP'}->{$lookup_info->{'SORTED_ADDR'}->[$high_idx]}->{'LOOKUP_STOP'} > $loc) {
    return ($high_idx, $lookup_info->{'MAP'}->{$lookup_info->{'SORTED_ADDR'}->[$high_idx]});
  }
  return -1;
}

sub extract_func_name
{
  my ($input) = @_;
  $input =~ s/^\*+//;
  $input =~ s/^\s+//;
  $input =~ s/^\n+//;
  if ($input =~ /^__attribute__/) {
    my @chars = split(//, $input);
    my $paren_cnt = 0;
    my $start_idx = -1;
    foreach my $idx (0 .. $#chars) {
      my $c = $chars[$idx];
      if ($c eq "(") {
        $paren_cnt = $paren_cnt + 1;
      } elsif ($c eq ")") {
        $paren_cnt = $paren_cnt - 1;
        if ($paren_cnt == 0) {
          $start_idx = $idx + 1;
          last;
        }
      }
    }
    if ($start_idx == -1) {
      die "BUG!\n";
    }
    $input = "";
    foreach my $idx ($start_idx .. $#chars) {
      $input = $input.$chars[$idx];
    }
    $input =~ s/^\s*//;
    $input =~ s/^\n*//;
  }
  $input =~ s/^\(//;
  if ($input =~ /^([a-zA-Z0-9_]+)(\s|\(|\))/) {
    $input = $1;
  } else {
    die "Format error:$input\n";
  }
  return $input;
}

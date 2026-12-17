#!/usr/bin/perl
use strict;
use warnings;
use Math::BigInt;

if ($#ARGV < 0) {
  print "Usage: ./script <*.tcg.ir>\n";
  exit 1;
}

my %opcoc = (
    "abs_vec" => 1,
    "add_i32" => 1,
    "add_i64" => 1,
    "add_vec" => 1,
    "andc_i32" => 1,
    "andc_i64" => 1,
    "andc_vec" => 1,
    "and_i32" => 1,
    "and_i64" => 1,
    "and_vec" => 1,
    "bitsel_vec" => 1,
    "bswap16_i32" => 1,
    "bswap16_i64" => 1,
    "bswap32_i32" => 1,
    "bswap32_i64" => 1,
    "bswap64_i64" => 1,
    "clz_i32" => 1,
    "clz_i64" => 1,
    "cmpsel_vec" => 1,
    "cmp_vec" => 1,
    "ctpop_i32" => 1,
    "ctpop_i64" => 1,
    "ctz_i32" => 1,
    "ctz_i64" => 1,
    "deposit_i32" => 1,
    "deposit_i64" => 1,
    "divs2_i32" => 2,
    "divs2_i64" => 2,
    "divs_i32" => 1,
    "divs_i64" => 1,
    "divu2_i32" => 2,
    "divu2_i64" => 2,
    "divu_i32" => 1,
    "divu_i64" => 1,
    "dupm_vec" => 1,
    "dup_vec" => 1,
    "eqv_i32" => 1,
    "eqv_i64" => 1,
    "eqv_vec" => 1,
    "ext_i32_i64" => 1,
    "extract2_i32" => 1,
    "extract2_i64" => 1,
    "extract_i32" => 1,
    "extract_i64" => 1,
    "extrh_i64_i32" => 1,
    "extrl_i64_i32" => 1,
    "extu_i32_i64" => 1,
    "ld16s_i32" => 1,
    "ld16s_i64" => 1,
    "ld16u_i32" => 1,
    "ld16u_i64" => 1,
    "ld32s_i64" => 1,
    "ld32u_i64" => 1,
    "ld8s_i32" => 1,
    "ld8s_i64" => 1,
    "ld8u_i32" => 1,
    "ld8u_i64" => 1,
    "ld_i32" => 1,
    "ld_i64" => 1,
    "ld_vec" => 1,
    "movcond_i32" => 1,
    "movcond_i64" => 1,
    "movcond_vec" => 1,
    "mov_i32" => 1,
    "mov_i64" => 1,
    "mov_vec" => 1,
    "mul_i32" => 1,
    "mul_i64" => 1,
    "muls2_i32" => 2,
    "muls2_i64" => 2,
    "mulsh_i32" => 1,
    "mulsh_i64" => 1,
    "mulu2_i32" => 2,
    "mulu2_i64" => 2,
    "muluh_i32" => 1,
    "muluh_i64" => 1,
    "mul_vec" => 1,
    "nand_i32" => 1,
    "nand_i64" => 1,
    "nand_vec" => 1,
    "neg_i32" => 1,
    "neg_i64" => 1,
    "negsetcond_i32" => 1,
    "negsetcond_i64" => 1,
    "neg_vec" => 1,
    "nor_i32" => 1,
    "nor_i64" => 1,
    "nor_vec" => 1,
    "not_i32" => 1,
    "not_i64" => 1,
    "not_vec" => 1,
    "orc_i32" => 1,
    "orc_i64" => 1,
    "orc_vec" => 1,
    "or_i32" => 1,
    "or_i64" => 1,
    "or_vec" => 1,
    "qemu_ld2_i128" => 2,
    "qemu_ld_i32" => 1,
    "qemu_ld_i64" => 1,
    "rems_i32" => 1,
    "rems_i64" => 1,
    "remu_i32" => 1,
    "remu_i64" => 1,
    "rotl_i32" => 1,
    "rotl_i64" => 1,
    "rotli_vec" => 1,
    "rotls_vec" => 1,
    "rotlv_vec" => 1,
    "rotr_i32" => 1,
    "rotr_i64" => 1,
    "rotrv_vec" => 1,
    "sar_i32" => 1,
    "sar_i64" => 1,
    "sari_vec" => 1,
    "sars_vec" => 1,
    "sarv_vec" => 1,
    "setcond_i32" => 1,
    "setcond_i64" => 1,
    "sextract_i32" => 1,
    "sextract_i64" => 1,
    "shl_i32" => 1,
    "shl_i64" => 1,
    "shli_vec" => 1,
    "shls_vec" => 1,
    "shlv_vec" => 1,
    "shr_i32" => 1,
    "shr_i64" => 1,
    "shri_vec" => 1,
    "shrs_vec" => 1,
    "shrv_vec" => 1,
    "smax_vec" => 1,
    "smin_vec" => 1,
    "ssadd_vec" => 1,
    "sssub_vec" => 1,
    "sub_i32" => 1,
    "sub_i64" => 1,
    "sub_vec" => 1,
    "umax_vec" => 1,
    "umin_vec" => 1,
    "usadd_vec" => 1,
    "ussub_vec" => 1,
    "xor_i32" => 1,
    "xor_i64" => 1,
    "xor_vec" => 1,
);

my %opcmem_addr_nzidx = (
    "ld16s_i32" => 1,
    "ld16s_i64" => 1,
    "ld16u_i32" => 1,
    "ld16u_i64" => 1,
    "ld32s_i64" => 1,
    "ld32u_i64" => 1,
    "ld8s_i32" => 1,
    "ld8s_i64" => 1,
    "ld8u_i32" => 1,
    "ld8u_i64" => 1,
    "ld_i32" => 1,
    "ld_i64" => 1,
    "ld_vec" => 1,
    "qemu_ld2_i128" => 2,
    "qemu_ld_i32" => 1,
    "qemu_ld_i64" => 1,
    "qemu_st2_i128" => 2,
    "qemu_st_i32" => 1,
    "qemu_st_i64" => 1,
    "st16_i32" => 1,
    "st16_i64" => 1,
    "st32_i64" => 1,
    "st8_i32" => 1,
    "st8_i64" => 1,
    "st_i32" => 1,
    "st_i64" => 1,
    "st_vec" => 1,
);

my $update_off = 0;
my %alignments = ();
&install_default_alignment();
open IN, "< $ARGV[0]" or die "Cannot open $ARGV[0] for read!\n";
open OUT, "> $ARGV[0].align" or die "Cannot open $ARGV[0].align for write!\n";
while (<IN>) {
  my $line = $_;
  chomp($line);
  if ($line =~ /^$/) {
    $update_off = 0;
    %alignments = ();
    &install_default_alignment();
    print OUT "$line\n";
    next;
  }
  if ($line =~ /jmp/ or $line =~ /set_label/ or $line =~ /brcond/ or $line =~ /\sbr\s/) {
    $update_off = 1;
    %alignments = ();
    &install_default_alignment();
  }
  if ($update_off) {
    print OUT "$line\n";
    next;
  }
  if ($line =~ /(INTERNAL|EXTERNAL):\$(0x[0-9a-f]+):/) {
    my $rip = $2;
    $alignments{'rip'} = hex($rip) % 8;
  }
  if ($line =~ /^XMM/) {
    print OUT "$line\n";
    next;
  }
  my $info = $line;
  $info =~ s/^\s+//;
  my @fields = split(/\s+/, $info);
  if (@fields != 2) {
    print OUT "$line\n";
    next;
  }
  my $opcode = $fields[0];
  my @ops = split(/,/, $fields[1]);
  if ($line =~ /\+un\+/) {
    if (not exists $opcmem_addr_nzidx{$opcode}) {
      die "opcmem_addr_nzidx $opcode not defined!\n";
    }
    if (exists $alignments{$ops[$opcmem_addr_nzidx{$opcode}]}) {
      my $new_alignment = &val_to_align($alignments{$ops[$opcmem_addr_nzidx{$opcode}]});
      $line =~ s/\+un\+/\+$new_alignment\+/;
    }
  }
  if ($opcode eq "discard") {
    foreach my $op (@ops) {
      &cleanup_alignment($op);
    }
  } elsif ($opcode eq "add_i64") {
    my $op1_mod = &get_mod8($ops[1]);
    my $op2_mod = &get_mod8($ops[2]);
    if ($op1_mod == -1 or $op2_mod == -1) {
      &cleanup_alignment($ops[0]);
    } else {
      &update_alignment($ops[0], (($op1_mod + $op2_mod) % 8));
    }
  } elsif ($opcode eq "sub_i64") {
    my $op1_mod = &get_mod8($ops[1]);
    my $op2_mod = &get_mod8($ops[2]);
    if ($op1_mod == -1 or $op2_mod == -1) {
      &cleanup_alignment($ops[0]);
    } else {
      if ($op1_mod >= $op2_mod) {
        &update_alignment($ops[0], (($op1_mod - $op2_mod) % 8));
      } else {
        &update_alignment($ops[0], (($op2_mod - $op1_mod) % 8));
      }
    }
  } elsif ($opcode eq "mov_i64") {
    my $op1_mod = &get_mod8($ops[1]);
    if ($op1_mod == -1) {
      &cleanup_alignment($ops[0]);
    } else {
      &update_alignment($ops[0], $op1_mod);
    }
  } elsif (exists $opcoc{$opcode}) {
    foreach my $idx (0 .. ($opcoc{$opcode} - 1)) {
      my $op = $ops[$idx];
      &cleanup_alignment($op);
    }
  } elsif ($opcode eq "call") {
    if ($ops[2] eq "\$1") {
      my $op = $ops[3];
      &cleanup_alignment($op);
    }
  }
  print OUT "$line\n";
}
close IN;
close OUT;
`mv $ARGV[0].align $ARGV[0]`;

sub get_mod8
{
  my ($op) = @_;
  if ($op =~ /\$(0x[0-9a-f]+)/) {
    my $val = $1;
    if ($val =~ /0xffffffff/) {
      return Math::BigInt->new($val) % 8;
    } else {
      my @chars = split(//, $val);
      if (@chars > 10) {
        return Math::BigInt->new($val) % 8;
      } else {
        return hex($val) % 8;
      }
    }
  }
  if (exists $alignments{$op}) {
    return $alignments{$op};
  }
  return -1;
}

sub val_to_align
{
  my ($val) = @_;
  $val = $val % 8;
  if ($val == 0) {
    return "al8";
  } elsif ($val == 2 || $val == 6) {
    return "al2";
  } elsif ($val == 4) {
    return "al4";
  } else {
    return "unal";
  }
}

sub cleanup_alignment
{
  my ($op) = @_;
  if ($op eq "rsp") {
    return;
  }
  if (exists $alignments{$op}) {
    delete $alignments{$op};
  }
}

sub update_alignment
{
  my ($op, $align) = @_;
  if ($op eq "rsp") {
    return;
  }
  $alignments{$op} = $align;
}

sub install_default_alignment
{
  $alignments{'rsp'} = 8;
  $alignments{'es_base'} = 8;
  $alignments{'cs_base'} = 8;
  $alignments{'ss_base'} = 8;
  $alignments{'ds_base'} = 8;
  $alignments{'fs_base'} = 8;
  $alignments{'gs_base'} = 8;
}

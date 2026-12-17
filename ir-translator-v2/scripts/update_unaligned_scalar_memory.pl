#!/usr/bin/perl
use strict;
use warnings;
use Math::BigInt;

# Spacemit(R) X60 cannot handle this kind of alignment: vse64.v v30,(a4)
# Hack to mark all scalar memory operations not involving vector as
# aligned to memory size
if ($#ARGV < 0) {
  print "Usage: ./script <*.tcg.ir>\n";
  exit 1;
}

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
my %invalid_operands = ();
open IN, "< $ARGV[0]" or die "Cannot open $ARGV[0] for read!\n";
open OUT, "> $ARGV[0].align" or die "Cannot open $ARGV[0].align for write!\n";
while (<IN>) {
  my $line = $_;
  chomp($line);
  if ($line =~ /^$/) {
    $update_off = 0;
    %invalid_operands = ();
    print OUT "$line\n";
    next;
  }
  if ($line =~ /jmp/ or $line =~ /set_label/ or $line =~ /brcond/ or $line =~ /\sbr\s/) {
    $update_off = 1;
    %invalid_operands = ();
  }
  if ($update_off) {
    print OUT "$line\n";
    next;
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
  my $invalid = 0;
  foreach my $op (@ops) {
    if (exists $invalid_operands{$op}) {
      $invalid = 1;
      last;
    }
  }
  if ($invalid) {
    if (exists $opcmem_addr_nzidx{$opcode}) {
      foreach my $idx (0 .. ($opcmem_addr_nzidx{$opcode} - 1)) {
        if ($ops[$idx] =~ /^(loc|tmp)/) {
          $invalid_operands{$ops[$idx]} = 1;
        }
      }
    } else {
      foreach my $op (@ops) {
        if ($op =~ /^(loc|tmp)/) {
          $invalid_operands{$op} = 1;
        }
      }
    }
  }
  if (exists $opcmem_addr_nzidx{$opcode}) {
    my $hit_env = 0;
    foreach my $op (@ops) {
      if ($op eq "env") {
        $hit_env = 1;
        last;
      }
    }
    if ($hit_env) {
      foreach my $op (@ops) {
        if ($op =~ /^(loc|tmp)/) {
          $invalid_operands{$op} = 1;
        }
      }
    }
  }
  if ($line =~ /\+un\+/) {
    $invalid = 0;
    foreach my $op (@ops) {
      if (exists $invalid_operands{$op}) {
        $invalid = 1;
        last;
      }
    }
    if ($invalid == 0) {
      $line =~ s/\+un\+/\+al\+/;
    }
  }
  print OUT "$line\n";
}
close IN;
close OUT;
`mv $ARGV[0].align $ARGV[0]`;

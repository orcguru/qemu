#!/usr/bin/perl
use strict;
use warnings;

if ($#ARGV < 0) {
  print "Usage: ./script <accel_tcg_user-exec.c.o.E>\n";
  exit 1;
}

open IN, "< $ARGV[0]" or die "Cannot open $ARGV[0] for read!\n";
open OUT, "> $ARGV[0].updated" or die "Cannot open $ARGV[0].update for write!\n";
while (<IN>) {
  my $line = $_;
  chomp($line);
  if ($line =~ /^__thread uintptr_t helper_retaddr;/) {
    $line = "extern __thread uintptr_t helper_retaddr;";
  }
  print OUT "$line\n";
}
close IN;
close OUT;
`mv $ARGV[0].updated $ARGV[0]`;

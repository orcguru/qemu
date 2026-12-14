#!/usr/bin/perl
# FIXME: copyright
use strict;
use warnings;
use IO::Handle;
use File::Basename;
use IO::Select;
use Cwd 'abs_path';

# Some dirty hacks this script applies:
# 1. All invocations of atomic_trace_rmw_post() has been removed

if ($#ARGV < 2) {
  print "Usage: ./script <tcg_ast.h> <antlr-in> <antlr-out>\n";
  exit 1;
}

my %template_helpers = ();
my %noinline_helpers = ();
my %nosplit_helpers = ();
open IN, "< $ARGV[0]" or die "Cannot open $ARGV[0] for read!\n";
my $template_enable = 0;
my $noinline_enable = 0;
my $nosplit_enable = 0;
while (<IN>) {
  my $line = $_;
  chomp($line);
  if ($line =~ /ABOVE_HELPER_ENABLED_TEMPLATE/) {
    $template_enable = 1;
    next;
  } elsif ($line =~ /NOINLINE_BEGIN/) {
    $noinline_enable = 1;
    next;
  } elsif ($line =~ /NOINLINE_END/) {
    $noinline_enable = 0;
    next;
  } elsif ($line =~ /NOSPLIT_BEGIN/) {
    $nosplit_enable = 1;
    next;
  } elsif ($line =~ /NOSPLIT_END/) {
    $nosplit_enable = 0;
    next;
  } elsif ($line =~ /HELPER_MAX/) {
    last;
  }
  if ($template_enable and $line =~ /X\((\w+)\)/) {
    $template_helpers{$1} = 1;
  }
  if ($noinline_enable and $line =~ /X\((\w+)\)/) {
    $noinline_helpers{$1} = 1;
  }
  if ($nosplit_enable and $line =~ /X\((\w+)\)/) {
    $nosplit_helpers{$1} = 1;
  }
}
close IN;

my $arch_info = `uname -m`;
chomp($arch_info);
# Optional override so the generated template can be inspected on a host that
# is not the target arch, e.g. EXTRACT_HELPER_ARCH=aarch64 ./extract_helper.pl ...
$arch_info = $ENV{'EXTRACT_HELPER_ARCH'}
    if defined $ENV{'EXTRACT_HELPER_ARCH'} and $ENV{'EXTRACT_HELPER_ARCH'} ne "";

# __builtin_extract_return_addr(__builtin_return_address(0)) is used by the
# atomic helpers to obtain the return address that is handed down to
# cpu_atomic_*_mmu().  On aarch64/riscv64 the link register (x30 / ra) has to
# be materialised with a branch to a local label before the helper reads it;
# otherwise the builtin observes the caller's return address.  This snippet is
# emitted as the first statement of HELPER_NAME only when the helper reaches
# one of those builtins (see func_reads_return_address() below).
my $retaddr_asm = "";
if ($arch_info =~ /^(aarch64|arm64)$/) {
  $retaddr_asm = "asm volatile(\n        \"bl 1f\\n\"\n        \"1:\\n\");\n";
} elsif ($arch_info =~ /^riscv64/) {
  $retaddr_asm = "asm volatile(\n        \"jal ra, 1f\\n\"\n        \"1:\\n\");\n";
}
my %VecCodeToCType = (
  "VecQ" => "v2ulong",
  "VecL" => "v4uint",
  "VecW" => "v8ushort",
  "VecB" => "v16uchar",
  "VecQ_YMM" => "v4ulong",
  "VecL_YMM" => "v8uint",
  "VecW_YMM" => "v16ushort",
  "VecB_YMM" => "v32uchar",
);
my %VecSymbolToCType = (
  "_q_ZMMReg" => "v2ulong",
  "_l_ZMMReg" => "v4uint",
  "_w_ZMMReg" => "v8ushort",
  "_b_ZMMReg" => "v16uchar",
  "_q_ZMMReg_YMM" => "v4ulong",
  "_l_ZMMReg_YMM" => "v8uint",
  "_w_ZMMReg_YMM" => "v16ushort",
  "_b_ZMMReg_YMM" => "v32uchar",
);
my %DefaultVectorCType = (
  "" => "v2ulong",
  "_YMM" => "v4ulong",
);
my @qemuaot_gp_params = ("rax", "rcx", "rdx", "rbx", "rsp", "rbp", "rsi", "rdi", "r8", "r9", "r10", "r11", "r12", "r13", "r14", "r15", "qemuaot_src1", "qemuaot_dst", "qemuaot_op", "rip");
my %qemuaot_gp_params_map = (
  "rax" => "unsigned long",
  "rcx" => "unsigned long",
  "rdx" => "unsigned long",
  "rbx" => "unsigned long",
  "rsp" => "unsigned long",
  "rbp" => "unsigned long",
  "rsi" => "unsigned long",
  "rdi" => "unsigned long",
  "r8" => "unsigned long",
  "r9" => "unsigned long",
  "r10" => "unsigned long",
  "r11" => "unsigned long",
  "r12" => "unsigned long",
  "r13" => "unsigned long",
  "r14" => "unsigned long",
  "r15" => "unsigned long",
  "qemuaot_src1" => "unsigned long",
  "qemuaot_dst" => "unsigned long",
  "qemuaot_op" => "unsigned int",
  "rip" => "unsigned long",
  "cpu_param" => "CPUState *",
  "env->sse_status" => "float_status"
);
my $qemuaot_vec_invoke = "XMM_PARAM_LIST";
my $qemuaot_vec_declare = "XMM_PARAM_DECLARE_COMMON";
my %env_reg_idx_map = (
  "R_EAX" => "rax",
  "R_ECX" => "rcx",
  "R_EDX" => "rdx",
  "R_EBX" => "rbx",
  "R_ESP" => "rsp",
  "R_EBP" => "rbp",
  "R_ESI" => "rsi",
  "R_EDI" => "rdi",
  "R_R8" => "r8",
  "R_R9" => "r9",
  "R_R10" => "r10",
  "R_R11" => "r11",
  "R_R12" => "r12",
  "R_R13" => "r13",
  "R_R14" => "r14",
  "R_R15" => "r15"
);
my %env_xmmregs_idx_map = (
  "0" => "xmm0",
  "1" => "xmm1",
  "2" => "xmm2",
  "3" => "xmm3",
  "4" => "xmm4",
  "5" => "xmm5",
  "6" => "xmm6",
  "7" => "xmm7",
  "8" => "xmm8",
  "9" => "xmm9",
  "10" => "xmm10",
  "11" => "xmm11",
  "12" => "xmm12",
  "13" => "xmm13",
  "14" => "xmm14",
  "15" => "xmm15"
);

my $path = "$ARGV[1].helper_templates";
my $file_size = -s $ARGV[1];
open FDIN, "< $ARGV[1]" or die "Cannot open $ARGV[1] for read!\n";
my $bytes;
my $br = read FDIN, $bytes, $file_size;
if ($br != $file_size) {
  die "Failed to read $ARGV[1]\n";
}
close FDIN;
my $str = unpack "a*", $bytes;
my @file_content = split(//, $str);
`rm -rf $path`;
`mkdir -p $path`;

# Regarding inband and outband mode:
# Inband mode is the simpler way to inline function: when the helper function
# does not call into QEMU runtime, and it does not modify any of register context,
# typically it returns a value as output, for example cc_compute_all/_c.
#
# Outband mode address above two factors, and it has to use tail call to help
# update register context
#

# Collect function definitions
my %funcs = ();
my %func_lookup = ();
my %func_lookup_map = ();
my %function_def_at_name_start = ();
$func_lookup{'MAP'} = \%func_lookup_map;
my $global_func_idx = 0;
open FD, "< $ARGV[2]" or die "Cannot open $ARGV[2] for read!\n";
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
    my $func_return_type = &GetText($fullStart, ($nameStart-1));
    chomp($func_return_type);
    $func_return_type =~ s/static\s+//g;
    $func_return_type =~ s/__inline\s+//g;
    $func_return_type =~ s/__extension__\s+//g;
    $func_return_type =~ s/extern\s+//g;
    $func_return_type =~ s/inline\s+//g;
    # FIXME: tail attribute
    $func_return_type = &remove_attribute($func_return_type);
    my $func_name = &GetText($nameStart, $nameStop);
    $func_name = &extract_func_name($func_name);
    $info{'NAME'} = $func_name;
    $info{'YMM_FLAG'} = "";
    if ($func_name =~ /_ymm$/) {
      $info{'YMM_FLAG'} = "_YMM";
    }
    $info{'HELPER_INTERFACE'} = 0;
    $info{'RETURN_TYPE'} = $func_return_type;
    if (exists $template_helpers{$info{'NAME'}}) {
      $info{'HELPER_INTERFACE'} = 1;
    }
    $info{'FUNC_FULL'} = &GetText($bodyStart, $bodyStop);
    $info{'FUNC_IDX'} = $global_func_idx;
    $global_func_idx = $global_func_idx + 1;
    my %calls = ();
    $info{'CALLS'} = \%calls;
    my %vec_assign = ();
    $info{'VEC_ASSIGN'} = \%vec_assign;
    my %returns = ();
    $info{'RETURNS'} = \%returns;
    my %backup_info = ();
    $info{'ENVVAR_AND_VECTORS'} = \%backup_info;
    if (exists $funcs{$info{'NAME'}}) {
      #print "Duplicated function definition $info{'NAME'}!\n";
      $info{'NAME'} = $info{'NAME'}."__DUPLICATED";
    }
    $info{'DO_EXPAND'} = 0;
    $funcs{$info{'NAME'}} = \%info;
    $func_lookup{'MAP'}->{$info{'LOOKUP_START'}} = \%info;
  }
}
close FD;
my @sorted_func_addr = sort {$a <=> $b} sort keys %{$func_lookup{'MAP'}};
$func_lookup{'SORTED_ADDR'} = \@sorted_func_addr;

# Collect background info (-function)
my $current_pos = 0;
my $blank_info = "";
foreach my $a (@{$func_lookup{'SORTED_ADDR'}}) {
  my $txt = &GetText($current_pos, ($func_lookup{'MAP'}->{$a}->{'FULL_START'} - 1));
  $blank_info = $blank_info."\n".$txt;
  $current_pos = $func_lookup{'MAP'}->{$a}->{'FULL_STOP'} + 1;
}
my $total_size = -s $ARGV[1];
my $txt = &GetText($current_pos, ($total_size - 1));
$blank_info = $blank_info."\n".$txt;

# Collect call sites 
my %callsite_lookup = ();
my %callsite_lookup_map = ();
$callsite_lookup{'MAP'} = \%callsite_lookup_map;
my $prev_generic_func = "";
open FD, "< $ARGV[2]" or die "Cannot open $ARGV[2] for read!\n";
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
    my $check_call = &GetText(($info{'NAME_STOP'} + 1), $info{'PAREN_START'});
    if (not $check_call =~ /^\s*\(/) {
      next;
    }
    $info{'CALL_TARGET'} = &GetText($info{'NAME_START'}, $info{'NAME_STOP'});
    if ($info{'CALL_TARGET'} =~ /^_Generic/) {
        my $generic_call = &GetText($info{'PAREN_START'}, $info{'PAREN_STOP'});
        if ($generic_call =~ /:/) {
          $generic_call =~ s/^\(//;
          $generic_call =~ s/\)$//;
          my @fields = split(/,/, $generic_call);
          my $generic_var = $fields[0];
          $generic_var =~ s/^\s+//;
          $generic_var =~ s/\s+$//;
          $generic_var =~ s/^\(//;
          $generic_var =~ s/\)$//;
          my $got_addr = 0;
          if ($generic_var =~ /^\&/) {
            $generic_var =~ s/^\&//;
            $got_addr = 1;
          }
          my $generic_var_type = "";
          my ($func_idx, $ptr) = &lookup($info{'NAME_START'}, \%func_lookup);
          if ($func_idx != -1) {
            $info{'PARENT'} = $ptr->{'NAME'};
            if (not exists $ptr->{'GENERIC_EARLY_INIT'}) {
              my ($head, $scalar_args, $vector_args, $pure_arg_info, $ret128_info, $env_type, $func_type) = &parse_func_head($ptr);
              $ptr->{'HEAD'} = $head;
              $ptr->{'PURE_ARG_INFO'} = $pure_arg_info;
              $ptr->{'SCALAR_ARGS'} = $scalar_args;
              $ptr->{'VECTOR_ARGS'} = $vector_args;
              $ptr->{'ENV_TYPE'} = $env_type;
              $ptr->{'128'} = $ret128_info;
              $ptr->{'FUNC_TYPE'} = $func_type;
              $ptr->{'GENERIC_EARLY_INIT'} = 1;
            }
            foreach my $arg (@{$ptr->{'SCALAR_ARGS'}}) {
              if ($arg->{'VAR_NAME'} eq $generic_var) {
                $generic_var_type = $arg->{'TYPE'};
              }
            }
            if ($generic_var_type eq "") {
              my @func_lines = split(/\n/, $ptr->{'FUNC_FULL'});
              foreach my $fl (@func_lines) {
                if ($fl =~ /([a-zA-Z_0-9]+)(\s|\*)+$generic_var/) {
                  $generic_var_type = $1;
                  if ($fl =~ /\*\s*$generic_var/) {
                    $generic_var_type = $generic_var_type." *";
                  }
                  last;
                }
              }
              if ($generic_var_type eq "") {
                foreach my $fl (@func_lines) {
                  if ($fl =~ /(\s|\*)+$generic_var/) {
                    $fl =~ s/^\s+//;
                    my @sub_fields = split(/\s+/, $fl);
                    $generic_var_type = $sub_fields[0];
                    if ($fl =~ /\*\s*$generic_var/) {
                      $generic_var_type = $generic_var_type." *";
                    }
                    last;
                  }
                }
              }
            }
            if ($got_addr and $generic_var_type ne "") {
              $generic_var_type = $generic_var_type." *";
            }
            foreach my $f (@fields) {
              if ($f =~ /:/) {
                my @sub_fields = split(/:/, $f);
                $sub_fields[0] =~ s/^\s+//;
                $sub_fields[0] =~ s/\s+$//;
                if ($generic_var_type eq $sub_fields[0]) {
                  $prev_generic_func = $sub_fields[1];
                  $prev_generic_func =~ s/^\s+//;
                  $prev_generic_func =~ s/\s+$//;
                }
              }
            }
            die "" if $prev_generic_func eq "";
          } else {
            $prev_generic_func = "";
            next;
          }
          foreach my $f (@fields) {
            if ($f =~ /:/) {
              my @sub_fields = split(/:/, $f);
              my $generic_func = $sub_fields[1];
              $generic_func =~ s/^\s+//;
              $generic_func =~ s/\s+$//;
              #print "$generic_func\n";
            }
          }
        } else {
          # For statements like below, there are two entries of parser output
          # _Generic((&p), FloatParts64 *: parts64_float_to_float, FloatParts128 *: parts128_float_to_float)(&p, s);
          # parser =>
          # <FUNCTION_CALL1>$$NAME_BEGIN:145$$NAME_END:152$$PAREN_BEGIN:153$$PAREN_END:240
          # <FUNCTION_CALL1>$$NAME_BEGIN:145$$NAME_END:240$$PAREN_BEGIN:241$$PAREN_END:247
          # Update CALL_TARGET on the second entry
          if ($prev_generic_func eq "") {
            next;
          }
          $info{'CALL_TARGET'} = $prev_generic_func;
        }
    }
    my $pos_start = $info{'PAREN_START'};
    push @comma_list, $info{'PAREN_STOP'};
    my @ca = ();
    $info{'CALL_ARGUMENTS'} = \@ca;
    my @car = ();
    $info{'CALL_ARGUMENT_RANGES'} = \@car;
    foreach my $pos_stop (@comma_list) {
      my $argument_str = &GetText($pos_start + 1, $pos_stop - 1);
      $argument_str =~ s/^\s*//;
      $argument_str =~ s/\s*$//;
      push @ca, $argument_str;
      my %ca_info = ();
      $ca_info{'START'} = $pos_start + 1;
      $ca_info{'STOP'} = $pos_stop - 1;
      push @car, \%ca_info;
      $pos_start = $pos_stop;
    }
    my ($func_idx, $ptr) = &lookup($info{'NAME_START'}, \%func_lookup);
    if ($func_idx != -1) {
      $info{'PARENT'} = $ptr->{'NAME'};

      # FIX: Check if callee is a function pointer parameter of the parent
      if (&FuncNameIsForeign($info{'CALL_TARGET'})) {
        my $is_param = 0;
        foreach my $arg (@{$ptr->{'SCALAR_ARGS'}}) {
          if ($arg->{'VAR_NAME'} eq $info{'CALL_TARGET'}) {
            $is_param = 1;
            last;
          }
        }
        if (!$is_param) {
          $info{'IS_FOREIGN'} = 1;
          $funcs{$ptr->{'NAME'}}->{'IS_FOREIGN'} = 1;
          foreach my $a (@ca) {
            if ($a =~ /^\s*env\s*$/) {
              $ptr->{'DO_DEFINE_ENV'} = 1;
            }
          }
        }
      }

      $funcs{$ptr->{'NAME'}}->{'CALLS'}->{$info{'NAME_START'}} = \%info;
      $callsite_lookup{'MAP'}->{$info{'LOOKUP_START'}} = \%info;
    }
  }
}
close FD;
my @sorted_callsite_addr = sort {$a <=> $b} sort keys %{$callsite_lookup{'MAP'}};
$callsite_lookup{'SORTED_ADDR'} = \@sorted_callsite_addr;

# Collect __attribute__((cleanup(FUNC_TO_BE_CALLED_WHEN_VAR_DISAPPEAR)))
open FD, "< $ARGV[2]" or die "Cannot open $ARGV[2] for read!\n";
while (<FD>) {
  my $line = $_;
  chomp($line);
  if ($line =~ /^<ATTRIBUTE_CLEANUP>/) {
    my @fields = split(/\$\$/, $line);
    my %info = ();
    my @f1 = split(/:/, $fields[1]);
    my @f2 = split(/:/, $fields[2]);
    $info{'TYPE'} = "ATTRIBUTE_CLEANUP";
    $info{'NAME_START'} = $f1[1];
    $info{'NAME_STOP'} = $f2[1];
    $info{'CLEANUP_TARGET'} = &GetText($info{'NAME_START'}, $info{'NAME_STOP'});
    my ($func_idx, $ptr) = &lookup($info{'NAME_START'}, \%func_lookup);
    if ($func_idx != -1) {
      if (not exists $ptr->{'CLEANUP_TARGET'}) {
        my %ct = ();
        $ptr->{'CLEANUP_TARGET'} = \%ct;
      }
      $ptr->{'CLEANUP_TARGET'}->{$info{'CLEANUP_TARGET'}} = 1;
    }
  }
}
close FD;

# Collect foreign_funcs types
my %func_type_input = ();
my $line_info = "";
my @blank_lines = split(/\n/, $blank_info);
foreach my $line (@blank_lines) {
  if ($line =~ /^#/) {
    next;
  }
  if (not $line =~ /;/) {
    $line_info = $line_info.$line." ";
  } else {
    $line_info = $line_info.$line;
    if ($line_info =~ /\(/) {
      $line_info =~ s/extern\s+//;
      my @defs = split(/;/, $line_info);
      foreach my $l (@defs) {
        if ($l =~ /\(/) {
          $l =~ s/^\s+//;
          $l =~ s/\s+$//;
          $l = &remove_attribute($l);
          if ($l =~ /\(/) {
            if ($l =~ /^[^\(]+\s+\(\*(\w+)\)\(/) {
              my $func_ptr = $1;
              $l =~ s/\(\*$func_ptr\)/${func_ptr}_FUNCPTR/;
            }
            my @fields = split(/\(/, $l);
            my @sub_fields = split(/\s+/, $fields[0]);
            if (@sub_fields > 1) {
              my $valid = 1;
              my @fields_for_type = ();
              foreach my $ls_idx (0..($#sub_fields-1)) {
                my $ls = $sub_fields[$ls_idx];
                if ($ls =~ /__attribute__/ or $ls =~ /extern/) {
                  next;
                }
                if (&IsValidSymbol($ls) == 0) {
                  $valid = 0;
                  last;
                }
                push @fields_for_type, $ls;
              }
              if ($valid == 0) {
                next;
              }
              my $type_info = join(" ", @fields_for_type);
              my $ff_name = $sub_fields[$#sub_fields];
              while ($ff_name =~ /^\*/) {
                $ff_name =~ s/^\*//;
                $type_info = $type_info."*";
              }
              $func_type_input{$ff_name} = $type_info;
            }
          }
        }
      }
    }
    $line_info = "";
  }
}

# Mark functions by template_helpers
my %covered_funcs = ();
my %workset = ();
foreach my $f (keys %funcs) {
  if (exists $template_helpers{$f}) {
    $workset{$f} = 1;
    $covered_funcs{$f} = 1;
  }
}
while (keys %workset > 0) {
  my %tmpset = ();
  foreach my $f (keys %workset) {
    foreach my $e (keys %{$funcs{$f}->{'CALLS'}}) {
      if (exists $funcs{$funcs{$f}->{'CALLS'}->{$e}->{'CALL_TARGET'}}) {
        if (not exists $covered_funcs{$funcs{$f}->{'CALLS'}->{$e}->{'CALL_TARGET'}}) {
          $tmpset{$funcs{$f}->{'CALLS'}->{$e}->{'CALL_TARGET'}} = 1;
          $covered_funcs{$funcs{$f}->{'CALLS'}->{$e}->{'CALL_TARGET'}} = 1;
        }
      }
      foreach my $a (@{$funcs{$f}->{'CALLS'}->{$e}->{'CALL_ARGUMENTS'}}) {
        if (exists $funcs{$a}) {
          $tmpset{$a} = 1;
          $covered_funcs{$a} = 1;
        }
      }
    }
    if (exists $funcs{$f}->{'CLEANUP_TARGET'}) {
      foreach my $e (keys %{$funcs{$f}->{'CLEANUP_TARGET'}}) {
        if (exists $funcs{$e}) {
          $tmpset{$e} = 1;
          $covered_funcs{$e} = 1;
        }
      }
    }
  }
  %workset = %tmpset;
}
# Remove forward declarations of functions that will be defined later
$blank_info = &filter_blank_info($blank_info, \%covered_funcs);
my %foreign_funcs = ();
foreach my $f (keys %covered_funcs) {
  $funcs{$f}->{'TOUCHED'} = 1;
  my ($head, $scalar_args, $vector_args, $pure_arg_info, $ret128_info, $env_type, $func_type) = &parse_func_head($funcs{$f});
  $funcs{$f}->{'HEAD'} = $head;
  $funcs{$f}->{'PURE_ARG_INFO'} = $pure_arg_info;
  $funcs{$f}->{'SCALAR_ARGS'} = $scalar_args;
  $funcs{$f}->{'VECTOR_ARGS'} = $vector_args;
  $funcs{$f}->{'ENV_TYPE'} = $env_type;
  $funcs{$f}->{'128'} = $ret128_info;
  $funcs{$f}->{'FUNC_TYPE'} = $func_type;
  if ((not exists $nosplit_helpers{$funcs{$f}->{'NAME'}}) and exists $template_helpers{$funcs{$f}->{'NAME'}} and $funcs{$f}->{'FUNC_TYPE'} ne "void") {
    $funcs{$f}->{'HEAD'} =~ s/$funcs{$f}->{'FUNC_TYPE'}\s+/void /;
  }
  foreach my $e (keys %{$funcs{$f}->{'CALLS'}}) {
    my $ct = $funcs{$f}->{'CALLS'}->{$e}->{'CALL_TARGET'};
    if (&FuncNameIsForeign($ct)) {
      # Skip if the call target is a function pointer parameter of this function
      my $is_param = 0;
      foreach my $arg (@{$funcs{$f}->{'SCALAR_ARGS'}}) {
        if ($arg->{'VAR_NAME'} eq $ct) {
          $is_param = 1;
          last;
        }
      }
      if (!$is_param) {
        $foreign_funcs{$ct} = 1;
      }
    }
  }
}

foreach my $f (keys %foreign_funcs) {
  if ($f =~ /^_Generic\((.*)\)$/) {
    next;
  }
  if (&get_func_return_type($f) eq "") {
    print "$f type not detected\n";
  }
}

# Collect VecType info(ZMMReg), to detect tmp vector variable and do the patch.
open FD, "< $ARGV[2]" or die "Cannot open $ARGV[2] for read!\n";
while (<FD>) {
  my $line = $_;
  chomp($line);
  if ($line =~ /^<VecType>/) {
    my @fields = split(/\$\$/, $line);
    my @f1 = split(/:/, $fields[1]);
    my @f2 = split(/:/, $fields[2]);
    my $start = $f1[1];
    my $stop = $f2[1];
    my ($func_idx, $func_ptr) = &lookup($start, \%func_lookup);
    if ($func_idx != -1) {
      # This case only applies on helper_aeskeygenassist_xmm
      my %info = ();
      $info{'START'} = $start;
      my $current_pos = $stop + 1;
      while (&IsValidSymbolStart($file_content[$current_pos]) == 0) {
        die "" if $file_content[$current_pos] eq "*";
        $current_pos = $current_pos + 1;
      }
      my ($sym, $sym_start, $sym_stop) = &GetSymbol(\@file_content, $current_pos, 0);
      $info{'SYM'} = $sym;
      $current_pos = $sym_stop + 1;
      while ($file_content[$current_pos] =~ /\s/) {
        $current_pos = $current_pos + 1;
      }
      die "" if $file_content[$current_pos] ne "=";
      $current_pos = $current_pos + 1;
      while ($file_content[$current_pos] =~ /\s/) {
        $current_pos = $current_pos + 1;
      }
      die "" if $file_content[$current_pos] ne "*";
      $current_pos = $current_pos + 1;
      while ($file_content[$current_pos] =~ /\s/) {
        $current_pos = $current_pos + 1;
      }
      ($sym, $sym_start, $sym_stop) = &GetSymbol(\@file_content, $current_pos, 0);
      my $vec_arg_idx = &get_vec_arg_idx($func_ptr, $sym);
      die "$func_ptr->{'NAME'} $sym" if $vec_arg_idx == -1;
      die "" if $file_content[$sym_stop+1] ne ";";
      $info{'VEC_ARG_IDX'} = $vec_arg_idx;
      $info{'STOP'} = $sym_stop;
      if (not exists $func_ptr->{'VEC_VAR'}) {
        my %vec_var_info = ();
        $func_ptr->{'VEC_VAR'} = \%vec_var_info;
      }
      $func_ptr->{'VEC_VAR'}->{$info{'START'}} = \%info;
    }
  }
}
close FD;

# Patch detail call info used by vector expansion
foreach my $f (keys %funcs) {
  foreach my $e (keys %{$funcs{$f}->{'CALLS'}}) {
    my $i = $funcs{$f}->{'CALLS'}->{$e};
    my @scalars = ();
    my @scalar_ranges = ();
    my @vectors = ();
    my $callee = $funcs{$i->{'CALL_TARGET'}};
    foreach my $e (@{$callee->{'SCALAR_ARGS'}}) {
      push @scalars, $i->{'CALL_ARGUMENTS'}->[$e->{'IDX'}];
      push @scalar_ranges, $i->{'CALL_ARGUMENT_RANGES'}->[$e->{'IDX'}];
    }
    foreach my $e (@{$callee->{'VECTOR_ARGS'}}) {
      push @vectors, $i->{'CALL_ARGUMENTS'}->[$e->{'IDX'}];
    }
    $i->{'SCALAR_CALL_ARGS'} = \@scalars;
    $i->{'SCALAR_CALL_ARG_RANGES'} = \@scalar_ranges;
    $i->{'VECTOR_CALL_ARGS'} = \@vectors;
    my $caller = $funcs{$i->{'PARENT'}};
    my @caller_arg_vectors = ();
    foreach my $v (@vectors) {
      my $caller_idx = &get_vec_arg_idx($caller, $v);
      die "Check $caller->{'NAME'} vector call $callee->{'NAME'} $v\n" if ($caller_idx == -1);
      push @caller_arg_vectors, $caller_idx;
    }
    $i->{'CALLER_ARG_VECTORS'} = \@caller_arg_vectors;
  }
}
close FD;

# Handle return info and collect ENV
my %env_lookup = ();
my %env_lookup_map = ();
$env_lookup{'MAP'} = \%env_lookup_map;
open FD, "< $ARGV[2]" or die "Cannot open $ARGV[2] for read!\n";
while (<FD>) {
  my $line = $_;
  chomp($line);
  if ($line =~ /^<RETURN_VOID>/) {
    my @fields = split(/\$\$/, $line);
    my %info = ();
    $info{'TYPE'} = "RETURN_VOID";
    my @f1 = split(/:/, $fields[1]);
    my @f2 = split(/:/, $fields[2]);
    $info{'RETURN_START'} = $f1[1];
    $info{'RETURN_STOP'} = $f2[1];
    my $txt = &GetText($info{'RETURN_START'}, $info{'RETURN_STOP'});
    if ($txt ne "return;") {
      die "RETURN_VOID format error:$txt\n";
    }
    my ($func_idx, $ptr) = &lookup($info{'RETURN_START'}, \%func_lookup);
    if ($func_idx != -1) {
      $funcs{$ptr->{'NAME'}}->{'RETURNS'}->{$info{'RETURN_START'}} = \%info;
    }
  } elsif ($line =~ /^<RETURN_EXPR>/) {
    my @fields = split(/\$\$/, $line);
    my %info = ();
    $info{'TYPE'} = "RETURN_EXPR";
    my @f1 = split(/:/, $fields[1]);
    my @f2 = split(/:/, $fields[2]);
    my @f3 = split(/:/, $fields[3]);
    my @f4 = split(/:/, $fields[4]);
    $info{'RETURN_START'} = $f1[1];
    $info{'RETURN_STOP'} = $f2[1];
    $info{'EXPR_START'} = $f3[1];
    $info{'EXPR_STOP'} = $f4[1];
    my ($func_idx, $ptr) = &lookup($info{'RETURN_START'}, \%func_lookup);
    if ($func_idx != -1) {
      $funcs{$ptr->{'NAME'}}->{'RETURNS'}->{$info{'RETURN_START'}} = \%info;
    }
  } elsif ($line =~ /^<ENV>/) {
    my @fields = split(/\$\$/, $line);
    my @f1 = split(/:/, $fields[1]);
    my @f2 = split(/:/, $fields[2]);
    my $start = $f1[1];
    my $stop = $f2[1];
    my ($func_idx, $func_ptr) = &lookup($start, \%func_lookup);
    if ($func_idx != -1) {
      if (exists $func_ptr->{'TOUCHED'}) {
        if ($file_content[$stop+1] ne "-") {
          # The case for single "env" pointer
          my ($call_idx, $call_ptr) = &lookup($start, \%callsite_lookup);
          if ($call_idx == -1) {
            $func_ptr->{'DO_DEFINE_ENV'} = 1;
            die "$func_ptr->{'NAME'}" if $func_ptr->{'ENV_TYPE'} eq "NA";
            # Copy from x25
            #print "standalone ENV inside $func_ptr->{'NAME'}\n";
            die "" if ($file_content[$start-1] eq "." or $file_content[$start-1] eq ">");
            my $get_address = 0;
            if ($file_content[$start-1] eq "&") {
              $get_address = 1;
              $start = $start - 1;
            }
            my %env_info = ();
            $env_info{'TXT'} = &GetText($start, $stop);
            $env_info{'START'} = $start;
            $env_info{'STOP'} = $stop;
            $env_info{'LOOKUP_START'} = $env_info{'START'};
            $env_info{'LOOKUP_STOP'} = $env_info{'STOP'};
            $env_info{'GET_ADDRESS'} = $get_address;
            my @empty = ();
            $env_info{'DEF_SYM_INFO'} = \@empty;
            if (not exists $func_ptr->{'ENV'}) {
              my %info = ();
              $func_ptr->{'ENV'} = \%info;
            }
            $func_ptr->{'ENV'}->{$start} = \%env_info;
            $env_lookup{'MAP'}->{$env_info{'LOOKUP_START'}} = \%env_info;
          }
        } else {
          # Reference through "env" pointer
          die "" if ($file_content[$start-1] eq "." or $file_content[$start-1] eq ">");
          die "" if $file_content[$stop+2] ne ">";
          my $get_address = 0;
          if ($file_content[$start-1] eq "&") {
            $get_address = 1;
            $start = $start - 1;
            $func_ptr->{'DO_DEFINE_ENV'} = 1;
            die "" if $func_ptr->{'ENV_TYPE'} eq "NA";
          }
          my @sym_info = ();
          my $pos = $stop + 3;
          while (1) {
            my ($sym, $sym_start, $sym_stop) = &GetSymbol(\@file_content, $pos, 0);
            my %info = ();
            $info{'SYM'} = $sym;
            $info{'IS_ARRAY'} = 0;
            if ($file_content[$sym_stop+1] eq "[") {
              $info{'IS_ARRAY'} = 1;
              my ($array_idx, $array_idx_start, $array_idx_stop) = &GetSymbol(\@file_content, $sym_stop+2, 0);
              die "" if $file_content[$array_idx_stop+1] ne "]";
              $info{'ARRAY_IDX'} = $array_idx;
              $pos = $array_idx_stop + 2;
            } else {
              $pos = $sym_stop + 1;
            }
            push @sym_info, \%info;
            if ($file_content[$pos] eq ".") {
              $pos = $pos + 1;
            } else {
              last;
            }
          }
          $stop = $pos - 1;
          my %env_info = ();
          $env_info{'TXT'} = &GetText($start, $stop);
          $env_info{'START'} = $start;
          $env_info{'STOP'} = $stop;
          $env_info{'LOOKUP_START'} = $env_info{'START'};
          $env_info{'LOOKUP_STOP'} = $env_info{'STOP'};
          $env_info{'GET_ADDRESS'} = $get_address;
          $env_info{'DEF_SYM_INFO'} = \@sym_info;
          if ($sym_info[0]->{'SYM'} eq "regs") {
            die "" if $sym_info[0]->{'IS_ARRAY'} == 0;
            foreach my $si (@{$func_ptr->{'SCALAR_ARGS'}}) {
              if ($sym_info[0]->{'ARRAY_IDX'} eq $si->{'VAR_NAME'}) {
                $func_ptr->{'DO_EXPAND'} = 1;
                if (not exists $func_ptr->{'EXPAND_FACTORS'}) {
                  my @array = ();
                  $func_ptr->{'EXPAND_FACTORS'} = \@array;
                  my %info_map = ();
                  $func_ptr->{'EXPAND_FACTORS_MAP'} = \%info_map;
                }
                if (not exists $func_ptr->{'EXPAND_FACTORS_MAP'}->{$si->{'VAR_NAME'}}) {
                  push @{$func_ptr->{'EXPAND_FACTORS'}}, $si->{'VAR_NAME'};
                  $func_ptr->{'EXPAND_FACTORS_MAP'}->{$si->{'VAR_NAME'}} = 1;
                }
              }
            }
          }
          if (not ($sym_info[0]->{'SYM'} eq "cc_src" or $sym_info[0]->{'SYM'} eq "cc_dst" or $sym_info[0]->{'SYM'} eq "cc_op" or $sym_info[0]->{'SYM'} eq "regs" or $sym_info[0]->{'SYM'} eq "xmm_regs")) {
            #die "$sym_info[0]->{'SYM'}" if $sym_info[0]->{'IS_ARRAY'} == 1;
            die "" if $func_ptr->{'ENV_TYPE'} eq "NA";
            $func_ptr->{'DO_DEFINE_ENV'} = 1;
            $func_ptr->{'ENVVAR_AND_VECTORS'}->{"env->$sym_info[0]->{'SYM'}"} = 1;
          } else {
            if ($sym_info[0]->{'SYM'} eq "cc_src") {
              $func_ptr->{'ENVVAR_AND_VECTORS'}->{"qemuaot_src1"} = 1;
            }
            if ($sym_info[0]->{'SYM'} eq "cc_dst") {
              $func_ptr->{'ENVVAR_AND_VECTORS'}->{"qemuaot_dst"} = 1;
            }
            if ($sym_info[0]->{'SYM'} eq "cc_op") {
              $func_ptr->{'ENVVAR_AND_VECTORS'}->{"qemuaot_op"} = 1;
            }
            if ($sym_info[0]->{'SYM'} eq "regs") {
              die "" if $sym_info[0]->{'IS_ARRAY'} == 0;
              if (exists $env_reg_idx_map{$sym_info[0]->{'ARRAY_IDX'}}) {
                my $touched_var = $env_reg_idx_map{$sym_info[0]->{'ARRAY_IDX'}};
                $func_ptr->{'ENVVAR_AND_VECTORS'}->{$touched_var} = 1;
              }
            }
            if ($sym_info[0]->{'SYM'} eq "xmm_regs") {
              die "" if $sym_info[0]->{'IS_ARRAY'} == 0;
              if (exists $env_xmmregs_idx_map{$sym_info[0]->{'ARRAY_IDX'}}) {
                my $touched_var = $env_xmmregs_idx_map{$sym_info[0]->{'ARRAY_IDX'}};
                $func_ptr->{'ENVVAR_AND_VECTORS'}->{$touched_var} = 1;
              } else {
                die "";
              }
            }
          }
          if (not exists $func_ptr->{'ENV'}) {
            my %info = ();
            $func_ptr->{'ENV'} = \%info;
          }
          $func_ptr->{'ENV'}->{$start} = \%env_info;
          $env_lookup{'MAP'}->{$env_info{'LOOKUP_START'}} = \%env_info;
        }
      }
    }
  }
}
close FD;
my @sorted_env_addr = sort {$a <=> $b} sort keys %{$env_lookup{'MAP'}};
$env_lookup{'SORTED_ADDR'} = \@sorted_env_addr;

# Handle Vec* info
open FD, "< $ARGV[2]" or die "Cannot open $ARGV[2] for read!\n";
while (<FD>) {
  my $line = $_;
  chomp($line);
  if ($line =~ /^<(Vec[BWLQ])>/) {
    my $code = $1;
    my @fields = split(/\$\$/, $line);
    my @f1 = split(/:/, $fields[1]);
    my @f2 = split(/:/, $fields[2]);
    my $start = $f1[1];
    my $stop = $f2[1];
    my ($func_idx, $func_ptr) = &lookup($start, \%func_lookup);
    if ($func_idx != -1) {
      if (exists $func_ptr->{'TOUCHED'}) {
        my ($env_idx, $env_ptr) = &lookup($start, \%env_lookup);
        if ($env_idx == -1) {
          die "" if $file_content[$stop+1] ne "[";
          my @vec_symbols = ();
          my %info = ();
          $info{'SYM'} = $code;
          $info{'IS_ARRAY'} = 1;
          my ($array_idx, $array_idx_start, $array_idx_stop) = &GetContentWithArrayBound($stop+2);
          $info{'ARRAY_IDX'} = $array_idx;
          die "" if ($file_content[$array_idx_stop+2] eq "." or $file_content[$array_idx_stop+2] eq "-");
          unshift @vec_symbols, \%info;
          if ($file_content[$start-1] eq ">") {
            my ($sym, $sym_start, $sym_stop) = &GetSymbol(\@file_content, $start-3, 1);
            my %info = ();
            $info{'SYM'} = $sym;
            $info{'IS_ARRAY'} = 0;
            unshift @vec_symbols, \%info;
            die "" if ($file_content[$sym_start-1] eq ">" or $file_content[$sym_start-1] eq ".");
            $start = $sym_start;
          } elsif ($file_content[$start-1] eq ".") {
            my ($sym, $sym_start, $sym_stop) = &GetSymbol(\@file_content, $start-2, 1);
            my %info = ();
            $info{'SYM'} = $sym;
            $info{'IS_ARRAY'} = 0;
            unshift @vec_symbols, \%info;
            die "" if ($file_content[$sym_start-1] eq ">" or $file_content[$sym_start-1] eq ".");
            $start = $sym_start;
          } else {
            die "";
          }
          # Parse vec_symbols into argument info or var info
          my %vec_info = ();
          $vec_info{'TXT'} = &GetText($start, $stop);
          $vec_info{'START'} = $start;
          $vec_info{'STOP'} = $stop;
          $vec_info{'LOOKUP_START'} = $vec_info{'START'};
          $vec_info{'LOOKUP_STOP'} = $vec_info{'STOP'};
          $vec_info{'TYPE'} = $vec_symbols[$#vec_symbols]->{'SYM'};
          die "" if $file_content[$start-1] eq "&";
          $vec_info{'DEF_SYM_INFO'} = \@vec_symbols;
          my $vec_param_idx = &get_vec_arg_idx($func_ptr, $vec_symbols[0]->{'SYM'});
          my $skip_vec = 0;
          if ($vec_param_idx != -1) {
            $vec_info{'FROM_PARAM'} = 1;
            $vec_info{'VAR'} = $vec_param_idx;
            if ($file_content[$array_idx_stop+2] eq " " and $file_content[$array_idx_stop+3] eq "=" and $file_content[$array_idx_stop+4] eq " ") {
              # Collect vector assignment info
              my %vec_assign = ();
              $vec_assign{'VEC_INFO'} = \%vec_info;
              $vec_assign{'ASSIGN_POS'} = $array_idx_stop+3;
              my $semi_pos = $vec_assign{'ASSIGN_POS'};
              while ($file_content[$semi_pos] ne ";") {
                $semi_pos = $semi_pos + 1;
              }
              $vec_assign{'SEMI_POS'} = $semi_pos;
              $func_ptr->{'VEC_ASSIGN'}->{$start} = \%vec_assign;
              $skip_vec = 1;
            }
          } else {
            $vec_info{'FROM_PARAM'} = 0;
            $vec_info{'VAR'} = $vec_symbols[0]->{'SYM'};
            if ($file_content[$array_idx_stop+2] eq " " and $file_content[$array_idx_stop+3] eq "=" and $file_content[$array_idx_stop+4] eq " ") {
              # Collect vector assignment info
              my %vec_assign = ();
              $vec_assign{'VEC_INFO'} = \%vec_info;
              $vec_assign{'ASSIGN_POS'} = $array_idx_stop+3;
              my $semi_pos = $vec_assign{'ASSIGN_POS'};
              while ($file_content[$semi_pos] ne ";") {
                $semi_pos = $semi_pos + 1;
              }
              $vec_assign{'SEMI_POS'} = $semi_pos;
              $func_ptr->{'VEC_ASSIGN'}->{$start} = \%vec_assign;
              $skip_vec = 1;
            }
          }
          if ($skip_vec == 0) {
            if (not exists $func_ptr->{'VEC'}) {
              my %info = ();
              $func_ptr->{'VEC'} = \%info;
            }
            $func_ptr->{'VEC'}->{$start} = \%vec_info;
          }
        } else {
          die "" if $env_ptr->{'DEF_SYM_INFO'}->[0]->{'SYM'} ne "xmm_regs";
          my @vec_symbols = ();
          my %info = ();
          $info{'SYM'} = $code;
          $info{'IS_ARRAY'} = 1;
          my ($array_idx, $array_idx_start, $array_idx_stop) = &GetContentWithArrayBound($stop+2);
          $info{'ARRAY_IDX'} = $array_idx;
          if ($file_content[$array_idx_stop+2] eq " " and $file_content[$array_idx_stop+3] eq "=" and $file_content[$array_idx_stop+4] eq " ") {
            unshift @vec_symbols, \%info;
            my %vec_info = ();
            $vec_info{'TXT'} = &GetText($start, $stop);
            $vec_info{'START'} = $env_ptr->{'LOOKUP_START'};
            $vec_info{'STOP'} = $stop;
            $vec_info{'LOOKUP_START'} = $vec_info{'START'};
            $vec_info{'LOOKUP_STOP'} = $vec_info{'STOP'};
            $vec_info{'TYPE'} = $vec_symbols[$#vec_symbols]->{'SYM'};
            die "" if $file_content[$start-1] eq "&";
            $vec_info{'DEF_SYM_INFO'} = \@vec_symbols;

            $vec_info{'FROM_PARAM'} = 0;
            die "$func_ptr->{'NAME'}" if not exists $env_xmmregs_idx_map{$env_ptr->{'DEF_SYM_INFO'}->[0]->{'ARRAY_IDX'}};
            $vec_info{'VAR'} = $env_xmmregs_idx_map{$env_ptr->{'DEF_SYM_INFO'}->[0]->{'ARRAY_IDX'}};

            # Collect vector assignment info
            my %vec_assign = ();
            $vec_assign{'VEC_INFO'} = \%vec_info;
            $vec_assign{'ASSIGN_POS'} = $array_idx_stop+3;
            my $semi_pos = $vec_assign{'ASSIGN_POS'};
            while ($file_content[$semi_pos] ne ";") {
              $semi_pos = $semi_pos + 1;
            }
            $vec_assign{'SEMI_POS'} = $semi_pos;
            $func_ptr->{'VEC_ASSIGN'}->{$vec_info{'START'}} = \%vec_assign;
            delete $func_ptr->{'ENV'}->{$env_ptr->{'LOOKUP_START'}};
          }
        }
      }
    }
  } elsif ($line =~ /^<VecX>/) {
    my @fields = split(/\$\$/, $line);
    my @f1 = split(/:/, $fields[1]);
    my @f2 = split(/:/, $fields[2]);
    my $start = $f1[1];
    my $stop = $f2[1];
    my ($func_idx, $func_ptr) = &lookup($start, \%func_lookup);
    if ($func_idx != -1) {
      if (exists $func_ptr->{'TOUCHED'}) {
        die "" if ($file_content[$start-1] ne ">" or $file_content[$start-2] ne "-");
        die "" if $file_content[$stop+1] ne "[";
        my ($array_idx, $array_idx_start, $array_idx_stop) = &GetContentWithArrayBound($stop+2);
        die "" if $file_content[$array_idx_stop+1] ne "]";
        my %info = ();
        $info{'START'} = $start-2;
        $info{'STOP'} = $array_idx_stop+1;
        my $assignment_idx = $start;
        while ($file_content[$assignment_idx] ne "=") {
          $assignment_idx = $assignment_idx - 1;
        }
        my $expr = "";
        foreach my $i (($assignment_idx+2) .. ($start-2-1)) {
          $expr = $expr.$file_content[$i];
        }
        $info{'YMM_START'} = $assignment_idx+2;
        $info{'YMM_IDX'} = $array_idx;
        $info{'YMM_EXPR'} = $expr;
        if (not exists $func_ptr->{'VECX'}) {
          my %vecx_info = ();
          $func_ptr->{'VECX'} = \%vecx_info;
        }
        $func_ptr->{'VECX'}->{$info{'START'}} = \%info;
      }
    }
  }
}
close FD;

# ===== Peephole: precompute the function-pointer typedef rewrite =====
# $blank_info is frozen after filter_blank_info(), and the call graph
# (SCALAR_ARGS / CALLS / CALL_ARGUMENTS) is not modified after this point.
# Resolving "typedef -> concrete generated function" used to re-scan every
# function and every callsite for every typedef for EVERY helper.  Do it once
# here with inverted indices.  IS_FOREIGN is still refined inside the helper
# loop, so only the (tiny) ABI-tail decision stays at render time.
my %funcptr_calls_by_callee = ();   # callee -> [ [caller, \@args], ... ]
my %funcptr_param_idx = ();         # func -> { param var -> arg index }
my %funcptr_params_by_type = ();    # param type -> [ [callee, idx], ... ]
my %funcptr_targets_cache = ();     # typedef name -> \@concrete funcs
my %funcptr_typedef_rec = ();       # typedef name -> its parse record
my @blank_chunks = ();              # verbatim strings | typedef records
{
  # Split the background text into verbatim runs and typedef statements.
  my $verbatim = "";
  my $pending = "";
  foreach my $line (split(/\n/, $blank_info)) {
    if ($pending ne "") {
      $pending = $pending."\n".$line;
      if ($line =~ /;/) {
        my $stmt = $pending;
        $pending = "";
        if ($verbatim ne "") { push @blank_chunks, $verbatim; $verbatim = ""; }
        push @blank_chunks, &parse_funcptr_typedef_stmt($stmt);
      }
      next;
    }
    if ($line =~ /typedef/ and $line =~ /\(\s*\*/ and not $line =~ /;/) {
      if ($verbatim ne "") { push @blank_chunks, $verbatim; $verbatim = ""; }
      $pending = $line;
      next;
    }
    my $rec = &parse_funcptr_typedef_stmt($line);
    if (ref $rec) {
      if ($verbatim ne "") { push @blank_chunks, $verbatim; $verbatim = ""; }
      push @blank_chunks, $rec;
    } else {
      $verbatim = $verbatim.$rec;
    }
  }
  $verbatim = $verbatim.$pending."\n" if $pending ne "";
  push @blank_chunks, $verbatim if $verbatim ne "";

  # Build inverted indices over the frozen call graph, once.
  my %needed = ();
  foreach my $c (@blank_chunks) {
    $needed{$c->{'NAME'}} = 1 if ref $c;
  }
  foreach my $fn (keys %funcs) {
    if (exists $funcs{$fn}->{'SCALAR_ARGS'}) {
      foreach my $a (@{$funcs{$fn}->{'SCALAR_ARGS'}}) {
        my $t = defined $a->{'TYPE'} ? $a->{'TYPE'} : "";
        $t =~ s/^\s+//;
        $t =~ s/\s+$//;
        my $idx = $a->{'IDX'};
        $funcptr_param_idx{$fn}->{$a->{'VAR_NAME'}} = $idx;
        push @{$funcptr_params_by_type{$t}}, [$fn, $idx] if exists $needed{$t};
      }
    }
    if (exists $funcs{$fn}->{'CALLS'}) {
      foreach my $loc (keys %{$funcs{$fn}->{'CALLS'}}) {
        my $call = $funcs{$fn}->{'CALLS'}->{$loc};
        push @{$funcptr_calls_by_callee{$call->{'CALL_TARGET'}}},
             [$fn, $call->{'CALL_ARGUMENTS'}];
      }
    }
  }

  # Resolve each typedef once; records with no generated target stay verbatim.
  # Keep a name -> record index so indirect calls (calls through a function
  # pointer parameter) can look up the very same ABI tail at emission time.
  foreach my $c (@blank_chunks) {
    next if not ref $c;
    $funcptr_typedef_rec{$c->{'NAME'}} = $c;
    my @targets = &funcptr_typedef_targets($c->{'NAME'});
    if (@targets == 0) {
      $c->{'VERBATIM'} = $c->{'STMT'}."\n";
    } else {
      $c->{'TARGETS'} = \@targets;
      $c->{'PREFIX'} = $c->{'INDENT'}."typedef __attribute__((qemuaot)) ".
                       $c->{'RET'}." (*".$c->{'NAME'}.")(";
    }
  }
}
# ===== end peephole precompute =====

# ---------------------------------------------------------------------------
# Return-address builtin detection.
#
# A template helper may use __builtin_extract_return_addr(
# __builtin_return_address(0)) either directly (in its own body, e.g. when
# building the "retaddr" argument of cpu_atomic_*_mmu) or indirectly through
# one of the functions replicated into the same generated C file.  Both the
# antlr call events and the raw function-body text are consulted, because some
# inputs do not emit separate FUNCTION_CALL events for nested builtin calls.
# ---------------------------------------------------------------------------
sub func_reads_return_address
{
  my ($fname) = @_;
  return 0 if not exists $funcs{$fname};
  foreach my $e (keys %{$funcs{$fname}->{'CALLS'}}) {
    my $t = $funcs{$fname}->{'CALLS'}->{$e}->{'CALL_TARGET'};
    return 1 if $t eq "__builtin_extract_return_addr"
             or $t eq "__builtin_return_address";
  }
  my $body = $funcs{$fname}->{'FUNC_FULL'};
  return 1 if defined $body
          and ($body =~ /__builtin_extract_return_addr\s*\(/
            or $body =~ /__builtin_return_address\s*\(/);
  return 0;
}

foreach my $f (keys %funcs) {
  if (not exists $template_helpers{$f}) {
    next;
  }
  my $has_foreign_call = 0;
  if (exists $funcs{$f}->{'IS_FOREIGN'}) {
    $has_foreign_call = 1;
  }
  # Collect dependent functions
  my @sub_call_stack = ();
  my %defined_func = ();
  # Assume no infinite recursive calls for path_info
  my %path_info = ();
  my @label_info = ();
  my %foreign_calls = ();
  $path_info{'ROOT'} = \@label_info;
  $defined_func{$f} = \%path_info;
  my %func_call_path = ();
  my %trace_parent_call_loc = ();
  foreach my $e (keys %{$funcs{$f}->{'CALLS'}}) {
    my $call_target = $funcs{$f}->{'CALLS'}->{$e}->{'CALL_TARGET'};
    my @check_func_list = ();
    push @check_func_list, $call_target;
    # Add functions as parameter
    foreach my $a (@{$funcs{$f}->{'CALLS'}->{$e}->{'CALL_ARGUMENTS'}}) {
      if (exists $funcs{$a}) {
        push @check_func_list, $a;
      }
    }
    foreach my $call_target (@check_func_list) {
      if (exists $funcs{$call_target}) {
        if (not exists $trace_parent_call_loc{$call_target}) {
          my @arr = ();
          $trace_parent_call_loc{$call_target} = \@arr;
        }
        my %tr_info = ();
        $tr_info{'PARENT'} = $f;
        $tr_info{'LOC'} = $e;
        push @{$trace_parent_call_loc{$call_target}}, \%tr_info;
        if (not exists $defined_func{$call_target}) {
          push @sub_call_stack, $call_target;
          my %p_info = ();
          $defined_func{$call_target} = \%p_info;
          if (exists $funcs{$call_target}->{'IS_FOREIGN'}) {
            $has_foreign_call = 1;
          }
        }
        foreach my $pi (keys %{$defined_func{$f}}) {
          my $current_pi = $pi."_".$f."_loc$e";
          my @label_info = ();
          foreach my $elem (@{$defined_func{$f}->{$pi}}) {
            push @label_info, $elem;
          }
          my %entry_info = ();
          $entry_info{'FUNC'} = $f;
          $entry_info{'LOC'} = $e;
          push @label_info, \%entry_info;
          $defined_func{$call_target}->{$current_pi} = \@label_info;
          # FIXME: simplify duplicated mark actions
          if (exists $funcs{$call_target}->{'IS_FOREIGN'}) {
            foreach my $i (@label_info) {
              $funcs{$i->{'FUNC'}}->{'IS_FOREIGN'} = 1;
            }
          }
        }
      } elsif (&FuncNameIsForeign($call_target)) {
        # Skip if the call target is a function pointer parameter of the current function
        my $is_param = 0;
        foreach my $arg (@{$funcs{$f}->{'SCALAR_ARGS'}}) {
          if ($arg->{'VAR_NAME'} eq $call_target) {
            $is_param = 1;
            last;
          }
        }
        if (!$is_param) {
          $foreign_calls{$call_target} = &get_func_return_type($call_target);
        }
      }
    }
  }
  while (@sub_call_stack > 0) {
    my @new_call_stack = ();
    foreach my $c (@sub_call_stack) {
      foreach my $e (keys %{$funcs{$c}->{'CALLS'}}) {
        my @check_func_list = ();
        my $call_target = $funcs{$c}->{'CALLS'}->{$e}->{'CALL_TARGET'};
        push @check_func_list, $call_target;
        if (not exists $trace_parent_call_loc{$call_target}) {
          my @arr = ();
          $trace_parent_call_loc{$call_target} = \@arr;
        }
        my %tr_info = ();
        $tr_info{'PARENT'} = $c;
        $tr_info{'LOC'} = $e;
        push @{$trace_parent_call_loc{$call_target}}, \%tr_info;
        # Add functions as parameter
        foreach my $call_target (@{$funcs{$c}->{'CALLS'}->{$e}->{'CALL_ARGUMENTS'}}) {
          if (exists $funcs{$call_target}) {
            if (not exists $trace_parent_call_loc{$call_target}) {
              my @arr = ();
              $trace_parent_call_loc{$call_target} = \@arr;
            }
            my %tr_info = ();
            $tr_info{'PARENT'} = $c;
            $tr_info{'LOC'} = $e;
            push @{$trace_parent_call_loc{$call_target}}, \%tr_info;
            push @check_func_list, $call_target;
          }
        }
        foreach my $call_target (@check_func_list) {
          if (exists $funcs{$call_target}) {
            if (not exists $defined_func{$call_target}) {
              push @new_call_stack, $call_target;
              my %p_info = ();
              $defined_func{$call_target} = \%p_info;
              if (exists $funcs{$call_target}->{'IS_FOREIGN'}) {
                $has_foreign_call = 1;
              }
            }
            foreach my $pi (keys %{$defined_func{$c}}) {
              my $current_pi = $pi."_".$c."_loc$e";
              my @label_info = ();
              foreach my $elem (@{$defined_func{$c}->{$pi}}) {
                push @label_info, $elem;
              }
              my %entry_info = ();
              $entry_info{'FUNC'} = $c;
              $entry_info{'LOC'} = $e;
              push @label_info, \%entry_info;
              $defined_func{$call_target}->{$current_pi} = \@label_info;
              # FIXME: simplify duplicated mark actions
              if (exists $funcs{$call_target}->{'IS_FOREIGN'}) {
                foreach my $i (@label_info) {
                  $funcs{$i->{'FUNC'}}->{'IS_FOREIGN'} = 1;
                }
              }
            }
          } elsif (&FuncNameIsForeign($call_target)) {
            # Skip if the call target is a function pointer parameter of the caller ($c)
            my $is_param = 0;
            if (exists $funcs{$c}) {
              foreach my $idx (0 .. $#{$funcs{$c}->{'SCALAR_ARGS'}}) {
                my $arg = $funcs{$c}->{'SCALAR_ARGS'}->[$idx];
                if ($arg->{'VAR_NAME'} eq $call_target) {
                  $is_param = 1;
                  foreach my $pi (keys %{$defined_func{$c}}) {
                    my $parent_func = $defined_func{$c}->{$pi}->[$#{$defined_func{$c}->{$pi}}]->{'FUNC'};
                    my $parent_call_loc = $defined_func{$c}->{$pi}->[$#{$defined_func{$c}->{$pi}}]->{'LOC'};
                    my $real_target = $funcs{$parent_func}->{'CALLS'}->{$parent_call_loc}->{'CALL_ARGUMENTS'}->[$idx];
                    if (not exists $funcs{$real_target}) {
                      my @trace_real_target = ();
                      my %info = ();
                      $info{'P'} = $parent_func;
                      $info{'PCL'} = $parent_call_loc;
                      $info{'RT'} = $real_target;
                      push @trace_real_target, \%info;
                      while (@trace_real_target > 0) {
                        my $entry = pop @trace_real_target;
                        die "" if (not exists $trace_parent_call_loc{$entry->{'P'}});
                        foreach my $tr_info (@{$trace_parent_call_loc{$entry->{'P'}}}) {
                          die "" if (not exists $funcs{$tr_info->{'PARENT'}}->{'CALLS'}->{$tr_info->{'LOC'}});
                          my $scan_func = $funcs{$tr_info->{'PARENT'}}->{'CALLS'}->{$tr_info->{'LOC'}}->{'CALL_TARGET'};
                          die "" if (not exists $funcs{$scan_func});
                          foreach my $idx2 (0 .. $#{$funcs{$scan_func}->{'SCALAR_ARGS'}}) {
                            my $arg = $funcs{$scan_func}->{'SCALAR_ARGS'}->[$idx2];
                            if ($arg->{'VAR_NAME'} eq $entry->{'RT'}) {
                              $real_target = $funcs{$tr_info->{'PARENT'}}->{'CALLS'}->{$tr_info->{'LOC'}}->{'CALL_ARGUMENTS'}->[$idx2];
                              if (not exists $funcs{$real_target}) {
                                my %info = ();
                                $info{'P'} = $tr_info->{'PARENT'};
                                $info{'PCL'} = $tr_info->{'LOC'};
                                $info{'RT'} = $real_target;
                                push @trace_real_target, \%info;
                              } else {
                                if (not exists $defined_func{$real_target}) {
                                  push @new_call_stack, $real_target;
                                  my %p_info = ();
                                  $defined_func{$real_target} = \%p_info;
                                  if (exists $funcs{$real_target}->{'IS_FOREIGN'}) {
                                    $has_foreign_call = 1;
                                  }
                                }
                                my $current_pi = $pi."_".$c."_loc$e";
                                my @label_info = ();
                                foreach my $elem (@{$defined_func{$c}->{$pi}}) {
                                  push @label_info, $elem;
                                }
                                my %entry_info = ();
                                $entry_info{'FUNC'} = $c;
                                $entry_info{'LOC'} = $e;
                                push @label_info, \%entry_info;
                                $defined_func{$real_target}->{$current_pi} = \@label_info;
                                # FIXME: simplify duplicated mark actions
                                if (exists $funcs{$real_target}->{'IS_FOREIGN'}) {
                                  foreach my $i (@label_info) {
                                    $funcs{$i->{'FUNC'}}->{'IS_FOREIGN'} = 1;
                                  }
                                }
                              }
                            }
                          }
                        }
                      }
                    } else {
                      if (not exists $defined_func{$real_target}) {
                        push @new_call_stack, $real_target;
                        my %p_info = ();
                        $defined_func{$real_target} = \%p_info;
                        if (exists $funcs{$real_target}->{'IS_FOREIGN'}) {
                          $has_foreign_call = 1;
                        }
                      }
                      my $current_pi = $pi."_".$c."_loc$e";
                      my @label_info = ();
                      foreach my $elem (@{$defined_func{$c}->{$pi}}) {
                        push @label_info, $elem;
                      }
                      my %entry_info = ();
                      $entry_info{'FUNC'} = $c;
                      $entry_info{'LOC'} = $e;
                      push @label_info, \%entry_info;
                      $defined_func{$real_target}->{$current_pi} = \@label_info;
                      # FIXME: simplify duplicated mark actions
                      if (exists $funcs{$real_target}->{'IS_FOREIGN'}) {
                        foreach my $i (@label_info) {
                          $funcs{$i->{'FUNC'}}->{'IS_FOREIGN'} = 1;
                        }
                      }
                    }
                  }
                  last;
                }
              }
            }
            if (!$is_param) {
              $foreign_calls{$call_target} = &get_func_return_type($call_target);
            }
          }
        }
      }
    }
    @sub_call_stack = @new_call_stack;
  }

  # Update REG references
  foreach my $sf (sort {$a cmp $b} keys %defined_func) {
    &add_reg_references_on_execution_path($sf, \%defined_func);
  }

  # Standalone references to cc_src/cc_op/REG need pass through all intermediate function calls
  foreach my $sf (sort {$a cmp $b} keys %defined_func) {
    &populate_additional_arguments_on_execution_path($sf, \%defined_func);
  }

  #if ($has_foreign_call) {
  #  print "$f\n";
  #}

  # Generate function
  open OUT, "> $path/$f.c" or die "Cannot open $path/$f.c for write!\n";
  # Peephole: function pointer typedefs are carried over from the input in
  # $blank_info, so they have not gone through the qemuaot ABI rewrite that
  # collect_func_args() applies to every generated function.  The background
  # text and the typedef -> concrete function mapping were precomputed once
  # above; only the IS_FOREIGN-dependent ABI tail is decided here.
  print OUT &render_patched_blank()."\n\n";
  print OUT<<EOF;

// QEMU_HELPER_BEGIN
typedef unsigned short __attribute__((__vector_size__(16))) v8ushort;
typedef unsigned char __attribute__((__vector_size__(16))) v16uchar;
typedef unsigned int __attribute__((__vector_size__(16))) v4uint;
typedef unsigned long __attribute__((__vector_size__(16))) v2ulong;

typedef unsigned short __attribute__((__vector_size__(32))) v16ushort;
typedef unsigned char __attribute__((__vector_size__(32))) v32uchar;
typedef unsigned int __attribute__((__vector_size__(32))) v8uint;
typedef unsigned long __attribute__((__vector_size__(32))) v4ulong;

extern int stress_exception;

static __attribute__((qemuaot)) inline CPUArchState *cpu_env(CPUState *cpu)
{

    return (CPUArchState *)(cpu + 1);
}

EOF
  my %foreign_types = ();
  foreach my $ff (keys %foreign_calls) {
    my $type_name = $foreign_calls{$ff};
    $type_name =~ s/\s+/_/g;
    $foreign_types{$foreign_calls{$ff}} = $type_name;
  }
  print OUT "typedef __attribute__((qemuaot)) void (*FUNC_NORMAL_RET)(";
  foreach my $idx (0 .. $#qemuaot_gp_params) {
    my $p = $qemuaot_gp_params[$idx];
    if ($idx != $#qemuaot_gp_params) {
      print OUT "$qemuaot_gp_params_map{$p} $p, ";
    } else {
      print OUT "$qemuaot_gp_params_map{$p} $p ";
    }
  }
  print OUT "$qemuaot_vec_declare, ".$qemuaot_gp_params_map{"cpu_param"}." cpu_param";
  if ($funcs{$f}->{'FUNC_TYPE'} ne "void") {
    print OUT ", $funcs{$f}->{'FUNC_TYPE'} ret_val";
  }
  print OUT ");\n";
  if (keys %foreign_types > 0) {
    print OUT "typedef __attribute__((qemuaot,noreturn)) void (*FUNC_EXCEPTION_RET)(";
    foreach my $idx (0 .. $#qemuaot_gp_params) {
      my $p = $qemuaot_gp_params[$idx];
      if ($idx != $#qemuaot_gp_params) {
        print OUT "$qemuaot_gp_params_map{$p} $p, ";
      } else {
        print OUT "$qemuaot_gp_params_map{$p} $p ";
      }
    }
    print OUT "$qemuaot_vec_declare, ".$qemuaot_gp_params_map{"cpu_param"}." cpu_param";
    my $func_ptr = $funcs{$f};
    foreach my $si (@{$func_ptr->{'SCALAR_ARGS'}}) {
      print OUT ", $si->{'TYPE'} $si->{'VAR_NAME'}";
    }
    my $total_arg_cnt = $#{$func_ptr->{'SCALAR_ARGS'}} + 2;
    die "" if $total_arg_cnt > 6;
    print OUT ", unsigned long func_secondary);\n";
  }
  my %order_to_func = ();
  my %manual_inspect_cleanup_target = ();
  foreach my $sf (keys %defined_func) {
    die "$sf $f" if not exists $funcs{$sf}->{'FUNC_IDX'};
    $order_to_func{$funcs{$sf}->{'FUNC_IDX'}} = $sf;
    if (exists $funcs{$sf}->{'CLEANUP_TARGET'}) {
      foreach my $ct (keys %{$funcs{$sf}->{'CLEANUP_TARGET'}}) {
        if (exists $funcs{$ct}) {
          die "$ct $f" if not exists $funcs{$ct}->{'FUNC_IDX'};
          $order_to_func{$funcs{$ct}->{'FUNC_IDX'}} = $ct;
          $manual_inspect_cleanup_target{$ct} = 1;
        }
      }
    }
  }
  my @sorted_funcs = sort {$a <=> $b} keys %order_to_func;

  # "Directly or indirectly" == any function replicated into this helper's
  # generated C file reads the return address through the GCC builtins.  Only
  # then (and only on aarch64/riscv64, where $retaddr_asm is non-empty) does
  # HELPER_NAME get the link-register initialisation prolog.
  my $helper_retaddr_asm = "";
  if ($retaddr_asm ne "") {
    foreach my $emitted_func (values %order_to_func) {
      if (&func_reads_return_address($emitted_func)) {
        $helper_retaddr_asm = $retaddr_asm;
        last;
      }
    }
  }

  my @collected_funcs = ();
  my $func_declarations = "";
  foreach my $s (@sorted_funcs) {
    my $func_name = $order_to_func{$s};
    my $new_func = "";
    if (exists $manual_inspect_cleanup_target{$func_name}) {
      # ===NOTICE===
      # Since compiler requires that __attribute__((cleanup)) target function should take exactly one argument,
      # the trigger_exception hack is not working
      print "PLEASE MANUALLY INSPECT AND CHECK $func_name\n";
      $new_func = "static inline void __attribute__((qemuaot)) __attribute__((always_inline)) $func_name(void *unused)\n{}\n\n";
    } else {
      $new_func = &gen_replicated_func($func_name, \%defined_func, $f, \%foreign_calls, \%order_to_func, $helper_retaddr_asm);
    }
    die "" if (not exists $funcs{$func_name}->{'HEAD'});
    if ((not $funcs{$func_name}->{'HEAD'} =~ /HELPER_NAME/) and (not exists $manual_inspect_cleanup_target{$func_name})) {
      my $args = &collect_func_args($funcs{$func_name});
      $func_declarations = $func_declarations."$funcs{$func_name}->{'HEAD'}($args);\n";
    }
    push @collected_funcs, $new_func;
  }

  print OUT $func_declarations;

  foreach my $new_func (@collected_funcs) {
    print OUT "$new_func";
  }

  close OUT;

  # FIXME: do check EXCEPTION paths have all been covered
  my $check_body = "";
  my $check_on = 0;
  open IN, "< $path/$f.c" or die "Cannot open $path/$f.c for read!\n";
  while (<IN>) {
    my $line = $_;
    chomp($line);
    if ($line =~ /QEMU_HELPER_BEGIN/) {
      $check_on = 1;
    }
    if ($check_on) {
      $check_body = $check_body."$line\n";
    }
  }
  close IN;
  foreach my $ff (keys %foreign_calls) {
    die "DIE $ff" if $check_body =~ /([^a-zA-Z_0-9])${ff}([^a-zA-Z_0-9\)])/;
  }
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

sub GetText
{
  my ($posStart, $posEnd) = @_;
  my @sub_array = @file_content[$posStart..$posEnd];
  my $ret = join("", @sub_array);
  return $ret;
}

sub GetSymbol
{
  my ($str_array, $sym_start, $reverse) = @_;
  select()->flush();
  if ($reverse == 0) {
    while ($str_array->[$sym_start] eq "(") {
      $sym_start = $sym_start + 1;
    }
  } else {
    while ($str_array->[$sym_start] eq ")") {
      $sym_start = $sym_start - 1;
    }
  }
  my $sym_stop = $sym_start;
  die "" if (not($sym_stop >= 0 and $sym_stop <= $#{$str_array}));
  while (("a" le $str_array->[$sym_stop] and $str_array->[$sym_stop] le "z") or
        ("A" le $str_array->[$sym_stop] and $str_array->[$sym_stop] le "Z") or
        ("0" le $str_array->[$sym_stop] and $str_array->[$sym_stop] le "9") or
        $str_array->[$sym_stop] eq "_") {
    if ($reverse) {
      $sym_stop = $sym_stop - 1;
    } else {
      $sym_stop = $sym_stop + 1;
    }
    if ($sym_stop < 0 or $sym_stop > $#{$str_array}) {
      last;
    }
  }
  if ($reverse) {
    if ($sym_stop < $#{$str_array}) {
      $sym_stop = $sym_stop + 1;
    }
  } else {
    if ($sym_stop > 0) {
      $sym_stop = $sym_stop - 1;
    }
  }
  if ($reverse) {
    my $tmp = $sym_start;
    $sym_start = $sym_stop;
    $sym_stop = $tmp;
  }
  if ($sym_start > $sym_stop) {
    my $debug_info = join("", @{$str_array});
    die "Symbol not found at $debug_info:$sym_start-$sym_stop END:$#{$str_array}!\n";
  }
  my @sub_array = @{$str_array}[$sym_start..$sym_stop];
  my $sym = join("", @sub_array);
  return ($sym, $sym_start, $sym_stop);
}

sub GetContentWithArrayBound
{
  my ($sym_start) = @_;
  my $sym_stop = $sym_start;
  my $cnt = 1;
  while (1) {
    if ($file_content[$sym_stop] eq "[") {
      $cnt = $cnt + 1;
    } elsif ($file_content[$sym_stop] eq "]") {
      $cnt = $cnt - 1;
    }
    if ($cnt == 0) {
      last;
    }
    $sym_stop = $sym_stop + 1;
  }
  $sym_stop = $sym_stop - 1;
  my @sub_array = @file_content[$sym_start..$sym_stop];
  my $sym = join("", @sub_array);
  return ($sym, $sym_start, $sym_stop);
}

sub parse_func_head
{
  my ($func) = @_;
  my $env_type = "unsigned long";
  my $str = &GetText($func->{'FULL_START'}, $func->{'NAME_STOP'}, $ARGV[1]);
  $str = &mov_tail_attribute_to_head($str);
  my @chars = split(//, $str);
  my $idx = $#chars;
  my $paren_cnt = 0;
  while ($idx >= 0) {
    if ($chars[$idx] eq ")") {
      $paren_cnt = $paren_cnt + 1;
    } elsif ($chars[$idx] eq "(") {
      $paren_cnt = $paren_cnt - 1;
      if ($paren_cnt == 0) {
        last;
      }
    }
    $idx = $idx - 1;
  }
  my @slice_head = @chars[0..($idx-1)];
  my @slice_tail = @chars[$idx..$#chars];
  my $head = join("", @slice_head);
  my $func_type_info = $head;
  $func_type_info = &remove_attribute($func_type_info);
  $func_type_info =~ s/^\s*//;
  my $func_type = "NA";
  if (exists $template_helpers{$func->{'NAME'}}) {
    my @type_fields = split(/\s+/, $func_type_info);
    my @sub_type_fields = @type_fields[0..($#type_fields-1)];
    $func_type = join(" ", @sub_type_fields);
  }
  my $head_copy = $head;
  if (not $head_copy =~ /__attribute__\(\(always_inline\)\)/) {
    if (exists $noinline_helpers{$func->{'NAME'}}) {
      $head_copy = "__attribute__((noinline,weak)) ".$head_copy;
    } else {
      $head_copy = "__attribute__((always_inline,weak)) ".$head_copy;
    }
    # disable inline for debug
    #$head_copy = "__attribute__((noinline,weak)) ".$head_copy;
  } elsif (not $head_copy =~ /__attribute__\(\(weak\)\)/) {
    $head_copy = "__attribute__((weak)) ".$head_copy;
  }
  $head_copy =~ s/__attribute__\(\(target\(\"\+crypto\"\)\)\)//g;
  $head_copy =~ s/__attribute__\s*\(\s*\(\s*noinline\s*\)\s*\)//g;
  if (not exists $template_helpers{$func->{'NAME'}}) {
    if ($head_copy =~ /static\s+/) {
      $head_copy =~ s/static\s+//;
    }
  } else {
    $head_copy =~ s/$func->{'NAME'}/HELPER_NAME/;
  }
  $head_copy = "__attribute__((qemuaot)) ".$head_copy;
  $head =~ s/\n/ /g;
  $head =~ s/\s*$//;
  @slice_head = split(//, $head);
  my ($sym, $sym_start, $sym_stop) = &GetSymbol(\@slice_head, $#slice_head, 1);
  $sym_start = $sym_start - 1;
  while ($slice_head[$sym_start] eq " " or $slice_head[$sym_start] eq "*") {
    $sym_start = $sym_start - 1;
  }
  my @sub_slice = @slice_head[0..$sym_start];
  $head = join("", @sub_slice);
  if ($head =~ /\)$/) {
    $head = &mov_tail_attribute_to_head($head);
  }
  @slice_head = split(//, $head);
  $sym_start = $#slice_head;
  while ($slice_head[$sym_start] eq " " or $slice_head[$sym_start] eq "*") {
    $sym_start = $sym_start - 1;
  }
  ($sym, $sym_start, $sym_stop) = &GetSymbol(\@slice_head, $sym_start, 1);
  my %ret128_info = ();
  if ($sym =~ /128/) {
    $ret128_info{'RETURN128'} = $sym;
    $head_copy =~ s/$sym/v2ulong/;
  } else {
    $ret128_info{'RETURN128'} = "";
  }
  my $tail = join("", @slice_tail);
  $tail =~ s/^\(\s*//;
  $tail =~ s/\s*\)\s*$//;
  $tail =~ s/,\s*\.\.\.$//;
  $tail =~ s/\s*$//;
  my $pure_arg_info = $tail;
  if ($tail ne "void") {
    my @fields = split(/,/, $tail);
    my @scalar = ();
    my @vector = ();
    foreach my $i (0 .. $#fields) {
      $fields[$i] =~ s/^\s*//;
      $fields[$i] =~ s/\s*$//;
      my @sub_fields = split(/\s+/, $fields[$i]);
      my %info = ();
      die "$str" if @sub_fields == 1;
      my $type = "";
      foreach my $idx (0 .. $#sub_fields-1) {
        if ($type eq "") {
          $type = $sub_fields[$idx];
        } else {
          $type = $type." ".$sub_fields[$idx];
        }
      }
      my $var = $sub_fields[$#sub_fields];
      if ($var =~ /^([\*]+)/) {
        $type = $type." ".$1;
        $var =~ s/^[\*]+//;
      }
      $var =~ s/\s*$//;
      $var =~ s/^\s*//;
      $info{'TYPE'} = $type;
      $info{'VAR_NAME'} = $var;
      $info{'IDX'} = $i;
      # Drop env from arguments
      if ($var eq "env") {
        $env_type = $type;
        next;
      }
      if ($type eq "ZMMReg *") {
        push @vector, \%info;
      } else {
        push @scalar, \%info;
      }
    }
    return ($head_copy, \@scalar, \@vector, $pure_arg_info, \%ret128_info, $env_type, $func_type);
  } else {
    my @empty = ();
    return ($head_copy, \@empty, \@empty, $pure_arg_info, \%ret128_info, $env_type, $func_type);
  }
}

sub mov_tail_attribute_to_head
{
  my ($str) = @_;
  while (1) {
    my @chars = split(//, $str);
    my $idx = $#chars;
    my $paren_cnt = 0;
    while ($idx >= 0) {
      if ($chars[$idx] eq ")") {
        $paren_cnt = $paren_cnt + 1;
      } elsif ($chars[$idx] eq "(") {
        $paren_cnt = $paren_cnt - 1;
        if ($paren_cnt == 0) {
          last;
        }
      }
      $idx = $idx - 1;
    }
    $idx = $idx - 1;
    while ($chars[$idx] eq " ") {
      $idx = $idx - 1;
    }
    my ($sym, $sym_start, $sym_stop) = &GetSymbol(\@chars, $idx, 1);
    if (not $sym =~ /_*attribute_*/) {
      last;
    } else {
      my @head = @chars[0..($sym_start-1)];
      my @tail = @chars[$sym_start..$#chars];
      my $head_str = join("", @head);
      $head_str =~ s/\s*$//;
      my $tail_str = join("", @tail);
      $str = $tail_str." ".$head_str;
      if (not $str =~ /\)$/) {
        last;
      }
    }
  }
  return $str;
}

sub remove_single_attribute
{
  my ($str) = @_;
  while ($str =~ /^\s*__attribute__/) {
    my @chars = split(//, $str);
    my $idx = 0;
    my $paren_cnt = 0;
    while ($idx <= $#chars) {
      if ($chars[$idx] eq ")") {
        $paren_cnt = $paren_cnt - 1;
        if ($paren_cnt == 0) {
          last;
        }
      } elsif ($chars[$idx] eq "(") {
        $paren_cnt = $paren_cnt + 1;
      }
      $idx = $idx + 1;
    }
    $idx = $idx + 1;
    my @sub_chars = @chars[$idx..$#chars];
    $str = join("", @sub_chars);
    $str =~ s/^\s+//;
  }
  return $str;
}

sub remove_attribute
{
  my ($str) = @_;
  my @fields = split(/__attribute__/, $str);
  my $out = $fields[0];
  foreach my $i (1 .. $#fields) {
    my $input = "__attribute__".$fields[$i];
    my $single_out = &remove_single_attribute($input);
    $out = $out.$single_out;
  }
  return $out;
}

sub get_vec_arg_idx
{
  my ($func_ptr, $vec_sym) = @_;
  foreach my $idx (0 .. $#{$func_ptr->{'VECTOR_ARGS'}}) {
    if ($func_ptr->{'VECTOR_ARGS'}->[$idx]->{'VAR_NAME'} eq $vec_sym) {
      return $idx;
    }
  }
  return -1;
}

sub get_scalar_arg_idx
{
  my ($func_ptr, $scalar_sym) = @_;
  foreach my $idx (0 .. $#{$func_ptr->{'SCALAR_ARGS'}}) {
    if ($func_ptr->{'SCALAR_ARGS'}->[$idx]->{'VAR_NAME'} eq $scalar_sym) {
      return $idx;
    }
  }
  return -1;
}

sub gen_replicated_func
{
  my ($target_func, $func_replicate_info, $exception_exit, $fc, $order_to_func,
      $retaddr_asm_snippet) = @_;
  my $new_func = "";

  # Put the arch-specific link-register initialisation at the very beginning
  # of HELPER_NAME: immediately after its opening brace, before the context
  # backups and the HELPER_COUNTERS block.  Restrict it to the root helper so
  # the replicated (_<path>) variants keep their original bodies.
  my $prepend_retaddr_asm = sub {
    my ($body, $is_root_helper) = @_;
    return $body if not defined $retaddr_asm_snippet
                 or $retaddr_asm_snippet eq ""
                 or not $is_root_helper;
    return $body if not $body =~ /\A\{\n/;
    $body =~ s/\A\{\n/\{\n$retaddr_asm_snippet/;
    return $body;
  };

  if ($funcs{$target_func}->{'DO_EXPAND'} == 0) {
    die "" if not exists $func_replicate_info->{$target_func};
    die "" if keys %{$func_replicate_info->{$target_func}} == 0;
    my $new_head = $funcs{$target_func}->{'HEAD'};
    my $args = &collect_func_args($funcs{$target_func});
    my $current_func = $new_head."($args)\n";
    if ($funcs{$target_func}->{'HELPER_INTERFACE'}) {
      foreach my $vec_idx (0..$#{$funcs{$target_func}->{'VECTOR_ARGS'}}) {
        my $arg_entry = $funcs{$target_func}->{'VECTOR_ARGS'}->[$vec_idx];
        if ($funcs{$target_func}->{'YMM_FLAG'} eq "_YMM") {
          $current_func = $current_func."#define $arg_entry->{'VAR_NAME'}x VEC${vec_idx}X\n";
          $current_func = $current_func."#define $arg_entry->{'VAR_NAME'}y VEC${vec_idx}Y\n";
        } else {
          $current_func = $current_func."#define $arg_entry->{'VAR_NAME'} VEC$vec_idx\n";
        }
      }
    }
    my %empty = ();
    my @pis = keys %{$func_replicate_info->{$target_func}};
    if ($target_func eq $exception_exit) {
      &gen_restore_info($target_func, $order_to_func);
    }
    my $new_func_body = &get_func_body($funcs{$target_func}, $pis[0], \%empty, $exception_exit, $fc);
    if ($target_func eq $exception_exit) {
      $new_func_body = &add_context_backup($new_func_body, $target_func, $order_to_func);
    }
    $new_func_body = $prepend_retaddr_asm->(
        $new_func_body,
        ($target_func eq $exception_exit
         and $funcs{$target_func}->{'HELPER_INTERFACE'}));
    $current_func = $current_func.$new_func_body."\n";
    if ($funcs{$target_func}->{'HELPER_INTERFACE'}) {
      foreach my $vec_idx (0..$#{$funcs{$target_func}->{'VECTOR_ARGS'}}) {
        my $arg_entry = $funcs{$target_func}->{'VECTOR_ARGS'}->[$vec_idx];
        if ($funcs{$target_func}->{'YMM_FLAG'} eq "_YMM") {
          $current_func = $current_func."#undef $arg_entry->{'VAR_NAME'}x\n";
          $current_func = $current_func."#undef $arg_entry->{'VAR_NAME'}y\n";
        } else {
          $current_func = $current_func."#undef $arg_entry->{'VAR_NAME'}\n";
        }
      }
    }
    $new_func = $new_func.$current_func;
    $new_func = $new_func."\n";
  } else {
    my %pi_info = ();
    foreach my $pi (sort {$a cmp $b} keys %{$func_replicate_info->{$target_func}}) {
      my @input_arg_vec_idx = ();
      $pi_info{$pi} = \@input_arg_vec_idx;
      if ($pi eq "ROOT") {
        foreach my $idx (0 .. $#{$funcs{$target_func}->{'VECTOR_ARGS'}}) {
          push @{$pi_info{$pi}}, $idx;
        }
      } else {
        # Figure out vector argument mapping
        foreach my $i (@{$func_replicate_info->{$target_func}->{$pi}}) {
          die "" if not exists $funcs{$i->{'FUNC'}};
          die "" if not exists $funcs{$i->{'FUNC'}}->{'CALLS'}->{$i->{'LOC'}};
          if (@{$pi_info{$pi}} == 0) {
            foreach my $vi (0 .. $#{$funcs{$func_replicate_info->{$target_func}->{$pi}->[0]->{'FUNC'}}->{'VECTOR_ARGS'}}) {
              push @{$pi_info{$pi}}, $vi;
            }
          }
          if (@{$funcs{$i->{'FUNC'}}->{'CALLS'}->{$i->{'LOC'}}->{'CALLER_ARG_VECTORS'}} == 0) {
            last;
          }
          my $target_func = $funcs{$i->{'FUNC'}}->{'CALLS'}->{$i->{'LOC'}}->{'CALL_TARGET'};
          my @target_args = ();
          foreach my $ti (@{$funcs{$i->{'FUNC'}}->{'CALLS'}->{$i->{'LOC'}}->{'CALLER_ARG_VECTORS'}}) {
            die "" if ($ti < 0 or $ti > $#{$pi_info{$pi}});
            push @target_args, $pi_info{$pi}->[$ti];
          }
          die "" if @target_args == 0;
          $pi_info{$pi} = \@target_args;
        }
      }
      die "" if $#{$pi_info{$pi}} == -1;
      my $new_head = $funcs{$target_func}->{'HEAD'};
      #die "" if not $new_head =~ /$funcs{$target_func}->{'NAME'}$/;
      if ($pi ne "ROOT") {
        $new_head = $new_head."_".$pi;
      }
      my $args = &collect_func_args($funcs{$target_func});
      my $current_func = $new_head."($args)\n";
      # Define arguments
      my %macro_def = ();
      foreach my $var (@{$funcs{$target_func}->{'EXPAND_FACTORS'}}) {
        my $scalar_idx = &get_scalar_arg_idx($funcs{$target_func}, $var);
        die "" if $scalar_idx == -1;
        die "" if $#{$func_replicate_info->{$target_func}->{$pi}} == -1;
        my $in = $func_replicate_info->{$target_func}->{$pi}->[$#{$func_replicate_info->{$target_func}->{$pi}}];
        $macro_def{$var} = $funcs{$in->{'FUNC'}}->{'CALLS'}->{$in->{'LOC'}}->{'SCALAR_CALL_ARGS'}->[$scalar_idx];
      }
      if ($funcs{$target_func}->{'HELPER_INTERFACE'}) {
        foreach my $vec_idx (0..$#{$funcs{$target_func}->{'VECTOR_ARGS'}}) {
          my $arg_entry = $funcs{$target_func}->{'VECTOR_ARGS'}->[$vec_idx];
          if ($funcs{$target_func}->{'YMM_FLAG'} eq "_YMM") {
            $current_func = $current_func."#define $arg_entry->{'VAR_NAME'}x VEC${vec_idx}X\n";
            $current_func = $current_func."#define $arg_entry->{'VAR_NAME'}y VEC${vec_idx}Y\n";
          } else {
            $current_func = $current_func."#define $arg_entry->{'VAR_NAME'} VEC$vec_idx\n";
          }
        }
      }
      if ($target_func eq $exception_exit) {
        &gen_restore_info($target_func, $order_to_func);
      }
      my $new_func_body = &get_func_body($funcs{$target_func}, $pi, \%macro_def, $exception_exit, $fc);
      if ($target_func eq $exception_exit) {
        $new_func_body = &add_context_backup($new_func_body, $order_to_func);
      }
      $new_func_body = $prepend_retaddr_asm->(
          $new_func_body,
          ($pi eq "ROOT" and $target_func eq $exception_exit
           and $funcs{$target_func}->{'HELPER_INTERFACE'}));
      $current_func = $current_func.$new_func_body."\n";
      $new_func = $new_func.$current_func;
      # Un-define arguments
      if ($funcs{$target_func}->{'HELPER_INTERFACE'}) {
        foreach my $vec_idx (0..$#{$funcs{$target_func}->{'VECTOR_ARGS'}}) {
          my $arg_entry = $funcs{$target_func}->{'VECTOR_ARGS'}->[$vec_idx];
          if ($funcs{$target_func}->{'YMM_FLAG'} eq "_YMM") {
            $current_func = $current_func."#undef $arg_entry->{'VAR_NAME'}x\n";
            $current_func = $current_func."#undef $arg_entry->{'VAR_NAME'}y\n";
          } else {
            $current_func = $current_func."#undef $arg_entry->{'VAR_NAME'}\n";
          }
        }
      }
      $new_func = $new_func."\n";
    }
  }
  return $new_func;
}

sub gen_restore_info
{
  my ($target_func, $order_to_func) = @_;
  my %backups = ();
  my %restore_info = ();
  my $need_env = 0;
  foreach my $ok (keys %{$order_to_func}) {
    foreach my $bv (keys %{$funcs{$order_to_func->{$ok}}->{'ENVVAR_AND_VECTORS'}}) {
      $backups{$bv} = 1;
      if ($bv =~ /^env/) {
        $need_env = 1;
      }
    }
  }
  foreach my $bk (keys %backups) {
    if ($bk =~ /^xmm/) {
      # This case only appears in helper_pcmpestrm_xmm/helper_pcmpistrm_xmm
      $restore_info{"backup_$bk"} = $bk;
    } else {
      die "$bk" if (not exists $qemuaot_gp_params_map{$bk});
      my $var_name = $bk;
      if ($var_name =~ /^env/) {
        my $short_name = $var_name;
        $short_name =~ s/^env\-\>//;
        $restore_info{"backup_$short_name"} = $bk;
      } else {
        $restore_info{"backup_$var_name"} = $bk;
      }
    }
  }
  if (exists $funcs{$target_func}->{'IS_FOREIGN'}) {
    foreach my $v (@{$funcs{$target_func}->{'VECTOR_ARGS'}}) {
      if ($funcs{$target_func}->{'YMM_FLAG'} eq "_YMM") {
        $restore_info{"backup_$v->{'VAR_NAME'}x"} = "$v->{'VAR_NAME'}x";
        $restore_info{"backup_$v->{'VAR_NAME'}y"} = "$v->{'VAR_NAME'}y";
      } else {
        $restore_info{"backup_$v->{'VAR_NAME'}"} = $v->{'VAR_NAME'};
      }
    }
  }
  $funcs{$target_func}->{'RESTORE_INFO'} = \%restore_info;
}

sub add_context_backup
{
  my ($new_func_body, $target_func, $order_to_func) = @_;
  my %backups = ();
  my $need_env = 0;
  foreach my $ok (keys %{$order_to_func}) {
    foreach my $bv (keys %{$funcs{$order_to_func->{$ok}}->{'ENVVAR_AND_VECTORS'}}) {
      $backups{$bv} = 1;
      if ($bv =~ /^env/) {
        $need_env = 1;
      }
    }
  }
  my $backup_vars = "";
  if (exists $funcs{$target_func}->{'IS_FOREIGN'}) {
    $backup_vars = $backup_vars."int trigger_exception = 0;\n";
  }
  if ($need_env or exists $funcs{$target_func}->{'DO_DEFINE_ENV'}) {
    $backup_vars = $backup_vars."CPUX86State *env = cpu_env(cpu_param);\n";
  }
  foreach my $bk (sort {$a cmp $b} keys %backups) {
    if ($bk =~ /^xmm/) {
      # This case only appears in helper_pcmpestrm_xmm/helper_pcmpistrm_xmm
      $backup_vars = $backup_vars."v2ulong backup_$bk = $bk;\n";
    } else {
      die "$bk" if (not exists $qemuaot_gp_params_map{$bk});
      my $var_name = $bk;
      $var_name =~ s/^env\-\>//;
      my $type_info = "";
      if (exists $qemuaot_gp_params_map{$bk}) {
        $type_info = $qemuaot_gp_params_map{$bk};
      } elsif ($bk eq "env->cc_op") {
        $type_info = "unsigned int";
      } elsif ($bk eq "env->cc_src") {
        $type_info = "unsigned long";
      } elsif ($bk eq "env->cc_dst") {
        $type_info = "unsigned long";
      } else {
        die "";
      }
      $backup_vars = $backup_vars."$type_info backup_$var_name = $bk;\n";
    }
  }
  if (exists $funcs{$target_func}->{'IS_FOREIGN'}) {
    foreach my $v (@{$funcs{$target_func}->{'VECTOR_ARGS'}}) {
      if ($funcs{$target_func}->{'YMM_FLAG'} eq "_YMM") {
        $backup_vars = $backup_vars."v2ulong backup_$v->{'VAR_NAME'}x = $v->{'VAR_NAME'}x;\n";
        $backup_vars = $backup_vars."v2ulong backup_$v->{'VAR_NAME'}y = $v->{'VAR_NAME'}y;\n";
      } else {
        $backup_vars = $backup_vars."v2ulong backup_$v->{'VAR_NAME'} = $v->{'VAR_NAME'};\n";
      }
    }
  }
  foreach my $si (@{$funcs{$target_func}->{'SCALAR_ARGS'}}) {
    $backup_vars = $backup_vars."$si->{'TYPE'} backup_$si->{'VAR_NAME'} = $si->{'VAR_NAME'};\n";
  }
  $backup_vars = $backup_vars."\n";
  $new_func_body =~ s/^\{/\{\n$backup_vars/;
  return $new_func_body;
}

sub get_statements
{
  my ($func_ptr, $begin, $end, $epilog, $pi, $md, $exception_exit, $fc) = @_;

  my %events = ();
  foreach my $e (keys %{$func_ptr->{'CALLS'}}) {
    if ($e >= $begin and $e < $end) {
      $events{$e} = 1;
    }
  }
  foreach my $e (keys %{$func_ptr->{'VEC'}}) {
    if ($e >= $begin and $e < $end) {
      $events{$e} = 1;
    }
  }
  foreach my $e (keys %{$func_ptr->{'VEC_VAR'}}) {
    if ($e >= $begin and $e < $end) {
      $events{$e} = 1;
    }
  }
  foreach my $e (keys %{$func_ptr->{'ENV'}}) {
    if ($e >= $begin and $e < $end) {
      $events{$e} = 1;
    }
  }
  foreach my $e (keys %{$func_ptr->{'VEC_ASSIGN'}}) {
    if ($e >= $begin and $e < $end) {
      $events{$e} = 1;
    }
  }
  foreach my $e (keys %{$func_ptr->{'VECX'}}) {
    if ($e >= $begin and $e < $end) {
      if ($func_ptr->{'YMM_FLAG'} eq "_YMM") {
        $events{$func_ptr->{'VECX'}->{$e}->{'YMM_START'}} = 1;
        # Dirty hack to add this event for later check
        $func_ptr->{'VECX'}->{$func_ptr->{'VECX'}->{$e}->{'YMM_START'}} = $func_ptr->{'VECX'}->{$e};
      } else {
        $events{$func_ptr->{'VECX'}->{$e}->{'START'}} = 1;
      }
    }
  }
  foreach my $e (keys %{$func_ptr->{'RETURNS'}}) {
    if ($e >= $begin and $e < $end) {
      if ($func_ptr->{'RETURNS'}->{$e}->{'TYPE'} eq "RETURN_EXPR") {
        $events{$e} = 1;
      }
    }
  }
  if ($func_ptr->{'HELPER_INTERFACE'}) {
    foreach my $e (keys %{$func_ptr->{'RETURNS'}}) {
      if ($e >= $begin and $e < $end) {
        $events{$e} = 1;
      }
    }
  }
  my @sorted_events = sort {$a <=> $b} keys %events;
  my $current_pos = $begin;
  my $body = "";

  # A function whose return type contains "128" is rewritten to return
  # v2ulong.  get_statements() inserts "(v2ulong)(__uint128_t)" before the
  # return expression; that cast must apply to the WHOLE expression, so it
  # is emitted as "(v2ulong)(__uint128_t)( ... )".  $pending_128_close is
  # the source offset just after the expression where the closing ")" goes.
  # Without it, C precedence binds the cast to the first operand only:
  #   (v2ulong)(__uint128_t)(__uint128_t)hi << 64 | lo   (wrong)
  my $pending_128_close;
  my $flush_128_close = sub {
    return if not defined $pending_128_close;
    my $close_at = $pending_128_close;
    die "128-bit return expression overrun: "
       ."current_pos=$current_pos close_at=$close_at\n"
        if $current_pos > $close_at;
    if ($current_pos < $close_at) {
      $body = $body.&GetText($current_pos, $close_at - 1);
    }
    $body = $body.")";
    $current_pos = $close_at;
    undef $pending_128_close;
  };

  foreach my $e_idx (0 .. $#sorted_events) {
    my $e = $sorted_events[$e_idx];
    # If the next event starts after a pending 128-bit return expression,
    # close that expression's parentheses before emitting any further text.
    if (defined $pending_128_close and $e > $pending_128_close) {
      $flush_128_close->();
    }
    if ($e < $current_pos) {
      next;
    }
    if ($e != $current_pos) {
      my $txt = &GetText($current_pos, ($e - 1));
      $body = $body.$txt;
    }
    if (exists $func_ptr->{'CALLS'}->{$e}) {
      my $call_target = $func_ptr->{'CALLS'}->{$e}->{'CALL_TARGET'};
      # Hack to remove atomic_trace_rmw_post
      if ($call_target eq "atomic_trace_rmw_post") {
        # Add void to cancel tail semi-colon
        $body = $body."void";
        $current_pos = $func_ptr->{'CALLS'}->{$e}->{'PAREN_STOP'} + 1;
      } elsif (not exists $funcs{$call_target}) {
        if (&FuncNameIsForeign($call_target)) {
          # Skip if the call target is a function pointer parameter of the current function
          my $is_param = 0;
          foreach my $arg (@{$func_ptr->{'SCALAR_ARGS'}}) {
            if ($arg->{'VAR_NAME'} eq $call_target) {
              $is_param = 1;
              last;
            }
          }
          if ($is_param) {
            # The function pointer typedef was rewritten with the qemuaot ABI
            # tail, so the call must pass those extra arguments too.
            $body = $body . &patch_indirect_call($func_ptr, $func_ptr->{'CALLS'}->{$e});
            $current_pos = $func_ptr->{'CALLS'}->{$e}->{'PAREN_STOP'} + 1;
          } else {
            die "$call_target" if not exists $fc->{$call_target};
            my $type_name = $fc->{$call_target};
            $type_name =~ s/\s+/_/g;
            if ($func_ptr->{'HELPER_INTERFACE'}) {
              #$body = $body."($type_name)(trigger_exception = 1)";
              # Do immediately return for div family
              $body = $body."do {\n";
              foreach my $rk (sort {$a cmp $b} keys %{$func_ptr->{'RESTORE_INFO'}}) {
                $body = $body."  $func_ptr->{'RESTORE_INFO'}->{$rk} = $rk;\n";
              }
              $body = $body."  return ((FUNC_EXCEPTION_RET)exception_return)(";
              foreach my $p (@qemuaot_gp_params) {
                $body = $body."$p, ";
              }
              $body =~ s/,\s+$/ /;
              $body = $body.$qemuaot_vec_invoke.", cpu_param";
              foreach my $si (@{$func_ptr->{'SCALAR_ARGS'}}) {
                $body = $body.", backup_$si->{'VAR_NAME'}";
              }
              my $total_arg_cnt = $#{$func_ptr->{'SCALAR_ARGS'}} + 2;
              die "" if $total_arg_cnt > 6;
              $body = $body.", (unsigned long)normal_return);\n";
              $body = $body."} while(0)\n";
            } else {
              $body = $body."($type_name)(*trigger_exception_ptr = 1)";
            }
            print "Exception due to: $call_target - $func_ptr->{'NAME'} - $exception_exit\n";
            $current_pos = $func_ptr->{'CALLS'}->{$e}->{'PAREN_STOP'} + 1;
          }
        } else {
          $current_pos = $e;
        }
      } else {
        if ($funcs{$call_target}->{'128'}->{'RETURN128'} ne "") {
          $body = $body."($funcs{$call_target}->{'128'}->{'RETURN128'})";
        }
        my $call_txt = &update_func_call($func_ptr, $e, $funcs{$call_target}, $pi, $fc, $exception_exit, $md, $epilog);
        $body = $body.$call_txt;
        $current_pos = $func_ptr->{'CALLS'}->{$e}->{'PAREN_STOP'} + 1;
      }
    } elsif (exists $func_ptr->{'VEC'}->{$e}) {
      if ($func_ptr->{'VEC'}->{$e}->{'FROM_PARAM'}) {
        if ($func_ptr->{'HELPER_INTERFACE'}) {
          $body = $body."(($VecCodeToCType{$func_ptr->{'VEC'}->{$e}->{'TYPE'}.$func_ptr->{'YMM_FLAG'}})$func_ptr->{'VECTOR_ARGS'}->[$func_ptr->{'VEC'}->{$e}->{'VAR'}]->{'VAR_NAME'})";
        } else {
          $body = $body."(($VecCodeToCType{$func_ptr->{'VEC'}->{$e}->{'TYPE'}.$func_ptr->{'YMM_FLAG'}})(*$func_ptr->{'VECTOR_ARGS'}->[$func_ptr->{'VEC'}->{$e}->{'VAR'}]->{'VAR_NAME'}))";
        }
        $current_pos = $func_ptr->{'VEC'}->{$e}->{'STOP'} + 1;
      } else {
        $body = $body."(($VecCodeToCType{$func_ptr->{'VEC'}->{$e}->{'TYPE'}.$func_ptr->{'YMM_FLAG'}})$func_ptr->{'VEC'}->{$e}->{'VAR'})";
        $current_pos = $func_ptr->{'VEC'}->{$e}->{'STOP'} + 1;
      }
    } elsif (exists $func_ptr->{'VEC_VAR'}->{$e}) {
      # This case only applies on helper_aeskeygenassist_xmm
      my $entry = $func_ptr->{'VEC_VAR'}->{$e};
      if ($func_ptr->{'HELPER_INTERFACE'}) {
        $body = $body."v2ulong ".$entry->{'SYM'}." = ".$func_ptr->{'VECTOR_ARGS'}->[$entry->{'VEC_ARG_IDX'}]->{'VAR_NAME'};
      } else {
        $body = $body."v2ulong ".$entry->{'SYM'}." = *".$func_ptr->{'VECTOR_ARGS'}->[$entry->{'VEC_ARG_IDX'}]->{'VAR_NAME'};
      }
      $current_pos = $entry->{'STOP'} + 1;
    } elsif (exists $func_ptr->{'ENV'}->{$e}) {
      my $entry = $func_ptr->{'ENV'}->{$e};
      if ($entry->{'GET_ADDRESS'}) {
        $current_pos = $e;
      } else {
        my $new_var = &replace_env_var($entry, $md, $func_ptr);
        if ($new_var ne "") {
          $body = $body.$new_var;
          $current_pos = $entry->{'STOP'} + 1;
        } else {
          $current_pos = $e;
        }
      }
    } elsif (exists $func_ptr->{'VEC_ASSIGN'}->{$e}) {
      my $vec_entry = $func_ptr->{'VEC_ASSIGN'}->{$e}->{'VEC_INFO'};
      my $vec_var = "";
      if ($vec_entry->{'FROM_PARAM'}) {
        if ($func_ptr->{'HELPER_INTERFACE'}) {
          $vec_var = $func_ptr->{'VECTOR_ARGS'}->[$vec_entry->{'VAR'}]->{'VAR_NAME'};
        } else {
          $vec_var = "(*".$func_ptr->{'VECTOR_ARGS'}->[$vec_entry->{'VAR'}]->{'VAR_NAME'}.")";
        }
      } else {
        $vec_var = $vec_entry->{'VAR'};
      }
      if ($vec_entry->{'TYPE'} eq "VecQ") {
        $body = $body.$vec_var;
        $current_pos = $vec_entry->{'STOP'} + 1;
      } else {
        $body = $body."{\n";
        $body = $body."$VecCodeToCType{$vec_entry->{'TYPE'}.$func_ptr->{'YMM_FLAG'}} vec_assign_tmp = ($VecCodeToCType{$vec_entry->{'TYPE'}.$func_ptr->{'YMM_FLAG'}})$vec_var;\n";
        $body = $body."vec_assign_tmp[".$vec_entry->{'DEF_SYM_INFO'}->[$#{$vec_entry->{'DEF_SYM_INFO'}}]->{'ARRAY_IDX'}."] ";
        my $sub_head = $func_ptr->{'VEC_ASSIGN'}->{$e}->{'ASSIGN_POS'};
        my $sub_current = $sub_head;
        while ($sub_current != $func_ptr->{'VEC_ASSIGN'}->{$e}->{'SEMI_POS'}) {
          if (exists $func_ptr->{'CALLS'}->{$sub_current} and exists $funcs{$func_ptr->{'CALLS'}->{$sub_current}->{'CALL_TARGET'}}) {
            my $sub_str = &GetText($sub_head, ($sub_current-1));
            $body = $body.$sub_str;
            my $func_call_str = &update_func_call($func_ptr, $sub_current, $funcs{$func_ptr->{'CALLS'}->{$sub_current}->{'CALL_TARGET'}}, $pi, $fc, $exception_exit, $md, $epilog);
            $body = $body.$func_call_str;
            $sub_head = $func_ptr->{'CALLS'}->{$sub_current}->{'PAREN_STOP'} + 1;
            $sub_current = $sub_head;
          } elsif (exists $func_ptr->{'CALLS'}->{$sub_current} and &FuncNameIsForeign($func_ptr->{'CALLS'}->{$sub_current}->{'CALL_TARGET'})) {
            my $sub_str = &GetText($sub_head, ($sub_current-1));
            $body = $body.$sub_str;
            my $foreign_call = $func_ptr->{'CALLS'}->{$sub_current}->{'CALL_TARGET'};
            # Skip if the call target is a function pointer parameter of the current function
            my $is_param = 0;
            foreach my $arg (@{$func_ptr->{'SCALAR_ARGS'}}) {
                if ($arg->{'VAR_NAME'} eq $foreign_call) {
                    $is_param = 1;
                    last;
                }
            }
            if ($is_param) {
                # Same ABI tail fix as the main get_statements() branch.
                $body = $body.&patch_indirect_call($func_ptr, $func_ptr->{'CALLS'}->{$sub_current});
            } else {
                die "" if not exists $fc->{$foreign_call};
                if ($func_ptr->{'HELPER_INTERFACE'}) {
                    $body = $body."($fc->{$foreign_call})(trigger_exception = 1)";
                } else {
                    $body = $body."($fc->{$foreign_call})(*trigger_exception_ptr = 1)";
                }
                print "Exception due to: $foreign_call - $func_ptr->{'NAME'} - $exception_exit\n";
            }
            $sub_head = $func_ptr->{'CALLS'}->{$sub_current}->{'PAREN_STOP'} + 1;
            $sub_current = $sub_head;
          } elsif (exists $func_ptr->{'VEC'}->{$sub_current}) {
            my $sub_str = &GetText($sub_head, ($sub_current-1));
            $body = $body.$sub_str;
            if ($func_ptr->{'VEC'}->{$sub_current}->{'FROM_PARAM'}) {
              $body = $body."(($VecCodeToCType{$func_ptr->{'VEC'}->{$sub_current}->{'TYPE'}.$func_ptr->{'YMM_FLAG'}})$func_ptr->{'VECTOR_ARGS'}->[$func_ptr->{'VEC'}->{$sub_current}->{'VAR'}]->{'VAR_NAME'})";
            } else {
              $body = $body."(($VecCodeToCType{$func_ptr->{'VEC'}->{$sub_current}->{'TYPE'}.$func_ptr->{'YMM_FLAG'}})$func_ptr->{'VEC'}->{$sub_current}->{'VAR'})";
            }
            $sub_head = $func_ptr->{'VEC'}->{$sub_current}->{'STOP'} + 1;
            $sub_current = $sub_head;
          } else {
            $sub_current = $sub_current + 1;
          }
        }
        my $sub_str = &GetText($sub_head, $sub_current);
        $body = $body.$sub_str;
        $body = $body."\n$vec_var = (".$DefaultVectorCType{$func_ptr->{'YMM_FLAG'}}.")vec_assign_tmp;\n";
        $body = $body."}\n";
        $current_pos = $sub_current + 1;
      }
    } elsif (exists $func_ptr->{'VECX'}->{$e}) {
      if ($func_ptr->{'YMM_FLAG'} eq "_YMM") {
        $body = $body."($func_ptr->{'VECX'}->{$e}->{'YMM_IDX'} == 0 ? ($func_ptr->{'VECX'}->{$e}->{'YMM_EXPR'}x) : ($func_ptr->{'VECX'}->{$e}->{'YMM_EXPR'}y))";
      }
      $current_pos = $func_ptr->{'VECX'}->{$e}->{'STOP'} + 1;
    } elsif (exists $func_ptr->{'RETURNS'}->{$e}) {
      my $ret_info = $func_ptr->{'RETURNS'}->{$e};
      if ($func_ptr->{'128'}->{'RETURN128'} ne "") {
        die "" if $func_ptr->{'HELPER_INTERFACE'};
        # A previous return's expression must already be closed (the loop
        # start flush handles that); guard anyway for clarity.
        $flush_128_close->() if defined $pending_128_close;
        my $sub_str = &GetText($e, $ret_info->{'EXPR_START'}-1);
        $body = $body.$sub_str."(v2ulong)(__uint128_t)(";
        $pending_128_close = $ret_info->{'EXPR_STOP'} + 1;
        $current_pos = $ret_info->{'EXPR_START'};
      } elsif ($func_ptr->{'HELPER_INTERFACE'}) {
        if (exists $func_ptr->{'IS_FOREIGN'}) {
          $body = $body."{\n";
          my $standalone_expr_for_ret = 0;
          if ($func_ptr->{'RETURNS'}->{$e}->{'TYPE'} eq "RETURN_EXPR") {
            # Check if there is any IS_FOREIGN call
            my $got_is_foreign_call = 0;
            my $call_target_name = "";
            foreach my $c (keys %{$func_ptr->{'CALLS'}}) {
              if ($func_ptr->{'CALLS'}->{$c}->{'NAME_START'} >= $func_ptr->{'RETURNS'}->{$e}->{'EXPR_START'} and $func_ptr->{'CALLS'}->{$c}->{'NAME_START'} < $func_ptr->{'RETURNS'}->{$e}->{'EXPR_STOP'}) {
                if (exists $funcs{$func_ptr->{'CALLS'}->{$c}->{'CALL_TARGET'}} and $call_target_name eq "") {
                  $call_target_name = $func_ptr->{'CALLS'}->{$c}->{'CALL_TARGET'};
                }
                # Notice I do need to assert the existance of $funcs{xxx} before assert $funcs{xxx}->{yyy}
                # otherwise there could be strange bug!
                if (exists $funcs{$func_ptr->{'CALLS'}->{$c}->{'CALL_TARGET'}} and exists $funcs{$func_ptr->{'CALLS'}->{$c}->{'CALL_TARGET'}}->{'IS_FOREIGN'}) {
                  $got_is_foreign_call = 1;
                  last;
                }
              }
            }
            if ($got_is_foreign_call) {
              $body = $body."$func_ptr->{'RETURN_TYPE'} RET = ";
              my %empty = ();
              my $func_call_str = &update_func_call($func_ptr, $func_ptr->{'RETURNS'}->{$e}->{'EXPR_START'}, $funcs{$call_target_name}, "", \%empty, $exception_exit, $md, $epilog);
              $body = $body.$func_call_str.";\n";
              $standalone_expr_for_ret = 1;
            }
          }
          my $exp = &get_exception_path($func_ptr, $exception_exit);
          $body = $body.$exp;
          if ($func_ptr->{'RETURNS'}->{$e}->{'TYPE'} eq "RETURN_VOID") {
            if ($epilog ne "") {
              $body = $body."{\n$epilog\n";
            }
            $body = $body."return ((FUNC_NORMAL_RET)normal_return)(";
            foreach my $p (@qemuaot_gp_params) {
              $body = $body."$p, ";
            }
            $body =~ s/,\s+$/ /;
            $body = $body.$qemuaot_vec_invoke.", cpu_param);\n";
            if ($epilog ne "") {
              $body = $body."}\n";
            }
            $body = $body."}\n";
            $current_pos = $func_ptr->{'RETURNS'}->{$e}->{'RETURN_STOP'} + 2;
          } else {
            my $expr;
            if ($standalone_expr_for_ret) {
              $expr = "RET";
            } else {
              $expr = &GetText($func_ptr->{'RETURNS'}->{$e}->{'EXPR_START'}, $func_ptr->{'RETURNS'}->{$e}->{'EXPR_STOP'});
            }
            if ($epilog ne "") {
              $body = $body."{\n$epilog\n";
            }
            $body = $body."return ((FUNC_NORMAL_RET)normal_return)(";
            foreach my $p (@qemuaot_gp_params) {
              $body = $body."$p, ";
            }
            $body =~ s/,\s+$/ /;
            $body = $body.$qemuaot_vec_invoke.", cpu_param, $expr);\n";
            if ($epilog ne "") {
              $body = $body."}\n";
            }
            $body = $body."}\n";
            $current_pos = $func_ptr->{'RETURNS'}->{$e}->{'EXPR_STOP'} + 2;
          }
        } else {
          if ($func_ptr->{'RETURNS'}->{$e}->{'TYPE'} eq "RETURN_VOID") {
            if (exists $nosplit_helpers{$func_ptr->{'NAME'}}) {
              if ($epilog ne "") {
                $body = $body."{\n$epilog\n";
              }
              $body = $body."return;\n";
              if ($epilog ne "") {
                $body = $body."}\n";
              }
            } else {
              if ($epilog ne "") {
                $body = $body."{\n$epilog\n";
              }
              $body = $body."return ((FUNC_NORMAL_RET)normal_return)(";
              foreach my $p (@qemuaot_gp_params) {
                $body = $body."$p, ";
              }
              $body =~ s/,\s+$/ /;
              $body = $body.$qemuaot_vec_invoke.", cpu_param);\n";
              if ($epilog ne "") {
                $body = $body."}\n";
              }
            }
            $current_pos = $func_ptr->{'RETURNS'}->{$e}->{'RETURN_STOP'} + 2;
          } else {
            my $expr = &GetText($func_ptr->{'RETURNS'}->{$e}->{'EXPR_START'}, $func_ptr->{'RETURNS'}->{$e}->{'EXPR_STOP'});
            if (exists $nosplit_helpers{$func_ptr->{'NAME'}}) {
              if ($epilog ne "") {
                $body = $body."{\n$epilog\n";
              }
              # Hack to add tail cpu_param
              $expr =~ s/\)$/, cpu_param\)/;
              $body = $body."return $expr;\n";
              if ($epilog ne "") {
                $body = $body."}\n";
              }
            } else {
              if ($epilog ne "") {
                $body = $body."{\n$epilog\n";
              }
              $body = $body."return ((FUNC_NORMAL_RET)normal_return)(";
              foreach my $p (@qemuaot_gp_params) {
                $body = $body."$p, ";
              }
              $body =~ s/,\s+$/ /;
              # Hack to add tail cpu_param
              $expr =~ s/\)/, cpu_param\)/g;
              $expr =~ s/\(,/\(/g;
              $body = $body.$qemuaot_vec_invoke.", cpu_param, $expr);\n";
              if ($epilog ne "") {
                $body = $body."}\n";
              }
            }
            $current_pos = $func_ptr->{'RETURNS'}->{$e}->{'EXPR_STOP'} + 2;
          }
        }
      } else {
        $current_pos = $e;
      }
    } else {
      die "";
    }
    # If this event consumed the rest of a 128-bit return expression, close
    # it now; otherwise the final flush below will do it with the tail text.
    if (defined $pending_128_close and $current_pos >= $pending_128_close) {
      $flush_128_close->();
    }
  }
  $flush_128_close->();
  my $txt = &GetText($current_pos, $end);
  $body = $body.$txt;
  return $body;
}

sub get_func_body
{
  my ($func_ptr, $pi, $md, $exception_exit, $fc) = @_;

  # Build the 256-bit pack/unpack candidates for *_ymm helpers, one snippet per
  # vector argument.  A snippet is emitted only when its own 256-bit unit is
  # referenced in the helper context; see the per-unit check below.
  my %ymm_prolog_for = ();
  my %ymm_epilog_for = ();
  if ($func_ptr->{'YMM_FLAG'} eq "_YMM") {
    foreach my $vec_idx (0..$#{$func_ptr->{'VECTOR_ARGS'}}) {
      my $unit = $func_ptr->{'VECTOR_ARGS'}->[$vec_idx]->{'VAR_NAME'};
      my $p = "v4ulong $unit;\n";
      $p = $p."$unit"."[0] = $unit"."x[0];\n";
      $p = $p."$unit"."[1] = $unit"."x[1];\n";
      $p = $p."$unit"."[2] = $unit"."y[0];\n";
      $p = $p."$unit"."[3] = $unit"."y[1];\n";
      my $e = "";
      $e = "$unit"."x[0] = $unit"."[0];\n".$e;
      $e = "$unit"."x[1] = $unit"."[1];\n".$e;
      $e = "$unit"."y[0] = $unit"."[2];\n".$e;
      $e = "$unit"."y[1] = $unit"."[3];\n".$e;
      $ymm_prolog_for{$unit} = $p;
      $ymm_epilog_for{$unit} = $e;
    }
  }

  my %events = ();
  foreach my $e (keys %{$func_ptr->{'CALLS'}}) {
    $events{$e} = 1;
  }
  foreach my $e (keys %{$func_ptr->{'VEC'}}) {
    $events{$e} = 1;
  }
  foreach my $e (keys %{$func_ptr->{'VEC_VAR'}}) {
    $events{$e} = 1;
  }
  foreach my $e (keys %{$func_ptr->{'ENV'}}) {
    $events{$e} = 1;
  }
  foreach my $e (keys %{$func_ptr->{'VEC_ASSIGN'}}) {
    $events{$e} = 1;
  }
  foreach my $e (keys %{$func_ptr->{'VECX'}}) {
    if ($func_ptr->{'YMM_FLAG'} eq "_YMM") {
      $events{$func_ptr->{'VECX'}->{$e}->{'YMM_START'}} = 1;
      # Dirty hack to add this event for later check
      $func_ptr->{'VECX'}->{$func_ptr->{'VECX'}->{$e}->{'YMM_START'}} = $func_ptr->{'VECX'}->{$e};
    } else {
      $events{$func_ptr->{'VECX'}->{$e}->{'START'}} = 1;
    }
  }
  foreach my $e (keys %{$func_ptr->{'RETURNS'}}) {
    if ($func_ptr->{'RETURNS'}->{$e}->{'TYPE'} eq "RETURN_EXPR") {
      $events{$e} = 1;
    }
  }
  if ($func_ptr->{'HELPER_INTERFACE'}) {
    foreach my $e (keys %{$func_ptr->{'RETURNS'}}) {
      $events{$e} = 1;
    }
  }
  my @sorted_events = sort {$a <=> $b} keys %events;
  my $current_pos;
  my $body = "";
  if (exists $func_ptr->{'DO_DEFINE_ENV'} and $func_ptr->{'NAME'} ne $exception_exit) {
    $body = "{\n";
    $body = $body."   $func_ptr->{'ENV_TYPE'} env = ($func_ptr->{'ENV_TYPE'})cpu_env(cpu_param);\n";
  } else {
    $body = "{\n";
    if ($func_ptr->{'HELPER_INTERFACE'}) {
      my $counter_def = <<~'END';
#ifdef HELPER_COUNTERS
    unsigned long env_val = (unsigned long)cpu_env(cpu_param);
    unsigned long *helper1_cnt_ptr = (unsigned long *)(env_val - 88);
    *helper1_cnt_ptr += 1;
#endif
END
      $body = $body.$counter_def;
    }
  }
  # Peephole for *_ymm helpers: a 256-bit unit (d/v/s as v4ulong) is only an
  # emulation layer for helpers that operate on the whole 256-bit vector.
  # Decide per unit, not all-or-nothing: a helper may read v/s as 256-bit
  # vectors while writing its result straight through 128-bit halves dx/dy.
  # Keeping the pack/unpack for the unused d would then write a stale entry
  # copy of d back over the result at exit.
  #
  # Generate a probe body WITHOUT the epilog: the epilog itself mentions the
  # units, so it must be excluded from the check.  Also include the fixed
  # prolog prefix (HELPER_COUNTERS block, etc.) in the scan.  Whole-C-
  # identifier matching keeps "dx"/"vx"/"sx" from counting as "d"/"v"/"s".
  my $prolog = "";
  my $epilog = "";
  my $probe_content;
  if (keys %ymm_prolog_for > 0) {
    $probe_content = &get_statements($func_ptr, $func_ptr->{'BODY_START'} + 1, $func_ptr->{'BODY_STOP'}, "", $pi, $md, $exception_exit, $fc);
    my $scan = $body.$probe_content;
    foreach my $arg_entry (@{$func_ptr->{'VECTOR_ARGS'}}) {
      my $unit = $arg_entry->{'VAR_NAME'};
      next if not exists $ymm_prolog_for{$unit};
      if ($scan =~ /(?<![A-Za-z_0-9])\Q$unit\E(?![A-Za-z_0-9])/) {
        $prolog = $prolog.$ymm_prolog_for{$unit};
        $epilog = $ymm_epilog_for{$unit}.$epilog;
      }
    }
  }
  my $new_content;
  if (defined $probe_content and $epilog eq "") {
    # No pack/unpack needed at all: reuse the probe body verbatim.
    $new_content = $probe_content;
  } else {
    $new_content = &get_statements($func_ptr, $func_ptr->{'BODY_START'} + 1, $func_ptr->{'BODY_STOP'}, $epilog, $pi, $md, $exception_exit, $fc);
  }
  $body = $body.$new_content;
  if ((not exists $nosplit_helpers{$func_ptr->{'NAME'}}) and $func_ptr->{'HELPER_INTERFACE'} and $func_ptr->{'FUNC_TYPE'} eq "void") {
    my $exp_logic = "";
    if (exists $func_ptr->{'IS_FOREIGN'}) {
      $exp_logic = &get_exception_path($func_ptr, $exception_exit);
    }
    my $normal_logic = "";
    if ($epilog ne "") {
      $normal_logic = $normal_logic."{\n$epilog\n";
    }
    $normal_logic = $normal_logic."return ((FUNC_NORMAL_RET)normal_return)(";
    foreach my $p (@qemuaot_gp_params) {
      $normal_logic = $normal_logic."$p, ";
    }
    $normal_logic =~ s/,\s+$/ /;
    $normal_logic = $normal_logic.$qemuaot_vec_invoke.", cpu_param);\n";
    if ($epilog ne "") {
      $normal_logic = $normal_logic."}\n";
    }
    $body =~ s/\}$/\n$exp_logic$normal_logic\}/;
  }
  if ($prolog ne "") {
    $body =~ s/^\{/\{\n$prolog/;
  }
  return $body;
}

sub get_exception_path
{
  my ($func_ptr, $exception_exit) = @_;
  my $body = "";
  $body = $body."\n";
  $body = $body."#ifdef STRESS_EXCEPTION\n";
  $body = $body."if (trigger_exception || stress_exception) {\n";
  $body = $body."#else\n";
  $body = $body."if (trigger_exception) {\n";
  $body = $body."#endif\n";
  foreach my $rk (sort {$a cmp $b} keys %{$func_ptr->{'RESTORE_INFO'}}) {
    $body = $body."  $func_ptr->{'RESTORE_INFO'}->{$rk} = $rk;\n";
  }
  $body = $body."  return ((FUNC_EXCEPTION_RET)exception_return)(";
  foreach my $p (@qemuaot_gp_params) {
    $body = $body."$p, ";
  }
  $body =~ s/,\s+$/ /;
  $body = $body.$qemuaot_vec_invoke.", cpu_param";
  foreach my $si (@{$func_ptr->{'SCALAR_ARGS'}}) {
    $body = $body.", backup_$si->{'VAR_NAME'}";
  }
  my $total_arg_cnt = $#{$func_ptr->{'SCALAR_ARGS'}} + 2;
  die "" if $total_arg_cnt > 6;
  $body = $body.", (unsigned long)normal_return);\n";
  $body = $body."}\n";
  return $body;
}

sub update_func_call
{
  my ($caller_ptr, $call_pos, $callee_ptr, $path_info, $fc, $exception_exit, $md, $epilog) = @_;
  die "" if not exists $caller_ptr->{'CALLS'}->{$call_pos};
  my $call_info = $caller_ptr->{'CALLS'}->{$call_pos};
  my $str = "";
  if ($callee_ptr->{'DO_EXPAND'}) {
    $str = $callee_ptr->{'NAME'}."_".$path_info."_".$caller_ptr->{'NAME'}."_loc".$call_pos;
  } else {
    $str = $callee_ptr->{'NAME'};
  }
  $str = $str."(";
  my $call_list = "";
  my $prefix = "";
  my $postfix = "";
  if ($caller_ptr->{'HELPER_INTERFACE'}) {
    $prefix = "&";
  } else {
    $postfix = "_ptr";
  }
  my @sorted_keys = sort {$a cmp $b} keys %{$callee_ptr->{'ENVVAR_AND_VECTORS'}};
  foreach my $sk (@sorted_keys) {
    if ($sk =~ /^env\-\>/) {
      next;
    }
    $call_list = $call_list.", $prefix$sk$postfix";
  }
  foreach my $vec_arg (@{$call_info->{'VECTOR_CALL_ARGS'}}) {
    $call_list = $call_list.", $prefix$vec_arg";
  }
  foreach my $idx (0 .. $#{$call_info->{'SCALAR_CALL_ARGS'}}) {
    my $arg = $call_info->{'SCALAR_CALL_ARGS'}->[$idx];
    my $arg_rinfo = $call_info->{'SCALAR_CALL_ARG_RANGES'}->[$idx];
    my $got_call = 0;
    foreach my $e (keys %{$caller_ptr->{'CALLS'}}) {
      if ($e >= $arg_rinfo->{'START'} and $e <= $arg_rinfo->{'STOP'}) {
        $got_call = 1;
        last;
      }
    }
    if ($got_call) {
      my $new_content = &get_statements($caller_ptr, $arg_rinfo->{'START'}, $arg_rinfo->{'STOP'}, $epilog, $path_info, $md, $exception_exit, $fc);
      $call_list = $call_list.", ".$new_content;
    } else {
      my $param = &update_vector_inside_single_param($caller_ptr, $call_info, $idx, $arg);
      $call_list = $call_list.", ".$param;
    }
  }
  if ($callee_ptr->{'IS_FOREIGN'}) {
    if ($caller_ptr->{'HELPER_INTERFACE'}) {
      $call_list = $call_list.", cpu_param, &trigger_exception";
    } else {
      die "" if (not exists $caller_ptr->{'IS_FOREIGN'});
      $call_list = $call_list.", cpu_param, trigger_exception_ptr";
    }
  } else {
    $call_list = $call_list.", cpu_param";
  }
  $call_list =~ s/^,\s+//;
  $str = $str.$call_list;
  $str = $str.")";
  return $str;
}

sub update_vector_inside_single_param
{
  my ($caller_ptr, $call_info, $idx, $arg) = @_;
  my $str = "";
  my $range_info = $call_info->{'SCALAR_CALL_ARG_RANGES'}->[$idx];
  my @vecs = ();
  foreach my $e (keys %{$caller_ptr->{'VEC'}}) {
    if ($e >= $range_info->{'START'} and $e < $range_info->{'STOP'}) {
      push @vecs, $e;
    }
  }
  if (@vecs != 0) {
    @vecs = sort {$a <=> $b} @vecs;
    my $last_dump = $range_info->{'START'};
    foreach my $pos (@vecs) {
      if ($last_dump < $pos) {
        my $sub_str = &GetText($last_dump, $pos - 1);
        $str = $str.$sub_str;
      }
      my $vec_entry = $caller_ptr->{'VEC'}->{$pos};

      if ($vec_entry->{'FROM_PARAM'}) {
        $str = $str."(($VecCodeToCType{$vec_entry->{'TYPE'}.$caller_ptr->{'YMM_FLAG'}})$caller_ptr->{'VECTOR_ARGS'}->[$vec_entry->{'VAR'}]->{'VAR_NAME'})";
      } else {
        $str = $str."(($VecCodeToCType{$vec_entry->{'TYPE'}.$caller_ptr->{'YMM_FLAG'}})$vec_entry->{'VAR'})";
      }
      $last_dump = $vec_entry->{'STOP'} + 1;
    }
    if ($last_dump <= $range_info->{'STOP'}) {
      my $sub_str = &GetText($last_dump, $range_info->{'STOP'});
      $str = $str.$sub_str;
    }
  } else {
    $str = $arg;
  }
  return $str;
}

sub collect_func_args
{
  my ($func_ptr) = @_;
  my $args = "";
  if ($func_ptr->{'HELPER_INTERFACE'}) {
    foreach my $g (@qemuaot_gp_params) {
      $args = $args.$qemuaot_gp_params_map{$g}." ".$g.", ";
    }
    $args =~ s/,\s+$/ /;
    $args = $args.$qemuaot_vec_declare.", ".$qemuaot_gp_params_map{"cpu_param"}." cpu_param";
  } else {
    my @sorted_keys = sort {$a cmp $b} keys %{$func_ptr->{'ENVVAR_AND_VECTORS'}};
    foreach my $sk (@sorted_keys) {
      if ($sk =~ /^env\-\>/) {
        next;
      }
      die "" if not exists $qemuaot_gp_params_map{$sk};
      $args = $args.", $qemuaot_gp_params_map{$sk} *".$sk."_ptr";
    }
  }
  if ($func_ptr->{'HELPER_INTERFACE'} == 0) {
    # Only applies to pcmp_ilen/pcmp_val/pcmpxstrx for helper_pcmpestri_xmm/helper_pcmpestrm_xmm/helper_pcmpistri_xmm
    foreach my $i (@{$func_ptr->{'VECTOR_ARGS'}}) {
      $args = $args.", v2ulong *".$i->{'VAR_NAME'};
    }
  }
  #if ($func_ptr->{'HELPER_INTERFACE'} and @{$func_ptr->{'SCALAR_ARGS'}} > 0) {
  #  print "$func_ptr->{'NAME'}";
  #}
  foreach my $i (@{$func_ptr->{'SCALAR_ARGS'}}) {
    $args = $args.", ".$i->{'TYPE'}." ".$i->{'VAR_NAME'};
    #if ($func_ptr->{'HELPER_INTERFACE'}) {
    #  print " $i->{'TYPE'}";
    #}
  }
  #if ($func_ptr->{'HELPER_INTERFACE'} and @{$func_ptr->{'SCALAR_ARGS'}} > 0) {
  #  print "\n";
  #}
  if ($func_ptr->{'HELPER_INTERFACE'}) {
    # Helpers listed between NOSPLIT_BEGIN / NOSPLIT_END return directly
    # rather than tail-calling the normal-return trampoline (see the NOSPLIT
    # guards in get_statements()/get_func_body(), and the return-type rewrite
    # exemption earlier in the file).  Their ABI therefore must not carry
    # "unsigned long normal_return".  Keep exception_return when applicable:
    # it is a separate slot and dropping it would change the caller ABI for
    # helpers that may raise an exception.
    my $nosplit = exists $nosplit_helpers{$func_ptr->{'NAME'}};
    if (exists $func_ptr->{'IS_FOREIGN'}) {
      $args = $args.", unsigned long exception_return";
      $args = $args.", unsigned long normal_return" if not $nosplit;
    } elsif (not $nosplit) {
      $args = $args.", unsigned long normal_return";
    }
  } elsif (exists $func_ptr->{'IS_FOREIGN'}) {
    $args = $args.", CPUState * cpu_param, int *trigger_exception_ptr";
  } else {
    $args = $args.", CPUState * cpu_param";
  }
  $args =~ s/^,\s+//;
  return $args;
}

# Resolve the concrete (script-generated) functions whose addresses flow into a
# function pointer typedef.  Uses the inverted indices built once before the
# helper loop (%funcptr_params_by_type / %funcptr_calls_by_callee /
# %funcptr_param_idx) instead of scanning every function and callsite.  Results
# are cached: the mapping depends only on the frozen call graph, not on the
# helper currently being emitted.
sub funcptr_typedef_targets
{
  my ($typedef_name) = @_;
  return @{$funcptr_targets_cache{$typedef_name}}
      if exists $funcptr_targets_cache{$typedef_name};
  my %targets = ();
  my %seen = ();
  my @work = ();

  foreach my $e (@{$funcptr_params_by_type{$typedef_name} || []}) {
    my ($callee, $idx) = @$e;
    foreach my $c (@{$funcptr_calls_by_callee{$callee} || []}) {
      my ($caller, $args) = @$c;
      my $actual = $args->[$idx];
      push @work, [$caller, $actual] if defined $actual;
    }
  }

  # A value may be forwarded through a function pointer parameter of an
  # intermediate function (float64_sub -> float64_addsub -> float64_gen2),
  # so walk up the call chain until a real function name is reached.
  while (@work > 0) {
    my ($caller, $expr) = @{pop @work};
    $expr =~ s/^\s*&?\s*//;
    $expr =~ s/\s+$//;
    next if $seen{"$caller\0$expr"}++;
    if (exists $funcs{$expr}) {
      $targets{$expr} = 1;
      next;
    }
    next if not $expr =~ /^\w+$/;
    my $idx;
    $idx = $funcptr_param_idx{$caller}->{$expr}
        if exists $funcptr_param_idx{$caller};
    next if not defined $idx;
    foreach my $c (@{$funcptr_calls_by_callee{$caller} || []}) {
      my ($p, $args) = @$c;
      my $actual = $args->[$idx];
      push @work, [$p, $actual] if defined $actual;
    }
  }
  my @t = keys %targets;
  $funcptr_targets_cache{$typedef_name} = \@t;
  return @t;
}

# Parse one "typedef RET (*NAME)(PARAMS);" statement (single- or multi-line).
# Returns a record hashref, or the verbatim statement text when it is not a
# function pointer typedef.  Called once per statement at precompute time.
sub parse_funcptr_typedef_stmt
{
  my ($stmt) = @_;
  return $stmt."\n"
      if not $stmt =~ /^(\s*)typedef\s+(.*?)\s*\(\s*\*\s*(\w+)\s*\)\s*\((.*)\)\s*;\s*$/s;
  my ($indent, $ret, $name, $params) = ($1, $2, $3, $4);
  # "(void)" means "no parameters"; when the ABI tail replaces it, drop the
  # "void" token as well, otherwise it would glue into "voidCPUState * ...".
  my $empty = 0;
  if ($params =~ /^\s*void\s*$/) {
    $params = "";
    $empty = 1;
  } elsif ($params =~ /^\s*$/) {
    $empty = 1;
  }
  my %rec = (
    'INDENT' => $indent,
    'RET' => $ret,
    'NAME' => $name,
    'PARAMS' => $params,
    'STMT' => $stmt,
    'EMPTY_PARAMS' => $empty,
  );
  return \%rec;
}

# Render the precomputed background chunks.  The ABI tail mirrors
# collect_func_args(): every rewritten function gains "CPUState * cpu_param",
# and functions that may raise a QEMU exception (IS_FOREIGN) additionally gain
# "int *trigger_exception_ptr".  This is the only part that must be evaluated
# per helper, since IS_FOREIGN is refined inside the helper loop.
sub render_patched_blank
{
  my $out = "";
  foreach my $c (@blank_chunks) {
    if (not ref $c) {
      $out = $out.$c;
      next;
    }
    if (exists $c->{'VERBATIM'}) {
      $out = $out.$c->{'VERBATIM'};
      next;
    }
    my $extra = ", CPUState * cpu_param";
    $extra = $extra.", int *trigger_exception_ptr"
        if &funcptr_typedef_is_foreign($c);
    $extra =~ s/^,\s*// if $c->{'EMPTY_PARAMS'};
    $out = $out.$c->{'PREFIX'}.$c->{'PARAMS'}.$extra.");\n";
  }
  return $out;
}

# A rewritten function-pointer typedef needs the exception pointer iff any
# concrete function that flows into it may raise a QEMU exception.  Used both
# by render_patched_blank() (the declaration) and by patch_indirect_call()
# (every call through a parameter of this type), so the two can never diverge.
sub funcptr_typedef_is_foreign
{
  my ($rec) = @_;
  return 0 if exists $rec->{'VERBATIM'};
  foreach my $t (@{$rec->{'TARGETS'}}) {
    return 1 if exists $funcs{$t}->{'IS_FOREIGN'};
  }
  return 0;
}

# Return the extra arguments a call through a function pointer parameter must
# pass to agree with the rewritten typedef.  The exception argument is spelled
# differently at the top-level helper (a local int, so pass its address) than
# in replicated helpers (an int * parameter), exactly like update_func_call().
sub funcptr_call_extra
{
  my ($func_ptr, $typedef_name) = @_;
  $typedef_name = "" if not defined $typedef_name;
  $typedef_name =~ s/^\s+//;
  $typedef_name =~ s/\s+$//;
  my $rec = $funcptr_typedef_rec{$typedef_name};
  # Not a function pointer typedef that we rewrote -> leave the call alone.
  return "" if not defined $rec or exists $rec->{'VERBATIM'};
  my $extra = "cpu_param";
  if (&funcptr_typedef_is_foreign($rec)) {
    die "Indirect call through $typedef_name in $func_ptr->{'NAME'}: "
       ."needs trigger_exception but the function is not marked IS_FOREIGN\n"
        if not exists $func_ptr->{'IS_FOREIGN'};
    if ($func_ptr->{'HELPER_INTERFACE'}) {
      $extra = $extra.", &trigger_exception";
    } else {
      $extra = $extra.", trigger_exception_ptr";
    }
  }
  return $extra;
}

# Emit an indirect call (call target is a function pointer parameter).  The
# original script emitted the call text verbatim; once the typedefs gained the
# qemuaot ABI tail, those calls had too few arguments.  Insert the tail just
# before the closing parenthesis, preserving the original argument text.
sub patch_indirect_call
{
  my ($func_ptr, $call_info) = @_;
  my $extra = "";
  foreach my $arg (@{$func_ptr->{'SCALAR_ARGS'}}) {
    if ($arg->{'VAR_NAME'} eq $call_info->{'CALL_TARGET'}) {
      $extra = &funcptr_call_extra($func_ptr, $arg->{'TYPE'});
      last;
    }
  }
  return &GetText($call_info->{'NAME_START'}, $call_info->{'PAREN_STOP'})
      if $extra eq "";
  my $call_txt = &GetText($call_info->{'NAME_START'},
                          $call_info->{'PAREN_STOP'} - 1);
  # No leading comma for a zero-argument call.
  if ($call_txt =~ /\(\s*$/) {
    $call_txt = $call_txt.$extra;
  } else {
    $call_txt = $call_txt.", ".$extra;
  }
  return $call_txt.")";
}

sub IsValidSymbolStart
{
  my ($c) = @_;
  if (("a" le $c and $c le "z") or
      ("A" le $c and $c le "Z") or
      ("0" le $c and $c le "9") or
      $c eq "_") {
    return 1;
  } else {
    return 0;
  }
}

sub IsValidSymbol
{
  my ($str) = @_;
  my @chars = split(//, $str);
  foreach my $c (@chars) {
    if (not (("a" le $c and $c le "z") or
        ("A" le $c and $c le "Z") or
        ("0" le $c and $c le "9") or
        $c eq "_" or $c eq "*")) {
      return 0;
    }
  }
  return 1;
}

sub FuncNameIsForeign
{
  my ($func_name) = @_;
  if (exists $funcs{$func_name}) {
    return 0;
  } elsif ($func_name eq 'sizeof') {
    return 0;
  } elsif ($func_name eq 'fabs') {
    return 0;
  } elsif ($func_name eq 'fabsf') {
    return 0;
  } elsif ($func_name eq 'fma') {
    return 0;
  } elsif ($func_name eq 'fmaf') {
    return 0;
  } elsif ($func_name eq 'sqrt') {
    return 0;
  } elsif ($func_name eq 'sqrtf') {
    return 0;
  } elsif ($func_name eq 'memset') {
    return 0;
  } elsif ($func_name eq '_Generic') {
    return 0;
  } elsif ($func_name =~ /^__builtin_/ or $func_name =~ /^__atomic/) {
    return 0;
  } elsif ($func_name eq '(uintptr_t)') {
    return 0;
  } elsif ($func_name =~ /^\(u?int(64|32|16|8)_t\)$/) {
    return 0;
  } else {
    return 1;
  }
}

sub replace_env_var
{
  my ($entry, $md, $func_ptr) = @_;
  if ($#{$entry->{'DEF_SYM_INFO'}} == -1) {
    return "env";
  }
  my $new_var = "";
  if ($entry->{'DEF_SYM_INFO'}->[0]->{'SYM'} eq "cc_src") {
    if ($func_ptr->{'HELPER_INTERFACE'}) {
      $new_var = "qemuaot_src1";
    } else {
      $new_var = "(*qemuaot_src1_ptr)";
    }
  } elsif ($entry->{'DEF_SYM_INFO'}->[0]->{'SYM'} eq "cc_dst") {
    if ($func_ptr->{'HELPER_INTERFACE'}) {
      $new_var = "qemuaot_dst";
    } else {
      $new_var = "(*qemuaot_dst_ptr)";
    }
  } elsif ($entry->{'DEF_SYM_INFO'}->[0]->{'SYM'} eq "cc_op") {
    if ($func_ptr->{'HELPER_INTERFACE'}) {
      $new_var = "qemuaot_op";
    } else {
      $new_var = "(*qemuaot_op_ptr)";
    }
  } elsif ($entry->{'DEF_SYM_INFO'}->[0]->{'SYM'} eq "regs") {
    die "" if $entry->{'DEF_SYM_INFO'}->[0]->{'IS_ARRAY'} == 0;
    my $reg_idx = $entry->{'DEF_SYM_INFO'}->[0]->{'ARRAY_IDX'};
    if (exists $md->{$reg_idx}) {
      $reg_idx = $md->{$reg_idx};
    }
    die "" if not exists $env_reg_idx_map{$reg_idx};
    die "" if not exists $func_ptr->{'ENVVAR_AND_VECTORS'}->{$env_reg_idx_map{$reg_idx}};
    if ($func_ptr->{'HELPER_INTERFACE'}) {
      $new_var = $env_reg_idx_map{$reg_idx};
    } else {
      $new_var = "(*$env_reg_idx_map{$reg_idx}_ptr)";
    }
  } elsif ($entry->{'DEF_SYM_INFO'}->[0]->{'SYM'} eq "xmm_regs") {
    die "" if $entry->{'DEF_SYM_INFO'}->[0]->{'IS_ARRAY'} == 0;
    my $xmm_idx = $entry->{'DEF_SYM_INFO'}->[0]->{'ARRAY_IDX'};
    die "" if not exists $env_xmmregs_idx_map{$xmm_idx};
    die "" if $entry->{'DEF_SYM_INFO'}->[1]->{'IS_ARRAY'} == 0;
    my $vec_sym = $entry->{'DEF_SYM_INFO'}->[1]->{'SYM'};
    die "" if not exists $VecSymbolToCType{$vec_sym.$func_ptr->{'YMM_FLAG'}};
    my $vec_idx = $entry->{'DEF_SYM_INFO'}->[1]->{'ARRAY_IDX'};
    if ($func_ptr->{'HELPER_INTERFACE'}) {
      $new_var = "(($VecSymbolToCType{$vec_sym.$func_ptr->{'YMM_FLAG'}})$env_xmmregs_idx_map{$xmm_idx})[$vec_idx]";
    } else {
      die "";
    }
  }
  return $new_var;
}

sub add_reg_references_on_execution_path
{
  my ($target_func, $func_replicate_info) = @_;
  my %macro_def = ();
  foreach my $pi (sort {$a cmp $b} keys %{$func_replicate_info->{$target_func}}) {
    foreach my $var (@{$funcs{$target_func}->{'EXPAND_FACTORS'}}) {
      my $scalar_idx = &get_scalar_arg_idx($funcs{$target_func}, $var);
      die "" if $scalar_idx == -1;
      die "" if $#{$func_replicate_info->{$target_func}->{$pi}} == -1;
      my $in = $func_replicate_info->{$target_func}->{$pi}->[$#{$func_replicate_info->{$target_func}->{$pi}}];
      $macro_def{$var} = $funcs{$in->{'FUNC'}}->{'CALLS'}->{$in->{'LOC'}}->{'SCALAR_CALL_ARGS'}->[$scalar_idx];
    }
    foreach my $e (keys %{$funcs{$target_func}->{'ENV'}}) {
      my $entry = $funcs{$target_func}->{'ENV'}->{$e};
      if (exists $entry->{'DEF_SYM_INFO'}->[0] and $entry->{'DEF_SYM_INFO'}->[0]->{'SYM'} eq "regs") {
        die "" if $entry->{'DEF_SYM_INFO'}->[0]->{'IS_ARRAY'} == 0;
        my $reg_idx = $entry->{'DEF_SYM_INFO'}->[0]->{'ARRAY_IDX'};
        if (exists $macro_def{$reg_idx}) {
          $reg_idx = $macro_def{$reg_idx};
        }
        die "" if not exists $env_reg_idx_map{$reg_idx};
        my $new_var = $env_reg_idx_map{$reg_idx};
        $funcs{$target_func}->{'ENVVAR_AND_VECTORS'}->{$new_var} = 1;
      }
    }
  }
}

sub populate_additional_arguments_on_execution_path
{
  my ($target_func, $func_replicate_info) = @_;
  my $target = $funcs{$target_func};
  foreach my $pi (keys %{$func_replicate_info->{$target_func}}) {
    foreach my $entry (@{$func_replicate_info->{$target_func}->{$pi}}) {
      my $intermediate = $funcs{$entry->{'FUNC'}};
      foreach my $v (keys %{$target->{'ENVVAR_AND_VECTORS'}}) {
        if ($v =~ /^env\-\>/) {
          next;
        }
        $intermediate->{'ENVVAR_AND_VECTORS'}->{$v} = 1;
      }
    }
  }
}

sub filter_blank_info {
  my ($blank_info, $covered_ref) = @_;
  my $cleaned = "";
  my @blank_lines = split(/\n/, $blank_info);
  my $remove_next = 0;
  foreach my $line (@blank_lines) {
    if ($line =~ /^TCGHelperInfo helper_info_/) {
      next;
    }
    if ($line =~ /^#/) {
      $cleaned .= $line . "\n";
      next;
    }
    if ($remove_next) {
      if ($line =~ /;$/) {
        $remove_next = 0;
      }
      next;
    }
    if ($line =~ /;$/ and $line =~ /\(/) {
      my @fields = split(/\(/, $line);
      my $check = $fields[0];
      $check =~ s/\s+$//;
      if ($check =~ /\s/) {
        my @sub_fields = split(/\s+/, $check);
        my $ff_name = $sub_fields[$#sub_fields];
        $ff_name =~ s/^\*//;
        if (exists $covered_ref->{$ff_name}) {
          #print "Removed $line\n";
          next;
        }
      }
    } elsif ($line =~ /,$/ and $line =~ /\(/) {
      my @fields = split(/\(/, $line);
      my $check = $fields[0];
      $check =~ s/\s+$//;
      if ($check =~ /\s/) {
        my @sub_fields = split(/\s+/, $check);
        my $ff_name = $sub_fields[$#sub_fields];
        $ff_name =~ s/^\*//;
        if (exists $covered_ref->{$ff_name}) {
          #print "Removed $line\n";
          $remove_next = 1;
          next;
        }
      }
    }
    $cleaned .= $line . "\n";
  }
  return $cleaned;
}

sub get_func_return_type
{
  my ($f) = @_;
  if ($f =~ /\-\>(\w+)$/) {
    $f = $1."_FUNCPTR";
  }
  if (exists $func_type_input{$f}) {
    return $func_type_input{$f};
  }
  return "";
}

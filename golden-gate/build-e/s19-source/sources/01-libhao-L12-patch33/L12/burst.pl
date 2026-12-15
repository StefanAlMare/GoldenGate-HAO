# GG-AOTBURST generator r2 (14.12.2026): aceleași programe ca tests/guest/aotburst.sh din hao-runtime (copy, chain, threads),
# scrise cu perl (python3 nu se folosește). perl burst.pl IEȘIRE.c N MOD [PAS]  → IEȘIRE.c + IEȘIRE.S; tipărește suma așteptată.
# r2 (GG-HAO-WX-VERIFY-ON-ENTRY, patch 33): modul sparse = N funcții ca în copy, din care se apelează doar fiecare a PAS-a
#   (implicit 400, cam una la 64 KB de cod tradus); cu un argument S programul scrie „GG-SPARSE pornit” și stă S secunde
#   (pentru vmmap), apoi „GG-SPARSE gata”. copy, chain și threads sunt neschimbate față de r1.
use strict; use warnings;
my ($out,$n,$mode,$step)=@ARGV; $step||=400; (my $asm=$out)=~s/\.c$/.S/;
open(my $A,'>',$asm) or die "$asm\n"; print $A ".text\n";
open(my $C,'>',$out) or die "$out\n";
if($mode eq 'chain' || $mode eq 'threads'){
  for my $k (0..$n-1){ print $A ".p2align 2\n.globl _f$k\n_f$k:\ncbz w0, 1f\nb _t$k\n1: ret\n" }
  for my $k (0..$n-1){ printf $A ".p2align 2\n.globl _t%d\n_t%d:\nadd w0, w0, #%d\nret\n",$k,$k,$k%4096 }
  print $C "#include <stdio.h>\n#include <pthread.h>\n#include <stdint.h>\n";
  print $C "unsigned f$_(unsigned), t$_(unsigned);\n" for 0..$n-1;
  for my $nm ('f','t'){ printf $C "unsigned (*const %sns[%d])(unsigned) = {%s};\n",$nm,$n,join(', ',map{"$nm$_"} 0..$n-1) }
  printf $C "static void *run(void *arg) { uintptr_t s=0; for (int k=0;k<%d;k++) s += fns[k](1); return (void *)s; }\n",$n if $mode eq 'threads';
  printf $C "int main(void) { unsigned s = 0; for (int k=0;k<%d;k++) s += fns[k](0); for (int k=0;k<%d;k++) s += tns[k](1); ",$n,$n;
  if($mode eq 'threads'){ print $C "pthread_t threads[4]; for (int j=0;j<4;j++) if (pthread_create(&threads[j],0,run,0)) return 2; for (int j=0;j<4;j++) { void *v; if (pthread_join(threads[j],&v)) return 3; s += (uintptr_t)v; } " }
  else { printf $C "for (int k=0;k<%d;k++) s += fns[k](1); ",$n }
  print $C "printf(\"sum=%u\\n\",s); return 0; }\n";
  my $s1=0; $s1+=1+$_%4096 for 0..$n-1;
  printf "sum=%u\n", (($mode eq 'threads') ? 5*$s1 : 2*$s1) & 0xffffffff;
} elsif($mode eq 'copy') {
  print $C "#include <stdio.h>\n";
  printf $C "__attribute__((noinline)) unsigned f%d(unsigned x) { return (x * %du) ^ (x >> %d); }\n",$_,2*$_+3,$_%13+1 for 0..$n-1;
  printf $C "unsigned (*const fns[%d])(unsigned) = {%s};\n",$n,join(', ',map{"f$_"} 0..$n-1);
  printf $C "int main(void) { unsigned s = 1; for (int k = 0; k < %d; k++) s = s * 31 + (unsigned)fns[k](s); printf(\"sum=%%u\\n\", s); return 0; }\n",$n;
  my $s=1; for my $k (0..$n-1){ my $f=(($s*(2*$k+3)) & 0xffffffff) ^ ($s >> ($k%13+1)); $s=(($s*31)+$f) & 0xffffffff } print "sum=$s\n";
} elsif($mode eq 'sparse') {
  print $C "#include <stdio.h>\n#include <stdlib.h>\n#include <unistd.h>\n";
  printf $C "__attribute__((noinline)) unsigned f%d(unsigned x) { return (x * %du) ^ (x >> %d); }\n",$_,2*$_+3,$_%13+1 for 0..$n-1;
  printf $C "unsigned (*const fns[%d])(unsigned) = {%s};\n",$n,join(', ',map{"f$_"} 0..$n-1);
  printf $C "int main(int argc, char **argv) { unsigned s = 1; for (int k = 0; k < %d; k += %d) s = s * 31 + (unsigned)fns[k](s); printf(\"sum=%%u\\n\", s); fflush(stdout);\n",$n,$step;
  print $C "  if (argc > 1) { printf(\"GG-SPARSE pornit\\n\"); fflush(stdout); sleep((unsigned)atoi(argv[1])); printf(\"GG-SPARSE gata\\n\"); fflush(stdout); }\n  return 0; }\n";
  my $s=1; for(my $k=0;$k<$n;$k+=$step){ my $f=(($s*(2*$k+3)) & 0xffffffff) ^ ($s >> ($k%13+1)); $s=(($s*31)+$f) & 0xffffffff } print "sum=$s\n";
} else { die "mod necunoscut $mode\n" }

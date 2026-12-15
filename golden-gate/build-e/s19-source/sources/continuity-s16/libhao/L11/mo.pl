# mo.pl — cititor Mach-O în perl (fără otool/nm/strings: pe MacBook acestea pot fi shim-uri ale instrumentelor de dezvoltare).
# perl mo.pl uuid|deps|exports|undef|sect NUME|count ȘIR  FIȘIER   (felia x86_64 a unui fișier fat)
use strict; use warnings;
my ($op,@a)=@ARGV; my $f=pop @a; my $arg=$a[0];
open(my $F,'<',$f) or die "nu pot citi $f\n"; binmode $F; local $/; my $b=<$F>; close $F;
if($op eq 'count'){ my $n=0; my $s=$arg; my $p=0; while(($p=index($b,$s,$p))>=0){$n++;$p+=length $s} print "$n\n"; exit 0 }
my $off=0; my ($m)=unpack('N',$b);
if($m==0xcafebabe||$m==0xcafebabf){ my $n=unpack('N',substr($b,4,4)); my $es=$m==0xcafebabf?32:20; $off=-1;
  for my $i(0..$n-1){ my $e=substr($b,8+$es*$i,$es); my ($c)=unpack('N',$e); if($c==0x01000007){ $off=$m==0xcafebabf?unpack('Q>',substr($e,8,8)):unpack('N',substr($e,8,4)); last } }
  die "fără felie x86_64\n" if $off<0 }
my ($mg,$ct,$cs,$ft,$nc,$sc)=unpack('V6',substr($b,$off,24)); die "nu e Mach-O 64\n" unless $mg==0xfeedfacf;
my $o=$off+32; my (@deps,$uuid,$symoff,$nsyms,$stroff,$exo,$exs,@sect);
for(1..$nc){ my ($cmd,$cl)=unpack('V2',substr($b,$o,8)); last if $cl<8;
  if($cmd==0x1b){ $uuid=uc join('-',map{unpack('H*',$_)} substr($b,$o+8,4),substr($b,$o+12,2),substr($b,$o+14,2),substr($b,$o+16,2),substr($b,$o+18,6)) }
  elsif($cmd==0xc||$cmd==0x80000018||$cmd==0x8000001f||$cmd==0x80000023){ my $no=unpack('V',substr($b,$o+8,4)); push @deps,unpack('Z*',substr($b,$o+$no,$cl-$no)) }
  elsif($cmd==0x2){ ($symoff,$nsyms,$stroff)=unpack('V3',substr($b,$o+8,12)) }
  elsif($cmd==0x80000033){ ($exo,$exs)=unpack('V2',substr($b,$o+8,8)) }
  elsif($cmd==0x80000022||$cmd==0x22){ my @v=unpack('V10',substr($b,$o+8,40)); if($v[9]){($exo,$exs)=($v[8],$v[9])} }
  elsif($cmd==0x19){ my $ns=unpack('V',substr($b,$o+64,4)); for my $j(0..$ns-1){ my $q=$o+72+80*$j; push @sect,[unpack('Z16',substr($b,$q+16,16)),unpack('Z16',substr($b,$q,16))] } }
  $o+=$cl }
if($op eq 'uuid'){ print(($uuid//''),"\n"); exit 0 }
if($op eq 'deps'){ print "$_\n" for sort @deps; exit 0 }
if($op eq 'sect'){ my $n=grep{$_->[1] eq $arg} @sect; print "$n\n"; exit 0 }
if($op eq 'undef'){ my @u; for my $i(0..$nsyms-1){ my ($sx,$ty,$se,$de,$va)=unpack('V C C v Q<',substr($b,$off+$symoff+16*$i,16)); next unless ($ty&0x0e)==0 && ($ty&1) && !($ty&0xe0); push @u,unpack('Z*',substr($b,$off+$stroff+$sx,4096)) } print "$_\n" for sort @u; exit 0 }
if($op eq 'exports'){ die "fără trie de exporturi\n" unless $exs; my $t=substr($b,$off+$exo,$exs); my @out;
  my $ul=sub{ my $p=shift; my ($r,$s)=(0,0); while(1){ my $c=ord substr($t,$$p++,1); $r|=($c&0x7f)<<$s; $s+=7; last unless $c&0x80 } $r };
  my @st=([0,'']); my %seen;
  while(@st){ my ($n,$pre)=@{pop @st}; next if $seen{$n}++; my $p=$n; my $ts=$ul->(\$p); push @out,$pre if $ts; $p+=$ts;
    my $cc=ord substr($t,$p++,1); for(1..$cc){ my $e=index($t,"\0",$p); my $lab=substr($t,$p,$e-$p); $p=$e+1; my $ch=$ul->(\$p); push @st,[$ch,$pre.$lab] } }
  print "$_\n" for sort @out; exit 0 }
die "operație necunoscută $op\n";

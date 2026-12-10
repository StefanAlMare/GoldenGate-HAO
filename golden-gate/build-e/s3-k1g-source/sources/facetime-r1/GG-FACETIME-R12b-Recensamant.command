#!/bin/bash
# GG-FACETIME-R12b — DOAR CITIRE. GG-ISS-028. Recensământul din R12 a eșuat (python3 din CommandLineTools nu pornește pe MacBook);
# aici e refăcut cu perl + JSON::PP (parte din macOS). O singură conexiune SSH (o parolă).
#   pas 1 toate rapoartele .ips din ultimele 7 zile care cad în _pthread_tsd_cleanup (orice proces): proces, oră, adresă,
#         distanța față de GeForceMTLDriver / HD4000 și imaginile non-cache încărcate (a cui e regiunea dinaintea adresei)
#   pas 2 serviciul cmio: PID-ul și de când rulează (a mai căzut după ce s-a oprit paznicul, la 03:30?)
set -u
G="$HOME/Desktop/Golden"; D="$G/GG-FACETIME-R1/rapoarte"; mkdir -p "$D"; S=$(date +%Y%m%d-%H%M%S)
TARGET="${1:-<user>@<lan-ip>}"; OUT="$D/TSD-R12b-$S.txt"
SSHO=(-o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=20)
lim(){ perl -e 'alarm shift; exec @ARGV' "$@"; }
ts(){ while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done; }
{
echo "GG_FACETIME_R12b start $(date '+%F %T') țintă $TARGET"
lim 200 ssh "${SSHO[@]}" "$TARGET" '/bin/bash -s' <<'REMOTE'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
echo "=== pas 1: recensământ _pthread_tsd_cleanup (7 zile, toate procesele)"
find /Library/Logs/DiagnosticReports "$HOME/Library/Logs/DiagnosticReports" -name '*.ips' -mtime -7 2>/dev/null \
 | xargs grep -l '_pthread_tsd_cleanup' 2>/dev/null | perl -MJSON::PP -e '
  my ($n,%p)=(0);
  while(my $f=<STDIN>){ chomp $f; local $/; open(my $h,"<",$f) or next; my $t=<$h>; close $h;
    my ($hd,$body)=split(/\n/,$t,2); my $b=eval{decode_json($body)} or next;
    my $th=$b->{threads}[$b->{faultingThread}]; my @fr=@{$th->{frames}||[]}; my $imgs=$b->{usedImages}||[];
    my $top=join(",",map{ $_->{symbol}//"?" } @fr[0..2]); next unless $top=~/_pthread_tsd_cleanup/;
    my $rip=$th->{threadState}{rip}{value}; my ($g,$i)=(undef,undef); my @nc;
    for my $m (@$imgs){ my $nm=$m->{name}//""; $g=$m->{base} if $nm eq "GeForceMTLDriver"; $i=$m->{base} if $nm eq "AppleIntelHD4000GraphicsMTLDriver";
      push @nc,$nm if $nm ne "" && ($m->{base}//0) < 0x7ff000000000; }
    $n++; $p{$b->{procName}}++;
    my ($prev)=($b->{vmRegionInfo}//"")=~/\n\s+\S+\s+[0-9a-f]+-([0-9a-f]+)[^\n]*\n--->/;
    printf "  %s %-42s rip=%#x %s %s prev_end=%s\n     non-cache: %s\n", substr($b->{captureTime}//"",0,19), substr($b->{procName}//"?",0,42), $rip,
      (defined $g? sprintf("GeForce+%#x",$rip-$g):"GeForce:absent"), (defined $i? sprintf("HD4000+%#x",$rip-$i):"HD4000:absent"), ($prev//"?"), join(" ",@nc);
  }
  print "  total $n rapoarte; pe proces: ".join(", ",map{"$_=$p{$_}"} sort keys %p)."\n";'
echo "=== pas 2: serviciul cmio acum"
ps -o pid=,lstart=,etime=,command= -p "$(pgrep -f com.apple.cmio.registerassistantservice | head -1)" 2>/dev/null | cut -c1-160
REMOTE
echo "GG_FACETIME_R12b gata $(date '+%F %T')"
} 2>&1 | ts | tee "$OUT"
echo; echo "Raport: $OUT"

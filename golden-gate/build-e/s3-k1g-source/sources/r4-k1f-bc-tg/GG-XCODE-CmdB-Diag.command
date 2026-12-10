#!/bin/bash
# GG-XCODE-CmdB-Diag — de ce cade „Xcode build system” la ⌘B (GG-ISS-020), DOAR CITIRE. Rulează pe iMac, citește MacBook-ul prin SSH.
# Context: 07.12 23:01 proiect nou Command Line Tool, ⌘B → „Unexpected service error. The Xcode build system has crashed.” la Prepare build, 5,3 s.
#   ⌘B a trecut doar pe 06.12 02:35 (Build-GUI-CmdB-E-R1), cu Xcode deschis prin `open --env SWBBUILDSERVICE_PATH/XCBBUILDSERVICE_PATH`
#   spre serviciul Swift Build 6.4.2 nativ Intel; lansatorul obișnuit (/Applications/Xcode.app) avea „env ⌘B” încă deschis (ACUMULAT §3).
# Ce citește (lasă Xcode DESCHIS cât rulează, ca să i se vadă mediul):
#   1 procesele Xcode / serviciul de build și variabilele lor de build (doar cheile SWBBUILDSERVICE_PATH, XCBBUILDSERVICE_PATH, DEVELOPER_DIR,
#     XCODE_DEVELOPER_DIR_PATH, DYLD_*, HAO_*; restul mediului nu se citește)
#   2 lansatorul: dacă setează serviciul de build; serviciul nativ Intel există? serviciul din Xcode-27.2 (arhitectura)
#   3 rapoartele de crash din ultimele 90 min (SWBBuildService, XCBBuildService, Xcode, hao, swift*, clang, ld): proces, excepție, motiv, primele 15 cadre
#   4 jurnalul unificat din ultimele 30 min pentru serviciul de build + refuzurile HAO
#   5 ultimul jurnal de build Xcode (DerivedData), doar liniile cu eroare
# Nu instalează, nu modifică, nu șterge nimic din sistem sau din proiect; pe MacBook scrie doar /tmp/gg-cmdb-diag (șters la final).
# Raport: ~/Desktop/Golden/GG-R4/rapoarte/Xcode-CmdB-Diag-<dată>.txt (+ Dovezi-…tgz cu rapoartele .ips)
set -u
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
G="$HOME/Desktop/Golden"; D="$G/GG-R4"; TARGET="${1:-<user>@<lan-ip>}"; mkdir -p "$D/rapoarte"
STAMP=$(date +%Y%m%d-%H%M%S); OUT="$D/rapoarte/Xcode-CmdB-Diag-$STAMP.txt"; EV="$D/rapoarte/Dovezi-Xcode-CmdB-Diag-$STAMP.tgz"
read -r -d '' REMOTE <<'EOF'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
W=/tmp/gg-cmdb-diag; rm -rf "$W"; mkdir -p "$W/ips"; cd "$W" || exit 1
echo "VIATA_CMDB $(date '+%F %T') pid $$"
exec > >(while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done) 2>&1
t(){ perl -e 'my $s=shift; my $p=fork; if(!$p){setpgrp(0,0); exec @ARGV or exit 127} $SIG{ALRM}=sub{kill "KILL",-$p; exit 124}; alarm $s; waitpid $p,0; my $r=$?; exit(($r & 127) ? 128+($r & 127) : $r>>8)' "$@"; }
s16(){ shasum -a 256 "$1" 2>/dev/null | cut -c1-16; }
echo "=== 0 sistemul"
echo "build $(sw_vers -buildVersion), model $(sysctl -n hw.model), snapshot $(diskutil info / 2>/dev/null | awk -F': *' '/Snapshot UUID/{print $2; exit}'), $(uptime | sed 's/.*up/up/')"
echo "libhao $(s16 /usr/lib/hao/libhao.dylib), lansatorul hao $(s16 /usr/libexec/hao)"
echo
echo "=== 1 procesele Xcode și serviciul de build"
ps -axo pid=,ppid=,etime=,command= | grep -E 'Xcode|SWBBuild|XCBBuild|GoldenGate|BuildService' | grep -v -E 'grep|gg-cmdb' | cut -c1-300 | tee procese.txt
[ -s procese.txt ] || echo "  niciun proces Xcode (Xcode e închis?)"
for p in $(awk '{print $1}' procese.txt); do
  e=$(ps -wwwE -o command= -p "$p" 2>/dev/null | perl -ne 'while(/(?:^| )((?:SWBBUILDSERVICE_PATH|XCBBUILDSERVICE_PATH|DEVELOPER_DIR|XCODE_DEVELOPER_DIR_PATH|DYLD_\w+|HAO_\w+)=.*?)(?= [A-Za-z_][A-Za-z0-9_]*=|$)/g){print "    $1\n"}')
  echo "  pid $p mediu de build: ${e:+
$e}${e:-(niciuna dintre cheile căutate sau mediu necitibil)}"
done
echo
echo "=== 2 lansatorul și serviciile de build"
A=/Applications/Xcode.app; X=/Applications/Xcode-27.2.app
echo "lansator: $(defaults read "$A/Contents/Info" CFBundleIdentifier 2>/dev/null), executabil $(defaults read "$A/Contents/Info" CFBundleExecutable 2>/dev/null)"
codesign --verify --strict "$A" 2>/dev/null && echo "  semnătura lansatorului: validă" || echo "  semnătura lansatorului: INVALIDĂ"
g=$(grep -rlI -E 'SWBBUILDSERVICE_PATH|XCBBUILDSERVICE_PATH' "$A/Contents" 2>/dev/null | head -3)
[ -n "$g" ] && echo "  lansatorul pomenește serviciul de build în: $g" || echo "  lansatorul NU setează SWBBUILDSERVICE_PATH / XCBBUILDSERVICE_PATH (niciun fișier din bundle nu le conține)"
ls -la /opt/local/bin/python3.14 2>&1 | sed 's/^/  interpretor lansator: /'
L=$(find "$HOME/Library/Application Support/GoldenGate" "$HOME/Library/Logs" -maxdepth 3 -name 'Lansare*.log' 2>/dev/null | head -1)
[ -n "$L" ] && { echo "  $L (ultimele 8 linii):"; tail -8 "$L" | cut -c1-240 | sed 's/^/    /'; }
S=$(ls -d "$HOME"/Developer/GoldenGateToolchain/Proba-SwiftBuild-Intel-*/Din-surse/SwiftBuild-Surse-*/Proba-2/ServiceBuild/x86_64-apple-macosx/debug/SWBBuildServiceBundle 2>/dev/null | head -1)
[ -n "$S" ] && echo "serviciul nativ Intel (06.12): $S
    $(file -b "$S" | cut -c1-120), $(stat -f '%z B, %Sm' -t '%F %T' "$S")" || echo "serviciul nativ Intel (06.12): LIPSEȘTE de la calea folosită pe 06.12"
find "$X/Contents" -maxdepth 7 \( -name 'SWBBuildService*' -o -name 'XCBBuildService*' \) -type f -perm -u+x 2>/dev/null | head -4 | while IFS= read -r f; do
  echo "serviciul din Xcode-27.2: ${f#$X/}
    $(file -b "$f" | cut -c1-120)"; done
echo
echo "=== 3 rapoarte de crash (ultimele 90 min)"
find "$HOME/Library/Logs/DiagnosticReports" /Library/Logs/DiagnosticReports -maxdepth 1 -name '*.ips' -mmin -90 2>/dev/null | sort > toate.txt
echo "toate .ips din ultimele 90 min: $(grep -c . toate.txt)"; sed 's|.*/|    |' toate.txt | head -20
grep -E '/(SWBBuild|XCBBuild|Xcode|hao|swift|clang|ld|xcodebuild|SourceKit|com\.apple\.dt\.)[^/]*\.ips$' toate.txt > alese.txt
while IFS= read -r f; do cp "$f" ips/ 2>/dev/null; done < alese.txt
if [ -s alese.txt ]; then
perl -MJSON::PP -e '
for my $f (@ARGV){ open my $h,"<",$f or next; local $/; my $d=<$h>; close $h; my (undef,$body)=split /\n/,$d,2;
  my $b=eval{ JSON::PP->new->relaxed->decode($body) }; (my $n=$f)=~s{.*/}{}; unless($b){ print "  $n: necitibil\n"; next }
  my @img=@{$b->{usedImages}||[]};
  printf "  %s\n    proces %s (%s), pid %s, părinte %s\n", $n, $b->{procPath}//"?", $b->{cpuType}//"?", $b->{pid}//"?", $b->{parentProc}//"?";
  my $e=$b->{exception}||{}; printf "    excepție: %s %s %s\n", $e->{type}//"", $e->{signal}//"", $e->{subtype}//"";
  my $t=$b->{termination}||{}; printf "    terminare: %s %s\n", $t->{namespace}//"", substr($t->{indicator}//"",0,200);
  if(my $a=$b->{asi}){ for my $k (sort keys %$a){ my $v=$a->{$k}; $v=join(" | ",@$v) if ref $v eq "ARRAY"; print "    mesaj ($k): ".substr("$v",0,600)."\n" } }
  my $ft=$b->{faultingThread}//0; my $th=($b->{threads}||[])->[$ft]||{}; my $i=0;
  for my $fr (@{$th->{frames}||[]}){ last if $i>=15; my $im=$img[$fr->{imageIndex}//-1]||{};
    printf "    #%-2d %-30s %s+%s\n", $i++, $im->{name}//"?", $fr->{symbol}//"?", $fr->{symbolLocation}//$fr->{imageOffset}//""; }
}' $(cat alese.txt) 2>&1 | head -150
else echo "  niciun raport pentru serviciul de build / Xcode / hao în ultimele 90 min"; fi
echo
echo "=== 4 jurnalul unificat (ultimele 30 min): serviciul de build și refuzurile HAO"
t 90 log show --last 30m --style compact --predicate 'eventMessage CONTAINS[c] "SWBBuild" OR eventMessage CONTAINS[c] "XCBBuild" OR eventMessage CONTAINS[c] "build service" OR process CONTAINS "BuildService" OR eventMessage CONTAINS "hao-refusal" OR eventMessage CONTAINS "REFUSED call" OR eventMessage CONTAINS "thunk library"' > jurnal.txt 2>/dev/null
echo "linii: $(grep -c . jurnal.txt)"; grep -v '^Timestamp' jurnal.txt | tail -40 | cut -c1-280 | sed 's/^/  /'
echo
echo "=== 5 ultimul jurnal de build Xcode (DerivedData)"
B=$(ls -t "$HOME"/Library/Developer/Xcode/DerivedData/*/Logs/Build/*.xcactivitylog 2>/dev/null | head -1)
if [ -n "$B" ]; then echo "$B ($(stat -f '%Sm' -t '%F %T' "$B"))"; gunzip -c "$B" 2>/dev/null | strings | grep -i -E 'error|crash|service|exited|signal' | awk '!s[$0]++' | head -20 | cut -c1-260 | sed 's/^/  /'
else echo "  niciun jurnal de build în DerivedData"; fi
echo
t 60 tar czf /tmp/gg-cmdb-diag.tgz -C "$W" ips procese.txt toate.txt jurnal.txt 2>/dev/null
cd /tmp; rm -rf "$W"; echo GG_CMDB_REMOTE_END
EOF
{
echo "GG_XCODE_CMDB_DIAG start $(date '+%F %T')"
echo "[$(date +%T)] citesc MacBook-ul prin SSH (≤5 min); lasă Xcode deschis"
ssh -o ConnectTimeout=30 "$TARGET" true 2>/dev/null || { echo "STOP: MacBook-ul nu răspunde prin SSH"; exit 1; }
printf '%s' "$REMOTE" | perl -e 'alarm 300; exec @ARGV' ssh -o ConnectTimeout=30 -o ServerAliveInterval=15 "$TARGET" 'bash -s' 2>&1
scp -q "$TARGET:/tmp/gg-cmdb-diag.tgz" "$EV" 2>/dev/null && echo "[$(date +%T)] dovezi copiate: $EV" || echo "[$(date +%T)] dovezi: nimic de copiat"
ssh -o ConnectTimeout=30 "$TARGET" 'rm -f /tmp/gg-cmdb-diag.tgz; ls -d /tmp/gg-cmdb-diag 2>/dev/null || echo "curățare MacBook: ZERO LEFTOVERS"' 2>&1
echo "GG_XCODE_CMDB_DIAG_END $(date '+%F %T')"
} 2>&1 | tee "$OUT"
echo; echo "Raport: $OUT"; echo "Spune-mi „Gata”."

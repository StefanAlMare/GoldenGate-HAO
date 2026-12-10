#!/bin/bash
# GG-R4-NV-Dupa — auditul C (NVIDIA) după prima pornire R4, pe modulele INSTALATE în snapshotul 0EAC206B
#   (handover GG-E-R4-GO-PHYSICAL-R1 §C: CPU↔GPU, NoCopy, durata de viață, sincronizarea, reluând P10–P13c; lămurirea FAIL-ului 21/22).
#   Rulează pe iMac, lucrează pe MacBook prin SSH. Nimic instalat, nimic modificat în sistem, nicio parolă; programele de probă rulează în
#   procese proprii și încarcă biblioteca instalată din /usr/lib/hao doar în ele. ZERO LEFTOVERS pe MacBook.
#   pas 0 (≤30 s, iMac)   MacBook liber, Xcode/SDK, sursele probelor cu sha-urile lor
#   pas 1 (≤2 min, iMac)  construirea tgtest, tgtestc, k1etest (neschimbate din P13/P13c)
#   pas 2 (≤15 min, MacBook, automat):
#     2.0 pornit pe snapshotul R4; K1f-bc 57b07924 și ingress R4 c79544cf instalate
#     2a  garda de texturi + regresia K1e pe K1f-bc INSTALAT (ca P13c)
#     2b  lămurirea FAIL-ului NVIDIA „atașamente convertite”: aceleași treceri de randare cu texturi create direct Private, FĂRĂ K1f și
#         fără gardă (tgsplit A–G pe ambele GPU; G = cu un pipeline al programului înainte, pentru adaptorul ABI), apoi cu K1f-bc armat
#     2c  fixture-ul P12 neschimbat cu modulul din K1f-bc instalat, din ingress-ul R4 instalat și din amândouă (cursa CPU↔GPU, A/B,
#         Intel 0 conversii, NoCopy, sticla NVIDIA = Intel)
#     2d  durata de viață a marcajului (bclife): adrese refolosite, resurse neconvertite neatinse, coerența după 2000 de cicluri
#     2e  jurnalul probelor și rapoartele de crash ale programelor de probă
#     2f  rapoartele de crash de la pornire (Vremea, ControlCenter, WindowServer, hao), doar citite și copiate în dovezi
set -u
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
G="$HOME/Desktop/Golden"; D="$G/GG-R4"; S="$D/K1f-bc"; T="$D/K1f-tg"; N="$D/NV-Dupa"; E="$G/GG-VREME-R1/K1e"; TARGET="${1:-<user>@<lan-ip>}"; mkdir -p "$D/rapoarte"
STAMP=$(date +%Y%m%d-%H%M%S); OUT="$D/rapoarte/Raport-R4-NV-Dupa-$STAMP.txt"; EV="$D/rapoarte/Dovezi-R4-NV-Dupa-$STAMP.tgz"
SNAPNOU=$(sed -n 's/.*"snapshot_nou": *"\([0-9A-Fa-f-]*\)".*/\1/p' "$G/GG-SNAPSHOT-R4/GG-R4-tranzactie.json" 2>/dev/null | head -1)
CP="/tmp/gg-r4nvd-%C"
SSH=(ssh -o ConnectTimeout=30 -o ServerAliveInterval=30 -o ServerAliveCountMax=40 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=40m "$TARGET")
L=$(mktemp -d /tmp/gg-r4nvd.XXXXXX); trap 'rm -rf "$L"' EXIT
sha() { shasum -a 256 "$1" | awk '{print $1}'; }
read -r -d '' REMOTE <<'EOF'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
W="$HOME/Developer/GG-R4-NVD"
echo "VIATA_NVD $(date '+%F %T') pid $$"
cd "$W" || { echo "STOP: nu pot intra în $W"; echo GG_NVD_REMOTE_END; exit 1; }
exec > >(while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done) 2>&1
t(){ perl -e 'my $s=shift; my $p=fork; if(!$p){setpgrp(0,0); exec @ARGV or exit 127} $SIG{ALRM}=sub{kill "KILL",-$p; exit 124}; alarm $s; waitpid $p,0; my $r=$?; exit(($r & 127) ? 128+($r & 127) : $r>>8)' "$@"; }
sig(){ case $1 in 124) echo "TIMEOUT";; 13[0-9]|14[0-9]) echo "semnal $(( $1-128 ))";; *) echo "rc=$1";; esac; }
fin(){ mkdir -p dovezi; cp -f *.out *.err out-*.txt err-*.txt build-*.err dovezi/ 2>/dev/null
  t 60 tar czf /tmp/gg-r4-nvd-dovezi.tgz -C "$W" dovezi 2>/dev/null && echo "dovezi: $(du -k /tmp/gg-r4-nvd-dovezi.tgz | cut -f1) KB"
  cd "$HOME"; rm -rf "$W"; echo GG_NVD_REMOTE_END; exit 0; }
touch "$W/t0"; S0=$(date '+%F %T')
K=/usr/lib/hao/libGGKeplerFramebuffer.dylib; I=/usr/lib/hao/libGGMetalABIIngress.dylib; SNAPNOU=$(tr a-f A-F < snap.txt 2>/dev/null)
echo "=== 2.0: snapshotul de pornire și modulele instalate"
SU=$(diskutil info / 2>/dev/null | awk -F': *' '/Snapshot UUID/{print $2; exit}' | tr a-f A-F)
echo "sistem: $(sw_vers -productVersion) ($(sw_vers -buildVersion)); pornit pe ${SU:-?} (așteptat ${SNAPNOU:-?}); uptime: $(uptime | sed 's/.*up/up/')"
hk=$(shasum -a 256 "$K" 2>/dev/null | cut -c1-16); hi=$(shasum -a 256 "$I" 2>/dev/null | cut -c1-16)
echo "instalat: K1f-bc $hk (așteptat 57b07924b3696b8d), ingress $hi (așteptat c79544cf09074d2b)"
[ "$hk" = 57b07924b3696b8d ] && [ "$hi" = c79544cf09074d2b ] || { echo "STOP: modulele instalate nu sunt cele R4"; fin; }
[ -n "$SNAPNOU" ] && [ "$SU" != "$SNAPNOU" ] && echo "ATENȚIE: snapshotul de pornire nu e cel din dovada tranzacției (continui: modulele sunt cele R4)"
echo "GPU: $(system_profiler SPDisplaysDataType 2>/dev/null | awk -F': ' '/Chipset Model/{printf "%s; ", $2}')"
[ -x tgtest ] && [ -x tgtestc ] && [ -x k1etest ] && [ -f p12.m ] && [ -f bcshim.c ] && [ -f tgsplit.m ] && [ -f bclife.m ] || { echo "STOP: lipsesc fișierele probei"; fin; }
echo "--- construire pe MacBook (ca în P12/P13c; ≤5 min)"
t 85 xcrun clang -c -O2 -Wall -Wextra -o bcshim.o bcshim.c 2> build-shim.err
t 85 xcrun clang -c -fobjc-arc -O1 -Wno-deprecated-declarations -Wno-arc-performSelector-leaks -Dmain=nv7_main -o nv7.o nv7.m 2> build-nv7.err
t 85 xcrun clang -c -fobjc-arc -O1 -Wno-deprecated-declarations -Dmain=nv11_main -o nv11.o nv11.m 2> build-nv11.err
t 85 xcrun clang -c -fobjc-arc -O1 -Wno-deprecated-declarations -Wno-arc-performSelector-leaks -o p12.o p12.m 2> build-p12.err
t 85 xcrun clang -o p12s p12.o nv7.o nv11.o bcshim.o -framework Cocoa -framework Foundation -framework Metal -framework QuartzCore -framework IOSurface -framework ImageIO -framework CoreServices -framework CoreGraphics 2> build-link.err
t 85 xcrun clang -fno-objc-arc -O1 -Wall -Wno-deprecated-declarations -o tgsplit tgsplit.m bcshim.o -framework Foundation -framework Metal 2> build-tgsplit.err
t 85 xcrun clang -fno-objc-arc -O1 -Wall -Wno-deprecated-declarations -o bclife bclife.m bcshim.o -framework Foundation -framework Metal 2> build-bclife.err
for x in p12s tgsplit bclife; do [ -x $x ] && echo "  $x construit" || echo "  $x NU s-a construit: $(grep -a -h -E 'error|undefined' build-*.err | head -3 | tr '\n' ' ' | cut -c1-300)"; done
echo "=== 2a: garda de texturi + regresia K1e pe K1f-bc INSTALAT (≤4 min)"
s=$(date +%s); t 120 ./tgtest "$K" > tg.out 2> tg.err; r=$?; echo "tgtest: $(sig $r) în $(( $(date +%s)-s )) s"
grep -a -E '^TGT (FAIL|REZULTAT)|^TGT statistici' tg.out | sed 's/^TGT //' | cut -c1-220
s=$(date +%s); t 120 ./tgtestc "$K" > tgc.out 2> tgc.err; r=$?; echo "tgtestc (legat de Cocoa/QuartzCore): $(sig $r) în $(( $(date +%s)-s )) s"
grep -a -E '^TGT (FAIL|REZULTAT)' tgc.out | sed 's/^TGT //' | cut -c1-220
echo "semnătura căderii din procesul copil NVIDIA (ca în P13b/P13c?): $(grep -a -h -o "reason: '[^']*'" tg.err tgc.err | sort | uniq -c | tr '\n' ' ' | cut -c1-300)"
grep -a -h -E 'GeForceMTLDriver|newRenderPipelineState|createVertexStage' tg.err | head -6 | cut -c1-200 | sed 's/^/    /'
s=$(date +%s); t 60 ./k1etest "$K" > k1e.out 2> k1e.err; r=$?; echo "k1etest: $(sig $r) în $(( $(date +%s)-s )) s; $(grep -a '^K1E REZULTAT' k1e.out | cut -c1-160)"
echo "=== 2b: lămurirea FAIL-ului NVIDIA din garda de texturi (tgsplit, fără K1f și fără gardă; fiecare caz într-un proces separat, ≤30 s)"
if [ -x tgsplit ]; then
  for g in intel nvidia; do for c in A B C D E F G; do
    t 30 ./tgsplit $g $c > ts-$g-$c.out 2> ts-$g-$c.err; r=$?
    res=$(grep -a '^TS REZ' ts-$g-$c.out | sed 's/^TS REZ //'); why=$(grep -a -h -o "reason: '[^']*'\|failed assertion.*" ts-$g-$c.err | head -1 | cut -c1-140); abi=$(grep -a -c 'GG_E_R4_ABI' ts-$g-$c.err)
    last=$(grep -a '^TS ' ts-$g-$c.out | grep -v '^TS REZ' | tail -1 | sed 's/^TS //' | cut -c1-90)
    echo "  fără K1f  $g $c: ${res:-CĂZUT} ($(sig $r)); linii adaptor ABI: $abi${why:+ — $why}$([ -z "$res" ] && echo " — ultimul pas: $last")"
  done; done
  for c in C F G; do
    t 30 env GG_BC_LIB="$K" GG_BC_TG=1 ./tgsplit nvidia $c > tsk-nvidia-$c.out 2> tsk-nvidia-$c.err; r=$?
    res=$(grep -a '^TS REZ' tsk-nvidia-$c.out | sed 's/^TS REZ //'); why=$(grep -a -h -o "reason: '[^']*'" tsk-nvidia-$c.err | head -1 | cut -c1-140)
    echo "  cu K1f-bc instalat armat  nvidia $c: ${res:-CĂZUT} ($(sig $r))${why:+ — $why}"
  done
  echo "  adaptorul ABI în tgsplit NVIDIA: $(cat ts-nvidia-*.err 2>/dev/null | grep -a -o 'GG_E_R4_ABI [A-Z0-9_]*[ A-Z_]*' | sort | uniq -c | tr '\n' ';' | cut -c1-300)"
  grep -a -h -E 'GeForceMTLDriver|newRenderPipelineState|createVertexStage' ts-nvidia-*.err 2>/dev/null | sed -E 's/0x[0-9a-f]+/0x…/g' | sort | uniq -c | sort -rn | head -6 | cut -c1-200 | sed 's/^/    stivă: /'
else echo "  tgsplit nu s-a construit: cazul rămâne NOT_VERIFIED"; fi
mkdir -p dovezi/cadre
run(){ local tag=$1; shift; t 120 env "$@" > out-$tag.txt 2> err-$tag.txt; local rc=$?; grep -a -E '^(REZULTAT|NU |MODUL|BUFCOH|SHIM stare)' out-$tag.txt | cut -c1-260 | sed 's/^/  /'; [ $rc = 0 ] || echo "  ieșire $tag: $(sig $rc); stderr: $(grep -av '^GG_' err-$tag.txt | tail -2 | tr '\n' ' ' | cut -c1-200)"; return 0; }
pxdiff(){ perl -e 'local $/; open A,"<",$ARGV[0] or die "lipsește $ARGV[0]\n"; binmode A; my $a=<A>; open B,"<",$ARGV[1] or die "lipsește $ARGV[1]\n"; binmode B; my $b=<B>;
  die "mărimi diferite\n" if length $a != length $b; my ($n,$m)=(0,0); my $p=length($a)/4;
  for my $i (0..$p-1){ next if substr($a,$i*4,4) eq substr($b,$i*4,4); my $d=0; for my $c (0..3){ my $x=abs(ord(substr($a,$i*4+$c,1))-ord(substr($b,$i*4+$c,1))); $d=$x if $x>$d } $n++; $m=$d if $d>$m }
  print "$n din $p pixeli diferă, diferență maximă $m\n"' "$1" "$2" 2>&1; }
if [ -x p12s ]; then
  echo "=== 2c: fixture-ul P12 neschimbat cu modulul din bibliotecile INSTALATE (≤6 min)"
  echo "--- K1f-bc instalat, cu garda armată în același proces"
  run k1-nv-MW GG_BC_LIB="$K" GG_BC_TG=1 ./p12s --modul race nvidia MW 3000 8 0
  run k2-nv-lung GG_BC_LIB="$K" GG_BC_TG=1 ./p12s --modul race nvidia MW 10000 8 0
  echo "  A/B: modulul oprit (GG_BUFCOH_DISABLE=1): defectul trebuie să reapară"
  run k3-nv-MW-oprit GG_BUFCOH_DISABLE=1 GG_BC_LIB="$K" ./p12s --modul race nvidia MW 3000 8 0
  run k4-in-MW GG_BC_LIB="$K" GG_BC_TG=1 ./p12s --modul race intel MW 3000 8 0
  run k5-nv-nocopy GG_BC_LIB="$K" ./p12s --modul nocopy nvidia
  run k6-nv-sticla GG_BC_LIB="$K" GG_BC_TG=1 ./p12s --modul scena nvidia dovezi/cadre nv-sticla
  run k7-in-sticla GG_BC_LIB="$K" GG_BC_TG=1 ./p12s --modul scena intel dovezi/cadre in-sticla
  echo "  sticla NVIDIA față de Intel (ambele cu modulul instalat): $(pxdiff dovezi/cadre/nv-sticla-cadre.raw dovezi/cadre/in-sticla-cadre.raw)"
  echo "--- ingress R4 instalat (constructorul tace în afara WindowServer)"
  run i1-nv-MW GG_BC_LIB="$I" ./p12s --modul race nvidia MW 3000 8 0
  echo "--- amândouă, ingress-ul încărcat înainte (ca în WindowServer): o singură instalare"
  run d1-nv-MW GG_BC_PRE="$I" GG_BC_LIB="$K" GG_BC_TG=1 ./p12s --modul race nvidia MW 3000 8 0
else echo "=== 2c: p12s nu s-a construit: NOT_VERIFIED"; fi
if [ -x bclife ]; then
  echo "=== 2d: durata de viață a marcajului (bclife, ≤4 min)"
  for x in "l1-nv nvidia 2000 GG_BC_LIB=$K" "l2-nv-oprit nvidia 300 GG_BUFCOH_DISABLE=1 GG_BC_LIB=$K" "l3-in intel 500 GG_BC_LIB=$K" "l4-nv-ingress nvidia 500 GG_BC_LIB=$I"; do
    set -- $x; tag=$1; g=$2; n=$3; shift 3
    t 120 env "$@" ./bclife $g $n > out-$tag.txt 2> err-$tag.txt; r=$?
    echo "  $tag ($(sig $r)):"; grep -a '^BCL ' out-$tag.txt | sed 's/^BCL /    /' | cut -c1-220
  done
else echo "=== 2d: bclife nu s-a construit: NOT_VERIFIED"; fi
echo "=== 2e: jurnalul probelor (≤60 s) și rapoartele de crash"
t 55 log show --start "$S0" --style compact --predicate '(process == "p12s" OR process == "tgtest" OR process == "tgtestc" OR process == "tgsplit" OR process == "bclife") AND (eventMessage CONTAINS "GG_BUFCOH" OR eventMessage CONTAINS "GG_TEXGUARD" OR eventMessage CONTAINS "GG_E_R4_NATIVE")' > jurnal.out 2>&1
sed -E 's/^[0-9-]+ [0-9:.]+ +[A-Za-z]+ +//; s/\[[0-9]+:[0-9a-f]+\]//; s/arg=[0-9]+/arg=N/' jurnal.out | grep -a 'GG_' | cut -c1-170 | sort | uniq -c | sort -rn | head -10 | sed 's/^/  /'
sleep 3; ips=$(find "$HOME/Library/Logs/DiagnosticReports" -maxdepth 1 \( -name 'tgtest*' -o -name 'k1etest-*' -o -name 'p12s-*' -o -name 'tgsplit-*' -o -name 'bclife-*' \) -newer "$W/t0" 2>/dev/null)
if [ -n "$ips" ]; then mkdir -p dovezi; for f in $ips; do cp "$f" dovezi/; rm -f "$f"; echo "  raport de crash al probei (copiat în dovezi, șters din DiagnosticReports): $(basename "$f")"; done; else echo "  niciun raport de crash al programelor de probă"; fi
echo "=== 2f: rapoartele de crash de la pornire (doar citire, copiate în dovezi): Vremea, ControlCenter, WindowServer, hao"
BOOT=$(sysctl -n kern.boottime | sed 's/^{ sec = \([0-9]*\),.*/\1/'); touch -t $(date -r $BOOT +%Y%m%d%H%M.%S) tb 2>/dev/null
mkdir -p dovezi/crash
for f in $(find "$HOME/Library/Logs/DiagnosticReports" /Library/Logs/DiagnosticReports -maxdepth 1 \( -name 'Weather-*.ips' -o -name 'WeatherMenu-*.ips' -o -name 'ControlCenter-*.ips' -o -name 'WindowServer-*.ips' -o -name 'hao-*.ips' \) -newer tb 2>/dev/null); do
  cp "$f" dovezi/crash/ 2>/dev/null
  echo "  $(basename "$f"): $(grep -a -m1 -o '"exception" *: *{[^}]*}' "$f" | grep -a -o '"type" *: *"[^"]*"\|"signal" *: *"[^"]*"' | tr '\n' ' ')| $(grep -a -m6 -o '"symbol" *: *"[^"]*"' "$f" | sed 's/"symbol" *: *//' | tr '\n' ' ' | cut -c1-230)"
  grep -a -m1 -o '"procPath" *: *"[^"]*"' "$f" | sed 's/^/      /'
  grep -a -o '"asi" *: *{[^}]*}' "$f" | head -1 | cut -c1-300 | sed 's/^/      /'
done
echo "  jurnalul Vremii de la pornire (aserții Metal, validare, GG_; ≤60 s), copiat în dovezi/crash/weather-log.txt"
t 60 log show --start "$(date -r $BOOT '+%F %T')" --style compact --predicate '(process == "Weather" OR process == "WeatherMaps") AND (eventMessage CONTAINS[c] "assert" OR eventMessage CONTAINS[c] "validation" OR eventMessage CONTAINS "GG_" OR eventMessage CONTAINS "MTL")' > dovezi/crash/weather-log.txt 2>&1
sed -E 's/^[0-9-]+ [0-9:.]+ +[A-Za-z]+ +//; s/\[[0-9]+:[0-9a-f]+\]//; s/0x[0-9a-f]+/0x…/g' dovezi/crash/weather-log.txt | grep -a -v '^Timestamp\|^Filtering' | cut -c1-200 | sort | uniq -c | sort -rn | head -12 | sed 's/^/    /'
echo "=== concluzie pe MacBook"
echo "  garda (K1f-bc instalat): $(grep -a '^TGT REZULTAT' tg.out | sed 's/^TGT REZULTAT //'); cu Cocoa: $(grep -a '^TGT REZULTAT' tgc.out | sed 's/^TGT REZULTAT //'); K1e: $(grep -a '^K1E REZULTAT' k1e.out | sed 's/^K1E REZULTAT //')"
echo "  tgsplit fără K1f: $(for f in ts-*.out; do [ -f "$f" ] || continue; x=${f#ts-}; x=${x%.out}; r=$(grep -a '^TS REZ' "$f" | awk '{print $NF}'); printf '%s=%s ' "$x" "${r:-CĂZUT}"; done)"
for f in out-*.txt; do [ -f "$f" ] || continue; tg=${f#out-}; tg=${tg%.txt}; l=$(grep -a -E '^(REZULTAT|BCL REZULTAT)' "$f" | tail -1 | cut -c1-160); c=$(grep -a '^BUFCOH contoare' "$f" | sed 's/^BUFCOH contoare: //' | cut -c1-140)
  echo "  $tg: ${l:-FĂRĂ REZULTAT}${c:+ | $c}"; done
fin
EOF
{
echo "GG_R4_NV_DUPA start $(date '+%F %T')"
echo "=== pas 0: verificări (≤30 s)"
busy=$("${SSH[@]}" 'pgrep -f "Developer/GG-(R3[0-9]b?|R4[0-9]b?|R4-K1F|R4-BC|R4-NVD|VREME-P[0-9]+|NVFLICKER-P[0-9]+|SNAP-DUPA|NSURL|PYSPAWN|AGGSPI|MODA|R3-DOCK|DOCK-R|A-SEC|ORIENT)" | tr "\n" " "' 2>/dev/null) || { echo "STOP: MacBook-ul nu răspunde prin SSH"; exit 1; }
[ -z "${busy// /}" ] || { echo "STOP: pe MacBook rulează deja o probă (pid $busy); las-o să termine"; exit 1; }
cc=$(xcrun --find clang 2>/dev/null); sdk=/Applications/Xcode.app/Contents/Developer/Platforms/MacOSX.platform/Developer/SDKs/MacOSX26.5.sdk
[ -d "$sdk" ] || sdk=$(xcrun --sdk macosx --show-sdk-path 2>/dev/null)
[ -x "$cc" ] && [ -d "$sdk" ] || { echo "STOP: lipsește clang sau SDK-ul pe iMac (nu instalez nimic)"; exit 1; }
echo "[$(date +%T)] iMac: $("$cc" --version | head -1); SDK $(basename "$sdk"); snapshot R4 așteptat: ${SNAPNOU:-? (GG-R4-tranzactie.json lipsește)}"
ok=1
for w in "$T/tgtest.m 0e549181b3b7a16466cb7b570e73ab171e232eebc8da98663e70bbb62e162263" "$T/k1etest.m e115b689396428be44e78fd44946286db9936f920b1cf37a42509c68b6ec2729" \
         "$E/gg_at.h 05e9af793b58f478af0536e8783db72bf46f4954518a45a398c42dc6f8714ef0" \
         "$S/bcshim.c 73b5918340b2f938022132d1ae47d25f58ee60a4ba20fe3b4c8bc7083276a3d7" "$S/p12.m 11bcd7d93b1087c47c09d9a7e8f46b1f011a4b01b4c845c31880265ee037f706" \
         "$S/nv7.m ac2c683ba38ae1525b69df64d231806b06bb34da06e6b4d4e43e097009412521" "$S/nv11.m e29320e0464e3592ea28ce9af3cda49115b629c7c55b0d11df0c090e4031de2f" \
         "$N/tgsplit.m b949884f9cf5abbddae42f59a65723f6cea37ebc51d4e37f859d4db4fdc5452c" "$N/bclife.m 1e147d145ab77bf2cbcd46216836f6ca7cac0dcb30a2bd4cb3a55416a31ecb93"; do
  set -- $w; [ -f "$1" ] && [ "$(sha "$1")" = "$2" ] && echo "neschimbat: ${1#$G/} ${2:0:8}" || { echo "STOP: $1 lipsește sau diferă"; ok=0; }
done
[ $ok = 1 ] || exit 1
echo "=== pas 1: construire pe iMac (≤2 min; aceleași rețete ca în P13c)"
MF=(-arch x86_64 -isysroot "$sdk" -mmacosx-version-min=15.0 -O2 -fno-objc-arc -fblocks -Wno-deprecated-declarations)
perl -e 'alarm 60; exec @ARGV' "$cc" "${MF[@]}" -Wall -Wno-unguarded-availability-new "$T/tgtest.m" -framework Foundation -framework Metal -o "$L/tgtest" >> "$L/cc.log" 2>&1 || { echo "STOP: tgtest nu se construiește"; tail -5 "$L/cc.log"; exit 1; }
perl -e 'alarm 60; exec @ARGV' "$cc" "${MF[@]}" -Wall -Wno-unguarded-availability-new "$T/tgtest.m" -framework Foundation -framework Metal -framework Cocoa -framework QuartzCore -o "$L/tgtestc" >> "$L/cc.log" 2>&1 || { echo "STOP: tgtestc nu se construiește"; exit 1; }
perl -e 'alarm 60; exec @ARGV' "$cc" -arch x86_64 -isysroot "$sdk" -mmacosx-version-min=15.0 -O1 -fno-objc-arc -Wall -Wno-deprecated-declarations -Wno-unguarded-availability-new "$T/k1etest.m" -I "$E" -framework Foundation -framework Metal -o "$L/k1etest" >> "$L/cc.log" 2>&1 || { echo "STOP: k1etest nu se construiește"; exit 1; }
for x in tgtest tgtestc k1etest; do codesign --force --sign - "$L/$x" >/dev/null 2>&1; done
printf '%s\n' "$SNAPNOU" > "$L/snap.txt"
echo "[$(date +%T)] programele de probă construite; copiez pe MacBook"
"${SSH[@]}" 'rm -rf "$HOME/Developer/GG-R4-NVD" /tmp/gg-r4-nvd.txt /tmp/gg-r4-nvd-dovezi.tgz; mkdir -p "$HOME/Developer/GG-R4-NVD"' 2>&1
scp -q -o ControlPath="$CP" "$L/tgtest" "$L/tgtestc" "$L/k1etest" "$L/snap.txt" "$S/p12.m" "$S/nv7.m" "$S/nv11.m" "$S/bcshim.c" "$N/tgsplit.m" "$N/bclife.m" "$TARGET:Developer/GG-R4-NVD/" || { echo "STOP: copierea a eșuat"; "${SSH[@]}" 'rm -rf "$HOME/Developer/GG-R4-NVD"'; exit 1; }
st=$(printf '%s' "$REMOTE" | "${SSH[@]}" 'cat > "$HOME/Developer/GG-R4-NVD/nvd.sh"; nohup bash "$HOME/Developer/GG-R4-NVD/nvd.sh" > /tmp/gg-r4-nvd.txt 2>&1 & echo "@@PID $!"' 2>&1)
RP=$(printf '%s\n' "$st" | sed -n 's/^@@PID \([0-9][0-9]*\)$/\1/p' | tail -1)
[ -n "$RP" ] || { echo "STOP: pornirea pe MacBook a eșuat: $st"; exit 1; }
echo "[$(date +%T)] pornit pe MacBook (pid $RP); aștept prima linie (maximum 30 s)"
ok=0; for i in 1 2 3 4 5 6; do sleep 5; "${SSH[@]}" 'grep -q "^VIATA_NVD" /tmp/gg-r4-nvd.txt 2>/dev/null' && { ok=1; break; }; done
if [ $ok = 0 ]; then
  echo "STOP: testul de viață a eșuat (fără prima linie în 30 s). Stare:"
  "${SSH[@]}" "ps -o pid,etime,stat,command -p $RP 2>&1 | cut -c1-200; head -c 600 /tmp/gg-r4-nvd.txt; kill -9 $RP 2>/dev/null; rm -rf \$HOME/Developer/GG-R4-NVD /tmp/gg-r4-nvd.txt" 2>&1 | sed 's/^/    /'
  ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1; echo "GG_R4_NV_DUPA_END (eșuat la testul de viață)"; exit 1
fi
echo "[$(date +%T)] test de viață trecut"
n=0; fin=0; t0=$(date +%s); last=$t0; lp=$t0; fail=0; pas="(început)"
PULS='ps -axo pid=,ppid=,etime=,pcpu=,comm= | awk -v r='"$RP"' '"'"'{pp[$1]=$2; l[$1]=$0} END{for(p in pp){q=p; n=0; while(q!="" && q!=r && n<50){q=pp[q]; n++} if(q==r && p!=r) print l[p]}}'"'"' | awk '"'"'$5 !~ /(bash|sh|sleep|perl|ps|awk|date|sed|grep|tr|cut|wc|cat|tee)$/ {c=$5; sub(/.*\//,"",c); printf "%s %s %s%%; ", c, $3, $4}'"'"'; echo; uptime | sed "s/.*load averages*: *//"'
for i in $(seq 1 240); do
  sleep 5
  chunk=$("${SSH[@]}" "f=/tmp/gg-r4-nvd.txt; c=\$(wc -l < \$f 2>/dev/null | tr -d ' '); c=\${c:-0}; [ \$c -gt $n ] && sed -n \"$((n+1)),\${c}p\" \$f; echo \"@@C \$c\"; kill -0 $RP 2>/dev/null && echo '@@VIU 1' || echo '@@VIU 0'" 2>/dev/null) || { fail=$((fail+1)); [ $fail -ge 6 ] && echo "[$(date +%T)] ATENȚIE: SSH nu răspunde de $((fail*5)) s"; continue; }
  fail=0
  c=$(printf '%s\n' "$chunk" | sed -n 's/^@@C \([0-9][0-9]*\)$/\1/p' | tail -1); [ -n "$c" ] || continue
  new=$(printf '%s\n' "$chunk" | grep -v '^@@' | grep -v '^$'); [ -n "$new" ] && { printf '%s\n' "$new"; pas=$(printf '%s\n' "$new" | tail -1 | sed 's/^\[[0-9:]*\] *//' | cut -c1-90); }
  [ "$c" -gt "$n" ] && { n=$c; last=$(date +%s); lp=$last; }
  printf '%s\n' "$chunk" | grep -q GG_NVD_REMOTE_END && { fin=1; break; }
  if printf '%s\n' "$chunk" | grep -q '^@@VIU 0'; then
    sleep 2; rest=$("${SSH[@]}" "sed -n '$((n+1)),\$p' /tmp/gg-r4-nvd.txt" 2>/dev/null); [ -n "$rest" ] && printf '%s\n' "$rest"
    printf '%s\n' "$rest" | grep -q GG_NVD_REMOTE_END && { fin=1; break; }
    echo "[$(date +%T)] STOP: procesul de pe MacBook (pid $RP) nu mai există și n-a ajuns la final"; break
  fi
  now=$(date +%s)
  if [ $((now-last)) -ge 30 ] && [ $((now-lp)) -ge 30 ]; then lp=$now
    pl=$("${SSH[@]}" "$PULS" 2>/dev/null); act=$(printf '%s\n' "$pl" | sed -n 1p); ld=$(printf '%s\n' "$pl" | sed -n 2p)
    echo "[$(date +%T)] (puls) $(( (now-last)/60 ))m$(( (now-last)%60 ))s fără linii noi, total $(( (now-t0)/60 )) min | pas: $pas | activ: ${act:-nimic în afară de script} | load: ${ld:-?}"
  fi
done
[ $fin = 1 ] || echo "ATENȚIE: proba n-a terminat normal; ieșirea rămâne pe MacBook în /tmp/gg-r4-nvd.txt"
scp -q -o ControlPath="$CP" "$TARGET:/tmp/gg-r4-nvd-dovezi.tgz" "$EV" 2>/dev/null && echo "[$(date +%T)] dovezi copiate: $EV" || echo "[$(date +%T)] dovezi: nimic de copiat"
[ $fin = 1 ] && "${SSH[@]}" 'rm -f /tmp/gg-r4-nvd.txt /tmp/gg-r4-nvd-dovezi.tgz; ls -d "$HOME/Developer/GG-R4-NVD" /tmp/gg-r4-nvd.txt /tmp/gg-r4-nvd-dovezi.tgz 2>/dev/null || echo "curățare MacBook: ZERO LEFTOVERS"' 2>&1
ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1
echo "GG_R4_NV_DUPA_END $(date '+%F %T')"
} 2>&1 | tee "$OUT"
echo; echo "Raport: $OUT"; echo "Spune-mi „Gata”."

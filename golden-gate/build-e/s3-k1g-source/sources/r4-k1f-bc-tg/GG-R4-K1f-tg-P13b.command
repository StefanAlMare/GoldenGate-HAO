#!/bin/bash
# GG-R4-K1f-tg-P13b — reia DOAR proba P13 a gărzii de texturi, cu biblioteca K1f-tg deja construită (2e6543bc…, păstrată în
#   ~/Desktop/Golden/GG-R4/K1f-tg/build), fără recompilarea ei. Nimic instalat, nimic modificat în sistem, nicio parolă.
# De ce: în P13 (18:17) cazurile Intel au trecut toate, dar programul de probă a căzut la verificarea de randare: un program nativ
#   simplu nu are shim-ul de layout Metal 27 al adaptorului, iar driverul 2019 cade la primul pipeline de randare
#   (-[_MTLFunctionInternal attributes], documentat în metal-adapter/README). Defect al probei, nu al gărzii. Cazurile NVIDIA nu au rulat.
#   tgtest nou: verificarea atașamentelor fără pipeline (MSAA curățat și rezolvat, adâncime curățată și citită prin blit), în proces copil.
#   Regresia K1e a trecut deja cu aceeași bibliotecă (PASS 18:17) și nu se repetă.
#   pas 0 (≤30 s) verificări: MacBook liber, biblioteca păstrată = 2e6543bc…, TexGuard.m = sursa ei (bca114e4…)
#   pas 1 (≤60 s, iMac) construire: doar tgtest
#   pas 2 (≤3 min, MacBook) P13b: tgtest cu biblioteca păstrată
# ZERO LEFTOVERS pe MacBook și în /tmp.
set -u
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
G="$HOME/Desktop/Golden"; D="$G/GG-R4"; S="$D/K1f-tg"; TARGET="${1:-<user>@<lan-ip>}"; mkdir -p "$D/rapoarte"
STAMP=$(date +%Y%m%d-%H%M%S); OUT="$D/rapoarte/Raport-R4-K1f-tg-P13b-$STAMP.txt"; EV="$D/rapoarte/Dovezi-R4-K1f-tg-P13b-$STAMP.tgz"
CP="/tmp/gg-r4k1f-%C"
SSH=(ssh -o ConnectTimeout=30 -o ServerAliveInterval=30 -o ServerAliveCountMax=40 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=30m "$TARGET")
L=$(mktemp -d /tmp/gg-k1f.XXXXXX); trap 'rm -rf "$L"' EXIT
sha() { shasum -a 256 "$1" | awk '{print $1}'; }
read -r -d '' REMOTE <<'EOF'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
W="$HOME/Developer/GG-R4-K1F"
echo "VIATA_K1F $(date '+%F %T') pid $$"
cd "$W" || { echo "STOP: nu pot intra în $W"; echo GG_K1F_REMOTE_END; exit 1; }
exec > >(while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done) 2>&1
t(){ perl -e 'my $s=shift; my $p=fork; if(!$p){setpgrp(0,0); exec @ARGV or exit 127} $SIG{ALRM}=sub{kill "KILL",-$p; exit 124}; alarm $s; waitpid $p,0; my $r=$?; exit(($r & 127) ? 128+($r & 127) : $r>>8)' "$@"; }
sig(){ case $1 in 124) echo "TIMEOUT";; 13[0-9]|14[0-9]) echo "semnal $(( $1-128 ))";; *) echo "rc=$1";; esac; }
fin(){ mkdir -p dovezi; cp -f tg.out tg.err dovezi/ 2>/dev/null; t 60 tar czf /tmp/gg-r4-k1f-dovezi.tgz -C "$W" dovezi 2>/dev/null && echo "dovezi: $(du -k /tmp/gg-r4-k1f-dovezi.tgz | cut -f1) KB"
  cd "$HOME"; rm -rf "$W"; echo GG_K1F_REMOTE_END; exit 0; }
touch "$W/t0"
echo "=== pas 2: pe MacBook (≤4 min)"
echo "sistem: $(sw_vers -productVersion) ($(sw_vers -buildVersion)); instalat acum: libGGKeplerFramebuffer $(shasum -a 256 /usr/lib/hao/libGGKeplerFramebuffer.dylib 2>/dev/null | cut -c1-12)"
[ -x tgtest ] && [ -f libGGKeplerFramebuffer.dylib ] || { echo "STOP: lipsesc fișierele probei"; fin; }
echo "--- P13b: garda de descriptori (≤120 s)"
s=$(date +%s); t 120 ./tgtest "$W/libGGKeplerFramebuffer.dylib" > tg.out 2> tg.err; r=$?
echo "programul: $(sig $r) în $(( $(date +%s)-s )) s"
grep '^TGT' tg.out | sed 's/^TGT //' | cut -c1-260
grep -a -E '^GG_TEXGUARD|failed assertion|TGT_CONTROL|TGT_MEM|cannot be allocated|emoryless' tg.err | cut -c1-200 | sort | uniq -c | sort -rn | head -16 | sed 's/^/  stderr: /'
sleep 3; ips=$(find "$HOME/Library/Logs/DiagnosticReports" -maxdepth 1 -name 'tgtest-*' -newer "$W/t0" 2>/dev/null)
if [ -n "$ips" ]; then mkdir -p dovezi; for f in $ips; do cp "$f" dovezi/; rm -f "$f"; echo "  raport de crash al probei (copiat în dovezi, șters din DiagnosticReports): $(basename "$f")"; done; else echo "  niciun raport de crash al programelor de probă"; fi
echo "REZULTAT P13b: garda $(grep '^TGT REZULTAT' tg.out | sed 's/^TGT REZULTAT //'); regresia K1e: PASS deja în P13 18:17 (aceeași bibliotecă)"
fin
EOF
{
echo "GG_R4_K1F_P13b start $(date '+%F %T')"
echo "=== pas 0: verificări (≤30 s)"
echo "[$(date +%T)] verific MacBook-ul prin SSH"
busy=$("${SSH[@]}" 'pgrep -f "Developer/GG-(R3[0-9]b?|R4[0-9]b?|R4-K1F|VREME-P[0-9]+|NVFLICKER-P[0-9]+|SNAP-DUPA|NSURL|PYSPAWN|AGGSPI|MODA|R3-DOCK|DOCK-R|A-SEC|ORIENT)" | tr "\n" " "' 2>/dev/null) || { echo "STOP: MacBook-ul nu răspunde prin SSH"; exit 1; }
[ -z "${busy// /}" ] || { echo "STOP: pe MacBook rulează deja o probă (pid $busy); las-o să termine"; exit 1; }
xcode-select -p >/dev/null 2>&1 || { echo "STOP: pe iMac nu e selectat Xcode/CLT (nu instalez nimic)"; exit 1; }
cc=$(xcrun --find clang 2>/dev/null); nmx=$(xcrun --find nm 2>/dev/null); sdk=/Applications/Xcode.app/Contents/Developer/Platforms/MacOSX.platform/Developer/SDKs/MacOSX26.5.sdk
[ -d "$sdk" ] || sdk=$(xcrun --sdk macosx --show-sdk-path 2>/dev/null)
[ -x "$cc" ] && [ -x "$nmx" ] && [ -d "$sdk" ] || { echo "STOP: lipsește clang, nm sau SDK-ul pe iMac"; exit 1; }
echo "[$(date +%T)] iMac: $("$cc" --version | head -1); sdk $(basename "$sdk")"
ok=1
LIB="$S/build/libGGKeplerFramebuffer.dylib"
[ -f "$LIB" ] && [ "$(sha "$LIB")" = 2e6543bc90ed92a3118fd723406eb15b0948f614b99f2ee514ad8c17c81103ec ] && echo "biblioteca păstrată K1f-tg = 2e6543bc90ed (din P13 18:17)" || { echo "STOP: $LIB lipsește sau nu e 2e6543bc90ed"; exit 1; }
[ "$(sha "$S/TexGuard.m")" = bca114e42b4d3c59c28c61ee2e472b92fa421c143e9e7a89d3c113d24d41c24d ] && echo "TexGuard.m = sursa bibliotecii (bca114e42b4d)" || { echo "STOP: TexGuard.m s-a schimbat față de biblioteca păstrată"; exit 1; }
[ -f "$S/tgtest.m" ] && echo "sursă tgtest.m $(sha "$S/tgtest.m" | cut -c1-16)" || { echo "STOP: lipsește $S/tgtest.m"; exit 1; }
echo "=== pas 1: construire pe iMac, doar tgtest (≤60 s)"
MF=(-arch x86_64 -isysroot "$sdk" -mmacosx-version-min=15.0 -O2 -fno-objc-arc -fblocks -Wno-deprecated-declarations)
mkdir -p "$L/k1f"; cp -f "$LIB" "$L/k1f/"
perl -e 'alarm 60; exec @ARGV' "$cc" "${MF[@]}" -Wall -Wno-unguarded-availability-new "$S/tgtest.m" -framework Foundation -framework Metal -o "$L/tgtest" >> "$L/cc.log" 2>&1 || { echo "STOP: tgtest nu se construiește:"; grep -E 'error' "$L/cc.log" | tail -8 | cut -c1-200; exit 1; }
codesign --force --sign - "$L/tgtest" >/dev/null 2>&1
echo "[$(date +%T)] tgtest construit ($(grep -c 'warning:' "$L/cc.log") avertismente)"
"${SSH[@]}" 'rm -rf "$HOME/Developer/GG-R4-K1F" /tmp/gg-r4-k1f.txt /tmp/gg-r4-k1f-dovezi.tgz; mkdir -p "$HOME/Developer/GG-R4-K1F"' 2>&1
scp -q -o ControlPath="$CP" "$L/k1f/libGGKeplerFramebuffer.dylib" "$L/tgtest" "$TARGET:Developer/GG-R4-K1F/" || { echo "STOP: copierea a eșuat"; "${SSH[@]}" 'rm -rf "$HOME/Developer/GG-R4-K1F"'; exit 1; }
st=$(printf '%s' "$REMOTE" | "${SSH[@]}" 'cat > "$HOME/Developer/GG-R4-K1F/k1f.sh"; nohup bash "$HOME/Developer/GG-R4-K1F/k1f.sh" > /tmp/gg-r4-k1f.txt 2>&1 & echo "@@PID $!"' 2>&1)
RP=$(printf '%s\n' "$st" | sed -n 's/^@@PID \([0-9][0-9]*\)$/\1/p' | tail -1)
[ -n "$RP" ] || { echo "STOP: pornirea pe MacBook a eșuat: $st"; exit 1; }
echo "[$(date +%T)] pornit pe MacBook (pid $RP); aștept prima linie (maximum 30 s)"
ok=0; for i in 1 2 3 4 5 6; do sleep 5; "${SSH[@]}" 'grep -q "^VIATA_K1F" /tmp/gg-r4-k1f.txt 2>/dev/null' && { ok=1; break; }; done
if [ $ok = 0 ]; then
  echo "STOP: testul de viață a eșuat (fără prima linie în 30 s). Stare:"
  "${SSH[@]}" "ps -o pid,etime,stat,command -p $RP 2>&1 | cut -c1-200; head -c 600 /tmp/gg-r4-k1f.txt; kill -9 $RP 2>/dev/null; rm -rf \$HOME/Developer/GG-R4-K1F /tmp/gg-r4-k1f.txt" 2>&1 | sed 's/^/    /'
  ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1; echo "GG_R4_K1F_P13b_END (eșuat la testul de viață)"; exit 1
fi
echo "[$(date +%T)] test de viață trecut"
n=0; fin=0; t0=$(date +%s); last=$t0; lp=$t0; fail=0; pas="(început)"
PULS='ps -axo pid=,ppid=,etime=,pcpu=,comm= | awk -v r='"$RP"' '"'"'{pp[$1]=$2; l[$1]=$0} END{for(p in pp){q=p; n=0; while(q!="" && q!=r && n<50){q=pp[q]; n++} if(q==r && p!=r) print l[p]}}'"'"' | awk '"'"'$5 !~ /(bash|sh|sleep|perl|ps|awk|date|sed|grep|tr|cut|wc|cat|tee)$/ {c=$5; sub(/.*\//,"",c); printf "%s %s %s%%; ", c, $3, $4}'"'"'; echo; uptime | sed "s/.*load averages*: *//"'
for i in $(seq 1 60); do
  sleep 5
  chunk=$("${SSH[@]}" "f=/tmp/gg-r4-k1f.txt; c=\$(wc -l < \$f 2>/dev/null | tr -d ' '); c=\${c:-0}; [ \$c -gt $n ] && sed -n \"$((n+1)),\${c}p\" \$f; echo \"@@C \$c\"; kill -0 $RP 2>/dev/null && echo '@@VIU 1' || echo '@@VIU 0'" 2>/dev/null) || { fail=$((fail+1)); [ $fail -ge 6 ] && echo "[$(date +%T)] ATENȚIE: SSH nu răspunde de $((fail*5)) s"; continue; }
  fail=0
  c=$(printf '%s\n' "$chunk" | sed -n 's/^@@C \([0-9][0-9]*\)$/\1/p' | tail -1); [ -n "$c" ] || continue
  new=$(printf '%s\n' "$chunk" | grep -v '^@@' | grep -v '^$'); [ -n "$new" ] && { printf '%s\n' "$new"; pas=$(printf '%s\n' "$new" | tail -1 | sed 's/^\[[0-9:]*\] *//' | cut -c1-90); }
  [ "$c" -gt "$n" ] && { n=$c; last=$(date +%s); lp=$last; }
  printf '%s\n' "$chunk" | grep -q GG_K1F_REMOTE_END && { fin=1; break; }
  if printf '%s\n' "$chunk" | grep -q '^@@VIU 0'; then
    sleep 2; rest=$("${SSH[@]}" "sed -n '$((n+1)),\$p' /tmp/gg-r4-k1f.txt" 2>/dev/null); [ -n "$rest" ] && printf '%s\n' "$rest"
    printf '%s\n' "$rest" | grep -q GG_K1F_REMOTE_END && { fin=1; break; }
    echo "[$(date +%T)] STOP: procesul de pe MacBook (pid $RP) nu mai există și n-a ajuns la final"; break
  fi
  now=$(date +%s)
  if [ $((now-last)) -ge 30 ] && [ $((now-lp)) -ge 30 ]; then lp=$now
    pl=$("${SSH[@]}" "$PULS" 2>/dev/null); act=$(printf '%s\n' "$pl" | sed -n 1p); ld=$(printf '%s\n' "$pl" | sed -n 2p)
    echo "[$(date +%T)] (puls) $(( (now-last)/60 ))m$(( (now-last)%60 ))s fără linii noi, total $(( (now-t0)/60 )) min | pas: $pas | activ: ${act:-nimic în afară de script} | load: ${ld:-?}"
  fi
done
[ $fin = 1 ] || echo "ATENȚIE: proba n-a terminat normal; ieșirea rămâne pe MacBook în /tmp/gg-r4-k1f.txt"
scp -q -o ControlPath="$CP" "$TARGET:/tmp/gg-r4-k1f-dovezi.tgz" "$EV" 2>/dev/null && echo "[$(date +%T)] dovezi copiate: $EV" || echo "[$(date +%T)] dovezi: nimic de copiat"
[ $fin = 1 ] && "${SSH[@]}" 'rm -f /tmp/gg-r4-k1f.txt /tmp/gg-r4-k1f-dovezi.tgz; ls -d "$HOME/Developer/GG-R4-K1F" /tmp/gg-r4-k1f.txt /tmp/gg-r4-k1f-dovezi.tgz 2>/dev/null || echo "curățare MacBook: ZERO LEFTOVERS"' 2>&1
ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1
echo "GG_R4_K1F_P13b_END $(date '+%F %T')"
} 2>&1 | tee "$OUT"
echo; echo "Raport: $OUT"; echo "Spune-mi „Gata”."

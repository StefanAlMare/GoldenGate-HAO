#!/bin/bash
# GG-C2-43 · CORE2 · în Golden cu sudo (~10-25 min). GG-C2-42: MTLCompilerService compilează pipeline-urile CA ale WebKit.GPU (garda refuză
# arhivele, deci totul din sursă), dar Safari omoară procesul GPU la ~10 s, așa că nimic nu ajunge în cache (8 fișiere/1051 KB, neschimbat 6 min).
# WebKit nu omoară un proces aflat în depanare (AuxiliaryProcessProxy::mayBecomeUnresponsive, P_TRACED). Pre-încălzire, o singură dată:
# gg_gpuwarm (ptrace PT_ATTACH, semnalele transmise neschimbat) ține procesul GPU „depanat” până se umple cache-ul Metal al lui WebKit.GPU,
# apoi PT_DETACH. Nu modifică niciun fișier de sistem; rămâne doar cache-ul Metal al Safari (al utilizatorului). Apoi probă fără tracer.
set -u; export PATH=/usr/bin:/bin:/usr/sbin:/sbin
[[ $EUID == 0 ]] || { echo 'rulează cu sudo'; exit 1; }
U=${SUDO_USER:-USER}; H=$(eval echo "~$U"); W=$H/GG-E0/gg_gpuwarm; O=$H/GG-E0/preincalzire.txt
exec > >(tee "$O") 2>&1
C=$(sudo -u "$U" getconf DARWIN_USER_CACHE_DIR); MC="$C/com.apple.WebKit.GPU+com.apple.Safari/com.apple.WebKit.GPU/com.apple.metal"
cache(){ find "$MC" -type f 2>/dev/null | xargs stat -f %z 2>/dev/null | awk '{s+=$1;n++} END{printf "%d/%d", n, s/1024}'; }
mtl(){ ps -axo %cpu,command | grep -i '[M]TLCompilerService' | awk '{s+=$1} END{printf "%d", s}'; }
[[ -x $W ]] || { echo "STOP: lipsește $W"; exit 1; }
echo "cache Metal WebKit.GPU (fișiere/KB) înainte: $(cache)"
sudo -u "$U" pkill -x Safari; sleep 2; sudo -u "$U" open -a Safari https://www.google.com
T0=$(date +%s); WP=""; GP=""; idle=0; c0=$(cache)
while (( $(date +%s) - T0 < 1500 )); do sleep 2
  g=$(pgrep -f com.apple.WebKit.GPU | tail -1)
  if [[ -n $g && $g != "$GP" ]]; then [[ -n $WP ]] && kill -TERM $WP 2>/dev/null; GP=$g; "$W" "$g" 1500 & WP=$!; sleep 1; kill -0 $WP 2>/dev/null || { echo "STOP: atașarea a eșuat (vezi linia GG_GPUWARM)"; WP=""; break; }; echo "t=$(( $(date +%s)-T0 ))s GPU $g sub tracer (pid $WP)"; fi
  (( ( $(date +%s) - T0 ) % 30 < 2 )) || continue
  m=$(mtl); echo "t=$(( $(date +%s)-T0 ))s MTLCompilerService=${m}% cache=$(cache) GPU=$GP"
  if (( m < 5 )) && [[ $(cache) != "$c0" ]]; then idle=$((idle+1)); else idle=0; fi
  (( idle >= 3 )) && { echo "compilarea s-a terminat, cache: $(cache)"; break; }
done
[[ -n $WP ]] && { kill -TERM $WP 2>/dev/null; wait $WP 2>/dev/null; }
echo "-- probă fără tracer:"; sudo -u "$U" pkill -x Safari; sleep 3; sudo -u "$U" open -a Safari https://www.google.com; sleep 45
echo "GPU unresponsive în ultimul minut: $(log show --last 1m --style compact --predicate 'process == "Safari" AND eventMessage CONTAINS "became unresponsive"' 2>/dev/null | grep -c unresponsive)"
echo "procese GPU pornite în ultimele 45 s: $(pgrep -f com.apple.WebKit.GPU | wc -l | tr -d ' ')  cache=$(cache)"
rm -f "$W"; echo GG_C2_43=GATA

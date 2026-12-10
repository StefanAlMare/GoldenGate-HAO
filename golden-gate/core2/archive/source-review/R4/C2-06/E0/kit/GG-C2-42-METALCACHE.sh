#!/bin/bash
# GG-C2-42 · CORE2 · în Golden ca USER, DOAR CITIRE (~6 min, Safari deschis singur). GG-C2-41: procesul GPU al Safari așteaptă sincron
# MTLCompilerService să compileze pipeline-urile CoreAnimation (garda refuză arhivele precompilate, deci se compilează din sursă; OCC: >6 min
# pe Q9300), iar Safari îl omoară la ~10 s. Măsor 6 min: CPU MTLCompilerService, repornirile GPU și dacă cache-ul Metal al WebKit.GPU crește
# (dacă da, bucla se stinge singură; dacă nu, trebuie pre-încălzit).
export PATH=/usr/bin:/bin:/usr/sbin:/sbin; C=$(getconf DARWIN_USER_CACHE_DIR)
cache(){ find "$C" ~/Library/Containers/com.apple.Safari/Data/Library/Caches -path '*WebKit.GPU*' -path '*com.apple.metal*' -type f 2>/dev/null | xargs stat -f %z 2>/dev/null | awk '{s+=$1;n++} END{printf "%d fișiere %d KB", n, s/1024}'; }
echo "cache Metal WebKit.GPU la început: $(cache)"; find "$C" -maxdepth 3 -path '*com.apple.metal*' -prune -type d 2>/dev/null | grep -i -E 'webkit|safari' | head -5
pkill -x Safari; sleep 2; open -a Safari https://www.google.com
for i in $(seq 1 24); do sleep 15
  g=$(pgrep -f com.apple.WebKit.GPU | tr '\n' ','); m=$(ps -axo %cpu,command | grep -i '[M]TLCompilerService' | awk '{s+=$1} END{print s+0}')
  echo "t=$((i*15))s GPU=[${g%,}] MTLCompilerService CPU=${m}% cache: $(cache)"
done
echo "-- Safari încă reportează GPU unresponsive în ultimele 2 min: $(log show --last 2m --style compact --predicate 'process == "Safari" AND eventMessage CONTAINS "became unresponsive"' 2>/dev/null | grep -c unresponsive)"
echo GG_C2_42=GATA

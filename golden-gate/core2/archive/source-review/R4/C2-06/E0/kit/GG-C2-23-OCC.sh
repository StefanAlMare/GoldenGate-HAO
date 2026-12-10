#!/bin/bash
# GG-C2-23-OCC · CORE2 · în Golden cu sudo, DOAR MĂSURĂ (~5-15 min). ISS-047: OCC așteaptă MTLCompilerService (shadere CoreAnimation pe GeForce).
# Întrebarea care alege reparația: compilarea se salvează în cache-ul Metal al aplicației (a doua deschidere rapidă) sau nu?
# 1 cache-urile Metal per aplicație (dimensiuni, ce aplicații au deja shaderele CA), 2 OCC deschis prima oară: timpul până la fereastră,
# CPU MTLCompilerService, cache OCC înainte/după, 3 OCC închis și redeschis: timpul a doua oară. Nu schimbă nimic în sistem.
set -u; export PATH=/usr/bin:/bin:/usr/sbin:/sbin
[[ $EUID == 0 ]] || { echo 'rulează cu sudo'; exit 1; }
U=${SUDO_USER:-USER}; UID_=$(id -u "$U"); H=$(eval echo "~$U"); O=$H/GG-E0/occ-$(date +%H%M%S); mkdir -p "$O"
APP="/Applications/OpenCore Configurator.app"; BID=$(defaults read "$APP/Contents/Info" CFBundleIdentifier 2>/dev/null)
CDIR=$(sudo -u "$U" getconf DARWIN_USER_CACHE_DIR); echo "cache utilizator: $CDIR · OCC $BID" | tee "$O/rez.txt"
cache(){ du -sk "$CDIR/$BID/com.apple.metal" 2>/dev/null | cut -f1; }
{ echo '### cache-uri Metal per aplicație (KB, fișiere)'; for d in "$CDIR"/*/com.apple.metal; do [ -d "$d" ] && printf '%8s %5s %s\n' "$(du -sk "$d" | cut -f1)" "$(find "$d" -type f | wc -l | tr -d ' ')" "$d"; done | sort -rn | head -40
  echo '### structura unui cache mare'; big=$(for d in "$CDIR"/*/com.apple.metal; do echo "$(du -sk "$d" | cut -f1) $d"; done | sort -rn | head -1 | cut -d' ' -f2-); find "$big" -maxdepth 4 | head -40; find "$big" -type f -exec ls -l {} + 2>/dev/null | head -20
  echo '### cache-uri Metal în afara aplicațiilor'; find "$CDIR" /private/var/folders -maxdepth 4 -name 'com.apple.metal*' -not -path "*/$BID/*" 2>/dev/null | head -20; } > "$O/1-cache.txt" 2>&1
win(){ launchctl asuser "$UID_" sudo -u "$U" osascript -l JavaScript -e 'ObjC.import("CoreGraphics"); var a=ObjC.deepUnwrap($.CGWindowListCopyWindowInfo(1,0))||[]; a.filter(function(w){return w.kCGWindowOwnerName=="OpenCore Configurator"&&w.kCGWindowLayer==0}).length' 2>/dev/null; }
mtl(){ ps -axo %cpu=,etime=,rss=,command= | awk '/MTLCompilerService/&&!/awk/{printf "%s%% %s %dMB; ",$1,$2,$3/1024}'; }
proba(){ local n=$1 t0 s w; echo "== deschiderea $n · cache OCC înainte: $(cache) KB" | tee -a "$O/rez.txt"; t0=$(date +%s)
  launchctl asuser "$UID_" sudo -u "$U" open -a "$APP"
  for s in $(seq 1 90); do sleep 10; w=$(win); echo "  +$((s*10))s ferestre=$w MTL: $(mtl)" >> "$O/2-mers-$n.txt"; [[ ${w:-0} -ge 1 ]] && break; done
  echo "   fereastra după $(( $(date +%s)-t0 )) s (ferestre=${w:-?}) · cache OCC după: $(cache) KB · MTL: $(mtl)" | tee -a "$O/rez.txt"
  [[ ${w:-0} -ge 1 ]] || { p=$(pgrep -f "OpenCore Configurator.app/Contents/MacOS" | head -1); [[ -n $p ]] && spindump "$p" 5 -file "$O/spindump-occ-$n.txt" >/dev/null 2>&1; }
  pkill -f "OpenCore Configurator.app/Contents/MacOS"; sleep 8; echo "   închis · cache OCC: $(cache) KB" | tee -a "$O/rez.txt"; }
pkill -f "OpenCore Configurator.app/Contents/MacOS"; sleep 3
proba 1; proba 2
find "$CDIR/$BID/com.apple.metal" -type f -exec ls -l {} + > "$O/3-cache-occ.txt" 2>&1
cd "$H/GG-E0" && tar czf occ-golden.tgz "$(basename "$O")" && rm -rf "${O:?}"; chown "$U" "$H/GG-E0/occ-golden.tgz"
echo 'GG_C2_23_OCC=GATA'

#!/bin/bash
# GG-CMIO-R14 remote (MacBook). Fără sudo; nimic în sistem. Rulează din ~/Developer/GG-CMIO-R14; progres pe stderr;
# la final trimite pe stdout un tar cu rapoartele și șterge tot (ZERO LEFTOVERS).
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
D="$HOME/Developer/GG-CMIO-R14"; cd "$D" || exit 1; mkdir -p rap
l1(){ perl -e 'alarm shift; exec @ARGV' "$@"; }
say(){ printf '[%s] %s\n' "$(date +%T)" "$*" >&2; }
touch "$D/.t0"

say "A: scanare statică (destructori TSD cu offset de pagină 0x72d în driverele GL și compilatoare)"
find /System/Library/Extensions /System/Library/PrivateFrameworks/GPUCompiler.framework /System/Library/PrivateFrameworks/MTLCompiler.framework \
     -maxdepth 7 -type f \( -name GeForceGLDriver -o -name libclh.dylib -o -name AppleIntelHD4000GraphicsGLDriver -o -name libLLVM.dylib \
     -o -name GeForceAIRPlugin_real.dylib -o -name libIGIL-Metal.dylib \) 2>/dev/null | sort -u > rap/imagini.txt
while IFS= read -r f; do
  echo "== $f"; l1 100 perl "$D/scan.pl" "$f" 2>&1
done < rap/imagini.txt > rap/scan.txt
say "A gata: $(grep -c '^== ' rap/scan.txt) imagini"

say "C: probe dinamice cu spionul TSD (7 rulări)"
run1(){ n=$1; shift
  : > "rap/spy-$n.txt"
  env GG_SPY_LOG="$D/rap/spy-$n.txt" perl -e 'alarm shift; exec @ARGV' 120 "$D/gg_cmio_probe" "$@" > "rap/probe-$n.txt" 2>&1
  echo "COD_IESIRE $?" >> "rap/probe-$n.txt"
  say "  $n: $(tail -1 rap/probe-$n.txt), DANGLING=$(grep -c DANGLING rap/spy-$n.txt)"
}
run1 cgl cgl 20
run1 ci ci 20
run1 cigl cigl 20
run1 mtl mtl 20
run1 cgl-own cgl 5 own
run1 unload unload 25
run1 unload-own unload 5 own
sleep 8
mkdir -p rap/ips
find "$HOME/Library/Logs/DiagnosticReports" -maxdepth 1 -newer "$D/.t0" -name 'gg_cmio_probe*' -exec cp {} rap/ips/ \; -exec rm -f {} \; 2>/dev/null

say "B: daemonii apelurilor (arhitectură, stare), AirPlay/MediaRemote"
{
echo "=== B1: pid etime executabil arhitecturi (fără x86_64 = tradus de HAO)"
ps -axo pid=,etime=,comm= | grep -E '/(rapportd|sharingd|identityservicesd|avconferenced|callservicesd|imagent|apsd|bluetoothd|airportd|wifip2pd|mediaremoted|AirPlayXPCHelper|nearbyd|useractivityd|remotepairingd|CommCenter)$' | while read -r pid et path; do
  echo "$pid $et $path [$(l1 5 lipo -archs "$path" 2>/dev/null)]"; done
echo "=== B2: launchctl (stare, PID, ultima ieșire)"
launchctl list 2>/dev/null | grep -i -E 'rapport|airplay|mediaremote|nearby|sharingd|identityservices|avconference|callservices|imagent|apsd|bluetooth|wifi|useractivity|remotepairing'
echo "=== B3: servicii AirPlay/MediaRemote pe disc"
ls /System/Library/LaunchDaemons /System/Library/LaunchAgents 2>/dev/null | grep -i -E 'airplay|mediaremote'
l1 8 launchctl print system/com.apple.AirPlayXPCHelper 2>&1 | head -12
echo "=== B4: jurnal 30 min (mediaremoted, AirPlayXPCHelper, rapportd, erori)"
l1 80 /usr/bin/log show --last 30m --style compact --predicate '(process == "mediaremoted" OR process == "AirPlayXPCHelper" OR process == "rapportd") AND (messageType == error OR messageType == fault)' 2>/dev/null \
  | grep -v '^Timestamp' | cut -c1-230 | awk '{k=$0; sub(/^[^ ]+ [^ ]+ /,"",k); gsub(/XID 0x[0-9a-f]+/,"XID",k); gsub(/[0-9]+\.[0-9]+ seconds/,"N seconds",k); if(!(k in s)){s[k]=1; print}}' | tail -30
} > rap/daemoni.txt 2>&1
say "B gata; trimit rapoartele"
tar czf - -C "$D" rap
cd "$HOME" && rm -rf "$D"

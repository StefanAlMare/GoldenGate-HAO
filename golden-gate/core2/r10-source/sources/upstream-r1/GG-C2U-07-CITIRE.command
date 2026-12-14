#!/bin/bash
# GG-C2U-07-CITIRE R1 · CORE2 · rulat pe iMac, cu P5Q pornit în Golden după instalarea candidatului GG-C2U-06 (14.12 00:45:51). DOAR CITIRE.
# Pe P5Q doar unelte de bază (shasum, ps, sample, system_profiler, find, stat, cp, tar, diskutil, sysctl): fără otool/nm/codesign/xcrun.
#   1. ce rulează: build, snapshotul de pornire, SHA-urile celor 4 fișiere ale candidatului și ale contextului R2;
#   2. camera (ISS-086): procesele CoreMediaIO / Photo Booth / ControlCenter și camerele văzute de sistem;
#   3. Terminalul (ISS-085): procese și un eșantion de 3 s dacă rulează;
#   4. rapoartele .ips/.spin/.hang de la instalare încoace (Vremea, Safari, MTLCompilerService, registerassistantservice, WindowServer…).
# Pe P5Q nu scrie nimic în sistem (doar /tmp, șters). Raport: UPSTREAM-R1/E/rapoarte/u07-citire-<ora>/.
set -u -o pipefail
T=${1:-gg-user@192.0.2.10}
RAP=/Users/gg-user/Desktop/Golden/GG-CORE2/UPSTREAM-R1/E/rapoarte
st=$(date +%Y%m%d-%H%M%S); D=$RAP/u07-citire-$st; mkdir -p "$D" || exit 1
O=(-o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=40 -o UserKnownHostsFile="$HOME/.ssh/known_hosts_gg_c2nb_p5q" -o StrictHostKeyChecking=accept-new)
echo "[$(date +%T)] P5Q: citesc (cam 1-3 minute)..."
ssh "${O[@]}" "$T" 'bash -s' <<'EOR' | tar xf - -C "$D"
exec 3>&2 2>/dev/null
W=/tmp/gg-c2u07.$$; mkdir -p "$W/r" || exit 1
B=$(sysctl -n kern.boottime | sed -E 's/^[{] sec = ([0-9]+),.*/\1/')
I=$(date -j -f '%Y-%m-%d %H:%M:%S' '2026-12-14 00:45:51' +%s 2>/dev/null || echo 0)
A=/System/Library/Extensions/GeForceAIRPlugin.bundle/Contents/MacOS
{
echo "# GG-C2U-07-CITIRE R1 · $(date '+%F %T') · build $(sw_vers -buildVersion) · pornit $(date -r "$B" '+%F %T') · load $(sysctl -n vm.loadavg)"
echo "snapshot de pornire: $(diskutil apfs listSnapshots / 2>/dev/null | awk '/Name:/{n=$2} END{print n}')"
echo; echo "################ 1 fișierele candidatului (c895e23c a6e84d17 09a74d68 6adb9b58) și contextul R2"
for f in /usr/lib/dyld /usr/lib/hao/libGGKeplerFramebuffer.dylib /usr/lib/hao/libhao.dylib $A/GeForceAIRPlugin \
         /usr/lib/hao/libGGMetalABIIngress.dylib /usr/lib/hao/libhao_identity.dylib /usr/libexec/hao /usr/lib/hao/libhao_swift_compat.dylib $A/GeForceAIRPlugin_real.dylib; do
  echo "$(shasum -a 256 "$f" | cut -c1-16)  $f"; done
echo; echo "################ 2 camera: procese (Photo Booth, CoreMediaIO, ControlCenter)"
ps -axo pid=,user=,etime=,pcpu=,comm= | grep -i -E 'Photo Booth|PhotoBooth|cameracaptured|UVCAssistant|VDCAssistant|avconferenced|ContinuityCapture|controlcenter|cmio|registerassistant|FaceTime' | grep -v grep
system_profiler SPCameraDataType 2>/dev/null | sed -n '1,20p'
echo; echo "################ 3 Terminal, Vremea, Safari, MTLCompilerService: procese"
ps -axo pid=,ppid=,stat=,etime=,pcpu=,rss=,comm= | grep -E 'Terminal|Weather|Safari|MTLCompilerService|WindowServer' | grep -v grep
TP=$(pgrep -x Terminal | head -1)
if [ -n "$TP" ]; then sample "$TP" 3 -file "$W/r/Terminal-sample.txt" >/dev/null 2>&1; echo "Terminal pid $TP: eșantion $(wc -l < "$W/r/Terminal-sample.txt" 2>/dev/null) linii"
  awk '/Call graph:/{f=1} f' "$W/r/Terminal-sample.txt" 2>/dev/null | head -45 | cut -c1-200
else echo 'Terminal nu rulează acum'; fi
echo; echo "################ 4 rapoarte de cădere de la instalarea candidatului (14.12 00:45:51)"
} > "$W/r/citire.txt"
find /Library/Logs/DiagnosticReports "$HOME/Library/Logs/DiagnosticReports" -type f \( -name '*.ips' -o -name '*.spin' -o -name '*.hang' \) -mtime -2 -print0 \
  | xargs -0 stat -f '%m %N' | awk -v b="$I" '$1 >= b {sub(/^[0-9]+ /,""); print}' > "$W/l.txt"
mkdir -p "$W/r/rapoarte"; while IFS= read -r f; do cp -p "$f" "$W/r/rapoarte/"; done < "$W/l.txt"
sed -E 's#.*/##; s/[-_][0-9]{4}-[0-9]{2}-[0-9]{2}.*//' "$W/l.txt" | sort | uniq -c | sort -rn >> "$W/r/citire.txt"
echo "P5Q: $(grep -c . "$W/l.txt") rapoarte de la instalare · Terminal $( [ -n "$(pgrep -x Terminal)" ] && echo rulează || echo 'nu rulează')" >&3
tar cf - -C "$W" r
rm -rf "$W"
EOR
rc=${PIPESTATUS[0]}
[ -d "$D/r" ] && { mv "$D/r"/* "$D/" 2>/dev/null; rmdir "$D/r" 2>/dev/null; }
n=$(find "$D" -type f \( -name '*.ips' -o -name '*.spin' -o -name '*.hang' \) | wc -l | tr -d ' ')
[ -f "$D/citire.txt" ] && sed -n '/################ 1/,/################ 2/p' "$D/citire.txt" | sed '$d'
echo "[$(date +%T)] rapoarte de cădere aduse: $n"
find "$D" -type f \( -name '*.ips' -o -name '*.spin' -o -name '*.hang' \) -exec basename {} \; | sed -E 's/[-_][0-9]{4}-[0-9]{2}-[0-9]{2}.*//' | sort | uniq -c | sort -rn | head -15
[ "$rc" -eq 0 ] && [ -f "$D/citire.txt" ] || { echo 'GG_C2U_07_CITIRE=FAIL (legătura ssh)'; exit 1; }
echo "[$(date +%T)] dosar: $D"
echo 'GG_C2U_07_CITIRE=PASS'

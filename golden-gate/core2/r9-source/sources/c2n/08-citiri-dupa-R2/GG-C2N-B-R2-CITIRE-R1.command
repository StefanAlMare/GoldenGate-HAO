#!/bin/bash
# GG-C2N-B-R2-CITIRE-R1 · CORE2 · rulat pe iMac, cu P5Q pornit în Golden după trecerea R2 (snapshot 5F1B9AA3). DOAR CITIRE.
# Aduce de pe P5Q ce trebuie pentru cele 4 rămase din privirea lui proprietar (13.12 20:21):
#   1. bila verde a camerei rămâne aprinsă după închiderea Photo Booth: procesele camerei și jurnalul lor (30 min);
#   2. Terminalul se deschide și rămâne cu cercul colorat: eșantion (sample, 3 s) dacă rulează, procesele lui, jurnalul;
#   3-4. căderile Vremea, Safari, Configurări: rapoartele .ips/.spin/.hang de la pornirea R2.
# Pe P5Q nu scrie nimic în sistem (doar fișiere temporare în /tmp, șterse). Raport: C2N/rapoarte/c2nb-r2-citire-<ora>/.
set -u -o pipefail
T=${1:-gg@192.0.2.10}
RAP=/Users/gg/Desktop/Golden/GG-CORE2/C2N/rapoarte
st=$(date +%Y%m%d-%H%M%S); D=$RAP/c2nb-r2-citire-$st; mkdir -p "$D" || exit 1
O=(-o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=40 -o UserKnownHostsFile="$HOME/.ssh/known_hosts_gg_c2nb_p5q" -o StrictHostKeyChecking=accept-new)
echo "[$(date +%T)] P5Q: citesc (cam 1-3 minute)..."
ssh "${O[@]}" "$T" 'bash -s' <<'EOR' | tar xf - -C "$D"
exec 3>&2 2>/dev/null
W=/tmp/gg-c2nb-r2c.$$; mkdir -p "$W/r" || exit 1
B=$(sysctl -n kern.boottime | sed -E 's/^[{] sec = ([0-9]+),.*/\1/')
{
echo "# GG-C2N-B-R2-CITIRE-R1 · $(date '+%F %T') · build $(sw_vers -buildVersion) · pornit $(date -r "$B" '+%F %T') · load $(sysctl -n vm.loadavg)"
echo "snapshot de pornire: $(diskutil apfs listSnapshots / 2>/dev/null | awk '/Name:/{n=$2} END{print n}')"
echo; echo "################ 1 camera: procese și jurnal (30 min)"
ps -axo pid=,user=,etime=,pcpu=,comm= | grep -i -E 'Photo Booth|PhotoBooth|cameracaptured|UVCAssistant|VDCAssistant|appleh13camerad|avconferenced|ContinuityCapture|controlcenter|mediaserverd' | grep -v grep
log show --last 30m --style compact --predicate 'process IN {"cameracaptured","UVCAssistant","VDCAssistant","Photo Booth","avconferenced","ContinuityCaptureAgent"} OR (process == "controlcenter" AND (eventMessage CONTAINS[c] "camera" OR eventMessage CONTAINS[c] "sensor"))' 2>/dev/null > "$W/cam.txt"
echo "linii: $(wc -l < "$W/cam.txt") · erori/fault: $(grep -c -E ' (E|F) ' "$W/cam.txt")"
grep -i -E 'stop|start|invalidat|error|fail|timeout|indicator|attribution|in use|stream' "$W/cam.txt" | tail -60 | cut -c1-260
echo; echo "################ 2 Terminal: procese, eșantion, jurnal (30 min)"
ps -axo pid=,ppid=,stat=,etime=,pcpu=,comm= | grep -E 'Terminal|/login$| login$|zsh|-bash|/bash$' | grep -v grep
TP=$(pgrep -x Terminal | head -1)
if [ -n "$TP" ]; then sample "$TP" 3 -file "$W/r/Terminal-sample.txt" >/dev/null 2>&1; echo "Terminal pid $TP: eșantion $(wc -l < "$W/r/Terminal-sample.txt" 2>/dev/null) linii"
  awk '/Call graph:/{f=1} f' "$W/r/Terminal-sample.txt" 2>/dev/null | head -45 | cut -c1-200
else echo 'Terminal nu rulează acum'; fi
log show --last 30m --style compact --predicate 'process == "Terminal" OR process == "login"' 2>/dev/null | grep -i -E 'error|fail|fault|metal|crash|denied|timeout' | tail -25 | cut -c1-260
echo; echo "################ 3-4 rapoarte de cădere de la pornire"
} > "$W/r/citire.txt"
find /Library/Logs/DiagnosticReports "$HOME/Library/Logs/DiagnosticReports" -type f \( -name '*.ips' -o -name '*.spin' -o -name '*.hang' \) -mtime -1 -print0 \
  | xargs -0 stat -f '%m %N' | awk -v b="$B" '$1 >= b {sub(/^[0-9]+ /,""); print}' > "$W/l.txt"
mkdir -p "$W/r/rapoarte"; while IFS= read -r f; do cp -p "$f" "$W/r/rapoarte/"; done < "$W/l.txt"
sed -E 's#.*/##; s/[-_][0-9]{4}-[0-9]{2}-[0-9]{2}.*//' "$W/l.txt" | sort | uniq -c | sort -rn >> "$W/r/citire.txt"
echo "P5Q: $(grep -c . "$W/l.txt") rapoarte de la pornire · Terminal $( [ -n "$(pgrep -x Terminal)" ] && echo rulează || echo 'nu rulează')" >&3
tar cf - -C "$W" r
rm -rf "$W"
EOR
rc=${PIPESTATUS[0]}
[ -d "$D/r" ] && { mv "$D/r"/* "$D/" 2>/dev/null; rmdir "$D/r" 2>/dev/null; }
n=$(find "$D" -type f \( -name '*.ips' -o -name '*.spin' -o -name '*.hang' \) | wc -l | tr -d ' ')
echo "[$(date +%T)] rapoarte de cădere aduse: $n"
find "$D" -type f \( -name '*.ips' -o -name '*.spin' -o -name '*.hang' \) -exec basename {} \; | sed -E 's/[-_][0-9]{4}-[0-9]{2}-[0-9]{2}.*//' | sort | uniq -c | sort -rn | head -15
[ "$rc" -eq 0 ] && [ -f "$D/citire.txt" ] || { echo 'GG_C2NB_R2_CITIRE=FAIL (legătura ssh)'; exit 1; }
echo "[$(date +%T)] dosar: $D"
echo 'GG_C2NB_R2_CITIRE=PASS'

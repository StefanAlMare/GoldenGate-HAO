#!/bin/bash
# GG-C2N-B-IPS-R1 · CORE2 · rulat pe iMac, o singură parolă.
# Oprește scanul R2 rămas detașat pe P5Q (scriptul și „log show”-ul lui), apoi aduce rezultatul parțial al scanului
# și rapoartele de cădere de azi (.ips/.spin/.hang). Pe P5Q: doar citiri, plus ștergerea scriptului temporar al scanului.
set -u -o pipefail
T=${1:-gg@192.0.2.10}
RAP=/Users/gg/Desktop/Golden/GG-CORE2/C2N/rapoarte
st=$(date +%Y%m%d-%H%M%S); D=$RAP/c2nb-ips-$st; mkdir -p "$D" || exit 1
O=(-o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=40 -o UserKnownHostsFile="$HOME/.ssh/known_hosts_gg_c2nb_p5q" -o StrictHostKeyChecking=accept-new)
echo "[$(date +%T)] P5Q: opresc scanul rămas și aduc rapoartele..."
ssh "${O[@]}" "$T" 'bash -s' <<'EOR' | tar xf - -C "$D"
exec 3>&2 2>/dev/null
if pgrep -f 'gg-c2nb-scan[.]sh' >/dev/null; then pkill -f 'gg-c2nb-scan[.]sh'; pkill -u "$(id -u)" -x log; echo "P5Q: scanul R2 încă rula, l-am oprit" >&3; else echo "P5Q: scanul R2 nu mai rula" >&3; fi
sleep 1
rm -f /tmp/gg-c2nb-scan.sh
cd / || exit 1
L=/tmp/gg-c2nb-ips-list.$$
{ [ -f tmp/gg-c2nb-scan.txt ] && echo tmp/gg-c2nb-scan.txt
  find Library/Logs/DiagnosticReports "${HOME#/}/Library/Logs/DiagnosticReports" -type f \( -name '*.ips' -o -name '*.spin' -o -name '*.hang' \) -mtime -1; } > "$L"
echo "P5Q: $(grep -c -v '^tmp/' "$L") rapoarte de cădere găsite · load $(sysctl -n vm.loadavg)" >&3
tar cf - -T "$L"
rm -f "$L"
EOR
rc=${PIPESTATUS[0]}
find "$RAP" -maxdepth 1 -type d -name 'c2nb-scan-*-ips' -empty -exec rmdir {} \; 2>/dev/null
if [ -f "$D/tmp/gg-c2nb-scan.txt" ]; then
  { echo "# GG-C2N-B-SCAN-R2 parțial (oprit de proprietar) · adus $(date '+%Y-%m-%d %H:%M:%S') · mesaje dyld eliminate: $(grep -c -E '^dyld\[[0-9]+\]: open\(\) failed due to 2' "$D/tmp/gg-c2nb-scan.txt")"
    grep -v -E '^dyld\[[0-9]+\]: open\(\) failed due to 2' "$D/tmp/gg-c2nb-scan.txt"; } > "$D/scan-R2-partial.txt"
  rm -rf "$D/tmp"
  echo "[$(date +%T)] scan parțial: $D/scan-R2-partial.txt ($(wc -l < "$D/scan-R2-partial.txt" | tr -d ' ') linii, secțiuni: $(grep -o '^################ [0-9]*' "$D/scan-R2-partial.txt" | awk '{printf "%s ",$2}'))"
fi
n=$(find "$D" -type f \( -name '*.ips' -o -name '*.spin' -o -name '*.hang' \) | wc -l | tr -d ' ')
echo "[$(date +%T)] rapoarte de cădere aduse: $n"
find "$D" -type f \( -name '*.ips' -o -name '*.spin' -o -name '*.hang' \) -exec basename {} \; | sed -E 's/[-_][0-9]{4}-[0-9]{2}-[0-9]{2}.*//' | sort | uniq -c | sort -rn | head -25
[ "$rc" -eq 0 ] || { echo 'GG_C2NB_IPS=FAIL (legătura ssh)'; exit 1; }
echo "[$(date +%T)] dosar: $D"
echo 'GG_C2NB_IPS=PASS'

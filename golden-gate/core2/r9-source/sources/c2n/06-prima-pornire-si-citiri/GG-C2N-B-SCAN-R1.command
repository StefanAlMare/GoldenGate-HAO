#!/bin/bash
# GG-C2N-B-SCAN-R1 · CORE2 · rulat pe iMac: scanul DOAR CITIRE al lui Golden C2N-B pe P5Q (după primul login).
# Nu scrie nimic pe P5Q (fără sudo; doar citiri: sw_vers, ioreg, system_profiler, log show, ps/top, liste de fișiere).
# Raportul complet rămâne pe iMac: C2N/rapoarte/c2nb-scan-DATA.txt, plus rapoartele de cădere .ips din ultima zi
# (WindowServer etc.) copiate în C2N/rapoarte/c2nb-scan-DATA-ips/ (pe P5Q doar citite). Le citește Claude de acolo.
# Cheia ssh a lui Golden se ține separat (~/.ssh/known_hosts_gg_c2nb_p5q), ca să nu se amestece cu Tahoe.
set -u -o pipefail
T=${1:-gg@192.0.2.10}
N=/Users/gg/Desktop/Golden/GG-CORE2/C2N; RAP=$N/rapoarte; mkdir -p "$RAP"
st=$(date +%Y%m%d-%H%M%S); OUT=$RAP/c2nb-scan-$st.txt
CP=/tmp/gg-c2nb-scan-ssh.$$
O=(-o ConnectTimeout=20 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=10m -o ServerAliveInterval=15 -o UserKnownHostsFile="$HOME/.ssh/known_hosts_gg_c2nb_p5q" -o StrictHostKeyChecking=accept-new)
trap 'ssh "${O[@]}" -O exit "$T" >/dev/null 2>&1; rm -f "$CP"' EXIT
v=$(ssh "${O[@]}" "$T" 'sw_vers -buildVersion') || { echo 'OPRIT: nu mă pot conecta la P5Q.'; echo 'GG_C2NB_SCAN=FAIL'; exit 1; }
[[ $v == 26B131 ]] || { echo "OPRIT: P5Q rulează build $v, nu Golden 26B131."; echo 'GG_C2NB_SCAN=FAIL'; exit 1; }
echo "[$(date +%T)] P5Q: Golden $v. Scanez (doar citire, 1-3 min)..."
read -r -d '' REM <<'EOR'
s(){ echo; echo "################ $*"; }
s 1 sistem
sw_vers; uname -a; uptime; sysctl -n machdep.cpu.brand_string hw.memsize hw.ncpu; id
diskutil info / | grep -E 'Volume Name|Device Identifier|Mount Point|Snapshot|Sealed|APFS Container'
csrutil status 2>/dev/null
sysctl -n kern.boottime
s 2 GPU si drivere
system_profiler SPDisplaysDataType 2>/dev/null
ioreg -r -c IOAccelerator -l -w0 2>/dev/null | grep -E '"IOClass"|"model"|"Device Utilization %"|"Renderer Utilization %"|"In use system memory"|"vramUsedBytes"|MetalPluginName|MetalPluginClassName' | sed 's/^ *//' | head -40
kextstat -l 2>/dev/null | grep -i -E 'nvda|geforce|nvidia|IOGraphics|IOAccel|AMD|Intel.*Graph' | awk '{print $6, $7}'
s 3 straturi HAO
ls -ln /usr/lib/hao /usr/lib/hao/* 2>/dev/null | head -60
shasum -a 256 /usr/lib/hao/*.dylib /usr/lib/dss_shim.dylib /usr/libexec/hao 2>/dev/null
s 4 jurnal GG de la pornire
log show --last boot --style compact --predicate 'eventMessage CONTAINS "GG_"' 2>/dev/null > /tmp/gg-scan-gg.txt
echo "linii GG: $(wc -l < /tmp/gg-scan-gg.txt)"
grep -o 'GG_[A-Z0-9_]*' /tmp/gg-scan-gg.txt | sort | uniq -c | sort -rn | head -40
echo '--- procese care scriu GG_'; awk '{for(i=1;i<=NF;i++) if($i ~ /\[[0-9]+:[0-9]+\]$/){print $(i-1); break}}' /tmp/gg-scan-gg.txt | sort | uniq -c | sort -rn | head -30
echo '--- primele 40'; head -40 /tmp/gg-scan-gg.txt | cut -c1-300
echo '--- ultimele 80'; tail -80 /tmp/gg-scan-gg.txt | cut -c1-300
rm -f /tmp/gg-scan-gg.txt
s 5 procese CPU si memorie
top -l 2 -s 3 -n 30 -o cpu -stats pid,command,cpu,mem,time,threads 2>/dev/null | awk '/^PID/{n++} n==2' | head -32
vm_stat; sysctl kern.memorystatus_level vm.swapusage 2>/dev/null
s 6 caderi si reporniri
for d in /Library/Logs/DiagnosticReports "$HOME/Library/Logs/DiagnosticReports"; do echo "== $d"; ls -lt "$d" 2>/dev/null | head -40; done
echo '--- WindowServer'; ls -l /Library/Logs/DiagnosticReports/WindowServer* "$HOME"/Library/Logs/DiagnosticReports/WindowServer* 2>/dev/null
echo '--- căderi pe proces'; ls /Library/Logs/DiagnosticReports "$HOME/Library/Logs/DiagnosticReports" 2>/dev/null | grep -E '\.(ips|crash|spin|hang|diag)$' | sed -E 's/[-_][0-9]{4}-[0-9]{2}-[0-9]{2}.*//' | sort | uniq -c | sort -rn | head -30
log show --last boot --style compact --predicate 'process == "launchd" AND (eventMessage CONTAINS "exited due to" OR eventMessage CONTAINS "crashed")' 2>/dev/null | grep -o -E 'service: [^ ]*|\[[^]]*\]: exited due to [A-Za-z ]*|exited due to [^,]*' | sort | uniq -c | sort -rn | head -40
s 7 Metal
log show --last boot --style compact --predicate 'process == "MTLCompilerService" OR eventMessage CONTAINS[c] "MTLCompiler" OR eventMessage CONTAINS[c] "pipeline state" OR eventMessage CONTAINS[c] "precompiled"' 2>/dev/null | cut -c1-260 > /tmp/gg-scan-mtl.txt
echo "linii Metal: $(wc -l < /tmp/gg-scan-mtl.txt)"; tail -60 /tmp/gg-scan-mtl.txt; rm -f /tmp/gg-scan-mtl.txt
s 8 WindowServer
log show --last boot --style compact --predicate 'process == "WindowServer" AND (messageType == error OR messageType == fault)' 2>/dev/null | cut -c1-260 | tail -60
s 9 indexare si servicii cunoscute ca bucle pe Intel
mdutil -s / 2>/dev/null
ps -axo pid=,etime=,pcpu=,rss=,comm= | grep -E 'mds|mdworker|hybridsearchd|modelmanagerd|corespotlightd|photoanalysisd|mediaanalysisd|suggestd|knowledge|intelligence' | grep -v grep
launchctl print-disabled "gui/$(id -u)" 2>/dev/null | head -30; launchctl print-disabled system 2>/dev/null | head -30
s 10 joburi launchd non-Apple
ls -l /Library/LaunchDaemons /Library/LaunchAgents "$HOME/Library/LaunchAgents" 2>/dev/null
grep -l -i -E 'goldengate|hao|gg-' /Library/LaunchDaemons/*.plist /Library/LaunchAgents/*.plist "$HOME"/Library/LaunchAgents/*.plist 2>/dev/null
launchctl list 2>/dev/null | grep -v -E 'com\.apple\.' | head -40
echo; echo GG_C2NB_SCAN_REMOTE=GATA
EOR
ssh "${O[@]}" "$T" "bash -s" <<<"$REM" > "$OUT" 2>&1; rc=$?
grep -q 'GG_C2NB_SCAN_REMOTE=GATA' "$OUT" || { tail -5 "$OUT"; echo "OPRIT: scanul nu s-a terminat (rc=$rc). Raport parțial: $OUT"; echo 'GG_C2NB_SCAN=FAIL'; exit 1; }
D=$RAP/c2nb-scan-$st-ips; mkdir -p "$D"
ssh "${O[@]}" "$T" 'find /Library/Logs/DiagnosticReports "$HOME/Library/Logs/DiagnosticReports" -name "*.ips" -mtime -1 -print0 2>/dev/null | xargs -0 tar cf - 2>/dev/null' | tar xf - -C "$D" 2>/dev/null
echo "[$(date +%T)] rapoarte de cădere copiate: $(find "$D" -name '*.ips' | wc -l | tr -d ' ') în $D"
echo "[$(date +%T)] raport: $OUT ($(wc -l < "$OUT") linii)"
echo 'GG_C2NB_SCAN=PASS'

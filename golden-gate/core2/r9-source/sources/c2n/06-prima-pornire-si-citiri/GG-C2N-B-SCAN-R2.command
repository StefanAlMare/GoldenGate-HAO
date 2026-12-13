#!/bin/bash
# GG-C2N-B-SCAN-R2 · CORE2 · rulat pe iMac: continuarea scanului lui Golden C2N-B pe P5Q (secțiunile 4-10 + rapoartele de cădere).
# R2 înlocuiește R1 (R1 a căzut la „log show”, rc=255: legătura ssh s-a rupt sub încărcarea mare a lui P5Q; secțiunile 1-3
# sunt deja în raportul R1). Acum scanul rulează DETAȘAT pe P5Q (nohup, ieșirea în /tmp pe P5Q), iar iMac-ul doar verifică
# periodic și aduce rezultatul; o legătură ruptă nu mai oprește scanul. Pe P5Q: doar citiri, plus 2 fișiere temporare în /tmp.
set -u -o pipefail
T=${1:-gg@192.0.2.10}
N=/Users/gg/Desktop/Golden/GG-CORE2/C2N; RAP=$N/rapoarte; mkdir -p "$RAP"
st=$(date +%Y%m%d-%H%M%S); OUT=$RAP/c2nb-scan-$st.txt; D=$RAP/c2nb-scan-$st-ips; mkdir -p "$D"
CP=/tmp/gg-c2nb-scan-ssh.$$
O=(-o ConnectTimeout=30 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=30m -o ServerAliveInterval=15 -o ServerAliveCountMax=40 -o UserKnownHostsFile="$HOME/.ssh/known_hosts_gg_c2nb_p5q" -o StrictHostKeyChecking=accept-new)
trap 'ssh "${O[@]}" -O exit "$T" >/dev/null 2>&1; rm -f "$CP"' EXIT
fail(){ echo "[$(date +%T)] OPRIT: $*"; echo 'GG_C2NB_SCAN=FAIL'; exit 1; }
r(){ local i; for i in 1 2 3 4 5; do ssh "${O[@]}" "$T" "$@" && return 0; sleep 10; done; return 1; }
v=$(r 'sw_vers -buildVersion' 2>/dev/null | tail -1) || fail 'nu mă pot conecta la P5Q.'
[[ $v == 26B131 ]] || fail "P5Q rulează build $v, nu Golden 26B131."
read -r -d '' REM <<'EOR'
s(){ echo; echo "################ $*"; }
echo "pornit $(date +%T) · load $(sysctl -n vm.loadavg)"
s 4 jurnal GG de la pornire
log show --last boot --style compact --predicate 'eventMessage CONTAINS "GG_"' 2>/dev/null > /tmp/gg-scan-gg.txt
echo "linii GG: $(wc -l < /tmp/gg-scan-gg.txt)"
grep -o 'GG_[A-Z0-9_]*' /tmp/gg-scan-gg.txt | sort | uniq -c | sort -rn | head -40
echo '--- procese care scriu GG_'; awk '{for(i=1;i<=NF;i++) if($i ~ /\[[0-9]+:[0-9]+\]$/){print $(i-1); break}}' /tmp/gg-scan-gg.txt | sort | uniq -c | sort -rn | head -30
echo '--- primele 40'; head -40 /tmp/gg-scan-gg.txt | cut -c1-300
echo '--- ultimele 80'; tail -80 /tmp/gg-scan-gg.txt | cut -c1-300
rm -f /tmp/gg-scan-gg.txt
s 5 procese CPU si memorie
echo "procese: $(ps -ax | wc -l | tr -d ' ') · stări: $(ps -axo stat= | cut -c1 | sort | uniq -c | tr '\n' ' ')"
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
printf '%s\n' "$REM" | r 'cat > /tmp/gg-c2nb-scan.sh' || fail 'nu pot trimite scanul pe P5Q.'
r 'rm -f /tmp/gg-c2nb-scan.txt; nohup /bin/bash /tmp/gg-c2nb-scan.sh > /tmp/gg-c2nb-scan.txt 2>&1 < /dev/null & echo pornit' >/dev/null 2>&1 || fail 'nu pot porni scanul pe P5Q.'
echo "[$(date +%T)] P5Q: Golden $v. Scanul rulează detașat pe P5Q (doar citire); verific la 20 s, până la 20 min..."
t0=$(date +%s)
while :; do
  sleep 20
  if r 'grep -q GG_C2NB_SCAN_REMOTE=GATA /tmp/gg-c2nb-scan.txt' 2>/dev/null; then break; fi
  (( $(date +%s) - t0 < 1200 )) || { r 'cat /tmp/gg-c2nb-scan.txt' > "$OUT" 2>/dev/null; fail "scanul nu s-a terminat în 20 min. Raport parțial: $OUT"; }
  printf '\r[%s] încă rulează (%d s)   ' "$(date +%T)" $(( $(date +%s) - t0 ))
done
echo
r 'cat /tmp/gg-c2nb-scan.txt' > "$OUT.brut" 2>/dev/null || fail 'nu pot aduce rezultatul.'
nd=$(grep -c -E '^dyld\[[0-9]+\]: open\(\) failed due to 2' "$OUT.brut")
{ echo "# GG-C2N-B-SCAN-R2 · $(date '+%Y-%m-%d %H:%M:%S') · mesaje dyld „open() failed due to 2” eliminate: $nd"; grep -v -E '^dyld\[[0-9]+\]: open\(\) failed due to 2' "$OUT.brut"; } > "$OUT" && rm -f "$OUT.brut"
r 'find /Library/Logs/DiagnosticReports "$HOME/Library/Logs/DiagnosticReports" -name "*.ips" -mtime -1 -print0 2>/dev/null | xargs -0 tar cf - 2>/dev/null' 2>/dev/null | tar xf - -C "$D" 2>/dev/null
echo "[$(date +%T)] rapoarte de cădere copiate: $(find "$D" -name '*.ips' | wc -l | tr -d ' ') în $D"
echo "[$(date +%T)] raport: $OUT ($(wc -l < "$OUT") linii)"
echo 'GG_C2NB_SCAN=PASS'

#!/bin/bash
# GG-C2-58-CADERI-IMAC · CORE2 · ISS-040 · rulat pe iMac, P5Q în GOLDEN, fără sudo, doar citire, ~1 min.
# ISS-040 (lentoare): azi au căzut symptomsd ×104, managedcorespotlightd ×16, searchpartyd ×9, corespotlightd, hybridsearchd, findmylocateagent
# + 6 JetsamEvent. Aduce pe iMac cele mai noi 4 rapoarte din fiecare (și Jetsam), cu numărarea de la pornire. Nu schimbă nimic pe Golden.
set -u; T=OWNER@HOST; K=$(cd "$(dirname "$0")" && pwd); R=$(cd "$K/.." && pwd)/rapoarte; st=$(date +%Y%m%d-%H%M%S); W=$R/caderi58-$st; mkdir -p "$W/ips"
CP=$(mktemp -u /tmp/gg-c2-ssh.XXXXXX); O=(-o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=10m -o ServerAliveInterval=30 -o UserKnownHostsFile=$HOME/.ssh/known_hosts_gg_golden_p5q)
fin(){ ssh "${O[@]}" -O exit $T >/dev/null 2>&1; rm -f "$CP"; }; trap fin EXIT
{
ssh "${O[@]}" $T 'bash -s' <<'G'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
echo "pornit: $(sysctl -n kern.boottime | sed 's/.*} //'); acum $(date '+%F %T')"
B=$(sysctl -n kern.boottime | sed -E 's/.*sec = ([0-9]+).*/\1/'); mkdir -p ~/GG-E0/c2-58
for p in symptomsd managedcorespotlightd searchpartyd corespotlightd hybridsearchd findmylocateagent JetsamEvent MTLCompilerService; do
  L=$(ls -t ~/Library/Logs/DiagnosticReports/$p-* /Library/Logs/DiagnosticReports/$p-* 2>/dev/null); n=0; nb=0
  for f in $L; do n=$((n+1)); [[ $(stat -f %m "$f") -ge $B ]] && nb=$((nb+1)); done
  echo "$p: total $n, de la pornire $nb"; for f in $(echo "$L" | head -4); do cp "$f" ~/GG-E0/c2-58/ 2>/dev/null; done; done
echo "-- agent precompilare:"; tail -6 ~/Library/Logs/GoldenGate/pcq.log 2>/dev/null; pgrep -fl "gg_pcq " | cut -c1-160
G
scp -q "${O[@]}" "$T:GG-E0/c2-58/*" "$W/ips/" 2>/dev/null; ssh "${O[@]}" $T 'rm -rf "$HOME/GG-E0/c2-58"'; echo "rapoarte aduse: $(ls "$W/ips" | wc -l)"
} 2>&1 | grep -v '^dyld' | tee "$W/raport.txt"
echo "raport: $W/raport.txt"; echo GG_C2_58_IMAC=GATA

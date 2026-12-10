#!/bin/bash
# GG-C2-57-COMPILATOR-IMAC · CORE2 · ISS-050 · rulat pe iMac, P5Q în GOLDEN, fără sudo, doar citire, ~1 min.
# Căderile MTLCompilerService (SIGSEGV în GeForceAIRPlugin_real+0x42cc76: operand cu pointer pe jumătate scris, 0x7fXX_00000000),
# toate cerute de photolibraryd pe 09.12. Întrebarea: continuă acum, cine le cere, din ce cod, și au legătură cu Safari (ISS-054)?
# Aduce pe iMac rapoartele .ips MTLCompilerService (pentru analiză) + starea agentului de precompilare. Nu schimbă nimic pe Golden.
set -u; T=OWNER@HOST; K=$(cd "$(dirname "$0")" && pwd); R=$(cd "$K/.." && pwd)/rapoarte; st=$(date +%Y%m%d-%H%M%S); W=$R/compilator57-$st; mkdir -p "$W/ips"
CP=$(mktemp -u /tmp/gg-c2-ssh.XXXXXX); O=(-o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=10m -o ServerAliveInterval=30 -o UserKnownHostsFile=$HOME/.ssh/known_hosts_gg_golden_p5q)
fin(){ ssh "${O[@]}" -O exit $T >/dev/null 2>&1; rm -f "$CP"; }; trap fin EXIT
{
ssh "${O[@]}" $T 'bash -s' <<'G'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
echo "pornit: $(sysctl -n kern.boottime | sed 's/.*} //'); acum $(date '+%F %T')"
for d in ~/Library/Logs/DiagnosticReports /Library/Logs/DiagnosticReports; do n=$(ls "$d"/MTLCompilerService* 2>/dev/null | wc -l); echo "$d: $n rapoarte MTLCompilerService"; done
ls -t ~/Library/Logs/DiagnosticReports/MTLCompilerService* /Library/Logs/DiagnosticReports/MTLCompilerService* 2>/dev/null | head -60 > /tmp/gg57.$$
echo "pe zile/ore: $(sed -E 's/.*MTLCompilerService-([0-9-]+)-([0-9]{2}).*/\1 \2h/' /tmp/gg57.$$ | sort | uniq -c | tr -s ' ' | tr '\n' ';')"
mkdir -p ~/GG-E0/c2-57 && cat /tmp/gg57.$$ | while read f; do cp "$f" ~/GG-E0/c2-57/ 2>/dev/null; done; rm -f /tmp/gg57.$$
echo "alte căderi azi (top): $(ls ~/Library/Logs/DiagnosticReports /Library/Logs/DiagnosticReports 2>/dev/null | grep "$(date +%Y-%m-%d)" | sed -E 's/-[0-9]{4}-[0-9]{2}-[0-9]{2}-[0-9]+.*//' | sort | uniq -c | sort -rn | head -8 | tr -s ' ' | tr '\n' ';')"
echo "-- agent precompilare:"; tail -6 ~/Library/Logs/GoldenGate/pcq.log 2>/dev/null; pgrep -fl "gg_pcq " | cut -c1-160
G
scp -q "${O[@]}" "$T:GG-E0/c2-57/*" "$W/ips/" 2>/dev/null; ssh "${O[@]}" $T 'rm -rf "$HOME/GG-E0/c2-57"'; echo "rapoarte aduse: $(ls "$W/ips" | wc -l)"
} 2>&1 | grep -v '^dyld' | tee "$W/raport.txt"
echo "raport: $W/raport.txt"; echo GG_C2_57_IMAC=GATA

#!/bin/bash
# GG-ISS045-R2 — DOAR CITIRE (GG-ISS-045): după R6C, mai apare compilarea Metal lungă la prima pornire a unei aplicații?
# Citește jurnalul MacBook-ului de la ultima pornire: toate compilările MTLCompilerService > 10 s, pe ce proces și pe ce GPU
# era ecranul. Nu pornește nicio aplicație, pe MacBook doar un fișier temporar în /tmp, șters la final. O singură parolă, ~1–3 minute.
set -u
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
G="$HOME/Desktop/Golden"; F="$G/GG-ISS045-R1"
. "$G/GG-RETEA/gg-macbook.sh" || { echo "STOP: lipsește GG-RETEA/gg-macbook.sh"; exit 1; }
S=$(date +%Y%m%d-%H%M%S); OUT="$F/rapoarte/ISS045-R2-$S.txt"; mkdir -p "$F/rapoarte"
{
echo "GG_ISS045_R2 start $(date '+%F %T')"
GG_MB_ORA=0; gg_mb_gaseste "${1:-}" || { echo "STOP: MacBook negăsit"; exit 1; }
ssh -o ConnectTimeout=30 "${GG_MB_SSHID[@]}" "$GG_MB_TINTA" '
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
echo "=== context"; uptime; sysctl -n kern.boottime; diskutil info / 2>/dev/null | awk -F": *" "/Snapshot UUID/{print \"snapshot \"\$2; exit}"
system_profiler SPDisplaysDataType 2>/dev/null | egrep -i "Chipset|Main Display|Online"; pmset -g | egrep -i gpuswitch
echo "=== compilări Metal de la pornire"
log show --style compact --last boot --predicate "process == \"MTLCompilerService\" AND eventMessage CONTAINS \"Compilation SUCCESS\"" 2>/dev/null > /tmp/gg-iss045r2.txt
echo "total=$(grep -c "Compilation SUCCESS" /tmp/gg-iss045r2.txt)"
echo "=== peste 10 s (oră, proces, durată)"
perl -ne "print \"\$1 \$2 \$3 ms\n\" if /^(\S+ \S+).*ParentProcessName=([^)]*)\).*Time ([\d.]+) ms/ && \$3>10000" /tmp/gg-iss045r2.txt
echo "=== maxim pe proces"
perl -ne "if(/ParentProcessName=(.*?)_\d+\).*Time ([\d.]+) ms/){\$m{\$1}=\$2 if \$2>\$m{\$1}; \$n{\$1}++} END{printf \"%-40s n=%d max=%.0f ms\n\",\$_,\$n{\$_},\$m{\$_} for sort {\$m{\$b}<=>\$m{\$a}} keys %m}" /tmp/gg-iss045r2.txt | head -25
echo "=== comutări GPU de la pornire (ultimele 20)"
log show --style compact --last boot --predicate "eventMessage CONTAINS[c] \"gpu switch\" OR eventMessage CONTAINS[c] \"GPUSwitch\" OR eventMessage CONTAINS[c] \"muxed\"" 2>/dev/null | tail -20 | cut -c1-200
rm -f /tmp/gg-iss045r2.txt; echo "curățat"
'
echo "GG_ISS045_R2 gata $(date '+%F %T')"
} 2>&1 | tee "$OUT"

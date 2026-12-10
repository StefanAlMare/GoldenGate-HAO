#!/bin/bash
# GG-FACETIME-R2-WindowServer — DOAR CITIRE. Rulează pe iMac; pe MacBook doar citește prin SSH.
# R1 a arătat: la pornirea camerei în FaceTime cade WindowServer (nu FaceTime): SIGSEGV, salt la 0x100 din
# QuartzCore CA::OGL::prepare_one_filter (randorul CoreAnimation „OGL” peste GeForceMTLDriver/Kepler).
# Aici adun ce trebuie ca reparația să fie sistemică:
#   pas 1 (≤40 s)  recensământ: toate crash-urile WindowServer din istoric, cu ora și primele cadre
#   pas 2 (≤90 s)  dezasamblarea funcției CA::OGL::prepare_one_filter de pe MacBook (fără să scrie acolo)
#   pas 3 (≤150 s) jurnalul WindowServer în minutul dinaintea crash-urilor de la 23:23 și 23:24
set -u
G="$HOME/Desktop/Golden"; D="$G/GG-FACETIME-R1/rapoarte"; mkdir -p "$D"; S=$(date +%Y%m%d-%H%M%S)
TARGET="${1:-<user>@<lan-ip>}"; OUT="$D/WindowServer-R2-$S.txt"; ASM="$D/QuartzCore-prepare_one_filter-$S.s"
SSHO=(-o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=8)
lim(){ perl -e 'alarm shift; exec @ARGV' "$@"; }
ts(){ while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done; }
{
echo "GG_FACETIME_R2 start $(date '+%F %T') țintă $TARGET"
echo "=== pas 1: recensământ crash-uri WindowServer"
lim 40 ssh "${SSHO[@]}" "$TARGET" 'export PATH=/usr/bin:/bin:/usr/sbin:/sbin
echo "VIATA_R2 $(date "+%F %T") $(sw_vers -buildVersion)"
for f in $(ls -t /Library/Logs/DiagnosticReports/WindowServer*.ips /Library/Logs/DiagnosticReports/Retired/WindowServer*.ips ~/Library/Logs/DiagnosticReports/WindowServer*.ips 2>/dev/null | head -40); do
 tail -n +2 "$f" | python3 -c "
import json,sys
try: j=json.load(sys.stdin)
except Exception: print(\"  nelizibil\", sys.argv[1]); sys.exit()
t=j[\"threads\"][j.get(\"faultingThread\",0)][\"frames\"]; im=j[\"usedImages\"]
def fr(x):
  i=im[x[\"imageIndex\"]] if x.get(\"imageIndex\",-1)>=0 else {}
  return (i.get(\"name\") or i.get(\"path\",\"?\")).split(\"/\")[-1]+\":\"+(x.get(\"symbol\") or hex(x.get(\"imageOffset\",0)))[:60]
e=j.get(\"exception\",{})
print(\"  \",j.get(\"captureTime\",\"?\")[:19],e.get(\"type\"),e.get(\"subtype\",\"\")[:40],\"|\",\" < \".join(fr(x) for x in t[:3]))
" "$f"; done' > "$D/.r2p1-$S" 2>&1
grep -q VIATA_R2 "$D/.r2p1-$S" || { echo "STOP: MacBook-ul nu răspunde prin SSH"; cat "$D/.r2p1-$S"; exit 1; }
cat "$D/.r2p1-$S"; echo "total crash-uri WindowServer listate: $(grep -c '^  ' "$D/.r2p1-$S")"
echo "  dintre ele, aceeași semnătură (prepare_one_filter): $(grep -c prepare_one_filter "$D/.r2p1-$S")"; rm -f "$D/.r2p1-$S"
echo "=== pas 2: dezasamblare QuartzCore CA::OGL::prepare_one_filter"
lim 90 ssh "${SSHO[@]}" "$TARGET" 'export PATH=/usr/bin:/bin:/usr/sbin:/sbin
Q=/System/Library/Frameworks/QuartzCore.framework/Versions/A/QuartzCore
dyld_info -disassemble "$Q" 2>/dev/null | awk "/^[^ \t].*prepare_one_filter.*:\$/{p=1; print; next} p&&/^[^ \t].*:\$/{exit} p{print}"' > "$ASM" 2>/dev/null
n=$(wc -l < "$ASM" | tr -d ' ')
if [ "$n" -lt 20 ]; then echo "  dyld_info n-a dat nimic ($n linii); încerc lldb"
 lim 90 ssh "${SSHO[@]}" "$TARGET" "lldb --batch -o 'target create --no-dependents /System/Library/Frameworks/QuartzCore.framework/Versions/A/QuartzCore' -o 'disassemble -n \"CA::OGL::prepare_one_filter(CA::OGL::Filter*&, CA::OGL::Renderer&, CA::OGL::Layer&, CA::Render::Filter const*, bool, bool, CA::OGL::SourceRequirement&)\"'" > "$ASM" 2>&1
 n=$(wc -l < "$ASM" | tr -d ' '); fi
echo "  $n linii în $ASM"
echo "=== pas 3: jurnal WindowServer înaintea crash-urilor (23:22:30–23:24:35)"
lim 150 ssh "${SSHO[@]}" "$TARGET" "/usr/bin/log show --start '2026-12-06 23:22:30' --end '2026-12-06 23:24:35' --style compact --predicate 'process == \"WindowServer\" OR (process == \"FaceTime\" AND (eventMessage CONTAINS[c] \"effect\" OR eventMessage CONTAINS[c] \"filter\" OR eventMessage CONTAINS[c] \"camera\" OR eventMessage CONTAINS \"GG_\"))'" 2>/dev/null \
 | grep -a -v -E 'BackgroundTask|ManagedSettings' | grep -a -i -E 'filter|effect|ogl|metal|gg_|kepler|shader|compile|fault|error|crash|camera|portrait|blur|reactions|preview' | tail -120 | cut -c1-300
echo "GG_FACETIME_R2 gata $(date '+%F %T')"
} 2>&1 | ts | tee "$OUT"
echo; echo "Raport: $OUT"

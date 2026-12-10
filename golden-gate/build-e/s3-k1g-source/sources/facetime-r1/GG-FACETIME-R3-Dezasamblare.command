#!/bin/bash
# GG-FACETIME-R3-Dezasamblare — DOAR CITIRE. Rulează pe iMac; pe MacBook doar citește prin SSH.
# R2 nu a putut dezasambla QuartzCore (biblioteca e doar în shared cache, nu pe disc) și recensământul s-a oprit la un glob gol.
#   pas 1 (≤40 s)  recensământ crash-uri WindowServer (find, inclusiv Retired)
#   pas 2 (≤120 s) dezasamblare prepare_one_filter: întâi lldb pe binarul WindowServer (QuartzCore vine din shared cache), apoi dyld_info
#   pas 3 (≤150 s) jurnalul WindowServer (CoreAnimation/OGL) pentru a doua cădere, 23:24:35–23:25:10
set -u
G="$HOME/Desktop/Golden"; D="$G/GG-FACETIME-R1/rapoarte"; mkdir -p "$D"; S=$(date +%Y%m%d-%H%M%S)
TARGET="${1:-<user>@<lan-ip>}"; OUT="$D/WindowServer-R3-$S.txt"; ASM="$D/QuartzCore-prepare_one_filter-R3-$S.s"
SSHO=(-o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=8)
lim(){ perl -e 'alarm shift; exec @ARGV' "$@"; }
ts(){ while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done; }
{
echo "GG_FACETIME_R3 start $(date '+%F %T') țintă $TARGET"
echo "=== pas 1: recensământ crash-uri WindowServer"
lim 40 ssh "${SSHO[@]}" "$TARGET" '/bin/bash -c '\''echo VIATA_R3; find /Library/Logs/DiagnosticReports ~/Library/Logs/DiagnosticReports -name "WindowServer*" 2>/dev/null | while IFS= read -r f; do echo "$(stat -f "%Sm" -t "%F %T" "$f") $(basename "$f") $(grep -o "prepare_one_filter" "$f" | head -1)"; done | sort'\''' > "$D/.r3p1-$S" 2>&1
grep -q VIATA_R3 "$D/.r3p1-$S" || { echo "STOP: MacBook-ul nu răspunde prin SSH"; cat "$D/.r3p1-$S"; exit 1; }
grep -v VIATA_R3 "$D/.r3p1-$S" | sed 's/^/  /'; echo "  total: $(grep -vc VIATA_R3 "$D/.r3p1-$S"), cu prepare_one_filter: $(grep -c prepare_one_filter "$D/.r3p1-$S")"; rm -f "$D/.r3p1-$S"
echo "=== pas 2: dezasamblare"
N='CA::OGL::prepare_one_filter(CA::OGL::Filter*&, CA::OGL::Renderer&, CA::OGL::Layer&, CA::Render::Filter const*, bool, bool, CA::OGL::SourceRequirement&)'
lim 120 ssh "${SSHO[@]}" "$TARGET" "lldb --batch -o 'target create /System/Library/PrivateFrameworks/SkyLight.framework/Versions/A/Resources/WindowServer' -o 'image list QuartzCore' -o 'image lookup -n \"$N\"' -o 'disassemble -n \"$N\"' 2>&1" > "$ASM" 2>&1
n=$(grep -c -E '^\s*(->)?\s*(QuartzCore|0x)' "$ASM")
if [ "$n" -lt 50 ]; then echo "  lldb: $n instrucțiuni; încerc dyld_info"
  lim 120 ssh "${SSHO[@]}" "$TARGET" "/usr/bin/dyld_info -disassemble /System/Library/Frameworks/QuartzCore.framework/Versions/A/QuartzCore 2>&1 | awk '/prepare_one_filter/ && /:\$/ {p=1} p {print; c++} c>2500 {exit}'" >> "$ASM" 2>&1
  n=$(wc -l < "$ASM" | tr -d ' '); fi
echo "  $n linii utile în $ASM"; grep -m3 -E 'QuartzCore|error' "$ASM" | sed 's/^/  /'
echo "=== pas 3: jurnal WindowServer 23:24:35–23:25:10"
lim 150 ssh "${SSHO[@]}" "$TARGET" "/usr/bin/log show --start '2026-12-06 23:24:35' --end '2026-12-06 23:25:10' --style compact --predicate 'process == \"WindowServer\" AND (subsystem == \"com.apple.coreanimation\" OR messageType == error OR messageType == fault OR eventMessage CONTAINS \"GG_\")'" 2>/dev/null | tail -60 | cut -c1-300
echo "GG_FACETIME_R3 gata $(date '+%F %T')"
} 2>&1 | ts | tee "$OUT"
echo; echo "Raport: $OUT"

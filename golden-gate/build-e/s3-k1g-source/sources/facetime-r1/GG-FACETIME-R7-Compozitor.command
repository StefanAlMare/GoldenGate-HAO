#!/bin/bash
# GG-FACETIME-R7-Compozitor — DOAR CITIRE. Rulează pe iMac; pe MacBook doar lldb static prin SSH (fără atașare la procese).
# R6: tabela SkyLight`quartzcore_vtable nu e referită din funcțiile cu „QuartzCore” în nume. Obiectul greșit stă pe stiva
# cadrelor SkyLight din crash (MetalCompositeLayer). Aici dezasamblez exact acele cadre + intrarea QuartzCore pe care o cheamă,
# și caut unde se scrie quartzcore_vtable și ce se pune la +0x280 / ce se cheamă prin slotul 0x10.
#   pas 1 (≤150 s) dezasamblare: __MetalCompositeLayer_block_invoke, MetalCompositeLayer, CARenderOGLRenderDisplayWithOptions
set -u
G="$HOME/Desktop/Golden"; D="$G/GG-FACETIME-R1/rapoarte"; mkdir -p "$D"; S=$(date +%Y%m%d-%H%M%S)
TARGET="${1:-<user>@<lan-ip>}"; OUT="$D/WindowServer-R7-$S.txt"; ASM="$D/SkyLight-compozitor-$S.s"
SSHO=(-o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=8)
lim(){ perl -e 'alarm shift; exec @ARGV' "$@"; }
ts(){ while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done; }
WS=/System/Library/PrivateFrameworks/SkyLight.framework/Versions/A/Resources/WindowServer
flt(){ grep -v -E 'Python|python|sys\.|PYTHON|Traceback|NameError|File "<string>"|isolated|environment|user site|import site|program name|^ +./Applications|^ +\]|Consider setting|Could not find'; }
{
echo "GG_FACETIME_R7 start $(date '+%F %T') țintă $TARGET"
echo "=== pas 1: dezasamblare cadre"
CMDS=(-o "target create --arch x86_64 $WS" -o "disassemble -n __MetalCompositeLayer_block_invoke" -o "disassemble -n MetalCompositeLayer" -o "disassemble -n CARenderOGLRenderDisplayWithOptions")
printf -v RC " %q" "${CMDS[@]}"
lim 150 ssh "${SSHO[@]}" "$TARGET" "lldb --batch$RC 2>&1" 2>&1 | flt > "$ASM"
echo "  $(wc -l < "$ASM" | tr -d ' ') linii; quartzcore_vtable: $(grep -c quartzcore_vtable "$ASM"); 0x280: $(grep -c '0x280' "$ASM")"
grep -n -B6 -A6 -E 'quartzcore_vtable|0x280\(' "$ASM" | cut -c1-200 | head -150
rm -f "$D/.r7-$S"
echo "GG_FACETIME_R7 gata $(date '+%F %T')"
} 2>&1 | ts | tee "$OUT"
echo; echo "Raport: $OUT"

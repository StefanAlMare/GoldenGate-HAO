#!/bin/bash
# GG-FACETIME-R5-Vtable — DOAR CITIRE. Rulează pe iMac; pe MacBook doar citește prin SSH (lldb static, fără atașare la procese).
# R4 a dovedit: QuartzCore prepare_one_filter+2034 face  callq *0x3f0(%rcx), unde rcx = tabela virtuală (vtable) a obiectului
# întors de  ctx->[+0x280]->vfunc[0x10](). Slotul 0x3f0 din acea tabelă conține 0x100 → tabela e mai scurtă decât
# așteaptă QuartzCore (obiect de altă clasă / altă versiune). Tabela era la 0x7ff84ac0f470 (cu slide 0x7493000 → 0x7ff84377c470).
#   pas 1 (≤120 s) ce clasă are tabela de la 0x7ff84377c470 + conținutul ei simbolizat (slotul 0x3f0 inclus)
#   pas 2 (≤120 s) tabelele claselor CA::OGL::*Context și ce metodă stă la slotul 0x3f0 în fiecare
set -u
G="$HOME/Desktop/Golden"; D="$G/GG-FACETIME-R1/rapoarte"; mkdir -p "$D"; S=$(date +%Y%m%d-%H%M%S)
TARGET="${1:-<user>@<lan-ip>}"; OUT="$D/WindowServer-R5-$S.txt"
SSHO=(-o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=8)
lim(){ perl -e 'alarm shift; exec @ARGV' "$@"; }
ts(){ while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done; }
WS=/System/Library/PrivateFrameworks/SkyLight.framework/Versions/A/Resources/WindowServer
V=0x7ff84377c470
{
echo "GG_FACETIME_R5 start $(date '+%F %T') țintă $TARGET"
echo "=== pas 1: tabela de la $V"
lim 120 ssh "${SSHO[@]}" "$TARGET" "lldb --batch -o 'target create --arch x86_64 $WS' -o 'image lookup -v -a $V' -o 'image lookup -a $((V-16))' -o 'memory read --force -fA -s8 -c 136 $((V-16))' 2>&1" 2>&1 \
 | grep -v -E 'Python|python|sys\.|PYTHON|Traceback|NameError|File \"<string>\"|isolated|environment|user site|import site|program name|^\s+.\/Applications|^\s+\]|Consider setting|Could not find'
echo "=== pas 2: tabelele CA::OGL::*Context și slotul 0x3f0"
lim 120 ssh "${SSHO[@]}" "$TARGET" "lldb --batch -o 'target create --arch x86_64 $WS' -o 'image lookup -r -s \"^vtable for CA::OGL::.*(Context|Surface|Renderer)\"' 2>&1" 2>/dev/null > "$D/.r5-$S"
grep -E 'Address:|Summary:' "$D/.r5-$S" | sed 's/^ */  /' | head -40
CMDS=(-o "target create --arch x86_64 $WS")
for a in $(grep -o 'Address: QuartzCore\[0x[0-9a-f]*\]' "$D/.r5-$S" | grep -o '0x[0-9a-f]*' | head -15); do
  s=$(printf '0x%x' $((a+16+0x3f0))); CMDS+=(-o "memory read --force -fA -s8 -c 1 $s")
done
printf -v RC " %q" "${CMDS[@]}"
lim 120 ssh "${SSHO[@]}" "$TARGET" "lldb --batch$RC 2>&1" 2>/dev/null | grep -E '^0x' | sed 's/^/  slot0x3f0 /'
rm -f "$D/.r5-$S"
echo "GG_FACETIME_R5 gata $(date '+%F %T')"
} 2>&1 | ts | tee "$OUT"
echo; echo "Raport: $OUT"

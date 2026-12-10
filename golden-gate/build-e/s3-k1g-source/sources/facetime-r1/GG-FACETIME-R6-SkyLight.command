#!/bin/bash
# GG-FACETIME-R6-SkyLight — DOAR CITIRE. Rulează pe iMac; pe MacBook doar lldb static prin SSH (fără atașare la procese).
# R5: obiectul pe care QuartzCore îl tratează drept CA::OGL::Context are ca „vtable” tabela SkyLight`quartzcore_vtable
# (__bss, 14 intrări, umplută la rulare). Deci SkyLight îi dă lui QuartzCore un obiect-adaptor, nu un context.
# Aici aflu cine umple tabela și ce întoarce intrarea 2 (slotul 0x10), ca garda să se pună exact pe acea predare.
#   pas 1 (≤120 s) simbolurile SkyLight/QuartzCore legate de quartzcore_vtable
#   pas 2 (≤150 s) dezasamblarea funcțiilor SkyLight care scriu/citesc quartzcore_vtable
set -u
G="$HOME/Desktop/Golden"; D="$G/GG-FACETIME-R1/rapoarte"; mkdir -p "$D"; S=$(date +%Y%m%d-%H%M%S)
TARGET="${1:-<user>@<lan-ip>}"; OUT="$D/WindowServer-R6-$S.txt"; ASM="$D/SkyLight-quartzcore_vtable-$S.s"
SSHO=(-o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=8)
lim(){ perl -e 'alarm shift; exec @ARGV' "$@"; }
ts(){ while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done; }
WS=/System/Library/PrivateFrameworks/SkyLight.framework/Versions/A/Resources/WindowServer
flt(){ grep -v -E 'Python|python|sys\.|PYTHON|Traceback|NameError|File "<string>"|isolated|environment|user site|import site|program name|^ +./Applications|^ +\]|Consider setting|Could not find'; }
{
echo "GG_FACETIME_R6 start $(date '+%F %T') țintă $TARGET"
echo "=== pas 1: simboluri"
lim 120 ssh "${SSHO[@]}" "$TARGET" "lldb --batch -o 'target create --arch x86_64 $WS' -o 'image lookup -r -s \"[Qq]uartz[Cc]ore\" SkyLight' -o 'image lookup -r -n \"[Qq]uartz[Cc]ore|CAOGL|ca_ogl|CARenderOGL\" SkyLight' 2>&1" 2>&1 | flt > "$D/.r6-$S"
grep -E 'Summary:|Address:' "$D/.r6-$S" | sed 's/^ */  /' | head -80
echo "=== pas 2: funcțiile SkyLight care folosesc quartzcore_vtable"
CMDS=(-o "target create --arch x86_64 $WS")
for n in $(grep -o 'Summary: SkyLight`[A-Za-z0-9_:]*' "$D/.r6-$S" | sed 's/.*`//' | grep -v -x quartzcore_vtable | sort -u | head -25); do CMDS+=(-o "disassemble -n $n"); done
printf -v RC " %q" "${CMDS[@]}"
lim 150 ssh "${SSHO[@]}" "$TARGET" "lldb --batch$RC 2>&1" 2>&1 | flt > "$ASM"
echo "  $(wc -l < "$ASM" | tr -d ' ') linii; referințe la quartzcore_vtable: $(grep -c quartzcore_vtable "$ASM")"
grep -n -B3 -A3 'quartzcore_vtable' "$ASM" | cut -c1-200 | head -120
rm -f "$D/.r6-$S"
echo "GG_FACETIME_R6 gata $(date '+%F %T')"
} 2>&1 | ts | tee "$OUT"
echo; echo "Raport: $OUT"

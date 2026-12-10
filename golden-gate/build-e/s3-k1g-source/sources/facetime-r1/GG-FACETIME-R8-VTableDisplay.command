#!/bin/bash
# GG-FACETIME-R8-VTableDisplay — DOAR CITIRE. Rulează pe iMac; pe MacBook doar lldb static prin SSH (fără atașare la procese).
# R7: QuartzCore CARenderOGLRenderDisplayWithOptions pune la context+0x280 un obiect de pe stivă de tip
# (anonymous namespace)::VTableDisplay, care învelește structura SkyLight (prima ei valoare = &quartzcore_vtable).
# Aici citesc tabela virtuală VTableDisplay și dezasamblez metodele ei, ca să dovedesc că slotul 0x10 întoarce
# structura SkyLight (nu un CA::OGL::Context). Doar lldb static.
#   pas 1 (≤150 s) adresa tabelei, sloturile simbolizate, dezasamblarea sloturilor 0..5
set -u
G="$HOME/Desktop/Golden"; D="$G/GG-FACETIME-R1/rapoarte"; mkdir -p "$D"; S=$(date +%Y%m%d-%H%M%S)
TARGET="${1:-<user>@<lan-ip>}"; OUT="$D/WindowServer-R8-$S.txt"; ASM="$D/QuartzCore-VTableDisplay-$S.s"
SSHO=(-o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=8)
lim(){ perl -e 'alarm shift; exec @ARGV' "$@"; }
ts(){ while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done; }
WS=/System/Library/PrivateFrameworks/SkyLight.framework/Versions/A/Resources/WindowServer
flt(){ grep -v -E 'Python|python|sys\.|PYTHON|Traceback|NameError|File "<string>"|isolated|environment|user site|import site|program name|^ +./Applications|^ +\]|Consider setting|Could not find'; }
{
echo "GG_FACETIME_R8 start $(date '+%F %T') țintă $TARGET"
echo "=== pas 1: VTableDisplay"
lim 120 ssh "${SSHO[@]}" "$TARGET" "lldb --batch -o 'target create --arch x86_64 $WS' -o 'image lookup -r -s \"VTableDisplay\"' 2>&1" 2>&1 | flt > "$D/.r8-$S"
grep -E 'Address:|Summary:' "$D/.r8-$S" | sed 's/^ */  /'
V=$(grep -B1 'Summary: QuartzCore`vtable for (anonymous namespace)::VTableDisplay$' "$D/.r8-$S" | grep -o 'QuartzCore\[0x[0-9a-f]*\]' | grep -o '0x[0-9a-f]*' | head -1)
[ -n "$V" ] || { echo "STOP: nu găsesc tabela VTableDisplay"; exit 1; }
echo "  tabela: $V"
lim 120 ssh "${SSHO[@]}" "$TARGET" "lldb --batch -o 'target create --arch x86_64 $WS' -o 'memory read --force -fA -s8 -c 10 $V' 2>&1" 2>&1 | flt | grep '^0x' > "$ASM.slots"
cat "$ASM.slots" | sed 's/^/  /'
CMDS=(-o "target create --arch x86_64 $WS")
# pointerii din shared cache sunt codați (slide info v3): țintă = 0x7ff800000000 + (valoare & 0xFFFFFFFFF)
for a in $(sed -n '3,9p' "$ASM.slots" | awk '{print $2}' | perl -ne 'chomp; next unless /^0x/; printf "0x%x\n", 0x7ff800000000 + (hex($_) & 0xFFFFFFFFF)'); do echo "  slot -> $a";  CMDS+=(-o "disassemble -s $a -c 40"); done
printf -v RC " %q" "${CMDS[@]}"
lim 150 ssh "${SSHO[@]}" "$TARGET" "lldb --batch$RC 2>&1" 2>&1 | flt > "$ASM"
echo "  $(wc -l < "$ASM" | tr -d ' ') linii de dezasamblare în $ASM"
grep -E '^QuartzCore`|retq|0x[0-9a-f]+\(%rdi\), %rax|movq +%rdi, %rax' "$ASM" | head -60 | cut -c1-180
rm -f "$D/.r8-$S"
echo "GG_FACETIME_R8 gata $(date '+%F %T')"
} 2>&1 | ts | tee "$OUT"
echo; echo "Raport: $OUT"

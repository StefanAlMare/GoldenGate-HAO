#!/bin/bash
# GG-FACETIME-R9-Provenienta — DOAR CITIRE. Rulează pe iMac; pe MacBook doar lldb static prin SSH (fără atașare la procese, fără root).
# pas 1  copiază (fără să le ruleze) scripturile ChatGPT care au instalat ingress-ul actual 85bc6972 (41.952 B):
#        GoldenGate-E-CacheGPU.command (03.12 23:30Z) și GoldenGate-E-SchedulerHAO.command (04.12 00:25Z = mtime-ul ingress-ului)
#        în Golden/GG-FACETIME-R1/provenienta-ingress/, ca să recuperez sursa și ce schimbă în WindowServer.
# pas 2  dezasamblează funcția din slotul 0x3f0 al contextelor CA::OGL (0x7ff81101998c) și ce o suprascrie,
#        ca să calific ce înseamnă pentru QuartzCore rezultatul NULL al gărzii (efectul funcțional).
set -u
G="$HOME/Desktop/Golden"; D="$G/GG-FACETIME-R1/rapoarte"; P="$G/GG-FACETIME-R1/provenienta-ingress"; mkdir -p "$D" "$P"; S=$(date +%Y%m%d-%H%M%S)
TARGET="${1:-<user>@<lan-ip>}"; OUT="$D/WindowServer-R9-$S.txt"; ASM="$D/QuartzCore-slot3f0-$S.s"
SRC="$HOME/Documents/ChatGPT/Golden Gate"
SSHO=(-o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=8)
lim(){ perl -e 'alarm shift; exec @ARGV' "$@"; }
ts(){ while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done; }
WS=/System/Library/PrivateFrameworks/SkyLight.framework/Versions/A/Resources/WindowServer
flt(){ grep -v -E 'Python|python|sys\.|PYTHON|Traceback|NameError|File "<string>"|isolated|environment|user site|import site|program name|^ +./Applications|^ +\]|Consider setting|Could not find'; }
{
echo "GG_FACETIME_R9 start $(date '+%F %T') țintă $TARGET"
echo "=== pas 1: scripturile care au instalat ingress-ul"
for n in GoldenGate-E-CacheGPU.command GoldenGate-E-SchedulerHAO.command; do
  if [ -f "$SRC/$n" ]; then cp -p "$SRC/$n" "$P/$n" && echo "  $n $(stat -f %z "$P/$n") B $(shasum -a 256 "$P/$n" | cut -c1-16) $(stat -f %Sm "$P/$n")"
  else echo "  LIPSĂ: $SRC/$n"; fi
done
ls -la "$SRC" 2>/dev/null | grep -i -E 'cache|sched|ingress|metal' | sed 's/^/  /'
echo "=== pas 2: slotul 0x3f0 (funcția de bază și suprascrierile)"
CMDS=(-o "target create --arch x86_64 $WS")
for a in 0x7ff81101998c 0x7ff810f1371e 0x7ff810f891d4 0x7ff8112b64a0 0x7ff8112b65b6; do
  CMDS+=(-o "image lookup -a $a" -o "disassemble -s $a -c 24")
done
printf -v RC " %q" "${CMDS[@]}"
lim 150 ssh "${SSHO[@]}" "$TARGET" "lldb --batch$RC 2>&1" 2>&1 | flt > "$ASM"
echo "  $(wc -l < "$ASM" | tr -d ' ') linii în $ASM"
grep -E 'Summary:|^QuartzCore`|retq|movb|movl +\$0x[01], %eax|xorl +%eax, %eax|sete|setne' "$ASM" | head -80 | cut -c1-180
echo "GG_FACETIME_R9 gata $(date '+%F %T')"
} 2>&1 | ts | tee "$OUT"
echo; echo "Raport: $OUT"

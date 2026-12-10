#!/bin/bash
# GG-FACETIME-R4-x86 — DOAR CITIRE. Rulează pe iMac; pe MacBook doar citește prin SSH.
# R3: QuartzCore găsit (UUID 185CE95A = cel din crash), dar lldb l-a dezasamblat ca arm64. Aici forțez x86_64
# și aduc și octeții bruți ai funcției (îi dezasamblez eu), plus raportul WindowServer din 04.12 02:44 (aceeași semnătură).
#   pas 1 (≤120 s) dezasamblare x86_64 + octeți bruți (prepare_one_filter, 2600 B)
#   pas 2 (≤30 s)  copiez WindowServer-2026-12-04-024445.ips
set -u
G="$HOME/Desktop/Golden"; D="$G/GG-FACETIME-R1/rapoarte"; mkdir -p "$D"; S=$(date +%Y%m%d-%H%M%S)
TARGET="${1:-<user>@<lan-ip>}"; OUT="$D/WindowServer-R4-$S.txt"; ASM="$D/QuartzCore-prepare_one_filter-x86-$S.s"
SSHO=(-o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=8)
lim(){ perl -e 'alarm shift; exec @ARGV' "$@"; }
ts(){ while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done; }
{
echo "GG_FACETIME_R4 start $(date '+%F %T') țintă $TARGET"
echo "=== pas 1: dezasamblare x86_64"
N='CA::OGL::prepare_one_filter(CA::OGL::Filter*&, CA::OGL::Renderer&, CA::OGL::Layer&, CA::Render::Filter const*, bool, bool, CA::OGL::SourceRequirement&)'
lim 120 ssh "${SSHO[@]}" "$TARGET" "lldb --batch -o 'target create --arch x86_64 /System/Library/PrivateFrameworks/SkyLight.framework/Versions/A/Resources/WindowServer' -o 'image list QuartzCore' -o 'disassemble -n \"$N\"' -o 'memory read --force -s1 -fx -c 2600 0x7ff8110a9afa' 2>&1" > "$ASM" 2>&1
echo "  instrucțiuni: $(grep -c '<+[0-9]*>:' "$ASM"); x86 tipic (callq/movq): $(grep -c -E 'callq|movq' "$ASM"); linii de octeți: $(grep -c '^0x' "$ASM")"
grep -E '<\+20(1|2|3)[0-9]>:' "$ASM" | sed 's/^/  /' | cut -c1-200
echo "=== pas 2: raportul WindowServer din 04.12"
lim 30 ssh "${SSHO[@]}" "$TARGET" 'cat "$(find /Library/Logs/DiagnosticReports ~/Library/Logs/DiagnosticReports -name WindowServer-2026-12-04-024445.ips 2>/dev/null | head -1)"' > "$D/WindowServer-2026-12-04-024445.ips" 2>/dev/null
echo "  $(wc -c < "$D/WindowServer-2026-12-04-024445.ips" | tr -d ' ') octeți"
echo "GG_FACETIME_R4 gata $(date '+%F %T')"
} 2>&1 | ts | tee "$OUT"
echo; echo "Raport: $OUT"

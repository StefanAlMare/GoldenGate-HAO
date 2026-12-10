#!/bin/bash
# GG-FACETIME-R20 — probă locală (fără sudo; nimic instalat; macOS, OCLP, PSP, EFI, HAO neatinse; o singură parolă SSH; nu scrie fișiere în sistem).
# GG-ISS-034: apelul FaceTime video spre iPhone nu pornește, fiindcă grupul `cam2` al iPhone-ului e doar HEVC.
#   Întrebare: există pe MacBook un decodor HEVC real (software)? Codez 12 cadre sintetice cu encoderul VideoToolbox și le decodez înapoi (control: H264).
#   pas 1 iMac:    compilez proba (codare + decodare VideoToolbox) pentru MacBook
#   pas 2 MacBook: circuitul H264/HEVC, decodoare pe disc, jurnal decodor; la final se șterge ~/Developer/GG-HEVC-R20
set -u
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
G="$HOME/Desktop/Golden"; F="$G/GG-FACETIME-R1"; R="$F/GG-HEVC-R20"
TARGET="${1:-<user>@<lan-ip>}"; S=$(date +%Y%m%d-%H%M%S); W="$R/work-$S"; OUT="$F/rapoarte/R20-$S.txt"; RP="$F/rapoarte/R20-$S"
mkdir -p "$F/rapoarte" "$W/pkg" "$RP"
SSHO=(-o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=40)
lim(){ perl -e 'alarm shift; exec @ARGV' "$@"; }
ts(){ while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done; }
{
echo "GG_FACETIME_R20 start $(date '+%F %T')"
CL=$(xcrun --find clang 2>/dev/null); SDK=$(xcrun --sdk macosx --show-sdk-path 2>/dev/null)
[ -x "$CL" ] && [ -d "$SDK" ] || { echo "STOP: clang/SDK lipsesc pe iMac"; exit 1; }
CF=(-arch x86_64 -isysroot "$SDK" -mmacosx-version-min=13.0 -O1 -Wall -Wno-deprecated-declarations)
echo "=== pas 1: compilare pe iMac"
"$CL" "${CF[@]}" -fobjc-arc "$R/source/gg_vt_roundtrip.m" -framework Foundation -framework VideoToolbox -framework CoreMedia -framework CoreVideo -framework AVFoundation -o "$W/pkg/gg_vt_roundtrip" 2>"$W/probe.log" \
  && { codesign --force --sign - --timestamp=none "$W/pkg/gg_vt_roundtrip" 2>/dev/null; echo "  proba OK"; } || { echo "  proba EȘUATĂ"; tail -15 "$W/probe.log"; exit 1; }
cp "$R/source/remote.sh" "$W/pkg/"
tar czf "$W/pkg.tgz" -C "$W/pkg" . || { echo "STOP: pachet"; exit 1; }
echo "=== pas 2: MacBook (o singură parolă; ~3 minute)"
RCMD='D="$HOME/Developer/GG-HEVC-R20"; rm -rf "$D"; mkdir -p "$D"; tar xzf - -C "$D" && /bin/bash "$D/remote.sh"'
lim 400 ssh "${SSHO[@]}" "$TARGET" "$RCMD" < "$W/pkg.tgz" | tar xzf - -C "$RP"
P="$RP/rap"
[ -d "$P" ] || { echo "STOP: nu au venit rapoarte"; exit 1; }
echo "=== A: circuit codare/decodare"
cut -c1-240 "$P/rt.txt" | sed 's/^/  /'
echo "=== B: decodoare pe disc"
cut -c1-240 "$P/disc.txt" | sed 's/^/  /'
echo "=== C: jurnal decodor (6 h)"
sed 's/^/  /' "$P/log-dec.txt"
rm -rf "$W"
echo "GG_FACETIME_R20 gata $(date '+%F %T')"
} 2>&1 | ts | tee "$OUT"
echo; echo "Raport: $OUT"

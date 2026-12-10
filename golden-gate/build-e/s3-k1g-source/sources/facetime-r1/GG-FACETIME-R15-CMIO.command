#!/bin/bash
# GG-FACETIME-R15 (R14 + spionul legat direct în fixture, fără DYLD_INSERT_LIBRARIES; scenariu „unload”) — probă PRIVATĂ (fără sudo; nimic instalat; macOS, OCLP, PSP, EFI, HAO neatinse; o singură parolă SSH).
# GG-ISS-028 (serviciul camerei cade la ieșirea unui worker): care imagine înregistrează destructorul TSD și când se descarcă.
#   pas 1 iMac:    compilez spionul TSD (dylib) și fixture-ul (GL / CoreImage / Metal) pentru MacBook
#   pas 2 MacBook: scanare statică a driverelor GL/compilator + 5 probe cu spion + daemonii apelurilor (GG-ISS-034);
#                  la final se șterge tot din MacBook (~/Developer/GG-CMIO-R14), inclusiv rapoartele fixture-ului
set -u
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
G="$HOME/Desktop/Golden"; F="$G/GG-FACETIME-R1"; R="$F/GG-CMIO-R14"
TARGET="${1:-<user>@<lan-ip>}"; S=$(date +%Y%m%d-%H%M%S); W="$R/work-$S"; OUT="$F/rapoarte/R15-$S.txt"; RP="$F/rapoarte/R15-$S"
mkdir -p "$F/rapoarte" "$W/pkg" "$RP"
SSHO=(-o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=40)
lim(){ perl -e 'alarm shift; exec @ARGV' "$@"; }
ts(){ while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done; }
{
echo "GG_FACETIME_R15 start $(date '+%F %T')"
CL=$(xcrun --find clang 2>/dev/null); SDK=$(xcrun --sdk macosx --show-sdk-path 2>/dev/null)
[ -x "$CL" ] && [ -d "$SDK" ] || { echo "STOP: clang/SDK lipsesc pe iMac"; exit 1; }
CF=(-arch x86_64 -isysroot "$SDK" -mmacosx-version-min=13.0 -O1 -Wall -Wno-deprecated-declarations)
echo "=== pas 1: compilare pe iMac"
"$CL" "${CF[@]}" -dynamiclib -install_name @executable_path/gg_tsd_spy.dylib "$R/source/gg_tsd_spy.c" -o "$W/pkg/gg_tsd_spy.dylib" 2>"$W/spy.log" \
  && { codesign --force --sign - --timestamp=none "$W/pkg/gg_tsd_spy.dylib" 2>/dev/null; echo "  spion OK"; } || { echo "  spion EȘUAT"; tail -8 "$W/spy.log"; exit 1; }
"$CL" "${CF[@]}" -fobjc-arc "$R/source/gg_cmio_probe.m" "$W/pkg/gg_tsd_spy.dylib" -framework Foundation -framework CoreImage -framework Metal -framework OpenGL -framework CoreGraphics -o "$W/pkg/gg_cmio_probe" 2>"$W/probe.log" \
  && { codesign --force --sign - --timestamp=none "$W/pkg/gg_cmio_probe" 2>/dev/null; echo "  fixture OK"; } || { echo "  fixture EȘUAT"; tail -12 "$W/probe.log"; exit 1; }
cp "$R/source/scan.pl" "$R/source/remote.sh" "$W/pkg/"
tar czf "$W/pkg.tgz" -C "$W/pkg" . || { echo "STOP: pachet"; exit 1; }
echo "=== pas 2: MacBook (o singură parolă; ~5 minute, apar mesaje de progres)"
RCMD='D="$HOME/Developer/GG-CMIO-R14"; rm -rf "$D"; mkdir -p "$D"; tar xzf - -C "$D" && /bin/bash "$D/remote.sh"'
lim 560 ssh "${SSHO[@]}" "$TARGET" "$RCMD" < "$W/pkg.tgz" | tar xzf - -C "$RP"
P="$RP/rap"
[ -d "$P" ] || { echo "STOP: nu au venit rapoarte"; exit 1; }
echo "=== A: scanare statică (ținte cu apel pthread_key_create)"
grep -E '^== |lea rip|ȚINTĂ' "$P/scan.txt" | sed 's/^/  /' | cut -c1-240
echo "=== C: spion — ce înregistrează și ce se descarcă"
for n in cgl ci cigl mtl cgl-own unload unload-own; do
  echo "  --- $n: $(tail -1 "$P/probe-$n.txt")"
  sed 's/^/      /' "$P/probe-$n.txt" | grep -v COD_IESIRE | head -14
  grep -E 'DANGLING' "$P/spy-$n.txt" | sed 's/^/      /' | head -10
  grep -E '^REMOVE' "$P/spy-$n.txt" | sed 's/^/      /' | cut -c1-200 | head -12
  grep -E '^KEY .*(GL|clh|LLVM|GeForce|IGIL|HD4000|Compiler|OpenGL)' "$P/spy-$n.txt" | sed 's/^/      /' | cut -c1-200 | head -10
done
echo "=== căderi ale fixture-ului: $(ls "$P/ips" 2>/dev/null | wc -l | tr -d ' ') rapoarte în $P/ips"
for f in "$P"/ips/*.ips; do [ -f "$f" ] && { echo "  $(basename "$f")"; grep -E '"signal"|KERN_INVALID|_pthread_tsd_cleanup' "$f" | head -3 | cut -c1-200 | sed 's/^/    /'; }; done
echo "=== B: daemonii apelurilor"
sed 's/^/  /' "$P/daemoni.txt" | cut -c1-230
echo "GG_FACETIME_R15 gata $(date '+%F %T')"
} 2>&1 | ts | tee "$OUT"
echo; echo "Raport: $OUT"

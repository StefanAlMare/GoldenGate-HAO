#!/bin/bash
# GG-WSG-R2-Proba — PRIVATĂ, NIMIC INSTALAT (fără sudo; /usr/lib/hao, WindowServer, macOS, OCLP, PSP, EFI neatinse).
# GG-ISS-025 / GG-ISSUE-45: camera (FaceTime, Photo Booth) doboară WindowServer în QuartzCore prepare_one_filter.
#   pas 1 iMac:    reconstruiesc ingress-ul instalat din sursa recuperată (Scheduler-HAO) → trebuie să dea 85bc6972 (proveniență)
#   pas 2 iMac:    construiesc ingress-ul r2 = aceeași sursă + source/ws_display_guard.c; verific dependențe, importuri, semnătură
#   pas 3 iMac:    compilez proba privată (garda r2 + fixture) pentru MacBook
#   pas 4 MacBook: o singură conexiune SSH (o parolă): rulez proba în proces propriu + jurnalul ei + aduc rapoartele
#                  de azi (WindowServer, cmio, Photo Booth) în rapoarte/PB-<timp>/
set -u
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
G="$HOME/Desktop/Golden"; F="$G/GG-FACETIME-R1"; R="$F/GG-WS-CA-DISPLAY-GUARD-R2"; SRC="$F/provenienta-ingress/Scheduler-HAO-src"
BASIS="$G/GoldenGate-E-Login-ABI-R4-20261203-032612-61126/private-candidate"
TARGET="${1:-gg-user@192.0.2.10}"; S=$(date +%Y%m%d-%H%M%S); W="$R/work-$S"; OUT="$R/rapoarte/Proba-WSG-R2-$S.txt"; PB="$F/rapoarte/PB-$S"
mkdir -p "$R/rapoarte" "$W" "$PB"
SSHO=(-o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=20)
lim(){ perl -e 'alarm shift; exec @ARGV' "$@"; }
ts(){ while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done; }
h(){ shasum -a 256 "$1" | cut -c1-16; }
{
echo "GG_WSG_R2 start $(date '+%F %T')"
CL=$(xcrun --find clang 2>/dev/null); SDK=$(xcrun --sdk macosx --show-sdk-path 2>/dev/null)
[ -x "$CL" ] && [ -d "$SDK" ] || { echo "STOP: clang/SDK lipsesc pe iMac"; exit 1; }
echo "  clang: $("$CL" --version | head -1)"
CF=(-arch x86_64 -isysroot "$SDK" -mmacosx-version-min=13.0)
LINK=("$BASIS/SkyLight.link-only.dylib" "$BASIS/libGGMetalABI.dylib" -Wl,-not_for_dyld_shared_cache -Wl,-needed_framework,Metal -Wl,-needed_framework,Foundation)
echo "=== pas 1: reconstrucție ingress instalat (așteptat 85bc6972)"
mkdir -p "$W/orig" && cp -R "$SRC/source" "$W/orig/"
( cd "$W/orig" && "$CL" "${CF[@]}" -O2 -Wall -Wextra -Werror -fvisibility=hidden -dynamiclib -install_name /usr/lib/hao/libGGMetalABIIngress.dylib \
   source/gate4.c source/cache_namespace.c source/trampoline.s "${LINK[@]}" -o libGGMetalABIIngress.dylib 2>build.log && \
   codesign --force --sign - --timestamp=none libGGMetalABIIngress.dylib 2>>build.log ) || { echo "  COMPILARE EȘUATĂ"; tail -6 "$W/orig/build.log"; }
if [ -f "$W/orig/libGGMetalABIIngress.dylib" ]; then
  O=$(h "$W/orig/libGGMetalABIIngress.dylib"); echo "  reconstruit $(wc -c < "$W/orig/libGGMetalABIIngress.dylib" | tr -d ' ') B sha256 $O (pachet: $(h "$SRC/libGGMetalABIIngress.dylib"))"
  [ "$O" = 85bc6972b95d08e7 ] && echo "  PROVENIENȚĂ: IDENTIC bit cu bit cu ingress-ul instalat" || {
    echo "  PROVENIENȚĂ: diferă binar (alt toolchain?) — compar structura:"
    diff <(otool -L "$SRC/libGGMetalABIIngress.dylib" | tail -n +2) <(otool -L "$W/orig/libGGMetalABIIngress.dylib" | tail -n +2) >/dev/null && echo "    dependențe identice" || echo "    dependențe DIFERITE"
    diff <(nm -gU "$SRC/libGGMetalABIIngress.dylib" | awk '{print $3}') <(nm -gU "$W/orig/libGGMetalABIIngress.dylib" | awk '{print $3}') >/dev/null && echo "    exporturi identice" || echo "    exporturi DIFERITE"
    diff <(nm -u "$SRC/libGGMetalABIIngress.dylib") <(nm -u "$W/orig/libGGMetalABIIngress.dylib") >/dev/null && echo "    importuri identice" || echo "    importuri DIFERITE"; }
fi
echo "=== pas 2: ingress r2 (sursa recuperată + ws_display_guard.c)"
mkdir -p "$W/r2" && cp -R "$SRC/source" "$W/r2/" && cp "$R/source/ws_display_guard.c" "$W/r2/source/"
echo "  ws_display_guard.c sha256 $(h "$R/source/ws_display_guard.c")"
( cd "$W/r2" && "$CL" "${CF[@]}" -O2 -Wall -Wextra -Werror -fvisibility=hidden -dynamiclib -install_name /usr/lib/hao/libGGMetalABIIngress.dylib \
   source/gate4.c source/cache_namespace.c source/ws_display_guard.c source/trampoline.s "${LINK[@]}" -o libGGMetalABIIngress.dylib 2>build.log && \
   codesign --force --sign - --timestamp=none libGGMetalABIIngress.dylib 2>>build.log && codesign --verify --strict libGGMetalABIIngress.dylib 2>>build.log ) \
   && echo "  COMPIL r2 OK $(wc -c < "$W/r2/libGGMetalABIIngress.dylib" | tr -d ' ') B sha256 $(h "$W/r2/libGGMetalABIIngress.dylib"), semnătură OK" \
   || { echo "  COMPIL r2 EȘUAT"; tail -8 "$W/r2/build.log"; }
if [ -f "$W/r2/libGGMetalABIIngress.dylib" ]; then
  diff <(otool -L "$SRC/libGGMetalABIIngress.dylib" | tail -n +2) <(otool -L "$W/r2/libGGMetalABIIngress.dylib" | tail -n +2) >/dev/null && echo "  dependențe: identice cu instalatul (nicio bibliotecă nouă)" || echo "  dependențe: DIFERITE"
  echo "  importuri noi față de instalat: $(comm -13 <(nm -u "$SRC/libGGMetalABIIngress.dylib" | sort) <(nm -u "$W/r2/libGGMetalABIIngress.dylib" | sort) | tr '\n' ' ')"
  nm -u "$W/r2/libGGMetalABIIngress.dylib" | grep -E 'dispatch|pthread_create' && echo "  ATENȚIE: import de thread" || echo "  fără dispatch/pthread_create (selecția planificatorului rămâne pe firul principal)"
fi
echo "=== pas 3: proba privată"
"$CL" "${CF[@]}" -O2 -Wall -DGG_WSG_FIXTURE -I"$SRC/source" "$R/source/ws_display_guard.c" "$R/tests/gg_wsg2_probe.c" -o "$W/gg_wsg2_probe" 2>"$W/probe.log" \
  && echo "  COMPIL proba OK" || { echo "  COMPIL proba EȘUAT"; tail -8 "$W/probe.log"; exit 1; }
echo "=== pas 4: MacBook (o singură parolă)"
lim 170 ssh "${SSHO[@]}" "$TARGET" '/bin/bash -c '"'"'
D=$HOME/Developer/GG-WSG-R2; mkdir -p $D/rap; cat > $D/gg_wsg2_probe; chmod 700 $D/gg_wsg2_probe; cd $D
S0=$(date "+%Y-%m-%d %H:%M:%S"); ./gg_wsg2_probe > rap/proba.txt 2>&1; echo "COD_IESIRE $?" >> rap/proba.txt; sleep 1
/usr/bin/log show --start "$S0" --style compact --predicate "eventMessage CONTAINS \"GG_WS_CA_DISPLAY_GUARD\"" 2>/dev/null | tail -6 | cut -c1-220 > rap/jurnal.txt
cd $HOME && { echo Developer/GG-WSG-R2/rap/proba.txt; echo Developer/GG-WSG-R2/rap/jurnal.txt;
  find /Library/Logs/DiagnosticReports Library/Logs/DiagnosticReports -maxdepth 2 -mtime -1 -size -8000k \( -name "WindowServer*" -o -iname "*cmio*" -o -iname "*Photo*Booth*" -o -iname "*ReportCrash*" \) 2>/dev/null; } | tar czf - -T - 2>/dev/null
'"'"'' < "$W/gg_wsg2_probe" 2>/dev/null | tar xzf - -C "$PB" 2>/dev/null
P="$PB/Developer/GG-WSG-R2/rap"
[ -f "$P/proba.txt" ] && sed 's/^/  /' "$P/proba.txt" || echo "  STOP: proba nu a întors rezultat"
[ -s "$P/jurnal.txt" ] && sed 's/^/  jurnal: /' "$P/jurnal.txt"
echo "  rapoarte copiate în $PB: $(find "$PB" -type f -name '*.ips' | wc -l | tr -d ' ')"
find "$PB" -type f -name '*.ips' | sed 's#.*/#    #' | head -20
echo "GG_WSG_R2 gata $(date '+%F %T')"
} 2>&1 | ts | tee "$OUT"
echo; echo "Raport: $OUT"

#!/bin/bash
# GG-S4-Privat r1 (10.12.2026) — construirea PRIVATĂ, doar pe iMac, a pieselor noi din S4. NIMIC INSTALAT, nimic pe MacBook,
# fără sudo, fără rețea. Cryptex, macOS, OCLP, PSP, EFI neatinse.
#   pas 1  adaptorul S4 (GG-ETAPA2/adapter-s4 = adapter-s3 + GG-LEGACY-METAL-AIR-AMPLIFICATION r1): aceleași steaguri ca S3;
#          verificări statice față de adaptorul S3 instalat (d76e4be4): exporturi, dependențe, __interpose, TLV/inițializatori,
#          marcajele noi
#   pas 2  libGGX86ObjCGap r1 (GG-ETAPA2/objcgap-r1: + CoreWiFi isConnectivityAssistEnabled, GG-ISS-062)
# Linia finală: GG_S4_PRIVAT=PASS|FAIL
set -u
G="$HOME/Desktop/Golden"; D="$G/GG-ETAPA2"; S=$(date +%Y%m%d-%H%M%S); OUT="$D/rapoarte/S4-Privat-$S"; mkdir -p "$OUT" "$D/build"
A3="$D/adapter-s3"; A4="$D/adapter-s4"; REF="$D/build/libGGMetalABI-S3.dylib"; NB="$D/build/libGGMetalABI-S4-candidat.dylib"
GAP="$D/objcgap-r1/gg_x86_objc_gap.c"; GB="$D/build/libGGX86ObjCGap-r1-candidat.dylib"
{
echo "GG_S4_PRIVAT r1 start $(date '+%F %T')"
n=0; ok(){ echo "  PASS $*"; }; ko(){ echo "  FAIL $*"; n=$((n+1)); }
pin(){ [ "$(shasum -a 256 "$1" 2>/dev/null | cut -c1-8)" = "$2" ] || { echo "STOP: $1 lipsește sau nu are sha256 $2…"; echo "GG_S4_PRIVAT=FAIL"; exit 1; }; }
pin "$REF" d76e4be4; pin "$A4/adapter.m" 411a914a; pin "$A4/compiler_guard.h" cef6f092; pin "$A4/air_amplification.h" 6f8f7015; pin "$GAP" 0ec27319
for f in "$A3"/*; do b=$(basename "$f"); case $b in adapter.m|compiler_guard.h) continue;; esac; cmp -s "$f" "$A4/$b" || ko "sursa $b diferă de S3"; done
[ "$(ls "$A4" | wc -l | tr -d ' ')" = $(( $(ls "$A3" | wc -l | tr -d ' ') + 1 )) ] || ko "alt număr de surse decât S3 + air_amplification.h"
da=$(diff "$A3/adapter.m" "$A4/adapter.m" | grep -c '^[<>]'); dc=$(diff "$A3/compiler_guard.h" "$A4/compiler_guard.h" | grep -c '^[<>]')
[ "$da" = 1 ] && [ "$dc" = 1 ] && ok "sursele = S3 + air_amplification.h, adapter.m +1 linie (include), compiler_guard.h +1 linie (gg_amp_install)" || ko "diferențe neașteptate față de S3 (adapter.m $da, compiler_guard.h $dc)"
cc=$(xcrun --find clang 2>/dev/null); sdk=/Applications/Xcode.app/Contents/Developer/Platforms/MacOSX.platform/Developer/SDKs/MacOSX26.5.sdk
[ -d "$sdk" ] || sdk=$(xcrun --sdk macosx --show-sdk-path 2>/dev/null); [ -x "$cc" ] && [ -d "$sdk" ] || { echo "STOP: lipsește clang/SDK"; echo "GG_S4_PRIVAT=FAIL"; exit 1; }
echo "  toolchain: $("$cc" --version | head -1); sdk $(basename "$sdk")"
echo "=== pas 1: adaptorul S4"
W="$OUT/src"; mkdir -p "$W"; cp "$A4/"* "$W/"
CF=(-arch x86_64 -isysroot "$sdk" -mmacosx-version-min=13.0 -O2 -Wall -Wextra -Werror)
( cd "$W" && "$cc" "${CF[@]}" -DGG_ARCHIVE_GATE_NONEMPTY=1 -dynamiclib -install_name /usr/lib/hao/libGGMetalABI.dylib adapter.m native_demand.c -lobjc -framework Metal -Wl,-not_for_dyld_shared_cache -o "$OUT/cand.dylib" ) 2>"$OUT/c1.log" \
  && codesign -f -s - "$OUT/cand.dylib" >/dev/null 2>&1 || { tail -15 "$OUT/c1.log"; echo "STOP: adaptorul S4 nu se compilează"; echo "GG_S4_PRIVAT=FAIL"; exit 1; }
cp "$OUT/cand.dylib" "$NB.nou" && mv -f "$NB.nou" "$NB"
NU=$(dwarfdump --uuid "$NB" | awk '{print $2; exit}')
echo "  CANDIDAT S4 sha $(shasum -a 256 "$NB" | cut -d' ' -f1) uuid $NU $(stat -f %z "$NB") B (S3: $(stat -f %z "$REF") B)"
cmp -s <(nm -gU "$REF" | awk '{print $3}' | sort) <(nm -gU "$NB" | awk '{print $3}' | sort) && ok "exporturi identice cu S3 ($(nm -gU "$NB" | wc -l | tr -d ' ')): reparația nu adaugă intrări în trie" || ko "exporturi: $(diff <(nm -gU "$REF" | awk '{print $3}' | sort) <(nm -gU "$NB" | awk '{print $3}' | sort) | tr '\n' ' ')"
[ "$(otool -L "$REF" | tail -n +2 | awk '{print $1}')" = "$(otool -L "$NB" | tail -n +2 | awk '{print $1}')" ] && ok "dependențe + install_name identice cu S3" || ko "dependențe diferite"
i0=$(otool -s __DATA __interpose "$REF" | tail -n +3 | wc -l | tr -d ' '); i1=$(otool -s __DATA __interpose "$NB" | tail -n +3 | wc -l | tr -d ' ')
[ "$i0" = "$i1" ] && ok "__interpose neschimbat ($i1 rânduri)" || ko "__interpose S3 $i0 / S4 $i1"
sect(){ otool -l "$1" | awk -v s="$2" '$1=="sectname" && $2==s {getline; getline; getline; print $2; exit}'; }
for s in __thread_vars __thread_data __thread_bss __mod_init_func __init_offsets; do a=$(sect "$REF" $s); b=$(sect "$NB" $s)
  [ "${a:-0}" = "${b:-0}" ] && ok "$s neschimbat (${b:-absent})" || ko "$s: S3 ${a:-absent} / S4 ${b:-absent}"; done
for m in 'GG_E_AIR_AMP ARMED r1' 'GG_E_AIR_AMP ENTRY' 'GG_E_AIR_AMP REWRITTEN' 'GG_AIR_AMP_DISABLE' 'MTLCompilerBuildRequestWithOptions' 'GG_E_COMPILER_GUARD ARMED r1c'; do
  strings -a "$NB" | grep -q -F "$m" && ok "marcaj: $m" || ko "marcaj lipsă: $m"; done
nm -gU "$NB" | grep -q 'gg_amp_' && ko "funcție gg_amp_* exportată" || ok "funcțiile gg_amp_* rămân ascunse"
echo "  importuri noi față de S3: $(comm -13 <(nm -u "$REF" | sort -u) <(nm -u "$NB" | sort -u) | tr '\n' ' ')"
echo "=== pas 2: libGGX86ObjCGap r1"
"$cc" -arch x86_64 -isysroot "$sdk" -mmacosx-version-min=13.0 -O2 -Wall -Werror -dynamiclib -install_name /usr/lib/hao/libGGX86ObjCGap.dylib \
  -framework CoreSpotlight -lobjc "$GAP" -o "$OUT/gap.dylib" 2>"$OUT/c2.log" && codesign -f -s - "$OUT/gap.dylib" >/dev/null 2>&1 \
  || { tail -10 "$OUT/c2.log"; ko "libGGX86ObjCGap r1 nu se compilează"; }
if [ -f "$OUT/gap.dylib" ]; then cp "$OUT/gap.dylib" "$GB.nou" && mv -f "$GB.nou" "$GB"
  echo "  CANDIDAT GAP r1 sha $(shasum -a 256 "$GB" | cut -d' ' -f1) uuid $(dwarfdump --uuid "$GB" | awk '{print $2; exit}') $(stat -f %z "$GB") B"
  for m in CWFNetworkProfile isConnectivityAssistEnabled CSSearchQueryContext compiledRankingFactsConfiguration 'B16@0:8'; do
    strings -a "$GB" | grep -q -x -F "$m" && ok "tabelă: $m" || ko "tabelă: lipsește $m"; done
  echo "  dependențe: $(otool -L "$GB" | tail -n +2 | awk '{print $1}' | tr '\n' ' ')"
fi
[ $n = 0 ] && v=PASS || v=FAIL
echo "GG_S4_PRIVAT=$v eșecuri=$n raport=$OUT"
} 2>&1 | tee "$OUT/raport.txt"

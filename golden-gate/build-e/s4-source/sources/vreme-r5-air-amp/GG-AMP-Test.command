#!/bin/bash
# GG-AMP-Test r3 (10.12.2026) — test PRIVAT pe iMac pentru GG-LEGACY-METAL-AIR-AMPLIFICATION r1 (GG-ISS-060, fundalul Vremii).
# NIMIC INSTALAT, nimic pe MacBook, fără sudo, fără rețea. Folosește copiile strânse de GG-VFX-Date (17:37):
#   LLVM 3802 al MacBook-ului (libLLVM.dylib, același cu cel din GeForceAIRPlugin) + default.metallib din VFX.framework.
# Pași: 1 compilare test (x86_64) · 2 compilarea cârligului complet (verificare, nu rulează) · 3 testul pe LLVM 3802:
#   module sintetice + toate cele 649 module AIR din VFX (19 cu air.amplification_id: particle_*_vert, custom_mesh_vert...).
# r2: r1 a căzut (semnal 11) fără ieșire: stdout prin pipe se pierdea. Acum ieșire nebufferizată + pasul curent și stiva la cădere.
# r3: r2 a arătat căderea în LLVM 3802 la copierea atributelor (API-ul de atribute diferă). Rescrierea nu mai creează funcție nouă și nu atinge
#   atributele: argumentele de amplificare primesc constanta, iar semnătura se scurtează în textul IR (atributele rămân exact).
# Linia finală: GG_AMP_TEST_VERDICT=PASS|FAIL
set -u
G="$HOME/Desktop/Golden"; R="$G/GG-VREME-R5"; S=$(date +%Y%m%d-%H%M%S); OUT="$R/rapoarte/AMP-Test-$S"
mkdir -p "$OUT" "$R/build"; LOG="$OUT/raport.txt"
B="$G/GG-VREME-R4/rapoarte/VFX-Date-20261210-173700/bin"
LLVM="$B/System/Library/PrivateFrameworks/GPUCompiler.framework/Versions/3802/Libraries/libLLVM.dylib"
LIB="$B/System/Library/PrivateFrameworks/VFX.framework/Versions/A/Resources/default.metallib"
A3="$G/GG-ETAPA2/adapter-s3"
{
echo "GG_AMP_TEST r3 start $(date '+%F %T') pe $(sw_vers -productVersion 2>/dev/null) $(uname -m)"
pin(){ [ "$(shasum -a 256 "$1" 2>/dev/null | cut -c1-8)" = "$2" ] || { echo "STOP: $1 lipsește sau nu are sha256 $2…"; echo "GG_AMP_TEST_VERDICT=FAIL"; exit 1; }; }
pin "$R/src/air_amplification.h" 6f8f7015; pin "$R/src/gg_amp_test.c" 286531ee; pin "$A3/diag.h" 508f1f46
pin "$LLVM" 9f986da0; pin "$LIB" a4ec41a8
echo "  PASS intrările (surse r1, diag.h S3, copiile LLVM 3802 și VFX default.metallib)"
cc=$(xcrun --find clang 2>/dev/null); sdk=/Applications/Xcode.app/Contents/Developer/Platforms/MacOSX.platform/Developer/SDKs/MacOSX26.5.sdk
[ -d "$sdk" ] || sdk=$(xcrun --sdk macosx --show-sdk-path 2>/dev/null); [ -x "$cc" ] && [ -d "$sdk" ] || { echo "STOP: lipsește clang/SDK"; echo "GG_AMP_TEST_VERDICT=FAIL"; exit 1; }
echo "  toolchain: $("$cc" --version | head -1); sdk $(basename "$sdk")"
CF=(-arch x86_64 -isysroot "$sdk" -mmacosx-version-min=13.0 -O2 -Wall -Wextra -Werror -I "$R/src" -I "$A3")
echo "=== pas 1: testul (GG_AIR_AMP_NO_HOOK)"
"$cc" "${CF[@]}" "$R/src/gg_amp_test.c" -o "$R/build/gg_amp_test" 2>"$OUT/c1.log" && codesign -f -s - "$R/build/gg_amp_test" >/dev/null 2>&1 \
  && echo "  PASS compilat fără avertismente (-Wall -Wextra -Werror)" || { tail -15 "$OUT/c1.log"; echo "STOP: testul nu se compilează"; echo "GG_AMP_TEST_VERDICT=FAIL"; exit 1; }
echo "=== pas 2: cârligul complet (GOT dlsym, ambalajele, instalarea) se compilează și se leagă ca în adaptor"
printf '#include "air_amplification.h"\nint main(void){ gg_amp_install(); return 0; }\n' > "$OUT/hook.c"
"$cc" "${CF[@]}" "$OUT/hook.c" -o "$OUT/hook-link-check" 2>"$OUT/c2.log" && h=PASS || h=FAIL
[ $h = PASS ] && echo "  PASS cârligul se compilează și se leagă (nu se rulează)" || { tail -15 "$OUT/c2.log"; echo "  FAIL cârligul nu se compilează"; }
echo "=== pas 3: testul pe LLVM 3802 al MacBook-ului"
GG_DIAG_STDERR=1 "$R/build/gg_amp_test" "$LLVM" "$OUT" "$LIB" 2>&1; rc=$?
echo "  cod ieșire $rc"
[ $rc = 0 ] && [ $h = PASS ] && v=PASS || v=FAIL
echo "  fișiere: $(ls "$OUT" | tr '\n' ' ')"
echo "GG_AMP_TEST_VERDICT=$v raport=$OUT"
} 2>&1 | tee "$LOG"

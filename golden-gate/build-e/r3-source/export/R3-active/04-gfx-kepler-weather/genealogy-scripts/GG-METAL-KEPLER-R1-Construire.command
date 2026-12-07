#!/bin/bash
# GG-METAL-KEPLER-R1 (K1c) — CONSTRUIRE + VERIFICARE OFFLINE pe iMac (doar citire față de discul Golden).
# Construiește candidatul (identitatea g2 + activarea Kepler la aceeași frontieră grafică, biblioteca HAO
# libGGKeplerFramebuffer.dylib) și sondele pentru MacBook. NU scrie pe discul Golden, NU cere parolă, NU folosește SSH.
# Citește doar: sursele din GG-METAL-KEPLER-R1-Candidat și, dacă volumul GoldenGate-E-R6 este montat, hash-urile din /usr/lib/hao.
set -u
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
G="$HOME/Desktop/Golden"; C="$G/GG-METAL-KEPLER-R1-Candidat"
OUT="$G/GG-METAL-KEPLER-R1-Rapoarte"; mkdir -p "$OUT"
stamp=$(/bin/date '+%Y%m%d-%H%M%S'); report="$OUT/Construire-$stamp.txt"
log() { echo "$*" | /usr/bin/tee -a "$report"; }
stop() { log "OPRIT: $*"; log "Raport: $report"; exit 3; }
sha() { /usr/bin/shasum -a 256 "$1" | /usr/bin/awk '{print $1}'; }
log "=== GG-METAL-KEPLER-R1 — construire și verificare offline $(/bin/date '+%F %T %z') ==="
[[ -d $C ]] || stop "lipsește $C"

log ''; log '=== 1. INTEGRITATEA SURSELOR (MANIFEST.sha256) ==='
( cd "$C" && /usr/bin/shasum -a 256 -c MANIFEST.sha256 ) > "$OUT/.m.$$" 2>&1; mrc=$?
/usr/bin/grep -v ': OK$' "$OUT/.m.$$" | /usr/bin/tee -a "$report"; /bin/rm -f "$OUT/.m.$$"
[[ $mrc == 0 ]] || stop 'sursele nu corespund manifestului.'
log "toate fișierele corespund ($(/usr/bin/wc -l < "$C/MANIFEST.sha256" | /usr/bin/tr -d ' '))"
want() { [[ $(sha "$C/$1") == "$2" ]] && log "OK  $1 = ${2:0:16}… ($3)" || stop "$1 nu este $3"; }
want kepler/Encoder.m b28f1da09b911dcd7a4b173c825e1281510dd98f947420221cc45a5d94c987c9 'encoderul validat pe E la 04.12, byte cu byte'
want payload/libmetal-framebuffer.dylib 50d01dadc4be156fc109619c913acb5031f0d39a5e42cb4b90a488e0ddf34c7b 'lowererul D folosit în A/B de pe E'
want payload/Probe.metallib f707fade288f198baf3bd5b50438fa584aae9d7cd7ffae0d86112ade0c31a6fa 'biblioteca oracolului numeric R12'
want baseline/src/native_bundle_identity.gg.c ebefc1c82fa272029f8733134a82b7c720912bcf73c652b6b8d3d3c89dac3a70 'sursa g2 instalată'
log 'Diferența identității față de g2 (3 locuri: include, condiția de ieșire, apelul gg_kepler_admit):'
/usr/bin/diff -u "$C/baseline/src/native_bundle_identity.gg.c" "$C/source/native_bundle_identity.gg.c" | /usr/bin/grep -E '^[+-][^+-]' | /usr/bin/tee -a "$report"
for f in archive_guard.h archive_policy.h signature.h gg_archive_activation.h gg_cache_provider.h oslog.c process_identity.c; do
  /usr/bin/cmp -s "$C/baseline/src/$f" "$C/source/$f" && log "identic cu g2: $f" || stop "$f diferă de g2"
done

log ''; log '=== 2. TOOLCHAIN ==='
cc=$(/usr/bin/xcrun --find clang 2>/dev/null); swc=$(/usr/bin/xcrun --find swiftc 2>/dev/null)
sdk=/Applications/Xcode.app/Contents/Developer/Platforms/MacOSX.platform/Developer/SDKs/MacOSX26.5.sdk
[[ -d $sdk ]] || sdk=$(/usr/bin/xcrun --sdk macosx --show-sdk-path 2>/dev/null)
[[ -x $cc && -x $swc && -d $sdk ]] || stop 'lipsește clang/swiftc/SDK (xcrun).'
log "clang: $("$cc" --version | /usr/bin/head -1); swiftc: $("$swc" --version 2>&1 | /usr/bin/head -1); sdk=$(/usr/bin/basename "$sdk")"
work=$(/usr/bin/mktemp -d /private/tmp/gg-k1c.XXXXXX); B="$C/build"; /bin/rm -rf "$B"; mkdir -p "$B/base" "$B/k1" "$B/sonde"

log ''; log '=== 3. IDENTITATE: g2 (reproducere) și K1 (aceleași flaguri ca R3) ==='
IDCF=(-arch x86_64 -isysroot "$sdk" -march=x86-64-v2 -O2 -Wall -Wextra -Wno-unused-parameter -Wno-missing-field-initializers -mmacosx-version-min=27.0.0)
build_ident() { # nume dir_surse dir_include
  local n=$1 s=$2 i=$3 o="$work/$1"; mkdir -p "$o"
  for f in process_identity oslog native_bundle_identity.gg; do
    "$cc" "${IDCF[@]}" -I "$i" -c "$s/$f.c" -o "$o/$f.o" 2>"$o/$f.log" || { /usr/bin/tail -25 "$o/$f.log" | /usr/bin/tee -a "$report"; stop "compilarea $f ($n) a eșuat."; }
  done
  "$cc" "${IDCF[@]}" -dynamiclib -install_name @rpath/libhao_identity.dylib -Wl,-not_for_dyld_shared_cache \
     "$o/process_identity.o" "$o/oslog.o" "$o/native_bundle_identity.gg.o" -lobjc -o "$B/$n/libhao_identity.dylib" 2>"$o/link.log" || { /usr/bin/tail -25 "$o/link.log" | /usr/bin/tee -a "$report"; stop "legarea ($n) a eșuat."; }
  /usr/bin/codesign --force --sign - "$B/$n/libhao_identity.dylib" >/dev/null 2>&1
  /usr/bin/codesign --verify --strict "$B/$n/libhao_identity.dylib" >/dev/null 2>&1 || stop "codesign ($n)"
  log "$n: libhao_identity sha256=$(sha "$B/$n/libhao_identity.dylib") octeți=$(/usr/bin/stat -f %z "$B/$n/libhao_identity.dylib") avertismente=$(/bin/cat "$o"/*.log | /usr/bin/grep -c 'warning:')"
}
build_ident base "$C/baseline/src" "$C/baseline/include"
build_ident k1 "$C/source" "$C/include"
G2=b406e298469acc0801dcf04799bd16331cdd2ae94c0f20467710a280f13eb1c6
[[ $(sha "$B/base/libhao_identity.dylib") == "$G2" ]] && log 'REPRODUCERE g2 (b406e298…): DA' || log 'REPRODUCERE g2: NU (se compară mai jos simbolurile/dependențele; nu se presupune)'
nmx=$(/usr/bin/xcrun --find nm)
for v in base k1; do
  "$nmx" -gU "$B/$v/libhao_identity.dylib" | /usr/bin/awk '{print $3}' | /usr/bin/sort > "$work/exp.$v"
  /usr/bin/otool -L "$B/$v/libhao_identity.dylib" | /usr/bin/tail -n +2 | /usr/bin/awk '{print $1}' > "$work/dep.$v"
  "$nmx" -u "$B/$v/libhao_identity.dylib" | /usr/bin/awk '{print $1}' | /usr/bin/sort > "$work/und.$v"
done
/usr/bin/diff -q "$work/exp.base" "$work/exp.k1" >/dev/null && log "K1: exporturi IDENTICE cu g2 ($(/usr/bin/wc -l < "$work/exp.base" | /usr/bin/tr -d ' '))" || { log 'K1: exporturi DIFERITE:'; /usr/bin/diff "$work/exp.base" "$work/exp.k1" | /usr/bin/tee -a "$report"; }
/usr/bin/diff -q "$work/dep.base" "$work/dep.k1" >/dev/null && log "K1: dependențe IDENTICE cu g2: $(/usr/bin/tr '\n' ' ' < "$work/dep.k1")" || stop 'K1 are alte dependențe decât g2.'
log "K1: simboluri externe NOI: $(/usr/bin/comm -13 "$work/und.base" "$work/und.k1" | /usr/bin/tr '\n' ' ')"
log "K1: simboluri externe DISPĂRUTE: $(/usr/bin/comm -23 "$work/und.base" "$work/und.k1" | /usr/bin/tr '\n' ' ')"
log "K1: marcaje: $(/usr/bin/strings -a "$B/k1/libhao_identity.dylib" | /usr/bin/grep -E 'GG_E_KEPLER|GG_E_R2_ARCHIVE ADMISSION|libGGKeplerFramebuffer' | /usr/bin/sort -u | /usr/bin/tr '\n' '|')"

log ''; log '=== 4. BIBLIOTECA HAO libGGKeplerFramebuffer.dylib (Encoder.m verbatim + KeplerHAO.m) ==='
KF=(-arch x86_64 -isysroot "$sdk" -mmacosx-version-min=15.0 -O2 -fobjc-arc -fblocks -Wno-deprecated-declarations)
"$cc" "${KF[@]}" -include "$C/kepler/kepler_log.h" -DFBState=GGK1FBState -DFBFramebufferFunction=GGFramebufferFunction -DFBFramebufferVertexFunction=GGFramebufferVertexFunction \
   -I "$C/kepler" -c "$C/kepler/Encoder.m" -o "$work/encoder.o" 2>"$work/enc.log" || { /usr/bin/tail -25 "$work/enc.log" | /usr/bin/tee -a "$report"; stop 'Encoder.m nu compilează.'; }
"$cc" "${KF[@]}" -c "$C/kepler/KeplerHAO.m" -o "$work/kephao.o" 2>"$work/kh.log" || { /usr/bin/tail -25 "$work/kh.log" | /usr/bin/tee -a "$report"; stop 'KeplerHAO.m nu compilează.'; }
"$cc" "${KF[@]}" -dynamiclib -install_name /usr/lib/hao/libGGKeplerFramebuffer.dylib "$work/encoder.o" "$work/kephao.o" \
   -framework Foundation -framework Metal -lobjc -o "$B/k1/libGGKeplerFramebuffer.dylib" 2>"$work/kl.log" || { /usr/bin/tail -25 "$work/kl.log" | /usr/bin/tee -a "$report"; stop 'legarea bibliotecii Kepler a eșuat.'; }
/usr/bin/codesign --force --sign - "$B/k1/libGGKeplerFramebuffer.dylib" >/dev/null 2>&1 && /usr/bin/codesign --verify --strict "$B/k1/libGGKeplerFramebuffer.dylib" >/dev/null 2>&1 || stop 'codesign Kepler'
/bin/cp "$C/payload/libmetal-framebuffer.dylib" "$B/k1/libmetal-framebuffer.dylib"
log "libGGKeplerFramebuffer sha256=$(sha "$B/k1/libGGKeplerFramebuffer.dylib") octeți=$(/usr/bin/stat -f %z "$B/k1/libGGKeplerFramebuffer.dylib") avertismente=$(/bin/cat "$work"/enc.log "$work"/kh.log | /usr/bin/grep -c 'warning:')"
log "exporturi: $("$nmx" -gU "$B/k1/libGGKeplerFramebuffer.dylib" | /usr/bin/awk '{print $3}' | /usr/bin/grep -E 'gg_hao_|gg_kepler_fprintf|GGFramebuffer' | /usr/bin/tr '\n' ' ')"
log "dependențe: $(/usr/bin/otool -L "$B/k1/libGGKeplerFramebuffer.dylib" | /usr/bin/tail -n +2 | /usr/bin/awk '{print $1}' | /usr/bin/tr '\n' ' ')"
"$nmx" -u "$B/k1/libGGKeplerFramebuffer.dylib" | /usr/bin/grep -qE '_FBFramebuffer(Vertex)?Function$' && stop 'Encoderul trimite încă direct la FBFramebuffer* (redenumirea nu s-a aplicat).' || log 'Encoderul apelează doar GGFramebuffer* (rezolvat din lowererul verificat): DA'
log "constructori statici în Kepler: $(/usr/bin/otool -l "$B/k1/libGGKeplerFramebuffer.dylib" | /usr/bin/grep -c 'sectname __mod_init_func\|sectname __init_offsets') (așteptat 0)"
log "lowerer copiat: sha256=$(sha "$B/k1/libmetal-framebuffer.dylib")"
log '--- coliziunea FBState și Intel (verificare punctuală cerută) ---'
kcls=$("$nmx" -gU "$B/k1/libGGKeplerFramebuffer.dylib" | /usr/bin/awk '{print $3}' | /usr/bin/grep '_OBJC_CLASS_\$_' | /usr/bin/tr '\n' ' ')
lcls=$("$nmx" -gU "$B/k1/libmetal-framebuffer.dylib" | /usr/bin/awk '{print $3}' | /usr/bin/grep '_OBJC_CLASS_\$_' | /usr/bin/tr '\n' ' ')
log "clase ObjC în Kepler: $kcls; în lowerer: $lcls"
for c in $kcls; do [[ " $lcls " == *" $c "* ]] && stop "clasa $c există în ambele biblioteci (coliziune)."; done
kall=$("$nmx" -U "$B/k1/libGGKeplerFramebuffer.dylib" | /usr/bin/awk '{print $3}')
printf '%s\n' "$kall" | /usr/bin/grep -qx '_OBJC_CLASS_\$_GGK1FBState' || stop 'clasa GGK1FBState lipsește din Kepler (redenumirea nu s-a aplicat).'
printf '%s\n' "$kall" | /usr/bin/grep -qx '_OBJC_CLASS_\$_FBState' && stop 'Kepler definește încă FBState (coliziune cu lowererul).'
log 'coliziune de nume de clasă între Kepler și lowerer: NU (FBState din Encoder.m redenumit la compilare GGK1FBState; sursa rămâne byte cu byte)'
nint=$(/usr/bin/strings -a "$B/k1/libmetal-framebuffer.dylib" | /usr/bin/grep -c '^MTLIGAccelDevice$')
log "lowererul D numește clasa Intel MTLIGAccelDevice de $nint ori (inițializatorul lui o agață la încărcare doar dacă există deja; dacă NSClassFromString dă nil, sare — verificat în dezasamblare)"
/usr/bin/strings -a "$B/k1/libGGKeplerFramebuffer.dylib" | /usr/bin/grep -q 'intel_preloaded=' && log 'K1c: Kepler încarcă întâi driverul Intel HD 4000 (dacă nu e deja) și lasă cârligele Intel ale lowererului D (fără restaurarea K1b): DA' || stop 'lipsește preîncărcarea Intel K1c în KeplerHAO.m.'
/usr/bin/strings -a "$B/k1/libGGKeplerFramebuffer.dylib" | /usr/bin/grep -q 'intel_restored=' && stop 'Kepler conține încă restaurarea K1b.'


log ''; log '=== 5. SONDE PENTRU MACBOOK (nu se instalează) ==='
"$cc" -arch x86_64 -isysroot "$sdk" -mmacosx-version-min=13.0 -O1 -Wall "$C/tests/gg_k1_probe.c" -o "$B/sonde/gg_k1_probe" 2>"$work/p.log" || { /usr/bin/tail -20 "$work/p.log" | /usr/bin/tee -a "$report"; stop 'sonda nu compilează.'; }
/usr/bin/otool -L "$B/sonde/gg_k1_probe" | /usr/bin/tail -n +2 | /usr/bin/grep -qE '/(Metal|Foundation|AppKit)\.framework/' && stop 'sonda leagă Metal/Foundation la pornire (testul ar fi fals).' || log "sonda: dependențe la pornire: $(/usr/bin/otool -L "$B/sonde/gg_k1_probe" | /usr/bin/tail -n +2 | /usr/bin/awk '{print $1}' | /usr/bin/tr '\n' ' ')(fără Metal/Foundation/AppKit: DA)"
"$cc" -arch x86_64 -isysroot "$sdk" -mmacosx-version-min=15.0 -O1 -fobjc-arc -c "$C/tests/K1Oracle.m" -o "$work/oracle.o" 2>"$work/o.log" || { /usr/bin/tail -20 "$work/o.log" | /usr/bin/tee -a "$report"; stop 'oracolul nu compilează.'; }
"$swc" -sdk "$sdk" -target x86_64-apple-macos15.0 -O -parse-as-library -emit-library -module-name GGK1Catalog -module-cache-path "$work/mc" \
   -import-objc-header "$C/tests/K1Oracle.h" "$C/tests/K1Catalog.swift" "$work/oracle.o" \
   -framework Foundation -framework Metal -framework AppKit -framework SwiftUI -o "$B/sonde/libGGK1Catalog.dylib" 2>"$work/s.log" || { /usr/bin/tail -30 "$work/s.log" | /usr/bin/tee -a "$report"; stop 'catalogul Swift nu compilează.'; }
/bin/cp "$C/payload/Probe.metallib" "$B/sonde/"
for f in "$B/sonde/gg_k1_probe" "$B/sonde/libGGK1Catalog.dylib"; do /usr/bin/codesign --force --sign - "$f" >/dev/null 2>&1; done
log "gg_k1_probe sha256=$(sha "$B/sonde/gg_k1_probe" | /usr/bin/cut -c1-16)… ; libGGK1Catalog sha256=$(sha "$B/sonde/libGGK1Catalog.dylib" | /usr/bin/cut -c1-16)…"

log ''; log '=== 6. DISCUL GOLDEN (doar citire, dacă e montat) ==='
V=/Volumes/GoldenGate-E-R6
if [[ -d $V/usr/lib/hao ]]; then
  log "montat: $(/sbin/mount | /usr/bin/grep " on $V " | /usr/bin/sed 's/^/  /')"
  [[ -f $V/usr/lib/hao/libhao_identity.dylib ]] && { h=$(sha "$V/usr/lib/hao/libhao_identity.dylib"); log "identitatea pe disc: $h $([[ $h == "$G2" ]] && echo '= g2' || echo '≠ g2')"; }
  for f in libGGKeplerFramebuffer.dylib libmetal-framebuffer.dylib; do [[ -e $V/usr/lib/hao/$f ]] && log "ATENȚIE: există deja $V/usr/lib/hao/$f" || log "absent pe disc (așteptat): /usr/lib/hao/$f"; done
  log "/usr/lib/libmetal-framebuffer.dylib pe disc: $([[ -e $V/usr/lib/libmetal-framebuffer.dylib ]] && echo "există sha=$(sha "$V/usr/lib/libmetal-framebuffer.dylib" | /usr/bin/cut -c1-16)…" || echo absent)"
else
  log "volumul $V nu este montat; partea 6 sărită (nu se montează nimic)."
fi
/bin/rm -rf "$work"
log ''; log "GG_K1_BUILD_PASS — candidat construit în $B (NEINSTALAT)."
log 'Validarea pe GPU (GT 650M + HD 4000) cere MacBook-ul: comanda de probă izolată urmează; nu s-a scris nimic pe discul Golden.'
log "Raport: $report"

#!/bin/bash
# GG-C2N-02-HAO-NVIDIA R2 · CORE2 · doar pe iMac, FĂRĂ sudo · rulează: bash <acest fișier>
# Etapa B (partea 1): straturile grafice HAO de pe volumul System, doar NVIDIA, minimul pentru login (decizia proprietar 18:24,
# mandatul GG-C2N-R3). Nu atinge P5Q, imaginile, EFI sau sistemul iMac; scrie doar în GG-CORE2/C2N/B/out/<ora>.
#   1. lowerer:  reface întâi exact 50d01dad din sursa exactă (poartă), apoi varianta N = frontend + lower, fără encoder.m
#                (constructorul care căuta MTLIGAccelDevice). Poartă: frontend.o identic între sursa exactă și N.
#   2. Kepler:   reface întâi baza K1f-bc (d971300d, cod __TEXT identic cu E0 57b07924; poartă), apoi K1n = Encoder.m
#                neschimbat + KeplerHAO-n.m (fără preîncărcarea driverului grafic integrat, fără Vremea, TexGuard, BUFCOH).
#   3. ingress:  reface întâi R4 c79544cf și CORE2 2eb6fbb8 (poartă), apoi N = gate4.c neschimbat + native_scheduler.c
#                (doar planificatorul clasic, PATCH-006) + trampoline.s, fără gărzile de cameră/BUFCOH și fără tabela per GPU.
# Verificări pe fiecare ieșire N: zero șiruri Intel grafic, exporturile cerute, dependențele, ISA Penryn (fără AVX/SSE4.2/BMI).
set -u
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
[[ $EUID != 0 ]] || { echo 'rulează FĂRĂ sudo'; exit 1; }
G="$HOME/Desktop/Golden"; N="$G/GG-CORE2/C2N"; B="$N/B"; SRC="$B/src"
X="$G/GG-CORE2/sources/GoldenGate-HAO/golden-gate/build-e"
K1C="$X/r3-source/export/R3-active/04-gfx-kepler-weather/K1c-kepler-src"
K1E="$X/r3-source/export/R3-active/04-gfx-kepler-weather/K1e-active-src"
K1F="$X/r4-source/source/graphics/K1f-bc"; K1T="$X/r4-source/source/graphics/K1f-tg"
WS="$G/GG-CORE2/C2-06/E0/ws-scheduler"; E0H="$G/GG-CORE2/C2-06/E0/payload/usr/lib/hao"
TS=$(date +%Y%m%d-%H%M%S); OUT="$B/out/$TS"; mkdir -p "$OUT" || exit 1; LOG="$OUT/log.txt"
L=$(mktemp -d /private/tmp/gg-c2n02.XXXXXX); trap 'rm -rf "${L:?}"' EXIT
log(){ echo "[$(date +%H:%M:%S)] $*" | tee -a "$LOG"; }
die(){ log "OPRIT: $*"; log 'GG_C2N_02=FAIL'; exit 1; }
sha(){ shasum -a 256 "$1" | cut -d' ' -f1; }
cb(){ echo "+ $*" >> "$L/cc.log"; "$@" >> "$L/cc.log" 2>&1 || { tail -25 "$L/cc.log" | tee -a "$LOG"; return 1; }; }

log "=== GG-C2N-02-HAO-NVIDIA R2 · CORE2 · $(sw_vers -productVersion) $(sw_vers -buildVersion) · ieșire: $OUT ==="
cc=$(xcrun --find clang); cxx=$(xcrun --find clang++)
SDK=/Applications/Xcode.app/Contents/Developer/Platforms/MacOSX.platform/Developer/SDKs/MacOSX26.5.sdk
[[ -d $SDK ]] || SDK=$(xcrun --sdk macosx --show-sdk-path); SDKI=$(xcrun --sdk macosx --show-sdk-path)
log "clang: $("$cc" --version | head -1) · ld: $(xcrun ld -v 2>&1 | head -1) · SDK fix: $SDK · SDK implicit: $SDKI"

# ---- sursele fixate (SHA-256): o sursă schimbată oprește tot
while read -r h f; do [[ -f $f && $(sha "$f") == "$h" ]] || die "sursa diferă sau lipsește: $f"; done <<EOF
91167468b1d504dad981c69d43d5e6b992628dfdac612a67335b48e06a6a9d6e $SRC/lowerer-ref/frontend.mm
3c16f895e158e75f4aa1e8b2547214b13094c5e853556479def5cb3219a5553f $SRC/lowerer-ref/frontend.h
181c6aef505ba0412b7de3d2f539945535563999b834739556855ce17dbfc252 $SRC/lowerer-ref/lower.cpp
52780b84914faf9cb57692eef88b67f7d511f958f3f46447459c93ba818b6afb $SRC/lowerer-ref/lower.h
a019bddaad6fdec94f6de6993efb4fec6ae0c237a4be08348b848ae4ccab5917 $SRC/lowerer-ref/encoder.m
ab2ea8f6949f1dc70c2a090707c48aeb3199a3c2ab55165dfc935ef392060cd7 $SRC/lowerer-ref/exports.txt
64114c28dfdf4adaf1071451d64143b442c751f3eeae71b30c81f3fbd9cadacd $SRC/lowerer-n/exports.txt
3c16f895e158e75f4aa1e8b2547214b13094c5e853556479def5cb3219a5553f $SRC/lowerer-n/frontend.h
e3a7306638a7e6e827765a88ee80652530db049c2876c132139e6ebe6f7f6af0 $SRC/lowerer-n/frontend.mm
181c6aef505ba0412b7de3d2f539945535563999b834739556855ce17dbfc252 $SRC/lowerer-n/lower.cpp
52780b84914faf9cb57692eef88b67f7d511f958f3f46447459c93ba818b6afb $SRC/lowerer-n/lower.h
b28f1da09b911dcd7a4b173c825e1281510dd98f947420221cc45a5d94c987c9 $K1C/Encoder.m
7275a0b5385f2db3fb350565e3f38fe89e0bea6db1957e9175bdebc9d2ab5f08 $K1C/kepler_log.h
3c16f895e158e75f4aa1e8b2547214b13094c5e853556479def5cb3219a5553f $K1C/frontend.h
a51040008a806b69df52b7187d218a835f7f674e135f2424553733865c74f251 $K1E/WeatherRamp.m
d9f2ae0ff16378d1b9d1e41d1ccffd1e8a65bab866c015e4a9a3df24776a3ab2 $K1E/WeatherASTC.m
05e9af793b58f478af0536e8783db72bf46f4954518a45a398c42dc6f8714ef0 $K1E/gg_at.h
a06d0514eec9bb16f56b5bf265fd039069a7ca0fc28b4ccf5d5453d4cba26fec $K1F/KeplerHAO.m
f70297905b240e020d93de2f3bea592ce3fa267c1d1458f63bb53859bfe202fd $K1F/BufCoherence.m
b779349edcbc72493a165c551ec27a37cdeca014b15216a2bd8af5e7bb7e6723 $K1F/bc_k1f.h
bca114e42b4d3c59c28c61ee2e472b92fa421c143e9e7a89d3c113d24d41c24d $K1T/TexGuard.m
1c88f4c73b933432133367d5b3fab7988c8690b2321d25a87fe0ce3b80ebec03 $SRC/kepler-n/KeplerHAO-n.m
57b07924b3696b8d7afbf7ed1548223a0bfb3cc70c9067e4bbb1fef7c343ad18 $E0H/libGGKeplerFramebuffer.dylib
ddd46be18c0d3cdc9003082acc2ec9066318f780bcd83011d2da29e1ee60e51b $WS/ref/source/bc_ingress.h
d371f8a7b85d7da8104cbba8acd7b00c73a802018897f2476a745cd29fb05f1f $WS/ref/source/cache_namespace.c
c531c3b362d28427795d30fa1a785702c9fbc58d18baec250627e9fae4027805 $WS/ref/source/diag.h
a4ab19ee6f709959738f5c9be2c9fd46fc26e8e48750357a7b462bf65d9ea104 $WS/ref/source/gate4.c
7ec6c56d1c1b3a8dc331373d301ec792a2a85e6b0b5270b2a549fef53c9ae04d $WS/ref/source/gg_ws_profile.h
ce2daf8c597a63c30434b33eb2aaf29af7759f2098ec04a9a382464d1ee8f9a8 $WS/ref/source/retry.h
7b3be147cb0cf36e271f06845ea4661003d14a61c940a7c858933420b52fd1fd $WS/ref/source/scheduler.h
72b3cc863961b4da707b9f94dee59a54af886ddd8b3b69157ff255246cb929bb $WS/ref/source/trampoline.s
c3db2bb422b07526ac64ed1545407c03cacab5af4be5ae11d69a145c232af86e $WS/ref/source/ws_bufcoh.c
ee7715ee346936af42d210d34807908b31c0d3dc5d1757fb346013660f6927cf $WS/ref/source/ws_display_guard.c
f70297905b240e020d93de2f3bea592ce3fa267c1d1458f63bb53859bfe202fd $WS/ref/BufCoherence.m
1a435fecaa0b152999d3519dc50fe0ebff8d27cd7253dea17d5f28431b8f2042 $WS/c2/source/cache_namespace.c
a4ab19ee6f709959738f5c9be2c9fd46fc26e8e48750357a7b462bf65d9ea104 $WS/c2/source/gate4.c
f70297905b240e020d93de2f3bea592ce3fa267c1d1458f63bb53859bfe202fd $WS/c2/BufCoherence.m
c0e5411d05089f83ea3c3d4698f5707488069c1947c3b75856449b88eb075666 $SRC/ingress-n/native_scheduler.c
a4ab19ee6f709959738f5c9be2c9fd46fc26e8e48750357a7b462bf65d9ea104 $SRC/ingress-n/gate4.c
72b3cc863961b4da707b9f94dee59a54af886ddd8b3b69157ff255246cb929bb $SRC/ingress-n/trampoline.s
c531c3b362d28427795d30fa1a785702c9fbc58d18baec250627e9fae4027805 $SRC/ingress-n/diag.h
7ec6c56d1c1b3a8dc331373d301ec792a2a85e6b0b5270b2a549fef53c9ae04d $SRC/ingress-n/gg_ws_profile.h
ce2daf8c597a63c30434b33eb2aaf29af7759f2098ec04a9a382464d1ee8f9a8 $SRC/ingress-n/retry.h
7b3be147cb0cf36e271f06845ea4661003d14a61c940a7c858933420b52fd1fd $SRC/ingress-n/scheduler.h
4bfe5f0b57ab60fff7c8316ea6ee6ee7649b6dbaceb231b668e2dbe8fef77945 $SRC/stubs/skylight_stub.c
4a23b68160acde2d46326f2031b18b4a68c70cef121acc49f0e99a280c149653 $SRC/stubs/abi_link_stub.c
EOF
log 'surse ✓ (lowerer exact, Encoder K1c, K1f-bc, ingress R4/CORE2, variante N; lista completă în SHA256-surse.txt)'

ISA_BAD='^(v[a-z0-9]+|popcnt[a-z]*|lzcnt[a-z]*|tzcnt[a-z]*|crc32[a-z]*|pcmpestr[a-z]*|pcmpistr[a-z]*|movbe[a-z]*|andn[a-z]*|bls(i|r|msk)[a-z]*|bextr[a-z]*|bzhi[a-z]*|pdep[a-z]*|pext[a-z]*|mulx[a-z]*|rorx[a-z]*|sarx[a-z]*|shlx[a-z]*|shrx[a-z]*)$'
INTEL_RE='MTLIG|IGAccel|AppleIntel|HD4000|HD 4000|Capri|IVBVA|Ivy Bridge|intel'
check_out(){ # FIȘIER ETICHETĂ -> zero Intel, ISA Penryn, codesign
  local f=$1 t=$2 n
  n=$(strings -a "$f" | grep -c -i -E "$INTEL_RE"); [[ $n == 0 ]] || { strings -a "$f" | grep -i -E "$INTEL_RE" | head -5 | tee -a "$LOG"; die "$t: $n șiruri Intel grafic."; }
  n=$(otool -tV "$f" | awk -F'\t' 'NF>=2{print $2}' | grep -c -E "$ISA_BAD"); [[ $n == 0 ]] || die "$t: $n instrucțiuni în afara ISA Penryn."
  codesign --verify --strict "$f" 2>>"$LOG" || die "$t: semnătura."
  log "  $t: zero șiruri Intel grafic ✓ · ISA Penryn ✓ · semnătură ✓ · $(stat -f %z "$f") B · $(sha "$f" | cut -c1-16)"
}

# ================================================================ 1 lowerer
log '--- [1] lowerer (libmetal-framebuffer.dylib) ---'
LR="$L/lr"; mkdir "$LR"; cp "$SRC"/lowerer-ref/{frontend.mm,frontend.h,lower.cpp,lower.h,encoder.m,exports.txt} "$LR/"
( cd "$LR" && cb xcrun clang -arch x86_64 -mmacosx-version-min=13.0 -O2 -fobjc-arc -fblocks -DFB_SYSTEM=1 -c encoder.m -o encoder.o \
  && cb xcrun clang++ -arch x86_64 -mmacosx-version-min=13.0 -O2 -std=c++17 -fobjc-arc -fblocks -dynamiclib frontend.mm lower.cpp encoder.o \
     -framework Foundation -install_name /usr/lib/libmetal-framebuffer.dylib -Wl,-headerpad_max_install_names \
     -Wl,-exported_symbols_list,"$LR/exports.txt" -o libmetal-framebuffer.dylib \
  && codesign --force --sign - --timestamp=none -i ro.goldengate.metal-framebuffer libmetal-framebuffer.dylib ) || die 'lowererul exact nu s-a construit.'
h=$(sha "$LR/libmetal-framebuffer.dylib"); [[ $h == 50d01dadc4be156fc109619c913acb5031f0d39a5e42cb4b90a488e0ddf34c7b ]] \
  && log '  sursa exactă refăcută = 50d01dad (E0), bit cu bit ✓' || die "lowererul exact refăcut = ${h:0:16}, nu 50d01dad."
LN="$L/ln"; mkdir "$LN"; cp "$SRC"/lowerer-n/{frontend.mm,frontend.h,lower.cpp,lower.h,exports.txt} "$LN/"
LO=(-arch x86_64 -mmacosx-version-min=13.0 -O2 -std=c++17 -fobjc-arc -fblocks)
( cd "$LR" && cb xcrun clang++ -x objective-c++ "${LO[@]}" -c frontend.mm -o fe-ref.o ) || die 'frontend (exact).'
( cd "$LN" && cb xcrun clang++ -x objective-c++ "${LO[@]}" -c frontend.mm -o frontend.o && cb xcrun clang++ "${LO[@]}" -c lower.cpp -o lower.o ) || die 'frontend/lower (N).'
cmp -s "$LR/fe-ref.o" "$LN/frontend.o" && log '  frontend.o N = frontend.o exact (doar un comentariu diferă) ✓' || die 'frontend.o N diferă de cel exact.'
( cd "$LN" && cb xcrun clang++ "${LO[@]}" -dynamiclib frontend.o lower.o -framework Foundation -install_name /usr/lib/libmetal-framebuffer.dylib \
    -Wl,-headerpad_max_install_names -Wl,-exported_symbols_list,"$LN/exports.txt" -o libmetal-framebuffer.dylib \
  && codesign --force --sign - --timestamp=none -i ro.goldengate.metal-framebuffer libmetal-framebuffer.dylib ) || die 'lowererul N nu s-a construit.'
LOW="$LN/libmetal-framebuffer.dylib"
diff <(nm -gU "$LOW" | awk '{print $3}' | sort) <(sort "$LN/exports.txt") > "$OUT/lowerer-exporturi.diff" || die 'exporturile lowererului N nu sunt exact lista.'
nm "$LOW" | grep -q -E ' t _install$| T _install$|FBState' && die 'lowererul N mai conține constructorul/encoderul.'
log '  lowerer N: doar FBFramebufferFunction/FBFramebufferVertexFunction + transformarea AIR; fără constructor, fără FBState ✓'
check_out "$LOW" 'lowerer N'

# ================================================================ 2 Kepler
log '--- [2] biblioteca Kepler (libGGKeplerFramebuffer.dylib) ---'
KF=(-arch x86_64 -isysroot "$SDK" -mmacosx-version-min=15.0 -O2 -fobjc-arc -fblocks -Wno-deprecated-declarations)
MF=(-arch x86_64 -isysroot "$SDK" -mmacosx-version-min=15.0 -O2 -fno-objc-arc -fblocks -Wno-deprecated-declarations)
EF=(-include "$K1C/kepler_log.h" -DFBState=GGK1FBState -DFBFramebufferFunction=GGFramebufferFunction -DFBFramebufferVertexFunction=GGFramebufferVertexFunction -I "$K1C")
KD="$L/k"; mkdir "$KD"
cb "$cc" "${KF[@]}" "${EF[@]}" -c "$K1C/Encoder.m" -o "$KD/encoder.o" && cb "$cc" "${KF[@]}" -c "$K1F/KeplerHAO.m" -o "$KD/kh-bc.o" \
 && cb "$cc" "${MF[@]}" -Wall -Wextra -Wno-unused-parameter -c "$K1E/WeatherRamp.m" -o "$KD/wr.o" \
 && cb "$cc" "${MF[@]}" -Wall -Wextra -Wno-unused-parameter -Wno-unguarded-availability-new -I "$K1E" -c "$K1E/WeatherASTC.m" -o "$KD/astc.o" \
 && cb "$cc" "${MF[@]}" -Wall -Wextra -Wno-unused-parameter -c "$K1T/TexGuard.m" -o "$KD/tgd.o" \
 && cb "$cc" "${MF[@]}" -Wall -Wextra -Wno-unused-parameter -include "$K1F/bc_k1f.h" -c "$K1F/BufCoherence.m" -o "$KD/bcm.o" \
 && cb "$cc" "${KF[@]}" -dynamiclib -install_name /usr/lib/hao/libGGKeplerFramebuffer.dylib "$KD/encoder.o" "$KD/kh-bc.o" "$KD/wr.o" "$KD/astc.o" "$KD/tgd.o" "$KD/bcm.o" \
    -framework Foundation -framework Metal -lobjc -o "$KD/base.dylib" && codesign --force --sign - "$KD/base.dylib" >/dev/null 2>&1 || die 'baza K1f-bc nu s-a construit.'
h=$(sha "$KD/base.dylib"); [[ ${h:0:16} == d971300d7185b7b5 ]] && log '  baza K1f-bc refăcută = d971300d (ca la refacerile CORE2 anterioare) ✓' || die "baza refăcută = ${h:0:16}, nu d971300d."
cmp -s <(otool -s __TEXT __text -X "$KD/base.dylib") <(otool -s __TEXT __text -X "$E0H/libGGKeplerFramebuffer.dylib") \
  && log '  codul __TEXT,__text al bazei = cel din E0 57b07924 ✓' || log '  ATENȚIE: codul __TEXT,__text al bazei diferă de E0 57b07924 (informativ; poarta este reproducerea d971300d)'
cb "$cc" "${KF[@]}" -c "$SRC/kepler-n/KeplerHAO-n.m" -o "$KD/kh-n.o" \
 && cb "$cc" "${KF[@]}" -dynamiclib -install_name /usr/lib/hao/libGGKeplerFramebuffer.dylib "$KD/encoder.o" "$KD/kh-n.o" \
    -framework Foundation -framework Metal -lobjc -o "$KD/libGGKeplerFramebuffer.dylib" && codesign --force --sign - "$KD/libGGKeplerFramebuffer.dylib" >/dev/null 2>&1 || die 'K1n nu s-a construit.'
KEP="$KD/libGGKeplerFramebuffer.dylib"
for s in _gg_hao_kepler_arm _gg_hao_kepler_state _gg_hao_kepler_pipelines _gg_hao_kepler_bindings _gg_hao_kepler_ready _gg_kepler_fprintf; do
  nm -gU "$KEP" | awk '{print $3}' | grep -qx "$s" || die "K1n nu exportă $s."; done
nm "$KEP" | grep -q -E 'weather|texguard|bufcoh|gg_bc_' && die 'K1n mai conține module din afara minimului.'
log '  K1n: Encoder.m neschimbat (același encoder.o ca baza) + KeplerHAO-n; exporturile cerute de identitate ✓'
check_out "$KEP" 'Kepler K1n'

# ================================================================ 3 ingress
log '--- [3] ingress WindowServer (libGGMetalABIIngress.dylib) ---'
ID="$L/i"; mkdir "$ID"
CFI=(-arch x86_64 -isysroot "$SDKI" -mmacosx-version-min=13.0)
cb "$cc" "${CFI[@]}" -O2 -Wall -Wextra -Werror -dynamiclib -install_name /System/Library/PrivateFrameworks/SkyLight.framework/Versions/A/SkyLight \
    "$SRC/stubs/skylight_stub.c" -o "$ID/SkyLight.link-only.dylib" \
 && cb "$cc" "${CFI[@]}" -O2 -Wall -Wextra -Werror -dynamiclib -install_name /usr/lib/hao/libGGMetalABI.dylib "$SRC/stubs/abi_link_stub.c" -o "$ID/libGGMetalABI.link-only.dylib" \
 || die 'stuburile de legare.'
ing(){ # DIR_SURSE BUFCOH.m DIR_IEȘIRE -> rețeta R4 (build-graphics-reference.sh, modul ingress)
  # R2: fișierul de ieșire se numește exact libGGMetalABIIngress.dylib, pentru că semnătura ad-hoc își ia identificatorul
  # din numele fișierului (libGGMetalABIIngress-55554944<UUID>, ca în c79544cf și 2eb6fbb8); alt nume = alt SHA.
  local w=$1 bcm=$2 d=$3 o; mkdir -p "$d" || return 1; o="$d/libGGMetalABIIngress.dylib"
  cb "$cc" "${CFI[@]}" -O2 -fno-objc-arc -fblocks -Wno-deprecated-declarations -Wall -Wextra -Wno-unused-parameter -include "$w/bc_ingress.h" -c "$bcm" -o "$d/bc.o" \
  && cb "$cc" "${CFI[@]}" -O2 -Wall -Wextra -Werror -fvisibility=hidden -dynamiclib -install_name /usr/lib/hao/libGGMetalABIIngress.dylib -I "$w" \
       "$w/gate4.c" "$w/cache_namespace.c" "$w/ws_display_guard.c" "$w/ws_bufcoh.c" "$d/bc.o" "$w/trampoline.s" "$ID/SkyLight.link-only.dylib" "$ID/libGGMetalABI.link-only.dylib" \
       -Wl,-not_for_dyld_shared_cache -Wl,-needed_framework,Metal -Wl,-needed_framework,Foundation -lobjc -o "$o" \
  && codesign --force --sign - --timestamp=none "$o"
}
ing "$WS/ref/source" "$WS/ref/BufCoherence.m" "$ID/ref" || die 'ingress R4 nu s-a construit.'
ing "$WS/c2/source" "$WS/c2/BufCoherence.m" "$ID/c2" || die 'ingress CORE2 nu s-a construit.'
hr=$(sha "$ID/ref/libGGMetalABIIngress.dylib"); hc=$(sha "$ID/c2/libGGMetalABIIngress.dylib"); log "  refăcute: R4 ${hr:0:16} (E0 c79544cf) · CORE2 ${hc:0:16} (2eb6fbb8)"
[[ $hr == c79544cf09074d2bfcfc50bd21d9f7d2eaa4f0d7f7f3906e1882703172e6e701 && $hc == 2eb6fbb87c1079005a9ed1ea65f1938431cac7311ac057efac5c4c8218072941 ]] \
  && log '  rețeta și stuburile de legare reproduc bit cu bit ambele ingress-uri ✓' || die 'ingress-urile R4/CORE2 nu se reproduc bit cu bit (vezi cc.log).'
W="$SRC/ingress-n"
cb "$cc" "${CFI[@]}" -O2 -Wall -Wextra -Werror -fvisibility=hidden -I "$WS/c2/source" -c "$WS/c2/source/gate4.c" -o "$ID/gate4-c2.o" \
 && cb "$cc" "${CFI[@]}" -O2 -Wall -Wextra -Werror -fvisibility=hidden -I "$W" -c "$W/gate4.c" -o "$ID/gate4-n.o" || die 'gate4.c.'
cmp -s "$ID/gate4-c2.o" "$ID/gate4-n.o" && log '  gate4.o N = gate4.o CORE2 2eb6fbb8 ✓' || die 'gate4.o N diferă.'
cb "$cc" "${CFI[@]}" -O2 -Wall -Wextra -Werror -fvisibility=hidden -dynamiclib -install_name /usr/lib/hao/libGGMetalABIIngress.dylib -I "$W" \
    "$W/gate4.c" "$W/native_scheduler.c" "$W/trampoline.s" "$ID/SkyLight.link-only.dylib" "$ID/libGGMetalABI.link-only.dylib" \
    -Wl,-not_for_dyld_shared_cache -Wl,-needed_framework,Metal -Wl,-needed_framework,Foundation -lobjc -o "$ID/libGGMetalABIIngress.dylib" \
 && codesign --force --sign - --timestamp=none "$ID/libGGMetalABIIngress.dylib" || die 'ingress N nu s-a construit.'
ING="$ID/libGGMetalABIIngress.dylib"
diff <(otool -L "$ING" | tail -n +3 | awk '{print $1}') <(otool -L "$ID/c2/libGGMetalABIIngress.dylib" | tail -n +3 | awk '{print $1}') > "$OUT/ingress-dependente.diff" \
  && log '  dependențele N = cele din 2eb6fbb8 (SkyLight, libGGMetalABI, Metal, Foundation, libobjc, libSystem) ✓' || die 'dependențele ingress-ului N diferă.'
otool -s __DATA __interpose "$ING" | grep -q -E '^[0-9a-f]+' && log '  interpunerea SLXServer prezentă ✓' || die 'lipsește __DATA,__interpose.'
nm "$ING" | grep -q -E 'display_guard|bufcoh|cache_architecture|discover_gpus' && die 'ingress N mai conține module din afara minimului.'
check_out "$ING" 'ingress N'

# ================================================================ ieșire
cp "$LOW" "$KEP" "$ING" "$OUT/"; cp "$L/cc.log" "$OUT/"
( cd "$OUT" && shasum -a 256 libmetal-framebuffer.dylib libGGKeplerFramebuffer.dylib libGGMetalABIIngress.dylib > SHA256SUMS.txt )
( cd "$SRC" && find . -type f ! -name '.*' -print0 | sort -z | xargs -0 shasum -a 256 ) > "$OUT/SHA256-surse.txt"
for f in libmetal-framebuffer.dylib libGGKeplerFramebuffer.dylib libGGMetalABIIngress.dylib; do
  { echo "== $f"; otool -L "$OUT/$f" | tail -n +2; nm -gU "$OUT/$f" | awk '{print "  export " $3}'; } >> "$OUT/inventar.txt"; done
cat "$OUT/SHA256SUMS.txt" | tee -a "$LOG"
log "ieșire: $OUT (de instalat abia în etapa de asamblare, după ce proprietar vede lista finală)"
log 'GG_C2N_02=PASS'

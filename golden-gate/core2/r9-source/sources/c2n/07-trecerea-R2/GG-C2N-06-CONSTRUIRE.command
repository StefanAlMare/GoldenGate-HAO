#!/bin/bash
# GG-C2N-06-CONSTRUIRE R1 · CORE2 · doar pe iMac · rulează: bash <acest fișier>   (FĂRĂ sudo; parola se cere o singură dată, la început)
#
# Trecerea R2 pe C2N-B, aprobată de proprietar 13.12 06:26 (toate cele 5 grupe), Safari separat (06:33), dublura AirDrop după cont (06:29).
# Construiește pe iMac TOT ce se instalează apoi din Tahoe pe P5Q (GG-C2N-06-P5Q.sh), într-un kit nou C2N/C/kit-<ora>.
# Nu atinge P5Q, imaginile C2N-A/C2N-B, EFI, OCLP, PSP sau sistemul iMac; scrie doar în C2N/C/kit-<ora>.
#   0. intrări fixate prin SHA-256 (surse, unelte, familia Cryptex C2N-B, artefactele compat, unitățile if/, garda AWDL);
#   1. poarta toolchain-ului: refac K1n 73547f15 și ingress N cfb7284d bit cu bit (aceleași rețete ca GG-C2N-02 R2);
#   2. ingress N2 = N + BUFCOH (BufCoherence f7029790) + ws_display_guard r2 (ee7715ee) + ws_bufcoh (c3db2bb4)
#      => GG-C2-PATCH-043 (ISS-073 pâlpâire) și GG-C2-PATCH-044 (ISS-074 WindowServer la cameră/Sunet);
#   3. Kepler K1nb = K1n + BUFCOH (KeplerHAO-nb.m d80f3fad) => GG-C2-PATCH-043;
#   4. unitățile if/ (9 fișiere E0, SHA fixate) => GG-C2-PATCH-045 (ISS-075, ISS-079);
#   5. CoreWiFi compat + CoreSpotlight compat (artefactele E0 compat63) => GG-C2-PATCH-025/026 (ISS-082, ISS-083);
#      garda AWDL (R6H/awdl) => GG-C2-PATCH-033: doar în kit, AWDL=0 (proprietar 17:57: întâi citirea AirDrop; nu se instalează);
#   6. Cryptex: clonă a familiei C2N-B + JIT fără AVX (gg_jscavx, GG-C2-PATCH-028) + camera (gg_c2n_camera.py, GG-C2-PATCH-046);
#      dovada reversibilității (revert pe clone => SHA-urile familiei C2N-B); împachetarea GG-R5B (root, ~12 min);
#      citire înapoi din os.dmg nou (JIT 10, cameră 10, adaptor fără Intel 10) și comparația completă cu os.dmg C2N-B be2d21b2:
#      singurele diferențe = .01 .03 .04;
#   7. kitul: fișiere plate + KIT.sha256 + os.dmg (clonă APFS) + os.dmg.sha256 + GG-C2N-06.conf. Ultima linie: GG_C2N_06=PASS.
set -u
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
[[ $EUID != 0 ]] || { echo 'rulează FĂRĂ sudo (parola se cere o dată, la început)'; exit 1; }
G="$HOME/Desktop/Golden"; GC=$G/GG-CORE2; N=$GC/C2N; B=$N/B; SRC=$B/src; C=$N/C
X="$GC/sources/GoldenGate-HAO/golden-gate/build-e"
K1C="$X/r3-source/export/R3-active/04-gfx-kepler-weather/K1c-kepler-src"
K1F="$X/r4-source/source/graphics/K1f-bc"
WS="$GC/C2-06/E0/ws-scheduler"; WSC="$WS/c2/source"; E0P="$GC/C2-06/E0/payload"; EK="$GC/C2-06/E0/kit"
FAM0=$B/p2-20261212-210751                     # familia Cryptex C2N-B (os.dmg be2d21b2, instalat pe P5Q)
PY=/opt/local/bin/python3.14
PACK=$G/GG-R5B/tools/gg_r5b_pack.py; PACK_SHA=a44a92190c54342e9723cef89eff6f579c7f2644565a5a4da93932aaaa0c1e93
PRODUCER=$G/GG-E-R7R4-LOCAL-CACHE-BUILD-20261203-194509-66656/producer
BASE_DMG=$G/GoldenGate-BuildE-R0/R4-Foundation-20261202-163619-46466/cryptex-cache/in/b9ec002b5e7ead9aab4e8b0b/os.dmg; BASE_BYTES=14295236608
FI=$N/tools/gg_c2n_fara_intel.py; FI_SHA=2622e798365b6abe90a5cd6e9b6575c8ff55c2953576a6737562d33fb38f9ef9
CAM=$C/tools/gg_c2n_camera.py; CAM_SHA=85aa4380ea44aea6018be6f1c9aa8ec7c4a92037be5528eee859a6c08d06dfd3
C06=$C/tools/gg_c2n06.py; C06_SHA=066c9d2af857e83a42d9dcf3ab56ae4a3accf90f829c4637b32001d760c541d0
JX=$EK/jscavx/gg_jscavx; JX_SHA=c2cc28f93572e2719d0ca47f08bb38f53924cec3b5a727bf050f404c281660fe
KNB=$C/src/kepler-nb/KeplerHAO-nb.m; KNB_SHA=d80f3fad1f2e88f82d90df8736b1dab6196554e29b4889b806e031873acd535d
P5Q_SH=$C/kit-src/GG-C2N-06-P5Q.sh; P5Q_SHA=201d942a04a5a749ff78065a7fdac9f5b8308887e3f5de82b5302b633c9b3372
IMAC_SH=$C/kit-src/GG-C2N-06-P5Q-IMAC.sh; IMAC_SHA=d43cba98868ff34b17b4d2eadb1a0e4fc7e5dbbafd57f84b1d7c6143cbed5670
CXB0=be2d21b2c12f1e9d98e454a8855ea46013a00e3481cfdd49846a31517e2d513e   # os.dmg C2N-B (Preboot P5Q)
K1N=73547f150aef8ac6a55bf9c4dc62317344889373e8b9f469c3f7589f64ee4460; ING=cfb7284d2501bfd4e50bb809a0f2a489c9480ec633b2e4918784b74c59cae16c
IFSET='0ce597f8a4db3f90a7248147a168bd48 62820710be17de9720ac14ae123edd7f6ea1bdc58e1162f62b57e0e2a815819a
3825ddec72013b968fe9ab77c58742cf 6b44bd768c101bd05d669c2642e434cf8cba620d0bdb4afef36522a07eab63b2
49108603ba403392aba48e7815296603 5b92e3a3373a3fede98b171e01a7c0a6569bb4a0fb6f0734b43ffe705f0a1875
54f671eeb22d3f02930c2cc027116e14 c0b2cc8db6845973d4807a830493a96cb7ef3dfde8ce310550ee5bdbe9828e81
710e7a8a45ae3a1ead5fbaac223c3dee 1761838cc0b3ddf1884f21d4716510fd09902cfd749dc35fee203c5159720b1a
a56d71461c963bb99fe47fa8b6a66c69 50bad45f0647f19e77ea3d5c95592acc656c3f9a3c98900f1e0ffd4a8df5851d
e6ffda98360b399e801cfb42cba208d6 1848ef4ed10a402e3328d9d3407d9f3094951f8a35eb84bb1731ff3f4d34d1be
e87ba82e89d6375fa93b64bde904a68d c1d7ccf983d239d054af26138a8052ea27670717a16af0755b023b5ff0ec9572
swift.thunks de64ffaaa10d1de075bcd8960f3b61c98e0caa7ab4119eb8cabde84d8ae58e76'
# artefacte fără construcție (copiate în kit cu SHA fixat): sursă | nume în kit | SHA-256
EXTRA="$EK/compat63/corewifi_compat.dylib|corewifi_compat.dylib|9ba1cc660485d9470f41a61fb613564e5f4b005e815c819018c492501e1270bb
$EK/compat63/corespotlight_compat.dylib|corespotlight_compat.dylib|d95d380dcbcfc9c8c4ef5676433a216fbaf99ac71d3c4d6875b68e4ddff20bfa
$EK/compat63/gg_macho|gg_macho|60b8052bbe50c14a86e8e1c002dbd8687ff690a66ddd0a5aacc6028a436a28fe
$GC/R6H/awdl/gg-awdl-guard.sh|gg-awdl-guard.sh|ba51fb722a4a7d40f5e5df1c2710d7b5546bdb27cab161a75127f508291d89dd
$GC/R6H/awdl/com.goldengate.awdlguard.plist|com.goldengate.awdlguard.plist|64a6359759485a52f3b8e2d5527593191a9bab6b0ed95dbe9476a65c36d37ada"

TS=$(date +%Y%m%d-%H%M%S); OUT=$C/kit-$TS; W=$C/cryptex-$TS; mkdir -p "$OUT" "$W" || exit 1; LOG="$OUT/log-constructie.txt"
L=$(mktemp -d /private/tmp/gg-c2n06.XXXXXX); STAGE=/private/var/tmp/gg-c2n06-pack-$TS; KA=""
cleanup(){
  [[ -n $KA ]] && kill "$KA" 2>/dev/null
  for m in "$L"/m-*; do [[ -d $m ]] && { hdiutil detach "$m" >/dev/null 2>&1 || hdiutil detach -force "$m" >/dev/null 2>&1; rmdir "$m" 2>/dev/null; }; done
  [[ -d $STAGE ]] && sudo -n rm -rf "${STAGE:?}" 2>/dev/null
  rm -rf "${L:?}" "$W/.rev" 2>/dev/null
}
trap cleanup EXIT
log(){ echo "[$(date +%H:%M:%S)] $*" | tee -a "$LOG"; }
die(){ log "OPRIT: $*"; log 'GG_C2N_06=FAIL'; exit 1; }
sha(){ shasum -a 256 "$1" 2>/dev/null | cut -d' ' -f1; }
cb(){ echo "+ $*" >> "$L/cc.log"; "$@" >> "$L/cc.log" 2>&1 || { tail -25 "$L/cc.log" | tee -a "$LOG"; return 1; }; }
att(){ local m="$L/m-$2"; mkdir -p "$m"; hdiutil attach -readonly -nobrowse -noverify -mountpoint "$m" "$1" >/dev/null 2>&1 || return 1; echo "$m"; }
det(){ hdiutil detach "$1" >/dev/null 2>&1 || hdiutil detach -force "$1" >/dev/null 2>&1; rmdir "$1" 2>/dev/null; }

log "=== GG-C2N-06-CONSTRUIRE R1 · CORE2 · $(sw_vers -productVersion) $(sw_vers -buildVersion) · kit: $OUT ==="
echo 'Parola de administrator (o singură dată; folosită doar la împachetarea Cryptex, pasul 6):'
sudo -v || die 'fără sudo nu pot împacheta Cryptex-ul.'
( while kill -0 $$ 2>/dev/null; do sudo -n -v 2>/dev/null; sleep 50; done ) & KA=$!

# ================================================================ 0 intrări
log '--- [0] intrări fixate ---'
[[ -x $PY ]] || die "lipsește $PY"
while read -r h f; do [[ -f $f && $(sha "$f") == "$h" ]] || die "diferă sau lipsește: $f"; done <<EOF
$PACK_SHA $PACK
$FI_SHA $FI
$CAM_SHA $CAM
$C06_SHA $C06
$JX_SHA $JX
$KNB_SHA $KNB
$P5Q_SHA $P5Q_SH
$IMAC_SHA $IMAC_SH
b28f1da09b911dcd7a4b173c825e1281510dd98f947420221cc45a5d94c987c9 $K1C/Encoder.m
7275a0b5385f2db3fb350565e3f38fe89e0bea6db1957e9175bdebc9d2ab5f08 $K1C/kepler_log.h
3c16f895e158e75f4aa1e8b2547214b13094c5e853556479def5cb3219a5553f $K1C/frontend.h
f70297905b240e020d93de2f3bea592ce3fa267c1d1458f63bb53859bfe202fd $K1F/BufCoherence.m
b779349edcbc72493a165c551ec27a37cdeca014b15216a2bd8af5e7bb7e6723 $K1F/bc_k1f.h
1c88f4c73b933432133367d5b3fab7988c8690b2321d25a87fe0ce3b80ebec03 $SRC/kepler-n/KeplerHAO-n.m
c0e5411d05089f83ea3c3d4698f5707488069c1947c3b75856449b88eb075666 $SRC/ingress-n/native_scheduler.c
a4ab19ee6f709959738f5c9be2c9fd46fc26e8e48750357a7b462bf65d9ea104 $SRC/ingress-n/gate4.c
72b3cc863961b4da707b9f94dee59a54af886ddd8b3b69157ff255246cb929bb $SRC/ingress-n/trampoline.s
c531c3b362d28427795d30fa1a785702c9fbc58d18baec250627e9fae4027805 $SRC/ingress-n/diag.h
7ec6c56d1c1b3a8dc331373d301ec792a2a85e6b0b5270b2a549fef53c9ae04d $SRC/ingress-n/gg_ws_profile.h
ce2daf8c597a63c30434b33eb2aaf29af7759f2098ec04a9a382464d1ee8f9a8 $SRC/ingress-n/retry.h
7b3be147cb0cf36e271f06845ea4661003d14a61c940a7c858933420b52fd1fd $SRC/ingress-n/scheduler.h
4bfe5f0b57ab60fff7c8316ea6ee6ee7649b6dbaceb231b668e2dbe8fef77945 $SRC/stubs/skylight_stub.c
4a23b68160acde2d46326f2031b18b4a68c70cef121acc49f0e99a280c149653 $SRC/stubs/abi_link_stub.c
ddd46be18c0d3cdc9003082acc2ec9066318f780bcd83011d2da29e1ee60e51b $WSC/bc_ingress.h
c3db2bb422b07526ac64ed1545407c03cacab5af4be5ae11d69a145c232af86e $WSC/ws_bufcoh.c
ee7715ee346936af42d210d34807908b31c0d3dc5d1757fb346013660f6927cf $WSC/ws_display_guard.c
7ec6c56d1c1b3a8dc331373d301ec792a2a85e6b0b5270b2a549fef53c9ae04d $WSC/gg_ws_profile.h
f70297905b240e020d93de2f3bea592ce3fa267c1d1458f63bb53859bfe202fd $WS/c2/BufCoherence.m
$CXB0 $FAM0/os.dmg
EOF
while read -r e want; do [[ $(sha "$E0P/usr/lib/hao/if/$e") == "$want" ]] || die "unitatea if/$e diferă sau lipsește."; done <<< "$IFSET"
while IFS='|' read -r s k h; do [[ $(sha "$s") == "$h" ]] || die "diferă sau lipsește: $s"; done <<< "$EXTRA"
[[ -f $BASE_DMG && $(stat -f %z "$BASE_DMG") == "$BASE_BYTES" ]] || die 'os.dmg-ul Apple de bază lipsește sau are altă mărime.'
[[ -d $PRODUCER/patches/golden-gate-shared-cache/src ]] || die 'producătorul R7R4 lipsește.'
log '  familia Cryptex C2N-B: SHA-256 pentru toate fișierele față de c2nb.sha (~7 GB)...'
( cd "$FAM0/family" && shasum -a 256 -c ../c2nb.sha > "$L/fam.chk" 2>&1 ) || { grep -v ': OK$' "$L/fam.chk" | head | tee -a "$LOG"; die 'familia C2N-B nu e cea din c2nb.sha.'; }
[[ $(ls "$FAM0/family" | wc -l | tr -d ' ') == $(grep -c . "$FAM0/c2nb.sha") ]] || die 'familia C2N-B are alte fișiere decât c2nb.sha.'
avail=$(df -k "$C" | awk 'NR==2{print $4}'); log "  spațiu liber: $((avail/1048576)) GiB"; (( avail > 41943040 )) || die 'trebuie ≥ 40 GiB liberi pe iMac (os.dmg nou + etapa de împachetare).'
log '  intrări ✓ (surse, unelte, if/ 9, compat, garda AWDL, familia C2N-B, os.dmg be2d21b2, bază Apple, producător)'

cc=$(xcrun --find clang)
SDK=/Applications/Xcode.app/Contents/Developer/Platforms/MacOSX.platform/Developer/SDKs/MacOSX26.5.sdk
[[ -d $SDK ]] || SDK=$(xcrun --sdk macosx --show-sdk-path); SDKI=$(xcrun --sdk macosx --show-sdk-path)
log "clang: $("$cc" --version | head -1) · SDK fix: $SDK · SDK implicit: $SDKI"
ISA_BAD='^(v[a-z0-9]+|popcnt[a-z]*|lzcnt[a-z]*|tzcnt[a-z]*|crc32[a-z]*|pcmpestr[a-z]*|pcmpistr[a-z]*|movbe[a-z]*|andn[a-z]*|bls(i|r|msk)[a-z]*|bextr[a-z]*|bzhi[a-z]*|pdep[a-z]*|pext[a-z]*|mulx[a-z]*|rorx[a-z]*|sarx[a-z]*|shlx[a-z]*|shrx[a-z]*)$'
INTEL_RE='MTLIG|IGAccel|AppleIntel|HD4000|HD 4000|Capri|IVBVA|Ivy Bridge|intel'
check_out(){ # FIȘIER ETICHETĂ -> zero Intel grafic, ISA Penryn, semnătură
  local f=$1 t=$2 n
  n=$(strings -a "$f" | grep -c -i -E "$INTEL_RE"); [[ $n == 0 ]] || { strings -a "$f" | grep -i -E "$INTEL_RE" | head -5 | tee -a "$LOG"; die "$t: $n șiruri Intel grafic."; }
  n=$(otool -tV "$f" | awk -F'\t' 'NF>=2{print $2}' | grep -c -E "$ISA_BAD"); [[ $n == 0 ]] || die "$t: $n instrucțiuni în afara ISA Penryn."
  codesign --verify --strict "$f" 2>>"$LOG" || die "$t: semnătura."
  log "  $t: zero șiruri Intel grafic ✓ · ISA Penryn ✓ · semnătură ✓ · $(stat -f %z "$f") B · $(sha "$f" | cut -c1-16)"
}

# ================================================================ 1 poarta: K1n și N bit cu bit
log '--- [1] poarta toolchain-ului: K1n 73547f15 și ingress N cfb7284d refăcute bit cu bit ---'
KF=(-arch x86_64 -isysroot "$SDK" -mmacosx-version-min=15.0 -O2 -fobjc-arc -fblocks -Wno-deprecated-declarations)
MF=(-arch x86_64 -isysroot "$SDK" -mmacosx-version-min=15.0 -O2 -fno-objc-arc -fblocks -Wno-deprecated-declarations)
EF=(-include "$K1C/kepler_log.h" -DFBState=GGK1FBState -DFBFramebufferFunction=GGFramebufferFunction -DFBFramebufferVertexFunction=GGFramebufferVertexFunction -I "$K1C")
KD="$L/k"; mkdir -p "$KD/n" "$KD/nb"
cb "$cc" "${KF[@]}" "${EF[@]}" -c "$K1C/Encoder.m" -o "$KD/encoder.o" && cb "$cc" "${KF[@]}" -c "$SRC/kepler-n/KeplerHAO-n.m" -o "$KD/kh-n.o" \
 && cb "$cc" "${KF[@]}" -dynamiclib -install_name /usr/lib/hao/libGGKeplerFramebuffer.dylib "$KD/encoder.o" "$KD/kh-n.o" \
    -framework Foundation -framework Metal -lobjc -o "$KD/n/libGGKeplerFramebuffer.dylib" && codesign --force --sign - "$KD/n/libGGKeplerFramebuffer.dylib" >/dev/null 2>&1 || die 'K1n nu s-a construit.'
h=$(sha "$KD/n/libGGKeplerFramebuffer.dylib"); [[ $h == "$K1N" ]] && log '  K1n refăcut = 73547f15 bit cu bit ✓' || die "K1n refăcut = ${h:0:16}, nu 73547f15 (toolchain sau SDK schimbat)."
ID="$L/i"; mkdir -p "$ID/n" "$ID/n2"
CFI=(-arch x86_64 -isysroot "$SDKI" -mmacosx-version-min=13.0)
cb "$cc" "${CFI[@]}" -O2 -Wall -Wextra -Werror -dynamiclib -install_name /System/Library/PrivateFrameworks/SkyLight.framework/Versions/A/SkyLight \
    "$SRC/stubs/skylight_stub.c" -o "$ID/SkyLight.link-only.dylib" \
 && cb "$cc" "${CFI[@]}" -O2 -Wall -Wextra -Werror -dynamiclib -install_name /usr/lib/hao/libGGMetalABI.dylib "$SRC/stubs/abi_link_stub.c" -o "$ID/libGGMetalABI.link-only.dylib" \
 || die 'stuburile de legare.'
IW="$SRC/ingress-n"
cb "$cc" "${CFI[@]}" -O2 -Wall -Wextra -Werror -fvisibility=hidden -dynamiclib -install_name /usr/lib/hao/libGGMetalABIIngress.dylib -I "$IW" \
    "$IW/gate4.c" "$IW/native_scheduler.c" "$IW/trampoline.s" "$ID/SkyLight.link-only.dylib" "$ID/libGGMetalABI.link-only.dylib" \
    -Wl,-not_for_dyld_shared_cache -Wl,-needed_framework,Metal -Wl,-needed_framework,Foundation -lobjc -o "$ID/n/libGGMetalABIIngress.dylib" \
 && codesign --force --sign - --timestamp=none "$ID/n/libGGMetalABIIngress.dylib" || die 'ingress N nu s-a construit.'
h=$(sha "$ID/n/libGGMetalABIIngress.dylib"); [[ $h == "$ING" ]] && log '  ingress N refăcut = cfb7284d bit cu bit ✓' || die "ingress N refăcut = ${h:0:16}, nu cfb7284d."

# ================================================================ 2 ingress N2
log '--- [2] ingress N2 = N + BUFCOH + ws_display_guard r2 (GG-C2-PATCH-043, GG-C2-PATCH-044) ---'
S2="$L/src-n2"; mkdir -p "$S2"
cp "$IW"/{gate4.c,native_scheduler.c,trampoline.s,diag.h,gg_ws_profile.h,retry.h,scheduler.h} "$WSC"/{ws_display_guard.c,ws_bufcoh.c,bc_ingress.h} "$S2/"
cp "$WS/c2/BufCoherence.m" "$S2/BufCoherence.m"
cb "$cc" "${CFI[@]}" -O2 -fno-objc-arc -fblocks -Wno-deprecated-declarations -Wall -Wextra -Wno-unused-parameter -include "$S2/bc_ingress.h" -c "$S2/BufCoherence.m" -o "$ID/bc.o" \
 && cb "$cc" "${CFI[@]}" -O2 -Wall -Wextra -Werror -fvisibility=hidden -dynamiclib -install_name /usr/lib/hao/libGGMetalABIIngress.dylib -I "$S2" \
    "$S2/gate4.c" "$S2/native_scheduler.c" "$S2/ws_display_guard.c" "$S2/ws_bufcoh.c" "$ID/bc.o" "$S2/trampoline.s" "$ID/SkyLight.link-only.dylib" "$ID/libGGMetalABI.link-only.dylib" \
    -Wl,-not_for_dyld_shared_cache -Wl,-needed_framework,Metal -Wl,-needed_framework,Foundation -lobjc -o "$ID/n2/libGGMetalABIIngress.dylib" \
 && codesign --force --sign - --timestamp=none "$ID/n2/libGGMetalABIIngress.dylib" || die 'ingress N2 nu s-a construit.'
ING2="$ID/n2/libGGMetalABIIngress.dylib"
diff <(otool -L "$ING2" | tail -n +3 | awk '{print $1}') <(otool -L "$ID/n/libGGMetalABIIngress.dylib" | tail -n +3 | awk '{print $1}') > "$OUT/ingress-n2-dependente.diff" \
  && log '  dependențele N2 = cele din N cfb7284d ✓' || die 'dependențele ingress-ului N2 diferă de N.'
otool -s __DATA __interpose "$ING2" | grep -q -E '^[0-9a-f]+' && log '  interpunerea SLXServer prezentă ✓' || die 'lipsește __DATA,__interpose.'
for s in gg_ws_display_guard_ctor gg_ws_bufcoh_ctor gg_bufcoh_install; do nm "$ING2" | grep -q "_$s\$" || die "N2 nu conține $s."; done
nm "$ING2" | grep -q -E 'cache_architecture|discover_gpus' && die 'N2 conține tabela per GPU (din afara minimului).'
diff <(nm -gU "$ING2" | awk '{print $3}' | sort) <(nm -gU "$ID/n/libGGMetalABIIngress.dylib" | awk '{print $3}' | sort) > "$OUT/ingress-n2-exporturi.diff" \
  && log '  exporturile N2 = exporturile N (modulele noi sunt ascunse) ✓' || log "  exporturi noi în N2 față de N: $(grep -c '^<' "$OUT/ingress-n2-exporturi.diff") (lista în ingress-n2-exporturi.diff)"
log '  N2 conține: planificatorul clasic (PATCH-006), garda de afișaj (constructor doar în WindowServer 53B401F5), BUFCOH (doar în WindowServer) ✓'
check_out "$ING2" 'ingress N2'

# ================================================================ 3 Kepler K1nb
log '--- [3] Kepler K1nb = K1n + BUFCOH (GG-C2-PATCH-043) ---'
cb "$cc" "${KF[@]}" -c "$KNB" -o "$KD/kh-nb.o" \
 && cb "$cc" "${MF[@]}" -Wall -Wextra -Wno-unused-parameter -include "$K1F/bc_k1f.h" -c "$K1F/BufCoherence.m" -o "$KD/bcm.o" \
 && cb "$cc" "${KF[@]}" -dynamiclib -install_name /usr/lib/hao/libGGKeplerFramebuffer.dylib "$KD/encoder.o" "$KD/kh-nb.o" "$KD/bcm.o" \
    -framework Foundation -framework Metal -lobjc -o "$KD/nb/libGGKeplerFramebuffer.dylib" && codesign --force --sign - "$KD/nb/libGGKeplerFramebuffer.dylib" >/dev/null 2>&1 || die 'K1nb nu s-a construit.'
KEP2="$KD/nb/libGGKeplerFramebuffer.dylib"
for s in _gg_hao_kepler_arm _gg_hao_kepler_state _gg_hao_kepler_pipelines _gg_hao_kepler_bindings _gg_hao_kepler_ready _gg_kepler_fprintf; do
  nm -gU "$KEP2" | awk '{print $3}' | grep -qx "$s" || die "K1nb nu exportă $s."; done
nm "$KEP2" | grep -q '_gg_bufcoh_install$' || die 'K1nb nu conține gg_bufcoh_install.'
nm "$KEP2" | grep -q -i -E 'weather|texguard' && die 'K1nb conține module din afara minimului (Vremea/TexGuard).'
strings -a "$KEP2" | grep -q 'variant=K1nb' || die 'K1nb nu are eticheta variantei.'
log '  K1nb: același encoder.o ca K1n + KeplerHAO-nb + BufCoherence (K1f-bc f7029790, neschimbat); exporturile de identitate ✓'
check_out "$KEP2" 'Kepler K1nb'

# ================================================================ 4 if/
log '--- [4] unitățile if/ (GG-C2-PATCH-045) ---'
while read -r e want; do
  cp -p "$E0P/usr/lib/hao/if/$e" "$OUT/if-$e" || die "copierea if/$e"
  [[ $(sha "$OUT/if-$e") == "$want" ]] || die "if-$e copiat greșit."
  if file -b "$OUT/if-$e" | grep -q 'Mach-O'; then
    n=$(otool -tV "$OUT/if-$e" | awk -F'\t' 'NF>=2{print $2}' | grep -c -E "$ISA_BAD"); [[ $n == 0 ]] || die "if/$e: $n instrucțiuni în afara ISA Penryn."
    log "  if/$e: Mach-O $(lipo -archs "$OUT/if-$e" 2>/dev/null), ISA Penryn ✓ (${want:0:12})"
  else log "  if/$e: date (${want:0:12})"; fi
done <<< "$IFSET"

# ================================================================ 5 compat + garda AWDL
log '--- [5] CoreWiFi/CoreSpotlight compat (GG-C2-PATCH-025/026) și garda AWDL (GG-C2-PATCH-033) ---'
while IFS='|' read -r s k h; do cp -p "$s" "$OUT/$k" && [[ $(sha "$OUT/$k") == "$h" ]] || die "copierea $k"; log "  $k ${h:0:12} ✓"; done <<< "$EXTRA"
for f in corewifi_compat.dylib corespotlight_compat.dylib gg_macho; do
  n=$(otool -tV "$OUT/$f" | awk -F'\t' 'NF>=2{print $2}' | grep -c -E "$ISA_BAD"); [[ $n == 0 ]] || die "$f: $n instrucțiuni în afara ISA Penryn."; done
log '  compat: ISA Penryn ✓ (gg_macho rulează în Tahoe, pe P5Q)'

# ================================================================ 6 Cryptex
log '--- [6] Cryptex: familia C2N-B + JIT fără AVX (GG-C2-PATCH-028) + camera (GG-C2-PATCH-046) ---'
JXR=$L/gg_jscavx; cp "$JX" "$JXR" && chmod 755 "$JXR" || die 'copia de lucru gg_jscavx.'
mkdir -p "$W/family"; for f in "$FAM0"/family/*; do cp -c "$f" "$W/family/" || die "clona $(basename "$f")"; done
chmod u+w "$W/family/dyld_shared_cache_x86_64".{01,03,04}
"$JXR" check "$W/family" > "$L/jx0" 2>&1; rc=$?; sed 's/^/  /' "$L/jx0" | tee -a "$LOG"; [[ $rc == 0 ]] || die "JIT: familia C2N-B nu e în starea originală (rc=$rc)."
"$PY" -I -B "$CAM" check "$W/family" > "$L/cm0" 2>&1; rc=$?; sed 's/^/  /' "$L/cm0" | tee -a "$LOG"; [[ $rc == 0 ]] || die "camera: familia C2N-B nu e în starea originală (rc=$rc)."
"$JXR" apply "$W/family" 2>&1 | sed 's/^/  /' | tee -a "$LOG"; [[ ${PIPESTATUS[0]} == 0 ]] || die 'JIT: aplicarea a eșuat.'
"$PY" -I -B "$CAM" apply "$W/family" 2>&1 | sed 's/^/  /' | tee -a "$LOG"; [[ ${PIPESTATUS[0]} == 0 ]] || die 'camera: aplicarea a eșuat.'
"$JXR" check "$W/family" >/dev/null 2>&1; [[ $? == 10 ]] || die 'JIT: verificarea după aplicare.'
"$PY" -I -B "$CAM" check "$W/family" >/dev/null 2>&1; [[ $? == 10 ]] || die 'camera: verificarea după aplicare.'
( cd "$W/family" && shasum -a 256 * ) > "$W/c2nc.sha"
CH=$(diff "$FAM0/c2nb.sha" "$W/c2nc.sha" | awk '/^>/{print $3}' | tr '\n' ' '); log "  fișiere schimbate față de familia C2N-B: $CH"
[[ $CH == 'dyld_shared_cache_x86_64.01 dyld_shared_cache_x86_64.03 dyld_shared_cache_x86_64.04 ' ]] || die 's-au schimbat alte fișiere decât .01 .03 .04.'
for e in 01 03 04; do log "  .$e: $(cmp -l "$FAM0/family/dyld_shared_cache_x86_64.$e" "$W/family/dyld_shared_cache_x86_64.$e" | wc -l | tr -d ' ') octeți diferiți"; done
n=$(cmp -l "$FAM0/family/dyld_shared_cache_x86_64.04" "$W/family/dyld_shared_cache_x86_64.04" | wc -l | tr -d ' '); [[ $n == 33 ]] || die ".04: $n octeți diferiți, nu 33 (1 instrucțiune + 32 hash)."
log '  reversibilitate: revert pe clone ale .01 .03 .04 => SHA-urile familiei C2N-B...'
mkdir -p "$W/.rev"; for e in 01 03 04; do cp -c "$W/family/dyld_shared_cache_x86_64.$e" "$W/.rev/" || die 'clona pentru revert'; done
"$JXR" revert "$W/.rev" >/dev/null 2>&1 && "$PY" -I -B "$CAM" revert "$W/.rev" >/dev/null 2>&1 || die 'revert pe clone a eșuat.'
for e in 01 03 04; do [[ $(sha "$W/.rev/dyld_shared_cache_x86_64.$e") == $(awk -v n="dyld_shared_cache_x86_64.$e" '$2==n{print $1}' "$FAM0/c2nb.sha") ]] || die ".$e: revert nu dă SHA-ul familiei C2N-B."; done
rm -rf "$W/.rev"; log '  reversibilitate ✓ (editările sunt exact JIT + cameră, nimic altceva)'
log '  împachetarea GG-R5B (root, ~12 min)...'
[[ -e $STAGE ]] && die "există deja $STAGE"
sudo -n "$PY" -I -B -u "$PACK" "$PRODUCER" "$BASE_DMG" "$W/family" "$STAGE" "$W/pack.json" 2>&1 | sed -u 's/^/  /' | tee -a "$LOG"
[[ ${PIPESTATUS[0]} == 0 ]] || die 'împachetarea a eșuat (vezi pack.json).'
sudo -n mv "$STAGE/os.dmg" "$W/os.dmg" && sudo -n chown "$(id -u):$(id -g)" "$W/os.dmg" "$W/pack.json" && sudo -n rm -rf "${STAGE:?}" || die 'mutarea os.dmg.'
CXN=$(sha "$W/os.dmg"); CXS=$(stat -f %z "$W/os.dmg"); log "  os.dmg nou: $CXS B  sha256 $CXN"
a=$(att "$W/os.dmg" new) || die 'nu pot monta os.dmg nou.'
"$JXR" check "$a/System/Library/dyld" >/dev/null 2>&1; r1=$?
"$PY" -I -B "$CAM" check "$a/System/Library/dyld" >/dev/null 2>&1; r2=$?
"$PY" -I -B "$FI" adaptor check "$a/System/Library/dyld" >/dev/null 2>&1; r3=$?
log "  citire înapoi din os.dmg nou: JIT $r1 · cameră $r2 · adaptor fără Intel $r3 (toate trebuie 10)"
[[ $r1 == 10 && $r2 == 10 && $r3 == 10 ]] || die 'os.dmg nou nu conține exact editările.'
o=$(att "$FAM0/os.dmg" old) || die 'nu pot monta os.dmg C2N-B.'
log '  comparația completă cu os.dmg C2N-B be2d21b2 (~5 min)...'
"$PY" -I -B "$C06" compara "$o" "$a" "$W/family" dyld_shared_cache_x86_64.01 dyld_shared_cache_x86_64.03 dyld_shared_cache_x86_64.04 2>&1 | sed 's/^/  /' | tee -a "$LOG"
[[ ${PIPESTATUS[0]} == 0 ]] || die 'os.dmg nou diferă de C2N-B și în alte locuri decât .01 .03 .04.'
det "$a"; det "$o"

# ================================================================ 7 kitul
log '--- [7] kitul ---'
cp "$ING2" "$OUT/libGGMetalABIIngress.dylib" && cp "$KEP2" "$OUT/libGGKeplerFramebuffer.dylib" || die 'copierea straturilor.'
cp "$P5Q_SH" "$OUT/GG-C2N-06-P5Q.sh" && cp "$IMAC_SH" "$OUT/GG-C2N-06-P5Q-IMAC.sh" && cp "$JX" "$OUT/gg_jscavx" && chmod 755 "$OUT/gg_jscavx" && cp "$CAM" "$OUT/gg_c2n_camera.py" || die 'copierea scripturilor.'
cp -c "$W/os.dmg" "$OUT/os.dmg" || die 'clona os.dmg în kit.'; echo "$CXN  os.dmg" > "$OUT/os.dmg.sha256"
mkdir -p "$OUT/surse"; cp "$S2"/* "$OUT/surse/" 2>/dev/null; cp "$KNB" "$OUT/surse/"; cp "$L/cc.log" "$OUT/cc.log"
{ echo "# GG-C2N-06.conf · generat de GG-C2N-06-CONSTRUIRE $TS"
  echo "ING2=$(sha "$OUT/libGGMetalABIIngress.dylib")"
  echo "K1NB=$(sha "$OUT/libGGKeplerFramebuffer.dylib")"
  echo "CXN=$CXN"; echo "CXS=$CXS"; echo "CXB0=$CXB0"
  echo "AWDL=0"   # proprietar 13.12 17:57: garda AWDL nu intră până după citirea AirDrop (GG-C2-PROBA-179)
} > "$OUT/GG-C2N-06.conf"
( cd "$OUT" && ls | grep -v -x -e os.dmg -e os.dmg.sha256 -e KIT.sha256 -e log-constructie.txt -e cc.log -e surse -e 'ingress-n2-.*\.diff' | while read -r f; do [[ -f $f ]] && shasum -a 256 "$f"; done ) > "$OUT/KIT.sha256"
( cd "$OUT" && shasum -a 256 -c KIT.sha256 >/dev/null ) || die 'KIT.sha256 nu se verifică.'
log "  kit: $OUT ($(grep -c . "$OUT/KIT.sha256") fișiere în KIT.sha256 + os.dmg $((CXS/1073741824)) GiB)"
sed 's/^/  /' "$OUT/GG-C2N-06.conf" | tee -a "$LOG"
log "  familia editată rămâne în $W/family (clone APFS; punctul de plecare pentru trecerea Safari)"
log 'GG_C2N_06=PASS'

#!/bin/bash
# GG-S3-Construire r2 (10.12) — cache-ul Cryptex x86_64 al etapei 3, varianta „S3 mare” (decizia lui Alex, 09.12 23:09):
#   = S3 r1 (S2 + GG-LEGACY-GL-TSD-GUARD r5: 2 exporturi noi în libSystem.B, camera GG-ISS-028/043)
#   + GG-METAL-COMPILER-GUARD r1 (GG-ISS-052, Vremea): în trie-ul celor două MTLCompiler din cache (32023, 32024)
#     _MTLCodeGenServiceBuildRequest → garda din adaptor + exportul nou _gg_mtlc_build_request_orig (originalul);
#   + adaptorul NOU S3 (garda compilatorului + GG-METAL-ABI-DIAG-QUIET r1, GG-ISS-058), din verdictul GG-S3-Adaptor r1
#     (identitatea r5g îl admite);
#   + fișierul de șiruri al jurnalului pentru cache-ul nou (GG-DIAG-DSC-UUIDTEXT, GG-ISS-057): run-s3-<ora>/dsc/<UUID>,
#     generat și verificat aici, instalat după instalarea cache-ului (GG-S3-Dupa).
#   Etapa exporturilor: gg_s3r2_exports (r1 neschimbat + MTLCompiler); verificarea: gg_s3r2_readback.
#   Proba uscată a etapei pe familia S2 (cu ținte simulate, 10.12 01:5x): libSystem.B plasat ca în r1, trie-urile MTLCompiler
#   32023 (.05) și 32024 (.03) încap în coada nulă a LINKEDIT-ului (15,8 KB și 12,9 KB rămași), 13 editări, fără suprapuneri.
# Rulează pe iMac, din contul obișnuit. Parola iMac-ului se cere O DATĂ (doar pasul 4 rulează ca root). MacBook-ul NU e necesar.
# NU atinge discul MacBook-ului, Preboot, EFI, OCLP, PSP. Scrie doar în ~/Desktop/Golden/GG-ETAPA2/run-s3-<ora> și GG-ETAPA2/rapoarte.
# Fără instalare. Pași: 1 intrări · 2 construire (~35 min) · 3 verificarea familiei (~5 min) + uuidtext · 4 os.dmg sigilat (root, ~12 min).
# Linia finală: GG_S3_CONSTRUIRE=PASS|FAIL. --reia: reia DOAR pasul 4 pe ultima familie S3 r2 construită și verificată PASS.
set -u
G="$HOME/Desktop/Golden"; R="$G/GG-ETAPA2"; RB="$G/GG-R5B/tools"; X42="$G/GG-ISS042-R1/tools"; TS=$(date +%Y%m%d-%H%M%S); RUN="$R/run-s3-$TS"
OUT="$R/rapoarte/Construire-S3-$TS.txt"; REIA=0; [[ ${1:-} == --reia ]] && { REIA=1; shift; }; T="${1:-}"
P7="$G/GG-E-R7R4-LOCAL-CACHE-BUILD-20261203-194509-66656"; PRODUCER="$P7/producer"; HOSTT="$P7/host-tools"
OLD="$G/GG-E-R7R4R1-ASSEMBLY-RESUME-20261203-201331-67868"
PEREF="$P7/work/build/patch/patch/pointer-edits.json"; SVSRC="$G/GG-R6C/run-r6d-20261208-225146/system-view"
BASE_DMG="$G/GoldenGate-BuildE-R0/R4-Foundation-20261202-163619-46466/cryptex-cache/in/b9ec002b5e7ead9aab4e8b0b/os.dmg"
BASE_BYTES=14295236608
AV=$(ls -t "$R"/rapoarte/S3-Adaptor-*.txt 2>/dev/null | while read -r f; do grep -q '^GG_S3_ADAPTOR_VERDICT=PASS ' "$f" && { echo "$f"; break; }; done)
VL=$( [[ -n $AV ]] && grep '^GG_S3_ADAPTOR_VERDICT=PASS ' "$AV" | tail -1)
vf() { printf '%s\n' "$VL" | tr ' ' '\n' | sed -n "s/^$1=//p" | head -1; }
G5="$R/build/libGGMetalABI-S3.dylib"; G5SHA=$(vf adaptor_sha); AUUID=$(vf adaptor_uuid)
UT="$R/jurnal/gg_dsc_uuidtext.py"; UTSHA=f0ef7f7c6b0c3e56
OLDAD="$G/GG-E-R7R2R3-NATIVE-BOUNDARY-20261203-182327-65517/libGGMetalABI.dylib"
DYLDSHA=2fc4e0d5fe06b1b3cdbdf9337bc1fe3588f3367a2d22d97bfc99655b587b9d04
PY=/opt/local/bin/python3.14
TOOLS="$RB/gg_r5b_make.py=ae1fe9f2426334d89621cf54148823c5c7064dce1eedeb4be2d419ed8deb6676 $RB/gg_r5b_readback.py=bf14b41edfcbd0bbdeeb58d23e774417e51f447855a1e10d78e91da995531774 $RB/gg_r5b_pack.py=a44a92190c54342e9723cef89eff6f579c7f2644565a5a4da93932aaaa0c1e93 $X42/gg_iss042_exports.py=1b8a8dc543e66f7fd3097bd640dc11626182af610a0bfade80e2926069982d7e $R/tools/gg_s2_exports.py=0ec9df7b02581ad5127618fce2fd50e194f86e960809ce6eee2cffe2997c6f38 $R/tools/gg_s3_exports.py=a9fc71164a47200542267e04b903e4ebd8a3f0fb018c5892269ce8d0743e5c7b $R/tools/gg_s3r2_exports.py=89b30a610c11f94dd7be5af6b5521979a1d2e1b826ac2a7568d0c81409bd988e $R/tools/gg_s3r2_make.py=3887ee7fcd1bb037eef9dd3faa8edbb67c5aabbf6ac0fd584aafedf82bd43439 $R/tools/gg_s3r2_readback.py=39ebe70bc13954fff08fb2f80c5e217d82f4ec464b2f976d3317c8fcc6327b46"
[[ $EUID == 0 ]] && { echo 'Pornește comanda din contul obișnuit (fără sudo); parola se cere o singură dată.'; exit 2; }
if [[ $REIA == 1 ]]; then
  RUN=""; for d in $(ls -td "$R"/run-s3-* 2>/dev/null); do
    [[ -f $d/family/dyld_shared_cache_x86_64 && -f $d/readback.json ]] && /usr/bin/grep -q '"verdict": "PASS"' "$d/readback.json" && { RUN=$d; break; }; done
  [[ -n $RUN ]] || { echo "STOP: nu există o familie S3 construită și verificată PASS de reluat"; exit 1; }
fi
mkdir -p "$R/rapoarte" "$RUN" || { echo "STOP: nu pot crea $RUN"; exit 1; }
exec > >(while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done | tee "$OUT") 2>&1
DEV=""; KA=""; T0=$(date +%s)
curat() { [[ -n $DEV ]] && { /usr/bin/hdiutil detach "$DEV" >/dev/null 2>&1 || /usr/bin/hdiutil detach -force "$DEV" >/dev/null 2>&1; }; [[ -n $KA ]] && kill "$KA" 2>/dev/null; [[ -n ${CP:-} ]] && ssh -O exit -o ControlPath="$CP" x 2>/dev/null; }
trap curat EXIT
fin() { curat; DEV=""; KA=""
  echo "durata: $(( ($(date +%s)-T0)/60 )) min"; echo "GG_S3_CONSTRUIRE=$1"; echo "Raport: $OUT"; echo "Spune-mi „Gata”."; [[ $1 == PASS* ]] && exit 0; exit 1; }
stop() { echo "STOP: $*"; fin "FAIL $*"; }
sha() { /usr/bin/shasum -a 256 "$1" | /usr/bin/cut -d' ' -f1; }
echo "GG_S3_CONSTRUIRE start $(date '+%F %T')  dosar: $RUN"
elibereaza_baza() {  # demontează (forțat; e doar-citire) orice montare rămasă a os.dmg-ului de bază, ca root
  local d n=0
  for d in $(sudo -n /usr/bin/hdiutil info -plist | "$PY" -I -c 'import os,plistlib,sys
want = os.path.realpath(sys.argv[1])
for im in plistlib.loads(sys.stdin.buffer.read()).get("images", []):
    if os.path.realpath(im.get("image-path", "")) == want:
        print(min((e["dev-entry"] for e in im.get("system-entities", []) if "dev-entry" in e), key=len))' "$BASE_DMG"); do
    sudo -n /usr/bin/hdiutil detach -force "$d" >/dev/null 2>&1 && { echo "  montare rămasă a bazei ($d) demontată"; n=$((n+1)); } || stop "nu pot demonta montarea rămasă a bazei ($d)"
  done
  for d in $(/sbin/mount | /usr/bin/awk -v r="$R/run-" -v q="$G/GG-R5B/run-" -v c="$G/GG-R6C/run-" 'index($3, r) == 1 || index($3, q) == 1 || index($3, c) == 1 {print $1}' | /usr/bin/sed -E 's#^(/dev/disk[0-9]+).*#\1#' | /usr/bin/sort -u); do
    sudo -n /usr/bin/hdiutil detach -force "$d" >/dev/null 2>&1 && { echo "  montare rămasă dintr-o rulare GG-R5B/R6C/R6D/R6E/S2 ($d) demontată"; n=$((n+1)); } || stop "nu pot demonta $d (montat într-un dosar run-*)"
  done
  [[ $n == 0 ]] && echo "  baza nu e montată nicăieri ✓"; return 0
}

if [[ $REIA == 1 ]]; then
echo "=== reluare: doar pasul 4 (împachetarea), pe familia deja construită și verificată"
[[ -x $PY ]] || stop "lipsește $PY"
for t in $TOOLS; do f="${t%%=*}"; [[ -f $f && $(sha "$f") == "${t#*=}" ]] || stop "unealta $(basename "$f") lipsește sau diferă"; done
[[ -f $BASE_DMG && $(/usr/bin/stat -f %z "$BASE_DMG") == "$BASE_BYTES" ]] || stop "os.dmg-ul de bază lipsește sau are altă mărime"
[[ ! -f $RUN/pack.json ]] || ! /usr/bin/grep -q '"verdict": "PASS"' "$RUN/pack.json" || stop "familia din $RUN e deja împachetată PASS (pack.json)"
[[ -n $AUUID ]] && /usr/bin/grep -q "$AUUID" "$RUN/readback.json" || stop "familia din $RUN nu e verificată cu adaptorul S3 din ultimul verdict ($AUUID)"
/usr/bin/grep -q '"kind_revision": "r2 (MTLCompiler 32023/32024)"' "$RUN/readback.json" || stop "familia din $RUN nu e verificată de readback-ul S3 r2"
NF=$(/usr/bin/find "$RUN/family" -maxdepth 1 -type f -newer "$RUN/readback.json" | /usr/bin/wc -l | /usr/bin/tr -d ' ')
[[ $NF == 0 ]] || stop "$NF fișiere din familie s-au schimbat după verificare; refă construirea"
echo "  familie: $RUN/family, verificată PASS ($(/usr/bin/sed -n 's/.*"new": "\([0-9a-f]*\)".*/\1/p' "$RUN/readback.json" | /usr/bin/head -1)), neschimbată de atunci ✓"
LIBER=$(/bin/df -g "$G" | /usr/bin/awk 'NR==2{print $4}'); [[ ${LIBER:-0} -ge 40 ]] || stop "spațiu liber $LIBER GB < 40 GB"
echo "  parola de administrator (o singură dată):"
sudo -v -p '  Parola (iMac): ' || stop "parola nu a fost acceptată"
( while kill -0 $$ 2>/dev/null; do sudo -n -v 2>/dev/null; sleep 50; done ) & KA=$!
else

echo "=== 1. intrări"
[[ -x $PY ]] || stop "lipsește $PY"
for t in $TOOLS; do f="${t%%=*}"; [[ -f $f && $(sha "$f") == "${t#*=}" ]] || stop "unealta $(basename "$f") lipsește sau diferă"; done
[[ -f $PRODUCER/tools/shared-cache/make && -d $HOSTT/dyld-toolchain ]] || stop "lipsește producătorul R7R4 sau toolchain-ul lui"
[[ -f $OLD/family/dyld_shared_cache_x86_64 && -f $OLD/Result.json ]] || stop "lipsește familia instalată R7R4R1 (referința)"
[[ -f $PEREF ]] || stop "lipsesc sloturile de referință R7R4 ($PEREF)"
[[ -n $AV && -n $G5SHA && -n $AUUID ]] || stop "nu există un raport GG-S3-Adaptor cu GG_S3_ADAPTOR_VERDICT=PASS (rulează întâi GG-S3-Adaptor)"
[[ -f $G5 && $(sha "$G5") == "$G5SHA" ]] || stop "adaptorul S3 ($G5) lipsește sau diferă de verdictul din $(basename "$AV")"
/usr/bin/codesign --verify --strict "$G5" || stop "semnătura adaptorului S3 nu se verifică"
[[ $(/usr/bin/dwarfdump --uuid "$G5" | /usr/bin/awk '{print $2; exit}') == "$AUUID" ]] || stop "UUID-ul adaptorului S3 nu e $AUUID"
[[ ${AUUID:0:8} != D7513343 && ${AUUID:0:8} != ECA7A4A4 && ${AUUID:0:8} != 41549E3B && ${AUUID:0:8} != 988A1EED && ${AUUID:0:8} != 17B4A9E9 ]] || stop "UUID-ul din verdict e al unui adaptor vechi (G5/GLPIN/R6C/S2), nu al S3"
for x in _gg_native_copy_devices_observer _gg_glpin_pthread_key_create _gg_glpin_pthread_key_delete _gg_native_default_device _gg_native_copy_devices _gg_mtlc_build_request_32023 _gg_mtlc_build_request_32024; do
  /usr/bin/nm -gU "$G5" 2>/dev/null | /usr/bin/grep -q "${x}\$" || stop "adaptorul S3 nu exportă $x"; done
R5G="$R/build/libhao_identity-r5g.dylib"; [[ -f $R5G && $(sha "$R5G") == "$(vf r5g_sha)" ]] || stop "identitatea r5g din verdict lipsește sau diferă (tranzacția are nevoie de ea)"
/usr/bin/perl -0777 -e 'my $h=pack("H*",lc shift); local $/; my $b=<STDIN>; exit(index($b,$h)<0)' "$(echo "$AUUID" | /usr/bin/tr -d '-' | /usr/bin/cut -c1-16)" < "$R5G" || stop "identitatea r5g nu admite UUID-ul S3 $AUUID"
[[ -f $UT && $(sha "$UT" | /usr/bin/cut -c1-16) == "$UTSHA" ]] || stop "unealta uuidtext ($UT) lipsește sau diferă"
[[ -f $OLDAD && -f $BASE_DMG ]] || stop "lipsește adaptorul vechi sau os.dmg-ul Apple de bază"
[[ $(/usr/bin/stat -f %z "$BASE_DMG") == "$BASE_BYTES" ]] || stop "os.dmg-ul de bază are altă mărime"
LIBER=$(/bin/df -g "$G" | /usr/bin/awk 'NR==2{print $4}'); [[ ${LIBER:-0} -ge 80 ]] || stop "spațiu liber $LIBER GB < 80 GB"
echo "  adaptor S3 ${G5SHA:0:8} / $AUUID (din $(basename "$AV")), semnătură OK; identitatea r5g îl admite; producătorul R7R4 și familia instalată prezente; liber ${LIBER} GB"
echo "  parola de administrator (o singură dată; folosită doar la pasul 4, împachetarea):"
sudo -v -p '  Parola (iMac): ' || stop "parola nu a fost acceptată"
( while kill -0 $$ 2>/dev/null; do sudo -n -v 2>/dev/null; sleep 50; done ) & KA=$!
SV="$RUN/system-view"; mkdir -p "$SV/System/Library/CoreServices" "$SV/usr/lib"
[[ -f $SVSRC/System/Library/CoreServices/SystemVersion.plist && -f $SVSRC/usr/lib/dyld ]] || stop "lipsește vederea de sistem a construirii R6D ($SVSRC)"
/bin/cp "$SVSRC/System/Library/CoreServices/SystemVersion.plist" "$SV/System/Library/CoreServices/SystemVersion.plist" || stop "nu pot copia SystemVersion.plist"
/bin/cp "$SVSRC/usr/lib/dyld" "$SV/usr/lib/dyld" || stop "nu pot copia /usr/lib/dyld"
BUILD=$(/usr/bin/plutil -extract ProductBuildVersion raw "$SV/System/Library/CoreServices/SystemVersion.plist" 2>/dev/null)
[[ $BUILD == 26B131 ]] || stop "vederea de sistem R6D raportează build $BUILD, nu 26B131"
D=$(sha "$SV/usr/lib/dyld"); [[ $D == "$DYLDSHA" ]] || stop "dyld din vederea de sistem R6D ($D) diferă de cel de la R7R4 (2fc4e0d5)"
echo "  vederea de sistem din construirea R6D (citită de pe MacBook la 22:51): 26B131, dyld 2fc4e0d5 identic cu R7R4; MacBook-ul nu e necesar"

echo "=== 2. construire (producătorul R7R4, unelte gazdă R7R4 refolosite, + etapa exporturilor S3 r2: S2 neschimbată + libSystem.B 2 noi + MTLCompiler 32023/32024, fără interpunerea WithObserver; ~35 min)"
MNT=$(/usr/bin/mktemp -d /private/tmp/gg-s3-os.XXXXXX) || stop "nu pot crea punctul de montare"
PL=$(/usr/bin/hdiutil attach -readonly -nobrowse -mountpoint "$MNT" -plist "$BASE_DMG") || stop "nu pot monta os.dmg-ul de bază"
DEV=$(printf '%s' "$PL" | /usr/bin/grep -o '/dev/disk[0-9]*' | /usr/bin/head -1)
[[ -f $MNT/System/Library/dyld/dyld_shared_cache_x86_64 ]] || stop "os.dmg-ul de bază nu are cache x86_64"
cat > "$RUN/feature-s3.json" <<J
{"providers": {"gg-metal-abi": "/usr/lib/hao/libGGMetalABI.dylib"},
 "sources": {"gg-metal-abi": {"path": "$G5", "sha256": "$G5SHA"}}}
J
"$PY" -I -B -u "$R/tools/gg_s3r2_make.py" "$X42" "$AUUID" "$RB/gg_r5b_make.py" "$PRODUCER" "$HOSTT" "$RUN/make-adaptari.json" -- \
  --system "$SV" --os "$MNT" --features "$RUN/feature-s3.json" --no-swift-catalog --no-prebuilt-loaders \
  --work "$RUN/work" --output "$RUN/family" --keep-work --developer-build 2>&1 | tee "$RUN/build.log" \
  | /usr/bin/grep --line-buffered -E '^(Read|emit|tables|bootstrap|package|assemble|Rebuild|Finish|no-loaders|GG R5B|GG R6C|GG R6D|GG R6E|GG S2|GG S3|GG ISS042|rebuilt_cache|Traceback)|Error|Refus' \
  | /usr/bin/sed -u 's/^/  /'
RC=${PIPESTATUS[0]}
{ /usr/bin/hdiutil detach "$DEV" >/dev/null 2>&1 || /usr/bin/hdiutil detach -force "$DEV" >/dev/null 2>&1; } && DEV=""
EXL=$(/usr/bin/grep '^GG S3: exporturi redirecționate' "$RUN/build.log" | /usr/bin/tail -1)
for x in _MTLCreateSystemDefaultDevice _MTLCopyAllDevices _pthread_key_create _pthread_key_delete; do
  printf '%s' "$EXL" | /usr/bin/grep -q -- "${x}→" || { [[ $RC == 0 ]] && RC=9; echo "  etapa exporturilor S3 nu a redirecționat $x (linia GG S3 din build.log: ${EXL:-lipsă})"; }; done
NEWL=$(/usr/bin/grep '^GG S3: exporturi noi' "$RUN/build.log" | /usr/bin/tail -1)
for x in _pthread_key_create _pthread_key_delete; do
  printf '%s' "$NEWL" | /usr/bin/grep -q -- "libSystem.B.dylib:${x}→_gg_glpin_${x#_}" || { [[ $RC == 0 ]] && RC=10; echo "  etapa S3 nu a adăugat $x în libSystem.B (linia GG S3 din build.log: ${NEWL:-lipsă})"; }; done
/usr/bin/grep -q '^GG S3: etapa GG-S3-EXPORTS r2' "$RUN/build.log" || { [[ $RC == 0 ]] && RC=7; echo "  driverul S3 r2 nu a rulat (lipsește linia GG S3: etapa GG-S3-EXPORTS r2 din build.log)"; }
for v in 32023 32024; do
  /usr/bin/grep -q "^GG S3: MTLCompiler $v: _MTLCodeGenServiceBuildRequest→_gg_mtlc_build_request_$v + _gg_mtlc_build_request_orig" "$RUN/build.log" || { [[ $RC == 0 ]] && RC=11; echo "  etapa S3 r2 nu a redirecționat MTLCompiler $v (lipsește linia GG S3: MTLCompiler $v din build.log)"; }; done
/usr/bin/grep -q '^GG S3: interpunerea _MTLCopyAllDevicesWithObserver scoasă' "$RUN/build.log" || { [[ $RC == 0 ]] && RC=6; echo "  interpunerea WithObserver nu a fost scoasă (lipsește linia GG S3 din build.log)"; }
printf '%s' "$EXL" | /usr/bin/grep -q WithObserver && { [[ $RC == 0 ]] && RC=8; echo "  _MTLCopyAllDevicesWithObserver apare redirecționat (nu trebuie)"; }
[[ $RC == 0 && -f $RUN/family/dyld_shared_cache_x86_64 ]] || { /usr/bin/tail -25 "$RUN/build.log" | /usr/bin/sed 's/^/  | /'; stop "construirea a eșuat (rc=$RC), vezi $RUN/build.log"; }
echo "  familie: $(ls "$RUN/family" | /usr/bin/wc -l | /usr/bin/tr -d ' ') fișiere; $(( ($(date +%s)-T0)/60 )) min de la start"

echo "=== 3. verificarea familiei noi față de cea de referință (R7R4R1) + exporturile (Metal 2, libsystem_pthread 2, libSystem.B 2 noi, MTLCompiler 32023/32024) + sloturile de interpunere (exact cele 24 R7R4)"
"$PY" -I -B "$R/tools/gg_s3r2_readback.py" "$RB/gg_r5b_readback.py" "$X42" "$PRODUCER" "$AUUID" \
  "$RUN/family" "$OLD/family" "$OLD/Result.json" "$G5" "$OLDAD" "$RUN/readback.json" \
  "$RUN/work/build/patch/patch/pointer-edits.json" "$PEREF" \
  | /usr/bin/sed 's/^/  /'
[[ ${PIPESTATUS[0]} == 0 ]] || stop "verificarea familiei a eșuat (vezi $RUN/readback.json)"
S2F="$R/run-s2-20261209-204231/family"
"$PY" -I -c 'import struct,sys
def ids(d):
    h = open(d + "/dyld_shared_cache_x86_64", "rb").read(0x400); off, n = struct.unpack_from("<II", h, 392)
    m = open(d + "/dyld_shared_cache_x86_64", "rb"); m.seek(off); raw = m.read(56 * n)
    out = {"dyld_shared_cache_x86_64": h[88:104].hex()}
    for i in range(n):
        suf = raw[56 * i + 24:56 * i + 56].split(b"\0")[0].decode() or ".%02d" % (i + 1)
        out["dyld_shared_cache_x86_64" + suf] = raw[56 * i:56 * i + 16].hex()
    return out
a, b = ids(sys.argv[1]), ids(sys.argv[2]); diff = sorted(k for k in a if a.get(k) != b.get(k))
print("  față de S2 instalat (537ae900): %d fișiere cache diferite: %s; identice: %d" % (len(diff), " ".join(diff), len(a) - len(diff)))' "$RUN/family" "$S2F" 2>&1 || echo "  (comparația cu S2 nu s-a putut face; informativ)"
CUN=$("$PY" -I -c 'import sys; print(open(sys.argv[1], "rb").read(104)[88:104].hex().upper())' "$RUN/family/dyld_shared_cache_x86_64")
mkdir -p "$RUN/dsc" && "$PY" -I "$UT" gen "$RUN/family/dyld_shared_cache_x86_64" "$RUN/dsc/$CUN" > "$RUN/dsc/gen.txt" 2>&1 \
  && "$PY" -I "$UT" verify "$RUN/family/dyld_shared_cache_x86_64" "$RUN/dsc/$CUN" > "$RUN/dsc/verify.txt" 2>&1 && /usr/bin/grep -q 'verify .*: PASS' "$RUN/dsc/verify.txt" \
  && echo "  uuidtext (GG-ISS-057): $RUN/dsc/$CUN $(/usr/bin/stat -f %z "$RUN/dsc/$CUN") B, sha $(sha "$RUN/dsc/$CUN" | /usr/bin/cut -c1-16), verificat față de familie (se instalează în GG-S3-Dupa)" \
  || stop "fișierul uuidtext al cache-ului nou nu s-a generat sau nu se verifică (vezi $RUN/dsc)"

fi

echo "=== 4. os.dmg nou, sigilat (root; ~12 min) + verificare + SHA-256"
sudo -n true 2>/dev/null || sudo -v -p '  Parola (iMac) din nou: ' || stop "parola nu a fost acceptată"
for INC in 1 2; do   # a doua încercare numai dacă hdiutil a găsit o imagine ocupată
  elibereaza_baza
  STAGE="/private/var/tmp/gg-s3-pack-$TS-$INC"     # montările împachetării, în afara dosarului Golden
  sudo -n "$PY" -I -B -u "$RB/gg_r5b_pack.py" "$PRODUCER" "$BASE_DMG" "$RUN/family" "$STAGE" "$RUN/pack.json" 2>&1 \
    | /usr/bin/sed -u 's/^/  /' | /usr/bin/tee "/tmp/gg-s3-pack-$$.log"
  RCP=${PIPESTATUS[0]}
  [[ $RCP == 0 ]] && break
  if [[ $INC == 1 ]] && /usr/bin/grep -q -E 'Resursă ocupată|Resource busy|resource busy' "/tmp/gg-s3-pack-$$.log"; then
    echo "  hdiutil: imagine ocupată; eliberez montările și reîncerc o dată"; sleep 5
  else break; fi
done
rm -f "/tmp/gg-s3-pack-$$.log"
[[ $RCP == 0 ]] || stop "împachetarea a eșuat (vezi $RUN/pack.json și raportul)"
sudo -n /bin/mv "$STAGE/os.dmg" "$RUN/os.dmg" || stop "nu pot muta os.dmg în $RUN"
sudo -n "$PY" -I -c 'import json,os,sys
p, new = sys.argv[1], sys.argv[2]; d = json.load(open(p))
assert os.path.getsize(new) == d["os_dmg"]["bytes"]
d["os_dmg"]["path"] = new; d["os_dmg"]["mutat_din"] = sys.argv[3]
open(p, "w").write(json.dumps(d, indent=2, sort_keys=True) + "\n")' "$RUN/pack.json" "$RUN/os.dmg" "$STAGE/os.dmg" || stop "nu pot actualiza pack.json"
jv() { "$PY" -I -c 'import json,sys; d=json.load(open(sys.argv[1]))
for k in sys.argv[2].split("."): d=d[k]
print(d)' "$1" "$2" 2>/dev/null; }
OSHA=$(jv "$RUN/pack.json" os_dmg.sha256); OBYTES=$(jv "$RUN/pack.json" os_dmg.bytes); UUIDC=$(jv "$RUN/readback.json" cache_uuid.new)
echo "  os.dmg nou: $RUN/os.dmg  $OBYTES B  sha256 $OSHA"
echo "  cache UUID nou: $UUIDC; adaptor în cache: S3 $AUUID (o singură instanță); MTLCreateSystemDefaultDevice + MTLCopyAllDevices → adaptor; libSystem.B: pthread_key_create/_delete NOI → garda GL; MTLCompiler 32023/32024: MTLCodeGenServiceBuildRequest → garda compilatorului (+ originalul exportat); libsystem_pthread ca în S2 (inert); WithObserver neredirecționat și neinterpus (24 de sloturi = R7R4)"
fin "PASS os.dmg=$OSHA bytes=$OBYTES"

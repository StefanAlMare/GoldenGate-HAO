#!/bin/bash
# GG-R6E-Construire — ieșirea din regresia R6C/R6D (09.12.2026): același cache x86_64 ca R6D (adaptorul R6C ea40049d / 41549E3B,
#   exporturile Metal MTLCreateSystemDefaultDevice + MTLCopyAllDevices → adaptor, WithObserver neredirecționat în trie), PLUS fără
#   INTERPUNEREA _MTLCopyAllDevicesWithObserver: R6C și R6D aveau 28 de sloturi de interpunere în cache (cele 24 de referință R7R4
#   + 4 sloturi GOT WithObserver → învelișul cu variabile __thread → _tlv_bootstrap_error în VideoToolbox: fundal gri, cameră,
#   FaceTime). R6E cere EXACT cele 24 de referință (pointer-edits.json = R7R4) și cele 4 sloturi GOT identice octet cu octet.
# Adaptorul binar și identitatea r5e NESCHIMBATE; snapshotul 46C43500 neatins (instalarea R6E schimbă doar perechea Cryptex).
# Rulează pe iMac, din contul obișnuit. Parola iMac-ului se cere O DATĂ (doar pasul 4 rulează ca root). MacBook-ul NU e necesar:
# SystemVersion.plist și /usr/lib/dyld se iau din construirea R6D (run-r6d-20261208-225146/system-view, citite de pe MacBook la
# 22:51; build 26B131 și dyld 2fc4e0d5 reverificate aici).
# NU atinge discul MacBook-ului, Preboot, EFI, OCLP, PSP. Scrie doar în ~/Desktop/Golden/GG-R6C/run-r6e-<ora> și GG-R6C/rapoarte.
# Fără instalare (aceea e GG-R6E-Instalare). Pași: 1 intrări · 2 construire (~35 min) · 3 verificarea familiei (~5 min)
#   · 4 os.dmg sigilat (root, ~12 min). Linia finală: GG_R6E_CONSTRUIRE=PASS|FAIL.
# --reia: reia DOAR pasul 4 (împachetarea) pe ultima familie R6E construită și verificată PASS.
set -u
G="$HOME/Desktop/Golden"; R="$G/GG-R6C"; RB="$G/GG-R5B/tools"; X42="$G/GG-ISS042-R1/tools"; TS=$(date +%Y%m%d-%H%M%S); RUN="$R/run-r6e-$TS"
OUT="$R/rapoarte/Construire-R6E-$TS.txt"; REIA=0; [[ ${1:-} == --reia ]] && { REIA=1; shift; }; T="${1:-}"
P7="$G/GG-E-R7R4-LOCAL-CACHE-BUILD-20261203-194509-66656"; PRODUCER="$P7/producer"; HOSTT="$P7/host-tools"
OLD="$G/GG-E-R7R4R1-ASSEMBLY-RESUME-20261203-201331-67868"
PEREF="$P7/work/build/patch/patch/pointer-edits.json"; SVSRC="$R/run-r6d-20261208-225146/system-view"
BASE_DMG="$G/GoldenGate-BuildE-R0/R4-Foundation-20261202-163619-46466/cryptex-cache/in/b9ec002b5e7ead9aab4e8b0b/os.dmg"
BASE_BYTES=14295236608
AV=$(ls -t "$R"/rapoarte/R6C-Adaptor-*.txt 2>/dev/null | while read -r f; do grep -q '^GG_R6C_ADAPTOR_VERDICT=PASS ' "$f" && { echo "$f"; break; }; done)
VL=$( [[ -n $AV ]] && grep '^GG_R6C_ADAPTOR_VERDICT=PASS ' "$AV" | tail -1)
vf() { printf '%s\n' "$VL" | tr ' ' '\n' | sed -n "s/^$1=//p" | head -1; }
G5=$(vf adaptor_path); G5SHA=$(vf adaptor_sha); AUUID=$(vf adaptor_uuid)
OLDAD="$G/GG-E-R7R2R3-NATIVE-BOUNDARY-20261203-182327-65517/libGGMetalABI.dylib"
DYLDSHA=2fc4e0d5fe06b1b3cdbdf9337bc1fe3588f3367a2d22d97bfc99655b587b9d04
PY=/opt/local/bin/python3.14
TOOLS="$RB/gg_r5b_make.py=ae1fe9f2426334d89621cf54148823c5c7064dce1eedeb4be2d419ed8deb6676 $RB/gg_r5b_readback.py=bf14b41edfcbd0bbdeeb58d23e774417e51f447855a1e10d78e91da995531774 $RB/gg_r5b_pack.py=a44a92190c54342e9723cef89eff6f579c7f2644565a5a4da93932aaaa0c1e93 $X42/gg_iss042_exports.py=1b8a8dc543e66f7fd3097bd640dc11626182af610a0bfade80e2926069982d7e $R/tools/gg_r6e_make.py=fc22fa335b873d60fc7aafbcd02926287e6192dd12fe9c3f1afff30e72603b36 $R/tools/gg_r6e_readback.py=42eb40be7c9d3540972fcda05dd6953f6a536ff2856cb3e4d56f4ab5b477de54"
[[ $EUID == 0 ]] && { echo 'Pornește comanda din contul obișnuit (fără sudo); parola se cere o singură dată.'; exit 2; }
if [[ $REIA == 1 ]]; then
  RUN=""; for d in $(ls -td "$R"/run-r6e-* 2>/dev/null); do
    [[ -f $d/family/dyld_shared_cache_x86_64 && -f $d/readback.json ]] && /usr/bin/grep -q '"verdict": "PASS"' "$d/readback.json" && { RUN=$d; break; }; done
  [[ -n $RUN ]] || { echo "STOP: nu există o familie R6E construită și verificată PASS de reluat"; exit 1; }
fi
mkdir -p "$R/rapoarte" "$RUN" || { echo "STOP: nu pot crea $RUN"; exit 1; }
exec > >(while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done | tee "$OUT") 2>&1
DEV=""; KA=""; T0=$(date +%s)
curat() { [[ -n $DEV ]] && { /usr/bin/hdiutil detach "$DEV" >/dev/null 2>&1 || /usr/bin/hdiutil detach -force "$DEV" >/dev/null 2>&1; }; [[ -n $KA ]] && kill "$KA" 2>/dev/null; [[ -n ${CP:-} ]] && ssh -O exit -o ControlPath="$CP" x 2>/dev/null; }
trap curat EXIT
fin() { curat; DEV=""; KA=""
  echo "durata: $(( ($(date +%s)-T0)/60 )) min"; echo "GG_R6E_CONSTRUIRE=$1"; echo "Raport: $OUT"; echo "Spune-mi „Gata”."; [[ $1 == PASS* ]] && exit 0; exit 1; }
stop() { echo "STOP: $*"; fin "FAIL $*"; }
sha() { /usr/bin/shasum -a 256 "$1" | /usr/bin/cut -d' ' -f1; }
echo "GG_R6E_CONSTRUIRE start $(date '+%F %T')  dosar: $RUN"
elibereaza_baza() {  # demontează (forțat; e doar-citire) orice montare rămasă a os.dmg-ului de bază, ca root
  local d n=0
  for d in $(sudo -n /usr/bin/hdiutil info -plist | "$PY" -I -c 'import os,plistlib,sys
want = os.path.realpath(sys.argv[1])
for im in plistlib.loads(sys.stdin.buffer.read()).get("images", []):
    if os.path.realpath(im.get("image-path", "")) == want:
        print(min((e["dev-entry"] for e in im.get("system-entities", []) if "dev-entry" in e), key=len))' "$BASE_DMG"); do
    sudo -n /usr/bin/hdiutil detach -force "$d" >/dev/null 2>&1 && { echo "  montare rămasă a bazei ($d) demontată"; n=$((n+1)); } || stop "nu pot demonta montarea rămasă a bazei ($d)"
  done
  for d in $(/sbin/mount | /usr/bin/awk -v r="$R/run-" -v q="$G/GG-R5B/run-" 'index($3, r) == 1 || index($3, q) == 1 {print $1}' | /usr/bin/sed -E 's#^(/dev/disk[0-9]+).*#\1#' | /usr/bin/sort -u); do
    sudo -n /usr/bin/hdiutil detach -force "$d" >/dev/null 2>&1 && { echo "  montare rămasă dintr-o rulare GG-R5B/R6C/R6D/R6E ($d) demontată"; n=$((n+1)); } || stop "nu pot demonta $d (montat într-un dosar run-*)"
  done
  [[ $n == 0 ]] && echo "  baza nu e montată nicăieri ✓"; return 0
}

if [[ $REIA == 1 ]]; then
echo "=== reluare: doar pasul 4 (împachetarea), pe familia deja construită și verificată"
[[ -x $PY ]] || stop "lipsește $PY"
for t in $TOOLS; do f="${t%%=*}"; [[ -f $f && $(sha "$f") == "${t#*=}" ]] || stop "unealta $(basename "$f") lipsește sau diferă"; done
[[ -f $BASE_DMG && $(/usr/bin/stat -f %z "$BASE_DMG") == "$BASE_BYTES" ]] || stop "os.dmg-ul de bază lipsește sau are altă mărime"
[[ ! -f $RUN/pack.json ]] || ! /usr/bin/grep -q '"verdict": "PASS"' "$RUN/pack.json" || stop "familia din $RUN e deja împachetată PASS (pack.json)"
[[ -n $AUUID ]] && /usr/bin/grep -q "$AUUID" "$RUN/readback.json" || stop "familia din $RUN nu e verificată cu adaptorul R6C din ultimul verdict ($AUUID)"
/usr/bin/grep -q '"kind": "GG-R6E/family-readback"' "$RUN/readback.json" || stop "familia din $RUN nu e verificată de readback-ul R6E"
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
[[ -n $AV && -n $G5 && -n $G5SHA && -n $AUUID ]] || stop "nu există un raport GG-R6C-Adaptor cu GG_R6C_ADAPTOR_VERDICT=PASS (rulează întâi GG-R6C-Adaptor)"
[[ -f $G5 && $(sha "$G5") == "$G5SHA" ]] || stop "adaptorul R6C ($G5) lipsește sau diferă de verdictul din $(basename "$AV")"
/usr/bin/codesign --verify --strict "$G5" || stop "semnătura adaptorului R6C nu se verifică"
[[ $(/usr/bin/dwarfdump --uuid "$G5" | /usr/bin/awk '{print $2; exit}') == "$AUUID" ]] || stop "UUID-ul adaptorului R6C nu e $AUUID"
[[ ${AUUID:0:8} != D7513343 && ${AUUID:0:8} != ECA7A4A4 ]] || stop "UUID-ul din verdict e al G5/GLPIN, nu al R6C"
[[ $AUUID == 41549E3B-0827-3DEF-97D0-D34DD7CA1F39 && ${G5SHA:0:8} == ea40049d ]] || stop "adaptorul din ultimul verdict ($AUUID ${G5SHA:0:8}) nu e cel instalat la R6C (41549E3B / ea40049d), pe care îl admite identitatea r5e"
/usr/bin/nm -gU "$G5" 2>/dev/null | /usr/bin/grep -q '_gg_native_copy_devices_observer$' || stop "adaptorul R6C nu exportă _gg_native_copy_devices_observer"
[[ -f $OLDAD && -f $BASE_DMG ]] || stop "lipsește adaptorul vechi sau os.dmg-ul Apple de bază"
[[ $(/usr/bin/stat -f %z "$BASE_DMG") == "$BASE_BYTES" ]] || stop "os.dmg-ul de bază are altă mărime"
LIBER=$(/bin/df -g "$G" | /usr/bin/awk 'NR==2{print $4}'); [[ ${LIBER:-0} -ge 80 ]] || stop "spațiu liber $LIBER GB < 80 GB"
echo "  adaptor R6C ${G5SHA:0:8} / $AUUID (din $(basename "$AV")), semnătură OK; producătorul R7R4 și familia instalată prezente; liber ${LIBER} GB"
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

echo "=== 2. construire (producătorul R7R4, unelte gazdă R7R4 refolosite, + etapa NATIVE-EXPORTS FĂRĂ WithObserver, fără interpunerea WithObserver; ~35 min)"
MNT=$(/usr/bin/mktemp -d /private/tmp/gg-r6e-os.XXXXXX) || stop "nu pot crea punctul de montare"
PL=$(/usr/bin/hdiutil attach -readonly -nobrowse -mountpoint "$MNT" -plist "$BASE_DMG") || stop "nu pot monta os.dmg-ul de bază"
DEV=$(printf '%s' "$PL" | /usr/bin/grep -o '/dev/disk[0-9]*' | /usr/bin/head -1)
[[ -f $MNT/System/Library/dyld/dyld_shared_cache_x86_64 ]] || stop "os.dmg-ul de bază nu are cache x86_64"
cat > "$RUN/feature-r6e.json" <<J
{"providers": {"gg-metal-abi": "/usr/lib/hao/libGGMetalABI.dylib"},
 "sources": {"gg-metal-abi": {"path": "$G5", "sha256": "$G5SHA"}}}
J
"$PY" -I -B -u "$R/tools/gg_r6e_make.py" "$X42" "$AUUID" "$RB/gg_r5b_make.py" "$PRODUCER" "$HOSTT" "$RUN/make-adaptari.json" -- \
  --system "$SV" --os "$MNT" --features "$RUN/feature-r6e.json" --no-swift-catalog --no-prebuilt-loaders \
  --work "$RUN/work" --output "$RUN/family" --keep-work --developer-build 2>&1 | tee "$RUN/build.log" \
  | /usr/bin/grep --line-buffered -E '^(Read|emit|tables|bootstrap|package|assemble|Rebuild|Finish|no-loaders|GG R5B|GG R6C|GG R6D|GG R6E|GG ISS042|rebuilt_cache|Traceback)|Error|Refus' \
  | /usr/bin/sed -u 's/^/  /'
RC=${PIPESTATUS[0]}
{ /usr/bin/hdiutil detach "$DEV" >/dev/null 2>&1 || /usr/bin/hdiutil detach -force "$DEV" >/dev/null 2>&1; } && DEV=""
/usr/bin/grep -q '^GG ISS042: exporturi Metal redirecționate' "$RUN/build.log" || { [[ $RC == 0 ]] && RC=9; echo "  etapa NATIVE-EXPORTS nu a rulat (lipsește linia GG ISS042 din build.log)"; }
/usr/bin/grep -q '^GG R6E: etapa GG-ISS042 FĂRĂ _MTLCopyAllDevicesWithObserver' "$RUN/build.log" || { [[ $RC == 0 ]] && RC=7; echo "  driverul R6E nu a rulat (lipsește linia GG R6E din build.log)"; }
/usr/bin/grep -q '^GG R6E: interpunerea _MTLCopyAllDevicesWithObserver scoasă' "$RUN/build.log" || { [[ $RC == 0 ]] && RC=6; echo "  interpunerea WithObserver nu a fost scoasă (lipsește linia GG R6E din build.log)"; }
/usr/bin/grep '^GG ISS042: exporturi Metal redirecționate' "$RUN/build.log" | /usr/bin/grep -q WithObserver && { [[ $RC == 0 ]] && RC=8; echo "  _MTLCopyAllDevicesWithObserver apare redirecționat în build.log (R6D nu trebuie să-l redirecționeze)"; }
[[ $RC == 0 && -f $RUN/family/dyld_shared_cache_x86_64 ]] || { /usr/bin/tail -25 "$RUN/build.log" | /usr/bin/sed 's/^/  | /'; stop "construirea a eșuat (rc=$RC), vezi $RUN/build.log"; }
echo "  familie: $(ls "$RUN/family" | /usr/bin/wc -l | /usr/bin/tr -d ' ') fișiere; $(( ($(date +%s)-T0)/60 )) min de la start"

echo "=== 3. verificarea familiei noi față de cea instalată (R7R4R1) + exporturile Metal (exact 2) + sloturile de interpunere (exact cele 24 R7R4)"
"$PY" -I -B "$R/tools/gg_r6e_readback.py" "$RB/gg_r5b_readback.py" "$X42" "$PRODUCER" "$AUUID" \
  "$RUN/family" "$OLD/family" "$OLD/Result.json" "$G5" "$OLDAD" "$RUN/readback.json" \
  "$RUN/work/build/patch/patch/pointer-edits.json" "$PEREF" \
  | /usr/bin/sed 's/^/  /'
[[ ${PIPESTATUS[0]} == 0 ]] || stop "verificarea familiei a eșuat (vezi $RUN/readback.json)"

fi

echo "=== 4. os.dmg nou, sigilat (root; ~12 min) + verificare + SHA-256"
sudo -n true 2>/dev/null || sudo -v -p '  Parola (iMac) din nou: ' || stop "parola nu a fost acceptată"
for INC in 1 2; do   # a doua încercare numai dacă hdiutil a găsit o imagine ocupată
  elibereaza_baza
  STAGE="/private/var/tmp/gg-r6e-pack-$TS-$INC"     # montările împachetării, în afara dosarului Golden
  sudo -n "$PY" -I -B -u "$RB/gg_r5b_pack.py" "$PRODUCER" "$BASE_DMG" "$RUN/family" "$STAGE" "$RUN/pack.json" 2>&1 \
    | /usr/bin/sed -u 's/^/  /' | /usr/bin/tee "/tmp/gg-r6e-pack-$$.log"
  RCP=${PIPESTATUS[0]}
  [[ $RCP == 0 ]] && break
  if [[ $INC == 1 ]] && /usr/bin/grep -q -E 'Resursă ocupată|Resource busy|resource busy' "/tmp/gg-r6e-pack-$$.log"; then
    echo "  hdiutil: imagine ocupată; eliberez montările și reîncerc o dată"; sleep 5
  else break; fi
done
rm -f "/tmp/gg-r6e-pack-$$.log"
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
echo "  cache UUID nou: $UUIDC; adaptor în cache: R6C $AUUID (o singură instanță); MTLCreateSystemDefaultDevice + MTLCopyAllDevices → adaptor; WithObserver neredirecționat și neinterpus (24 de sloturi = R7R4)"
fin "PASS os.dmg=$OSHA bytes=$OBYTES"

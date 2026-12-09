#!/bin/bash
# GG-R5B-Construire — ruta B pentru Safari → Configurări (GG-ISS-024), fără regresia GG-ISS-050.
# Construiește cache-ul x86_64 al Cryptex-ului cu adaptorul G5 (ef4b6ba1, UUID D7513343) ÎN LOCUL adaptorului
# din cache (529818a7, UUID BAC8CC00): o singură instanță, pe drumul nativ și pe cel HAO.
# Rulează pe iMac, din contul obișnuit. Parola de administrator se cere O DATĂ, la început (doar pasul 4 rulează
# ca root). MacBook-ul rămâne pornit și liber: de pe el se citesc prin SSH 2 fișiere Apple
# (SystemVersion.plist, /usr/lib/dyld), fără sudo și fără scriere. NU atinge discul MacBook-ului, Preboot, EFI,
# OCLP, PSP. Scrie doar în ~/Desktop/Golden/GG-R5B/run-<ora> și GG-R5B/rapoarte. Fără instalare (aceea e separată).
# Pași: 1 intrări · 2 construire (producătorul R7R4 cc58e60b, neschimbat, + normalizarea R7R4R1, ~35 min)
#       3 verificarea familiei noi față de cea instalată (~5 min) · 4 os.dmg sigilat (root, ~40 min)
#       5 verificarea os.dmg + SHA-256 (în pasul 4). Linia finală: GG_R5B_CONSTRUIRE=PASS|FAIL.
# --reia: reia DOAR pasul 4 (împachetarea) pe ultima familie construită și verificată PASS (readback.json), fără MacBook.
# r2 (08.12 18:20): montările imaginilor stau în /private/tmp și /private/var/tmp, în afara dosarului Golden; demontare
#   cu -force; înainte de împachetare se eliberează orice montare rămasă a os.dmg-ului de bază (cauza FAIL-ului din 18:07:
#   „hdiutil: attach failed - Resursă ocupată”, baza era încă montată din pasul 2). os.dmg-ul final ajunge în run-<ora>/os.dmg.
set -u
G="$HOME/Desktop/Golden"; R="$G/GG-R5B"; TS=$(date +%Y%m%d-%H%M%S); RUN="$R/run-$TS"
OUT="$R/rapoarte/Construire-$TS.txt"; REIA=0; [[ ${1:-} == --reia ]] && { REIA=1; shift; }; T="${1:-}"
P7="$G/GG-E-R7R4-LOCAL-CACHE-BUILD-20261203-194509-66656"; PRODUCER="$P7/producer"; HOSTT="$P7/host-tools"
OLD="$G/GG-E-R7R4R1-ASSEMBLY-RESUME-20261203-201331-67868"
BASE_DMG="$G/GoldenGate-BuildE-R0/R4-Foundation-20261202-163619-46466/cryptex-cache/in/b9ec002b5e7ead9aab4e8b0b/os.dmg"
BASE_BYTES=14295236608
G5="$G/GG-METAL-ADAPTER-R1/build/libGGMetalABI-ADAPTER-R1.dylib"
G5SHA=ef4b6ba19fb0be39485532951c89fe069c17e5ff4b52a2e829678fb313ffd2ca
OLDAD="$G/GG-E-R7R2R3-NATIVE-BOUNDARY-20261203-182327-65517/libGGMetalABI.dylib"
DYLDSHA=2fc4e0d5fe06b1b3cdbdf9337bc1fe3588f3367a2d22d97bfc99655b587b9d04
PY=/opt/local/bin/python3.14
TOOLS="gg_r5b_make.py=ae1fe9f2426334d89621cf54148823c5c7064dce1eedeb4be2d419ed8deb6676 gg_r5b_readback.py=bf14b41edfcbd0bbdeeb58d23e774417e51f447855a1e10d78e91da995531774 gg_r5b_pack.py=a44a92190c54342e9723cef89eff6f579c7f2644565a5a4da93932aaaa0c1e93"
[[ $EUID == 0 ]] && { echo 'Pornește comanda din contul obișnuit (fără sudo); parola se cere o singură dată.'; exit 2; }
if [[ $REIA == 1 ]]; then
  RUN=""; for d in $(ls -td "$R"/run-* 2>/dev/null); do
    [[ -f $d/family/dyld_shared_cache_x86_64 && -f $d/readback.json ]] && /usr/bin/grep -q '"verdict": "PASS"' "$d/readback.json" && { RUN=$d; break; }; done
  [[ -n $RUN ]] || { echo "STOP: nu există o familie construită și verificată PASS de reluat"; exit 1; }
fi
mkdir -p "$R/rapoarte" "$RUN" || { echo "STOP: nu pot crea $RUN"; exit 1; }
exec > >(while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done | tee "$OUT") 2>&1
DEV=""; KA=""; T0=$(date +%s)
curat() { [[ -n $DEV ]] && { /usr/bin/hdiutil detach "$DEV" >/dev/null 2>&1 || /usr/bin/hdiutil detach -force "$DEV" >/dev/null 2>&1; }; [[ -n $KA ]] && kill "$KA" 2>/dev/null; [[ -n ${CP:-} ]] && ssh -O exit -o ControlPath="$CP" x 2>/dev/null; }
trap curat EXIT
fin() { curat; DEV=""; KA=""
  echo "durata: $(( ($(date +%s)-T0)/60 )) min"; echo "GG_R5B_CONSTRUIRE=$1"; echo "Raport: $OUT"; [[ $1 == PASS* ]] && exit 0; exit 1; }
stop() { echo "STOP: $*"; fin "FAIL $*"; }
sha() { /usr/bin/shasum -a 256 "$1" | /usr/bin/cut -d' ' -f1; }
echo "GG_R5B_CONSTRUIRE start $(date '+%F %T')  dosar: $RUN"
elibereaza_baza() {  # demontează (forțat; e doar-citire) orice montare rămasă a os.dmg-ului de bază, ca root
  local d n=0
  for d in $(sudo -n /usr/bin/hdiutil info -plist | "$PY" -I -c 'import os,plistlib,sys
want = os.path.realpath(sys.argv[1])
for im in plistlib.loads(sys.stdin.buffer.read()).get("images", []):
    if os.path.realpath(im.get("image-path", "")) == want:
        print(min((e["dev-entry"] for e in im.get("system-entities", []) if "dev-entry" in e), key=len))' "$BASE_DMG"); do
    sudo -n /usr/bin/hdiutil detach -force "$d" >/dev/null 2>&1 && { echo "  montare rămasă a bazei ($d) demontată"; n=$((n+1)); } || stop "nu pot demonta montarea rămasă a bazei ($d)"
  done
  for d in $(/sbin/mount | /usr/bin/awk -v r="$R/run-" 'index($3, r) == 1 {print $1}' | /usr/bin/sed -E 's#^(/dev/disk[0-9]+).*#\1#' | /usr/bin/sort -u); do
    sudo -n /usr/bin/hdiutil detach -force "$d" >/dev/null 2>&1 && { echo "  montare rămasă dintr-o rulare GG-R5B ($d) demontată"; n=$((n+1)); } || stop "nu pot demonta $d (montat într-un dosar run-*)"
  done
  [[ $n == 0 ]] && echo "  baza nu e montată nicăieri ✓"; return 0
}

if [[ $REIA == 1 ]]; then
echo "=== reluare: doar pasul 4 (împachetarea), pe familia deja construită și verificată"
[[ -x $PY ]] || stop "lipsește $PY"
for t in $TOOLS; do f="$R/tools/${t%%=*}"; [[ -f $f && $(sha "$f") == "${t#*=}" ]] || stop "unealta ${t%%=*} lipsește sau diferă"; done
[[ -f $BASE_DMG && $(/usr/bin/stat -f %z "$BASE_DMG") == "$BASE_BYTES" ]] || stop "os.dmg-ul de bază lipsește sau are altă mărime"
[[ ! -f $RUN/pack.json ]] || ! /usr/bin/grep -q '"verdict": "PASS"' "$RUN/pack.json" || stop "familia din $RUN e deja împachetată PASS (pack.json)"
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
for t in $TOOLS; do f="$R/tools/${t%%=*}"; [[ -f $f && $(sha "$f") == "${t#*=}" ]] || stop "unealta ${t%%=*} lipsește sau diferă"; done
[[ -f $PRODUCER/tools/shared-cache/make && -d $HOSTT/dyld-toolchain ]] || stop "lipsește producătorul R7R4 sau toolchain-ul lui"
[[ -f $OLD/family/dyld_shared_cache_x86_64 && -f $OLD/Result.json ]] || stop "lipsește familia instalată R7R4R1 (referința)"
[[ -f $G5 && $(sha "$G5") == "$G5SHA" ]] || stop "adaptorul G5 lipsește sau diferă de ef4b6ba1"
/usr/bin/codesign --verify --strict "$G5" || stop "semnătura G5 nu se verifică"
/usr/bin/dwarfdump --uuid "$G5" | /usr/bin/grep -q 'D7513343' || stop "UUID-ul G5 nu e D7513343"
[[ -f $OLDAD && -f $BASE_DMG ]] || stop "lipsește adaptorul vechi sau os.dmg-ul Apple de bază"
[[ $(/usr/bin/stat -f %z "$BASE_DMG") == "$BASE_BYTES" ]] || stop "os.dmg-ul de bază are altă mărime"
LIBER=$(/bin/df -g "$G" | /usr/bin/awk 'NR==2{print $4}'); [[ ${LIBER:-0} -ge 80 ]] || stop "spațiu liber $LIBER GB < 80 GB"
echo "  G5 ef4b6ba1 / D7513343, semnătură OK; producătorul R7R4 și familia instalată prezente; liber ${LIBER} GB"
echo "  parola de administrator (o singură dată; folosită doar la pasul 4, împachetarea):"
sudo -v -p '  Parola (iMac): ' || stop "parola nu a fost acceptată"
( while kill -0 $$ 2>/dev/null; do sudo -n -v 2>/dev/null; sleep 50; done ) & KA=$!
. "$G/GG-RETEA/gg-macbook.sh" || stop "lipsește GG-RETEA/gg-macbook.sh"; GG_MB_ORA=0
gg_mb_gaseste "$T" || stop "MacBook-ul nu e găsit (trebuie pornit, cu Login la distanță)"
CP="/tmp/gg-r5b-$$"
SSH=(ssh -o ConnectTimeout=30 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=2m "${GG_MB_SSHID[@]}" "$GG_MB_TINTA")
"${SSH[@]}" true || stop "MacBook-ul nu răspunde prin SSH la $GG_MB_TINTA"
gg_mb_noteaza "$("${SSH[@]}" 'scutil --get LocalHostName' 2>/dev/null)"
SV="$RUN/system-view"; mkdir -p "$SV/System/Library/CoreServices" "$SV/usr/lib"
"${SSH[@]}" 'cat /System/Library/CoreServices/SystemVersion.plist' > "$SV/System/Library/CoreServices/SystemVersion.plist" || stop "nu pot citi SystemVersion.plist de pe MacBook"
"${SSH[@]}" 'cat /usr/lib/dyld' > "$SV/usr/lib/dyld" || stop "nu pot citi /usr/lib/dyld de pe MacBook"
ssh -O exit -o ControlPath="$CP" x 2>/dev/null; CP=""
BUILD=$(/usr/bin/plutil -extract ProductBuildVersion raw "$SV/System/Library/CoreServices/SystemVersion.plist" 2>/dev/null)
[[ $BUILD == 26B131 ]] || stop "MacBook-ul raportează build $BUILD, nu 26B131"
D=$(sha "$SV/usr/lib/dyld"); [[ $D == "$DYLDSHA" ]] || stop "dyld de pe MacBook ($D) diferă de cel de la R7R4 (2fc4e0d5); întreabă înainte de a continua"
echo "  de pe MacBook ($GG_MB_TINTA, doar citire): 26B131, dyld 2fc4e0d5 identic cu R7R4"

echo "=== 2. construire (producătorul R7R4, unelte gazdă R7R4 refolosite; ~35 min)"
MNT=$(/usr/bin/mktemp -d /private/tmp/gg-r5b-os.XXXXXX) || stop "nu pot crea punctul de montare"
PL=$(/usr/bin/hdiutil attach -readonly -nobrowse -mountpoint "$MNT" -plist "$BASE_DMG") || stop "nu pot monta os.dmg-ul de bază"
DEV=$(printf '%s' "$PL" | /usr/bin/grep -o '/dev/disk[0-9]*' | /usr/bin/head -1)
[[ -f $MNT/System/Library/dyld/dyld_shared_cache_x86_64 ]] || stop "os.dmg-ul de bază nu are cache x86_64"
cat > "$RUN/feature-g5.json" <<J
{"providers": {"gg-metal-abi": "/usr/lib/hao/libGGMetalABI.dylib"},
 "sources": {"gg-metal-abi": {"path": "$G5", "sha256": "$G5SHA"}}}
J
"$PY" -I -B -u "$R/tools/gg_r5b_make.py" "$PRODUCER" "$HOSTT" "$RUN/make-adaptari.json" -- \
  --system "$SV" --os "$MNT" --features "$RUN/feature-g5.json" --no-swift-catalog --no-prebuilt-loaders \
  --work "$RUN/work" --output "$RUN/family" --keep-work --developer-build 2>&1 | tee "$RUN/build.log" \
  | /usr/bin/grep --line-buffered -E '^(Read|emit|tables|bootstrap|package|assemble|Rebuild|Finish|no-loaders|GG R5B|rebuilt_cache|Traceback)|Error|Refus' \
  | /usr/bin/sed -u 's/^/  /'
RC=${PIPESTATUS[0]}
{ /usr/bin/hdiutil detach "$DEV" >/dev/null 2>&1 || /usr/bin/hdiutil detach -force "$DEV" >/dev/null 2>&1; } && DEV=""
[[ $RC == 0 && -f $RUN/family/dyld_shared_cache_x86_64 ]] || { /usr/bin/tail -25 "$RUN/build.log" | /usr/bin/sed 's/^/  | /'; stop "construirea a eșuat (rc=$RC), vezi $RUN/build.log"; }
echo "  familie: $(ls "$RUN/family" | /usr/bin/wc -l | /usr/bin/tr -d ' ') fișiere; $(( ($(date +%s)-T0)/60 )) min de la start"

echo "=== 3. verificarea familiei noi față de cea instalată (R7R4R1)"
"$PY" -I -B "$R/tools/gg_r5b_readback.py" "$RUN/family" "$OLD/family" "$OLD/Result.json" "$G5" "$OLDAD" "$RUN/readback.json" \
  | /usr/bin/sed 's/^/  /'
[[ ${PIPESTATUS[0]} == 0 ]] || stop "verificarea familiei a eșuat (vezi $RUN/readback.json)"

fi

echo "=== 4. os.dmg nou, sigilat (root; ~12 min) + verificare + SHA-256"
sudo -n true 2>/dev/null || sudo -v -p '  Parola (iMac) din nou: ' || stop "parola nu a fost acceptată"
for INC in 1 2; do   # a doua încercare numai dacă hdiutil a găsit o imagine ocupată
  elibereaza_baza
  STAGE="/private/var/tmp/gg-r5b-pack-$TS-$INC"     # montările împachetării, în afara dosarului Golden
  sudo -n "$PY" -I -B -u "$R/tools/gg_r5b_pack.py" "$PRODUCER" "$BASE_DMG" "$RUN/family" "$STAGE" "$RUN/pack.json" 2>&1 \
    | /usr/bin/sed -u 's/^/  /' | /usr/bin/tee "/tmp/gg-r5b-pack-$$.log"
  RCP=${PIPESTATUS[0]}
  [[ $RCP == 0 ]] && break
  if [[ $INC == 1 ]] && /usr/bin/grep -q -E 'Resursă ocupată|Resource busy|resource busy' "/tmp/gg-r5b-pack-$$.log"; then
    echo "  hdiutil: imagine ocupată; eliberez montările și reîncerc o dată"; sleep 5
  else break; fi
done
rm -f "/tmp/gg-r5b-pack-$$.log"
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
echo "  cache UUID nou: $UUIDC; adaptor în cache: G5 D7513343 (o singură instanță)"
fin "PASS os.dmg=$OSHA bytes=$OBYTES"

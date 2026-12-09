#!/bin/bash
# GG-R5B-Instalare — sesiunea de disc a rutei B (GG-ISS-024 Safari → Configurări, fără regresia GG-ISS-050) + Vremea K1f-ds4.
# Rulează pe iMac, din contul obișnuit, cu MacBook-ul OPRIT și discul E atașat la iMac. Parola iMac-ului se cere O DATĂ.
# Pornirea comenzii de către Alex = aprobarea celor 3 etape de mai jos, INCLUSIV ștergerea snapshotului 9C25E00B.
#
#   1. Cryptex (Preboot/<grup>/cryptex1/current/):  os.dmg + os.clone.dmg := os.dmg-ul din ultima GG-R5B-Construire PASS
#      (cache-ul x86_64 cu adaptorul G5 ef4b6ba1 / UUID D7513343 în locul adaptorului BAC8CC00: o singură instanță).
#      Revenire automată la perechea actuală f6812d1a (copia de pe iMac, verificată SHA-256) dacă orice pas eșuează.
#   2. Șterge snapshotul 9C25E00B (faza 2, inutil; cerut de Alex 08.12). Doar dacă nu e selectat pentru pornire
#      și dacă selectat e 224990E0 (rollback-ul fazei 2). Ireversibil. Restul lanțului rămâne.
#   3. Vremea K1f-ds4 (GG-ISS-033) + Spotlight (GG-ISS-046, Alex 18:11 „acum, în sesiunea R5B”), O SINGURĂ tranzacție:
#      GG-SNAPSHOT-R5F3r2 --preflight, apoi NUMAI la PASS --apply cu TOKEN-ul lui; updatePreboot + bless --create-snapshot.
#
# Fișierele atinse, exact:
#   Preboot/<grup>/cryptex1/current/os.dmg            înlocuit (f6812d1a -> os.dmg nou)
#   Preboot/<grup>/cryptex1/current/os.clone.dmg      înlocuit (clonă cp -c a lui os.dmg, ca la R7R6)
#   snapshotul 9C25E00B-CA21-4269-A9FC-003C63B84F50   șters
#   /usr/lib/hao/libGGKeplerFramebuffer.dylib         înlocuit 710d3a9b -> a2a23150 (volumul de sistem, snapshot nou)
#   /usr/lib/hao/libGGX86ObjCGap.dylib                NOU (Spotlight)
#   /System/Library/Frameworks/CoreServices.framework/Versions/A/Frameworks/Metadata.framework/Versions/A/Support/
#       corespotlightd, managedcorespotlightd         înlocuite: + LC_LOAD_DYLIB libGGX86ObjCGap în felia x86_64, semnate ad hoc
#   Preboot/<grup>/ (updatePreboot, ca la fazele 1-2) și snapshotul nou creat de bless
# NU atinge: app.dmg, *.root_hash, *.trustcache, celelalte fișiere Cryptex, libhao, identitatea, ingress, definițiile, AOT,
#   Data, OCLP, PSP, EFI (necitit), macOS, celelalte snapshoturi (224990E0, AC9DC9AB, 0EAC206B, 3E52E2F0, 90FEAB55, BE08ECE5).
# Revenire: Cryptex  -> bash ~/Desktop/Golden/GG-R5B/GG-R5B-Instalare.command --revenire-cryptex
#           K1f-ds4  -> comanda --rollback --approve RTOKEN din raportul GG-SNAPSHOT-R5F3r2 (K1f-ds3 din 224990E0)
# Raport: ~/Desktop/Golden/GG-R5B/rapoarte/Instalare-<ora>.txt. Linia finală: GG_R5B_INSTALARE=PASS|FAIL.
set -u
G="$HOME/Desktop/Golden"; R="$G/GG-R5B"; TS=$(date +%Y%m%d-%H%M%S); MODE=${1:-}
OUT="$R/rapoarte/Instalare-$TS.txt"; PY=/opt/local/bin/python3.14
CX="$R/tools/gg_r5b_cryptex.py"; CXSHA=a902c4b17fd7167b359598c622ec889d69f156c2598638fdc5cfa8947ae17456
S="$G/GG-SNAPSHOT-R5F3r2/GG-SNAPSHOT-R5F3r2.command"; SSHA=823b1c2d66c89163c6b18d9b0ed18920b6c179f283a3209cacebe89ddf03bbc4
SYS_UUID=588E99C8-6D8A-4B7B-963C-9D4E60DF0864
OLD_SNAP=9C25E00B-CA21-4269-A9FC-003C63B84F50; REF_SNAP=224990E0-35CC-4F3E-98ED-EA0C859CD744
KEEP="224990E0 AC9DC9AB 0EAC206B 3E52E2F0 90FEAB55 BE08ECE5"
case "$MODE" in ''|--revenire-cryptex) ;; *) sed -n '2,24p' "$0" | sed 's/^# \{0,1\}//'; exit 2;; esac
[[ $EUID == 0 ]] && { echo 'Pornește comanda din contul obișnuit (fără sudo); parola se cere o singură dată.'; exit 2; }
mkdir -p "$R/rapoarte" || exit 1
exec > >(while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done | tee "$OUT") 2>&1
KA=""; T0=$(date +%s); REZ=""
curat() { [[ -n $KA ]] && kill "$KA" 2>/dev/null; KA=""; }
trap curat EXIT
fin() { curat; echo "durata: $(( ($(date +%s)-T0)/60 )) min"; echo "GG_R5B_INSTALARE=$1"; echo "Raport: $OUT"; echo "Spune-mi „Gata”."
  [[ $1 == PASS* ]] && exit 0; exit 1; }
stop() { echo "STOP: $*"; fin "FAIL $*"; }
sha() { /usr/bin/shasum -a 256 "$1" | /usr/bin/cut -d' ' -f1; }
jv() { "$PY" -I -c 'import json,sys; d=json.load(open(sys.argv[1]))
for k in sys.argv[2].split("."): d=d[k]
print(d)' "$1" "$2"; }
snapl() {  # DEV -> „UUID|RootTo” pentru fiecare snapshot
  sudo -n /usr/sbin/diskutil apfs listSnapshots -plist "$1" | "$PY" -I -c 'import plistlib,sys
for s in plistlib.loads(sys.stdin.buffer.read()).get("Snapshots", []): print(s.get("SnapshotUUID","").upper() + "|" + str(bool(s.get("RootTo", False))).lower())'; }
echo "GG_R5B_INSTALARE start $(date '+%F %T') ${MODE:-(instalare)}"

echo "=== 0. intrări (doar citire)"
[[ -x $PY ]] || stop "lipsește $PY"
[[ -f $CX && $(sha "$CX") == "$CXSHA" ]] || stop "unealta gg_r5b_cryptex.py lipsește sau diferă"
/usr/sbin/diskutil info "$SYS_UUID" >/dev/null 2>&1 || stop "discul E nu e atașat la iMac (volumul GoldenGate-E-R6 nu e găsit)"
DEV=$(/usr/sbin/diskutil info "$SYS_UUID" | /usr/bin/awk -F': *' '/Device Identifier/{print $2; exit}')
echo "  disc E: volumul de sistem /dev/$DEV"
if [[ $MODE == --revenire-cryptex ]]; then
  sudo -v -p '  Parola de administrator (iMac), o singură dată: ' || stop "parola nu a fost acceptată"
  echo "=== revenire Cryptex: perechea f6812d1a din copia de pe iMac (doar os.dmg și os.clone.dmg)"
  sudo -n "$PY" -I -B -u "$CX" "$R/rapoarte/Cryptex-revenire-$TS.json" --rollback 2>&1 | sed 's/^/  /'
  [[ ${PIPESTATUS[0]} == 0 ]] || stop "revenirea Cryptex a eșuat (vezi Cryptex-revenire-$TS.json); NU porni MacBook-ul"
  fin "PASS revenire Cryptex: f6812d1a restaurat și verificat"
fi
P=$(ls -t "$R"/rapoarte/Construire-*.txt 2>/dev/null | head -1)
[[ -n $P ]] && grep -q '\] GG_R5B_CONSTRUIRE=PASS' "$P" || stop "ultima GG-R5B-Construire nu e PASS (${P:-niciun raport}); nu instalez nimic"
RUN=$(sed -n 's/.*GG_R5B_CONSTRUIRE start .* dosar: //p' "$P" | head -1)
[[ -d $RUN && -f $RUN/pack.json && -f $RUN/readback.json ]] || stop "dosarul construirii ($RUN) e incomplet"
[[ $(jv "$RUN/readback.json" verdict) == PASS && $(jv "$RUN/pack.json" verdict) == PASS ]] || stop "verificarea familiei sau împachetarea nu e PASS"
OSDMG=$(jv "$RUN/pack.json" os_dmg.path); OSHA=$(jv "$RUN/pack.json" os_dmg.sha256); OBYTES=$(jv "$RUN/pack.json" os_dmg.bytes)
grep -q "GG_R5B_CONSTRUIRE=PASS os.dmg=$OSHA bytes=$OBYTES" "$P" || stop "raportul construirii și pack.json nu se potrivesc"
echo "  construirea: $(basename "$P") PASS; os.dmg nou ${OSHA:0:12} ($OBYTES B)"
[[ -f $S && $(sha "$S") == "$SSHA" ]] || stop "motorul GG-SNAPSHOT-R5F3r2 lipsește sau diferă"
echo "  K1f-ds4 + Spotlight: motorul GG-SNAPSHOT-R5F3r2 ${SSHA:0:8} prezent"
SPOT="$G/GG-SPOTLIGHT-R1/GG-HAO-X86-OBJC-GAP/build-20261208-181825/out"
for e in "$G/GG-VREME-R3/CPUGUARD/K1f-ds4/build/libGGKeplerFramebuffer.dylib=a2a23150e68be6b5da6a4986cbd38239960feb257431671e8327a518ff617c40" \
         "$SPOT/libGGX86ObjCGap.dylib=d8c87c048f8f6df96f8e5b9ee3cebdfb5c9efbf0bd99992d3d42d9e0a84b1ae6" "$SPOT/corespotlightd=3857afa5c024e2d1d72e4bd9820bda15d49bf290980e9f8c8aeeefbe28433da4" "$SPOT/managedcorespotlightd=f9915e296d8590f768b919eb6fdad42d2b6e705649bf560d68d41072efb3a2f8"; do
  f=${e%=*}; w=${e##*=}; [[ -f $f && $(sha "$f") == "$w" ]] || stop "fișier de instalat lipsă sau diferit: $f (nimic schimbat)"
done
echo "  fișierele de instalat: K1f-ds4 a2a23150, libGGX86ObjCGap, corespotlightd, managedcorespotlightd (hash-uri fixate) ✓"
sudo -v -p '  Parola de administrator (iMac), o singură dată: ' || stop "parola nu a fost acceptată"
( while kill -0 $$ 2>/dev/null; do sudo -n -v 2>/dev/null; sleep 50; done ) & KA=$!
snapl "$DEV" > /tmp/gg-r5b-snaps-$$.txt || stop "nu pot citi snapshoturile de pe /dev/$DEV"
RT=$(grep '|true$' /tmp/gg-r5b-snaps-$$.txt | cut -d'|' -f1)
[[ $RT == "$REF_SNAP" ]] || stop "snapshotul selectat pentru pornire e ${RT:-niciunul}, nu 224990E0; nu schimb nimic"
echo "  snapshoturi: $(wc -l < /tmp/gg-r5b-snaps-$$.txt | tr -d ' '); selectat pentru pornire 224990E0 ✓"

echo "=== 1. Cryptex: os.dmg + os.clone.dmg (~15 min; revenire automată la f6812d1a dacă un pas eșuează)"
sudo -n "$PY" -I -B -u "$CX" "$RUN/cryptex-$TS.json" --apply "$OSDMG" "$OSHA" "$OBYTES" 2>&1 | sed 's/^/  /'
rc=${PIPESTATUS[0]}
case $rc in
  0) echo "  Cryptex: perechea nouă ${OSHA:0:12} scrisă și verificată prin citire înapoi ✓";;
  2) stop "Cryptex-ul nu s-a schimbat sau a revenit la f6812d1a (verificat); nimic altceva atins. MacBook-ul pornește ca înainte";;
  *) stop "Cryptex: stare nesigură (rc=$rc). NU porni MacBook-ul; trimite raportul";;
esac

echo "=== 2. ștergerea snapshotului 9C25E00B (faza 2, inutil)"
snapl "$DEV" > /tmp/gg-r5b-snaps-$$.txt
if ! grep -q "^$OLD_SNAP|" /tmp/gg-r5b-snaps-$$.txt; then echo "  9C25E00B nu mai există (deja șters)"
elif [[ $(grep '|true$' /tmp/gg-r5b-snaps-$$.txt | cut -d'|' -f1) != "$REF_SNAP" ]] || grep -q "^$OLD_SNAP|true$" /tmp/gg-r5b-snaps-$$.txt; then
  echo "  ✗ 9C25E00B nu se șterge: selecția de pornire nu mai e 224990E0"; REZ="$REZ 9C25E00B-neșters"
else
  N0=$(wc -l < /tmp/gg-r5b-snaps-$$.txt | tr -d ' ')
  sudo -n /usr/sbin/diskutil apfs deleteSnapshot "$DEV" -uuid "$OLD_SNAP" 2>&1 | tail -2 | sed 's/^/  /'
  snapl "$DEV" > /tmp/gg-r5b-snaps-$$.txt; N1=$(wc -l < /tmp/gg-r5b-snaps-$$.txt | tr -d ' ')
  if grep -q "^$OLD_SNAP|" /tmp/gg-r5b-snaps-$$.txt || [[ $N1 != $((N0-1)) ]]; then echo "  ✗ 9C25E00B nu a fost șters ($N0 -> $N1 snapshoturi)"; REZ="$REZ 9C25E00B-neșters"
  else echo "  9C25E00B șters ✓ ($N0 -> $N1 snapshoturi)"; fi
fi
for k in $KEEP; do grep -q "^$k" /tmp/gg-r5b-snaps-$$.txt || stop "snapshotul $k lipsește din lanț"; done
grep -q "^$REF_SNAP|true$" /tmp/gg-r5b-snaps-$$.txt || stop "224990E0 nu mai e selectat pentru pornire"
echo "  lanțul păstrat: $KEEP ✓; selectat pentru pornire 224990E0 ✓"
rm -f /tmp/gg-r5b-snaps-$$.txt

echo "=== 3. Vremea K1f-ds4 + Spotlight: GG-SNAPSHOT-R5F3r2 (preflight ~15 min, apoi aplicare ~20 min)"
bash "$S" --preflight 2>&1 | sed '/Spune-mi/d; s/^/  /'
PF=$(ls -t "$G"/GG-SNAPSHOT-R5F3r2/rapoarte/Snap-R5F3r2--preflight-*.txt 2>/dev/null | head -1)
[[ -n $PF ]] && grep -q 'GG_SNAP_R5F3_PREFLIGHT=PASS' "$PF" || stop "K1f-ds4/Spotlight: verificarea nu e PASS, deci nu s-a aplicat (${PF:-fără raport}). Cryptex-ul nou rămâne; MacBook-ul pornește cu K1f-ds3, fără Spotlight"
TK=$(sed -n 's/.*TOKEN aplicare : \([0-9a-f]\{10\}\).*/\1/p' "$PF" | tail -1)
RTK=$(sed -n 's/.*TOKEN rollback : \([0-9a-f]\{10\}\).*/\1/p' "$PF" | tail -1)
[[ -n $TK ]] || stop "K1f-ds4: TOKEN-ul lipsește din $PF; nimic aplicat"
bash "$S" --apply --approve "$TK" 2>&1 | sed '/Spune-mi/d; s/^/  /'
AP=$(ls -t "$G"/GG-SNAPSHOT-R5F3r2/rapoarte/Snap-R5F3r2--apply-*.txt 2>/dev/null | head -1)
[[ -n $AP ]] && grep -q 'GG_SNAP_R5F3_APLICARE=PASS' "$AP" || stop "K1f-ds4/Spotlight: aplicarea nu e PASS (vezi ${AP:-fără raport}); dacă scrie REFERINTA_RESTAURATA, MacBook-ul pornește ca înainte (K1f-ds3, fără Spotlight)"
grep -q 'SPOTLIGHT_NEAPLICAT' "$AP" && { echo "  ✗ Spotlight NEAPLICAT (scrierea refuzată; fișierele readuse ca în referință); K1f-ds4 aplicat"; REZ="$REZ Spotlight-neaplicat"; }

echo "=== gata"
echo "  Cryptex: G5 în cache (os.dmg ${OSHA:0:12}); 9C25E00B: $([[ $REZ == *9C25E00B* ]] && echo NEȘTERS || echo șters); K1f-ds4 și Spotlight în snapshotul nou"
echo "  Revenire Cryptex: bash ~/Desktop/Golden/GG-R5B/GG-R5B-Instalare.command --revenire-cryptex"
echo "  Revenire K1f-ds4 + Spotlight: bash ~/Desktop/Golden/GG-SNAPSHOT-R5F3r2/GG-SNAPSHOT-R5F3r2.command --rollback --approve $RTK"
echo "  Pasul următor: ejectează discul, pune-l în MacBook și pornește-l."
[[ -z $REZ ]] && fin "PASS" || fin "PASS_CU_REZERVA:$REZ"

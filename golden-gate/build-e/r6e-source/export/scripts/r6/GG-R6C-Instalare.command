#!/bin/bash
# GG-R6C-Instalare — sesiunea de disc R6C: cameră GLPIN (GG-ISS-028/043), NVIDIA NATIVE-EXPORTS (GG-ISS-042),
# SecurityAgent/Safari Kepler nativ (GG-ISS-023), identitatea r5e și ștergerea snapshotului 9C25E00B.
# Rulează pe iMac, din contul obișnuit, cu MacBook-ul OPRIT și discul E atașat la iMac. Parola iMac-ului se cere O DATĂ.
# Pornirea comenzii de către Alex = aprobarea celor 2 etape de mai jos, INCLUSIV ștergerea snapshotului 9C25E00B.
#
#   1. Cryptex (Preboot/<grup>/cryptex1/current/):  os.dmg + os.clone.dmg := os.dmg-ul din ultima GG-R6C-Construire PASS
#      (cache-ul x86_64 cu adaptorul R6C în locul G5 D7513343, o singură instanță; exporturile Metal duc la adaptor).
#      Revenire automată la perechea actuală R5B 1c47f2ca (copia de pe iMac, verificată SHA-256) dacă orice pas eșuează.
#   2. Identitatea r5e (admite adaptorul R6C) + libhao GENRES-BARE r1 (AirDrop/ISS-030, doar la VERDICT PASS) + ștergerea 9C25E00B, O SINGURĂ tranzacție: GG-SNAPSHOT-R5F3r3 --preflight,
#      apoi NUMAI la PASS --apply cu TOKEN-ul lui; updatePreboot + bless --create-snapshot; după verificare, 9C25E00B se
#      șterge cât timp volumul de sistem e montat cu scriere (doar dacă snapshotul nou e selectat pentru pornire).
#
# Fișierele atinse, exact:
#   Preboot/<grup>/cryptex1/current/os.dmg            înlocuit (R5B 1c47f2ca -> os.dmg R6C)
#   Preboot/<grup>/cryptex1/current/os.clone.dmg      înlocuit (clonă cp -c a lui os.dmg, ca la R7R6 și R5B)
#   /usr/lib/hao/libhao_identity.dylib                înlocuit r5c 37017ef0 -> r5e (volumul de sistem, snapshot nou)
#   /usr/lib/hao/libhao.dylib                         înlocuit d8a7b8c5 -> GENRES-BARE r1, numai dacă LGSHA e fixat (proba PASS)
#   snapshotul 9C25E00B-CA21-4269-A9FC-003C63B84F50   șters (după aplicarea verificată)
#   Preboot/<grup>/ (updatePreboot, ca la fazele anterioare) și snapshotul nou creat de bless
# NU atinge: app.dmg, *.root_hash, *.trustcache, celelalte fișiere Cryptex, K1f-ds4, Spotlight, ingress, definițiile,
#   AOT, Data, OCLP, PSP, EFI (necitit), macOS, celelalte snapshoturi (473967BD, 224990E0, AC9DC9AB, 0EAC206B, 3E52E2F0,
#   90FEAB55, BE08ECE5).
# Revenire: Cryptex   -> bash ~/Desktop/Golden/GG-R6C/GG-R6C-Instalare.command --revenire-cryptex  (R5B 1c47f2ca)
#           identitate + libhao -> comanda --rollback --approve RTOKEN din raportul GG-SNAPSHOT-R5F3r3 (r5c și d8a7b8c5 din 473967BD)
# Raport: ~/Desktop/Golden/GG-R6C/rapoarte/Instalare-<ora>.txt. Linia finală: GG_R6C_INSTALARE=PASS|FAIL.
set -u
G="$HOME/Desktop/Golden"; R="$G/GG-R6C"; TS=$(date +%Y%m%d-%H%M%S); MODE=${1:-}
OUT="$R/rapoarte/Instalare-$TS.txt"; PY=/opt/local/bin/python3.14
CX="$R/tools/gg_r6c_cryptex.py"; CXSHA=8203e5007e35e009e8f2cd442202f66f9a25e7cf3e7c34496ce75d9d0e14b0e3
S="$G/GG-SNAPSHOT-R5F3r3/GG-SNAPSHOT-R5F3r3.command"; SSHA=db01db841fafbb246449bfbe7ce73bfc729d19585e40ba8c9028eb645352b85d
I5E="$G/GG-G5-R1/r5/build/libhao_identity-r5e.dylib"; I5ESHA=208e1ed10266d05fd17e75d762f9b4679ce268df5db756148a6b05f115d11021
LG="$G/GG-AIRDROP-R1/GENRES-BARE-r1/build/libhao-GENRES-BARE-r1.dylib"; LGSHA="17cf46cbffaea06561f3fd560014974d18f345769e39c16f7642b2624e4e8eb6"; LGD="GENRES-BARE r1"   # LGSHA gol = libhao neschimbat
SYS_UUID=588E99C8-6D8A-4B7B-963C-9D4E60DF0864
REF_SNAP=473967BD-BDA4-4371-87A2-6AD346A704DA
KEEP="473967BD 224990E0 AC9DC9AB 0EAC206B 3E52E2F0 90FEAB55 BE08ECE5"
case "$MODE" in ''|--revenire-cryptex) ;; *) sed -n '2,27p' "$0" | sed 's/^# \{0,1\}//'; exit 2;; esac
[[ $EUID == 0 ]] && { echo 'Pornește comanda din contul obișnuit (fără sudo); parola se cere o singură dată.'; exit 2; }
mkdir -p "$R/rapoarte" || exit 1
exec > >(while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done | tee "$OUT") 2>&1
KA=""; T0=$(date +%s); REZ=""
curat() { [[ -n $KA ]] && kill "$KA" 2>/dev/null; KA=""; }
trap curat EXIT
fin() { curat; echo "durata: $(( ($(date +%s)-T0)/60 )) min"; echo "GG_R6C_INSTALARE=$1"; echo "Raport: $OUT"; echo "Spune-mi „Gata”."
  [[ $1 == PASS* ]] && exit 0; exit 1; }
stop() { echo "STOP: $*"; fin "FAIL $*"; }
sha() { /usr/bin/shasum -a 256 "$1" | /usr/bin/cut -d' ' -f1; }
jv() { "$PY" -I -c 'import json,sys; d=json.load(open(sys.argv[1]))
for k in sys.argv[2].split("."): d=d[k]
print(d)' "$1" "$2"; }
snapl() {  # DEV -> „UUID|RootTo” pentru fiecare snapshot
  sudo -n /usr/sbin/diskutil apfs listSnapshots -plist "$1" | "$PY" -I -c 'import plistlib,sys
for s in plistlib.loads(sys.stdin.buffer.read()).get("Snapshots", []): print(s.get("SnapshotUUID","").upper() + "|" + str(bool(s.get("RootTo", False))).lower())'; }
echo "GG_R6C_INSTALARE start $(date '+%F %T') ${MODE:-(instalare)}"

echo "=== 0. intrări (doar citire)"
[[ -x $PY ]] || stop "lipsește $PY"
[[ -f $CX && $(sha "$CX") == "$CXSHA" ]] || stop "unealta gg_r6c_cryptex.py lipsește sau diferă"
/usr/sbin/diskutil info "$SYS_UUID" >/dev/null 2>&1 || stop "discul E nu e atașat la iMac (volumul GoldenGate-E-R6 nu e găsit)"
DEV=$(/usr/sbin/diskutil info "$SYS_UUID" | /usr/bin/awk -F': *' '/Device Identifier/{print $2; exit}')
echo "  disc E: volumul de sistem /dev/$DEV"
if [[ $MODE == --revenire-cryptex ]]; then
  sudo -v -p '  Parola de administrator (iMac), o singură dată: ' || stop "parola nu a fost acceptată"
  echo "=== revenire Cryptex: perechea R5B 1c47f2ca din copia de pe iMac (doar os.dmg și os.clone.dmg)"
  sudo -n "$PY" -I -B -u "$CX" "$R/rapoarte/Cryptex-revenire-$TS.json" --rollback 2>&1 | sed 's/^/  /'
  [[ ${PIPESTATUS[0]} == 0 ]] || stop "revenirea Cryptex a eșuat (vezi Cryptex-revenire-$TS.json); NU porni MacBook-ul"
  fin "PASS revenire Cryptex: R5B 1c47f2ca restaurat și verificat"
fi
P=$(ls -t "$R"/rapoarte/Construire-*.txt 2>/dev/null | head -1)
[[ -n $P ]] && grep -q '\] GG_R6C_CONSTRUIRE=PASS' "$P" || stop "ultima GG-R6C-Construire nu e PASS (${P:-niciun raport}); nu instalez nimic"
RUN=$(sed -n 's/.*GG_R6C_CONSTRUIRE start .* dosar: //p' "$P" | head -1)
[[ -d $RUN && -f $RUN/pack.json && -f $RUN/readback.json ]] || stop "dosarul construirii ($RUN) e incomplet"
[[ $(jv "$RUN/readback.json" verdict) == PASS && $(jv "$RUN/pack.json" verdict) == PASS ]] || stop "verificarea familiei sau împachetarea nu e PASS"
OSDMG=$(jv "$RUN/pack.json" os_dmg.path); OSHA=$(jv "$RUN/pack.json" os_dmg.sha256); OBYTES=$(jv "$RUN/pack.json" os_dmg.bytes)
grep -q "GG_R6C_CONSTRUIRE=PASS os.dmg=$OSHA bytes=$OBYTES" "$P" || stop "raportul construirii și pack.json nu se potrivesc"
grep -q '"6_metal_native_exports"' "$RUN/readback.json" && ! grep -q '"error"' <(jv "$RUN/readback.json" checks.6_metal_native_exports 2>/dev/null) || stop "verificarea NATIVE-EXPORTS lipsește din readback.json"
echo "  construirea: $(basename "$P") PASS; os.dmg nou ${OSHA:0:12} ($OBYTES B)"
[[ -f $S && $(sha "$S") == "$SSHA" ]] || stop "motorul GG-SNAPSHOT-R5F3r3 lipsește sau diferă"
echo "  identitate r5e: motorul GG-SNAPSHOT-R5F3r3 ${SSHA:0:8} prezent"
[[ -f $I5E && $(sha "$I5E") == "$I5ESHA" ]] || stop "identitatea r5e lipsă sau diferită: $I5E (nimic schimbat)"
echo "  fișierul de instalat: identitatea r5e ${I5ESHA:0:8} (hash fixat din verdictul GG-R6C-Adaptor) ✓"
if [[ -n $LGSHA ]]; then [[ -f $LG && $(sha "$LG") == "$LGSHA" ]] || stop "libhao $LGD lipsă sau diferit: $LG (nimic schimbat)"
  echo "  fișierul de instalat: libhao $LGD ${LGSHA:0:8} (hash fixat din verdictul probei) ✓"
else echo "  libhao: neschimbat (GENRES-BARE nu e fixat)"; fi
sudo -v -p '  Parola de administrator (iMac), o singură dată: ' || stop "parola nu a fost acceptată"
( while kill -0 $$ 2>/dev/null; do sudo -n -v 2>/dev/null; sleep 50; done ) & KA=$!
snapl "$DEV" > /tmp/gg-r5b-snaps-$$.txt || stop "nu pot citi snapshoturile de pe /dev/$DEV"
RT=$(grep '|true$' /tmp/gg-r5b-snaps-$$.txt | cut -d'|' -f1)
[[ $RT == "$REF_SNAP" ]] || stop "snapshotul selectat pentru pornire e ${RT:-niciunul}, nu 473967BD (R5B); nu schimb nimic"
for k in $KEEP; do grep -q "^$k" /tmp/gg-r5b-snaps-$$.txt || stop "snapshotul $k lipsește din lanț; nu schimb nimic"; done
echo "  snapshoturi: $(wc -l < /tmp/gg-r5b-snaps-$$.txt | tr -d ' '); selectat pentru pornire 473967BD (R5B) ✓; lanțul complet ✓"
rm -f /tmp/gg-r5b-snaps-$$.txt

echo "=== 1. Cryptex: os.dmg + os.clone.dmg (~15 min; revenire automată la R5B 1c47f2ca dacă un pas eșuează)"
sudo -n "$PY" -I -B -u "$CX" "$RUN/cryptex-$TS.json" --apply "$OSDMG" "$OSHA" "$OBYTES" 2>&1 | sed 's/^/  /'
rc=${PIPESTATUS[0]}
case $rc in
  0) echo "  Cryptex: perechea nouă ${OSHA:0:12} scrisă și verificată prin citire înapoi ✓";;
  2) stop "Cryptex-ul nu s-a schimbat sau a revenit la R5B 1c47f2ca (verificat); nimic altceva atins. MacBook-ul pornește ca înainte";;
  *) stop "Cryptex: stare nesigură (rc=$rc). NU porni MacBook-ul; trimite raportul";;
esac

echo "=== 2. identitatea r5e${LGSHA:+ + libhao $LGD} + ștergerea 9C25E00B: GG-SNAPSHOT-R5F3r3 (preflight ~3 min, apoi aplicare ~5 min)"
bash "$S" --preflight 2>&1 | sed '/Spune-mi/d; s/^/  /'
PF=$(ls -t "$G"/GG-SNAPSHOT-R5F3r3/rapoarte/Snap-R5F3r3--preflight-*.txt 2>/dev/null | head -1)
[[ -n $PF ]] && grep -q 'GG_SNAP_R5F3_PREFLIGHT=PASS' "$PF" || stop "identitatea r5e: verificarea nu e PASS, deci nu s-a aplicat (${PF:-fără raport}). Cryptex-ul R6C rămâne; MacBook-ul pornește cu identitatea r5c (garda de rezervă)"
TK=$(sed -n 's/.*TOKEN aplicare : \([0-9a-f]\{10\}\).*/\1/p' "$PF" | tail -1)
RTK=$(sed -n 's/.*TOKEN rollback : \([0-9a-f]\{10\}\).*/\1/p' "$PF" | tail -1)
[[ -n $TK ]] || stop "identitatea r5e: TOKEN-ul lipsește din $PF; nimic aplicat"
bash "$S" --apply --approve "$TK" 2>&1 | sed '/Spune-mi/d; s/^/  /'
AP=$(ls -t "$G"/GG-SNAPSHOT-R5F3r3/rapoarte/Snap-R5F3r3--apply-*.txt 2>/dev/null | head -1)
[[ -n $AP ]] && grep -q 'GG_SNAP_R5F3_APLICARE=PASS' "$AP" || stop "identitatea r5e: aplicarea nu e PASS (vezi ${AP:-fără raport}); dacă scrie REFERINTA_RESTAURATA, MacBook-ul pornește cu identitatea r5c"
grep -q 'GG_SNAP_R5F3_LANT=INCOMPLET' "$AP" && stop "lanțul de snapshoturi e incomplet după ștergerea 9C25E00B (vezi $AP); NU porni MacBook-ul"
DS=$(sed -n 's/.*GG_SNAP_R5F3_9C25E00B=\([A-Z]*\).*/\1/p' "$AP" | tail -1)
[[ $DS == STERS || $DS == ABSENT ]] || REZ="$REZ 9C25E00B-neșters"

echo "=== gata"
echo "  Cryptex: adaptorul R6C în cache (os.dmg ${OSHA:0:12}); identitatea r5e${LGSHA:+ și libhao $LGD ${LGSHA:0:8}} în snapshotul nou; 9C25E00B: $([[ $REZ == *9C25E00B* ]] && echo NEȘTERS || echo șters)"
echo "  Revenire Cryptex: bash ~/Desktop/Golden/GG-R6C/GG-R6C-Instalare.command --revenire-cryptex"
echo "  Revenire identitate${LGSHA:+ și libhao}: bash ~/Desktop/Golden/GG-SNAPSHOT-R5F3r3/GG-SNAPSHOT-R5F3r3.command --rollback --approve $RTK"
echo "  Pasul următor: ejectează discul, pune-l în MacBook și pornește-l."
[[ -z $REZ ]] && fin "PASS" || fin "PASS_CU_REZERVA:$REZ"

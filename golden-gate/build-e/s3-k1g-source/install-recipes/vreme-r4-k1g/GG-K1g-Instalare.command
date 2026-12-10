#!/bin/bash
# GG-K1g-Instalare — instalarea K1g pe discul E (Vremea: norii animați GG-ISS-060, dala de precipitații GG-ISS-061).
# Rulează pe iMac, din contul obișnuit, cu MacBook-ul OPRIT și discul E atașat la iMac. Parola iMac-ului se cere O DATĂ.
# Pornirea comenzii de către Alex = GO-ul explicit pentru instalare (nimic nu se șterge, niciun snapshot eliminat).
#
#   1. GG-SNAPSHOT-K1g --preflight (doar citire, dă TOKEN), apoi NUMAI la PASS --apply cu TOKEN-ul lui:
#      /usr/lib/hao/libGGKeplerFramebuffer.dylib  K1f-ds4 a2a23150 -> K1g (proba privată GG-VREME-R4-K1g PASS);
#      updatePreboot + bless --create-snapshot (snapshot nou peste S3 CC484768).
#   Rezerva: copia K1f-ds4 pe iMac (GG-SNAPSHOT-K1g/rapoarte/copii-S3) și snapshotul CC484768, păstrat.
# NU atinge: identitatea r5g, libhao L1, Spotlight, ingress, definițiile, AOT, Data, Cryptex, OCLP, PSP, EFI (necitit), macOS.
# Revenire: bash ~/Desktop/Golden/GG-VREME-R4/GG-K1g-Instalare.command --revert
#   (GG-SNAPSHOT-K1g --rollback: K1f-ds4 a2a23150 din CC484768, snapshot nou cu conținutul S3; discul tot la iMac).
# Raport: ~/Desktop/Golden/GG-VREME-R4/rapoarte/Instalare-K1g-<ora>.txt. Linia finală: GG_K1G_INSTALARE=PASS|FAIL.
set -u
G="$HOME/Desktop/Golden"; R="$G/GG-VREME-R4"; TS=$(date +%Y%m%d-%H%M%S); MODE=${1:-}
OUT="$R/rapoarte/Instalare-K1g-$TS.txt"
S="$G/GG-SNAPSHOT-K1g/GG-SNAPSHOT-K1g.command"; SSHA=d027a3750d338ddcc8255881db0e4046f424af733daf07bd71907890619f6423
KB="$R/K1g/build/libGGKeplerFramebuffer.dylib"; KSHA=275d24e9d99f77f0fd3aa8840146db85dc21ff23552c3d2c9a49d3607c538278
KOLD=a2a23150e68be6b5da6a4986cbd38239960feb257431671e8327a518ff617c40
SYS_UUID=588E99C8-6D8A-4B7B-963C-9D4E60DF0864
REF_SNAP=CC484768-DCE5-4D4C-873D-14E4EA254383
KEEP="CC484768 F237AE10 46C43500 473967BD 224990E0 AC9DC9AB 0EAC206B 3E52E2F0 90FEAB55 BE08ECE5"
case "$MODE" in ''|--revert) ;; *) sed -n '2,15p' "$0" | sed 's/^# \{0,1\}//'; exit 2;; esac
[[ $EUID == 0 ]] && { echo 'Pornește comanda din contul obișnuit (fără sudo); parola se cere o singură dată.'; exit 2; }
mkdir -p "$R/rapoarte" || exit 1
exec > >(while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done | tee "$OUT") 2>&1
KA=""; T0=$(date +%s)
curat() { [[ -n $KA ]] && kill "$KA" 2>/dev/null; KA=""; }
trap curat EXIT
fin() { curat; echo "durata: $(( ($(date +%s)-T0)/60 )) min"; echo "GG_K1G_INSTALARE=$1"; echo "Raport: $OUT"; echo "Spune-mi „Gata”."
  [[ $1 == PASS* ]] && exit 0; exit 1; }
stop() { echo "STOP: $*"; fin "FAIL $*"; }
sha() { /usr/bin/shasum -a 256 "$1" | /usr/bin/cut -d' ' -f1; }
echo "GG_K1G_INSTALARE start $(date '+%F %T') ${MODE:-(instalare)}"

echo "=== 0. intrări (doar citire)"
[[ -f $S && $(sha "$S") == "$SSHA" ]] || stop "motorul GG-SNAPSHOT-K1g lipsește sau diferă (așteptat ${SSHA:0:8})"
/usr/sbin/diskutil info "$SYS_UUID" >/dev/null 2>&1 || stop "discul E nu e atașat la iMac (volumul GoldenGate-E-R6 nu e găsit); MacBook-ul trebuie să fie oprit"
DEV=$(/usr/sbin/diskutil info "$SYS_UUID" | /usr/bin/awk -F': *' '/Device Identifier/{print $2; exit}')
echo "  disc E: volumul de sistem /dev/$DEV; motorul ${SSHA:0:8} ✓"

if [[ $MODE == --revert ]]; then
  echo "=== revenire: K1f-ds4 ${KOLD:0:8} din snapshotul S3 ${REF_SNAP:0:8} (GG-SNAPSHOT-K1g --rollback)"
  RT=$(sed -n 's/^RTOKEN=//p' "$(cat "$G/GG-SNAPSHOT-K1g/rapoarte/ultima-tranzactie.txt" 2>/dev/null)/ref.env" 2>/dev/null | tail -1)
  [[ -n $RT ]] || stop "nu găsesc tranzacția K1g înregistrată (nimic de revenit)"
  bash "$S" --rollback --approve "$RT" 2>&1 | sed '/Spune-mi/d; s/^/  /'
  RB=$(ls -t "$G"/GG-SNAPSHOT-K1g/rapoarte/Snap-K1g--rollback-*.txt 2>/dev/null | head -1)
  [[ -n $RB ]] && grep -q 'GG_SNAP_K1G_ROLLBACK=PASS' "$RB" || stop "revenirea nu e PASS (vezi ${RB:-fără raport}); NU porni MacBook-ul; trimite raportul"
  fin "PASS revenire: K1f-ds4 ${KOLD:0:8} în snapshotul nou (conținutul S3 CC484768); pune discul în MacBook"
fi

P=$(ls -t "$R"/rapoarte/Raport-VREME-R4-K1g-*.txt 2>/dev/null | head -1)
[[ -n $P ]] && grep -q "^GG_VREME_R4_VERDICT=PASS sha=$KSHA " "$P" || stop "ultima probă GG-VREME-R4-K1g nu e PASS pentru K1g ${KSHA:0:8} (${P:-niciun raport}); nu instalez nimic"
[[ -f $KB && $(sha "$KB") == "$KSHA" ]] || stop "K1g lipsă sau diferit: $KB (nimic schimbat)"
grep -q "^$KSHA  build/libGGKeplerFramebuffer.dylib" "$R/K1g/build/SHA256SUMS.txt" 2>/dev/null || stop "SHA256SUMS.txt nu confirmă K1g ${KSHA:0:8}"
echo "  proba privată PASS ($(basename "$P")); K1g ${KSHA:0:8} ✓"
sudo -v -p '  Parola de administrator (iMac), o singură dată: ' || stop "parola nu a fost acceptată"
( while kill -0 $$ 2>/dev/null; do sudo -n -v 2>/dev/null; sleep 50; done ) & KA=$!
sudo -n /usr/sbin/diskutil apfs listSnapshots "$DEV" > /tmp/gg-k1g-snaps-$$.txt 2>&1 || stop "nu pot citi snapshoturile de pe /dev/$DEV"
for k in $KEEP; do grep -qi "$k" /tmp/gg-k1g-snaps-$$.txt || stop "snapshotul $k lipsește din lanț; nu schimb nimic"; done
echo "  snapshoturi: lanțul complet (CC484768 … BE08ECE5) ✓"
rm -f /tmp/gg-k1g-snaps-$$.txt

echo "=== 1. K1g: GG-SNAPSHOT-K1g (preflight ~3 min, apoi aplicare ~5 min)"
bash "$S" --preflight 2>&1 | sed '/Spune-mi/d; s/^/  /'
PF=$(ls -t "$G"/GG-SNAPSHOT-K1g/rapoarte/Snap-K1g--preflight-*.txt 2>/dev/null | head -1)
[[ -n $PF ]] && grep -q 'GG_SNAP_K1G_PREFLIGHT=PASS' "$PF" || stop "verificarea nu e PASS (${PF:-fără raport}); nimic scris pe disc, MacBook-ul pornește ca înainte (S3)"
TK=$(sed -n 's/.*TOKEN aplicare : \([0-9a-f]\{10\}\).*/\1/p' "$PF" | tail -1)
RTK=$(sed -n 's/.*TOKEN rollback : \([0-9a-f]\{10\}\).*/\1/p' "$PF" | tail -1)
[[ -n $TK ]] || stop "TOKEN-ul lipsește din $PF; nimic aplicat"
bash "$S" --apply --approve "$TK" 2>&1 | sed '/Spune-mi/d; s/^/  /'
AP=$(ls -t "$G"/GG-SNAPSHOT-K1g/rapoarte/Snap-K1g--apply-*.txt 2>/dev/null | head -1)
if ! { [[ -n $AP ]] && grep -q 'GG_SNAP_K1G_APLICARE=PASS' "$AP"; }; then
  grep -q 'GG_SNAP_K1G_STARE_FINALA=REFERINTA_RESTAURATA' "${AP:-/dev/null}" \
    && stop "aplicarea nu e PASS, referința restaurată. MacBook-ul pornește ca înainte (S3)" \
    || stop "aplicarea nu e PASS (vezi ${AP:-fără raport}). NU porni MacBook-ul; trimite raportul"
fi
echo "  K1g ${KSHA:0:8} în snapshotul nou ✓ (revenire: bash ~/Desktop/Golden/GG-VREME-R4/GG-K1g-Instalare.command --revert; RTOKEN $RTK)"
echo "  Pasul următor: ejectează discul, pune-l în MacBook, pornește-l și deschide o dată Vremea (norii și miniatura de precipitații)."
fin "PASS K1g ${KSHA:0:8} instalat (snapshot nou peste S3 CC484768; identitate, libhao, Cryptex, Data neatinse)"

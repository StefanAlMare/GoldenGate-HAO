#!/bin/bash
# GG-S8-Instalare r1 — instalarea libhao L6 (GG-ISS-070 meniurile Finder; regula Alex „fără resturi”: fără garda PLANWORD r1/r2 și
# fără LOWLIMIT-LAZY r1, STACKWORDS păstrat), pe iMac, din contul obișnuit, cu MacBook-ul OPRIT și discul E atașat. Parola iMac-ului O DATĂ.
# Pornirea comenzii de către Alex = GO-ul fizic unic.
#   O singură tranzacție GG-SNAPSHOT-S8 (--selftest fără disc, --preflight, apoi NUMAI la PASS --apply cu TOKEN-ul lui), snapshot nou peste
#   S7 B5383CCA: usr/lib/hao/libhao.dylib L5 2b148d7e -> L6 1758a308 (UUID C8A4CAEE; scoase cele 9 _hao_pw_*, noi _hao_shared_plans_*).
#   K1h, Cryptex (perechea S4 7cf929cb), Data, identitatea r5h, OBJC-GAP r1, symptomsd, ingress, definițiile: neatinse.
#   Precondiție: GG-L6-Construire pe L6 1758a308 (L6-Construire-20261211-162417: 45 PASS; singurul FAIL = avertismentul vechi ffi_bridge.c).
# NU atinge: Cryptex, Data, AOT, OCLP, PSP, EFI (necitit), macOS; niciun snapshot nu se șterge (B5383CCA, 45D942CC … BE08ECE5 rămân).
# Revenire completă la S7 (disc tot la iMac): bash ~/Desktop/Golden/GG-ETAPA2/GG-S8-Instalare.command --revenire
#   (GG-SNAPSHOT-S8 --rollback: snapshot nou cu conținutul S7 B5383CCA, selectat pentru pornire).
# Raport: ~/Desktop/Golden/GG-ETAPA2/rapoarte/Instalare-S8-<ora>.txt. Linia finală: GG_S8_INSTALARE=PASS|FAIL.
set -u
G="$HOME/Desktop/Golden"; R="$G/GG-ETAPA2"; TS=$(date +%Y%m%d-%H%M%S); MODE=${1:-}
OUT="$R/rapoarte/Instalare-S8-$TS.txt"; PY=/opt/local/bin/python3.14
S="$G/GG-SNAPSHOT-S8/GG-SNAPSHOT-S8.command"; SSHA=d78b0694d4c38ec11ca30c775b177e98df27125fc0e301b85955565e83e4926c
L6B="$R/build/libhao-L6.dylib"; L6SHA=1758a308c62bf8b0d0cae9be4a1139e7f1e98519d8fbf7480ef45d41df2c3910; L6F="$R/build/libhao-L6-${L6SHA:0:8}.dylib"
SYS_UUID=588E99C8-6D8A-4B7B-963C-9D4E60DF0864
REF_SNAP=B5383CCA-9A42-4001-89C4-4E23A2BF892A
KEEP="B5383CCA 45D942CC 852213D1 79F146C4 46BA8228 CC484768 F237AE10 46C43500 473967BD 224990E0 AC9DC9AB 0EAC206B 3E52E2F0 90FEAB55 BE08ECE5"
case "$MODE" in ''|--revenire) ;; *) sed -n '2,12p' "$0" | sed 's/^# \{0,1\}//'; exit 2;; esac
[[ $EUID == 0 ]] && { echo 'Pornește comanda din contul obișnuit (fără sudo); parola se cere o singură dată.'; exit 2; }
mkdir -p "$R/rapoarte" || exit 1
exec > >(while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done | tee "$OUT") 2>&1
KA=""; T0=$(date +%s)
curat() { [[ -n $KA ]] && kill "$KA" 2>/dev/null; KA=""; }
trap curat EXIT
fin() { curat; echo "durata: $(( ($(date +%s)-T0)/60 )) min"; echo "GG_S8_INSTALARE=$1"; echo "Raport: $OUT"; echo "Spune-mi „Gata”."
  [[ $1 == PASS* ]] && exit 0; exit 1; }
stop() { echo "STOP: $*"; fin "FAIL $*"; }
sha() { /usr/bin/shasum -a 256 "$1" | /usr/bin/cut -d' ' -f1; }
snapl() {  # DEV -> „UUID|RootTo” pentru fiecare snapshot
  sudo -n /usr/sbin/diskutil apfs listSnapshots -plist "$1" | "$PY" -I -c 'import plistlib,sys
for s in plistlib.loads(sys.stdin.buffer.read()).get("Snapshots", []): print(s.get("SnapshotUUID","").upper() + "|" + str(bool(s.get("RootTo", False))).lower())'; }
parola() { sudo -v -p '  Parola de administrator (iMac), o singură dată: ' || stop "parola nu a fost acceptată"
  ( while kill -0 $$ 2>/dev/null; do sudo -n -v 2>/dev/null; sleep 50; done ) & KA=$!; disown "$KA" 2>/dev/null; }   # disown: fără mesajul „Terminated” la final
motor() {  # MOD [ARGUMENTE] -> raportul motorului (calea), după rulare
  local m=$1; shift
  bash "$S" "$m" "$@" 2>&1 | sed '/Spune-mi/d; s/^/  /'
  ls -t "$G"/GG-SNAPSHOT-S8/rapoarte/Snap-S8"$m"-*.txt 2>/dev/null | head -1 > "/tmp/gg-s8-ultim-$$.txt"; }
ultim() { cat "/tmp/gg-s8-ultim-$$.txt" 2>/dev/null; }
echo "GG_S8_INSTALARE start $(date '+%F %T') ${MODE:-(instalare)}"

echo "=== 0. intrări (doar citire)"
[[ -x $PY ]] || stop "lipsește $PY"
[[ -f $S && $(sha "$S") == "$SSHA" ]] || stop "motorul GG-SNAPSHOT-S8 lipsește sau diferă (așteptat ${SSHA:0:8})"
/usr/sbin/diskutil info "$SYS_UUID" >/dev/null 2>&1 || stop "discul E nu e atașat la iMac (volumul GoldenGate-E-R6 nu e găsit); oprește MacBook-ul și atașează discul la iMac"
DEV=$(/usr/sbin/diskutil info "$SYS_UUID" | /usr/bin/awk -F': *' '/Device Identifier/{print $2; exit}')
echo "  disc E: volumul de sistem /dev/$DEV; motorul ${SSHA:0:8} ✓"

if [[ $MODE == --revenire ]]; then
  parola
  echo "=== revenire: GG-SNAPSHOT-S8 --rollback (libhao ca în S7 B5383CCA, snapshot nou)"
  RT=$(sed -n 's/^RTOKEN=//p' "$(cat "$G/GG-SNAPSHOT-S8/rapoarte/ultima-tranzactie.txt" 2>/dev/null)/ref.env" 2>/dev/null | tail -1)
  [[ -n $RT ]] || stop "nu găsesc tranzacția S8 înregistrată; nimic de revenit (MacBook-ul e pe S7)"
  motor --rollback --approve "$RT"
  RB=$(ultim); [[ -n $RB ]] && grep -q 'GG_SNAP_S8_ROLLBACK=PASS' "$RB" || stop "revenirea nu e PASS (vezi ${RB:-fără raport}); NU porni MacBook-ul; trimite raportul"
  fin "PASS revenire: snapshot nou cu conținutul S7 B5383CCA (K1h + libhao L5), selectat pentru pornire"
fi

LQ=$(ls -t "$R"/rapoarte/L6-Construire-*.txt 2>/dev/null | head -1)
[[ -n $LQ ]] && grep -q "sha256 $L6SHA" "$LQ" || stop "ultima GG-L6-Construire nu e pe L6 ${L6SHA:0:8} (${LQ:-niciun raport}); nu instalez nimic"
NF=$(grep -c '^  FAIL  ' "$LQ"); NFX=$(grep '^  FAIL  ' "$LQ" | grep -v -c "avertismente în fișierele schimbate: src/ffi_bridge.c:389:10: warning: 'ffi_prep_closure' is deprecated")
if grep -q 'GG_L6_VERDICT=PASS' "$LQ"; then echo "  L6 $(basename "$LQ") PASS"
elif [[ $NF == 1 && $NFX == 0 ]] && grep -q 'REZULTAT L6: PASS=45 FAIL=1' "$LQ"; then echo "  L6 $(basename "$LQ"): 45 PASS; singurul FAIL = avertismentul vechi din ffi_bridge.c (fișier neschimbat), prins greșit de verificare — acceptat"
else stop "GG-L6-Construire are FAIL-uri reale ($NFX în afara celui cunoscut din ffi_bridge.c); nu instalez nimic"; fi
grep -q "^GG_L6_LIBHAO_SHA256=$L6SHA\$" "$R/build/L6-candidat.txt" 2>/dev/null || stop "build/L6-candidat.txt nu descrie L6 ${L6SHA:0:8}"
if [[ ! -f $L6F ]]; then [[ -f $L6B && $(sha "$L6B") == "$L6SHA" ]] || stop "build/libhao-L6.dylib lipsește sau diferă de L6 ${L6SHA:0:8}"; cp -p "$L6B" "$L6F" || stop "nu pot face copia fixată $L6F"; fi
[[ $(sha "$L6F") == "$L6SHA" ]] || stop "copia fixată $L6F nu e L6 ${L6SHA:0:8}"
echo "  L6 ${L6SHA:0:8} (copia fixată $(basename "$L6F")) ✓"
parola
snapl "$DEV" > /tmp/gg-s8-snaps-$$.txt || stop "nu pot citi snapshoturile de pe /dev/$DEV"
RT=$(grep '|true$' /tmp/gg-s8-snaps-$$.txt | cut -d'|' -f1)
[[ $RT == "$REF_SNAP" ]] || stop "snapshotul selectat pentru pornire e ${RT:-niciunul}, nu B5383CCA (S7); nu schimb nimic"
for k in $KEEP; do grep -q "^$k" /tmp/gg-s8-snaps-$$.txt || stop "snapshotul $k lipsește din lanț; nu schimb nimic"; done
echo "  snapshoturi: $(wc -l < /tmp/gg-s8-snaps-$$.txt | tr -d ' '); selectat pentru pornire B5383CCA (S7) ✓; lanțul complet ✓"
rm -f /tmp/gg-s8-snaps-$$.txt

echo "=== 1. verificarea pachetului, fără disc (~1 min)"
motor --selftest
ST=$(ultim); [[ -n $ST ]] && grep -q 'GG_SNAP_S8_SELFTEST=PASS (' "$ST" || stop "verificarea pachetului nu e PASS (${ST:-fără raport}); nimic scris pe disc"
echo "=== 2. verificarea discului (~3 min, doar citire)"
motor --preflight
PF=$(ultim); [[ -n $PF ]] && grep -q 'GG_SNAP_S8_PREFLIGHT=PASS' "$PF" || stop "verificarea discului nu e PASS (${PF:-fără raport}); nimic scris pe disc, MacBook-ul pornește ca înainte (S7)"
TK=$(sed -n 's/.*TOKEN aplicare : \([0-9a-f]\{10\}\).*/\1/p' "$PF" | tail -1)
RTK=$(sed -n 's/.*TOKEN rollback : \([0-9a-f]\{10\}\).*/\1/p' "$PF" | tail -1)
[[ -n $TK ]] || stop "TOKEN-ul lipsește din $PF; nimic aplicat"
echo "=== 3. aplicarea (~3 min): libhao L6 în snapshotul nou"
motor --apply --approve "$TK"
AP=$(ultim)
if ! { [[ -n $AP ]] && grep -q 'GG_SNAP_S8_APLICARE=PASS' "$AP"; }; then
  grep -q 'GG_SNAP_S8_STARE_FINALA=REFERINTA_RESTAURATA' "${AP:-/dev/null}" \
    && stop "aplicarea nu e PASS, referința restaurată. MacBook-ul pornește ca înainte (S7)" \
    || stop "aplicarea nu e PASS (vezi ${AP:-fără raport}). NU porni MacBook-ul; trimite raportul"
fi
rm -f "/tmp/gg-s8-ultim-$$.txt"
echo "=== gata"
echo "  Snapshot nou: libhao L6 ${L6SHA:0:8} (fără garda PLANWORD și fără LOWLIMIT); K1h, Cryptex S4, Data, identitate, OBJC-GAP, symptomsd: neatinse."
echo "  Revenire: bash ~/Desktop/Golden/GG-ETAPA2/GG-S8-Instalare.command --revenire   (RTOKEN $RTK)"
echo "  Pasul următor: ejectează discul, pune-l în MacBook, pornește-l, apoi ~/Desktop/Golden/GG-ETAPA2/GG-S8-Dupa.command"
fin "PASS"

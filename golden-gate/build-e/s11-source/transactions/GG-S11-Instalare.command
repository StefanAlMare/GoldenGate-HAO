#!/bin/bash
# GG-S11-Instalare r2 — instalarea S11 (libhao L9 = L6 + MAINSTACK-KEEP r1 [ISS-071] + XPC-USERSESSION r2 [ISS-068]), pe iMac, din contul
# obișnuit, cu MacBook-ul OPRIT și discul E atașat. Parola iMac-ului O DATĂ. Pornirea comenzii = GO-ul fizic unic.
#   O singură tranzacție GG-SNAPSHOT-S11 (--selftest fără disc, --preflight, apoi NUMAI la PASS --apply cu TOKEN-ul lui), snapshot nou peste
#   S10 84C69357: libhao L6 1758a308 -> L9 666f6f2a; K1n a9e66d03 și identitatea r5i 68cacc08 neschimbate.
#   Cryptex (perechea S4 7cf929cb), Data, KC, OBJC-GAP r1, symptomsd, ingress, definițiile: neatinse. AOT: refăcut de hao.aot după primul login.
#   Precondiții: GG-L9-Construire 12.12 15:57 (PASS 56/0) și GG-L9-XUS-Root 16:17 (PASS 27/27) pe exact L9 de mai sus (rapoarte fixate prin sha).
# NU atinge: Cryptex, Data, KC, OCLP, PSP, EFI (necitit), macOS; niciun snapshot nu se șterge (84C69357, C717523B … BE08ECE5 rămân).
# Revenire completă la S10 (disc tot la iMac): bash ~/Desktop/Golden/GG-ETAPA2/GG-S11-Instalare.command --revenire
#   (GG-SNAPSHOT-S11 --rollback: snapshot nou cu conținutul S10 84C69357, selectat pentru pornire).
# După pornire: GG-S11-Dupa (AirDrop o singură dată, bluetoothd/RPIdentity, redirecționări, log stream viu, AOT, regresii, GT 650M).
# Raport: ~/Desktop/Golden/GG-ETAPA2/rapoarte/Instalare-S11-<ora>.txt. Linia finală: GG_S11_INSTALARE=PASS|FAIL.
set -u
G="$HOME/Desktop/Golden"; R="$G/GG-ETAPA2"; TS=$(date +%Y%m%d-%H%M%S); MODE=${1:-}
OUT="$R/rapoarte/Instalare-S11-$TS.txt"; PY=/opt/local/bin/python3.14
S="$G/GG-SNAPSHOT-S11/GG-SNAPSHOT-S11.command"; SSHA=28cdca68a2bdec71bfc57df51a700fbfc7214cabbb48f584136d649269721c5a
L9B="$R/build/libhao-L9.dylib"; L9SHA=666f6f2a9cb33061160a19697bf7ff2e267a507808241d6f421d95cbc846fc0f; L9F="$R/build/libhao-L9-${L9SHA:0:8}.dylib"; L9C="$R/build/L9-candidat.txt"
L9REP="$R/rapoarte/L9-Construire-20261212-155756.txt"; L9REPSHA=4a11101a9185b2d3192598104bcb0e4636b73ea14c4eb4157d5d1a770cc93133
L9XREP="$R/rapoarte/L9-XUS-Root-20261212-161753.txt"; L9XREPSHA=479e9ca4cc02b3c345d09714b625873928c971011d5e2aeb980b957203dcbcfd; L9XRT="$R/build/L9-xus-root.txt"; L9XRTSHA=dac38f34a9ae98c40dc4849c29b72c01c7c75a8d42b15e34856dd7c159c9f0f9
SYS_UUID=588E99C8-6D8A-4B7B-963C-9D4E60DF0864
REF_SNAP=84C69357-6EE3-4BC4-9DD6-770570F78DB8
KEEP="84C69357 C717523B 77A5E856 B5383CCA 45D942CC 852213D1 79F146C4 46BA8228 CC484768 F237AE10 46C43500 473967BD 224990E0 AC9DC9AB 0EAC206B 3E52E2F0 90FEAB55 BE08ECE5"
case "$MODE" in ''|--revenire) ;; *) sed -n '2,12p' "$0" | sed 's/^# \{0,1\}//'; exit 2;; esac
[[ $EUID == 0 ]] && { echo 'Pornește comanda din contul obișnuit (fără sudo); parola se cere o singură dată.'; exit 2; }
mkdir -p "$R/rapoarte" || exit 1
exec > >(while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done | tee "$OUT") 2>&1
KA=""; T0=$(date +%s)
curat() { [[ -n $KA ]] && kill "$KA" 2>/dev/null; KA=""; }
trap curat EXIT
fin() { curat; echo "durata: $(( ($(date +%s)-T0)/60 )) min"; echo "GG_S11_INSTALARE=$1"; echo "Raport: $OUT"; echo "Spune-mi „Gata”."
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
  ls -t "$G"/GG-SNAPSHOT-S11/rapoarte/Snap-S11"$m"-*.txt 2>/dev/null | head -1 > "/tmp/gg-s11-ultim-$$.txt"; }
ultim() { cat "/tmp/gg-s11-ultim-$$.txt" 2>/dev/null; }
echo "GG_S11_INSTALARE start $(date '+%F %T') ${MODE:-(instalare)}"

echo "=== 0. intrări (doar citire)"
[[ -x $PY ]] || stop "lipsește $PY"
[[ -f $S && $(sha "$S") == "$SSHA" ]] || stop "motorul GG-SNAPSHOT-S11 lipsește sau diferă (așteptat ${SSHA:0:8})"
/usr/sbin/diskutil info "$SYS_UUID" >/dev/null 2>&1 || stop "discul E nu e atașat la iMac (volumul GoldenGate-E-R6 nu e găsit); oprește MacBook-ul și atașează discul la iMac"
DEV=$(/usr/sbin/diskutil info "$SYS_UUID" | /usr/bin/awk -F': *' '/Device Identifier/{print $2; exit}')
echo "  disc E: volumul de sistem /dev/$DEV; motorul ${SSHA:0:8} ✓"

if [[ $MODE == --revenire ]]; then
  parola
  echo "=== revenire: GG-SNAPSHOT-S11 --rollback (libhao ca în S10 84C69357, snapshot nou)"
  RT=$(sed -n 's/^RTOKEN=//p' "$(cat "$G/GG-SNAPSHOT-S11/rapoarte/ultima-tranzactie.txt" 2>/dev/null)/ref.env" 2>/dev/null | tail -1)
  [[ -n $RT ]] || stop "nu găsesc tranzacția S11 înregistrată; nimic de revenit (MacBook-ul e pe S10)"
  motor --rollback --approve "$RT"
  RB=$(ultim); [[ -n $RB ]] && grep -q 'GG_SNAP_S11_ROLLBACK=PASS' "$RB" || stop "revenirea nu e PASS (vezi ${RB:-fără raport}); NU porni MacBook-ul; trimite raportul"
  fin "PASS revenire: snapshot nou cu conținutul S10 84C69357 (K1n + identitatea r5i + libhao L6), selectat pentru pornire"
fi

# precondițiile: cele trei probe private, pe exact sha-urile de mai sus; copiile fixate
pin_copy() {  # ETICHETĂ BUILD SHA COPIE
  if [[ ! -f $4 ]]; then [[ -f $2 && $(sha "$2") == "$3" ]] || stop "$1: $2 lipsește sau diferă de ${3:0:8}"; cp -p "$2" "$4" || stop "nu pot face copia fixată $4"; fi
  [[ $(sha "$4") == "$3" ]] || stop "copia fixată $4 nu e ${3:0:8}"; echo "  $1 ${3:0:8} (copia fixată $(basename "$4")) ✓"; }
grep -qx "GG_L9_LIBHAO_SHA256=$L9SHA" "$L9C" 2>/dev/null || stop "build/L9-candidat.txt nu descrie L9 ${L9SHA:0:8}"
grep -qx 'GG_L9_L_ADD=' "$L9C" && grep -qx 'GG_L9_L_REM=' "$L9C" || stop "L9-candidat: exporturile nu sunt identice cu L6"
grep -q '^GG_L9_TREE=.* + 28 XPC-USERSESSION r2 c801dd0d = 4195ee07$' "$L9C" && grep -qx 'GG_L9_XUS=PASS' "$L9C" || stop "L9-candidat: nu e arborele 28 r2 4195ee07 calificat ca root"
[[ -f $L9XRT && $(sha "$L9XRT") == "$L9XRTSHA" ]] && grep -qx "GG_L9_XUS_ROOT_LIBHAO_SHA256=$L9SHA" "$L9XRT" || stop "build/L9-xus-root.txt lipsește sau diferă (așteptat ${L9XRTSHA:0:8})"
[[ -f $L9REP && $(sha "$L9REP") == "$L9REPSHA" ]] && grep -qx 'REZULTAT L9: PASS=56 FAIL=0 INFO=5' "$L9REP" && grep -qx 'GG_L9_VERDICT=PASS' "$L9REP" \
  && grep -q "$L9SHA" "$L9REP" || stop "raportul GG-L9-Construire 15:57 lipsește sau diferă (așteptat ${L9REPSHA:0:8}); nu instalez nimic"
[[ -f $L9XREP && $(sha "$L9XREP") == "$L9XREPSHA" ]] && grep -q '^REZULTAT L9-XUS-Root: PASS=27 FAIL=0 ' "$L9XREP" && grep -qx 'GG_L9_XUS_ROOT=PASS' "$L9XREP" \
  || stop "raportul GG-L9-XUS-Root 16:17 lipsește sau diferă (așteptat ${L9XREPSHA:0:8}); nu instalez nimic"
echo "  L9: $(basename "$L9REP") PASS 56/0 ✓; $(basename "$L9XREP") ca root PASS 27/27 ✓; candidatul = L6 + 27 r1 + 28 r2 (4195ee07), exporturi identice ✓"
pin_copy L9 "$L9B" "$L9SHA" "$L9F"
parola
snapl "$DEV" > /tmp/gg-s11-snaps-$$.txt || stop "nu pot citi snapshoturile de pe /dev/$DEV"
RT=$(grep '|true$' /tmp/gg-s11-snaps-$$.txt | cut -d'|' -f1)
[[ $RT == "$REF_SNAP" ]] || stop "snapshotul selectat pentru pornire e ${RT:-niciunul}, nu 84C69357 (S10); nu schimb nimic"
for k in $KEEP; do grep -q "^$k" /tmp/gg-s11-snaps-$$.txt || stop "snapshotul $k lipsește din lanț; nu schimb nimic"; done
echo "  snapshoturi: $(wc -l < /tmp/gg-s11-snaps-$$.txt | tr -d ' '); selectat pentru pornire 84C69357 (S10) ✓; lanțul complet ✓"
rm -f /tmp/gg-s11-snaps-$$.txt

echo "=== 1. verificarea pachetului, fără disc (~1 min)"
motor --selftest
ST=$(ultim); [[ -n $ST ]] && grep -q 'GG_SNAP_S11_SELFTEST=PASS (' "$ST" || stop "verificarea pachetului nu e PASS (${ST:-fără raport}); nimic scris pe disc"
echo "=== 2. verificarea discului (~3 min, doar citire)"
motor --preflight
PF=$(ultim); [[ -n $PF ]] && grep -q 'GG_SNAP_S11_PREFLIGHT=PASS' "$PF" || stop "verificarea discului nu e PASS (${PF:-fără raport}); nimic scris pe disc, MacBook-ul pornește ca înainte (S10)"
TK=$(sed -n 's/.*TOKEN aplicare : \([0-9a-f]\{10\}\).*/\1/p' "$PF" | tail -1)
RTK=$(sed -n 's/.*TOKEN rollback : \([0-9a-f]\{10\}\).*/\1/p' "$PF" | tail -1)
[[ -n $TK ]] || stop "TOKEN-ul lipsește din $PF; nimic aplicat"
echo "=== 3. aplicarea (~3 min): libhao L9 în snapshotul nou"
motor --apply --approve "$TK"
AP=$(ultim)
if ! { [[ -n $AP ]] && grep -q 'GG_SNAP_S11_APLICARE=PASS' "$AP"; }; then
  grep -q 'GG_SNAP_S11_STARE_FINALA=REFERINTA_RESTAURATA' "${AP:-/dev/null}" \
    && stop "aplicarea nu e PASS, referința restaurată. MacBook-ul pornește ca înainte (S10)" \
    || stop "aplicarea nu e PASS (vezi ${AP:-fără raport}). NU porni MacBook-ul; trimite raportul"
fi
rm -f "/tmp/gg-s11-ultim-$$.txt"
echo "=== gata"
echo "  Snapshot nou: libhao L9 ${L9SHA:0:8} (stiva firului principal păstrată, ISS-071; serviciile per-utilizator cerute din root -> sesiunea consolei, ISS-068); K1n, identitatea r5i, Cryptex S4, Data, KC, OBJC-GAP, symptomsd: neatinse."
echo "  Revenire: bash ~/Desktop/Golden/GG-ETAPA2/GG-S11-Instalare.command --revenire   (RTOKEN $RTK)"
echo "  Pasul următor: ejectează discul, pune-l în MacBook, pornește-l, apoi ~/Desktop/Golden/GG-ETAPA2/GG-S11-Dupa.command"
fin "PASS"

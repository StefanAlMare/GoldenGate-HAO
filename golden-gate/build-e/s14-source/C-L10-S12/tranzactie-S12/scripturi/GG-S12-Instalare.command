#!/bin/bash
# GG-S12-Instalare r2 — instalarea S12 (libhao L10 = L9 + GG-HAO-SWIFT-ACFUNCS r1 [ISS-068: AirDrop dublură, PairVerify Rapport]), pe iMac,
# din contul obișnuit, cu MacBook-ul OPRIT și discul E atașat. Parola iMac-ului O DATĂ. Pornirea comenzii = GO-ul fizic unic.
#   O singură tranzacție GG-SNAPSHOT-S12 (--selftest fără disc, --preflight, apoi NUMAI la PASS --apply cu TOKEN-ul lui), snapshot nou peste
#   S11 41290CA7: libhao L9 666f6f2a -> L10 752866dd; K1n a9e66d03 și identitatea r5i 68cacc08 neschimbate.
#   Cryptex (perechea S4 7cf929cb), Data, KC, OBJC-GAP r1, symptomsd, ingress, definițiile: neatinse. AOT: refăcut de hao.aot după primul login.
#   Precondiție: GG-L10-Construire 13.12 01:00 (PASS 65/0, ACFUNCS PASS) pe exact L10 de mai sus (raport și candidat fixate prin sha).
#   r2 (01:35): r1 cerea în raport linia GG_L10_CONSTRUIRE=PASS, care e scrisă doar pe ecran; acum: VERDICT PASS + ACF PASS + linia de sfârșit.
# NU atinge: Cryptex, Data, KC, OCLP, PSP, EFI (necitit), macOS; niciun snapshot nu se șterge (41290CA7, 84C69357, C717523B … BE08ECE5 rămân).
# Revenire la S11 (disc tot la iMac): bash ~/Desktop/Golden/GG-ETAPA2/GG-S12-Instalare.command --revenire
#   (GG-SNAPSHOT-S12 --rollback: snapshot nou cu conținutul S11 41290CA7, selectat pentru pornire). S10 rămâne prin GG-S11-Instalare --revenire.
# După pornire: GG-S12-Dupa (AirDrop o singură dată pe iMac și iPhone, PairVerify fără ExecuteDistributedTargetError, transferuri SHA-256, regresii).
# Raport: ~/Desktop/Golden/GG-ETAPA2/rapoarte/Instalare-S12-<ora>.txt. Linia finală: GG_S12_INSTALARE=PASS|FAIL.
set -u
G="$HOME/Desktop/Golden"; R="$G/GG-ETAPA2"; TS=$(date +%Y%m%d-%H%M%S); MODE=${1:-}
OUT="$R/rapoarte/Instalare-S12-$TS.txt"; PY=/opt/local/bin/python3.14
S="$G/GG-SNAPSHOT-S12/GG-SNAPSHOT-S12.command"; SSHA=c9a61e53fc9ae54a72bb34b2891b607fb6402842665cd3771394c597c93a6296
L10B="$R/build/libhao-L10.dylib"; L10SHA=752866dd6884ae1005d9a7643127b3ab5053f2de4f7f3a83c35c0197e2e052e7; L10F="$R/build/libhao-L10-${L10SHA:0:8}.dylib"; L10C="$R/build/L10-candidat.txt"; L10CSHA=4196ee0bd4c9dcfd6aacd10aec33b8ed487675484ecd2f0a5c6ab47366e233dd
L10REP="$R/rapoarte/L10-Construire-20261213-010011.txt"; L10REPSHA=950068ff625904579de55a70b6963d7adc40c30170059b75e3f87c9b2157a1f6
SYS_UUID=588E99C8-6D8A-4B7B-963C-9D4E60DF0864
REF_SNAP=41290CA7-AA27-416A-A77B-EAB55C3806CB
KEEP="41290CA7 84C69357 C717523B 77A5E856 B5383CCA 45D942CC 852213D1 79F146C4 46BA8228 CC484768 F237AE10 46C43500 473967BD 224990E0 AC9DC9AB 0EAC206B 3E52E2F0 90FEAB55 BE08ECE5"
case "$MODE" in ''|--revenire) ;; *) sed -n '2,12p' "$0" | sed 's/^# \{0,1\}//'; exit 2;; esac
[[ $EUID == 0 ]] && { echo 'Pornește comanda din contul obișnuit (fără sudo); parola se cere o singură dată.'; exit 2; }
mkdir -p "$R/rapoarte" || exit 1
exec > >(while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done | tee "$OUT") 2>&1
KA=""; T0=$(date +%s)
curat() { [[ -n $KA ]] && kill "$KA" 2>/dev/null; KA=""; }
trap curat EXIT
fin() { curat; echo "durata: $(( ($(date +%s)-T0)/60 )) min"; echo "GG_S12_INSTALARE=$1"; echo "Raport: $OUT"; echo "Spune-mi „Gata”."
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
  ls -t "$G"/GG-SNAPSHOT-S12/rapoarte/Snap-S12"$m"-*.txt 2>/dev/null | head -1 > "/tmp/gg-s12-ultim-$$.txt"; }
ultim() { cat "/tmp/gg-s12-ultim-$$.txt" 2>/dev/null; }
echo "GG_S12_INSTALARE start $(date '+%F %T') ${MODE:-(instalare)}"

echo "=== 0. intrări (doar citire)"
[[ -x $PY ]] || stop "lipsește $PY"
[[ -f $S && $(sha "$S") == "$SSHA" ]] || stop "motorul GG-SNAPSHOT-S12 lipsește sau diferă (așteptat ${SSHA:0:8})"
/usr/sbin/diskutil info "$SYS_UUID" >/dev/null 2>&1 || stop "discul E nu e atașat la iMac (volumul GoldenGate-E-R6 nu e găsit); oprește MacBook-ul și atașează discul la iMac"
DEV=$(/usr/sbin/diskutil info "$SYS_UUID" | /usr/bin/awk -F': *' '/Device Identifier/{print $2; exit}')
echo "  disc E: volumul de sistem /dev/$DEV; motorul ${SSHA:0:8} ✓"

if [[ $MODE == --revenire ]]; then
  parola
  echo "=== revenire: GG-SNAPSHOT-S12 --rollback (libhao ca în S11 41290CA7, snapshot nou)"
  RT=$(sed -n 's/^RTOKEN=//p' "$(cat "$G/GG-SNAPSHOT-S12/rapoarte/ultima-tranzactie.txt" 2>/dev/null)/ref.env" 2>/dev/null | tail -1)
  [[ -n $RT ]] || stop "nu găsesc tranzacția S12 înregistrată; nimic de revenit (MacBook-ul e pe S11)"
  motor --rollback --approve "$RT"
  RB=$(ultim); [[ -n $RB ]] && grep -q 'GG_SNAP_S12_ROLLBACK=PASS' "$RB" || stop "revenirea nu e PASS (vezi ${RB:-fără raport}); NU porni MacBook-ul; trimite raportul"
  fin "PASS revenire: snapshot nou cu conținutul S11 41290CA7 (K1n + identitatea r5i + libhao L9), selectat pentru pornire"
fi

# precondițiile: cele trei probe private, pe exact sha-urile de mai sus; copiile fixate
pin_copy() {  # ETICHETĂ BUILD SHA COPIE
  if [[ ! -f $4 ]]; then [[ -f $2 && $(sha "$2") == "$3" ]] || stop "$1: $2 lipsește sau diferă de ${3:0:8}"; cp -p "$2" "$4" || stop "nu pot face copia fixată $4"; fi
  [[ $(sha "$4") == "$3" ]] || stop "copia fixată $4 nu e ${3:0:8}"; echo "  $1 ${3:0:8} (copia fixată $(basename "$4")) ✓"; }
[[ -f $L10C && $(sha "$L10C") == "$L10CSHA" ]] && grep -qx "GG_L10_LIBHAO_SHA256=$L10SHA" "$L10C" || stop "build/L10-candidat.txt lipsește, diferă (așteptat ${L10CSHA:0:8}) sau nu descrie L10 ${L10SHA:0:8}"
grep -qx 'GG_L10_L_ADD=' "$L10C" && grep -qx 'GG_L10_L_REM=' "$L10C" || stop "L10-candidat: exporturile nu sunt identice cu L9"
grep -qx 'GG_L10_TREE=L9 4195ee07 (L8 42612d45 + 28 XPC-USERSESSION r2 c801dd0d) + 29 SWIFT-ACFUNCS r1 4a50cf88 = c29c81e2' "$L10C" || stop "L10-candidat: nu e arborele L9 + 29 r1 = c29c81e2"
[[ -f $L10REP && $(sha "$L10REP") == "$L10REPSHA" ]] && grep -qx 'REZULTAT L10: PASS=65 FAIL=0 INFO=5' "$L10REP" && grep -qx 'GG_L10_VERDICT=PASS' "$L10REP" \
  && grep -qx 'GG_L10_ACF=PASS' "$L10REP" && grep -qx 'GG_L10_CONSTRUIRE_END 2026-12-13 01:19:50' "$L10REP" && grep -q "$L10SHA" "$L10REP" || stop "raportul GG-L10-Construire 01:00 lipsește sau diferă (așteptat ${L10REPSHA:0:8}); nu instalez nimic"
echo "  L10: $(basename "$L10REP") PASS 65/0, ACFUNCS PASS ✓; candidatul = L9 + 29 SWIFT-ACFUNCS r1 (c29c81e2), exporturi identice ✓"
pin_copy L10 "$L10B" "$L10SHA" "$L10F"
[[ -f $R/build/libhao-L9-666f6f2a.dylib && $(sha "$R/build/libhao-L9-666f6f2a.dylib") == 666f6f2a9cb33061160a19697bf7ff2e267a507808241d6f421d95cbc846fc0f ]] || stop "copia fixată libhao-L9-666f6f2a.dylib (baza exporturilor) lipsește sau diferă"
parola
snapl "$DEV" > /tmp/gg-s12-snaps-$$.txt || stop "nu pot citi snapshoturile de pe /dev/$DEV"
RT=$(grep '|true$' /tmp/gg-s12-snaps-$$.txt | cut -d'|' -f1)
[[ $RT == "$REF_SNAP" ]] || stop "snapshotul selectat pentru pornire e ${RT:-niciunul}, nu 41290CA7 (S11); nu schimb nimic"
for k in $KEEP; do grep -q "^$k" /tmp/gg-s12-snaps-$$.txt || stop "snapshotul $k lipsește din lanț; nu schimb nimic"; done
echo "  snapshoturi: $(wc -l < /tmp/gg-s12-snaps-$$.txt | tr -d ' '); selectat pentru pornire 41290CA7 (S11) ✓; lanțul complet ✓"
rm -f /tmp/gg-s12-snaps-$$.txt

echo "=== 1. verificarea pachetului, fără disc (~1 min)"
motor --selftest
ST=$(ultim); [[ -n $ST ]] && grep -q 'GG_SNAP_S12_SELFTEST=PASS (' "$ST" || stop "verificarea pachetului nu e PASS (${ST:-fără raport}); nimic scris pe disc"
echo "=== 2. verificarea discului (~3 min, doar citire)"
motor --preflight
PF=$(ultim); [[ -n $PF ]] && grep -q 'GG_SNAP_S12_PREFLIGHT=PASS' "$PF" || stop "verificarea discului nu e PASS (${PF:-fără raport}); nimic scris pe disc, MacBook-ul pornește ca înainte (S11)"
TK=$(sed -n 's/.*TOKEN aplicare : \([0-9a-f]\{10\}\).*/\1/p' "$PF" | tail -1)
RTK=$(sed -n 's/.*TOKEN rollback : \([0-9a-f]\{10\}\).*/\1/p' "$PF" | tail -1)
[[ -n $TK ]] || stop "TOKEN-ul lipsește din $PF; nimic aplicat"
echo "=== 3. aplicarea (~3 min): libhao L10 în snapshotul nou"
motor --apply --approve "$TK"
AP=$(ultim)
if ! { [[ -n $AP ]] && grep -q 'GG_SNAP_S12_APLICARE=PASS' "$AP"; }; then
  grep -q 'GG_SNAP_S12_STARE_FINALA=REFERINTA_RESTAURATA' "${AP:-/dev/null}" \
    && stop "aplicarea nu e PASS, referința restaurată. MacBook-ul pornește ca înainte (S11)" \
    || stop "aplicarea nu e PASS (vezi ${AP:-fără raport}). NU porni MacBook-ul; trimite raportul"
fi
rm -f "/tmp/gg-s12-ultim-$$.txt"
echo "=== gata"
echo "  Snapshot nou: libhao L10 ${L10SHA:0:8} (țintele actorilor Swift distributed din cod oaspete vizibile pentru runtime-ul nativ, ISS-068); K1n, identitatea r5i, Cryptex S4, Data, KC, OBJC-GAP, symptomsd: neatinse."
echo "  Revenire: bash ~/Desktop/Golden/GG-ETAPA2/GG-S12-Instalare.command --revenire   (RTOKEN $RTK)"
echo "  Pasul următor: ejectează discul, pune-l în MacBook, pornește-l, apoi ~/Desktop/Golden/GG-ETAPA2/GG-S12-Dupa.command"
fin "PASS"

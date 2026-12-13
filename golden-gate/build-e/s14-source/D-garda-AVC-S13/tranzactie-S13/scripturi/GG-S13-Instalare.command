#!/bin/bash
# GG-S13-Instalare r1 — instalarea S13 (garda AVC r1 = GG-HAO-AVC-GROUPGUARD [ISS-034: apelul video FaceTime cu iPhone-ul respins
# pentru că grupul cam2 e doar HEVC]), pe iMac, din contul obișnuit, cu MacBook-ul OPRIT și discul E atașat. Parola iMac-ului O DATĂ.
# Pornirea comenzii = GO-ul fizic unic.
#   O singură tranzacție GG-SNAPSHOT-S13 (--selftest fără disc, --preflight, apoi NUMAI la PASS --apply cu TOKEN-ul lui), snapshot nou peste
#   S12 3DA267B4: + usr/lib/hao/libGGAVCGuard.dylib 3ca93b44; usr/libexec/avconferenced Apple 3c6e0c08 -> 0761d373 (+ LC_LOAD_DYLIB al gărzii,
#   ad hoc, identificator/drepturi/flaguri păstrate). libhao L10, K1n, identitatea r5i, Cryptex (perechea S4 7cf929cb), Data, KC, OBJC-GAP,
#   symptomsd, ingress, definițiile, AOT: neatinse.
#   Precondiție: calificarea GG-S12-GardaAVC-Calificare r2 PASS (GardaAVC-Calificare-20261213-042741.txt) pe exact garda și candidatul de mai sus (raport fixat prin sha).
# NU atinge: Cryptex, Data, KC, OCLP, PSP, EFI (necitit), macOS în afara celor 2 căi; niciun snapshot nu se șterge (3DA267B4 … BE08ECE5 rămân).
# Revenire la S12 (disc tot la iMac): bash ~/Desktop/Golden/GG-ETAPA2/GG-S13-Instalare.command --revenire
#   (GG-SNAPSHOT-S13 --rollback: snapshot nou cu conținutul S12 3DA267B4, selectat pentru pornire). Comutator fără reinstalare: GGAVCGroupGuardOff.
# După pornire: GG-S13-Dupa (garda încărcată în avconferenced, microfon/cameră, apel video FaceTime cu iPhone-ul, regresii).
# Raport: ~/Desktop/Golden/GG-ETAPA2/rapoarte/Instalare-S13-<ora>.txt. Linia finală: GG_S13_INSTALARE=PASS|FAIL.
set -u
G="$HOME/Desktop/Golden"; R="$G/GG-ETAPA2"; TS=$(date +%Y%m%d-%H%M%S); MODE=${1:-}
OUT="$R/rapoarte/Instalare-S13-$TS.txt"; PY=/opt/local/bin/python3.14
S="$G/GG-SNAPSHOT-S13/GG-SNAPSHOT-S13.command"; SSHA=52f8559445000cf2c3de5e00fd24b19c8d00650bfb124eddb1a325abbab26f98
QREP="$R/rapoarte/GardaAVC-Calificare-20261213-042741.txt"; QREPSHA=7b63623cd0344118f7793bfb06fb052dc014f0711c7950ab88e2f4ef28bd587d
ASHA=3ca93b44964e77159f37b73b4cf1b6b67ada6dada4c922ba0e53b9a75f9e2fc9; VSHA=0761d37396ec4c447b17e3337e670004d37106f7e100b950ee9cc0368b87bc36; VOLD=3c6e0c08a672a597971e531d5bbd56fa960c187e4ba5bbefc36349978446cc00
AF="$R/build/libGGAVCGuard-${ASHA:0:8}.dylib"; VF="$R/build/avconferenced-gavc-${VSHA:0:8}"
SYS_UUID=588E99C8-6D8A-4B7B-963C-9D4E60DF0864
REF_SNAP=3DA267B4-0905-4FF0-8D53-01AF23D44D0F
KEEP="3DA267B4 41290CA7 84C69357 C717523B 77A5E856 B5383CCA 45D942CC 852213D1 79F146C4 46BA8228 CC484768 F237AE10 46C43500 473967BD 224990E0 AC9DC9AB 0EAC206B 3E52E2F0 90FEAB55 BE08ECE5"
case "$MODE" in ''|--revenire) ;; *) sed -n '2,12p' "$0" | sed 's/^# \{0,1\}//'; exit 2;; esac
[[ $EUID == 0 ]] && { echo 'Pornește comanda din contul obișnuit (fără sudo); parola se cere o singură dată.'; exit 2; }
mkdir -p "$R/rapoarte" || exit 1
exec > >(while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done | tee "$OUT") 2>&1
KA=""; T0=$(date +%s)
curat() { [[ -n $KA ]] && kill "$KA" 2>/dev/null; KA=""; }
trap curat EXIT
fin() { curat; echo "durata: $(( ($(date +%s)-T0)/60 )) min"; echo "GG_S13_INSTALARE=$1"; echo "Raport: $OUT"; echo "Spune-mi „Gata”."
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
  ls -t "$G"/GG-SNAPSHOT-S13/rapoarte/Snap-S13"$m"-*.txt 2>/dev/null | head -1 > "/tmp/gg-s13-ultim-$$.txt"; }
ultim() { cat "/tmp/gg-s13-ultim-$$.txt" 2>/dev/null; }
echo "GG_S13_INSTALARE start $(date '+%F %T') ${MODE:-(instalare)}"

echo "=== 0. intrări (doar citire)"
[[ -x $PY ]] || stop "lipsește $PY"
[[ -f $S && $(sha "$S") == "$SSHA" ]] || stop "motorul GG-SNAPSHOT-S13 lipsește sau diferă (așteptat ${SSHA:0:8})"
/usr/sbin/diskutil info "$SYS_UUID" >/dev/null 2>&1 || stop "discul E nu e atașat la iMac (volumul GoldenGate-E-R6 nu e găsit); oprește MacBook-ul și atașează discul la iMac"
DEV=$(/usr/sbin/diskutil info "$SYS_UUID" | /usr/bin/awk -F': *' '/Device Identifier/{print $2; exit}')
echo "  disc E: volumul de sistem /dev/$DEV; motorul ${SSHA:0:8} ✓"

if [[ $MODE == --revenire ]]; then
  parola
  echo "=== revenire: GG-SNAPSHOT-S13 --rollback (avconferenced Apple și fără gardă, ca în S12 3DA267B4, snapshot nou)"
  RT=$(sed -n 's/^RTOKEN=//p' "$(cat "$G/GG-SNAPSHOT-S13/rapoarte/ultima-tranzactie.txt" 2>/dev/null)/ref.env" 2>/dev/null | tail -1)
  [[ -n $RT ]] || stop "nu găsesc tranzacția S13 înregistrată; nimic de revenit (MacBook-ul e pe S12)"
  motor --rollback --approve "$RT"
  RB=$(ultim); [[ -n $RB ]] && grep -q 'GG_SNAP_S13_ROLLBACK=PASS' "$RB" || stop "revenirea nu e PASS (vezi ${RB:-fără raport}); NU porni MacBook-ul; trimite raportul"
  fin "PASS revenire: snapshot nou cu conținutul S12 3DA267B4 (libhao L10, avconferenced Apple, fără libGGAVCGuard), selectat pentru pornire"
fi

# precondițiile: cele trei probe private, pe exact sha-urile de mai sus; copiile fixate
pin_copy() {  # ETICHETĂ BUILD SHA COPIE
  if [[ ! -f $4 ]]; then [[ -f $2 && $(sha "$2") == "$3" ]] || stop "$1: $2 lipsește sau diferă de ${3:0:8}"; cp -p "$2" "$4" || stop "nu pot face copia fixată $4"; fi
  [[ $(sha "$4") == "$3" ]] || stop "copia fixată $4 nu e ${3:0:8}"; echo "  $1 ${3:0:8} (copia fixată $(basename "$4")) ✓"; }
[[ -f $QREP && $(sha "$QREP") == "$QREPSHA" ]] || stop "raportul calificării $(basename "$QREP") lipsește sau diferă (așteptat ${QREPSHA:0:8}); nu instalez nimic"
grep -q 'GG_GAVC_CALIFICARE r2 start' "$QREP" && grep -q '] GG_GAVC_CALIFICARE=PASS$' "$QREP" && grep -q 'REZULTAT: PASS=16 FAIL=0$' "$QREP" \
  && grep -q "GG_GAVC_BUILD=libGGAVCGuard.dylib sha256 $ASHA " "$QREP" && grep -q "GG_GAVC_CANDIDAT=avconferenced $VOLD → $VSHA " "$QREP" \
  || stop "calificarea r2 nu e PASS 16/0 pe garda ${ASHA:0:8} și candidatul ${VSHA:0:8} (vezi $(basename "$QREP")); nu instalez nimic"
QB=$(sed -n 's/.*GG_GAVC_CANDIDAT=.* în \(.*\)\/out (neinstalat)$/\1/p' "$QREP" | tail -1)
[[ -n $QB && -d $QB/out ]] || stop "dosarul calificării nu e găsit ($QB)"
echo "  calificarea: $(basename "$QREP") PASS 16/0 (garda pe AVConference-ul real, candidatul determinist, drepturi identice) ✓"
pin_copy garda "$QB/out/libGGAVCGuard.dylib" "$ASHA" "$AF"
pin_copy avconferenced "$QB/out/avconferenced" "$VSHA" "$VF"
parola
snapl "$DEV" > /tmp/gg-s13-snaps-$$.txt || stop "nu pot citi snapshoturile de pe /dev/$DEV"
RT=$(grep '|true$' /tmp/gg-s13-snaps-$$.txt | cut -d'|' -f1)
[[ $RT == "$REF_SNAP" ]] || stop "snapshotul selectat pentru pornire e ${RT:-niciunul}, nu 3DA267B4 (S12); nu schimb nimic"
for k in $KEEP; do grep -q "^$k" /tmp/gg-s13-snaps-$$.txt || stop "snapshotul $k lipsește din lanț; nu schimb nimic"; done
echo "  snapshoturi: $(wc -l < /tmp/gg-s13-snaps-$$.txt | tr -d ' '); selectat pentru pornire 3DA267B4 (S12) ✓; lanțul complet ✓"
rm -f /tmp/gg-s13-snaps-$$.txt

echo "=== 1. verificarea pachetului, fără disc (~1 min)"
motor --selftest
ST=$(ultim); [[ -n $ST ]] && grep -q 'GG_SNAP_S13_SELFTEST=PASS (' "$ST" || stop "verificarea pachetului nu e PASS (${ST:-fără raport}); nimic scris pe disc"
echo "=== 2. verificarea discului (~3 min, doar citire)"
motor --preflight
PF=$(ultim); [[ -n $PF ]] && grep -q 'GG_SNAP_S13_PREFLIGHT=PASS' "$PF" || stop "verificarea discului nu e PASS (${PF:-fără raport}); nimic scris pe disc, MacBook-ul pornește ca înainte (S12)"
TK=$(sed -n 's/.*TOKEN aplicare : \([0-9a-f]\{10\}\).*/\1/p' "$PF" | tail -1)
RTK=$(sed -n 's/.*TOKEN rollback : \([0-9a-f]\{10\}\).*/\1/p' "$PF" | tail -1)
[[ -n $TK ]] || stop "TOKEN-ul lipsește din $PF; nimic aplicat"
echo "=== 3. aplicarea (~3 min): garda AVC (libGGAVCGuard + avconferenced) în snapshotul nou"
motor --apply --approve "$TK"
AP=$(ultim)
if ! { [[ -n $AP ]] && grep -q 'GG_SNAP_S13_APLICARE=PASS' "$AP"; }; then
  grep -q 'GG_SNAP_S13_STARE_FINALA=REFERINTA_RESTAURATA' "${AP:-/dev/null}" \
    && stop "aplicarea nu e PASS, referința restaurată. MacBook-ul pornește ca înainte (S12)" \
    || stop "aplicarea nu e PASS (vezi ${AP:-fără raport}). NU porni MacBook-ul; trimite raportul"
fi
rm -f "/tmp/gg-s13-ultim-$$.txt"
echo "=== gata"
echo "  Snapshot nou: garda AVC r1 (libGGAVCGuard ${ASHA:0:8}, avconferenced ${VSHA:0:8}; grupul video nedecodabil local se omite, ISS-034); libhao L10, K1n, identitatea r5i, Cryptex S4, Data, KC, OBJC-GAP, symptomsd: neatinse."
echo "  Revenire: bash ~/Desktop/Golden/GG-ETAPA2/GG-S13-Instalare.command --revenire   (RTOKEN $RTK)"
echo "  Pasul următor: ejectează discul, pune-l în MacBook, pornește-l, apoi ~/Desktop/Golden/GG-ETAPA2/GG-S13-Dupa.command"
fin "PASS"

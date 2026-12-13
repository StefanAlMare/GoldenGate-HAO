#!/bin/bash
# GG-S14-Instalare r1 — instalarea S14, pe iMac, din contul obișnuit, cu MacBook-ul OPRIT și discul E atașat. Parola iMac-ului O DATĂ.
#   Pornirea comenzii = GO-ul fizic unic. Două reparații într-o singură tranzacție GG-SNAPSHOT-S14 (--selftest fără disc, --preflight, apoi NUMAI
#   la PASS --apply cu TOKEN-ul lui), snapshot nou peste S13 0B3BFE8B:
#   - GG-ISS-076/073 (apelul apare pe MacBook după 11–15 s: FaceTime și Telefon pornesc fără cache-ul HAO, pe care sandbox-ul nu le lasă să-l
#     citească din /private/var/db/hao): cele 958 cache-uri ale libhao L10 se copiază în usr/lib/hao/aot (exact manifestul 791127ab; Data doar citit).
#   - GG-ISS-034 (FaceTime cu iPhone-ul fără sunet și imagine): usr/lib/hao/libGGAVCGuard.dylib r1 3ca93b44 -> r2 83589c26 (versiunea 1.0.0).
#   avconferenced 0761d373, libhao L10, K1n, identitatea r5i, Cryptex (perechea S4 7cf929cb), KC, OBJC-GAP, symptomsd, ingress, definițiile: neatinse.
#   Precondiție: GG-S14-Pregatire PASS 21/0 (S14-Pregatire-20261213-182053.txt), fixat prin sha, cu exact garda și manifestul de mai sus.
# NU atinge: Cryptex, Data (doar citit), KC, OCLP, PSP, EFI (necitit); niciun snapshot nu se șterge (0B3BFE8B … BE08ECE5 rămân).
# Revenire la S13 (disc tot la iMac): bash ~/Desktop/Golden/GG-ETAPA2/GG-S14-Instalare.command --revenire
#   (GG-SNAPSHOT-S14 --rollback: snapshot nou cu conținutul S13 0B3BFE8B, selectat pentru pornire). Comutator fără reinstalare: GGAVCGroupGuardOff.
# După pornire: GG-S14-Dupa (întârzierea apelurilor FaceTime și de mobil, garda r2, regresii).
# Raport: ~/Desktop/Golden/GG-ETAPA2/rapoarte/Instalare-S14-<ora>.txt. Linia finală: GG_S14_INSTALARE=PASS|FAIL.
set -u
G="$HOME/Desktop/Golden"; R="$G/GG-ETAPA2"; TS=$(date +%Y%m%d-%H%M%S); MODE=${1:-}
OUT="$R/rapoarte/Instalare-S14-$TS.txt"; PY=/opt/local/bin/python3.14
S="$G/GG-SNAPSHOT-S14/GG-SNAPSHOT-S14.command"; SSHA=9b6afb969f4c7d66641211c276f0bc145992eb5b6a8b74193e9836af09382895
PREP="$R/rapoarte/S14-Pregatire-20261213-182053.txt"; PREPSHA=6da8a4afaee9008bfc9aa03f988856304acbfeb3c9681c8636c9c8d821548f3f
ASHA=83589c2603617a0f19304c3b629fb83f7db7749d0908dffae23e1be24934d171; AUUID=00A9B8D4-A5E2-304A-A3A0-99AA68280700; VAVC=0761d37396ec4c447b17e3337e670004d37106f7e100b950ee9cc0368b87bc36
AF="$R/build/libGGAVCGuard-${ASHA:0:8}.dylib"
MSRC="$G/GG-S14/aot/GG-S14-AOT-manifest-20261213-182053.txt"; MSHA=791127abc2814cab5ba2c95b4efe965ab00f2198b540eb81a7965d1777fc6a12; ON=958; OB=3862394407; OGEN=0b9606298be234608c1719e2dec3e8d9
MF="$R/build/GG-S14-AOT-manifest-${MSHA:0:8}.txt"
SYS_UUID=588E99C8-6D8A-4B7B-963C-9D4E60DF0864
REF_SNAP=0B3BFE8B-BA2A-483B-9D04-17C16886CD20
KEEP="0B3BFE8B 3DA267B4 41290CA7 84C69357 C717523B 77A5E856 B5383CCA 45D942CC 852213D1 79F146C4 46BA8228 CC484768 F237AE10 46C43500 473967BD 224990E0 AC9DC9AB 0EAC206B 3E52E2F0 90FEAB55 BE08ECE5"
case "$MODE" in ''|--revenire) ;; *) sed -n '2,12p' "$0" | sed 's/^# \{0,1\}//'; exit 2;; esac
[[ $EUID == 0 ]] && { echo 'Pornește comanda din contul obișnuit (fără sudo); parola se cere o singură dată.'; exit 2; }
mkdir -p "$R/rapoarte" || exit 1
exec > >(while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done | tee "$OUT") 2>&1
KA=""; T0=$(date +%s)
curat() { [[ -n $KA ]] && kill "$KA" 2>/dev/null; KA=""; }
trap curat EXIT
fin() { curat; echo "durata: $(( ($(date +%s)-T0)/60 )) min"; echo "GG_S14_INSTALARE=$1"; echo "Raport: $OUT"; echo "Spune-mi „Gata”."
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
  ls -t "$G"/GG-SNAPSHOT-S14/rapoarte/Snap-S14"$m"-*.txt 2>/dev/null | head -1 > "/tmp/gg-s14-ultim-$$.txt"; }
ultim() { cat "/tmp/gg-s14-ultim-$$.txt" 2>/dev/null; }
echo "GG_S14_INSTALARE start $(date '+%F %T') ${MODE:-(instalare)}"

echo "=== 0. intrări (doar citire)"
[[ -x $PY ]] || stop "lipsește $PY"
[[ -f $S && $(sha "$S") == "$SSHA" ]] || stop "motorul GG-SNAPSHOT-S14 lipsește sau diferă (așteptat ${SSHA:0:8})"
/usr/sbin/diskutil info "$SYS_UUID" >/dev/null 2>&1 || stop "discul E nu e atașat la iMac (volumul GoldenGate-E-R6 nu e găsit); oprește MacBook-ul și atașează discul la iMac"
DEV=$(/usr/sbin/diskutil info "$SYS_UUID" | /usr/bin/awk -F': *' '/Device Identifier/{print $2; exit}')
echo "  disc E: volumul de sistem /dev/$DEV; motorul ${SSHA:0:8} ✓"

if [[ $MODE == --revenire ]]; then
  parola
  echo "=== revenire: GG-SNAPSHOT-S14 --rollback (garda r1 și usr/lib/hao/aot gol, ca în S13 0B3BFE8B, snapshot nou)"
  RT=$(sed -n 's/^RTOKEN=//p' "$(cat "$G/GG-SNAPSHOT-S14/rapoarte/ultima-tranzactie.txt" 2>/dev/null)/ref.env" 2>/dev/null | tail -1)
  [[ -n $RT ]] || stop "nu găsesc tranzacția S14 înregistrată; nimic de revenit (MacBook-ul e pe S13)"
  motor --rollback --approve "$RT"
  RB=$(ultim); [[ -n $RB ]] && grep -q 'GG_SNAP_S14_ROLLBACK=PASS' "$RB" || stop "revenirea nu e PASS (vezi ${RB:-fără raport}); NU porni MacBook-ul; trimite raportul"
  fin "PASS revenire: snapshot nou cu conținutul S13 0B3BFE8B (garda r1 3ca93b44, avconferenced 0761d373, libhao L10, usr/lib/hao/aot gol), selectat pentru pornire"
fi

# precondiția: GG-S14-Pregatire PASS pe exact garda și manifestul de mai sus; copiile fixate
pin_copy() {  # ETICHETĂ BUILD SHA COPIE
  if [[ ! -f $4 ]]; then [[ -f $2 && $(sha "$2") == "$3" ]] || stop "$1: $2 lipsește sau diferă de ${3:0:8}"; cp -p "$2" "$4" || stop "nu pot face copia fixată $4"; fi
  [[ $(sha "$4") == "$3" ]] || stop "copia fixată $4 nu e ${3:0:8}"; echo "  $1 ${3:0:8} (copia fixată $(basename "$4")) ✓"; }
[[ -f $PREP && $(sha "$PREP") == "$PREPSHA" ]] || stop "raportul pregătirii $(basename "$PREP") lipsește sau diferă (așteptat ${PREPSHA:0:8}); nu instalez nimic"
grep -q 'GG_S14_PREGATIRE r1 start' "$PREP" && grep -q '] GG_S14_PREGATIRE=PASS$' "$PREP" && grep -q '] REZULTAT: PASS=21 FAIL=0$' "$PREP" \
  && grep -qF "GG_GAVC_BUILD=libGGAVCGuard.dylib sha256 $ASHA UUID $AUUID; " "$PREP" \
  && grep -qF "GG_GAVC_V=avconferenced $VAVC (S13, neschimbat; LC_LOAD_DYLIB /usr/lib/hao/libGGAVCGuard.dylib compat 1.0.0)" "$PREP" \
  && grep -qF "GG_GAVC_CANDIDAT=garda r2 libGGAVCGuard.dylib sha256 $ASHA UUID $AUUID; în " "$PREP" \
  && grep -qF "/GG-S14/aot/$(basename "$MSRC") sha256 $MSHA; $ON fișiere, $OB octeți; generația libhao $OGEN" "$PREP" \
  && grep -qF '] GG_AOT_SANDBOX=refuzuri pe /usr/lib/hao în 3 h: 0; ' "$PREP" \
  || stop "pregătirea nu e PASS 21/0 pe garda r2 ${ASHA:0:8} și manifestul ${MSHA:0:8} (vezi $(basename "$PREP")); nu instalez nimic"
QB=$(sed -n 's/.*GG_GAVC_CANDIDAT=garda r2 .* \(\/[^ ]*\)\/out (neinstalat); .*/\1/p' "$PREP" | tail -1)   # regex ASCII (calea fără spații)
[[ -n $QB && -d $QB/out ]] || stop "dosarul pregătirii nu e găsit ($QB)"
echo "  pregătirea: $(basename "$PREP") PASS 21/0 (garda r2 versiunea 1.0.0 testată pe MacBook; manifestul cache-urilor; 0 refuzuri sandbox pe /usr/lib/hao) ✓"
pin_copy garda-r2 "$QB/out/libGGAVCGuard.dylib" "$ASHA" "$AF"
pin_copy manifest-aot "$MSRC" "$MSHA" "$MF"
[[ $(grep -c '^[0-9a-f]\{64\}  [0-9]*  [0-9a-f]\{32\}\.aot$' "$MF") == "$ON" ]] || stop "manifestul fixat nu are $ON cache-uri"
parola
snapl "$DEV" > /tmp/gg-s14-snaps-$$.txt || stop "nu pot citi snapshoturile de pe /dev/$DEV"
RT=$(grep '|true$' /tmp/gg-s14-snaps-$$.txt | cut -d'|' -f1)
[[ $RT == "$REF_SNAP" ]] || stop "snapshotul selectat pentru pornire e ${RT:-niciunul}, nu 0B3BFE8B (S13); nu schimb nimic"
for k in $KEEP; do grep -q "^$k" /tmp/gg-s14-snaps-$$.txt || stop "snapshotul $k lipsește din lanț; nu schimb nimic"; done
echo "  snapshoturi: $(wc -l < /tmp/gg-s14-snaps-$$.txt | tr -d ' '); selectat pentru pornire 0B3BFE8B (S13) ✓; lanțul complet ✓"
rm -f /tmp/gg-s14-snaps-$$.txt

echo "=== 1. verificarea pachetului, fără disc (~1 min)"
motor --selftest
ST=$(ultim); [[ -n $ST ]] && grep -q 'GG_SNAP_S14_SELFTEST=PASS (' "$ST" || stop "verificarea pachetului nu e PASS (${ST:-fără raport}); nimic scris pe disc"
echo "=== 2. verificarea discului (~6 min, doar citire; include cele 958 cache-uri de pe Data)"
motor --preflight
PF=$(ultim); [[ -n $PF ]] && grep -q 'GG_SNAP_S14_PREFLIGHT=PASS' "$PF" || stop "verificarea discului nu e PASS (${PF:-fără raport}); nimic scris pe disc, MacBook-ul pornește ca înainte (S13)"
TK=$(sed -n 's/.*TOKEN aplicare : \([0-9a-f]\{10\}\).*/\1/p' "$PF" | tail -1)
RTK=$(sed -n 's/.*TOKEN rollback : \([0-9a-f]\{10\}\).*/\1/p' "$PF" | tail -1)
[[ -n $TK ]] || stop "TOKEN-ul lipsește din $PF; nimic aplicat"
echo "=== 3. aplicarea (~10 min): garda AVC r2 și cele 958 cache-uri HAO în usr/lib/hao/aot, în snapshotul nou"
motor --apply --approve "$TK"
AP=$(ultim)
if ! { [[ -n $AP ]] && grep -q 'GG_SNAP_S14_APLICARE=PASS' "$AP"; }; then
  grep -q 'GG_SNAP_S14_STARE_FINALA=REFERINTA_RESTAURATA' "${AP:-/dev/null}" \
    && stop "aplicarea nu e PASS, referința restaurată. MacBook-ul pornește ca înainte (S13)" \
    || stop "aplicarea nu e PASS (vezi ${AP:-fără raport}). NU porni MacBook-ul; trimite raportul"
fi
rm -f "/tmp/gg-s14-ultim-$$.txt"
echo "=== gata"
echo "  Snapshot nou: cele $ON cache-uri HAO în usr/lib/hao/aot (manifestul ${MSHA:0:8}, ISS-076/073); garda AVC r2 (libGGAVCGuard ${ASHA:0:8}, ISS-034); avconferenced ${VAVC:0:8}, libhao L10, K1n, identitatea r5i, Cryptex S4, KC, OBJC-GAP, symptomsd: neatinse; Data doar citit."
echo "  Revenire: bash ~/Desktop/Golden/GG-ETAPA2/GG-S14-Instalare.command --revenire   (RTOKEN $RTK)"
echo "  Pasul următor: ejectează discul, pune-l în MacBook, pornește-l, apoi ~/Desktop/Golden/GG-ETAPA2/GG-S14-Dupa.command"
fin "PASS"

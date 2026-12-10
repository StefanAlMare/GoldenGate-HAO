#!/bin/bash
# GG-S2-Instalare — sesiunea de disc a etapei 2: camera (GG-ISS-028 cmio, GG-ISS-043 pastila verde), mandatul §11.
# Rulează pe iMac, din contul obișnuit, cu MacBook-ul OPRIT și discul E atașat la iMac. Parola iMac-ului se cere O DATĂ.
# Pornirea comenzii de către Alex = GO-ul explicit pentru cele 2 etape de mai jos (nimic nu se șterge, niciun snapshot eliminat).
#
#   1. Identitatea r5e 208e1ed1 -> r5f a0a3a1af, O SINGURĂ tranzacție: GG-SNAPSHOT-S2 --preflight, apoi NUMAI la PASS --apply cu
#      TOKEN-ul lui; updatePreboot + bless --create-snapshot (snapshot nou peste 46C43500). r5f admite și adaptorul R6E 41549E3B
#      din cache-ul de acum, deci după pasul 1 MacBook-ul e coerent chiar dacă pasul 2 nu se face.
#   2. Cryptex (Preboot/<grup>/cryptex1/current/): os.dmg + os.clone.dmg := os.dmg-ul din ultima GG-S2-Construire PASS
#      (R6E + garda GG-LEGACY-GL-TSD-GUARD r4: adaptorul S2 17B4A9E9 în cache, o instanță; _pthread_key_create/_delete și
#      MTLCreateSystemDefaultDevice/MTLCopyAllDevices → adaptor; WithObserver neredirecționat și neinterpus, 24 sloturi = R7R4).
#      Revenire automată la perechea R6E a7708f62 (copia de pe iMac, verificată SHA-256) dacă orice pas eșuează.
#
# Fișierele atinse, exact:
#   /usr/lib/hao/libhao_identity.dylib                înlocuit r5e 208e1ed1 -> r5f a0a3a1af (volumul de sistem, snapshot nou)
#   Preboot/<grup>/ (updatePreboot, ca la fazele anterioare) și snapshotul nou creat de bless
#   Preboot/<grup>/cryptex1/current/os.dmg            înlocuit (R6E a7708f62 -> os.dmg S2)
#   Preboot/<grup>/cryptex1/current/os.clone.dmg      înlocuit (clonă cp -c a lui os.dmg)
# NU atinge: libhao 17cf46cb (runtime-ul mandatului), app.dmg, *.root_hash, *.trustcache, K1f-ds4, Spotlight, ingress,
#   definițiile, AOT, Data, OCLP, PSP, EFI (necitit), macOS, snapshoturile (46C43500, 473967BD, 224990E0, AC9DC9AB, 0EAC206B,
#   3E52E2F0, 90FEAB55, BE08ECE5 rămân).
# Revenire completă la R6E (în ordinea asta): 1) Cryptex -> bash ~/Desktop/Golden/GG-ETAPA2/GG-S2-Instalare.command --revenire-cryptex
#   2) identitate -> comanda --rollback --approve RTOKEN din raportul GG-SNAPSHOT-S2 (r5e din 46C43500).
#   Doar 1) e suficient pentru o stare coerentă (R6E + r5f); 2) readuce și identitatea r5e.
# Raport: ~/Desktop/Golden/GG-ETAPA2/rapoarte/Instalare-S2-<ora>.txt. Linia finală: GG_S2_INSTALARE=PASS|FAIL.
set -u
G="$HOME/Desktop/Golden"; R="$G/GG-ETAPA2"; TS=$(date +%Y%m%d-%H%M%S); MODE=${1:-}
OUT="$R/rapoarte/Instalare-S2-$TS.txt"; PY=/opt/local/bin/python3.14
CX="$R/tools/gg_s2_cryptex.py"; CXSHA=e6207ba65e59b901a2e2bb0695b8b1ce39022be982d001c737caed6fad7fafec
S="$G/GG-SNAPSHOT-S2/GG-SNAPSHOT-S2.command"; SSHA=1bcb63298433092ece03e105119d3c48f87c3fc494c705bb9f54915044d3e4f8
I5F="$R/build/libhao_identity-r5f.dylib"; I5FSHA=a0a3a1afece9c47ddabc4417f1ee511730628f7482448b7f765cac9e48794be5
SYS_UUID=588E99C8-6D8A-4B7B-963C-9D4E60DF0864
REF_SNAP=46C43500-3C25-4BA6-BC7B-3854F0517665
KEEP="46C43500 473967BD 224990E0 AC9DC9AB 0EAC206B 3E52E2F0 90FEAB55 BE08ECE5"
AUUID=17B4A9E9-CF23-3F07-A548-C5B6756B9146
case "$MODE" in ''|--revenire-cryptex) ;; *) sed -n '2,25p' "$0" | sed 's/^# \{0,1\}//'; exit 2;; esac
[[ $EUID == 0 ]] && { echo 'Pornește comanda din contul obișnuit (fără sudo); parola se cere o singură dată.'; exit 2; }
mkdir -p "$R/rapoarte" || exit 1
exec > >(while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done | tee "$OUT") 2>&1
KA=""; T0=$(date +%s)
curat() { [[ -n $KA ]] && kill "$KA" 2>/dev/null; KA=""; }
trap curat EXIT
fin() { curat; echo "durata: $(( ($(date +%s)-T0)/60 )) min"; echo "GG_S2_INSTALARE=$1"; echo "Raport: $OUT"; echo "Spune-mi „Gata”."
  [[ $1 == PASS* ]] && exit 0; exit 1; }
stop() { echo "STOP: $*"; fin "FAIL $*"; }
sha() { /usr/bin/shasum -a 256 "$1" | /usr/bin/cut -d' ' -f1; }
jv() { "$PY" -I -c 'import json,sys; d=json.load(open(sys.argv[1]))
for k in sys.argv[2].split("."): d=d[k]
print(d)' "$1" "$2"; }
snapl() {  # DEV -> „UUID|RootTo” pentru fiecare snapshot
  sudo -n /usr/sbin/diskutil apfs listSnapshots -plist "$1" | "$PY" -I -c 'import plistlib,sys
for s in plistlib.loads(sys.stdin.buffer.read()).get("Snapshots", []): print(s.get("SnapshotUUID","").upper() + "|" + str(bool(s.get("RootTo", False))).lower())'; }
echo "GG_S2_INSTALARE start $(date '+%F %T') ${MODE:-(instalare)}"

echo "=== 0. intrări (doar citire)"
[[ -x $PY ]] || stop "lipsește $PY"
[[ -f $CX && $(sha "$CX") == "$CXSHA" ]] || stop "unealta gg_s2_cryptex.py lipsește sau diferă"
/usr/sbin/diskutil info "$SYS_UUID" >/dev/null 2>&1 || stop "discul E nu e atașat la iMac (volumul GoldenGate-E-R6 nu e găsit)"
DEV=$(/usr/sbin/diskutil info "$SYS_UUID" | /usr/bin/awk -F': *' '/Device Identifier/{print $2; exit}')
echo "  disc E: volumul de sistem /dev/$DEV"
if [[ $MODE == --revenire-cryptex ]]; then
  sudo -v -p '  Parola de administrator (iMac), o singură dată: ' || stop "parola nu a fost acceptată"
  echo "=== revenire Cryptex: perechea R6E a7708f62 din copia de pe iMac (doar os.dmg și os.clone.dmg)"
  sudo -n "$PY" -I -B -u "$CX" "$R/rapoarte/Cryptex-S2-revenire-$TS.json" --rollback 2>&1 | sed 's/^/  /'
  [[ ${PIPESTATUS[0]} == 0 ]] || stop "revenirea Cryptex a eșuat (vezi Cryptex-S2-revenire-$TS.json); NU porni MacBook-ul"
  fin "PASS revenire Cryptex: R6E a7708f62 restaurat și verificat (identitatea r5f admite și adaptorul R6E)"
fi
P=$(ls -t "$R"/rapoarte/Construire-S2-*.txt 2>/dev/null | head -1)
[[ -n $P ]] && grep -q '\] GG_S2_CONSTRUIRE=PASS' "$P" || stop "ultima GG-S2-Construire nu e PASS (${P:-niciun raport}); nu instalez nimic"
RUN=$(sed -n 's/.*GG_S2_CONSTRUIRE start .* dosar: //p' "$P" | head -1)
[[ $RUN == "$R"/run-s2-* && -d $RUN && -f $RUN/pack.json && -f $RUN/readback.json ]] || stop "dosarul construirii ($RUN) e incomplet"
VER=$("$PY" -I - "$RUN/readback.json" "$RUN/pack.json" "$AUUID" <<'PYV'
import json, sys
rb, pk, uuid = json.load(open(sys.argv[1])), json.load(open(sys.argv[2])), sys.argv[3]
c = rb.get('checks', {}); x = c.get('6_s2_exports', {}); s = c.get('7_interpose_slots', {})
want = {'_MTLCreateSystemDefaultDevice', '_MTLCopyAllDevices', '_pthread_key_create', '_pthread_key_delete'}
err = []
if rb.get('verdict') != 'PASS' or pk.get('verdict') != 'PASS': err.append('verificarea familiei sau împachetarea nu e PASS')
if rb.get('kind') != 'GG-S2/family-readback' or rb.get('adapter_expected') != uuid: err.append('readback.json nu e al S2 cu adaptorul ' + uuid)
if set(x.get('redirected', [])) != want: err.append('redirecționările din readback nu sunt exact cele 4 (Metal 2 + pthread_key 2): %s' % x.get('redirected'))
if x.get('not_redirected') != '_MTLCopyAllDevicesWithObserver': err.append('readback-ul nu confirmă WithObserver neredirecționat')
if s.get('edits') != 24 or s.get('equals_reference') is not True: err.append('sloturile de interpunere nu sunt exact cele 24 R7R4')
if len(s.get('observer_got_slots_identical', [])) != 4: err.append('cele 4 sloturi GOT WithObserver nu sunt confirmate identice cu referința')
print('OK' if not err else 'ERR ' + '; '.join(err))
PYV
)
[[ $VER == OK ]] || stop "${VER#ERR }"
OSDMG=$(jv "$RUN/pack.json" os_dmg.path); OSHA=$(jv "$RUN/pack.json" os_dmg.sha256); OBYTES=$(jv "$RUN/pack.json" os_dmg.bytes)
grep -q "GG_S2_CONSTRUIRE=PASS os.dmg=$OSHA bytes=$OBYTES" "$P" || stop "raportul construirii și pack.json nu se potrivesc"
[[ $OSHA != a7708f62* && $OSHA != d8cd2a9b* && $OSHA != 9328096a* ]] || stop "os.dmg-ul construit e identic cu R6E/R6D/R6C; nimic de instalat"
echo "  construirea: $(basename "$P") PASS; os.dmg S2 ${OSHA:0:12} ($OBYTES B); adaptor S2 $AUUID; pthread_key_create/_delete + Metal 2 → adaptor; WithObserver neredirecționat și neinterpus (24 sloturi = R7R4; 4 sloturi GOT identice) ✓; cache UUID $(jv "$RUN/readback.json" cache_uuid.new)"
[[ -f $S && $(sha "$S") == "$SSHA" ]] || stop "motorul GG-SNAPSHOT-S2 lipsește sau diferă"
[[ -f $I5F && $(sha "$I5F") == "$I5FSHA" ]] || stop "identitatea r5f lipsă sau diferită: $I5F (nimic schimbat)"
/usr/bin/perl -0777 -e 'my $h=pack("H*",lc shift); local $/; my $b=<STDIN>; exit(index($b,$h)<0)' "$(echo "$AUUID" | /usr/bin/tr -d '-' | /usr/bin/cut -c1-16)" < "$I5F" || stop "identitatea r5f nu admite UUID-ul S2 $AUUID"
/usr/bin/perl -0777 -e 'my $h=pack("H*",lc shift); local $/; my $b=<STDIN>; exit(index($b,$h)<0)' 41549e3b08273def < "$I5F" || stop "identitatea r5f nu admite adaptorul R6E 41549E3B (ordinea pașilor n-ar mai fi sigură)"
echo "  motorul GG-SNAPSHOT-S2 ${SSHA:0:8} ✓; identitatea r5f ${I5FSHA:0:8} admite S2 17B4A9E9 și R6E 41549E3B ✓"
sudo -v -p '  Parola de administrator (iMac), o singură dată: ' || stop "parola nu a fost acceptată"
( while kill -0 $$ 2>/dev/null; do sudo -n -v 2>/dev/null; sleep 50; done ) & KA=$!
snapl "$DEV" > /tmp/gg-s2-snaps-$$.txt || stop "nu pot citi snapshoturile de pe /dev/$DEV"
RT=$(grep '|true$' /tmp/gg-s2-snaps-$$.txt | cut -d'|' -f1)
[[ $RT == "$REF_SNAP" ]] || stop "snapshotul selectat pentru pornire e ${RT:-niciunul}, nu 46C43500 (R6E); nu schimb nimic"
for k in $KEEP; do grep -q "^$k" /tmp/gg-s2-snaps-$$.txt || stop "snapshotul $k lipsește din lanț; nu schimb nimic"; done
echo "  snapshoturi: $(wc -l < /tmp/gg-s2-snaps-$$.txt | tr -d ' '); selectat pentru pornire 46C43500 ✓; lanțul complet ✓"
rm -f /tmp/gg-s2-snaps-$$.txt

echo "=== 1. identitatea r5f: GG-SNAPSHOT-S2 (preflight ~3 min, apoi aplicare ~5 min)"
bash "$S" --preflight 2>&1 | sed '/Spune-mi/d; s/^/  /'
PF=$(ls -t "$G"/GG-SNAPSHOT-S2/rapoarte/Snap-S2--preflight-*.txt 2>/dev/null | head -1)
[[ -n $PF ]] && grep -q 'GG_SNAP_S2_PREFLIGHT=PASS' "$PF" || stop "identitatea r5f: verificarea nu e PASS (${PF:-fără raport}); nimic scris pe disc, MacBook-ul pornește ca înainte (R6E)"
TK=$(sed -n 's/.*TOKEN aplicare : \([0-9a-f]\{10\}\).*/\1/p' "$PF" | tail -1)
RTK=$(sed -n 's/.*TOKEN rollback : \([0-9a-f]\{10\}\).*/\1/p' "$PF" | tail -1)
[[ -n $TK ]] || stop "identitatea r5f: TOKEN-ul lipsește din $PF; nimic aplicat"
bash "$S" --apply --approve "$TK" 2>&1 | sed '/Spune-mi/d; s/^/  /'
AP=$(ls -t "$G"/GG-SNAPSHOT-S2/rapoarte/Snap-S2--apply-*.txt 2>/dev/null | head -1)
if ! { [[ -n $AP ]] && grep -q 'GG_SNAP_S2_APLICARE=PASS' "$AP"; }; then
  grep -q 'GG_SNAP_S2_STARE_FINALA=REFERINTA_RESTAURATA' "${AP:-/dev/null}" \
    && stop "identitatea r5f: aplicarea nu e PASS, referința restaurată; Cryptex neatins. MacBook-ul pornește ca înainte (R6E)" \
    || stop "identitatea r5f: aplicarea nu e PASS (vezi ${AP:-fără raport}). NU porni MacBook-ul; trimite raportul"
fi
echo "  identitatea r5f în snapshotul nou ✓ (rollback: GG-SNAPSHOT-S2 --rollback --approve $RTK)"

echo "=== 2. Cryptex: os.dmg + os.clone.dmg (~15 min; revenire automată la R6E a7708f62 dacă un pas eșuează)"
sudo -n "$PY" -I -B -u "$CX" "$RUN/cryptex-$TS.json" --apply "$OSDMG" "$OSHA" "$OBYTES" 2>&1 | sed 's/^/  /'
rc=${PIPESTATUS[0]}
case $rc in
  0) echo "  Cryptex: perechea S2 ${OSHA:0:12} scrisă și verificată prin citire înapoi ✓";;
  2) stop "Cryptex-ul nu s-a schimbat sau a revenit la R6E a7708f62 (verificat). Starea: R6E + identitatea r5f (o admite), coerentă; MacBook-ul poate porni";;
  *) stop "Cryptex: stare nesigură (rc=$rc). NU porni MacBook-ul; trimite raportul";;
esac

echo "=== gata"
echo "  Identitatea r5f în snapshotul nou; Cryptex S2 ${OSHA:0:12} (adaptorul S2 $AUUID, garda TSD r4). libhao 17cf46cb, K1f, ingress, definiții, Data: neatinse."
echo "  Revenire: 1) bash ~/Desktop/Golden/GG-ETAPA2/GG-S2-Instalare.command --revenire-cryptex   2) bash ~/Desktop/Golden/GG-SNAPSHOT-S2/GG-SNAPSHOT-S2.command --rollback --approve $RTK"
echo "  Pasul următor: ejectează discul, pune-l în MacBook, pornește-l, apoi ~/Desktop/Golden/GG-ETAPA2/GG-S2-Dupa.command"
fin "PASS"

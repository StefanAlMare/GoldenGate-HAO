#!/bin/bash
# GG-S3-Instalare — sesiunea de disc a etapei S3 („S3 mare”, decizia Alex 10.12 01:09; GG-ISS-028/032/052/058).
# Rulează pe iMac, din contul obișnuit, cu MacBook-ul OPRIT și discul E atașat la iMac. Parola iMac-ului se cere O DATĂ.
# Pornirea comenzii de către Alex = GO-ul explicit pentru cele 2 etape de mai jos (nimic nu se șterge, niciun snapshot eliminat).
#
#   1. Identitatea r5f a0a3a1af -> r5g dccce48d și libhao 17cf46cb -> L1 fbafeff5, O SINGURĂ tranzacție: GG-SNAPSHOT-S3 --preflight,
#      apoi NUMAI la PASS --apply cu TOKEN-ul lui; updatePreboot + bless --create-snapshot (snapshot nou peste F237AE10).
#      r5g admite și adaptorul S2 17B4A9E9 din cache-ul de acum, deci după pasul 1 MacBook-ul e coerent chiar dacă pasul 2 nu se face.
#   2. Cryptex (Preboot/<grup>/cryptex1/current/): os.dmg + os.clone.dmg := os.dmg-ul din ultima GG-S3-Construire PASS
#      (adaptorul S3 F68F36C2 în cache, o instanță: GLPIN r5 prin libSystem.B, garda compilatorului r1c pe MTLCompiler 32023/32024,
#      GG-LIVE-LIBSYSTEM r2, DIAG-QUIET r1; calificat 10.12 12:57, cache CFA34DA5). Revenire automată la perechea S2 422070e9 (copia de pe iMac, verificată SHA-256) dacă orice pas eșuează.
#   Precondiție: ultima GG-S3-Calificare = PASS pe aceeași familie.
#
# Fișierele atinse, exact:
#   /usr/lib/hao/libhao_identity.dylib                înlocuit r5f a0a3a1af -> r5g dccce48d (volumul de sistem, snapshot nou)
#   /usr/lib/hao/libhao.dylib                         înlocuit 17cf46cb -> L1 fbafeff5 (același snapshot nou)
#   Preboot/<grup>/ (updatePreboot, ca la fazele anterioare) și snapshotul nou creat de bless
#   Preboot/<grup>/cryptex1/current/os.dmg            înlocuit (S2 422070e9 -> os.dmg S3)
#   Preboot/<grup>/cryptex1/current/os.clone.dmg      înlocuit (clonă cp -c a lui os.dmg)
# NU atinge: app.dmg, *.root_hash, *.trustcache, K1f-ds4, Spotlight, ingress, definițiile, AOT, Data, OCLP, PSP, EFI (necitit),
#   macOS, snapshoturile (F237AE10, 46C43500, 473967BD, 224990E0, AC9DC9AB, 0EAC206B, 3E52E2F0, 90FEAB55, BE08ECE5 rămân).
#   Fișierul de șiruri al jurnalului (Data) îl pune GG-S3-Dupa, pe MacBook.
# Revenire completă la S2 (în ordinea asta): 1) Cryptex -> bash ~/Desktop/Golden/GG-ETAPA2/GG-S3-Instalare.command --revenire-cryptex
#   2) identitate + libhao -> comanda --rollback --approve RTOKEN din raportul GG-SNAPSHOT-S3 (r5f și 17cf46cb din F237AE10).
#   Doar 1) e suficient pentru o stare coerentă (S2 + r5g); 2) readuce și r5f + 17cf46cb.
# Raport: ~/Desktop/Golden/GG-ETAPA2/rapoarte/Instalare-S3-<ora>.txt. Linia finală: GG_S3_INSTALARE=PASS|FAIL.
set -u
G="$HOME/Desktop/Golden"; R="$G/GG-ETAPA2"; TS=$(date +%Y%m%d-%H%M%S); MODE=${1:-}
OUT="$R/rapoarte/Instalare-S3-$TS.txt"; PY=/opt/local/bin/python3.14
CX="$R/tools/gg_s3_cryptex.py"; CXSHA=28e48b2a745287a38879ac4f124e53a92158478fdc5cd8f8ebfd6b92fc5444f3
S="$G/GG-SNAPSHOT-S3/GG-SNAPSHOT-S3.command"; SSHA=4efda3f26b20d756e43816ab433e2ce5a6ed624d3b98f05616a982489400e93e
I5F="$R/build/libhao_identity-r5g.dylib"; I5FSHA=dccce48dbcfa9f47131fe855e9527d53a3d6d067320b0a86f90074d950cc2290
L1F="$R/build/libhao-L1.dylib"; L1SHA=fbafeff519f3d2ef6b3f75645bdc040cfd09e90d48cfe76d37760953f739d603
SYS_UUID=588E99C8-6D8A-4B7B-963C-9D4E60DF0864
REF_SNAP=F237AE10-384D-4810-AD4C-DECF0CC74EED
KEEP="F237AE10 46C43500 473967BD 224990E0 AC9DC9AB 0EAC206B 3E52E2F0 90FEAB55 BE08ECE5"
AUUID=F68F36C2-ACB3-3658-AFA3-A01B652A2BDA
case "$MODE" in ''|--revenire-cryptex) ;; *) sed -n '2,27p' "$0" | sed 's/^# \{0,1\}//'; exit 2;; esac
[[ $EUID == 0 ]] && { echo 'Pornește comanda din contul obișnuit (fără sudo); parola se cere o singură dată.'; exit 2; }
mkdir -p "$R/rapoarte" || exit 1
exec > >(while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done | tee "$OUT") 2>&1
KA=""; T0=$(date +%s)
curat() { [[ -n $KA ]] && kill "$KA" 2>/dev/null; KA=""; }
trap curat EXIT
fin() { curat; echo "durata: $(( ($(date +%s)-T0)/60 )) min"; echo "GG_S3_INSTALARE=$1"; echo "Raport: $OUT"; echo "Spune-mi „Gata”."
  [[ $1 == PASS* ]] && exit 0; exit 1; }
stop() { echo "STOP: $*"; fin "FAIL $*"; }
sha() { /usr/bin/shasum -a 256 "$1" | /usr/bin/cut -d' ' -f1; }
jv() { "$PY" -I -c 'import json,sys; d=json.load(open(sys.argv[1]))
for k in sys.argv[2].split("."): d=d[k]
print(d)' "$1" "$2"; }
snapl() {  # DEV -> „UUID|RootTo” pentru fiecare snapshot
  sudo -n /usr/sbin/diskutil apfs listSnapshots -plist "$1" | "$PY" -I -c 'import plistlib,sys
for s in plistlib.loads(sys.stdin.buffer.read()).get("Snapshots", []): print(s.get("SnapshotUUID","").upper() + "|" + str(bool(s.get("RootTo", False))).lower())'; }
echo "GG_S3_INSTALARE start $(date '+%F %T') ${MODE:-(instalare)}"

echo "=== 0. intrări (doar citire)"
[[ -x $PY ]] || stop "lipsește $PY"
[[ -f $CX && $(sha "$CX") == "$CXSHA" ]] || stop "unealta gg_s3_cryptex.py lipsește sau diferă"
/usr/sbin/diskutil info "$SYS_UUID" >/dev/null 2>&1 || stop "discul E nu e atașat la iMac (volumul GoldenGate-E-R6 nu e găsit)"
DEV=$(/usr/sbin/diskutil info "$SYS_UUID" | /usr/bin/awk -F': *' '/Device Identifier/{print $2; exit}')
echo "  disc E: volumul de sistem /dev/$DEV"
if [[ $MODE == --revenire-cryptex ]]; then
  sudo -v -p '  Parola de administrator (iMac), o singură dată: ' || stop "parola nu a fost acceptată"
  echo "=== revenire Cryptex: perechea S2 422070e9 din copia de pe iMac (doar os.dmg și os.clone.dmg)"
  sudo -n "$PY" -I -B -u "$CX" "$R/rapoarte/Cryptex-S3-revenire-$TS.json" --rollback 2>&1 | sed 's/^/  /'
  [[ ${PIPESTATUS[0]} == 0 ]] || stop "revenirea Cryptex a eșuat (vezi Cryptex-S3-revenire-$TS.json); NU porni MacBook-ul"
  fin "PASS revenire Cryptex: S2 422070e9 restaurat și verificat (identitatea r5g admite și adaptorul S2)"
fi
P=$(ls -t "$R"/rapoarte/Construire-S3-*.txt 2>/dev/null | head -1)
[[ -n $P ]] && grep -q '\] GG_S3_CONSTRUIRE=PASS' "$P" || stop "ultima GG-S3-Construire nu e PASS (${P:-niciun raport}); nu instalez nimic"
RUN=$(sed -n 's/.*GG_S3_CONSTRUIRE start .* dosar: //p' "$P" | head -1)
[[ $RUN == "$R"/run-s3-* && -d $RUN && -f $RUN/pack.json && -f $RUN/readback.json ]] || stop "dosarul construirii ($RUN) e incomplet"
VER=$("$PY" -I - "$RUN/readback.json" "$RUN/pack.json" "$AUUID" <<'PYV'
import json, sys
rb, pk, uuid = json.load(open(sys.argv[1])), json.load(open(sys.argv[2])), sys.argv[3]
c = rb.get('checks', {}); x = c.get('6_s3_exports', {}); s = c.get('7_interpose_slots', {})
want = {'_MTLCreateSystemDefaultDevice', '_MTLCopyAllDevices', '_pthread_key_create', '_pthread_key_delete'}
err = []
if rb.get('verdict') != 'PASS' or pk.get('verdict') != 'PASS': err.append('verificarea familiei sau împachetarea nu e PASS')
if rb.get('kind') != 'GG-S3/family-readback' or rb.get('adapter_expected') != uuid: err.append('readback.json nu e al S3 cu adaptorul ' + uuid)
if rb.get('kind_revision') != 'r2 (MTLCompiler 32023/32024)': err.append('readback.json nu e revizia r2 (garda compilatorului)')
m = {(e.get('library', '').split('/')[-2], e.get('wrapper'), e.get('original')) for e in x.get('mtlc', [])}
if m != {('32023', '_gg_mtlc_build_request_32023', '_gg_mtlc_build_request_orig'), ('32024', '_gg_mtlc_build_request_32024', '_gg_mtlc_build_request_orig')}: err.append('redirecționările MTLCompiler 32023/32024 nu sunt cele așteptate: %s' % sorted(m))
if set(x.get('redirected', [])) != want: err.append('redirecționările din readback nu sunt exact cele 4 (Metal 2 + pthread_key 2): %s' % x.get('redirected'))
if x.get('not_redirected') != '_MTLCopyAllDevicesWithObserver': err.append('readback-ul nu confirmă WithObserver neredirecționat')
if s.get('edits') != 24 or s.get('equals_reference') is not True: err.append('sloturile de interpunere nu sunt exact cele 24 R7R4')
if len(s.get('observer_got_slots_identical', [])) != 4: err.append('cele 4 sloturi GOT WithObserver nu sunt confirmate identice cu referința')
print('OK' if not err else 'ERR ' + '; '.join(err))
PYV
)
[[ $VER == OK ]] || stop "${VER#ERR }"
OSDMG=$(jv "$RUN/pack.json" os_dmg.path); OSHA=$(jv "$RUN/pack.json" os_dmg.sha256); OBYTES=$(jv "$RUN/pack.json" os_dmg.bytes)
grep -q "GG_S3_CONSTRUIRE=PASS os.dmg=$OSHA bytes=$OBYTES" "$P" || stop "raportul construirii și pack.json nu se potrivesc"
[[ $OSHA != 422070e9* && $OSHA != f84bb966* && $OSHA != a7708f62* && $OSHA != d8cd2a9b* && $OSHA != 9328096a* ]] || stop "os.dmg-ul construit e identic cu S2/R6E/R6D/R6C; nimic de instalat"
Q=$(ls -t "$R"/rapoarte/S3-calificare-*/raport.txt 2>/dev/null | head -1)
[[ -n $Q ]] && grep -q "^GG_S3_CALIFICARE=PASS cache=$(jv "$RUN/readback.json" cache_uuid.new | tr -d - | tr a-f A-F) run=$(basename "$RUN") " "$Q" || stop "ultima GG-S3-Calificare nu e PASS pe această familie (${Q:-niciun raport}); nu instalez nimic"
echo "  construirea: $(basename "$P") PASS; calificarea: $(basename "$(dirname "$Q")") PASS; os.dmg S3 ${OSHA:0:12} ($OBYTES B); adaptor S3 $AUUID; pthread_key_create/_delete + Metal 2 + MTLCompiler 32023/32024 → adaptor; WithObserver neredirecționat și neinterpus (24 sloturi = R7R4; 4 sloturi GOT identice) ✓; cache UUID $(jv "$RUN/readback.json" cache_uuid.new)"
[[ -f $S && $(sha "$S") == "$SSHA" ]] || stop "motorul GG-SNAPSHOT-S3 lipsește sau diferă"
[[ -f $I5F && $(sha "$I5F") == "$I5FSHA" ]] || stop "identitatea r5g lipsă sau diferită: $I5F (nimic schimbat)"
[[ -f $L1F && $(sha "$L1F") == "$L1SHA" ]] || stop "libhao L1 lipsă sau diferit: $L1F (nimic schimbat)"
/usr/bin/perl -0777 -e 'my $h=pack("H*",lc shift); local $/; my $b=<STDIN>; exit(index($b,$h)<0)' "$(echo "$AUUID" | /usr/bin/tr -d '-' | /usr/bin/cut -c1-16)" < "$I5F" || stop "identitatea r5g nu admite UUID-ul S3 $AUUID"
/usr/bin/perl -0777 -e 'my $h=pack("H*",lc shift); local $/; my $b=<STDIN>; exit(index($b,$h)<0)' 17b4a9e9cf233f07 < "$I5F" || stop "identitatea r5g nu admite adaptorul S2 17B4A9E9 (ordinea pașilor n-ar mai fi sigură)"
echo "  motorul GG-SNAPSHOT-S3 ${SSHA:0:8} ✓; identitatea r5g ${I5FSHA:0:8} admite S3 ${AUUID:0:8} și S2 17B4A9E9 ✓; libhao L1 ${L1SHA:0:8} ✓"
sudo -v -p '  Parola de administrator (iMac), o singură dată: ' || stop "parola nu a fost acceptată"
( while kill -0 $$ 2>/dev/null; do sudo -n -v 2>/dev/null; sleep 50; done ) & KA=$!
snapl "$DEV" > /tmp/gg-s3-snaps-$$.txt || stop "nu pot citi snapshoturile de pe /dev/$DEV"
RT=$(grep '|true$' /tmp/gg-s3-snaps-$$.txt | cut -d'|' -f1)
[[ $RT == "$REF_SNAP" ]] || stop "snapshotul selectat pentru pornire e ${RT:-niciunul}, nu F237AE10 (S2); nu schimb nimic"
for k in $KEEP; do grep -q "^$k" /tmp/gg-s3-snaps-$$.txt || stop "snapshotul $k lipsește din lanț; nu schimb nimic"; done
echo "  snapshoturi: $(wc -l < /tmp/gg-s3-snaps-$$.txt | tr -d ' '); selectat pentru pornire F237AE10 ✓; lanțul complet ✓"
rm -f /tmp/gg-s3-snaps-$$.txt

echo "=== 1. identitatea r5g + libhao L1: GG-SNAPSHOT-S3 (preflight ~3 min, apoi aplicare ~5 min)"
bash "$S" --preflight 2>&1 | sed '/Spune-mi/d; s/^/  /'
PF=$(ls -t "$G"/GG-SNAPSHOT-S3/rapoarte/Snap-S3--preflight-*.txt 2>/dev/null | head -1)
[[ -n $PF ]] && grep -q 'GG_SNAP_S3_PREFLIGHT=PASS' "$PF" || stop "identitatea r5g + L1: verificarea nu e PASS (${PF:-fără raport}); nimic scris pe disc, MacBook-ul pornește ca înainte (S2)"
TK=$(sed -n 's/.*TOKEN aplicare : \([0-9a-f]\{10\}\).*/\1/p' "$PF" | tail -1)
RTK=$(sed -n 's/.*TOKEN rollback : \([0-9a-f]\{10\}\).*/\1/p' "$PF" | tail -1)
[[ -n $TK ]] || stop "identitatea r5g + L1: TOKEN-ul lipsește din $PF; nimic aplicat"
bash "$S" --apply --approve "$TK" 2>&1 | sed '/Spune-mi/d; s/^/  /'
AP=$(ls -t "$G"/GG-SNAPSHOT-S3/rapoarte/Snap-S3--apply-*.txt 2>/dev/null | head -1)
if ! { [[ -n $AP ]] && grep -q 'GG_SNAP_S3_APLICARE=PASS' "$AP"; }; then
  grep -q 'GG_SNAP_S3_STARE_FINALA=REFERINTA_RESTAURATA' "${AP:-/dev/null}" \
    && stop "identitatea r5g + L1: aplicarea nu e PASS, referința restaurată; Cryptex neatins. MacBook-ul pornește ca înainte (S2)" \
    || stop "identitatea r5g + L1: aplicarea nu e PASS (vezi ${AP:-fără raport}). NU porni MacBook-ul; trimite raportul"
fi
echo "  identitatea r5g + libhao L1 în snapshotul nou ✓ (rollback: GG-SNAPSHOT-S3 --rollback --approve $RTK)"

echo "=== 2. Cryptex: os.dmg + os.clone.dmg (~15 min; revenire automată la S2 422070e9 dacă un pas eșuează)"
sudo -n "$PY" -I -B -u "$CX" "$RUN/cryptex-$TS.json" --apply "$OSDMG" "$OSHA" "$OBYTES" 2>&1 | sed 's/^/  /'
rc=${PIPESTATUS[0]}
case $rc in
  0) echo "  Cryptex: perechea S3 ${OSHA:0:12} scrisă și verificată prin citire înapoi ✓";;
  2) stop "Cryptex-ul nu s-a schimbat sau a revenit la S2 422070e9 (verificat). Starea: S2 + r5g + L1 (r5g admite adaptorul S2), coerentă; MacBook-ul poate porni";;
  *) stop "Cryptex: stare nesigură (rc=$rc). NU porni MacBook-ul; trimite raportul";;
esac

echo "=== gata"
echo "  Identitatea r5g + libhao L1 în snapshotul nou; Cryptex S3 ${OSHA:0:12} (adaptorul S3 $AUUID: GLPIN r5, garda compilatorului r1c, GG-LIVE-LIBSYSTEM r2, DIAG-QUIET). K1f, ingress, definiții, Data: neatinse."
echo "  Revenire: 1) bash ~/Desktop/Golden/GG-ETAPA2/GG-S3-Instalare.command --revenire-cryptex   2) bash ~/Desktop/Golden/GG-SNAPSHOT-S3/GG-SNAPSHOT-S3.command --rollback --approve $RTK"
echo "  Pasul următor: ejectează discul, pune-l în MacBook, pornește-l, apoi ~/Desktop/Golden/GG-ETAPA2/GG-S3-Dupa.command"
fin "PASS"

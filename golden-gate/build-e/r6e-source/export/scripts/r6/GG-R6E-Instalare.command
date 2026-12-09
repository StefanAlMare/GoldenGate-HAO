#!/bin/bash
# GG-R6E-Instalare — ieșirea din regresia R6C/R6D: înlocuiește DOAR perechea Cryptex os.dmg/os.clone.dmg (R6D d8cd2a9b) cu
# os.dmg-ul din ultima GG-R6E-Construire PASS: același adaptor R6C 41549E3B, fără redirecționarea ȘI fără interpunerea
# _MTLCopyAllDevicesWithObserver (cele 4 sloturi GOT rămase în R6D; cauza fundalului gri / camerei / FaceTime).
# Rulează pe iMac, din contul obișnuit, cu MacBook-ul OPRIT și discul E atașat la iMac. Parola iMac-ului se cere O DATĂ.
# Pornirea comenzii de către Alex = aprobarea înlocuirii perechii Cryptex de mai jos.
#
#   1. Cryptex (Preboot/<grup>/cryptex1/current/):  os.dmg + os.clone.dmg := os.dmg-ul R6E (clona = cp -c, ca la R5B/R6C/R6D).
#      Revenire automată la perechea actuală R6D d8cd2a9b (copia de pe iMac, verificată SHA-256) dacă orice pas eșuează.
#
# Fișierele atinse, exact:
#   Preboot/<grup>/cryptex1/current/os.dmg            înlocuit (R6D d8cd2a9b -> os.dmg R6E)
#   Preboot/<grup>/cryptex1/current/os.clone.dmg      înlocuit (clonă a lui os.dmg)
# NU atinge: volumul de sistem, snapshoturile (46C43500 rămâne selectat pentru pornire), identitatea r5e, libhao GENRES-BARE,
#   K1f-ds4, ingress, definițiile, AOT, Data (garda NTFS), app.dmg, *.root_hash, *.trustcache, OCLP, PSP, EFI (necitit), macOS.
# Revenire: Cryptex -> R6D: bash ~/Desktop/Golden/GG-R6C/GG-R6E-Instalare.command --revenire-cryptex  (R6D d8cd2a9b)
# Raport: ~/Desktop/Golden/GG-R6C/rapoarte/Instalare-R6E-<ora>.txt. Linia finală: GG_R6E_INSTALARE=PASS|FAIL.
set -u
G="$HOME/Desktop/Golden"; R="$G/GG-R6C"; TS=$(date +%Y%m%d-%H%M%S); MODE=${1:-}
OUT="$R/rapoarte/Instalare-R6E-$TS.txt"; PY=/opt/local/bin/python3.14
CX="$R/tools/gg_r6e_cryptex.py"; CXSHA=6c179b80d0937d49b2c71069cfc9b1b35e781ad5f4637dfdcabaa72385966062
SYS_UUID=588E99C8-6D8A-4B7B-963C-9D4E60DF0864
ROOT_SNAP=46C43500-3C25-4BA6-BC7B-3854F0517665
KEEP="473967BD 224990E0 AC9DC9AB 0EAC206B 3E52E2F0 90FEAB55 BE08ECE5 46C43500"
AUUID=41549E3B-0827-3DEF-97D0-D34DD7CA1F39
case "$MODE" in ''|--revenire-cryptex) ;; *) sed -n '2,17p' "$0" | sed 's/^# \{0,1\}//'; exit 2;; esac
[[ $EUID == 0 ]] && { echo 'Pornește comanda din contul obișnuit (fără sudo); parola se cere o singură dată.'; exit 2; }
mkdir -p "$R/rapoarte" || exit 1
exec > >(while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done | tee "$OUT") 2>&1
KA=""; T0=$(date +%s)
curat() { [[ -n $KA ]] && kill "$KA" 2>/dev/null; KA=""; }
trap curat EXIT
fin() { curat; echo "durata: $(( ($(date +%s)-T0)/60 )) min"; echo "GG_R6E_INSTALARE=$1"; echo "Raport: $OUT"; echo "Spune-mi „Gata”."
  [[ $1 == PASS* ]] && exit 0; exit 1; }
stop() { echo "STOP: $*"; fin "FAIL $*"; }
sha() { /usr/bin/shasum -a 256 "$1" | /usr/bin/cut -d' ' -f1; }
jv() { "$PY" -I -c 'import json,sys; d=json.load(open(sys.argv[1]))
for k in sys.argv[2].split("."): d=d[k]
print(d)' "$1" "$2"; }
snapl() {  # DEV -> „UUID|RootTo” pentru fiecare snapshot
  sudo -n /usr/sbin/diskutil apfs listSnapshots -plist "$1" | "$PY" -I -c 'import plistlib,sys
for s in plistlib.loads(sys.stdin.buffer.read()).get("Snapshots", []): print(s.get("SnapshotUUID","").upper() + "|" + str(bool(s.get("RootTo", False))).lower())'; }
echo "GG_R6E_INSTALARE start $(date '+%F %T') ${MODE:-(instalare)}"

echo "=== 0. intrări (doar citire)"
[[ -x $PY ]] || stop "lipsește $PY"
[[ -f $CX && $(sha "$CX") == "$CXSHA" ]] || stop "unealta gg_r6e_cryptex.py lipsește sau diferă"
/usr/sbin/diskutil info "$SYS_UUID" >/dev/null 2>&1 || stop "discul E nu e atașat la iMac (volumul GoldenGate-E-R6 nu e găsit)"
DEV=$(/usr/sbin/diskutil info "$SYS_UUID" | /usr/bin/awk -F': *' '/Device Identifier/{print $2; exit}')
echo "  disc E: volumul de sistem /dev/$DEV"
if [[ $MODE == --revenire-cryptex ]]; then
  sudo -v -p '  Parola de administrator (iMac), o singură dată: ' || stop "parola nu a fost acceptată"
  echo "=== revenire Cryptex: perechea R6D d8cd2a9b din copia de pe iMac (doar os.dmg și os.clone.dmg)"
  sudo -n "$PY" -I -B -u "$CX" "$R/rapoarte/Cryptex-R6E-revenire-$TS.json" --rollback 2>&1 | sed 's/^/  /'
  [[ ${PIPESTATUS[0]} == 0 ]] || stop "revenirea Cryptex a eșuat (vezi Cryptex-R6E-revenire-$TS.json); NU porni MacBook-ul"
  fin "PASS revenire Cryptex: R6D d8cd2a9b restaurat și verificat"
fi
P=$(ls -t "$R"/rapoarte/Construire-R6E-*.txt 2>/dev/null | head -1)
[[ -n $P ]] && grep -q '\] GG_R6E_CONSTRUIRE=PASS' "$P" || stop "ultima GG-R6E-Construire nu e PASS (${P:-niciun raport}); nu instalez nimic"
RUN=$(sed -n 's/.*GG_R6E_CONSTRUIRE start .* dosar: //p' "$P" | head -1)
[[ $RUN == "$R"/run-r6e-* && -d $RUN && -f $RUN/pack.json && -f $RUN/readback.json ]] || stop "dosarul construirii ($RUN) e incomplet"
[[ $(jv "$RUN/readback.json" verdict) == PASS && $(jv "$RUN/pack.json" verdict) == PASS ]] || stop "verificarea familiei sau împachetarea nu e PASS"
[[ $(jv "$RUN/readback.json" kind) == GG-R6E/family-readback && $(jv "$RUN/readback.json" adapter_expected) == "$AUUID" ]] || stop "readback.json nu e al R6E cu adaptorul R6C $AUUID"
[[ $(jv "$RUN/readback.json" checks.7_interpose_slots.equals_reference) == True && $(jv "$RUN/readback.json" checks.7_interpose_slots.edits) == 24 ]] || stop "readback-ul nu confirmă cele 24 de sloturi de interpunere egale cu R7R4 (fără WithObserver)"
[[ $(jv "$RUN/readback.json" checks.6_metal_native_exports.redirected) == "['_MTLCopyAllDevices', '_MTLCreateSystemDefaultDevice']" ]] || stop "redirecționările Metal din readback nu sunt exact MTLCopyAllDevices + MTLCreateSystemDefaultDevice"
[[ $(jv "$RUN/readback.json" checks.6_metal_native_exports.not_redirected) == _MTLCopyAllDevicesWithObserver ]] || stop "readback-ul nu confirmă _MTLCopyAllDevicesWithObserver neredirecționat"
OSDMG=$(jv "$RUN/pack.json" os_dmg.path); OSHA=$(jv "$RUN/pack.json" os_dmg.sha256); OBYTES=$(jv "$RUN/pack.json" os_dmg.bytes)
grep -q "GG_R6E_CONSTRUIRE=PASS os.dmg=$OSHA bytes=$OBYTES" "$P" || stop "raportul construirii și pack.json nu se potrivesc"
[[ $OSHA != 9328096a* && $OSHA != d8cd2a9b* ]] || stop "os.dmg-ul construit e identic cu R6C/R6D; nimic de instalat"
echo "  construirea: $(basename "$P") PASS; os.dmg R6E ${OSHA:0:12} ($OBYTES B); WithObserver neredirecționat și neinterpus (24 sloturi = R7R4) ✓; cache UUID $(jv "$RUN/readback.json" cache_uuid.new)"
sudo -v -p '  Parola de administrator (iMac), o singură dată: ' || stop "parola nu a fost acceptată"
( while kill -0 $$ 2>/dev/null; do sudo -n -v 2>/dev/null; sleep 50; done ) & KA=$!
snapl "$DEV" > /tmp/gg-r6e-snaps-$$.txt || stop "nu pot citi snapshoturile de pe /dev/$DEV"
RT=$(grep '|true$' /tmp/gg-r6e-snaps-$$.txt | cut -d'|' -f1)
[[ $RT == "$ROOT_SNAP" ]] || stop "snapshotul selectat pentru pornire e ${RT:-niciunul}, nu 46C43500 (R6C); nu schimb nimic"
for k in $KEEP; do grep -q "^$k" /tmp/gg-r6e-snaps-$$.txt || stop "snapshotul $k lipsește din lanț; nu schimb nimic"; done
grep -q '^9C25E00B' /tmp/gg-r6e-snaps-$$.txt && echo "  INFO: 9C25E00B există încă (instalarea R6C trebuia să-l șteargă)"
echo "  snapshoturi: $(wc -l < /tmp/gg-r6e-snaps-$$.txt | tr -d ' '); selectat pentru pornire 46C43500 ✓; lanțul complet ✓ (neatinse de această comandă)"
rm -f /tmp/gg-r6e-snaps-$$.txt

echo "=== 1. Cryptex: os.dmg + os.clone.dmg (~15 min; revenire automată la R6D d8cd2a9b dacă un pas eșuează)"
sudo -n "$PY" -I -B -u "$CX" "$RUN/cryptex-$TS.json" --apply "$OSDMG" "$OSHA" "$OBYTES" 2>&1 | sed 's/^/  /'
rc=${PIPESTATUS[0]}
case $rc in
  0) echo "  Cryptex: perechea R6E ${OSHA:0:12} scrisă și verificată prin citire înapoi ✓";;
  2) stop "Cryptex-ul nu s-a schimbat sau a revenit la R6D d8cd2a9b (verificat); nimic altceva atins";;
  *) stop "Cryptex: stare nesigură (rc=$rc). NU porni MacBook-ul; trimite raportul";;
esac

echo "=== gata"
echo "  Cryptex: R6E ${OSHA:0:12} (adaptorul R6C $AUUID, fără redirecționarea și fără interpunerea WithObserver). Snapshot, identitate r5e, libhao, Data: neatinse."
echo "  Revenire Cryptex la R6D: bash ~/Desktop/Golden/GG-R6C/GG-R6E-Instalare.command --revenire-cryptex"
echo "  Pasul următor: ejectează discul, pune-l în MacBook și pornește-l."
fin "PASS"

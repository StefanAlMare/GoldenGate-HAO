#!/bin/bash
# GG-R4-Inventar — inventarul de dinainte de R4 (doar citire). Rulează pe iMac, citește MacBook-ul pornit prin SSH.
# Nu instalează, nu modifică și nu șterge nimic; fără parolă, fără root. Pe MacBook scrie doar un director temporar, șters la final.
# Ce verifică (cerut de handover-ul R4 07.12 și de planul R4):
#   pas 0  starea R3: snapshotul de pornire și fișierele HAO instalate (referința pentru R4)
#   pas 1  recuperabilitatea: snapshoturile 3E52E2F0 (R3), 90FEAB55 (R1, rollback R3), BE08ECE5 (dinainte de R1)
#   pas 2  G5: cache-ul Cryptex (os.dmg) neschimbat de R3? adaptorul comun rulează (PREPARED în jurnal de la pornire)
#   pas 3  pachetul R4 de pe iMac: K1f-tg (2e6543bc) și definițiile 26B131-4 (fam 577094c7, rezervă min 3a27b91c)
#   pas 4  starea Data a FAT/exFAT (GG-DATA-FAT-KEXT-MOUNT r1, aplicat pe R3): 3 fișiere + fstab, doar inventar
#   pas 5  inventarul de curățare (DOAR listă, nimic șters): chitanța AOT v8, ~/Developer, /tmp, chitanțele gg din /private/var/db
#   pas 6  spațiu liber + crash-urile de la pornire ale proceselor urmărite
# Raport: ~/Desktop/Golden/GG-R4/rapoarte/Inventar-R4-<dată>.txt
set -u
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
G="$HOME/Desktop/Golden"; D="$G/GG-R4"; TARGET="${1:-<user>@<lan-ip>}"; mkdir -p "$D/rapoarte"
STAMP=$(date +%Y%m%d-%H%M%S); OUT="$D/rapoarte/Inventar-R4-$STAMP.txt"
sha() { shasum -a 256 "$1" 2>/dev/null | awk '{print $1}'; }
read -r -d '' REMOTE <<'EOF'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
W="$HOME/Developer/GG-R4-INV"; rm -rf "$W"; mkdir -p "$W"; cd "$W" || exit 1
echo "VIATA_INV $(date '+%F %T') pid $$"
exec > >(while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done) 2>&1
t(){ perl -e 'my $s=shift; my $p=fork; if(!$p){setpgrp(0,0); exec @ARGV or exit 127} $SIG{ALRM}=sub{kill "KILL",-$p; exit 124}; alarm $s; waitpid $p,0; my $r=$?; exit(($r & 127) ? 128+($r & 127) : $r>>8)' "$@"; }
P=0; F=0; I=0
ok(){ P=$((P+1)); echo "PASS  $*"; }; ko(){ F=$((F+1)); echo "FAIL  $*"; }; inf(){ I=$((I+1)); echo "INFO  $*"; }
s16(){ shasum -a 256 "$1" 2>/dev/null | cut -c1-16; }
BOOT=$(sysctl -n kern.boottime | sed 's/^{ sec = \([0-9]*\),.*/\1/')
echo "=== pas 0: starea R3"
echo "pornit la: $(date -r $BOOT '+%F %T'); uptime: $(uptime | sed 's/.*up/up/')"
SNAP=$(diskutil info / | awk -F': *' '/Snapshot UUID/{print $2; exit}')
[ "$SNAP" = 3E52E2F0-C484-43E4-89EF-7C330EDD8BC5 ] && ok "pornit pe snapshotul R3 $SNAP" || ko "snapshotul de pornire e $SNAP, nu 3E52E2F0"
H=/usr/lib/hao
for w in "libhao.dylib d8a7b8c54ca0d356" "libhao_identity.dylib 0c8c395f7f5b69c2" "libGGKeplerFramebuffer.dylib c3d4a1cdadd842d3" "libGGMetalABIIngress.dylib 97dc51c765677741"; do
  set -- $w; v=$(s16 "$H/$1"); [ "$v" = "$2" ] && ok "$1 = $v (R3)" || ko "$1 = ${v:-lipsă}, așteptat $2"; done
DD="/Library/Application Support/hao/definitions"
echo "definiții pe Data: $(ls "$DD" 2>/dev/null | tr '\n' ' ')"
[ "$(s16 "$DD/26B131-3.haodefs")" = 9560842e132c516c ] && ok "26B131-3 = 9560842e (activă în R3)" || ko "26B131-3 diferă sau lipsește"
[ -e "$DD/26B131-4.haodefs" ] && inf "26B131-4 există deja pe Data (neașteptat înainte de R4)" || ok "26B131-4 încă absentă pe Data (intră doar prin R4)"
echo "if/: $(ls "$H/if" 2>/dev/null | wc -l | tr -d ' ') unități"
echo
echo "=== pas 1: recuperabilitatea (snapshoturi)"
DEV=$(diskutil info / | awk -F': *' '/Device Node/{print $2; exit}'); VOL=$(printf '%s' "$DEV" | sed -E 's/(disk[0-9]+s[0-9]+)s[0-9]+$/\1/')
echo "volum de sistem: $VOL (montat ca $DEV)"
t 60 diskutil apfs listSnapshots "$VOL" > snaps.txt 2>&1
grep -E 'Name:|UUID|XID' snaps.txt | sed 's/^[ |+-]*/  /' | head -24
for u in "3E52E2F0 R3 (pornirea actuală)" "90FEAB55 R1 (rollback-ul R3)" "BE08ECE5 dinainte de R1"; do
  set -- $u; k=$1; shift; grep -q "$k" snaps.txt && ok "snapshot $k prezent: $*" || ko "snapshot $k LIPSEȘTE: $*"; done
echo "chitanțe de tranzacție pe Data (/private/var/db/gg-*):"
ls -ld /private/var/db/gg-* 2>/dev/null | awk '{print "  " $1, $3, $6, $7, $8, $9}'
echo
echo "=== pas 2: G5 — cache-ul Cryptex și adaptorul comun"
find /System/Volumes/Preboot -maxdepth 6 -name 'os*.dmg' -size +1G 2>/dev/null > dmg.txt
if [ -s dmg.txt ]; then while read -r f; do m=$(stat -f %m "$f"); echo "  $(stat -f '%z B, modificat %Sm' -t '%F %T' "$f") $f"
    [ "$m" -lt 1796650200 ] && ok "os.dmg nemodificat de R3 (ultima modificare înainte de aplicarea R3, 07.12 15:30): $(basename "$f")" || inf "os.dmg modificat după 07.12 15:30: $(basename "$f") (de verificat față de f6812d1a)"; done < dmg.txt
else inf "os.dmg nu e vizibil fără root în Preboot; R3 nu atinge Cryptex prin construcție (GG-SNAPSHOT-R3: „NU atinge … Cryptex”)"; fi
t 90 log show --start "$(date -r $BOOT '+%F %T')" --style compact --predicate 'eventMessage CONTAINS "GG_E_R4_ABI"' > abi.txt 2>/dev/null
n=$(grep -c 'PREPARED' abi.txt); echo "  GG_E_R4_ABI PREPARED de la pornire: $n linii, procese: $(grep 'PREPARED' abi.txt | grep -o '[A-Za-z.]*\[[0-9]*' | sed 's/\[.*//' | sort | uniq -c | sort -rn | head -6 | awk '{printf "%s×%s ", $2, $1}')"
grep -m1 'PREPARED' abi.txt | cut -c1-220 | sed 's/^/    exemplu: /'
[ "$n" -gt 0 ] && ok "adaptorul comun rulează în sesiunea R3 (PREPARED)" || inf "fără PREPARED în jurnal de la pornire (posibil rotit sau nicio aplicație Metal nativă)"
echo
echo "=== pas 4: Data — FAT/exFAT (GG-DATA-FAT-KEXT-MOUNT r1), doar inventar"
for w in "/Library/Preferences/FeatureFlags/Domain/FSKit.plist b7dc0af3" "/Library/Preferences/FeatureFlags/Domain/DiskArbitration.plist 1f75b871" \
         "/Library/Preferences/SystemConfiguration/com.apple.DiskArbitration.diskarbitrationd.plist 10c4befe" "/private/etc/fstab 11534824"; do
  set -- $w; v=$(s16 "$1"); [ "${v:0:8}" = "$2" ] && ok "$(basename "$1") = ${v:0:8} $(stat -f '%Su:%Sg %Lp' "$1")" || ko "$(basename "$1") = ${v:-lipsă}, așteptat $2"; done
grep -n -i 'ntfs\|#GG-F-R1' /private/etc/fstab 2>/dev/null | cut -c1-160 | sed 's/^/  fstab: /'
grep -q -i '^[^#].*ntfs.*noauto' /private/etc/fstab 2>/dev/null && ok "protecția NTFS din fstab e activă (trebuie să rămână)" || ko "protecția NTFS din fstab NU e activă"
echo
echo "=== pas 5: inventarul de curățare (DOAR listă, nimic șters)"
for d in /private/var/db/gg-r3-aot-20261207-153703 "$HOME/Developer/GG-R3"; do
  if [ -e "$d" ]; then k=$(t 60 du -sk "$d" 2>/dev/null | tail -1 | cut -f1); if [ "${k:-0}" -gt 0 ] 2>/dev/null; then z="$((k/1024)) MB"; else z="necitibil fără root (R3: 3,6 GB)"; fi
    echo "  $d: $z, $(stat -f 'modificat %Sm' -t '%F %T' "$d")"; else echo "  $d: absent"; fi; done
echo "  ~/Developer:"; ls -1 "$HOME/Developer" 2>/dev/null | grep -v '^GG-R4-INV$' | while read -r x; do k=$(t 30 du -sk "$HOME/Developer/$x" 2>/dev/null | cut -f1); echo "    $x ${k:+$((k/1024)) MB}"; done
echo "  /tmp/gg-*: $(ls -d /tmp/gg-* 2>/dev/null | tr '\n' ' ')"
echo "  rapoarte de crash în DiagnosticReports (utilizator): $(ls "$HOME/Library/Logs/DiagnosticReports" 2>/dev/null | wc -l | tr -d ' ')"
echo
echo "=== pas 6: spațiu liber și crash-uri de la pornire"
df -h / /System/Volumes/Data 2>/dev/null | sed 's/^/  /'
touch -t "$(date -r $BOOT '+%Y%m%d%H%M.%S')" tb
for p in WindowServer Dock Finder ControlCenter WeatherMenu Weather sharingd nsurlsessiond com.apple.cmio.registerassistantservice Safari iconservicesagent findmylocateagent; do
  n=$(find "$HOME/Library/Logs/DiagnosticReports" /Library/Logs/DiagnosticReports -maxdepth 1 -name "$p-*.ips" -newer tb 2>/dev/null | wc -l | tr -d ' ')
  [ "$n" = 0 ] || echo "  crash-uri de la pornire: $p = $n"; done
echo
echo "REZULTAT INVENTAR R4: PASS=$P FAIL=$F INFO=$I"
cd "$HOME"; rm -rf "$W"; ls -d "$W" 2>/dev/null || echo "curățare MacBook: ZERO LEFTOVERS"
echo GG_INV_END
EOF
{
echo "GG_R4_INVENTAR start $(date '+%F %T')"
echo "=== pas 3: pachetul R4 pe iMac"
K="$D/K1f-tg/build/libGGKeplerFramebuffer.dylib"
[ "$(sha "$K")" = 2e6543bc90ed92a3118fd723406eb15b0948f614b99f2ee514ad8c17c81103ec ] && echo "PASS  K1f-tg pregătit: $K (2e6543bc90ed)" || echo "FAIL  K1f-tg lipsește sau diferă: $K"
for v in "fam 577094c7008fdd429da77a6952b00655cb2acfcb1cbed6c0f14077163e101e36" "min 3a27b91c2854c2c012ca50f711086ce0c4394d5fcebc2a30c8ce798d3207139c"; do
  set -- $v; f="$G/GG-ORIENT-R2/payload-r4/$1/26B131-4.haodefs"
  [ "$(sha "$f")" = "$2" ] && echo "PASS  26B131-4 ($1) pregătit: ${2:0:12}" || echo "FAIL  26B131-4 ($1) lipsește sau diferă: $f"; done
echo "[$(date +%T)] citesc MacBook-ul prin SSH (≤5 min)"
busy=$(ssh -o ConnectTimeout=30 "$TARGET" 'pgrep -f "Developer/GG-(R4-K1F|VREME-P[0-9]+|NVFLICKER-P[0-9]+|ORIENT|SNAP-DUPA|FSKIT|F-R1|R4-INV)" | tr "\n" " "' 2>/dev/null) || { echo "STOP: MacBook-ul nu răspunde prin SSH"; exit 1; }
[ -z "${busy// /}" ] && echo "MacBook liber" || echo "INFO  pe MacBook rulează o probă (pid $busy); inventarul doar citește, continui"
printf '%s' "$REMOTE" | perl -e 'alarm 300; exec @ARGV' ssh -o ConnectTimeout=30 -o ServerAliveInterval=15 "$TARGET" 'bash -s' 2>&1
echo "GG_R4_INVENTAR_END $(date '+%F %T')"
} 2>&1 | tee "$OUT"
echo; echo "Raport: $OUT"; echo "Spune-mi „Gata”."

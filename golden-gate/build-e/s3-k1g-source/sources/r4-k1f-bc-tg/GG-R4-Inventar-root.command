#!/bin/bash
# GG-R4-Inventar-root — completează inventarul R4 cu ce se poate citi doar ca root pe MacBook. DOAR CITIRE: nu scrie, nu șterge nimic.
# Cere parola MacBook-ului o singură dată (sudo pe MacBook, prin SSH). De ce: inventarul fără root (20:54) n-a putut lista snapshoturile
# APFS și n-a recunoscut linia NTFS din fstab (erori ale criteriului, nu ale sistemului: snapshotul de pornire e 3E52E2F0, iar fstab
# are exact suma lăsată de firul FAT/exFAT). Aici:
#   1  snapshoturile volumului de sistem: 3E52E2F0 (R3), 90FEAB55 (R1, rollback-ul R3), BE08ECE5 (dinainte de R1)
#   2  protecția NTFS: fiecare volum NTFS de pe disc are în fstab o linie activă cu noauto (după UUID)
#   3  G5: os.dmg din Preboot (mărime, dată) față de perechea f6812d1a (14.772.338.688 B) și de aplicarea R3 (07.12 15:30)
#   4  curățare: mărimea chitanței AOT v8 (doar mărimea; nu se șterge)
# Raport: ~/Desktop/Golden/GG-R4/rapoarte/Inventar-R4-root-<dată>.txt
set -u
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
D="$HOME/Desktop/Golden/GG-R4"; TARGET="${1:-<user>@<lan-ip>}"; mkdir -p "$D/rapoarte"
STAMP=$(date +%Y%m%d-%H%M%S); OUT="$D/rapoarte/Inventar-R4-root-$STAMP.txt"
L=$(mktemp -d /tmp/gg-r4inv.XXXXXX); trap 'rm -rf "$L"' EXIT
cat > "$L/r.sh" <<'EOF'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
P=0; F=0; I=0
ok(){ P=$((P+1)); echo "PASS  $*"; }; ko(){ F=$((F+1)); echo "FAIL  $*"; }; inf(){ I=$((I+1)); echo "INFO  $*"; }
echo "VIATA_INVR $(date '+%F %T') utilizator $(id -un)"
[ "$(id -u)" = 0 ] || { echo "STOP: nu rulez ca root"; exit 1; }
echo "=== 1: snapshoturile volumului de sistem"
DEV=$(diskutil info / | awk -F': *' '/Device Node/{print $2; exit}'); VOL=$(printf '%s' "$DEV" | sed -E 's/(disk[0-9]+s[0-9]+)s[0-9]+$/\1/')
BS=$(diskutil info / | awk -F': *' '/Snapshot UUID/{print $2; exit}')
echo "volum: $VOL (montat ca $DEV); snapshot de pornire: $BS"
S=$(diskutil apfs listSnapshots "$VOL" 2>&1); printf '%s\n' "$S" | grep -E 'Name|UUID|XID|Snapshot|rror' | sed 's/^[ |+-]*/  /' | head -40
for u in "3E52E2F0 R3 (pornirea actuală)" "90FEAB55 R1 (rollback-ul R3)" "BE08ECE5 dinainte de R1"; do
  set -- $u; k=$1; shift; printf '%s\n' "$S" | grep -q "$k" && ok "snapshot $k prezent: $*" || ko "snapshot $k nu apare în listă: $*"; done
echo
echo "=== 2: protecția NTFS din fstab"
grep -n . /private/etc/fstab | sed 's/^/  fstab /'
n=0; for d in $(diskutil list | awk '/Microsoft Basic Data|Windows_NTFS|NTFS/{print $NF}'); do
  i=$(diskutil info "$d" 2>/dev/null); fs=$(printf '%s\n' "$i" | awk -F': *' '/Type \(Bundle\)|File System Personality/{print $2; exit}')
  vu=$(printf '%s\n' "$i" | awk -F': *' '/Volume UUID/{print $2; exit}'); nm=$(printf '%s\n' "$i" | awk -F': *' '/Volume Name/{print $2; exit}')
  echo "  volum $d: nume ${nm:-?}, tip ${fs:-?}, UUID ${vu:-?}"
  case "$fs" in *[Nn][Tt][Ff][Ss]*|*[Ll][Ii][Ff][Ss]*|*[Mm]icrosoft*) n=$((n+1))
    if [ -n "$vu" ] && grep -v '^[[:space:]]*#' /private/etc/fstab | grep -i "$vu" | grep -q 'noauto'; then ok "NTFS $d (${nm:-?}) protejat în fstab: linie activă cu noauto"
    else ko "NTFS $d (${nm:-?}) fără linie activă noauto în fstab"; fi;;
  esac; done
[ $n = 0 ] && inf "niciun volum NTFS găsit de diskutil list"
echo
echo "=== 3: G5 — os.dmg în Preboot"
find /System/Volumes/Preboot -maxdepth 7 -name 'os*.dmg' -size +1G 2>/dev/null | while read -r f; do
  z=$(stat -f %z "$f"); m=$(stat -f %m "$f"); echo "  $z B, modificat $(stat -f %Sm -t '%F %T' "$f"): $f"
  [ "$z" = 14772338688 ] && echo "PASS  mărimea = perechea de rollback f6812d1a (14.772.338.688 B): $(basename "$f")" || echo "INFO  mărime diferită de f6812d1a: $(basename "$f")"
  [ "$m" -lt 1796650200 ] && echo "PASS  nemodificat de R3 (înainte de 07.12 15:30): $(basename "$f")" || echo "INFO  modificat după 07.12 15:30: $(basename "$f")"
done
echo
echo "=== 4: curățare (doar mărimi, nimic șters)"
for d in /private/var/db/gg-r3-aot-20261207-153703 /private/var/db/gg-fskit-f-r1; do [ -e "$d" ] && echo "  $(du -sh "$d" 2>/dev/null | cut -f1)  $d ($(find "$d" -type f 2>/dev/null | wc -l | tr -d ' ') fișiere)"; done
echo
echo "REZULTAT INVENTAR R4 (root): PASS=$P FAIL=$F INFO=$I (+ liniile PASS/INFO de la os.dmg)"
EOF
{
echo "GG_R4_INVENTAR_ROOT start $(date '+%F %T')"
ssh -o ConnectTimeout=30 "$TARGET" 'rm -rf "$HOME/Developer/GG-R4-INVR"; mkdir -p "$HOME/Developer/GG-R4-INVR"' || { echo "STOP: MacBook-ul nu răspunde prin SSH"; exit 1; }
scp -q "$L/r.sh" "$TARGET:Developer/GG-R4-INVR/r.sh" || { echo "STOP: copierea a eșuat"; exit 1; }
echo ">>> Parola MacBook-ului (sudo pe MacBook), o singură dată:"
ssh -t -o ConnectTimeout=30 "$TARGET" 'sudo -p "Parola MacBook-ului: " bash "$HOME/Developer/GG-R4-INVR/r.sh"; rc=$?; rm -rf "$HOME/Developer/GG-R4-INVR"; ls -d "$HOME/Developer/GG-R4-INVR" 2>/dev/null || echo "curățare MacBook: ZERO LEFTOVERS"; exit $rc'
echo "GG_R4_INVENTAR_ROOT_END $(date '+%F %T')"
} 2>&1 | tee "$OUT"
tr -d '\r' < "$OUT" > "$OUT.tmp" && mv -f "$OUT.tmp" "$OUT"
echo; echo "Raport: $OUT"; echo "Spune-mi „Gata”."

#!/bin/bash
# GG-hao-revenire r2 - inapoi la snapshotul dinaintea fisierelor HAO noi. Sta in Preboot/GG-hao-N, langa fisierele vechi. Neschimbat fata de r1 in afara de acest text.
#   Golden: aceeasi comanda cu --revenire, de pe Mac Pro.   Alt macOS: sudo bash /Volumes/Preboot/GG-hao-N/revenire.sh   Recovery: bash /Volumes/Preboot/GG-hao-N/revenire.sh
# Pune fisierele vechi inapoi pe volum si alege snapshotul vechi; daca bless nu il poate alege, face un snapshot nou. Nu atinge Cryptex, EFI, Data; nu sterge snapshoturi. Numai comenzi care exista si in Recovery.
set -u; trap '' HUP PIPE; export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C; umask 022
case "$0" in /*) AICI="${0%/*}";; */*) AICI="$PWD/${0%/*}";; *) AICI="$PWD";; esac
LIVE=""
curat() { sync; [ -z "$LIVE" ] || { umount "$LIVE" 2>/dev/null || diskutil unmount "$LIVE" >/dev/null 2>&1; rmdir "$LIVE" 2>/dev/null; LIVE=""; }; }
stop() { echo "OPRIT: $*"; curat; echo "GG_PC_HAO=FAIL"; exit 1; }
gata() { mv "$AICI/date.txt" "$AICI/date-folosit.txt" 2>/dev/null; curat; echo "Gata: sistemul de dinainte. Reporneste in Golden."; echo "GG_PC_HAO=REVENIT"; exit 0; }
camp() {  # OBIECT ETICHETA -> valoarea din diskutil info
  local l; diskutil info "$1" 2>/dev/null | while IFS= read -r l; do case "$l" in *"$2:"*) l="${l#*"$2:"}"; l="${l#"${l%%[! ]*}"}"; echo "${l%"${l##*[! ]}"}"; break;; esac; done; }
nrsnap() { diskutil apfs listSnapshots "$DEV" 2>/dev/null | { n=0; while IFS= read -r l; do case "$l" in *"+-- "*) n=$((n+1));; esac; done; echo $n; }; }
ales() {  # snapshotul din care va porni volumul: diskutil scrie langa el "Will root to (boot from) this snapshot"
  local l u=""; diskutil apfs listSnapshots "$DEV" 2>/dev/null | while IFS= read -r l; do
    case "$l" in *"+-- "*) u="${l##*"+-- "}"; u="${u%% *}";; esac
    case "$l" in *"Will root to"*) echo "$u"; break;; esac; done; }
[ "$EUID" = 0 ] || { echo "trebuie root: sudo bash $0"; exit 1; }
VOL=""; REF=""; while IFS='=' read -r k v; do case "$k" in VOL) VOL="$v";; REF) REF="$v";; esac; done < "$AICI/date.txt"
[ -n "$VOL" ] && [ -n "$REF" ] || stop "date.txt lipseste sau e incomplet"
DEV=$(camp "$VOL" "Device Identifier"); [ -n "$DEV" ] || stop "nu gasesc volumul de sistem Golden"
TMP="${TMPDIR:-/private/tmp}"; [ -d "$TMP" ] || TMP=/tmp; LIVE="${TMP%/}/gg-pclr.$$"
mkdir "$LIVE" && mount_apfs -o nobrowse "/dev/$DEV" "$LIVE" || stop "volumul de sistem nu se poate monta"
# fisierele vechi inapoi si pe volum, nu numai prin snapshot: altfel volumul ar ramane diferit de sistemul pornit si urmatoarea instalare s-ar opri
[ -s "$AICI/fisiere.txt" ] || stop "lista fisierelor lipseste"
while IFS='|' read -r F v n l; do [ -s "$AICI/veche-$l" ] || stop "fisierul vechi $l lipseste"; done < "$AICI/fisiere.txt"
while IFS='|' read -r F v n l; do s="$AICI/veche-$l"; t="$LIVE/$F.gg-pc"
  cat "$s" > "$t" && chown 0:0 "$t" && chmod 755 "$t" && touch -r "$s" "$t" && [ "$(stat -f %z "$t")" = "$(stat -f %z "$s")" ] || { rm -f "${t:?}"; stop "fisierul vechi $l nu s-a putut scrie"; }
  r=0; case "$(stat -f %Sf "$LIVE/$F")" in *restricted*) r=1;; esac
  chflags norestricted "$LIVE/$F" 2>/dev/null; mv -f "$t" "$LIVE/$F" || { rm -f "${t:?}"; stop "fisierul vechi $l nu s-a putut pune"; }; [ $r = 0 ] || chflags restricted "$LIVE/$F" 2>/dev/null
done < "$AICI/fisiere.txt"; sync
bless --mount "$LIVE" --snapshot "$REF" >/dev/null 2>&1; [ "$(ales)" != "$REF" ] || gata
echo "    snapshotul vechi nu s-a putut alege direct; fac un snapshot nou cu fisierele vechi"
A=$(nrsnap); bless --folder "$LIVE/System/Library/CoreServices" --bootefi --create-snapshot || stop "bless a esuat"
[ "$(nrsnap)" = $((A+1)) ] || stop "nu vad snapshotul nou; trimite o poza inainte de repornire"
gata

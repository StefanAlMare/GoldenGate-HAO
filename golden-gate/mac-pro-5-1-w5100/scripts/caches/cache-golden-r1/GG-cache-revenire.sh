#!/bin/bash
# GG-cache-revenire r1 - inapoi la snapshotul dinaintea cache-urilor HAO. Din GG-hao-revenire r2. Sta in Preboot/GG-hao-N.
#   Golden: aceeasi comanda cu --inapoi.   Alt macOS: sudo bash /Volumes/Preboot/GG-hao-N/revenire.sh   Recovery: bash /Volumes/Preboot/GG-hao-N/revenire.sh
# Pune pe volum dosarul de cache-uri asa cum era in snapshotul vechi si alege snapshotul vechi. Nu atinge Cryptex, EFI, Data; nu sterge snapshoturi.
set -u; trap '' HUP PIPE; export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C; umask 022
case "$0" in /*) AICI="${0%/*}";; */*) AICI="$PWD/${0%/*}";; *) AICI="$PWD";; esac
LIVE=""; OM=""
curat() { sync; [ -z "$OM" ] || { umount "$OM" 2>/dev/null || diskutil unmount "$OM" >/dev/null 2>&1; rmdir "$OM" 2>/dev/null; OM=""; }; [ -z "$LIVE" ] || { umount "$LIVE" 2>/dev/null || diskutil unmount "$LIVE" >/dev/null 2>&1; rmdir "$LIVE" 2>/dev/null; LIVE=""; }; }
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
VOL=""; REF=""; RN=""; C=""; while IFS='=' read -r k v; do case "$k" in VOL) VOL="$v";; REF) REF="$v";; RN) RN="$v";; DOSAR) C="$v";; esac; done < "$AICI/date.txt"
[ -n "$VOL" ] && [ -n "$REF" ] && [ -n "$RN" ] && [ -n "$C" ] || stop "date.txt lipseste sau e incomplet"
DEV=$(camp "$VOL" "Device Identifier"); [ -n "$DEV" ] || stop "nu gasesc volumul de sistem Golden"
TMP="${TMPDIR:-/private/tmp}"; [ -d "$TMP" ] || TMP=/tmp; LIVE="${TMP%/}/gg-pclr.$$"
mkdir "$LIVE" && mount_apfs -o nobrowse "/dev/$DEV" "$LIVE" || stop "volumul de sistem nu se poate monta"
# dosarul vechi inapoi si pe volum, nu numai prin snapshot: altfel volumul ar ramane diferit de sistemul pornit si urmatoarea instalare s-ar opri
[ "$C" = usr/lib/hao/aot ] || stop "dosar neasteptat $C"
OM="${TMP%/}/gg-pcor.$$"; mkdir "$OM" && mount_apfs -o rdonly,nobrowse -s "$RN" "/dev/$DEV" "$OM" || stop "snapshotul vechi nu se poate deschide"
[ -d "$OM/$C" ] || stop "snapshotul vechi nu are dosarul de cache-uri"
r=0; case "$(stat -f %Sf "$LIVE/$C" 2>/dev/null)" in *restricted*) r=1;; esac; chflags norestricted "$LIVE/$C" 2>/dev/null
rm -rf "${LIVE:?}/${C:?}" && cp -Rp "$OM/$C" "$LIVE/$C" || stop "dosarul vechi nu s-a putut pune"; [ $r = 0 ] || chflags restricted "$LIVE/$C" 2>/dev/null
umount "$OM" 2>/dev/null || diskutil unmount "$OM" >/dev/null 2>&1; rmdir "$OM" 2>/dev/null; OM=""; sync
bless --mount "$LIVE" --snapshot "$REF" >/dev/null 2>&1; [ "$(ales)" != "$REF" ] || gata
echo "    snapshotul vechi nu s-a putut alege direct; fac un snapshot nou cu fisierele vechi"
A=$(nrsnap); bless --folder "$LIVE/System/Library/CoreServices" --bootefi --create-snapshot || stop "bless a esuat"
[ "$(nrsnap)" = $((A+1)) ] || stop "nu vad snapshotul nou; trimite o poza inainte de repornire"
gata

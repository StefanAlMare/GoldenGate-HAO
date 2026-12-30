#!/bin/bash
# Golden Gate, MBP91 INSTALLER: cache-urile HAO pe volumul de sistem (Find My oprit pentru memorie, refuzurile din sandbox; GG-ISS-053, GG-ISS-073).
#   bash GG-CACHE-GOLDEN.command IP utilizator [--inapoi]
# Mac-ul este pornit in Golden. Cache-urile se fac pe el, cu HAO-ul lui, apoi se pun in /usr/lib/hao/aot si se face un snapshot nou; cel vechi ramane.
# Nu schimba niciun fisier Apple. Nu reporneste. Poate merge in timp ce Mac-ul compileaza altceva (prioritate mica). Reluabil: ce e gata nu se mai face.
# Parola se scrie de doua ori: pentru legatura si pentru sudo. Scriptul nu o citeste si nu o pastreaza.
set -u; export PATH=/usr/bin:/bin:/usr/sbin:/sbin
IP="${1:-}"; WHO="${2:-}"; MOD="${3:-}"
case "$IP" in ''|-*|*[!0-9A-Za-z.:_-]*) echo "OPRIT: IP-ul nu este bun."; exit 1 ;; esac
case "$WHO" in ''|-*|*[!0-9A-Za-z._-]*) echo "OPRIT: numele nu este bun."; exit 1 ;; esac
case "$MOD" in ''|--inapoi) ;; *) echo "OPRIT: optiune necunoscuta $MOD"; exit 1 ;; esac
P="$(cd "$(dirname "$0")" && pwd)"; K="$P/cache-golden-r1"; H="$WHO@$IP"; T=""; D=""; R="$P/cache-golden-$(date +%Y%m%d-%H%M%S).txt"
F="GG-cache-pregatire.sh GG-cache-unul.sh GG-cache-motor.sh GG-cache-revenire.sh"
legat() { ssh -S "$T/s" -o ControlMaster=no "$H" "$@"; }
curat() { [ -n "$T" ] || return 0; case "$D" in /private/tmp/gg-pc.??????) legat "rm -rf '$D'" </dev/null 2>/dev/null ;; esac
  ssh -S "$T/s" -O exit "$H" 2>/dev/null; rm -f "${T:?}/s"; rmdir "$T" 2>/dev/null; T=""; }
fin() { echo "$1" | tee -a "$R"; curat; echo "GG_CACHE=$2" | tee -a "$R"; echo "Raport: $R"; [ "$2" = PASS ]; exit $?; }
trap curat EXIT; trap 'echo; echo "Intrerupt."; exit 130' INT
( cd "$K" && shasum -a 256 -c -s TRIMISE.sha256 ) || { echo "OPRIT: fisierele de trimis lipsesc sau s-au schimbat."; exit 1; }
: > "$R" || exit 1; T=$(mktemp -d /private/tmp/ggk.XXXXXX) || exit 1
echo "Parola pentru $H:"
ssh -M -S "$T/s" -fN -o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=40 "$H" || fin "OPRIT: legatura nu a reusit. Nu s-a schimbat nimic." FAIL
if [ -n "$MOD" ]; then echo "Aceeasi parola, pentru sudo:"
  ssh -S "$T/s" -t "$H" "sudo /bin/bash -c 'for d in \$(ls -d /System/Volumes/Preboot/GG-hao* | sort -V -r); do [ ! -f \$d/date.txt ] || { grep -q ^DOSAR= \$d/date.txt && exec /bin/bash \$d/revenire.sh; break; }; done; echo \"OPRIT: ultima piesa HAO pusa nu este cea cu cache-uri\"'" 2>&1 | tee -a "$R"
  tr -d '\r' < "$R" | grep -qx 'GG_PC_HAO=REVENIT' && fin "GATA. Reporneste Mac-ul: porneste ca inainte." PASS; fin "OPRIT: intoarcerea nu s-a incheiat; nu reporni pana nu vad raportul." FAIL; fi
D=$(legat 'mktemp -d /private/tmp/gg-pc.XXXXXX' </dev/null)
case "$D" in /private/tmp/gg-pc.??????) ;; *) D=""; fin "OPRIT: nu pot face dosarul temporar. Nu s-a schimbat nimic." FAIL ;; esac
COPYFILE_DISABLE=1 tar --no-xattrs -C "$K" -cf - $F | legat "tar -xf - -C '$D'" && legat "cd '$D' && shasum -a 256 -c -s -" < "$K/TRIMISE.sha256" || fin "OPRIT: fisierele nu au ajuns intregi. Nu s-a schimbat nimic." FAIL
echo "Aceeasi parola, pentru sudo. Dupa ea merge singur; lasa fereastra deschisa si nu reporni Mac-ul:"
ssh -S "$T/s" -t "$H" "sudo /usr/bin/caffeinate -ims /bin/bash -c '/bin/bash $D/GG-cache-pregatire.sh && /bin/bash $D/GG-cache-motor.sh --aplica'" 2>&1 | tee -a "$R"
tr -d '\r' < "$R" | grep -qx 'GG_CACHE_PREGATIT=PASS' || fin "OPRIT: cache-urile nu s-au terminat. Sistemul nu s-a schimbat; aceeasi comanda continua de unde a ramas." FAIL
X=$(tr -d '\r' < "$R" | grep -E '^GG_PC_HAO=' | tail -1)
[ "$X" = GG_PC_HAO=PASS ] || { [ "$X" = GG_PC_HAO=FAIL ] && fin "OPRIT: vezi motivul de mai sus." FAIL; fin "OPRIT: legatura s-a intrerupt; nu reporni pana nu vad raportul." FAIL; }
{ echo "Daca Golden nu mai porneste, din Tahoe de pe acelasi Mac:"; echo "1. diskutil mount $(tr -d '\r' < "$R" | sed -n 's/^PREBOOT_UUID=//p')"
  echo "2. sudo bash /Volumes/Preboot/$(tr -d '\r' < "$R" | sed -n 's/^INTOARCERE=//p')/revenire.sh"; } | tee -a "$R"
fin "GATA. Reporneste Mac-ul in Golden cand termina MacPorts." PASS

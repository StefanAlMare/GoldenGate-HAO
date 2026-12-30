#!/bin/bash
# Golden Gate, MBP91 INSTALLER: swift test, partea XCTest. Biblioteca libhao_identity cu GG-CORE-PLUGIN-HOST-ARM r1: un program universal pornit de un
# program tradus, cu un pachet care are numai cod ARM, porneste cu partea lui ARM, ca pe un Mac cu procesor Apple.
#   bash GG-XCTEST-GOLDEN.command IP utilizator            construieste, ruleaza swift test intreg cu HAO-ul nou separat, apoi instaleaza (un snapshot nou, cel vechi ramane)
#   bash GG-XCTEST-GOLDEN.command IP utilizator --dupa     dupa repornire: swift test pornit normal
#   bash GG-XCTEST-GOLDEN.command IP utilizator --inapoi   inapoi la biblioteca dinainte
# Nu schimba niciun fisier Apple. Cache-urile raman. Nu reporneste. Daca o verificare pica, se opreste inainte de a scrie in sistem.
# Parola se scrie de doua ori: pentru legatura si pentru sudo. Scriptul nu o citeste si nu o pastreaza.
set -u; export PATH=/usr/bin:/bin:/usr/sbin:/sbin
IP="${1:-}"; WHO="${2:-}"; MOD="${3:-}"
case "$IP" in ''|-*|*[!0-9A-Za-z.:_-]*) echo "OPRIT: IP-ul nu este bun."; exit 1 ;; esac
case "$WHO" in ''|-*|*[!0-9A-Za-z._-]*) echo "OPRIT: numele nu este bun."; exit 1 ;; esac
case "$MOD" in ''|--inapoi|--dupa) ;; *) echo "OPRIT: optiune necunoscuta $MOD"; exit 1 ;; esac
P="$(cd "$(dirname "$0")" && pwd)"; K="$P/xctest-golden-r1"; H="$WHO@$IP"; T=""; D=""; Z=$(date +%Y%m%d-%H%M%S); R="$P/xctest-golden-$Z.txt"; W="$P/xctest-lucru-$Z"
F="GG-hao-motor.sh GG-hao-revenire.sh INLOCUITE.txt proba.sh dovada.sh dupa.sh pachet.sh"
legat() { ssh -S "$T/s" -o ControlMaster=no "$H" "$@"; }
curat() { [ -n "$T" ] || return 0; case "$D" in /private/tmp/gg-pc.??????) legat "rm -rf '$D'" </dev/null 2>/dev/null ;; esac
  ssh -S "$T/s" -O exit "$H" 2>/dev/null; rm -f "${T:?}/s"; rmdir "$T" 2>/dev/null; T=""; }
fin() { echo "$1" | tee -a "$R"; curat; case "$W" in "$P"/xctest-lucru-*) [ "$2" != PASS ] || [ ! -d "$W" ] || rm -rf "$W/s" "$W/p" "$W/tmp" "$W/baza.dylib" ;; esac; echo "GG_XCTEST=$2" | tee -a "$R"; echo "Raport: $R"; [ "$2" = PASS ]; exit $?; }
trap curat EXIT; trap 'echo; echo "Intrerupt."; exit 130' INT
( cd "$K" && shasum -a 256 -c -s TRIMISE.sha256 ) || { echo "OPRIT: fisierele de trimis lipsesc sau s-au schimbat."; exit 1; }
: > "$R" || exit 1; T=$(mktemp -d /private/tmp/ggx.XXXXXX) || exit 1
echo "Parola pentru $H:"
ssh -M -S "$T/s" -fN -o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=40 "$H" || fin "OPRIT: legatura nu a reusit. Nu s-a schimbat nimic." FAIL
if [ "$MOD" = --inapoi ]; then echo "Aceeasi parola, pentru sudo:"
  ssh -S "$T/s" -t "$H" "sudo /bin/bash -c 'for d in \$(ls -d /System/Volumes/Preboot/GG-hao* | sort -V -r); do [ ! -f \$d/date.txt ] || { grep -q libhao_identity \$d/fisiere.txt && exec /bin/bash \$d/revenire.sh; break; }; done; echo \"OPRIT: ultima piesa HAO pusa nu este aceasta\"'" 2>&1 | tee -a "$R"
  tr -d '\r' < "$R" | grep -qx 'GG_PC_HAO=REVENIT' && fin "GATA. Reporneste Mac-ul: porneste ca inainte." PASS; fin "OPRIT: intoarcerea nu s-a incheiat; nu reporni pana nu vad raportul." FAIL; fi
D=$(legat 'mktemp -d /private/tmp/gg-pc.XXXXXX' </dev/null)
case "$D" in /private/tmp/gg-pc.??????) ;; *) D=""; fin "OPRIT: nu pot face dosarul temporar. Nu s-a schimbat nimic." FAIL ;; esac
COPYFILE_DISABLE=1 tar --no-xattrs -C "$K" -cf - $F | legat "tar -xf - -C '$D'" && ( cd "$K" && shasum -a 256 $F ) | legat "cd '$D' && shasum -a 256 -c -s -" || fin "OPRIT: fisierele nu au ajuns intregi. Nu s-a schimbat nimic." FAIL
if [ "$MOD" = --dupa ]; then echo "swift test pe un pachet mic, cateva minute:"
  legat "/bin/bash '$D/dupa.sh'" </dev/null 2>&1 | tee -a "$R"; grep -qx GG_DUPA=PASS "$R" && fin "GATA. swift test merge." PASS; fin "swift test nu merge inca; raportul are motivul." FAIL; fi
echo "1/4 construiesc biblioteca pe acest Mac (un fisier)"
V=$(legat 'shasum -a 256 /usr/lib/hao/libhao_identity.dylib' </dev/null | cut -d' ' -f1); [ "${#V}" = 64 ] || fin "OPRIT: Mac-ul tinta nu are HAO. Nu s-a schimbat nimic." FAIL
/bin/bash "$K/construieste.sh" "$K" "$W" "$V" 2>&1 | tee -a "$R"; grep -qx GG_CONSTRUIT=PASS "$R" || fin "OPRIT: biblioteca nu s-a construit. Nu s-a schimbat nimic." FAIL
COPYFILE_DISABLE=1 tar --no-xattrs -C "$W" -cf - nou p | legat "tar -xf - -C '$D'" && ( cd "$W" && find nou p -type f -exec shasum -a 256 {} + ) | legat "cd '$D' && shasum -a 256 -c -s -" || fin "OPRIT: biblioteca nu a ajuns intreaga. Nu s-a schimbat nimic." FAIL
echo "2/4 verific pe Mac-ul tinta defectul si reparatia, separat de sistem"
legat "/bin/bash '$D/dovada.sh'" </dev/null 2>&1 | tee -a "$R"; grep -qx GG_DOVADA=PASS "$R" || fin "OPRIT: reparatia nu a trecut verificarea separata. Nu s-a schimbat nimic." FAIL
echo "3/4 programe Apple prin HAO-ul nou, separat de sistem (1-5 minute)"
legat "/bin/bash '$D/proba.sh'" </dev/null 2>&1 | tee -a "$R"; grep -qx 'GG_PROBA=PASS' "$R" || fin "OPRIT: HAO-ul nou nu a trecut proba separata. Nu s-a schimbat nimic." FAIL
N1=$(shasum -a 256 "$W/nou/libhao_identity.dylib" | cut -d' ' -f1); echo "usr/lib/hao/libhao_identity.dylib|$N1|libhao_identity.dylib" | legat "cat > '$D/FISIERE.txt' && cp '$D/nou/libhao_identity.dylib' '$D/'" || fin "OPRIT: lista de fisiere nu s-a putut trimite. Nu s-a schimbat nimic." FAIL
echo "4/4 instalarea. Aceeasi parola, pentru sudo. Dupa ea merge singur; lasa fereastra deschisa si nu reporni Mac-ul:"
ssh -S "$T/s" -t "$H" "sudo /usr/bin/caffeinate -ims /bin/bash '$D/GG-hao-motor.sh' --aplica" 2>&1 | tee -a "$R"
X=$(tr -d '\r' < "$R" | grep -E '^GG_PC_HAO=' | tail -1)
[ "$X" = GG_PC_HAO=PASS ] || { [ "$X" = GG_PC_HAO=FAIL ] && fin "OPRIT: vezi motivul de mai sus." FAIL; fin "OPRIT: legatura s-a intrerupt; nu reporni pana nu vad raportul." FAIL; }
{ echo "Daca Golden nu mai porneste, din Tahoe de pe acelasi Mac:"; echo "1. diskutil mount $(tr -d '\r' < "$R" | sed -n 's/^PREBOOT_UUID=//p')"
  echo "2. sudo bash /Volumes/Preboot/$(tr -d '\r' < "$R" | sed -n 's/^INTOARCERE=//p')/revenire.sh"; } | tee -a "$R"
fin "GATA. Reporneste Mac-ul in Golden." PASS

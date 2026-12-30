#!/bin/bash
# Golden Gate, MBP91 INSTALLER: scoate din Golden serviciul Wi-Fi legacycoexd pus de OCLP, cand Wi-Fi-ul vine din SimpleBCM. Copia ramane pe disc.
#   bash GG-LEGACYCOEXD-GOLDEN.command IP utilizator             scoate
#   bash GG-LEGACYCOEXD-GOLDEN.command IP utilizator --inapoi    pune la loc din copie
# Mac-ul este pornit in alt macOS. Parola se scrie de doua ori: pentru legatura si pentru sudo. Scriptul nu o citeste si nu o pastreaza.
set -u; export PATH=/usr/bin:/bin:/usr/sbin:/sbin
IP="${1:-}"; WHO="${2:-}"; MOD="${3:-}"
case "$IP" in ''|-*|*[!0-9A-Za-z.:_-]*) echo "OPRIT: IP-ul nu este bun."; exit 1 ;; esac
case "$WHO" in ''|-*|*[!0-9A-Za-z._-]*) echo "OPRIT: numele nu este bun."; exit 1 ;; esac
case "$MOD" in ''|--inapoi) ;; *) echo "OPRIT: optiune necunoscuta $MOD"; exit 1 ;; esac
P="$(cd "$(dirname "$0")" && pwd)"; H="$WHO@$IP"; T=""; D=""; R="$P/legacycoexd-golden-$(date +%Y%m%d-%H%M%S).txt"
legat() { ssh -S "$T/s" -o ControlMaster=no "$H" "$@"; }
curat() { [ -n "$T" ] || return 0; case "$D" in /private/tmp/gg-coex.??????) legat "rm -rf '$D'" </dev/null 2>/dev/null ;; esac
  ssh -S "$T/s" -O exit "$H" 2>/dev/null; rm -f "${T:?}/s"; rmdir "$T" 2>/dev/null; T=""; }
fin() { echo "$1" | tee -a "$R"; curat; echo "Raport: $R"; exit "$2"; }
trap curat EXIT; trap 'echo; echo "Intrerupt."; exit 130' INT
IFS= read -r -d '' MOTOR <<'MOTOR_END'
set -u; trap '' HUP PIPE; export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C; umask 022
MOD="${1:-}"; HAO=usr/lib/hao/libmetal-framebuffer.dylib; COPIE=private/var/db/golden-gate/legacycoexd-removed
FISIERE="Library/LaunchDaemons/org.oclp.legacycoexd.plist Library/PrivilegedHelperTools/legacycoexd"
W=""; M=""; DEV=""
camp() { diskutil info "$1" 2>/dev/null | sed -n "s|^ *$2: *||p" | head -1; }
grup() { diskutil info -plist "$1" 2>/dev/null | plutil -extract APFSVolumeGroupID raw - 2>/dev/null; }
volume() { diskutil apfs list | sed -nE "s/.*APFS Volume Disk \(Role\): *(disk[0-9]+s[0-9]+) \($1\).*/\1/p"; }
jos() { umount "$1" 2>/dev/null || diskutil unmount "$1" >/dev/null 2>&1; rmdir "$1" 2>/dev/null; }
curat() { sync; [ -z "$M" ] || jos "$M" || echo "   ATENTIE: $M a ramas montat"; M=""; [ -z "$W" ] || rmdir "$W" 2>/dev/null; W=""; }
stop() { echo "OPRIT: $*"; curat; echo "GG_COEX=FAIL"; exit 1; }
trap 'stop "intrerupt"' INT TERM
[ "$(id -u)" = 0 ] || stop "trebuie root"
W=$(mktemp -d /private/tmp/gg-coex-lucru.XXXXXX) || exit 1
AICI=$(grup /); G=""
for d in $(volume System); do
  g=$(grup "$d"); [ -n "$g" ] && [ "$g" != "$AICI" ] || continue
  p=$(camp "$d" "Mount Point"); case "$p" in /*) ;; *) M="$W/s"; mkdir -p "$M"; mount_apfs -o rdonly,nobrowse "/dev/$d" "$M" 2>/dev/null || { rmdir "$M"; M=""; continue; }; p="$M" ;; esac
  [ ! -f "$p/$HAO" ] || G="$G $g"
  [ -z "$M" ] || { jos "$M" || stop "nu pot demonta $d"; M=""; }
done
set -- $G; [ $# = 1 ] || stop "am gasit $# discuri nepornite cu HAO, trebuie exact unul"
for d in $(volume Data); do [ "$(grup "$d")" != "$1" ] || DEV="$DEV $d"; done
set -- $DEV; [ $# = 1 ] || stop "nu gasesc volumul de date al lui Golden"
V=$(camp "$1" "Mount Point"); case "$V" in /*) ;; *) M="$W/d"; mkdir "$M"; mount_apfs -o nobrowse "/dev/$1" "$M" || { rmdir "$M"; M=""; stop "volumul de date nu se deschide"; }; V="$M" ;; esac
echo "   volumul de date Golden: $1"
if [ "$MOD" = --inapoi ]; then DE="$V/$COPIE"; LA="$V"; else DE="$V"; LA="$V/$COPIE"; fi
n=0; for x in $FISIERE; do [ ! -f "$DE/$x" ] || n=$((n+1)); done
if [ $n = 0 ]; then [ "$MOD" != --inapoi ] || stop "nu exista copie de pus la loc"; echo "   legacycoexd nu mai este in Golden; nu am schimbat nimic"; curat; echo "GG_COEX=PASS"; exit 0; fi
# intai copia intreaga si verificata, abia apoi se scoate
for x in $FISIERE; do [ -f "$DE/$x" ] || continue
  mkdir -p "$LA/$(dirname "$x")" && cp -p "$DE/$x" "$LA/$x" && cmp -s "$DE/$x" "$LA/$x" || stop "copierea nu a reusit; originalul este la locul lui: $x"; done
sync
if [ "$MOD" != --inapoi ]; then for x in $FISIERE; do [ ! -f "$V/$x" ] || rm -f "$V/$x" || stop "nu pot scoate $x; copia exista in /$COPIE"; echo "   scos: /$x"; done; echo "   copia: /$COPIE"
else for x in $FISIERE; do [ ! -f "$V/$x" ] || echo "   pus la loc: /$x"; done; fi
curat; echo "GG_COEX=PASS"
MOTOR_END
: > "$R" || exit 1; T=$(mktemp -d /private/tmp/ggr.XXXXXX) || exit 1
echo "Parola pentru $H:"
ssh -M -S "$T/s" -fN -o ConnectTimeout=30 -o ServerAliveInterval=15 "$H" || fin "OPRIT: legatura nu a reusit. Nu s-a schimbat nimic." 1
D=$(legat 'mktemp -d /private/tmp/gg-coex.XXXXXX' </dev/null)
case "$D" in /private/tmp/gg-coex.??????) ;; *) D=""; fin "OPRIT: nu pot face dosarul temporar. Nu s-a schimbat nimic." 1 ;; esac
printf '%s' "$MOTOR" | legat "cat > '$D/motor.sh'" && [ "$(printf '%s' "$MOTOR" | shasum -a 256 | cut -d' ' -f1)" = "$(legat "shasum -a 256 '$D/motor.sh'" </dev/null | cut -d' ' -f1)" ] || fin "OPRIT: scriptul nu a ajuns intreg. Nu s-a schimbat nimic." 1
echo "Aceeasi parola, pentru sudo:"
ssh -t -S "$T/s" -o ControlMaster=no "$H" "sudo /bin/bash '$D/motor.sh' $MOD" 2>&1 | tee -a "$R"
tr -d '\r' < "$R" | grep -qx 'GG_COEX=PASS' || fin "OPRIT: vezi motivul de mai sus." 1
fin "GATA." 0

#!/bin/bash
# Golden Gate, MBP91 INSTALLER: reparatia pentru Vremea la placile cu driver Monterey din OCLP.
#   bash GG-VREMEA-GOLDEN.command IP utilizator             proba pe placa, apoi scrierea pe discul Golden
#   bash GG-VREMEA-GOLDEN.command IP utilizator --inapoi    Golden inapoi la fisierele dinainte
# Mac-ul este pornit in Tahoe. Parola se scrie de doua ori: pentru legatura si pentru sudo. Scriptul nu o citeste si nu o pastreaza.
set -u; export PATH=/usr/bin:/bin:/usr/sbin:/sbin
IP="${1:-}"; WHO="${2:-}"; MOD="${3:-}"
case "$IP" in ''|-*|*[!0-9A-Za-z.:_-]*) echo "OPRIT: IP-ul nu este bun."; exit 1 ;; esac
case "$WHO" in ''|-*|*[!0-9A-Za-z._-]*) echo "OPRIT: numele nu este bun."; exit 1 ;; esac
case "$MOD" in ''|--inapoi) ;; *) echo "OPRIT: optiune necunoscuta $MOD"; exit 1 ;; esac
P="$(cd "$(dirname "$0")" && pwd)"; K="$P/grafica-golden-r2"; H="$WHO@$IP"; T=""; D=""
R="$P/vremea-golden-$(date +%Y%m%d-%H%M%S).txt"
legat() { ssh -S "$T/s" -o ControlMaster=no "$H" "$@"; }
curat() { [ -n "$T" ] || return 0; case "$D" in /private/tmp/gg-grafica.??????) legat "rm -rf '$D'" </dev/null 2>/dev/null ;; esac
  ssh -S "$T/s" -O exit "$H" 2>/dev/null; rm -f "${T:?}/s"; rmdir "$T" 2>/dev/null; T=""; }
fin() { echo "$1" | tee -a "$R"; curat; echo "Raport: $R"; exit "$2"; }
trap curat EXIT; trap 'echo; echo "Intrerupt."; exit 130' INT
( cd "$K" && shasum -a 256 -c -s SHA256SUMS ) || { echo "OPRIT: fisierele de trimis lipsesc sau s-au schimbat."; exit 1; }
SNAP=""
if [ "$MOD" = --inapoi ]; then
  SNAP=$(cat "$P"/vremea-golden-2*.txt 2>/dev/null | tr -d '\r' | sed -n 's/^SNAPSHOT_VECHI=//p' | head -1)
  case "$SNAP" in ''|*[!0-9A-Za-z._-]*) echo "OPRIT: nu gasesc in rapoarte snapshotul dinainte."; exit 1 ;; esac
fi
: > "$R" || exit 1; T=$(mktemp -d /private/tmp/ggr.XXXXXX) || exit 1
echo "Parola pentru $H:"
ssh -M -S "$T/s" -fN -o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=20 "$H" || fin "OPRIT: legatura nu a reusit. Nu s-a schimbat nimic." 1
D=$(legat 'mktemp -d /private/tmp/gg-grafica.XXXXXX' </dev/null)
case "$D" in /private/tmp/gg-grafica.??????) ;; *) D=""; fin "OPRIT: nu pot face dosarul temporar. Nu s-a schimbat nimic." 1 ;; esac
COPYFILE_DISABLE=1 tar -C "$K" -cf - motor.sh libmetal-framebuffer.dylib older-probe texturi-probe SHA256SUMS | legat "tar -xf - -C '$D' && cd '$D' && shasum -a 256 -c -s SHA256SUMS" || fin "OPRIT: fisierele nu au ajuns intregi. Nu s-a schimbat nimic." 1
if [ -z "$MOD" ]; then
  echo "Proba pe placa, in Tahoe:"
  legat "cd '$D' && chmod 755 older-probe texturi-probe && perl -e 'alarm 120; exec @ARGV' ./older-probe '$D/libmetal-framebuffer.dylib'" </dev/null 2>&1 | tee -a "$R"
  grep -qx 'OLDER_PROBE=PASS' "$R" || fin "OPRIT: proba nu a trecut, deci nu am scris nimic pe discul Golden." 1
  legat "cd '$D' && perl -e 'alarm 120; exec @ARGV' ./texturi-probe '$D/libmetal-framebuffer.dylib'" </dev/null 2>&1 | tee -a "$R"
  grep -qx 'TEXTURI_PROBE=PASS' "$R" || fin "OPRIT: proba texturilor nu a trecut, deci nu am scris nimic pe discul Golden." 1
  C="--aplica '$D'"
else C="--inapoi '$SNAP'"; fi
echo "Aceeasi parola, pentru sudo:"
ssh -t -S "$T/s" -o ControlMaster=no "$H" "sudo /usr/bin/caffeinate -ims /bin/bash '$D/motor.sh' $C" 2>&1 | tee -a "$R"
[ -n "$MOD" ] || { mkdir "${R%.txt}" && legat "cd '$D' && [ -d vremea ] && tar -cf - vremea" </dev/null 2>/dev/null | tar -xf - -C "${R%.txt}" 2>/dev/null; rmdir "${R%.txt}" 2>/dev/null; }
tr -d '\r' < "$R" | grep -qx 'GG_GRAFICA=PASS' || fin "OPRIT: vezi motivul de mai sus." 1
[ -z "$MOD" ] || fin "GATA. Golden este inapoi la fisierele dinainte." 0
fin "GATA. Reporneste Mac-ul in Golden." 0

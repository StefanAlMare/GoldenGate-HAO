#!/bin/bash
# Golden Gate, MBP91 INSTALLER: scrie prin SSH valorile exacte ale patch-ului USB in config.plist din EFI-ul din care a pornit Mac-ul.
#   bash GG-USB-PATCH.command IP utilizator
# Schimba numai Find si Replace la intrarea "keep buffers of 32-bit devices below 4 GB". Copia de dinainte ramane langa el.
set -u; export PATH=/usr/bin:/bin:/usr/sbin:/sbin
IP="${1:-}"; WHO="${2:-}"
case "$IP" in ''|-*|*[!0-9A-Za-z.:_-]*) echo "OPRIT: IP-ul nu este bun."; exit 1 ;; esac
case "$WHO" in ''|-*|*[!0-9A-Za-z._-]*) echo "OPRIT: numele nu este bun."; exit 1 ;; esac
IFS= read -r -d '' MOTOR <<'MOTOR_END'
set -u; export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
D="$(cd "$(dirname "$0")" && pwd)"; M=; MINE=; CFG=; NOU=
gata() { [ -n "$NOU" ] && rm -f "$NOU"; cd /; [ -n "$MINE" ] && { sync; diskutil unmount "$M" >/dev/null 2>&1 || echo "ATENTIE: EFI-ul a ramas montat la $M"; }; }
stop() { echo "OPRIT: $*. Config-ul nu a fost schimbat."; echo "GG_USB_PATCH=FAIL"; exit 1; }
trap gata EXIT
NUME='below 4 GB'; F=4889d048c1e820741f8b05; R=4885d20f1f4000741f8b05
F64=SInQSMHoIHQfiwU=; R64=SIXSDx9AAHQfiwU=
val() { plutil -extract "Kernel.Patch.$2.$3" raw -o - "$1" 2>/dev/null; }
hexa() { val "$1" "$2" "$3" | base64 -D | od -An -v -tx1 | tr -d ' \n'; }
U=$(nvram 4D1FDA02-38C7-4A6A-9CC6-4BCCA8B30102:boot-path 2>/dev/null | sed -n 's/.*GPT,\([0-9A-Fa-f-]\{36\}\),.*/\1/p')
[ -n "$U" ] || stop "OpenCore nu spune din ce EFI a pornit"
S=$(diskutil info "$U" 2>/dev/null | sed -n 's/^ *Device Identifier: *//p'); [ -n "$S" ] || stop "nu gasesc partitia EFI"
M=$(mount | sed -n "s|^/dev/$S on \(.*\) (.*|\1|p")
if [ -z "$M" ]; then M="$D/efi"; mkdir "$M" || stop "nu pot face dosarul"
  mount -t msdos -o nobrowse "/dev/$S" "$M" || diskutil mount -mountPoint "$M" "$S" || stop "nu pot monta EFI-ul"; MINE=1; fi
CFG="$M/EFI/OC/config.plist"; [ -f "$CFG" ] || stop "nu gasesc EFI/OC/config.plist"
plutil -lint -s "$CFG" || stop "config.plist este stricat"
N=$(plutil -extract Kernel.Patch raw -o - "$CFG") ; case "$N" in ''|*[!0-9]*) stop "nu pot citi Kernel > Patch" ;; esac
I=; i=0; while [ "$i" -lt "$N" ]; do case "$(val "$CFG" "$i" Comment)" in *"$NUME"*) [ -z "$I" ] || stop "intrarea apare de doua ori"; I=$i ;; esac; i=$((i+1)); done
[ -n "$I" ] || stop "intrarea USB nu este in config.plist"
echo "partitia: $S, intrarea: $I"; echo "inainte: Find $(hexa "$CFG" "$I" Find) Replace $(hexa "$CFG" "$I" Replace)"
if [ "$(hexa "$CFG" "$I" Find)" = "$F" ] && [ "$(hexa "$CFG" "$I" Replace)" = "$R" ]; then echo "Valorile sunt deja bune, nu schimb nimic."
else
  cp "$CFG" "$D/lucru.plist" || stop "nu pot copia config-ul"
  plutil -replace "Kernel.Patch.$I.Find" -data "$F64" "$D/lucru.plist" && plutil -replace "Kernel.Patch.$I.Replace" -data "$R64" "$D/lucru.plist" || stop "nu pot scrie valorile"
  [ "$(hexa "$D/lucru.plist" "$I" Find)" = "$F" ] && [ "$(hexa "$D/lucru.plist" "$I" Replace)" = "$R" ] && plutil -lint -s "$D/lucru.plist" || stop "valorile scrise nu se verifica"
  V="$M/EFI/OC/config-inainte-usb-$(date +%Y%m%d-%H%M%S).plist"
  cp "$CFG" "$V" && cmp -s "$CFG" "$V" || stop "nu pot pastra copia veche"
  NOU="$M/EFI/OC/config-nou-usb.plist"; cp "$D/lucru.plist" "$NOU" && cmp -s "$D/lucru.plist" "$NOU" || stop "nu pot scrie in EFI"
  mv -f "$NOU" "$CFG" || stop "nu pot pune config-ul nou"
  NOU=; sync; cmp -s "$D/lucru.plist" "$CFG" || { echo "ATENTIE: config-ul scris difera. Pune la loc: ${V##*/}"; echo "GG_USB_PATCH=FAIL"; exit 1; }
  echo "copia veche: EFI/OC/${V##*/}"
fi
echo "acum: Find $(hexa "$CFG" "$I" Find) Replace $(hexa "$CFG" "$I" Replace) pornit: $(val "$CFG" "$I" Enabled)"
echo "GG_USB_PATCH=PASS"
MOTOR_END
H="$WHO@$IP"; D=""; T=$(mktemp -d /private/tmp/ggp.XXXXXX) || exit 1
legat() { ssh -S "$T/s" -o ControlMaster=no "$H" "$@"; }
curat() { [ -n "$T" ] || return 0; case "$D" in /private/tmp/gg-usbp.??????) legat "rm -f -- '$D/lucru.plist' '$D/motor.sh'; rmdir '$D/efi' '$D'" </dev/null 2>/dev/null ;; esac
  ssh -S "$T/s" -O exit "$H" 2>/dev/null; rm -f "${T:?}/s"; rmdir "$T" 2>/dev/null; T=""; }
stop() { echo "OPRIT: $*"; curat; exit 1; }
trap curat EXIT; trap 'echo; echo "Intrerupt."; exit 130' INT
echo "Parola pentru $H:"
ssh -M -S "$T/s" -fN -o ConnectTimeout=20 -o ServerAliveInterval=15 "$H" || stop "legatura nu a reusit"
D=$(legat 'mktemp -d /private/tmp/gg-usbp.XXXXXX' </dev/null)
case "$D" in /private/tmp/gg-usbp.??????) ;; *) D=""; stop "nu pot face dosarul temporar" ;; esac
printf '%s' "$MOTOR" | legat "cat > '$D/motor.sh'" || stop "scriptul nu a ajuns pe Mac"
echo "Aceeasi parola, pentru sudo:"
ssh -t -S "$T/s" -o ControlMaster=no "$H" "sudo /bin/bash '$D/motor.sh'" 2>/dev/null
curat; echo "GATA."

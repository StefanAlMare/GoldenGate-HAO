#!/bin/bash
# Golden Gate, MBP91 INSTALLER: adauga prin SSH, in config.plist din EFI-ul din care a pornit Mac-ul, corectia pentru transferurile USB 1.1.
#   bash GG-USB11-PATCH.command IP utilizator [--inapoi]
# Adauga o singura intrare in Kernel > Patch; --inapoi o scoate. Copia de dinainte ramane langa config.plist.
# De ce in nucleu: IODMACommand ia paginile intermediare din vm_page_alloc_list, care nu mai stie limita de 4 GB. Corectia il trimite
# la createCopyBuffer, drumul de rezerva al Apple, care cere memorie sub 4 GB. Celelalte cazuri raman neschimbate.
set -u; export PATH=/usr/bin:/bin:/usr/sbin:/sbin
IP="${1:-}"; WHO="${2:-}"; ACT="${3:-pune}"
case "$IP" in ''|-*|*[!0-9A-Za-z.:_-]*) echo "OPRIT: IP-ul nu este bun."; exit 1 ;; esac
case "$WHO" in ''|-*|*[!0-9A-Za-z._-]*) echo "OPRIT: numele nu este bun."; exit 1 ;; esac
case "$ACT" in pune|--inapoi) ;; *) echo "OPRIT: al treilea cuvant poate fi numai --inapoi."; exit 1 ;; esac
IFS= read -r -d '' MOTOR <<'MOTOR_END'
set -u; export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
D="$(cd "$(dirname "$0")" && pwd)"; M=; MINE=; CFG=; NOU=
gata() { [ -n "$NOU" ] && rm -f "$NOU"; cd /; [ -n "$MINE" ] && { sync; diskutil unmount "$M" >/dev/null 2>&1 || echo "ATENTIE: EFI-ul a ramas montat la $M"; }; }
stop() { echo "OPRIT: $*. Config-ul nu a fost schimbat."; echo "GG_USB11_PATCH=FAIL"; exit 1; }
trap gata EXIT
ACT="${1:-pune}"
BAZA='keep buffers of 32-bit devices below 4 GB'; NUME='keep DMA copies for 32-bit devices below 4 GB'
F=48c745c80000000049837f40000f95c008c27518; R=31c0488945c83943600f94c008d0490b47407518
F64=SMdFyAAAAABJg39AAA+VwAjCdRg=; R64=McBIiUXIOUNgD5TACNBJC0dAdRg=
XML="<dict><key>Arch</key><string>x86_64</string><key>Base</key><string></string><key>Comment</key><string>Golden Gate: $NUME</string><key>Count</key><integer>1</integer><key>Enabled</key><true/><key>Find</key><data>$F64</data><key>Identifier</key><string>kernel</string><key>Limit</key><integer>0</integer><key>Mask</key><data></data><key>MaxKernel</key><string>27.99.99</string><key>MinKernel</key><string>27.0.0</string><key>Replace</key><data>$R64</data><key>ReplaceMask</key><data></data><key>Skip</key><integer>0</integer></dict>"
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
cauta() { G=; i=0; while [ "$i" -lt "$3" ]; do case "$(val "$1" "$i" Comment)" in *"$2"*) [ -z "$G" ] || return 1; G=$i ;; esac; i=$((i+1)); done; }
buna() { [ "$(hexa "$1" "$2" Find)" = "$F" ] && [ "$(hexa "$1" "$2" Replace)" = "$R" ] && [ "$(val "$1" "$2" Enabled)" = true ]; }
numar() { plutil -extract Kernel.Patch raw -o - "$1"; }
cauta "$CFG" "$BAZA" "$N" && [ -n "$G" ] || stop "corectia USB de dinainte nu este in config.plist"; B=$G
cauta "$CFG" "$NUME" "$N" || stop "intrarea apare de doua ori"; I=$G
echo "partitia: $S"; L="$D/lucru.plist"; LUCRU=
if [ "$ACT" = --inapoi ]; then
  if [ -z "$I" ]; then echo "Corectia nu este in config, nu schimb nimic."; else LUCRU=1; cp "$CFG" "$L" && plutil -remove "Kernel.Patch.$I" "$L" || stop "nu pot scoate intrarea"
    [ "$(numar "$L")" = $((N-1)) ] && cauta "$L" "$NUME" $((N-1)) && [ -z "$G" ] || stop "scoaterea nu se verifica"; fi
elif [ -n "$I" ] && buna "$CFG" "$I"; then echo "Corectia este deja in config, nu schimb nimic."
else LUCRU=1; cp "$CFG" "$L" || stop "nu pot copia config-ul"
  if [ -n "$I" ]; then plutil -replace "Kernel.Patch.$I" -xml "$XML" "$L" || stop "nu pot scrie intrarea"; K=$N
  else plutil -insert "Kernel.Patch.$B" -xml "$XML" "$L" || stop "nu pot adauga intrarea"; K=$((N+1)); fi
  [ "$(numar "$L")" = "$K" ] && cauta "$L" "$NUME" "$K" && [ -n "$G" ] && buna "$L" "$G" && cauta "$L" "$BAZA" "$K" && [ -n "$G" ] || stop "intrarea scrisa nu se verifica"
fi
if [ -n "$LUCRU" ]; then plutil -lint -s "$L" || stop "config-ul nou nu se verifica"
  V="$M/EFI/OC/config-inainte-usb11-$(date +%Y%m%d-%H%M%S).plist"
  cp "$CFG" "$V" && cmp -s "$CFG" "$V" || stop "nu pot pastra copia veche"
  NOU="$M/EFI/OC/config-nou-usb.plist"; cp "$D/lucru.plist" "$NOU" && cmp -s "$D/lucru.plist" "$NOU" || stop "nu pot scrie in EFI"
  mv -f "$NOU" "$CFG" || stop "nu pot pune config-ul nou"
  NOU=; sync; cmp -s "$D/lucru.plist" "$CFG" || { echo "ATENTIE: config-ul scris difera. Pune la loc: ${V##*/}"; echo "GG_USB11_PATCH=FAIL"; exit 1; }
  echo "copia veche: EFI/OC/${V##*/}"
fi
N=$(numar "$CFG"); cauta "$CFG" "$NUME" "$N"; if [ -n "$G" ]; then echo "acum: corectia este in config, pornita: $(val "$CFG" "$G" Enabled)"; else echo "acum: corectia nu este in config"; fi
echo "GG_USB11_PATCH=PASS"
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
ssh -t -S "$T/s" -o ControlMaster=no "$H" "sudo /bin/bash '$D/motor.sh' $ACT" 2>/dev/null
curat; echo "GATA."

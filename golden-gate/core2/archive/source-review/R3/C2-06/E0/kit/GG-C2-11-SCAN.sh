#!/bin/bash
# GG-C2-11-SCAN · CORE2 · scan complet al lui Golden pe P5Q, DOAR CITIRE. Rulat în Golden cu sudo (de obicei prin GG-C2-11-SCAN-IMAC.sh).
# Nu scrie nimic în sistem: singura ieșire e ~/GG-E0/scan-golden.tgz (+ copia cu dată). Temporarul se șterge, niciun proces rămas.
# Secțiuni: identitate și boot, kexturi, GPU/Metal/WindowServer, jurnalul pornirii curente (markeri GG, defecte, USB, libhao),
# crash-uri, servicii launchd, procese, USB, rețea, audio/Bluetooth, stocare, HAO, energie, ioreg complet.
set -u
export PATH=/usr/bin:/bin:/usr/sbin:/sbin:/usr/libexec
TEST=${GG_C2_SCAN_TEST:-0}
[[ $EUID == 0 || $TEST == 1 ]] || { echo 'rulează cu sudo'; exit 1; }
U=${SUDO_USER:-$(id -un)}; H=$(eval echo "~$U")
BUILD=$(sw_vers -buildVersion 2>/dev/null)
[[ $BUILD == 26B131 || $TEST == 1 ]] || { echo "OPRIT: nu e Golden 26B131 (build $BUILD)"; echo 'GG_C2_11_SCAN=FAIL'; exit 1; }
TS=$(date -u +%Y%m%dT%H%M%SZ); B=$H/GG-E0; [[ $TEST == 1 && -n ${GG_C2_SCAN_OUT:-} ]] && B=$GG_C2_SCAN_OUT; O=$B/scan-$TS
mkdir -p "$O" || { echo 'GG_C2_11_SCAN=FAIL'; exit 1; }
T0=$(date +%s)
p(){ echo "[$(date +%H:%M:%S)] $*"; }
# t SEC cmd… : rulează cu limită de timp; la depășire omoară comanda (fără procese rămase) și notează
t(){ local s=$1; shift; "$@" & local c=$! n=0
  while kill -0 "$c" 2>/dev/null; do
    if (( n >= s )); then kill -9 "$c" 2>/dev/null; echo "TIMEOUT ${s}s: $*" >> "$O/timeouts.txt"; break; fi
    sleep 1; n=$((n+1)); done
  wait "$c" 2>/dev/null; }
hdr(){ echo; echo "### $*"; }

p "GG-C2-11-SCAN (CORE2) · build $BUILD · ieșire $O"

p '1/14 identitate și boot'
{ hdr date; date; date -u
  hdr sw_vers; sw_vers
  hdr uname; uname -a
  hdr boot-args; sysctl -n kern.bootargs; nvram boot-args 2>&1
  hdr OpenCore; nvram REDACTED_UUID:opencore-version 2>&1
  hdr sysctl; sysctl kern.osversion kern.boottime kern.bootsessionuuid hw.model hw.memsize hw.ncpu hw.physicalcpu machdep.cpu.brand_string machdep.cpu.features machdep.cpu.extfeatures machdep.cpu.leaf7_features 2>&1
  hdr uptime; uptime
  hdr fus-orar; ls -l /etc/localtime
  hdr csrutil; csrutil status 2>&1
  hdr volum-pornit; diskutil info / 2>&1
  hdr mount; mount
} > "$O/01-identitate.txt" 2>&1

p '2/14 USB (prioritar): controlere, arbore, jurnalul kernelului, dmesg'
{ hdr IOUSB; t 60 ioreg -p IOUSB -w0 -l 2>&1
  hdr EHCI; t 60 ioreg -r -c AppleUSBEHCIPCI -w0 -l 2>&1
  hdr XHCI; t 60 ioreg -r -c AppleUSBXHCIPCI -w0 -l 2>&1
  hdr UHCI-OHCI; t 30 ioreg -r -c AppleUSBUHCIPCI -w0 -l 2>&1; t 30 ioreg -r -c AppleUSBOHCIPCI -w0 -l 2>&1
  hdr controlere-PCI-USB-clasa-0c03
  t 60 ioreg -r -c IOPCIDevice -w0 -l 2>/dev/null | awk '/^[ |]*\+-o /{blk=$0; keep=0; next} {blk=blk"\n"$0} /"class-code" = <[0-3]0030c00>/{keep=1} /^[ |]*}/{if(keep){print blk; print "----"}; keep=0}' | head -400
  hdr kexturi-USB; (t 60 kmutil showloaded --list-only 2>/dev/null || kextstat -l 2>/dev/null) | grep -i -E 'usb|ehci|uhci|ohci|xhci|USBToolBox|UTB'
  hdr SPUSBHostDataType; t 120 system_profiler SPUSBHostDataType 2>&1
} > "$O/02-usb.txt" 2>&1
t 30 dmesg > "$O/02-dmesg.txt" 2>&1
t 300 log show --last boot --style compact --predicate 'process == "kernel"' > "$O/02-jurnal-kernel.txt" 2>&1
[[ $(stat -f %z "$O/02-jurnal-kernel.txt") -gt 300000000 ]] && { head -c 300000000 "$O/02-jurnal-kernel.txt" > "$O/.k" && mv -f "$O/.k" "$O/02-jurnal-kernel.txt"; }

p '2b/14 kexturi'
{ hdr kmutil-showloaded; t 90 kmutil showloaded --list-only 2>&1 || true
  hdr kextstat; t 60 kextstat -l 2>&1 || true
  hdr Library-Extensions; ls -la /Library/Extensions 2>&1
} > "$O/02-kexturi.txt" 2>&1

p '3/14 GPU, Metal și WindowServer (system_profiler poate dura)'
t 150 system_profiler SPDisplaysDataType > "$O/03-gpu-displays.txt" 2>&1
t 150 system_profiler -json SPDisplaysDataType > "$O/03-gpu-displays.json" 2>&1
{ hdr IOAccelerator; t 60 ioreg -r -c IOAccelerator -d 1 -w0 -l 2>&1
  hdr IOFramebuffer; t 60 ioreg -r -c IOFramebuffer -d 1 -w0 2>&1
  hdr WindowServer
  ws=$(pgrep -x WindowServer | head -1)
  echo "pid=${ws:-niciunul} toate=$(pgrep -x WindowServer | tr '\n' ' ')"
  [[ -n $ws ]] && ps -o pid,ppid,user,etime,time,pcpu,rss,command -p "$ws"
  hdr WindowServer-fisiere-mapate
  [[ -n $ws ]] && t 90 lsof -n -p "$ws" 2>/dev/null | grep -E 'hao|dss_shim|GeForce|NVDA|nvidia|Metal|MTL|AppleIntel|IOAccel|dyld_shared_cache' | awk '{print $NF}' | sort -u
  hdr cache-uri-Metal
  t 90 find /private/var/folders -maxdepth 5 -type d -name 'com.apple.metal*' -exec du -sk {} + 2>/dev/null
  hdr MTLCompilerService; ps -axo pid,ppid,user,etime,time,pcpu,rss,command | grep -E '[M]TLCompilerService'
} > "$O/03-gpu-windowserver.txt" 2>&1

p '4/14 jurnalul pornirii curente: markeri GG, defecte, USB, libhao (log show poate dura câteva minute)'
PRED='eventMessage CONTAINS "GG_" OR messageType == fault OR eventMessage CONTAINS "libhao" OR (process == "kernel" AND (eventMessage CONTAINS[c] "usb" OR eventMessage CONTAINS[c] "ehci" OR eventMessage CONTAINS[c] "xhci" OR eventMessage CONTAINS[c] "uhci"))'
t 420 log show --last boot --style compact --predicate "$PRED" > "$O/04-jurnal-boot.txt" 2>&1
t 120 log show --last boot --style compact --predicate 'process == "watchdogd" OR eventMessage CONTAINS "OS_REASON_WATCHDOG" OR eventMessage CONTAINS[c] "jetsam"' > "$O/04-jurnal-watchdog-jetsam.txt" 2>&1

p '5/14 crash-uri și panici'
BT=$(sysctl -n kern.boottime | sed -E 's/^[{] sec = ([0-9]+),.*/\1/'); BTS=$(date -r "$BT" '+%Y-%m-%d %H:%M:%S')
mkdir -p "$O/crash-pornirea-curenta"
{ hdr "toate rapoartele (boot curent din $BTS)"
  for d in /Library/Logs/DiagnosticReports /Library/Logs/DiagnosticReports/Retired /private/var/db/diagnostics/../../../Library/Logs/DiagnosticReports /Users/*/Library/Logs/DiagnosticReports; do
    [[ -d $d ]] && find "$d" -maxdepth 1 -type f \( -name '*.ips' -o -name '*.spin' -o -name '*.panic' -o -name '*.diag' -o -name '*.crash' -o -name '*.hang' \) -exec stat -f '%Sm %z %N' -t '%Y-%m-%d %H:%M:%S' {} + 2>/dev/null
  done | sort -u
  hdr panica-nvram; nvram -p 2>/dev/null | grep -i -E 'panic|aapl,panic' | cut -c1-400
} > "$O/05-crash-lista.txt" 2>&1
for d in /Library/Logs/DiagnosticReports /Users/*/Library/Logs/DiagnosticReports; do
  [[ -d $d ]] && find "$d" -maxdepth 1 -type f -newermt "$BTS" \( -name '*.ips' -o -name '*.spin' -o -name '*.panic' -o -name '*.diag' -o -name '*.hang' \) -exec cp -p {} "$O/crash-pornirea-curenta/" \; 2>/dev/null
done

p '6/14 servicii launchd'
{ hdr "system: ieșiri nenule"; launchctl list 2>&1 | awk 'NR==1 || ($2!="0" && $2!="-")'
  hdr system-tot; launchctl list 2>&1
  uid=$(id -u "$U" 2>/dev/null)
  hdr "gui/$uid: ieșiri nenule"; [[ -n $uid ]] && launchctl asuser "$uid" launchctl list 2>&1 | awk 'NR==1 || ($2!="0" && $2!="-")'
  hdr "gui/$uid tot"; [[ -n $uid ]] && launchctl asuser "$uid" launchctl list 2>&1
} > "$O/06-servicii.txt" 2>&1

p '7/14 procese'
{ hdr top-CPU; ps -axo pid,ppid,user,etime,time,pcpu,rss,comm -r | head -30
  hdr top-memorie; ps -axo pid,user,rss,pcpu,comm -m | head -20
  hdr toate; ps -axo pid,ppid,user,etime,time,pcpu,rss,command
} > "$O/07-procese.txt" 2>&1

p '9/14 rețea'
{ hdr ifconfig; ifconfig -a
  hdr porturi; t 60 networksetup -listallhardwareports 2>&1
  hdr ruta-implicita; route -n get default 2>&1
  hdr dns; scutil --dns 2>&1 | head -40
  hdr nwi; scutil --nwi 2>&1
} > "$O/09-retea.txt" 2>&1

p '10/14 audio și Bluetooth'
t 150 system_profiler SPAudioDataType SPBluetoothDataType > "$O/10-audio-bt.txt" 2>&1

p '11/14 hardware, software, PCI, memorie, stocare'
t 180 system_profiler SPHardwareDataType SPSoftwareDataType SPPCIDataType SPMemoryDataType SPStorageDataType SPNVMeDataType SPSerialATADataType > "$O/11-hardware.txt" 2>&1
{ hdr diskutil-list; diskutil list 2>&1
  hdr apfs; t 60 diskutil apfs list 2>&1
  hdr df; df -h
} > "$O/11-stocare.txt" 2>&1

p '12/14 HAO'
{ hdr directoare; stat -f '%Sp %Su:%Sg %N' /usr/lib/hao /usr/lib/hao/* /usr/libexec/hao 2>&1
  hdr sha256; shasum -a 256 /usr/lib/hao/*.dylib /usr/lib/hao/if/* /usr/libexec/hao /usr/lib/dss_shim.dylib 2>&1
  hdr definitii; ls -la /private/var/db/hao 2>&1; ls -la /private/var/db/hao/* 2>&1 | head -60
  hdr cache-uri-hao; du -sk /Library/Caches/hao /private/var/db/hao "$H/Library/Caches/hao" 2>/dev/null
  hdr procese-cu-libhao; t 180 lsof -n 2>/dev/null | awk '$NF ~ /\/usr\/lib\/hao\/libhao\.dylib$/ {print $1}' | sort | uniq -c | sort -rn
  hdr procese-cu-ingress; t 120 lsof -n 2>/dev/null | awk '$NF ~ /libGGMetalABIIngress|libGGKeplerFramebuffer|libmetal-framebuffer/ {print $1, $NF}' | sort | uniq -c
} > "$O/12-hao.txt" 2>&1

p '13/14 energie'
{ hdr pmset; pmset -g 2>&1; hdr asertiuni; t 30 pmset -g assertions 2>&1; hdr termic; t 20 pmset -g therm 2>&1; } > "$O/13-energie.txt" 2>&1

p '14/14 ioreg complet (pentru analiza de pe iMac)'
t 180 ioreg -l -w0 > "$O/14-ioreg-complet.txt" 2>&1

# ---- sumar
S=$O/00-SUMAR.txt
{ echo "GG-C2-11-SCAN · CORE2 · Golden pe P5Q · $(date) · durată $(( $(date +%s)-T0 )) s"
  echo "sistem: $(sw_vers -productVersion) ($BUILD) · kernel $(uname -r) · $(sysctl -n machdep.cpu.brand_string) · RAM $(( $(sysctl -n hw.memsize)/1073741824 )) GB · pornit de la $BTS"
  echo "boot-args: $(sysctl -n kern.bootargs)"
  echo "GPU: $(grep -E '^ +(Chipset Model|Metal|VRAM|Resolution|Main Display|Vendor|Device ID)' "$O/03-gpu-displays.txt" | sed 's/^ *//' | tr '\n' ';' | cut -c1-500)"
  echo "WindowServer: $(grep -m1 '^pid=' "$O/03-gpu-windowserver.txt") · fișiere: $(sed -n '/### WindowServer-fisiere-mapate/,/### cache-uri-Metal/p' "$O/03-gpu-windowserver.txt" | grep -c '/')"
  echo "IOAccelerator: $(grep -o -E '"Device Utilization %"=[0-9]+|"In use system memory"=[0-9]+|"IOClass" = "[^"]+"' "$O/03-gpu-windowserver.txt" | sort -u | tr '\n' ' ')"
  echo "markeri GG (pornirea curentă):"; grep -o -E 'GG_[A-Z0-9_]+ [A-Za-z_]+' "$O/04-jurnal-boot.txt" | sort | uniq -c | sort -rn | head -25
  echo "planificator: $(grep -m2 'GG_E_MTL_SCHEDULER' "$O/04-jurnal-boot.txt" | sed 's/^.*GG_E_MTL/GG_E_MTL/' | tr '\n' ';')"
  echo "defecte (fault) pe proces:"; grep -E '^[0-9-]+ [0-9:.]+ +F[a ]' "$O/04-jurnal-boot.txt" | awk '{print $4}' | sed 's/\[.*//' | sort | uniq -c | sort -rn | head -15
  echo "watchdog/jetsam: $(grep -c -i -E 'watchdog|jetsam' "$O/04-jurnal-watchdog-jetsam.txt") linii"
  echo "crash-uri din pornirea curentă: $(ls "$O/crash-pornirea-curenta" | wc -l | tr -d ' ')"; ls "$O/crash-pornirea-curenta" | sed -E 's/[-_][0-9]{4}-[0-9]{2}-[0-9]{2}.*//' | sort | uniq -c | sort -rn | head -15
  echo "servicii system cu ieșire nenulă: $(sed -n '/### system: ieșiri nenule/,/### system-tot/p' "$O/06-servicii.txt" | grep -c -v -E '^###|^PID|^$')"
  echo "servicii gui cu ieșire nenulă: $(sed -n '/: ieșiri nenule/,/ tot$/p' "$O/06-servicii.txt" | sed -n '/gui/,$p' | grep -c -v -E '^###|^PID|^$')"
  echo "USB: dispozitive IOUSB $(grep -c -E '^[ |]*\+-o ' "$O/02-usb.txt") · linii kernel USB/EHCI $(grep -c -i -E 'usb|ehci|xhci' "$O/02-jurnal-kernel.txt") (EHCI $(grep -c -i ehci "$O/02-jurnal-kernel.txt"), Host System Error $(grep -c -i -E 'host system error|USBSTS' "$O/02-jurnal-kernel.txt")) · controlere EHCI $(grep -c -E '^[ |]*\+-o .*AppleUSBEHCIPCI' "$O/02-usb.txt") XHCI $(grep -c -E '^[ |]*\+-o .*AppleUSBXHCI' "$O/02-usb.txt")"
  echo "rețea: $(ifconfig | awk '/^[a-z]/{i=$1} /inet /{print i, $2}' | grep -v '^lo0' | tr '\n' ' ')"
  echo "audio: $(grep -c -E '^ {8}[^ ].*:$' "$O/10-audio-bt.txt") dispozitive (aprox.)"
  echo "HAO: procese cu libhao $(sed -n '/### procese-cu-libhao/,/### procese-cu-ingress/p' "$O/12-hao.txt" | awk '$1 ~ /^[0-9]+$/ {n++; s+=$1} END{print n+0" procese, "s+0" mapări"}') · ingress $(shasum -a 256 /usr/lib/hao/libGGMetalABIIngress.dylib | cut -c1-16) · dss_shim $(shasum -a 256 /usr/lib/dss_shim.dylib | cut -c1-16)"
  echo "depășiri de timp: $( [[ -f $O/timeouts.txt ]] && tr '\n' ';' < "$O/timeouts.txt" || echo niciuna)"
} > "$S" 2>&1

chown -R "$U" "$O" 2>/dev/null
tar czf "$B/scan-golden-$TS.tgz" -C "$B" "scan-$TS" && cp -f "$B/scan-golden-$TS.tgz" "$B/scan-golden.tgz" && chown "$U" "$B/scan-golden-$TS.tgz" "$B/scan-golden.tgz"
rc=$?
rm -rf "${O:?}"
left=$(pgrep -f "GG-C2-11-SCAN" | grep -v -w $$ | tr '\n' ' ')
cat <<EOF
$(p "arhivă: $B/scan-golden.tgz ($(du -k "$B/scan-golden.tgz" 2>/dev/null | cut -f1) KB) · temporar șters · procese rămase: ${left:-0}")
EOF
[[ $rc == 0 ]] && echo 'GG_C2_11_SCAN=GATA' || echo 'GG_C2_11_SCAN=FAIL'

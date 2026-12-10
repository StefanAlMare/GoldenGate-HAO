#!/bin/bash
# GG-C2-19-PROBA · CORE2 · DOAR CITIRE în Golden (~2 min). Nu închide și nu schimbă nimic.
# 1. Open Core Configurator lăsat blocat: spindump pe el + MTLCompilerService/AGX/NVIDIA compilatoare, CPU, jurnal Metal 20 min.
# 3. Configurări > General > Elemente de conectare: extensia care iese (rapoarte .ips 90 min + jurnal 30 min).
# 2. Camera USB nevăzută: arborele USB (ioreg), system_profiler USB/Camera, cine revendică interfața video (UVC), jurnal USB/cameră.
set -u; export PATH=/usr/bin:/bin:/usr/sbin:/sbin
[[ $EUID == 0 ]] || { echo 'rulează cu sudo'; exit 1; }
U=${SUDO_USER:-$(stat -f %Su /dev/console)}; H=$(eval echo "~$U"); TS=$(date -u +%Y%m%dT%H%M%SZ); O=$H/GG-E0/proba-$TS; mkdir -p "$O"
t(){ local s=$1; shift; "$@" & local c=$! n=0; while kill -0 "$c" 2>/dev/null; do (( n >= s )) && { kill -9 "$c" 2>/dev/null; echo "TIMEOUT ${s}s: $*"; break; }; sleep 1; n=$((n+1)); done; wait "$c" 2>/dev/null; }
{ echo '### procese'; ps -axo pid,ppid,stat,%cpu,etime,rss,command | grep -i -E 'Configurator|MTLCompiler|GeForce|AIRPlugin|ReportCrash|spindump' | grep -v grep
  p=$(pgrep -f 'OpenCore Configurator|Configurator' | head -1); echo "pid OCC: ${p:-niciunul}"
  if [[ -n $p ]]; then lsof -p "$p" 2>/dev/null | grep -E 'txt|/usr/lib/hao' | awk '{print $NF}' | head -40; fi
} > "$O/1-occ-procese.txt" 2>&1
p=$(pgrep -f 'Configurator' | head -1)
[[ -n $p ]] && t 120 spindump "$p" 10 -file "$O/1-spindump-OCC.txt" >/dev/null 2>&1
m=$(pgrep -x MTLCompilerService | tr '\n' ' '); for q in $m; do t 60 spindump "$q" 5 -file "$O/1-spindump-MTL-$q.txt" >/dev/null 2>&1; done
t 120 log show --last 20m --style compact --predicate 'process == "MTLCompilerService" OR eventMessage CONTAINS[c] "Compilation" OR eventMessage CONTAINS[c] "Metal" OR process CONTAINS[c] "Configurator"' 2>/dev/null | tail -300 > "$O/1-jurnal-metal-20m.txt"
{ echo '### ioreg USB'; ioreg -p IOUSB -l -w0 2>/dev/null | grep -E '\+-o|"USB Product Name"|"USB Vendor Name"|"idVendor"|"idProduct"|"bDeviceClass"|"Device Speed"|"USB Address"|"locationID"'
  echo '### interfețe video'; ioreg -l -w0 -r -c IOUSBHostInterface 2>/dev/null | grep -E '\+-o|"bInterfaceClass"|"bInterfaceSubClass"|"IOClass"|CFBundleIdentifier' | head -80
  echo '### system_profiler'; t 60 system_profiler SPUSBHostDataType SPCameraDataType 2>/dev/null
  echo '### controlere'; ioreg -w0 -r -c IOUSBHostDevice -t 2>/dev/null | grep -E '\+-o' | head -40; ioreg -w0 -l 2>/dev/null | grep -E '\+-o (EHC|UHC|XHC|EUSB|USBE|UHC[0-9]|XHCI)' | head
  echo '### kexturi usb/cameră'; t 30 kmutil showloaded 2>/dev/null | grep -i -E 'usb|uvc|video|camera'
  echo '### procese cameră'; ps -axo pid,stat,%cpu,command | grep -i -E 'camera|uvc|vdc|avconference|appleh13|cmio' | grep -v grep
  echo '### jurnal USB/cameră de la pornire'; t 120 log show --last boot --style compact --predicate 'eventMessage CONTAINS[c] "UVC" OR eventMessage CONTAINS[c] "camera" OR sender CONTAINS[c] "IOUSBHost" OR sender CONTAINS[c] "AppleUSB" OR process CONTAINS[c] "uvc"' 2>/dev/null | tail -250
} > "$O/2-camera-usb.txt" 2>&1
mkdir -p "$O/3-crash"; find /Library/Logs/DiagnosticReports "$H/Library/Logs/DiagnosticReports" -maxdepth 1 -type f -mmin -90 -name '*.ips' -exec cp {} "$O/3-crash/" \; 2>/dev/null
t 120 log show --last 30m --style compact --predicate 'eventMessage CONTAINS[c] "exited" OR eventMessage CONTAINS[c] "extension" AND process == "System Settings" OR process CONTAINS[c] "Settings"' 2>/dev/null | grep -i -E 'exit|crash|extension|1374|LoginItems|BackgroundTask' | tail -200 > "$O/3-jurnal-setari-30m.txt"
cd "$H/GG-E0" && tar czf proba-golden.tgz "proba-$TS" && rm -rf "${O:?}"; chown "$U" "$H/GG-E0/proba-golden.tgz"
echo 'GG_C2_19_PROBA=GATA'

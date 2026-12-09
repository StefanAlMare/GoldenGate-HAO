#!/bin/bash
# GG-C2-13-DIAG · CORE2 · diagnostic țintit în Golden pe P5Q, DOAR CITIRE, ~3-6 min. Rulat cu sudo (prin GG-C2-13-DIAG-IMAC.sh).
# Wi-Fi (ce SimpleBCM s-a încărcat și ce spune kernelul), Terminal blocat, crash-urile Safari, Vremea lentă,
# ce procese au libhao_identity (garda arhivelor Metal), mesajul dyld „open() failed due to 2”, CPU acum.
# Ieșire unică: ~/GG-E0/diag-golden.tgz. Temporarul se șterge, niciun proces rămas.
set -u
export PATH=/usr/bin:/bin:/usr/sbin:/sbin:/usr/libexec
[[ $EUID == 0 ]] || { echo 'rulează cu sudo'; exit 1; }
U=${SUDO_USER:-$(id -un)}; H=$(eval echo "~$U")
[[ $(sw_vers -buildVersion) == 26B131 ]] || { echo 'OPRIT: nu e Golden 26B131'; echo 'GG_C2_13_DIAG=FAIL'; exit 1; }
TS=$(date -u +%Y%m%dT%H%M%SZ); B=$H/GG-E0; O=$B/diag-$TS; mkdir -p "$O" "$O/crash" || exit 1
p(){ echo "[$(date +%H:%M:%S)] $*"; }
t(){ local s=$1; shift; "$@" & local c=$! n=0
  while kill -0 "$c" 2>/dev/null; do
    if (( n >= s )); then kill -9 "$c" 2>/dev/null; echo "TIMEOUT ${s}s: $*" >> "$O/timeouts.txt"; break; fi
    sleep 1; n=$((n+1)); done
  wait "$c" 2>/dev/null; }
hdr(){ echo; echo "### $*"; }
BOOT=$(sysctl -n kern.boottime | sed -E 's/^[{] sec = ([0-9]+),.*/\1/')

p '1/7 Wi-Fi'
{ hdr kext; kmutil showloaded --list-only 2>/dev/null | grep -i -E 'SimpleBCM|80211|Skywalk|Brcm|AirPort'
  hdr boot-args; sysctl -n kern.bootargs
  hdr ifconfig-en1; ifconfig en1
  hdr SPAirPort; t 60 system_profiler SPAirPortDataType
  hdr ioreg-wifi; ioreg -l -w0 -r -c IOPCIDevice | grep -E '"(IOName|vendor-id|device-id|subsystem-id|IOPCIExpressLinkStatus)"|pci14e4|\+-o' | grep -B1 -A4 pci14e4
  hdr ioreg-80211; ioreg -w0 -l -r -c IO80211Controller 2>/dev/null | head -150
  hdr ioreg-simplebcm; ioreg -w0 -l | grep -i -E 'SimpleBCM|BCMLegacy|AirPort_Brcm' | head -60
} > "$O/1-wifi.txt" 2>&1
t 240 log show --last boot --style compact --predicate 'process == "kernel" AND (eventMessage CONTAINS[c] "bcm" OR eventMessage CONTAINS[c] "80211" OR eventMessage CONTAINS[c] "airport" OR eventMessage CONTAINS[c] "skywalk" OR eventMessage CONTAINS[c] "wlan" OR eventMessage CONTAINS[c] "sbcm")' > "$O/1-wifi-kernel.txt" 2>&1
t 120 log show --last 30m --style compact --predicate 'process == "airportd" OR process == "wifid" OR process == "WiFiAgent" OR subsystem == "com.apple.WiFiManager"' > "$O/1-wifi-daemoni-30m.txt" 2>&1

p '2/7 Terminal, Vremea, Safari, WindowServer (eșantioane 5 s dacă rulează)'
for n in Terminal Weather Safari WindowServer; do
  for pid in $(pgrep -x "$n"); do
    ps -o pid,stat,etime,time,%cpu,rss,comm -p "$pid" >> "$O/2-procese-tinta.txt"
    t 30 sample "$pid" 5 -mayDie -file "$O/2-sample-$n-$pid.txt" >/dev/null 2>&1
  done
done
t 120 log show --last 30m --style compact --predicate 'process == "Terminal" OR process == "Weather" OR process == "Safari" OR process == "com.apple.WebKit.WebContent" OR process == "com.apple.WebKit.GPU"' > "$O/2-jurnal-aplicatii-30m.txt" 2>&1
grep -c . "$O/2-jurnal-aplicatii-30m.txt" >/dev/null 2>&1 && tail -c 30000000 "$O/2-jurnal-aplicatii-30m.txt" > "$O/x" && mv "$O/x" "$O/2-jurnal-aplicatii-30m.txt"

p '3/7 crash-uri și blocaje de la pornire (sistem + utilizator)'
for d in /Library/Logs/DiagnosticReports "$H/Library/Logs/DiagnosticReports"; do
  [ -d "$d" ] || continue
  find "$d" -maxdepth 2 -type f \( -name '*.ips' -o -name '*.spin' -o -name '*.hang' -o -name '*.diag' \) -newermt "@$BOOT" 2>/dev/null | while IFS= read -r f; do
    b=$(basename "$f"); cp -p "$f" "$O/crash/$( [[ $d == $H* ]] && echo u || echo s )-$b"; done
done
ls -l "$O/crash" > "$O/3-crash-lista.txt" 2>&1

p '4/7 cine are libhao_identity și garda arhivelor'
{ hdr procese-cu-libhao_identity; lsof -n 2>/dev/null | awk '/libhao_identity/{print $1}' | sort | uniq -c
  hdr procese-cu-libhao; lsof -n 2>/dev/null | awk '/\/usr\/lib\/hao\//{print $1, $NF}' | sort -u | head -200
  hdr markeri-arhive-30m; t 120 log show --last 30m --style compact --predicate 'eventMessage CONTAINS "GG_E_R2_ARCHIVE" OR eventMessage CONTAINS "GG_KEPLER" OR eventMessage CONTAINS "sliceIDForDevice"' | tail -300
} > "$O/4-hao.txt" 2>&1

p '5/7 dyld „open() failed due to 2”'
{ hdr env-dyld; env | grep -i dyld
  hdr launchctl-getenv; for v in DYLD_INSERT_LIBRARIES DYLD_LIBRARY_PATH DYLD_FRAMEWORK_PATH DYLD_PRINT_LIBRARIES DYLD_SHARED_REGION; do echo "$v=$(launchctl getenv $v)"; done
  hdr probe-root; /usr/bin/true; echo "rc=$?"
  hdr probe-user; sudo -u "$U" /usr/bin/true; echo "rc=$?"
  hdr cryptex-montari; mount | grep -i -E 'cryptex|preboot'
  hdr cryptex-dyld; for d in /System/Cryptexes/OS /System/Volumes/Preboot/Cryptexes/OS /System/Cryptexes/OS/System/Library/dyld /System/Volumes/Preboot/Cryptexes/OS/System/Library/dyld /System/Library/dyld; do echo "== $d"; ls -la "$d" 2>&1 | head -20; done
  hdr dtruss-true; t 20 dtruss -f /usr/bin/true 2>&1 | grep -E 'open|stat' | head -40
} > "$O/5-dyld.txt" 2>&1

p '6/7 CPU și memorie acum'
{ hdr uptime; uptime
  hdr top-cpu; ps -Ao pid,etime,time,%cpu,rss,comm -r | head -30
  hdr vm_stat; vm_stat
  hdr memory_pressure; t 20 memory_pressure
  hdr mdutil; t 30 mdutil -as
} > "$O/6-cpu.txt" 2>&1

p '7/7 arhivare'
cd "$B" && tar czf diag-golden.tgz "diag-$TS" && cp -p diag-golden.tgz "diag-golden-$TS.tgz"; rm -rf "${O:?}"
chown "$U" "$B"/diag-golden*.tgz
p "gata: $B/diag-golden.tgz ($(du -k "$B/diag-golden.tgz" | cut -f1) KB)"
echo 'GG_C2_13_DIAG=GATA'

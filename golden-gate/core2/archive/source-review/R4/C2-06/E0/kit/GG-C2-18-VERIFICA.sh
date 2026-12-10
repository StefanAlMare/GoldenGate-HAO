#!/bin/bash
# GG-C2-18-VERIFICA · CORE2 · DOAR CITIRE în Golden după repornire (~1-2 min): efectul GG-C2-17 (dyld, FAT/exFAT, garda NTFS)
# și Wi-Fi: ce SimpleBCM e încărcat efectiv (UUID/sha vs MBP91 5544E0D3 / 1239cc0c), cine ține placa 14e4:43a0, topologia PEX8112.
# Nu montează EFI-ul (EFI e al lui USER); doar spune dacă DA l-ar monta prin driverul kernel.
set -u; export PATH=/usr/bin:/bin:/usr/sbin:/sbin
[[ $EUID == 0 ]] || { echo 'rulează cu sudo'; exit 1; }
U=${SUDO_USER:-$(stat -f %Su /dev/console)}; H=$(eval echo "~$U"); TS=$(date -u +%Y%m%dT%H%M%SZ); O=$H/GG-E0/verifica-$TS; mkdir -p "$O"
t(){ local s=$1; shift; "$@" & local c=$! n=0; while kill -0 "$c" 2>/dev/null; do (( n >= s )) && { kill -9 "$c" 2>/dev/null; echo "TIMEOUT ${s}s: $*"; break; }; sleep 1; n=$((n+1)); done; wait "$c" 2>/dev/null; }
r(){ echo "REZ  $*"; echo "REZ  $*" >> "$O/0-rezumat.txt"; }
{ echo '### boot'; sysctl -n kern.boottime; uptime
  echo '### dyld'; m=$( /usr/bin/true 2>&1 ); echo "true: [$m]"
  echo '### chei F-R1'; for f in /Library/Preferences/FeatureFlags/Domain/FSKit.plist /Library/Preferences/FeatureFlags/Domain/DiskArbitration.plist /Library/Preferences/SystemConfiguration/com.apple.DiskArbitration.diskarbitrationd.plist; do echo "== $f"; plutil -p "$f" 2>&1; done
  echo '### kexturi fs încărcate'; t 30 kmutil showloaded --list-only 2>/dev/null | grep -i -E 'msdos|exfat|fuse|ntfs'
  echo '### fskitd / DA'; ps -axo pid,stat,%cpu,command | grep -E 'fskitd|diskarbitrationd|gg-ntfsd' | grep -v grep
  echo '### EFI'; t 15 diskutil info disk0s1 | grep -E 'Device Node|Type \(Bundle\)|Mounted|Volume Name'
  echo '### montări'; mount
} > "$O/1-fs-dyld.txt" 2>&1
grep -q '^true: \[\]$' "$O/1-fs-dyld.txt" && r 'dyld: fără mesaj' || r "dyld: mesajul încă apare: $(grep '^true:' "$O/1-fs-dyld.txt")"
grep -q 'msdosUseFSKitModule' "$O/1-fs-dyld.txt" && r 'chei F-R1 prezente' || r 'chei F-R1 LIPSĂ'
grep -q 'gg-ntfsd' "$O/1-fs-dyld.txt" && r 'gg-ntfsd rulează' || r 'gg-ntfsd NU rulează'
{ echo '### kext Wi-Fi încărcate'; t 30 kmutil showloaded 2>/dev/null | grep -i -E 'bcm|wlan|airport|brcm|80211|lilu|simple'
  echo '### fișiere SimpleBCM încărcate (calea reală)'; t 30 kmutil showloaded --show loaded --variant-suffix release 2>/dev/null | grep -i simple
  echo '### ioreg ARPT / 14e4'; ioreg -l -w0 -r -c IOPCIDevice 2>/dev/null | grep -B2 -A40 -i '"vendor-id" = <e4140000>' | grep -E '\+-o|IOName|device-id|vendor-id|subsystem|pcidebug|IOPCIExpressLinkStatus|acpi-path|IOObjectClass|compatible' | head -60
  echo '### arborele de la puntea PEX8112'; ioreg -w0 -p IODeviceTree -t 2>/dev/null | grep -i -B3 -A8 -E 'pci10b5|8112|ARPT' | head -80
  echo '### cine deține placa'; ioreg -w0 -r -n ARPT -l 2>/dev/null | head -60; ioreg -w0 -l 2>/dev/null | grep -i -E 'AppleBCMWLAN|SimpleBCM|IO80211|AirPort' | grep -E '\+-o' | head -30
  echo '### ifconfig'; ifconfig -a | grep -A4 -E '^en[0-9]'
  echo '### jurnal Wi-Fi de la pornire'; t 90 log show --last boot --style compact --predicate 'sender CONTAINS[c] "bcm" OR sender CONTAINS[c] "SimpleBCM" OR eventMessage CONTAINS[c] "SimpleBCM" OR eventMessage CONTAINS[c] "ARPT" OR eventMessage CONTAINS[c] "OLYHAL"' 2>/dev/null | tail -150
} > "$O/2-wifi.txt" 2>&1
grep -q -i 'SimpleBCM' "$O/2-wifi.txt" && r "SimpleBCM: $(grep -i -m1 -E 'simple' "$O/2-wifi.txt" | tr -s ' ' | cut -c1-200)" || r 'SimpleBCM: NEÎNCĂRCAT'
grep -q -i '5544E0D3' "$O/2-wifi.txt" && r 'SimpleBCM = varianta MBP91 (UUID 5544E0D3)' || r 'SimpleBCM ≠ UUID MBP91 5544E0D3 (sau neîncărcat)'
cat "$O/0-rezumat.txt"
cd "$H/GG-E0" && tar czf verifica-golden.tgz "verifica-$TS" && rm -rf "${O:?}"; chown "$U" "$H/GG-E0/verifica-golden.tgz"
echo 'GG_C2_18_VERIFICA=GATA'

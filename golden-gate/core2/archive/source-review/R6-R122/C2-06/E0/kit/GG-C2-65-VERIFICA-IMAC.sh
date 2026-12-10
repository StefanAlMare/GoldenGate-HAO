#!/bin/bash
# GG-C2-65-VERIFICA-IMAC · CORE2 · ISS-040 · rulat pe iMac, P5Q în GOLDEN după GG-C2-63 (și GG-C2-56), fără sudo, ~1 min.
# Doar citire. GG-C2-64 a citit greșit ora pornirii (a luat usec), deci numărase toate rapoartele, nu pe cele de la pornire.
# Aici: ora pornirii corectă, căderile de la pornire + ultima, interfața Wi-Fi reală, selectori nerecunoscuți, hybridsearchd.
set -u; T=OWNER@HOST; K=$(cd "$(dirname "$0")" && pwd); R=$(cd "$K/.." && pwd)/rapoarte; st=$(date +%Y%m%d-%H%M%S); W=$R/verif65-$st; mkdir -p "$W"
CP=$(mktemp -u /tmp/gg-c2-ssh.XXXXXX); O=(-o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=10m -o ServerAliveInterval=30 -o UserKnownHostsFile=$HOME/.ssh/known_hosts_gg_golden_p5q)
fin(){ ssh "${O[@]}" -O exit $T >/dev/null 2>&1; rm -f "$CP"; }; trap fin EXIT
{
ssh "${O[@]}" $T 'bash -s' <<'G'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
to(){ perl -e 'alarm shift; exec @ARGV' "$@"; }
[[ $(sw_vers -buildVersion) == 26B131 ]] || { echo 'OPRIT: P5Q nu e în Golden.'; exit 1; }
bt=$(sysctl -n kern.boottime | sed -E 's/^[{] sec = ([0-9]+),.*/\1/'); echo "== pornit la $(date -r $bt '+%H:%M'), acum $(date '+%H:%M')"
F=/System/Library/PrivateFrameworks/CoreWiFi.framework/Versions/A
echo "== r3: $(shasum -a 256 /usr/lib/hao/libGGKeplerFramebuffer.dylib | cut -c1-16) (aștept f407c800c81a7081)"; echo "== fișiere: CoreWiFi $(shasum -a 256 $F/CoreWiFi | cut -c1-16) · CoreWiFiTahoe $(shasum -a 256 $F/CoreWiFiTahoe.dylib 2>/dev/null | cut -c1-16) · corespotlight_compat $(shasum -a 256 /usr/lib/corespotlight_compat.dylib 2>/dev/null | cut -c1-16)"
networksetup -listallhardwareports | awk '/Hardware Port/{p=$0} /Device/{print "   "p" → "$2}'; for i in en0 en1 en2; do a=$(ipconfig getifaddr $i 2>/dev/null) && echo "   $i: $a"; done
echo "== hybridsearchd: $(launchctl print-disabled gui/$(id -u) | grep -c 'hybridsearchd" => disabled') dezactivat, $(pgrep -x hybridsearchd >/dev/null && echo rulează || echo oprit)"
echo "== Wi-Fi: $(route -n get default 2>/dev/null | awk '/interface/{print $2}') $(ipconfig getifaddr en0 2>/dev/null) $(ipconfig getifaddr en1 2>/dev/null); airportd: $(pgrep -x airportd >/dev/null && echo rulează || echo OPRIT)"
r=$(mktemp); touch -t "$(date -r $bt +%Y%m%d%H%M.%S)" "$r"
echo "== căderi de la pornire:"; for p in symptomsd corespotlightd managedcorespotlightd hybridsearchd airportd sharingd; do
  l=$(find ~/Library/Logs/DiagnosticReports /Library/Logs/DiagnosticReports -maxdepth 1 -name "$p-*.ips" -newer "$r" 2>/dev/null); n=$(printf '%s' "$l" | grep -c .); u=$(ls -t /Library/Logs/DiagnosticReports/$p-*.ips ~/Library/Logs/DiagnosticReports/$p-*.ips 2>/dev/null | head -1); echo "   $p: $n de la pornire; ultimul: ${u##*/}"; done; rm -f "$r"
echo "== selectori nerecunoscuți de la pornire:"; m=$(( ($(date +%s)-bt)/60+1 ))
to 90 log show --last ${m}m --style compact --predicate 'eventMessage CONTAINS "unrecognized selector" OR eventMessage CONTAINS "CoreWiFi compat"' 2>/dev/null | sed -E 's/^[0-9-]+ [0-9:.]+ +[A-Za-z]+ +//; s/0x[0-9a-f]+/0x…/g' | sort | uniq -c | sort -rn | head -10 | cut -c1-220
G
} 2>&1 | grep -v '^dyld' | tee "$W/raport.txt"
echo "raport: $W/raport.txt"; echo GG_C2_65_IMAC=GATA

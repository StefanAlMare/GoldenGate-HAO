#!/bin/bash
# GG-C2-59-MOTIVE-IMAC · CORE2 · ISS-040 · rulat pe iMac, P5Q în GOLDEN, fără sudo, doar citire, ~2 min.
# GG-C2-58: symptomsd, corespotlightd și managedcorespotlightd (procese x86_64 native) cad pe „unrecognized selector” trimis din
# -[WiFiShim networkProfileAttributes] și -[SPCoreSpotlightTask _makeSIQueryWithQueryString:]; hybridsearchd și searchpartyd pe o
# aserțiune Swift. Rapoartele nu conțin mesajul: îl caut în jurnalul unificat (ultimele 8 h). Plus progresul agentului de precompilare.
set -u; T=OWNER@HOST; K=$(cd "$(dirname "$0")" && pwd); R=$(cd "$K/.." && pwd)/rapoarte; st=$(date +%Y%m%d-%H%M%S); W=$R/motive59-$st; mkdir -p "$W"
CP=$(mktemp -u /tmp/gg-c2-ssh.XXXXXX); O=(-o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=10m -o ServerAliveInterval=30 -o UserKnownHostsFile=$HOME/.ssh/known_hosts_gg_golden_p5q)
fin(){ ssh "${O[@]}" -O exit $T >/dev/null 2>&1; rm -f "$CP"; }; trap fin EXIT
{
ssh "${O[@]}" $T 'bash -s' <<'G'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
to(){ perl -e 'alarm shift; exec @ARGV' "$@"; }
echo "== selectori nerecunoscuți (8 h), unici:"
to 90 log show --last 8h --style compact --predicate 'eventMessage CONTAINS "unrecognized selector"' 2>/dev/null | sed -E 's/^[0-9-]+ [0-9:.]+ +[A-Za-z]+ +//; s/0x[0-9a-f]+/0x…/g' | sort | uniq -c | sort -rn | head -15 | cut -c1-260
echo "== erori fatale Swift / aserțiuni (8 h), unice:"
to 90 log show --last 8h --style compact --predicate '(process == "hybridsearchd" OR process == "searchpartyd" OR process == "findmylocateagent") AND (eventMessage CONTAINS "Fatal error" OR eventMessage CONTAINS "precondition" OR eventMessage CONTAINS "assert")' 2>/dev/null | sed -E 's/^[0-9-]+ [0-9:.]+ +[A-Za-z]+ +//; s/0x[0-9a-f]+/0x…/g' | sort | uniq -c | sort -rn | head -10 | cut -c1-260
echo "== memorie: $(sysctl -n hw.memsize | awk '{print $1/1073741824 " GB"}'); $(vm_stat | awk '/Pages free|Pages occupied by compressor|Swapouts/{gsub(/\./,"",$NF); printf "%s %d MB; ", $1" "$2" "$3, $NF*4096/1048576}')"; sysctl -n vm.swapusage
echo "== cele mai mari procese (MB): $(ps -axo rss=,comm= | sort -rn | head -6 | awk '{n=split($2,a,"/"); printf "%s %d; ", a[n], $1/1024}')"
echo "== agent precompilare:"; tail -5 ~/Library/Logs/GoldenGate/pcq.log 2>/dev/null; pgrep -fl "gg_pcq " | cut -c1-120
G
} 2>&1 | grep -v '^dyld' | tee "$W/raport.txt"
echo "raport: $W/raport.txt"; echo GG_C2_59_IMAC=GATA

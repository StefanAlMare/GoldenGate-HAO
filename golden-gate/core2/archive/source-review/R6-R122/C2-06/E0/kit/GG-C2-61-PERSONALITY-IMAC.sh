#!/bin/bash
# GG-C2-61-PERSONALITY-IMAC · CORE2 · ISS-040 · rulat pe iMac, P5Q în GOLDEN, fără sudo, ~20 s. Proba excepțiilor în procese x86_64 native:
# GG-C2-60: excepțiile merg în programele proprii; deci nu derularea e stricată, ci pointerul de personality din cache-ul dyld x86_64:
# libunwind apelează 0x0020019008070c10 (valoare nefixată, identică în symptomsd/corespotlightd/managedcorespotlightd ȘI pe MBP91).
# gg_cachescan (doar citire în propria memorie) verifică toate sloturile de personality ale imaginilor din cache (iMac: 408/408 corecte).
set -u; T=OWNER@HOST; K=$(cd "$(dirname "$0")" && pwd); R=$(cd "$K/.." && pwd)/rapoarte; st=$(date +%Y%m%d-%H%M%S); W=$R/personality61-$st; mkdir -p "$W"
CP=$(mktemp -u /tmp/gg-c2-ssh.XXXXXX); O=(-o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=10m -o ServerAliveInterval=30 -o UserKnownHostsFile=$HOME/.ssh/known_hosts_gg_golden_p5q)
fin(){ ssh "${O[@]}" -O exit $T >/dev/null 2>&1; rm -f "$CP"; }; trap fin EXIT
{
v=$(ssh "${O[@]}" $T 'sw_vers -buildVersion; mkdir -p GG-E0/c2-61') || { echo 'OPRIT: conexiunea'; exit 1; }; [[ $v == 26B131 ]] || { echo "OPRIT: nu e Golden ($v)"; exit 1; }
scp -q "${O[@]}" "$K/exceptii/gg_cachescan" "$T:GG-E0/c2-61/" || { echo 'OPRIT: copierea'; exit 1; }
ssh "${O[@]}" $T 'cd ~/GG-E0/c2-61 && perl -e "alarm 60; exec @ARGV" ./gg_cachescan 2>&1 | grep ^GG_SCAN | head -80 ; echo "-- rapoarte gg_exc noi: $(ls ~/Library/Logs/DiagnosticReports | grep -c gg_cachescan)"; rm -f ~/Library/Logs/DiagnosticReports/gg_cachescan* 2>/dev/null; cd ~ && rm -rf "$HOME/GG-E0/c2-61"; echo curățat'
} 2>&1 | grep -v '^dyld' | tee "$W/raport.txt"
echo "raport: $W/raport.txt"; echo GG_C2_61_IMAC=GATA

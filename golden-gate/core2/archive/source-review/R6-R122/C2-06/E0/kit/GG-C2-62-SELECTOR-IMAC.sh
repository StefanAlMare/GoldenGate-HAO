#!/bin/bash
# GG-C2-62-SELECTOR-IMAC · CORE2 · ISS-040 · rulat pe iMac, P5Q în GOLDEN, fără sudo, ~20 s. Proba excepțiilor în procese x86_64 native:
# GG-C2-61: toate cele 454 sloturi de personality din cache sunt corecte; 0x0020019008070c10 e personality-ul CIE-ului din libdispatch și e
# IDENTIC pe iMac Apple → nu e defect Golden: daemonii cad pe o excepție necapturată (unwinder-ul doar o face GPF în loc de abort).
# gg_selector (doar citire) apelează -[WiFiShim networkProfileAttributes] în @try → excepția exactă + imaginile din afara cache-ului.
set -u; T=OWNER@HOST; K=$(cd "$(dirname "$0")" && pwd); R=$(cd "$K/.." && pwd)/rapoarte; st=$(date +%Y%m%d-%H%M%S); W=$R/selector62-$st; mkdir -p "$W"
CP=$(mktemp -u /tmp/gg-c2-ssh.XXXXXX); O=(-o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=10m -o ServerAliveInterval=30 -o UserKnownHostsFile=$HOME/.ssh/known_hosts_gg_golden_p5q)
fin(){ ssh "${O[@]}" -O exit $T >/dev/null 2>&1; rm -f "$CP"; }; trap fin EXIT
{
v=$(ssh "${O[@]}" $T 'sw_vers -buildVersion; mkdir -p GG-E0/c2-62') || { echo 'OPRIT: conexiunea'; exit 1; }; [[ $v == 26B131 ]] || { echo "OPRIT: nu e Golden ($v)"; exit 1; }
scp -q "${O[@]}" "$K/exceptii/gg_selector" "$T:GG-E0/c2-62/" || { echo 'OPRIT: copierea'; exit 1; }
ssh "${O[@]}" $T 'cd ~/GG-E0/c2-62 && perl -e "alarm 60; exec @ARGV" ./gg_selector 2>&1 | grep ^GG_SEL | head -60 ; echo "-- rapoarte gg_exc noi: $(ls ~/Library/Logs/DiagnosticReports | grep -c gg_selector)"; rm -f ~/Library/Logs/DiagnosticReports/gg_selector* 2>/dev/null; cd ~ && rm -rf "$HOME/GG-E0/c2-62"; echo curățat'
} 2>&1 | grep -v '^dyld' | tee "$W/raport.txt"
echo "raport: $W/raport.txt"; echo GG_C2_62_IMAC=GATA

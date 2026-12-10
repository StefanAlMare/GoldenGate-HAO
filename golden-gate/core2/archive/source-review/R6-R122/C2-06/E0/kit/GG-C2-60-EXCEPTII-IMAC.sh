#!/bin/bash
# GG-C2-60-EXCEPTII-IMAC · CORE2 · ISS-040 · rulat pe iMac, P5Q în GOLDEN, fără sudo, ~20 s. Proba excepțiilor în procese x86_64 native:
# symptomsd, corespotlightd și managedcorespotlightd (~220 căderi) cad ÎN derularea stivei (_Unwind_RaiseException, adresa 0), nu cu abort.
# gg_exc (iMac: 6/6 corect) aruncă și prinde excepții C++/ObjC/selector nerecunoscut. Dacă pe Golden cad, derularea e stricată sistemic.
# Copiază gg_exc în ~/GG-E0/c2-60, îl rulează, îl șterge. Nu schimbă nimic altceva.
set -u; T=OWNER@HOST; K=$(cd "$(dirname "$0")" && pwd); R=$(cd "$K/.." && pwd)/rapoarte; st=$(date +%Y%m%d-%H%M%S); W=$R/exceptii60-$st; mkdir -p "$W"
CP=$(mktemp -u /tmp/gg-c2-ssh.XXXXXX); O=(-o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=10m -o ServerAliveInterval=30 -o UserKnownHostsFile=$HOME/.ssh/known_hosts_gg_golden_p5q)
fin(){ ssh "${O[@]}" -O exit $T >/dev/null 2>&1; rm -f "$CP"; }; trap fin EXIT
{
v=$(ssh "${O[@]}" $T 'sw_vers -buildVersion; mkdir -p GG-E0/c2-60') || { echo 'OPRIT: conexiunea'; exit 1; }; [[ $v == 26B131 ]] || { echo "OPRIT: nu e Golden ($v)"; exit 1; }
scp -q "${O[@]}" "$K/exceptii/gg_exc" "$T:GG-E0/c2-60/" || { echo 'OPRIT: copierea'; exit 1; }
ssh "${O[@]}" $T 'cd ~/GG-E0/c2-60 && perl -e "alarm 60; exec @ARGV" ./gg_exc 2>&1 | grep -E "^GG_EXC|cadre|unrecognized" ; echo "-- rapoarte gg_exc noi: $(ls ~/Library/Logs/DiagnosticReports | grep -c gg_exc)"; rm -f ~/Library/Logs/DiagnosticReports/gg_exc*; cd ~ && rm -rf "$HOME/GG-E0/c2-60"; echo curățat'
} 2>&1 | grep -v '^dyld' | tee "$W/raport.txt"
echo "raport: $W/raport.txt"; echo GG_C2_60_IMAC=GATA

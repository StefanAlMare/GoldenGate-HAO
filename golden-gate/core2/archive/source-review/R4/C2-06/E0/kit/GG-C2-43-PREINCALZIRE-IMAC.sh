#!/bin/bash
# GG-C2-43-PREINCALZIRE-IMAC · CORE2 · rulat pe iMac. Copiază GG-C2-43 + gg_gpuwarm în Golden și le rulează cu sudo
# și aduce raportul în GG-CORE2/C2-06/E0/rapoarte/. În Golden trebuie să fie activă „Autentificare la distanță” (Remote Login).
# Parola contului din Golden o singură dată (conexiune partajată), parola sudo o dată. Argument opțional: cont@adresă.
set -u
T=${1:-USER@192.0.2.242}
K=$(cd "$(dirname "$0")" && pwd); R=$(cd "$K/.." && pwd)/rapoarte; mkdir -p "$R"
CP=$(mktemp -u /tmp/gg-c2-ssh.XXXXXX)
# Golden are altă cheie de gazdă decât Tahoe pe aceeași adresă: o țin separat, ca să nu se amestece cu known_hosts.
KH=$HOME/.ssh/known_hosts_gg_golden_p5q
O=(-o ConnectTimeout=90 -o ConnectionAttempts=3 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=30m -o ServerAliveInterval=30 -o UserKnownHostsFile="$KH" -o StrictHostKeyChecking=accept-new)
fin(){ ssh "${O[@]}" -O exit "$T" >/dev/null 2>&1; rm -f "$CP"; }
trap fin EXIT
echo "[$(date +%T)] conectare la $T (parola contului din Golden)"
v=$(ssh "${O[@]}" "$T" 'sw_vers -buildVersion && mkdir -p GG-E0') || { echo '--- motivul (ssh -v, ultimele linii) ---'; ssh -v -o ConnectTimeout=90 -o UserKnownHostsFile="$KH" -o StrictHostKeyChecking=accept-new "$T" true 2>&1 | grep -v -i -E 'password|identity file' | tail -25; echo "OPRIT: nu mă pot conecta la $T. În Golden: Configurări sistem → General → Partajare → Autentificare la distanță, apoi reîncearcă."; echo 'GG_C2_43_IMAC=FAIL'; exit 1; }
[[ $v == 26B131 ]] || { echo "OPRIT: la $T rulează build $v, nu Golden 26B131 (P5Q e pornit în alt sistem?)."; echo 'GG_C2_43_IMAC=FAIL'; exit 1; }
scp -q "${O[@]}" "$K/GG-C2-43-PREINCALZIRE.sh" "$K/gpuwarm/gg_gpuwarm" "$T:GG-E0/" || { echo 'OPRIT: copierea probei.'; echo 'GG_C2_43_IMAC=FAIL'; exit 1; }
echo "[$(date +%T)] proba rulează în Golden (pre-încălzire shadere Safari, 10-25 minute)"
ssh "${O[@]}" -t "$T" 'sudo bash ~/GG-E0/GG-C2-43-PREINCALZIRE.sh'
scp -q "${O[@]}" "$T:GG-E0/preincalzire.txt" "$R/preincalzire-$(date +%H%M%S).txt"
echo 'GG_C2_43_IMAC=GATA'

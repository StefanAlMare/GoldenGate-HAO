#!/bin/bash
# GG-C2-22-SIP4-IMAC · CORE2 · rulat pe iMac, cu P5Q pornit în TAHOE. Copiază GG-C2-22-SIP4.sh în Tahoe și îl rulează cu sudo.
# Parola contului din Tahoe o dată, parola sudo o dată. Argumente: [--revert] [cont@adresă].
set -u
MODE=""; T=USER@192.0.2.242
for a in "$@"; do case $a in --revert) MODE=--revert;; *@*) T=$a;; esac; done
K=$(cd "$(dirname "$0")" && pwd); R=$(cd "$K/.." && pwd)/rapoarte; mkdir -p "$R"
CP=$(mktemp -u /tmp/gg-c2-ssh.XXXXXX)
O=(-o ConnectTimeout=90 -o ConnectionAttempts=3 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=30m -o ServerAliveInterval=30)
fin(){ ssh "${O[@]}" -O exit "$T" >/dev/null 2>&1; rm -f "$CP"; }
trap fin EXIT
echo "[$(date +%T)] conectare la $T (parola contului din Tahoe)"
v=$(ssh "${O[@]}" "$T" 'sw_vers -buildVersion && mkdir -p GG-E0') || { echo 'OPRIT: nu mă pot conecta (Tahoe pornit? Remote Login activ?).'; echo 'GG_C2_22_SIP4_IMAC=FAIL'; exit 1; }
[[ $v == 26B131 ]] && { echo 'OPRIT: P5Q e pornit în Golden; repornește în Tahoe (P5Q din meniul OpenCore).'; echo 'GG_C2_22_SIP4_IMAC=FAIL'; exit 1; }
echo "[$(date +%T)] Tahoe build $v"
scp -q -r "${O[@]}" "$K/GG-C2-22-SIP4.sh" "$T:GG-E0/" || { echo 'OPRIT: copierea.'; echo 'GG_C2_22_SIP4_IMAC=FAIL'; exit 1; }
echo "[$(date +%T)] rulează în Tahoe (urmează parola sudo; ~1-2 minute)"
st=$(date +%Y%m%d-%H%M%S)
ssh "${O[@]}" -t "$T" "sudo /bin/bash ~/GG-E0/GG-C2-22-SIP4.sh $MODE" 2>&1 | tee "$R/sip4-$st.txt"
grep -q 'GG_C2_22_SIP4=\(PASS\|REVERT\)' "$R/sip4-$st.txt" && { echo "raport: $R/sip4-$st.txt"; echo 'GG_C2_22_SIP4_IMAC=GATA'; } || { echo "raport: $R/sip4-$st.txt"; echo 'GG_C2_22_SIP4_IMAC=FAIL'; }

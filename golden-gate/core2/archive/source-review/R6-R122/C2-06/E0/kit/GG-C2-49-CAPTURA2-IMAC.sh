#!/bin/bash
# GG-C2-49-CAPTURA2-IMAC · CORE2 · rulat pe iMac, cu P5Q pornit în TAHOE. Trimite în Tahoe (~/GG-E0/c2-49) biblioteca PIPELINE-CAPTURA r2
# și originalul E0, apoi rulează GG-C2-49-CAPTURA2.sh cu sudo. Argument opțional: --revert. Parola Tahoe o dată, parola sudo o dată.
set -u
MODE=""; T=OWNER@HOST; for a in "$@"; do case $a in --revert) MODE=--revert;; *@*) T=$a;; esac; done
K=$(cd "$(dirname "$0")" && pwd); R=$(cd "$K/.." && pwd)/rapoarte; mkdir -p "$R"
CP=$(mktemp -u /tmp/gg-c2-ssh.XXXXXX)
O=(-o ConnectTimeout=90 -o ConnectionAttempts=3 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=60m -o ServerAliveInterval=30)
fin(){ ssh "${O[@]}" -O exit "$T" >/dev/null 2>&1; rm -f "$CP"; }; trap fin EXIT
echo "[$(date +%T)] conectare la $T (parola contului din Tahoe)"
v=$(ssh "${O[@]}" "$T" 'sw_vers -buildVersion && mkdir -p GG-E0/c2-49') || { echo 'OPRIT: nu mă pot conecta (Tahoe pornit? Remote Login?).'; echo 'GG_C2_49_IMAC=FAIL'; exit 1; }
[[ $v == 26B131 ]] && { echo 'OPRIT: P5Q e pornit în Golden; repornește în Tahoe.'; echo 'GG_C2_49_IMAC=FAIL'; exit 1; }
echo "[$(date +%T)] Tahoe build $v"
scp -q "${O[@]}" "$K/GG-C2-49-CAPTURA2.sh" "$K/pipeline-captura/libGGKeplerFramebuffer-cap2.dylib" "$K/pipeline-captura/libGGKeplerFramebuffer-E0.dylib" "$T:GG-E0/c2-49/" || { echo 'OPRIT: copierea.'; echo 'GG_C2_49_IMAC=FAIL'; exit 1; }
echo "[$(date +%T)] rulează în Tahoe (parola sudo; ~1 minut)"
st=$(date +%Y%m%d-%H%M%S)
ssh "${O[@]}" -t "$T" "sudo /bin/bash ~/GG-E0/c2-49/GG-C2-49-CAPTURA2.sh $MODE" 2>&1 | tee "$R/captura2-$st.txt"
echo "raport: $R/captura2-$st.txt"; echo 'GG_C2_49_IMAC=GATA'

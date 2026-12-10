#!/bin/bash
# GG-C2-63-COMPAT-IMAC · CORE2 · rulat pe iMac, cu P5Q pornit în TAHOE. Trimite în Tahoe (~/GG-E0/c2-63) straturile CoreWiFi și CoreSpotlight (PATCH-025/026)
# și gg_macho, apoi rulează GG-C2-63-COMPAT.sh cu sudo. Argument opțional: --revert. Parola Tahoe o dată, parola sudo o dată.
set -u
MODE=""; T=OWNER@HOST; for a in "$@"; do case $a in --revert) MODE=--revert;; *@*) T=$a;; esac; done
K=$(cd "$(dirname "$0")" && pwd); R=$(cd "$K/.." && pwd)/rapoarte; mkdir -p "$R"
CP=$(mktemp -u /tmp/gg-c2-ssh.XXXXXX)
O=(-o ConnectTimeout=90 -o ConnectionAttempts=3 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=60m -o ServerAliveInterval=30)
fin(){ ssh "${O[@]}" -O exit "$T" >/dev/null 2>&1; rm -f "$CP"; }; trap fin EXIT
echo "[$(date +%T)] conectare la $T (parola contului din Tahoe)"
v=$(ssh "${O[@]}" "$T" 'sw_vers -buildVersion && mkdir -p GG-E0/c2-63') || { echo 'OPRIT: nu mă pot conecta (Tahoe pornit? Remote Login?).'; echo 'GG_C2_63_IMAC=FAIL'; exit 1; }
[[ $v == 26B131 ]] && { echo 'OPRIT: P5Q e pornit în Golden; repornește în Tahoe.'; echo 'GG_C2_63_IMAC=FAIL'; exit 1; }
echo "[$(date +%T)] Tahoe build $v"
scp -q "${O[@]}" "$K/GG-C2-63-COMPAT.sh" "$K/compat63/gg_macho" "$K/compat63/corewifi_compat.dylib" "$K/compat63/corespotlight_compat.dylib" "$T:GG-E0/c2-63/" || { echo 'OPRIT: copierea.'; echo 'GG_C2_63_IMAC=FAIL'; exit 1; }
echo "[$(date +%T)] rulează în Tahoe (parola sudo; ~1 minut)"
st=$(date +%Y%m%d-%H%M%S)
ssh "${O[@]}" -t "$T" "sudo /bin/bash ~/GG-E0/c2-63/GG-C2-63-COMPAT.sh $MODE" 2>&1 | tee "$R/compat63-$st.txt"
echo "raport: $R/compat63-$st.txt"; echo 'GG_C2_63_IMAC=GATA'

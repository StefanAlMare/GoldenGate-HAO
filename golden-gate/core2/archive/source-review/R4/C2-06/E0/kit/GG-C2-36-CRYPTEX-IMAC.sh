#!/bin/bash
# GG-C2-36-CRYPTEX-IMAC · CORE2 · rulat pe iMac, cu P5Q pornit în TAHOE. Trimite în Tahoe (~/GG-E0/c2-36) Cryptex-ul R6E (14,8 GB, o singură dată)
# și cele două identități, apoi rulează GG-C2-36-CRYPTEX.sh cu sudo. Argument opțional: --revert. Parola Tahoe o dată, parola sudo o dată.
set -u
MODE=""; T=USER@192.0.2.242; for a in "$@"; do case $a in --revert) MODE=--revert;; *@*) T=$a;; esac; done
K=$(cd "$(dirname "$0")" && pwd); R=$(cd "$K/.." && pwd)/rapoarte; mkdir -p "$R"
CP=$(mktemp -u /tmp/gg-c2-ssh.XXXXXX)
O=(-o ConnectTimeout=90 -o ConnectionAttempts=3 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=60m -o ServerAliveInterval=30)
fin(){ ssh "${O[@]}" -O exit "$T" >/dev/null 2>&1; rm -f "$CP"; }; trap fin EXIT
echo "[$(date +%T)] conectare la $T (parola contului din Tahoe)"
v=$(ssh "${O[@]}" "$T" 'sw_vers -buildVersion && mkdir -p GG-E0/c2-36') || { echo 'OPRIT: nu mă pot conecta (Tahoe pornit? Remote Login?).'; echo 'GG_C2_36_IMAC=FAIL'; exit 1; }
[[ $v == 26B131 ]] && { echo 'OPRIT: P5Q e pornit în Golden; repornește în Tahoe.'; echo 'GG_C2_36_IMAC=FAIL'; exit 1; }
echo "[$(date +%T)] Tahoe build $v"
scp -q "${O[@]}" "$K/GG-C2-36-CRYPTEX.sh" "$K/cryptex-r6e/libhao_identity-r5e.dylib" "$K/cryptex-r6e/libhao_identity-E0.dylib" "$T:GG-E0/c2-36/" || { echo 'OPRIT: copierea.'; echo 'GG_C2_36_IMAC=FAIL'; exit 1; }
if [[ -z $MODE ]]; then
  S=$(stat -L -f %z "$K/cryptex-r6e/os-r6e.dmg"); RS=$(ssh "${O[@]}" "$T" 'stat -f %z GG-E0/c2-36/os-r6e.dmg 2>/dev/null')
  if [[ $RS != "$S" ]]; then echo "[$(date +%T)] trimit Cryptex-ul R6E (14,8 GB; prin rețea durează 3-25 min)"
    scp "${O[@]}" "$K/cryptex-r6e/os-r6e.dmg" "$T:GG-E0/c2-36/os-r6e.dmg.part" && ssh "${O[@]}" "$T" 'mv GG-E0/c2-36/os-r6e.dmg.part GG-E0/c2-36/os-r6e.dmg' || { echo 'OPRIT: transferul Cryptex.'; echo 'GG_C2_36_IMAC=FAIL'; exit 1; }
  else echo "[$(date +%T)] Cryptex-ul R6E e deja în Tahoe"; fi
fi
echo "[$(date +%T)] rulează în Tahoe (parola sudo; ~10-15 minute)"
st=$(date +%Y%m%d-%H%M%S)
ssh "${O[@]}" -t "$T" "sudo /bin/bash ~/GG-E0/c2-36/GG-C2-36-CRYPTEX.sh $MODE" 2>&1 | tee "$R/cryptex-$st.txt"
echo "raport: $R/cryptex-$st.txt"; echo 'GG_C2_36_IMAC=GATA'

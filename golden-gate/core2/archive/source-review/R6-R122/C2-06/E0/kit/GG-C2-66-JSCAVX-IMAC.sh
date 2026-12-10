#!/bin/bash
# GG-C2-66-JSCAVX-IMAC · CORE2 · rulat pe iMac, cu P5Q pornit în TAHOE. Trimite în Tahoe (~/GG-E0/c2-66) gg_jscavx (PATCH-028, JIT JSC fără AVX)
# și rulează GG-C2-66-JSCAVX.sh cu sudo. Argument opțional: --revert. Parola Tahoe o dată, parola sudo o dată.
set -u
MODE=""; T=OWNER@HOST; for a in "$@"; do case $a in --revert) MODE=--revert;; *@*) T=$a;; esac; done
K=$(cd "$(dirname "$0")" && pwd); R=$(cd "$K/.." && pwd)/rapoarte; mkdir -p "$R"
CP=$(mktemp -u /tmp/gg-c2-ssh.XXXXXX)
O=(-o ConnectTimeout=90 -o ConnectionAttempts=3 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=60m -o ServerAliveInterval=30)
fin(){ ssh "${O[@]}" -O exit "$T" >/dev/null 2>&1; rm -f "$CP"; }; trap fin EXIT
echo "[$(date +%T)] conectare la $T (parola contului din Tahoe)"
v=$(ssh "${O[@]}" "$T" 'sw_vers -buildVersion && mkdir -p GG-E0/c2-66') || { echo 'OPRIT: nu mă pot conecta (Tahoe pornit? Remote Login?).'; echo 'GG_C2_66_IMAC=FAIL'; exit 1; }
[[ $v == 26B131 ]] && { echo 'OPRIT: P5Q e pornit în Golden; repornește în Tahoe.'; echo 'GG_C2_66_IMAC=FAIL'; exit 1; }
echo "[$(date +%T)] Tahoe build $v"
scp -q "${O[@]}" "$K/GG-C2-66-JSCAVX.sh" "$K/jscavx/gg_jscavx" "$T:GG-E0/c2-66/" || { echo 'OPRIT: copierea.'; echo 'GG_C2_66_IMAC=FAIL'; exit 1; }
if [[ -z $MODE ]]; then F=$(cd "$K/../../../R6F/ultima" 2>/dev/null && pwd)/os.dmg; [[ -f $F && -f ${F}.sha256 ]] || { echo 'OPRIT: rulează întâi GG-C2-R6F-Construire (nu găsesc R6F).'; echo 'GG_C2_66_IMAC=FAIL'; exit 1; }
  scp -q "${O[@]}" "${F}.sha256" "$T:GG-E0/c2-66/os-r6f.dmg.sha256" || { echo 'OPRIT: copierea.'; echo 'GG_C2_66_IMAC=FAIL'; exit 1; }
  S=$(stat -L -f %z "$F"); RS=$(ssh "${O[@]}" "$T" 'stat -f %z GG-E0/c2-66/os-r6f.dmg 2>/dev/null')
  if [[ $RS != "$S" ]]; then echo "[$(date +%T)] trimit Cryptex-ul R6F (14,8 GB; 3-25 min)"
    scp "${O[@]}" "$F" "$T:GG-E0/c2-66/os-r6f.dmg.part" && ssh "${O[@]}" "$T" 'mv GG-E0/c2-66/os-r6f.dmg.part GG-E0/c2-66/os-r6f.dmg' || { echo 'OPRIT: transferul.'; echo 'GG_C2_66_IMAC=FAIL'; exit 1; }
  else echo "[$(date +%T)] R6F e deja în Tahoe"; fi
fi
echo "[$(date +%T)] rulează în Tahoe (parola sudo; ~10 minute)"
st=$(date +%Y%m%d-%H%M%S)
ssh "${O[@]}" -t "$T" "sudo /bin/bash ~/GG-E0/c2-66/GG-C2-66-JSCAVX.sh $MODE" 2>&1 | tee "$R/jscavx66-$st.txt"
echo "raport: $R/jscavx66-$st.txt"; echo 'GG_C2_66_IMAC=GATA'

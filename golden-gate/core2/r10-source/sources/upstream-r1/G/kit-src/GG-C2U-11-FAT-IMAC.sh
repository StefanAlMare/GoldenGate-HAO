#!/bin/bash
# GG-C2U-11-FAT-IMAC R1 · CORE2 · GG-C2-ISS-089 · rulat pe iMac din kitul UPSTREAM-R1/G/fat-<ora>, cu P5Q pornit în Golden sau în Tahoe (Remote Login).
# FAT/MS-DOS și exFAT pe Golden C2N-B (rețeta upstream HAO golden-gate-fat-kext-mount, 3 fișiere pe Data Golden; efect la următoarea pornire în Golden).
# Subcomenzi:  instalare · verificare (doar citire) · revenire
set -u -o pipefail
T=gg-user@192.0.2.10; SUB=${1:-}
K=$(cd "$(dirname "$0")" && pwd); E=$(cd "$K/.." && pwd); RAP=$E/rapoarte; mkdir -p "$RAP"
RK=GG-C2U-11/kit; st=$(date +%Y%m%d-%H%M%S)
CP=$(mktemp -u /tmp/gg-c2u11-ssh.XXXXXX)
O=(-o ConnectTimeout=90 -o ConnectionAttempts=3 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=30m -o ServerAliveInterval=30)
fin(){ ssh "${O[@]}" -O exit "$T" >/dev/null 2>&1; rm -f "$CP"; }; trap fin EXIT
fail(){ echo "[$(date +%T)] OPRIT: $*"; echo "GG_C2U_11_IMAC=FAIL"; exit 1; }
case $SUB in instalare|verificare|revenire) ;; *) sed -n 2,4p "$0"; exit 1;; esac
M=--$SUB; [[ $SUB == revenire ]] && M=--revert
v=$(ssh "${O[@]}" "$T" 'sw_vers -buildVersion') || fail 'nu mă pot conecta la P5Q (pornit? Remote Login?).'
[[ $v == 26B131 ]] && echo "[$(date +%T)] P5Q: Golden $v (scriere pe Data viu)" || echo "[$(date +%T)] P5Q: Tahoe $v (Data Golden montat privat)"
(cd "$K" && shasum -a 256 -c KIT.sha256 >/dev/null) || fail 'kitul de pe iMac nu corespunde cu KIT.sha256.'
FL=(); while read -r _ f; do [[ $f =~ ^[A-Za-z0-9._-]+$ && -f $K/$f ]] || fail "intrare nepermisă în KIT.sha256: $f"; FL+=("$K/$f"); done < "$K/KIT.sha256"
ssh "${O[@]}" "$T" "mkdir -p $RK" && scp -q "${O[@]}" "${FL[@]}" "$K/KIT.sha256" "$T:$RK/" || fail 'copierea kitului pe P5Q.'
ssh "${O[@]}" "$T" "cd $RK && chmod 755 GG-C2U-11-FAT-P5Q.sh && shasum -a 256 -c KIT.sha256 >/dev/null" || fail 'pe P5Q fișierele kitului nu corespund cu KIT.sha256.'
echo "[$(date +%T)] kit pe P5Q: ${#FL[@]} fișiere verificate ✓"
ssh "${O[@]}" -t "$T" "sudo /bin/bash \$HOME/$RK/GG-C2U-11-FAT-P5Q.sh $M" 2>&1 | tee "$RAP/p5q-u11-$SUB-$st.txt"
MN=$(echo "${M#--}" | tr a-z A-Z)
grep -q "GG_C2U_11_$MN=PASS" "$RAP/p5q-u11-$SUB-$st.txt" || fail "P5Q nu a raportat GG_C2U_11_$MN=PASS (raport: $RAP/p5q-u11-$SUB-$st.txt)."
echo "raport: $RAP/p5q-u11-$SUB-$st.txt"
case $SUB in instalare) echo 'GG_C2U_11_IMAC=PASS: FAT și exFAT merg de la următoarea pornire în Golden';; revenire) echo 'GG_C2U_11_IMAC=PASS: rețeta scoasă (efect la următoarea pornire în Golden)';; *) echo 'GG_C2U_11_IMAC=PASS';; esac

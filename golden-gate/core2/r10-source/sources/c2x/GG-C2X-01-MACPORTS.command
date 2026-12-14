#!/bin/bash
# GG-C2X-01-MACPORTS R1 · CORE2 · rulat pe iMac; lucrează pe P5Q pornit în Golden (C2N-B), cu drive-ul „macOS” atașat la P5Q.
# Trimite kit/GG-C2X-01-MACPORTS-P5Q.sh în Golden (~/GG-C2X, verificat SHA-256 pe P5Q), îl pornește cu sudo în fundal (nohup, ca kiturile
# C2N/C2U: o pică a legăturii nu oprește copierea) și urmărește jurnalul până la GG_C2X_01=PASS/FAIL/REVERT. Raportul rămâne în C2X/rapoarte.
# Parola contului din Golden o dată (conexiune partajată), parola sudo o dată. În Golden trebuie „Autentificare la distanță” (Remote Login).
# Folosire:  bash GG-C2X-01-MACPORTS.command aplica | revert | urmareste
set -u -o pipefail
T=${GG_P5Q:-gg-user@192.0.2.10}; SUB=${1:-}
C=$(cd "$(dirname "$0")" && pwd); K=$C/kit; RAP=$C/rapoarte; mkdir -p "$RAP"
S=GG-C2X-01-MACPORTS-P5Q.sh; RK=GG-C2X; LOGR="\$HOME/$RK/jurnale/01.txt"
CP=$(mktemp -u /tmp/gg-c2x-ssh.XXXXXX)
O=(-o ConnectTimeout=90 -o ConnectionAttempts=3 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=60m -o ServerAliveInterval=30
   -o UserKnownHostsFile="$HOME/.ssh/known_hosts_gg_c2nb_p5q" -o StrictHostKeyChecking=accept-new)
fin(){ ssh "${O[@]}" -O exit "$T" >/dev/null 2>&1; rm -f "$CP"; }; trap fin EXIT
st=$(date +%Y%m%d-%H%M%S); OUT=$RAP/c2x-01-${SUB:-x}-$st.txt
fail(){ echo "[$(date +%T)] OPRIT: $*"; echo 'GG_C2X_01_IMAC=FAIL'; exit 1; }
[[ $SUB =~ ^(aplica|revert|urmareste)$ ]] || { sed -n 2,6p "$0"; exit 1; }
echo "[$(date +%T)] conectare la P5Q $T (parola contului din Golden)"
v=$(ssh "${O[@]}" "$T" 'sw_vers -buildVersion') || fail 'nu mă pot conecta la P5Q (Golden pornit? Remote Login activ?).'
[[ $v == 26B131 ]] || fail "P5Q rulează build $v, nu Golden 26B131: pornește-l în Golden."
follow(){ ssh "${O[@]}" "$T" "f=$LOGR; n=0; z=0; while :; do if [ -f \"\$f\" ]; then m=\$(wc -l < \"\$f\" | tr -d ' '); if [ \"\$m\" -gt \"\$n\" ]; then sed -n \"\$((n+1)),\${m}p\" \"\$f\" | grep -v '^dyld\\['; n=\$m; fi; grep -Eq 'GG_C2X_01=(PASS|FAIL|REVERT)' \"\$f\" && break; fi; if [ -d /private/var/db/gg-c2x/blocare ]; then z=0; else z=\$((z+1)); fi; if [ \$z -ge 6 ]; then echo 'OPRIT: procesul de pe P5Q nu mai rulează și jurnalul nu are rezultat.'; break; fi; sleep 5; done" 2>&1 | tee -a "$OUT"; }
verdict(){ grep -q 'GG_C2X_01=PASS' "$OUT" && { echo 'GG_C2X_01_IMAC=PASS'; exit 0; }
  grep -q 'GG_C2X_01=REVERT' "$OUT" && { echo 'GG_C2X_01_IMAC=REVERT'; exit 0; }; fail "vezi raportul $OUT"; }
if [[ $SUB == urmareste ]]; then follow; echo "raport: $OUT"; verdict; fi
h=$(shasum -a 256 "$K/$S" | cut -d' ' -f1)
ssh "${O[@]}" "$T" "mkdir -p $RK/jurnale" && scp -q "${O[@]}" "$K/$S" "$T:$RK/$S" || fail 'copierea scriptului în Golden.'
[[ $(ssh "${O[@]}" "$T" "shasum -a 256 $RK/$S" | cut -d' ' -f1) == "$h" ]] || fail 'pe P5Q scriptul nu are același SHA-256.'
echo "[$(date +%T)] script în Golden, SHA-256 ${h:0:8} verificat ✓"
MODE=--$SUB
RCMD="H=\$HOME; rm -f \$H/$RK/jurnale/01.txt; sudo -v && sudo /bin/bash -c \"nohup /bin/bash \$H/$RK/$S $MODE > \$H/$RK/jurnale/01.txt 2>&1 < /dev/null &\" && sleep 5 && echo GG_LANSARE=PORNIT"
ssh "${O[@]}" -t "$T" "$RCMD" | tee /dev/tty | grep -q GG_LANSARE=PORNIT || fail 'nu am putut porni pe P5Q (parola sudo?).'
echo "[$(date +%T)] pornit în fundal pe P5Q (parola sudo acceptată); dacă pică legătura: bash $0 urmareste"
follow; echo "raport: $OUT"; verdict

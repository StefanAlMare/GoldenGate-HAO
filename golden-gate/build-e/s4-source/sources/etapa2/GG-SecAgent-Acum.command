#!/bin/bash
# GG-SecAgent-Acum r1 (10.12.2026) — GG-ISS-023, DOAR CITIRE pe MacBook. Rulează-l imediat DUPĂ ce ai deschis pe MacBook o fereastră
# care cere parola de administrator (SecurityAgent) și ai anulat-o. Citește jurnalul ultimelor 10 minute: compilările Metal
# cerute pentru SecurityAgent (reușite / eșecuri / renderbox). Linia finală: GG_SECAGENT=PASS|FAIL|FARA_DATE.
set -u
G="$HOME/Desktop/Golden"; R="$G/GG-ETAPA2"; S=$(date +%Y%m%d-%H%M%S); D="$R/rapoarte/SecAgent-$S"; mkdir -p "$D" || exit 1
CP="/tmp/gg-sa-%C"; T="${1:-}"
. "$G/GG-RETEA/gg-macbook.sh" || { echo "STOP: lipsește ~/Desktop/Golden/GG-RETEA/gg-macbook.sh"; exit 1; }; GG_MB_ORA=0
exec > >(tee "$D/raport.txt") 2>&1
gg_mb_gaseste "$T" || { echo "GG_SECAGENT=STOP (MacBook negăsit)"; exit 1; }; T=$GG_MB_TINTA
SSH=(ssh -o ConnectTimeout=30 "${GG_MB_SSHID[@]}" "$T")
perl -e 'alarm 600; exec @ARGV' "${SSH[@]}" "/usr/bin/log show --last 10m --style compact --predicate '(eventMessage CONTAINS \"Compilation SUCCESS\" OR eventMessage CONTAINS \"Compiler failed to build request\" OR eventMessage CONTAINS \"renderbox precondition failure\") AND (process == \"SecurityAgent\" OR eventMessage CONTAINS \"SecurityAgent\")'" 2>&1 | grep -v -E ' log\[[0-9]+:' > "$D/jurnal.txt"
ok=$(grep -c 'Compilation SUCCESS' "$D/jurnal.txt"); ko=$(grep -c 'Compiler failed to build request' "$D/jurnal.txt"); rb=$(grep -c 'renderbox precondition failure' "$D/jurnal.txt")
echo "SecurityAgent, ultimele 10 minute: reușite=$ok eșecuri=$ko renderbox=$rb"
grep -E 'failed|precondition' "$D/jurnal.txt" | head -3 | cut -c1-200 | sed 's/^/  /'
if [ $((ok+ko+rb)) = 0 ]; then echo "GG_SECAGENT=FARA_DATE (nicio compilare SecurityAgent în 10 minute: fereastra de parolă nu a apărut?)"
elif [ $ko = 0 ] && [ $rb = 0 ]; then echo "GG_SECAGENT=PASS"; else echo "GG_SECAGENT=FAIL"; fi

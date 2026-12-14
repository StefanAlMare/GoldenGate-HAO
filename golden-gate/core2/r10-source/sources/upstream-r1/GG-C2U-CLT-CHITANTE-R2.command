#!/bin/bash
# GG-CORE2 · UPSTREAM-R1 · GG-C2U-CLT-CHITANTE-R2.command — rulează pe iMac (GG-C2-ISS-087, pasul 2, a doua încercare).
# R1 s-a rupt la ssh (Broken pipe) înainte să ruleze ceva pe P5Q (jurnalul nu are nicio linie de pe P5Q).
# R2: o singură conexiune ssh (parola P5Q o dată, apoi parola sudo o dată); scriptul p5q/gg-c2u-clt-chitante.sh se trimite în
# comandă, se verifică SHA-ul pe P5Q și rulează DETAȘAT ca root (nohup), cu jurnal pe P5Q: o conexiune ruptă nu îl mai oprește.
# La final se citesc jurnalul și se șterg de pe P5Q scriptul și jurnalul (fără resturi). Jurnal local: rapoarte/c2u-clt3-<ora>.txt
set -u
R=/Users/gg-user/Desktop/Golden/GG-CORE2/UPSTREAM-R1
T=gg-user@192.0.2.10
S=$R/p5q/gg-c2u-clt-chitante.sh
S_SHA=a20455606285bd27bad5f5d58f056427298ffe5bdd602d015d8d91fc4d29e80f
[ "$(shasum -a 256 "$S" | cut -d' ' -f1)" = "$S_SHA" ] || { echo "OPRIT: SHA script"; exit 1; }
B64=$(base64 < "$S" | tr -d '\n')
L=$R/rapoarte/c2u-clt3-$(date +%Y%m%d-%H%M%S).txt
read -r -d '' RCMD <<'EOR'
cd "$HOME" || exit 1
echo '__B64__' | base64 -D > gg-c2u-clt-chitante.sh || exit 1
[ "$(shasum -a 256 gg-c2u-clt-chitante.sh | cut -d' ' -f1)" = '__SHA__' ] || { echo 'OPRIT: SHA pe P5Q'; exit 1; }
rm -f gg-clt2.log
D=$(pwd)
sudo /bin/bash -c "nohup /bin/bash '$D/gg-c2u-clt-chitante.sh' > '$D/gg-clt2.log' 2>&1 < /dev/null &" || { echo 'OPRIT: sudo'; exit 1; }
i=0; while [ $i -lt 30 ] && ! grep -q '^GG_C2U_CLT=' gg-clt2.log 2>/dev/null; do sleep 1; i=$((i+1)); done
cat gg-clt2.log
grep -q '^GG_C2U_CLT=' gg-clt2.log && rm -f gg-c2u-clt-chitante.sh gg-clt2.log
EOR
RCMD=${RCMD//__B64__/$B64}; RCMD=${RCMD//__SHA__/$S_SHA}
ssh -t -o ConnectTimeout=20 -o ServerAliveInterval=15 -o ServerAliveCountMax=8 "$T" "$RCMD" 2>&1 | tee "$L"
grep -q '^GG_C2U_CLT=' "$L" || echo "Fără rezultat aici: scriptul rulează detașat pe P5Q; jurnalul rămâne în ~/gg-clt2.log pe P5Q."
echo "Jurnal: $L"

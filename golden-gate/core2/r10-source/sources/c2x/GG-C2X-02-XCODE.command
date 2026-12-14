#!/bin/bash
# GG-C2X-02-XCODE R1 · CORE2 · rulat pe iMac; lucrează pe P5Q pornit în Golden (C2N-B). Xcode de pe drive-ul „macOS”, reparat ca pe MacBook Pro
# și ca pe vechiul Core 2 (R271), în ordinea finală. Subcomenzi, una câte una, cum le dă Claude:
#   copiere    (sudo, în fundal) Xcode-27.2.app + lansatorul Xcode.app + Command Line Tools de pe drive, licența, pachetele Apple din Xcode
#   toolchain  toolchain-ul nativ Penryn (CLT-ul iMac-ului → ~/Developer/GG-C2-TC, cu probă C/C++/ObjC/Swift), serviciul Swift Build 6.4.2
#              nativ și Swift 6.4.2 (~/Developer/GG-C2-SWB, GG-C2-SW642), agentul de login pentru ⌘B (GG-C2-84)
#   lansator   dosarele lansatorului, proiecția Xcode-Locations cu hao Penryn, interpretorul python3.14, Xcode pornit din Aplicații
#   iconite    tipurile de documente în lansator (GG-C2-21), felia x86_64 HAO pentru toate aplicațiile doar-arm64 (fără semnul interzis),
#              apoi stratul root (sudo) pentru aplicațiile sistemului de pe Data
#   mutare     Xcode-ul real în ~/Library/Application Support/GoldenGate/Xcode-Real (un singur Xcode în Aplicații)
#   revert-copiere | revert-lansator | anulare-mutare | anulare-cmdb    revenirile, pe pași
# Parola contului din Golden o dată pe subcomandă; parola sudo doar la copiere și la stratul root al iconițelor.
set -u -o pipefail
T=${GG_P5Q:-gg-user@192.0.2.10}; SUB=${1:-}
C=$(cd "$(dirname "$0")" && pwd); K=$C/kit; RAP=$C/rapoarte; mkdir -p "$RAP"; RK=GG-C2X
CP=/tmp/gg-c2x-$$.sock
O=(-o ConnectTimeout=90 -o ConnectionAttempts=3 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=60m -o ServerAliveInterval=30
   -o UserKnownHostsFile="$HOME/.ssh/known_hosts_gg_c2nb_p5q" -o StrictHostKeyChecking=accept-new)
fin(){ ssh "${O[@]}" -O exit "$T" >/dev/null 2>&1; rm -f "$CP"; }; trap fin EXIT
st=$(date +%Y%m%d-%H%M%S); OUT=$RAP/c2x-02-${SUB:-x}-$st.txt
fail(){ echo "[$(date +%T)] OPRIT: $*"; echo "GG_C2X_02_IMAC=FAIL ($SUB)"; exit 1; }
[[ $SUB =~ ^(copiere|toolchain|lansator|iconite|mutare|revert-copiere|revert-lansator|anulare-mutare|anulare-cmdb|urmareste)$ ]] || { sed -n 2,14p "$0"; exit 1; }
conn(){ echo "[$(date +%T)] conectare la P5Q $T (parola contului din Golden)"
  local v; v=$(ssh "${O[@]}" "$T" 'sw_vers -buildVersion') || fail 'nu mă pot conecta la P5Q (Golden pornit? Remote Login activ?).'
  [[ $v == 26B131 ]] || fail "P5Q rulează build $v, nu Golden 26B131."; }
send(){ local h; h=$(shasum -a 256 "$K/$1" | cut -d' ' -f1)
  ssh "${O[@]}" "$T" "mkdir -p $RK/jurnale" && scp -q "${O[@]}" "$K/$1" "$T:$RK/$1" || fail "copierea $1 în Golden."
  [[ $(ssh "${O[@]}" "$T" "shasum -a 256 $RK/$1" | cut -d' ' -f1) == "$h" ]] || fail "pe P5Q $1 nu are același SHA-256."
  echo "[$(date +%T)] $1 în Golden, SHA-256 ${h:0:8} ✓"; }
follow(){ ssh "${O[@]}" "$T" "f=\$HOME/$RK/jurnale/02.txt; n=0; z=0; while :; do if [ -f \"\$f\" ]; then m=\$(wc -l < \"\$f\" | tr -d ' '); if [ \"\$m\" -gt \"\$n\" ]; then sed -n \"\$((n+1)),\${m}p\" \"\$f\" | grep -v '^dyld\\['; n=\$m; fi; grep -Eq 'GG_C2X_02=(PASS|FAIL|REVERT)' \"\$f\" && break; fi; if [ -d /private/var/db/gg-c2x/blocare ]; then z=0; else z=\$((z+1)); fi; if [ \$z -ge 6 ]; then echo 'OPRIT: procesul de pe P5Q nu mai rulează și jurnalul nu are rezultat.'; break; fi; sleep 5; done" 2>&1 | tee -a "$OUT"; }
bg_sudo(){ # MOD: copierea rulează în fundal (nohup), ca GG-C2X-01
  local S=GG-C2X-02-COPIERE-P5Q.sh; send $S
  ssh "${O[@]}" -t "$T" "H=\$HOME; rm -f \$H/$RK/jurnale/02.txt; sudo -v && sudo /bin/bash -c \"nohup /bin/bash \$H/$RK/$S $1 > \$H/$RK/jurnale/02.txt 2>&1 < /dev/null &\" && sleep 5 && echo GG_LANSARE=PORNIT" | tee /dev/tty | grep -q GG_LANSARE=PORNIT || fail 'nu am putut porni pe P5Q (parola sudo?).'
  echo "[$(date +%T)] pornit în fundal pe P5Q; dacă pică legătura: bash $0 urmareste"; follow
  grep -q 'GG_C2X_02=\(PASS\|REVERT\)' "$OUT" || fail "vezi raportul $OUT"; }
case $SUB in
  copiere) conn; bg_sudo --aplica;;
  revert-copiere) conn; bg_sudo --revert;;
  urmareste) conn; follow; grep -q 'GG_C2X_02=\(PASS\|REVERT\)' "$OUT" || fail "vezi raportul $OUT";;
  toolchain) conn; export GG_CP=$CP GG_P5Q=$T
    bash "$K/GG-C2X-03a-TOOLCHAIN-IMAC.sh" 2>&1 | tee -a "$OUT"; grep -q 'GG_C2_72=PASS' "$OUT" || fail "toolchain-ul nativ nu a trecut proba (raport $OUT)"
    bash "$K/GG-C2X-03b-SWB-IMAC.sh" 2>&1 | tee -a "$OUT"; grep -q 'GG_C2X_03B=PASS' "$OUT" || fail "serviciul Swift Build / Swift 6.4.2 (raport $OUT)"
    bash "$K/GG-C2X-03c-CMDB-PERMANENT-IMAC.sh" 2>&1 | tee -a "$OUT"; grep -q 'GG_C2_84=PASS' "$OUT" || fail "agentul ⌘B (raport $OUT)";;
  anulare-cmdb) conn; export GG_CP=$CP; bash "$K/GG-C2X-03c-CMDB-PERMANENT-ANULARE-IMAC.sh" 2>&1 | tee -a "$OUT";;
  lansator|revert-lansator) conn; send GG-C2X-04-LANSATOR-P5Q.sh
    a=""; [[ $SUB == revert-lansator ]] && a=--revert
    ssh "${O[@]}" "$T" "bash \$HOME/$RK/GG-C2X-04-LANSATOR-P5Q.sh $a" 2>&1 | grep --line-buffered -v '^dyld' | tee -a "$OUT"
    grep -q 'GG_C2X_04=\(PASS\|REVERT\)' "$OUT" || fail "vezi raportul $OUT";;
  iconite)
    bash "$K/GG-C2X-05-ICONITE-IMAC.sh" --apply "$T" 2>&1 | tee -a "$OUT"; grep -q 'GG_LSSLICE2_apply=PASS' "$OUT" || fail "felia x86_64 (raport $OUT; revenire: bash $K/GG-C2X-05-ICONITE-IMAC.sh --rollback)"
    bash "$K/GG-C2X-05-ICONITE-IMAC.sh" --apply-root "$T" 2>&1 | tee -a "$OUT"
    grep -q 'ROOT_REZULTAT' "$OUT" || fail "stratul root (raport $OUT)";;
  mutare) bash "$K/GG-C2X-06-MUTARE-IMAC.sh" 2>&1 | tee -a "$OUT"; grep -q 'GG_XCODE_MUTARE=PASS' "$OUT" || fail "vezi raportul $OUT";;
  anulare-mutare) bash "$K/GG-C2X-06-MUTARE-ANULARE-IMAC.sh" 2>&1 | tee -a "$OUT";;
esac
echo "raport: $OUT"; echo "GG_C2X_02_IMAC=PASS ($SUB)"

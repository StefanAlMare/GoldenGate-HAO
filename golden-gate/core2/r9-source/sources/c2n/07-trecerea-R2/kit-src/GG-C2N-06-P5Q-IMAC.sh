#!/bin/bash
# GG-C2N-06-P5Q-IMAC R1 · CORE2 · rulat pe iMac, din kitul C2N/C/kit-<ora>, cu P5Q pornit în Tahoe (Remote Login, ca la GG-C2N-05).
# Lansarea pe P5Q ca R297 (lecția GG-C2N-TOOL-LANSARE-SUDO-B): sudo în prim-plan pornește un bash nohup în fundal; după 5 s se
# afișează jurnalul; urmărirea se oprește cu FAIL dacă procesul nu mai rulează și jurnalul nu are rezultat.
# Subcomenzi (una câte una, cum le dă Claude):
#   transfer     trimite kitul în Tahoe (~/GG-C2N-06/kit): fișierele din KIT.sha256 + os.dmg (~15 GB, reluabil); verificat pe P5Q
#   verificare   DOAR CITIRE pe P5Q (etapa 0 a tranzacției)
#   instalare    trecerea R2 (System, Cryptex, Rosetta, Data), pornită în fundal pe P5Q, urmărită până la rezultat
#   revenire     înapoi la C2N-B exact (aduce întâi os.dmg C2N-B be2d21b2 în kit, dacă lipsește)
#   urmareste instalare|revert     reia urmărirea jurnalului
set -u -o pipefail
T=gg@192.0.2.10; SUB=${1:-}; A2=${2:-}
K=$(cd "$(dirname "$0")" && pwd); C2N=$(cd "$K/../.." && pwd); RAP=$C2N/rapoarte; mkdir -p "$RAP"
C2NB_DMG=$C2N/B/p2-20261212-210751/os.dmg
RK=GG-C2N-06/kit
CP=$(mktemp -u /tmp/gg-c2n06-ssh.XXXXXX)
O=(-o ConnectTimeout=90 -o ConnectionAttempts=3 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=60m -o ServerAliveInterval=30)
fin(){ ssh "${O[@]}" -O exit "$T" >/dev/null 2>&1; rm -f "$CP"; }; trap fin EXIT
st=$(date +%Y%m%d-%H%M%S)
fail(){ echo "[$(date +%T)] OPRIT: $*"; echo "GG_C2N_06_IMAC=FAIL"; exit 1; }
cv(){ awk -F= -v k="$1" '$1==k{print $2}' "$K/GG-C2N-06.conf"; }
conn(){ local v; v=$(ssh "${O[@]}" "$T" 'sw_vers -buildVersion') || fail 'nu mă pot conecta la P5Q (Tahoe pornit? Remote Login?).'
  [[ $v == 26B131 ]] && fail 'P5Q e pornit în Golden; repornește în Tahoe.'; echo "[$(date +%T)] P5Q: Tahoe $v"; }
rcheck(){ local l id m rc; l=$(ssh "${O[@]}" "$T" "cat $RK/stare/ultima-executie.txt") || fail 'nu pot citi codul final de pe P5Q.'
  IFS='|' read -r id m rc _ <<< "$l"
  [[ $m == "$1" && $rc == 0 ]] || fail "execuția $id ($m) de pe P5Q s-a încheiat cu codul ${rc:-necunoscut}."
  grep -q "GG_C2N_06_$(echo "$1" | tr a-z A-Z)=PASS · execuție $id" "$2" || fail "markerul PASS al execuției $id lipsește din jurnal."
  echo "[$(date +%T)] P5Q: $1 · execuție $id · cod 0 ✓"; }
follow(){ ssh "${O[@]}" "$T" "f=\$HOME/$RK/jurnale/$1.txt; b=\$HOME/$RK/stare/blocare; n=0; z=0; while :; do if [ -f \"\$f\" ]; then m=\$(wc -l < \"\$f\" | tr -d ' '); if [ \"\$m\" -gt \"\$n\" ]; then sed -n \"\$((n+1)),\${m}p\" \"\$f\"; n=\$m; fi; grep -Eq 'GG_C2N_06_[A-Z]+=(PASS|FAIL)' \"\$f\" && break; fi; if [ -d \"\$b\" ]; then z=0; else z=\$((z+1)); fi; if [ \$z -ge 6 ]; then echo \"OPRIT: procesul de pe P5Q nu mai rulează și jurnalul nu are rezultat (GG_C2N_06 fără PASS/FAIL).\"; break; fi; sleep 10; done" 2>&1 | tee -a "$RAP/p5q-06-$1-$st.txt"
  echo "raport: $RAP/p5q-06-$1-$st.txt"; }
sendbig(){ # LOCAL NUME SHA
  local s rs rd; s=$(stat -f %z "$1"); rs=$(ssh "${O[@]}" "$T" "stat -f %z $RK/$2 2>/dev/null")
  if [[ $rs != "$s" ]]; then echo "[$(date +%T)] trimit $2 ($((s/1073741824)) GiB; 5-20 min)"
    scp "${O[@]}" "$1" "$T:$RK/$2.part" && ssh "${O[@]}" "$T" "mv $RK/$2.part $RK/$2" || fail "transferul $2."
  else echo "[$(date +%T)] $2 e deja în Tahoe (aceeași mărime)"; fi
  echo "[$(date +%T)] SHA-256 integral al $2 pe P5Q (~1 min)..."; rd=$(ssh "${O[@]}" "$T" "shasum -a 256 $RK/$2" | awk '{print $1}') || fail "nu pot citi $2 pe P5Q."
  [[ $rd == "$3" ]] || fail "$2 pe P5Q are SHA ${rd:-necitit}, nu $3."; echo "[$(date +%T)] $2 pe P5Q: ${3:0:16}… ✓"; }
launch(){ # MOD
  local RCMD L
  RCMD="H=\$HOME; mkdir -p \"\$H/$RK/jurnale\" && sudo -v && sudo /bin/bash -c \"nohup /bin/bash \$H/$RK/GG-C2N-06-P5Q.sh --$1 > \$H/$RK/jurnale/$1.txt 2>&1 < /dev/null &\" && sleep 5 && cat \"\$H/$RK/jurnale/$1.txt\" && if [ -d \"\$H/$RK/stare/blocare\" ]; then echo GG_LANSARE=RULEAZA; else echo GG_LANSARE=OPRIT; fi"
  L=$(ssh "${O[@]}" -t "$T" "$RCMD" | tee /dev/tty) || fail 'nu am putut porni pe P5Q (ssh sau sudo).'
  if ! grep -q 'GG_LANSARE=RULEAZA' <<<"$L"; then grep -q "GG_C2N_06_$(echo "$1" | tr a-z A-Z)=PASS" <<<"$L" || fail 'execuția de pe P5Q nu rulează după 5 s (jurnalul e afișat mai sus).'; fi
  echo "[$(date +%T)] pornit în fundal pe P5Q și verificat că rulează; dacă pică legătura: bash $0 urmareste $1"
  follow "$1" || fail 'urmărirea jurnalului a eșuat; reia cu urmareste.'
  rcheck "$1" "$RAP/p5q-06-$1-$st.txt"; }
case $SUB in
  transfer)
    conn; ssh "${O[@]}" "$T" "mkdir -p $RK/jurnale" || fail 'nu pot crea kitul în Tahoe.'
    (cd "$K" && shasum -a 256 -c KIT.sha256 >/dev/null) || fail 'kitul de pe iMac nu corespunde cu KIT.sha256.'
    FL=(); while read -r _ f; do [[ $f =~ ^[A-Za-z0-9._-]+$ && -f $K/$f ]] || fail "intrare nepermisă în KIT.sha256: $f"; FL+=("$K/$f"); done < "$K/KIT.sha256"
    scp -q "${O[@]}" "${FL[@]}" "$K/KIT.sha256" "$T:$RK/" || fail 'copierea fișierelor kitului.'
    ssh "${O[@]}" "$T" "cd $RK && shasum -a 256 -c KIT.sha256" > "$RAP/p5q-06-transfer-$st.txt" 2>&1 || { cat "$RAP/p5q-06-transfer-$st.txt"; fail 'pe P5Q fișierele kitului nu corespund cu KIT.sha256.'; }
    echo "[$(date +%T)] pe P5Q: ${#FL[@]} fișiere din KIT.sha256 verificate ✓"
    sendbig "$K/os.dmg" os.dmg "$(cv CXN)"
    echo 'GG_C2N_06_TRANSFER=PASS';;
  verificare)
    conn; ssh "${O[@]}" -t "$T" "sudo /bin/bash \$HOME/$RK/GG-C2N-06-P5Q.sh --verificare" 2>&1 | tee "$RAP/p5q-06-verificare-$st.txt"; rc=${PIPESTATUS[0]}
    echo "raport: $RAP/p5q-06-verificare-$st.txt"; [[ $rc == 0 ]] || fail "verificarea pe P5Q nu a trecut (rc=$rc)."
    rcheck verificare "$RAP/p5q-06-verificare-$st.txt";;
  instalare) conn; launch instalare;;
  revenire)
    conn; [[ -f $C2NB_DMG ]] || fail "lipsește os.dmg C2N-B pe iMac ($C2NB_DMG)."
    sendbig "$C2NB_DMG" os-c2nb.dmg "$(cv CXB0)"; launch revert;;
  urmareste)
    [[ $A2 =~ ^(instalare|revert)$ ]] || fail 'urmareste instalare|revert'; conn; follow "$A2" || fail 'urmărirea a eșuat.'; rcheck "$A2" "$RAP/p5q-06-$A2-$st.txt";;
  *) sed -n 2,12p "$0"; exit 1;;
esac

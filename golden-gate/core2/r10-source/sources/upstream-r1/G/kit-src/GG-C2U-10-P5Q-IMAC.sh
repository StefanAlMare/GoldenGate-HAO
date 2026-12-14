#!/bin/bash
# GG-C2U-10-P5Q-IMAC R1 · CORE2 · UPSTREAM-R1 etapa G · rulat pe iMac din kitul UPSTREAM-R1/G/kit-<ora>, cu P5Q pornit în Tahoe (Remote Login).
# Lansarea pe P5Q ca GG-C2U-08 (lecția GG-C2N-TOOL-LANSARE-SUDO-B): sudo în prim-plan pornește un bash nohup în fundal; după 5 s se
# afișează jurnalul; urmărirea se oprește cu FAIL dacă procesul nu mai rulează și jurnalul nu are rezultat.
# Subcomenzi (una câte una, cum le dă Claude):
#   instalare    trimite kitul în Tahoe (~/GG-C2U-10/kit, ~2,5 MB, verificat pe P5Q), apoi tranzacția: etapa 0 (doar citire),
#                originalele OCLP păstrate, cele 6 fișiere ale gărzilor Kepler pe System Golden, snapshot nou verificat read-only
#   verificare   trimite kitul și rulează DOAR etapa 0 (nicio scriere)
#   revenire     înapoi la originalele OCLP, fără libggc2-mtld/mtlc, din originalele păstrate în Tahoe (~/GG-C2U-10/orig)
#   urmareste instalare|revert     reia urmărirea jurnalului
set -u -o pipefail
T=gg-user@192.0.2.10; SUB=${1:-}; A2=${2:-}
K=$(cd "$(dirname "$0")" && pwd); E=$(cd "$K/.." && pwd); RAP=$E/rapoarte; mkdir -p "$RAP"
RK=GG-C2U-10/kit
CP=$(mktemp -u /tmp/gg-c2u10-ssh.XXXXXX)
O=(-o ConnectTimeout=90 -o ConnectionAttempts=3 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=60m -o ServerAliveInterval=30)
fin(){ ssh "${O[@]}" -O exit "$T" >/dev/null 2>&1; rm -f "$CP"; }; trap fin EXIT
st=$(date +%Y%m%d-%H%M%S)
fail(){ echo "[$(date +%T)] OPRIT: $*"; echo "GG_C2U_10_IMAC=FAIL"; exit 1; }
conn(){ local v; v=$(ssh "${O[@]}" "$T" 'sw_vers -buildVersion') || fail 'nu mă pot conecta la P5Q (Tahoe pornit? Remote Login?).'
  [[ $v == 26B131 ]] && fail 'P5Q e pornit în Golden; repornește în Tahoe.'; echo "[$(date +%T)] P5Q: Tahoe $v"; }
transfer(){ local FL=() f
  (cd "$K" && shasum -a 256 -c KIT.sha256 >/dev/null) || fail 'kitul de pe iMac nu corespunde cu KIT.sha256.'
  while read -r _ f; do [[ $f =~ ^[A-Za-z0-9._-]+$ && -f $K/$f ]] || fail "intrare nepermisă în KIT.sha256: $f"; FL+=("$K/$f"); done < "$K/KIT.sha256"
  ssh "${O[@]}" "$T" "mkdir -p $RK/jurnale" || fail 'nu pot crea kitul în Tahoe.'
  scp -q "${O[@]}" "${FL[@]}" "$K/KIT.sha256" "$T:$RK/" || fail 'copierea fișierelor kitului.'
  ssh "${O[@]}" "$T" "cd $RK && chmod 755 GG-C2U-10-P5Q.sh && shasum -a 256 -c KIT.sha256" > "$RAP/p5q-u10-transfer-$st.txt" 2>&1 \
    || { cat "$RAP/p5q-u10-transfer-$st.txt"; fail 'pe P5Q fișierele kitului nu corespund cu KIT.sha256.'; }
  echo "[$(date +%T)] kit în Tahoe: ${#FL[@]} fișiere verificate pe P5Q ✓"; }
rcheck(){ local l id m rc; l=$(ssh "${O[@]}" "$T" "cat $RK/stare/ultima-executie.txt") || fail 'nu pot citi codul final de pe P5Q.'
  IFS='|' read -r id m rc _ <<< "$l"
  [[ $m == "$1" && $rc == 0 ]] || fail "execuția $id ($m) de pe P5Q s-a încheiat cu codul ${rc:-necunoscut}."
  grep -q "GG_C2U_10_$(echo "$1" | tr a-z A-Z)=PASS · execuție $id" "$2" || fail "markerul PASS al execuției $id lipsește din jurnal."
  echo "[$(date +%T)] P5Q: $1 · execuție $id · cod 0 ✓"; }
follow(){ ssh "${O[@]}" "$T" "f=\$HOME/$RK/jurnale/$1.txt; b=\$HOME/$RK/stare/blocare; n=0; z=0; while :; do if [ -f \"\$f\" ]; then m=\$(wc -l < \"\$f\" | tr -d ' '); if [ \"\$m\" -gt \"\$n\" ]; then sed -n \"\$((n+1)),\${m}p\" \"\$f\"; n=\$m; fi; grep -Eq 'GG_C2U_10_[A-Z]+=(PASS|FAIL)' \"\$f\" && break; fi; if [ -d \"\$b\" ]; then z=0; else z=\$((z+1)); fi; if [ \$z -ge 6 ]; then echo \"OPRIT: procesul de pe P5Q nu mai rulează și jurnalul nu are rezultat (GG_C2U_10 fără PASS/FAIL).\"; break; fi; sleep 5; done" 2>&1 | tee -a "$RAP/p5q-u10-$1-$st.txt"
  echo "raport: $RAP/p5q-u10-$1-$st.txt"; }
launch(){ # MOD
  local RCMD L
  RCMD="H=\$HOME; mkdir -p \"\$H/$RK/jurnale\" && sudo -v && sudo /bin/bash -c \"nohup /bin/bash \$H/$RK/GG-C2U-10-P5Q.sh --$1 > \$H/$RK/jurnale/$1.txt 2>&1 < /dev/null &\" && sleep 5 && cat \"\$H/$RK/jurnale/$1.txt\" && if [ -d \"\$H/$RK/stare/blocare\" ]; then echo GG_LANSARE=RULEAZA; else echo GG_LANSARE=OPRIT; fi"
  L=$(ssh "${O[@]}" -t "$T" "$RCMD" | tee /dev/tty) || fail 'nu am putut porni pe P5Q (ssh sau sudo).'
  if ! grep -q 'GG_LANSARE=RULEAZA' <<<"$L"; then
    grep -q "GG_C2U_10_$(echo "$1" | tr a-z A-Z)=PASS" <<<"$L" || fail 'execuția de pe P5Q nu rulează după 5 s (jurnalul e afișat mai sus).'
    printf '%s\n' "$L" > "$RAP/p5q-u10-$1-$st.txt"; rcheck "$1" "$RAP/p5q-u10-$1-$st.txt"; return; fi
  echo "[$(date +%T)] pornit în fundal pe P5Q și verificat că rulează; dacă pică legătura: bash $0 urmareste $1"
  follow "$1" || fail 'urmărirea jurnalului a eșuat; reia cu urmareste.'
  rcheck "$1" "$RAP/p5q-u10-$1-$st.txt"; }
case $SUB in
  instalare) conn; transfer; launch instalare; echo 'GG_C2U_10_IMAC=PASS: repornește P5Q în Golden';;
  verificare)
    conn; transfer; ssh "${O[@]}" -t "$T" "sudo /bin/bash \$HOME/$RK/GG-C2U-10-P5Q.sh --verificare" 2>&1 | tee "$RAP/p5q-u10-verificare-$st.txt"; rc=${PIPESTATUS[0]}
    echo "raport: $RAP/p5q-u10-verificare-$st.txt"; [[ $rc == 0 ]] || fail "verificarea pe P5Q nu a trecut (rc=$rc)."
    rcheck verificare "$RAP/p5q-u10-verificare-$st.txt";;
  revenire)
    conn; ssh "${O[@]}" "$T" "test -f $RK/GG-C2U-10-P5Q.sh" || transfer; launch revert; echo 'GG_C2U_10_IMAC=PASS: P5Q e înapoi la originalele OCLP; repornește în Golden';;
  urmareste)
    [[ $A2 =~ ^(instalare|revert)$ ]] || fail 'urmareste instalare|revert'; conn; follow "$A2" || fail 'urmărirea a eșuat.'; rcheck "$A2" "$RAP/p5q-u10-$A2-$st.txt";;
  *) sed -n 2,11p "$0"; exit 1;;
esac

#!/bin/bash
# GG-C2N-05-P5Q-IMAC R3 · CORE2 · rulat pe iMac, cu P5Q pornit în Tahoe (Remote Login, ca la GG-C2-66).
# R297: lansarea în fundal pe P5Q fără `sudo -b` (13.12 03:50: procesul murea la închiderea legăturii ssh, înainte
#       să ruleze; jurnal gol, nimic scris). Acum: sudo în prim-plan pornește un bash nohup în fundal, apoi după 5 s se
#       afișează jurnalul și se verifică blocarea execuției; urmărirea se oprește cu FAIL dacă procesul nu mai rulează
#       și jurnalul nu are rezultat (nu mai așteaptă la nesfârșit un jurnal gol).
# Subcomenzi (una câte una, cum le dă Claude):
#   transfer              trimite kitul în Tahoe (~/GG-C2N/kit); imaginea ~22 GB, reluabil
#   verificare            DOAR CITIRE pe P5Q; tipărește TOKEN-ul
#   copie TOKEN           copia brută R271 în Tahoe (pornită în fundal pe P5Q; continuă și dacă pică legătura)
#   preia                 aduce copia R271 pe iMac (alt disc fizic), o verifică aici (SHA gz + SHA brut) și o atestă pe P5Q
#   instalare TOKEN       instalarea C2N-B (DOAR cu aprobarea lui proprietar)
#   instalare TOKEN DEROGARE-FARA-COPIE
#                         R296: instalarea fără copia R271, cu derogarea lui proprietar (fără revenire; restul verificărilor rămân)
#   restituie             dacă exemplarul local de pe P5Q lipsește sau e corupt: îl readuce din copia independentă de pe iMac (SHA verificat)
#   revenire TOKEN        R271 înapoi, octet cu octet
#   urmareste MOD         reia urmărirea jurnalului pentru copie|instalare|revenire
set -u -o pipefail
T=gg@192.0.2.10; SUB=${1:-}; A2=${2:-}; A3=${3:-}
K=$(cd "$(dirname "$0")" && pwd); C2N=$(cd "$K/.." && pwd); RAP=$C2N/rapoarte; mkdir -p "$RAP"
DEST=$C2N/copie-R271-P5Q            # pe iMac: alt disc fizic decât P5Q
RK=GG-C2N/kit; RC=GG-C2N/copie-R271
CP=$(mktemp -u /tmp/gg-c2n-ssh.XXXXXX)
O=(-o ConnectTimeout=90 -o ConnectionAttempts=3 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=60m -o ServerAliveInterval=30)
fin(){ ssh "${O[@]}" -O exit "$T" >/dev/null 2>&1; rm -f "$CP"; }; trap fin EXIT
st=$(date +%Y%m%d-%H%M%S)
fail(){ echo "[$(date +%T)] OPRIT: $*"; echo "GG_C2N_05_IMAC=FAIL"; exit 1; }
conn(){ local v; v=$(ssh "${O[@]}" "$T" 'sw_vers -buildVersion') || fail 'nu mă pot conecta (Tahoe pornit? Remote Login?).'
  [[ $v == 26B131 ]] && fail 'P5Q e pornit în Golden; repornește în Tahoe.'; echo "[$(date +%T)] P5Q: Tahoe $v"; }
rcheck(){  # MOD -> codul final real al execuției de pe P5Q (stare/ultima-executie.txt) și markerul aceleiași execuții
  local l id m rc; l=$(ssh "${O[@]}" "$T" "cat $RK/stare/ultima-executie.txt") || fail 'nu pot citi codul final de pe P5Q.'
  IFS='|' read -r id m rc _ <<< "$l"
  [[ $m == "$1" && $rc == 0 ]] || fail "execuția $id ($m) de pe P5Q s-a încheiat cu codul ${rc:-necunoscut}."
  grep -q "GG_C2N_05_$(echo "$1" | tr a-z A-Z)=PASS · execuție $id" "$2" || fail "markerul PASS al execuției $id lipsește din jurnal."
  echo "[$(date +%T)] P5Q: $1 · execuție $id · cod 0 ✓"
}
follow(){  # MOD ; R297: dacă procesul nu mai rulează (fără blocare) 60 s și jurnalul nu are rezultat -> FAIL vizibil
  ssh "${O[@]}" "$T" "f=\$HOME/$RK/jurnale/$1.txt; b=\$HOME/$RK/stare/blocare; n=0; z=0; while :; do if [ -f \"\$f\" ]; then m=\$(wc -l < \"\$f\" | tr -d ' '); if [ \"\$m\" -gt \"\$n\" ]; then sed -n \"\$((n+1)),\${m}p\" \"\$f\"; n=\$m; fi; grep -Eq 'GG_C2N_05_[A-Z]+=(PASS|FAIL)' \"\$f\" && break; fi; if [ -d \"\$b\" ]; then z=0; else z=\$((z+1)); fi; if [ \$z -ge 6 ]; then echo \"OPRIT: procesul de pe P5Q nu mai rulează și jurnalul nu are rezultat (GG_C2N_05 fără PASS/FAIL).\"; break; fi; sleep 10; done" 2>&1 | tee -a "$RAP/p5q-$1-$st.txt"
  echo "raport: $RAP/p5q-$1-$st.txt"
}
case $SUB in
  transfer)
    conn
    ssh "${O[@]}" "$T" "mkdir -p $RK/jurnale" || fail 'nu pot crea kitul în Tahoe.'
    (cd "$K" && shasum -a 256 -c KIT.sha256 >/dev/null) || fail 'kitul de pe iMac nu corespunde cu KIT.sha256.'
    # R292: toate intrările autorizate din KIT.sha256 (nimic în plus, nimic lipsă), apoi verificarea integrală pe P5Q
    FL=(); while read -r _ f; do [[ $f =~ ^[A-Za-z0-9._-]+$ && -f $K/$f ]] || fail "intrare nepermisă în KIT.sha256: $f"; FL+=("$K/$f"); done < "$K/KIT.sha256"
    (( ${#FL[@]} > 0 )) || fail 'KIT.sha256 gol.'
    scp -q "${O[@]}" "${FL[@]}" "$K/KIT.sha256" "$T:$RK/" || fail 'copierea fișierelor kitului.'
    ssh "${O[@]}" "$T" "cd $RK && shasum -a 256 -c KIT.sha256" > "$RAP/p5q-transfer-kit-$st.txt" 2>&1 || { cat "$RAP/p5q-transfer-kit-$st.txt"; fail 'pe P5Q fișierele kitului nu corespund cu KIT.sha256.'; }
    echo "[$(date +%T)] pe P5Q: ${#FL[@]} fișiere din KIT.sha256 verificate ✓"
    S=$(stat -f %z "$K/GG-C2N-B.dmg"); RS=$(ssh "${O[@]}" "$T" "stat -f %z $RK/GG-C2N-B.dmg 2>/dev/null")
    if [[ $RS != "$S" ]]; then
      echo "[$(date +%T)] trimit GG-C2N-B.dmg ($((S/1073741824)) GiB; 5-30 min)"
      scp "${O[@]}" "$K/GG-C2N-B.dmg" "$T:$RK/GG-C2N-B.dmg.part" && ssh "${O[@]}" "$T" "mv $RK/GG-C2N-B.dmg.part $RK/GG-C2N-B.dmg" || fail 'transferul imaginii.'
    else echo "[$(date +%T)] imaginea e deja în Tahoe (aceeași mărime)"; fi
    DS=$(awk '{print $1}' "$K/GG-C2N-B.dmg.sha256"); echo "[$(date +%T)] SHA-256 integral al imaginii pe P5Q (~2 min)..."
    RD=$(ssh "${O[@]}" "$T" "shasum -a 256 $RK/GG-C2N-B.dmg" | awk '{print $1}') || fail 'nu pot citi imaginea pe P5Q.'
    [[ ${#DS} == 64 && $RD == "$DS" ]] || fail "imaginea de pe P5Q are SHA-256 ${RD:-necitit}, nu $DS."
    echo "[$(date +%T)] imaginea pe P5Q: ${DS:0:16}… ✓"
    echo 'GG_C2N_05_TRANSFER=PASS';;
  verificare)
    conn; ssh "${O[@]}" -t "$T" "sudo /bin/bash \$HOME/$RK/GG-C2N-05-P5Q.sh --verificare" 2>&1 | tee "$RAP/p5q-verificare-$st.txt"; rc=$?
    echo "raport: $RAP/p5q-verificare-$st.txt"
    PS=$(awk -F= '/^R271_PSIZE=/{print $2}' "$K/GG-C2N-B.conf"); NEED=$(( PS + PS / 1000 + 10737418240 ))
    FREE=$(( $(df -k "$C2N" | awk 'NR==2{print $4}') * 1024 ))
    echo "[$(date +%T)] (doar pentru varianta cu copie) backup-ul fizic independent pe iMac, cazul cel mai rău: necesar $((NEED/1073741824)) GiB, liber $((FREE/1073741824)) GiB; instalarea cu DEROGARE-FARA-COPIE nu face copie"
    [[ $rc == 0 ]] || fail "verificarea pe P5Q nu a trecut (rc=$rc)."
    rcheck verificare "$RAP/p5q-verificare-$st.txt";;
  copie|instalare|revenire)
    [[ $A2 =~ ^[0-9a-f]{12}$ ]] || fail 'lipsește TOKEN-ul (12 caractere de la verificare).'
    [[ -z $A3 || ( $SUB == instalare && $A3 == DEROGARE-FARA-COPIE ) ]] || fail 'al treilea argument e permis doar ca: instalare TOKEN DEROGARE-FARA-COPIE'
    conn
    # R297: sudo în prim-plan; bash nohup pornit în fundal de root (supraviețuiește închiderii legăturii); verificat după 5 s
    RCMD="H=\$HOME; mkdir -p \"\$H/$RK/jurnale\" && sudo -v && sudo /bin/bash -c \"nohup /bin/bash \$H/$RK/GG-C2N-05-P5Q.sh --$SUB $A2 $A3 > \$H/$RK/jurnale/$SUB.txt 2>&1 < /dev/null &\" && sleep 5 && cat \"\$H/$RK/jurnale/$SUB.txt\" && if [ -d \"\$H/$RK/stare/blocare\" ]; then echo GG_LANSARE=RULEAZA; else echo GG_LANSARE=OPRIT; fi"
    L=$(ssh "${O[@]}" -t "$T" "$RCMD" | tee /dev/tty) || fail 'nu am putut porni pe P5Q (ssh sau sudo).'
    if ! grep -q 'GG_LANSARE=RULEAZA' <<<"$L"; then
      grep -q "GG_C2N_05_$(echo "$SUB" | tr a-z A-Z)=PASS" <<<"$L" || fail "execuția de pe P5Q nu rulează după 5 s (jurnalul e afișat mai sus)."
    fi
    echo "[$(date +%T)] pornit în fundal pe P5Q și verificat că rulează; dacă pică legătura, reiei cu: bash $0 urmareste $SUB"
    follow "$SUB" || fail 'urmărirea jurnalului a eșuat; reia cu urmareste.'
    rcheck "$SUB" "$RAP/p5q-$SUB-$st.txt";;
  urmareste)
    [[ $A2 =~ ^(copie|instalare|revenire)$ ]] || fail 'urmareste copie|instalare|revenire'; conn; follow "$A2" || fail 'urmărirea a eșuat.'; rcheck "$A2" "$RAP/p5q-$A2-$st.txt";;
  restituie)
    conn
    IFS='|' read -r PSIZE RAW GZS GZB _ < <(ssh "${O[@]}" "$T" "cat $RK/stare/copie.ok") || fail 'pe P5Q lipsește stare/copie.ok.'
    [[ ${#GZS} == 64 ]] || fail 'nu pot citi copie.ok de pe P5Q.'
    [[ -f $DEST/R271-partitie.raw.gz ]] || fail "copia independentă lipsește pe iMac ($DEST)."
    echo "[$(date +%T)] verific aici copia independentă (SHA-256 gz)..."
    G=$(shasum -a 256 "$DEST/R271-partitie.raw.gz" | awk '{print $1}') || fail 'SHA gz.'
    [[ $G == "$GZS" ]] || fail "copia independentă de pe iMac are SHA $G, nu $GZS."
    PF=$(ssh "${O[@]}" "$T" "df -k \$HOME/$RK | awk 'NR==2{print \$4}'") || fail 'nu pot citi spațiul de pe P5Q.'
    (( PF * 1024 > GZB + 10737418240 )) || fail "pe P5Q sunt $((PF/1048576)) GiB liberi; restituirea cere $((GZB/1073741824)) GiB + 10 GiB. Exemplarul local vechi rămâne pe loc (nu îl șterg); decizia de a-l elimina e a ta."
    scp "${O[@]}" "$DEST/R271-partitie.raw.gz" "$T:$RK/jurnale/R271-restituit.gz.part" || fail 'transferul copiei.'
    RG=$(ssh "${O[@]}" "$T" "shasum -a 256 $RK/jurnale/R271-restituit.gz.part" | awk '{print $1}') || fail 'SHA pe P5Q.'
    [[ $RG == "$GZS" ]] || fail "pe P5Q copia restituită are SHA $RG, nu $GZS."
    ssh "${O[@]}" -t "$T" "sudo /bin/sh -c 'cd /Users/gg/GG-C2N && { test ! -e copie-R271/R271-partitie.raw.gz || mv copie-R271/R271-partitie.raw.gz copie-R271/R271-partitie.raw.gz.inlocuit-$st; } && mv kit/jurnale/R271-restituit.gz.part copie-R271/R271-partitie.raw.gz && chown root copie-R271/R271-partitie.raw.gz && chmod 444 copie-R271/R271-partitie.raw.gz'" || fail 'finalizarea pe P5Q.'
    echo "[$(date +%T)] exemplarul local de pe P5Q restituit din copia independentă: gz ${GZS:0:16}… ✓ (--revenire îl verifică și brut înainte de scriere)"
    echo 'GG_C2N_05_RESTITUIE=PASS';;
  preia)
    conn
    ssh "${O[@]}" "$T" "test -f $RC/R271-partitie.raw.gz && test -f $RK/stare/copie.ok" || fail 'pe P5Q nu există o copie R271 terminată (rulează întâi copie).'
    IFS='|' read -r PSIZE RAW GZS GZB _ < <(ssh "${O[@]}" "$T" "cat $RK/stare/copie.ok")
    [[ -n $GZB ]] || fail 'nu pot citi copie.ok de pe P5Q.'
    mkdir -p "$DEST" || fail "nu pot crea $DEST."
    FREE=$(( $(df -k "$DEST" | awk 'NR==2{print $4}') * 1024 ))
    [[ -f $DEST/R271-partitie.raw.gz && $(stat -f %z "$DEST/R271-partitie.raw.gz") == "$GZB" ]] || \
      (( FREE > GZB + 10737418240 )) || fail "pe iMac sunt $((FREE/1073741824)) GiB liberi; copia are $((GZB/1073741824)) GiB + 10 GiB rezervă. Nu am șters nimic."
    echo "[$(date +%T)] copia R271: $((GZB/1073741824)) GiB -> $DEST (alt disc fizic decât P5Q)"
    if [[ $(stat -f %z "$DEST/R271-partitie.raw.gz" 2>/dev/null) != "$GZB" ]]; then
      scp "${O[@]}" "$T:$RC/R271-partitie.raw.gz" "$DEST/R271-partitie.raw.gz.part" && mv "$DEST/R271-partitie.raw.gz.part" "$DEST/R271-partitie.raw.gz" || fail 'transferul copiei.'
    fi
    scp -q "${O[@]}" "$T:$RC/R271-partitie.raw.sha256" "$T:$RC/R271-partitie.raw.gz.sha256" "$T:$RC/CITESTE-MA.txt" "$DEST/" || fail 'transferul fișierelor însoțitoare.'
    echo "[$(date +%T)] verific aici: SHA-256 gz..."
    G=$(shasum -a 256 "$DEST/R271-partitie.raw.gz" | awk '{print $1}') || fail 'SHA gz a eșuat.'; [[ $G == "$GZS" ]] || fail "SHA gz pe iMac $G ≠ $GZS."
    echo "[$(date +%T)] verific aici: decomprimare + SHA-256 brut..."
    R=$(gunzip -c "$DEST/R271-partitie.raw.gz" | tee >(wc -c | tr -d ' ' > "$DEST/.n") | shasum -a 256 | awk '{print $1}') || fail 'decomprimarea sau SHA-ul brut a eșuat (cod de ieșire ≠ 0).'; sleep 2
    [[ $R == "$RAW" && $(cat "$DEST/.n") == "$PSIZE" ]] || fail "conținutul brut pe iMac nu corespunde ($R, $(cat "$DEST/.n") B)."
    rm -f "$DEST/.n"; chmod 444 "$DEST/R271-partitie.raw.gz"
    ssh "${O[@]}" "$T" "printf '%s|%s|%s\n' '$GZS' '$RAW' 'iMac:$DEST' > $RK/jurnale/copie-independenta.ok" || fail 'nu pot atesta copia pe P5Q.'
    echo "[$(date +%T)] copia independentă R271 pe iMac: gz ${GZS:0:16}…, brut ${RAW:0:16}… ($PSIZE B) ✓"
    echo 'GG_C2N_05_PREIA=PASS';;
  *) sed -n 2,13p "$0"; exit 1;;
esac

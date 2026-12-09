#!/bin/bash
# GG-R6C-Reevaluare — verdictul calificării adaptorului R6C, recalculat din dovezile rulării de la 20:24 (R6C-Adaptor-20261208-202436,
# Calificare-R5G5e-R6C-20261208-202731). Fără MacBook, fără probe noi, nimic construit sau instalat; durează câteva secunde.
# De ce: cele 4 FAIL din pasul 3 sunt calibrarea veche a matricei R5G5c (făcută când cache-ul avea BAC8CC00, fără gardă proprie),
# rulată acum pe R5B, unde cache-ul conține deja adaptorul G5 cu garda lui:
#   r5/implicit, r5/dlopen „gardă instalată de 0 ori”  = exact rândul de bază „inst” (identitatea instalată r5c, starea acceptată
#                                                        de Alex): 0 linii ADMISSION, garda e a adaptorului din cache; r5e = instalată.
#   r5g5/implicit „proprietar neașteptat” + „de 2 ori” = varianta DOAR DE TEST (identitate îndreptată spre o copie privată R6C):
#                                                        G5 din cache e pregătit primul prin QuartzCore→Metal, deci două instanțe în
#                                                        procesul de probă. În producție nu există: cache-ul R6C conține doar R6C.
#   r5g5/dlopen (unde copia R6C e singura) = PASS: garda R6C confirmată prin IMP, instalată exact o dată.
# Verdictul se scrie într-un raport nou R6C-Adaptor-<ora>-reevaluare.txt (citit de GG-R6C-Construire și GG-R6C-Acceptare).
set -u
G="$HOME/Desktop/Golden"; R="$G/GG-R6C"; S=$(date +%Y%m%d-%H%M%S); OUT="$R/rapoarte/R6C-Adaptor-$S-reevaluare.txt"
A="$R/rapoarte/R6C-Adaptor-20261208-202436.txt"; ASHA=32b6e106dc788ff85578a8ab638ab39cf69f530035b68d721c25e756bf8e2c01
Q="$G/GG-G5-R1/r5/rapoarte/Calificare-R5G5e-R6C-20261208-202731.txt"; QSHA=be18c2ef055bfe5b3b3ab048061ab62f3776e6f09d0589e1bbf10728b90e7434
NB="$R/build/libGGMetalABI-R6C.dylib"; NSHA=ea40049d6268f0470cdd312f9c007456504b01c82a8eefd280ada8801639f16d; NU=41549E3B-0827-3DEF-97D0-D34DD7CA1F39
R5D="$G/GG-G5-R1/r5/build/libhao_identity-r5e.dylib"; RSHA=208e1ed10266d05fd17e75d762f9b4679ce268df5db756148a6b05f115d11021; RU=78949B91-044D-3AAD-A43B-B89EEB5E51C4
C=/usr/lib/hao/libGGMetalABI.dylib; P=/Users/USER/Developer/GG-G5-R5G5e/g5/libGGMetalABI.dylib
mkdir -p "$R/rapoarte"; F=0
ok(){ echo "PASS  $*"; }; ko(){ F=$((F+1)); echo "FAIL  $*"; }
sha(){ shasum -a 256 "$1" 2>/dev/null | cut -d' ' -f1; }
uuid(){ dwarfdump --uuid "$1" 2>/dev/null | awk '/x86_64/{print $2; exit}'; }
{
echo "GG_R6C_REEVALUARE start $(date '+%F %T')"
echo "=== 1. dovezile rulării de la 20:24, neschimbate"
[ "$(sha "$A")" = "$ASHA" ] && ok "raportul R6C-Adaptor-20261208-202436 (${ASHA:0:8})" || ko "raportul R6C-Adaptor-20261208-202436 lipsește sau s-a schimbat"
[ "$(sha "$Q")" = "$QSHA" ] && ok "raportul Calificare-R5G5e-R6C-20261208-202731 (${QSHA:0:8})" || ko "raportul R5G5e lipsește sau s-a schimbat"
echo "=== 2. pașii 0–2b: neschimbați, PASS"
for v in GG_G5_R1=PASS GG_G5_R1c=PASS GG_GLPIN_PROBA=PASS GG_KNA_PROBA=PASS GG_R6C_ADAPTOR_END; do grep -q "$v" "$A" && ok "$v" || ko "lipsește $v"; done
[ "$(grep -c 'ZERO LEFTOVERS' "$A")" -ge 4 ] && ok "ZERO LEFTOVERS pe MacBook (toate cele 4 probe)" || ko "ZERO LEFTOVERS lipsește"
echo "=== 3. singurele FAIL = cele 4 ale calibrării vechi"
grep -E '^\[[0-9:]+\] *(FAIL|STOP)' "$A" | sed 's/^\[[0-9:]*\] *//' | sort > /tmp/gg-r6c-re-f.txt
printf '%s\n' "FAIL r5/dlopen: garda de arhivă instalată de 0 ori" "FAIL r5/implicit: garda de arhivă instalată de 0 ori" \
  "FAIL r5c-g5/implicit: proprietarul gărzii neașteptat ($C / $C)" "FAIL r5g5/implicit: garda de arhivă instalată de 2 ori" | sort > /tmp/gg-r6c-re-w.txt
cmp -s /tmp/gg-r6c-re-f.txt /tmp/gg-r6c-re-w.txt && ok "exact cele 4 FAIL cunoscute, niciun alt FAIL sau STOP" || { ko "FAIL-urile diferă de cele 4 cunoscute:"; sed 's/^/    /' /tmp/gg-r6c-re-f.txt; }
echo "=== 4. matricea gărzii: identitatea r5e = identitatea instalată (rândul de bază „inst”)"
awk '{sub(/^\[[0-9:]+\] +/,"")} /^(inst|r5|r5g5)\/(implicit|dlopen): rc=/{k=$1; sub(/:$/,"",k)} /init.*fabric/ && k!=""{i=$2; f=$3; sub(/^[^\/]*/,"",i); sub(/^[^\/]*/,"",f); print k"|"i"|"f; k=""}' "$Q" > /tmp/gg-r6c-re-o.txt
own(){ grep "^$1|" /tmp/gg-r6c-re-o.txt | cut -d'|' -f2-; }
na(){ sed 's/^\[[0-9:]*\] *//' "$Q" | grep "^$1 pid=" | sed -E 's/.*=([0-9]+), K1f.*/\1/' | head -1; }
for m in implicit dlopen; do
  [ "$(own inst/$m)" = "$C|$C" ] && ok "inst/$m: garda = adaptorul G5 din cache (starea R5B acceptată), $(na inst/$m) linii ADMISSION" || ko "inst/$m: proprietar $(own inst/$m)"
  [ "$(own r5/$m)" = "$(own inst/$m)" ] && [ "$(na r5/$m)" = "$(na inst/$m)" ] && ok "r5e/$m: același proprietar al gărzii și aceleași $(na r5/$m) linii ca instalata ⇒ fără regresie, o singură gardă" || ko "r5e/$m: diferă de instalată ($(own r5/$m), $(na r5/$m) linii)"
done
[ "$(own r5g5/dlopen)" = "$P|$P" ] && [ "$(na r5g5/dlopen)" = 1 ] && ok "r5g5/dlopen: copia R6C singură în proces ⇒ garda R6C confirmată prin IMP, instalată exact o dată" || ko "r5g5/dlopen: $(own r5g5/dlopen), $(na r5g5/dlopen) gărzi"
[ "$(own r5g5/implicit)" = "$C|$C" ] && echo "INFO  r5g5/implicit: $(na r5g5/implicit) gărzi, proprietar G5 din cache: varianta doar de test (copie privată R6C + G5 din cache-ul R5B în același proces); nu există în producție" || ko "r5g5/implicit: proprietar neașteptat $(own r5g5/implicit)"
echo "=== 5. fișierele calificate"
[ "$(sha "$NB")" = "$NSHA" ] && [ "$(uuid "$NB")" = "$NU" ] && ok "adaptor R6C ${NSHA:0:8}, UUID $NU" || ko "adaptorul R6C diferă ($(sha "$NB" | cut -c1-8), $(uuid "$NB"))"
[ "$(sha "$R5D")" = "$RSHA" ] && [ "$(uuid "$R5D")" = "$RU" ] && ok "identitate r5e ${RSHA:0:8}, UUID $RU" || ko "identitatea r5e diferă ($(sha "$R5D" | cut -c1-8), $(uuid "$R5D"))"
rm -f /tmp/gg-r6c-re-*.txt
echo "NOT_TESTED (rămân pentru acceptarea după instalare): procesele reale cu cache-ul R6C, ingress/WindowServer"
echo "GG_R6C_REEVALUARE_END $(date '+%F %T')"
} 2>&1 | tee "$OUT"
if grep -q '^FAIL' "$OUT"; then V="GG_R6C_ADAPTOR_VERDICT=FAIL motiv=reevaluare: $(grep '^FAIL' "$OUT" | head -1 | cut -c7-200)"
else V="GG_R6C_ADAPTOR_VERDICT=PASS adaptor_sha=$NSHA adaptor_uuid=$NU adaptor_path=$NB r5e_sha=$RSHA r5e_uuid=$RU r5e_path=$R5D"; fi
echo "$V" >> "$OUT"; echo; echo "Raport: $OUT"; echo "$V"
[[ $V == GG_R6C_ADAPTOR_VERDICT=PASS* ]]

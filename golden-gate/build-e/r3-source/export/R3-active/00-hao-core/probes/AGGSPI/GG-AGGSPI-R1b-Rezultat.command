#!/bin/bash
# GG-AGGSPI-R1b-Rezultat — DOAR CITIRE. Urmărirea de pe iMac a R1b s-a oprit la 04:08 (proba de pe MacBook a mers mai departe cu nohup).
# Aduce rezultatul din /tmp/gg-aggspi.txt de pe MacBook, plus livrabilele (patch, hash-uri, jurnal/sample dacă există), apoi curăță fișierele de stare din /tmp.
set -u
D="$HOME/Desktop/Golden/GG-AGGSPI-R1"; TARGET="${1:-gg-user@192.0.2.10}"; S=$(date +%Y%m%d-%H%M%S); OUT="$D/rapoarte/AGGSPI-R1b-rezultat-$S.txt"
CP="/tmp/gg-aggspi-r-%C"; SSH=(ssh -o ConnectTimeout=30 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=5m "$TARGET")
{
echo "GG_AGGSPI_R1b_REZULTAT $(date '+%F %T')"
"${SSH[@]}" 'f=/tmp/gg-aggspi.txt; [ -f $f ] || { echo "STOP: /tmp/gg-aggspi.txt nu există pe MacBook"; exit 1; }
echo "proba încă rulează: $(pgrep -f "Developer/GG-AGGSPI-R1/m.sh" | tr "\n" " " | sed "s/^$/NU/")"
echo "linii în jurnal: $(wc -l < $f | tr -d " ")"; echo "-----"
sed -n "/=== pas 2/,\$p" $f | grep -v "\[monitor\]" | grep -v -E ": [0-9]+ min \(limită" | cut -c1-300
echo "-----"; ls -la ~/Developer/GG-AGGSPI-R1 ~/Developer/GG-AGGSPI-R1/priv 2>/dev/null' 2>&1
if "${SSH[@]}" 'grep -q GG_AGGSPI_REMOTE_END /tmp/gg-aggspi.txt' 2>/dev/null; then
  cp=0
  for f in GG-AGGSPI-R1.patch sha.txt; do scp -q -o ControlPath="$CP" "$TARGET:Developer/GG-AGGSPI-R1/$f" "$D/R1b-$f" 2>/dev/null && { echo "copiat: $D/R1b-$f"; cp=1; }; done
  for f in $("${SSH[@]}" 'cd Developer/GG-AGGSPI-R1/priv 2>/dev/null && ls make1.log sample-*.txt 2>/dev/null'); do scp -q -o ControlPath="$CP" "$TARGET:Developer/GG-AGGSPI-R1/priv/$f" "$D/rapoarte/R1b-$f" 2>/dev/null && echo "diagnostic: $D/rapoarte/R1b-$f"; done
  "${SSH[@]}" 'cp /tmp/gg-aggspi.txt /dev/null; rm -f /tmp/gg-aggspi-pas.txt /tmp/gg-aggspi-status.txt; cd Developer/GG-AGGSPI-R1/priv 2>/dev/null && rm -f make1.log sample-*.txt; echo "rămâne pe MacBook: $(ls -A ~/Developer/GG-AGGSPI-R1 | tr "\n" " ")"'
  scp -q -o ControlPath="$CP" "$TARGET:/tmp/gg-aggspi.txt" "$D/rapoarte/R1b-jurnal-complet-$S.txt" 2>/dev/null && "${SSH[@]}" 'rm -f /tmp/gg-aggspi.txt' && echo "jurnal complet: $D/rapoarte/R1b-jurnal-complet-$S.txt"
else echo "proba nu a ajuns la final; nu șterg nimic"; fi
ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1
echo "GG_AGGSPI_R1b_REZULTAT_END $(date '+%F %T')"
} 2>&1 | tee "$OUT"
echo; echo "Raport: $OUT"; echo "Spune-mi „Gata”."

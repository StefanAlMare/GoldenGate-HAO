#!/bin/bash
# GG-Jurnal-Ferestre r1 (10.12) — DOAR CITIRE. Jurnalul MacBook-ului din două momente trecute, acum lizibil (fișierul de șiruri S2
# instalat 00:37 se aplică și mesajelor vechi): camera și Continuity Camera la acceptanța S2 (09.12 22:01–22:16, căderea cmio 22:10:12)
# și pornirea Vremii cu cele 11 căderi MTLCompilerService (09.12 23:26:30–23:28:30). O singură parolă (MacBook), fără sudo, ~2–4 min.
# Pe MacBook nu se schimbă nimic; se lucrează doar în ~/Developer/GG-FERESTRE (șters la final). Rezultate: GG-ETAPA2/jurnal/ferestre-<ora>/.
set -u
G="$HOME/Desktop/Golden"; D="$G/GG-ETAPA2"; S=$(date +%Y%m%d-%H%M%S); OUT="$D/jurnal/ferestre-$S"; CP="/tmp/gg-ferestre-%C"
mkdir -p "$OUT" || { echo "STOP: nu pot crea $OUT"; exit 1; }
ts(){ while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done; }
{
echo "GG_JURNAL_FERESTRE start $(date '+%F %T')"
. "$G/GG-RETEA/gg-macbook.sh" || { echo "STOP: lipsește GG-RETEA/gg-macbook.sh"; exit 1; }
gg_mb_gaseste "${1:-}" || { echo "STOP: MacBook-ul nu a fost găsit în rețea"; exit 1; }; TARGET="$GG_MB_TINTA"
SSH=(ssh -o ControlPath="$CP" -o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=40 "${GG_MB_SSHID[@]}" "$TARGET")
echo "=== conexiune MacBook (parola)"
ssh -o ControlMaster=yes -o ControlPath="$CP" -o ControlPersist=20m -o ConnectTimeout=30 "${GG_MB_SSHID[@]}" -fN "$TARGET" || { echo "STOP: SSH"; exit 1; }
busy=$("${SSH[@]}" 'pgrep -f "Developer/GG-[A-Z0-9]+[-/]" | tr "\n" " "; pgrep -x make | tr "\n" " "' 2>/dev/null)
[ -z "${busy// /}" ] || { echo "STOP: pe MacBook rulează altă probă sau o compilare (pid $busy)."; ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1; exit 1; }
perl -e 'alarm 900; exec @ARGV' "${SSH[@]}" 'bash -s' <<'REM'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
M="$HOME/Developer/GG-FERESTRE"; rm -rf "$M"; mkdir -p "$M/keep" || exit 1
echo "  fișierul de șiruri S2: $(ls /private/var/db/uuidtext/dsc | tr '\n' ' ')"
w(){ # $1 eticheta, $2 început, $3 sfârșit
  log show --start "$2" --end "$3" --style compact --info --debug 2>/dev/null | grep -v -E '^(Timestamp|Filtering)' | gzip -6 > "$M/keep/$1.txt.gz"
  n=$(gzip -dc "$M/keep/$1.txt.gz" | grep -c .); u=$(gzip -dc "$M/keep/$1.txt.gz" | grep -c 'compose failure')
  f=$(gzip -dc "$M/keep/$1.txt.gz" | head -1 | cut -c1-23); l=$(gzip -dc "$M/keep/$1.txt.gz" | tail -1 | cut -c1-23)
  echo "  $1 ($2 – $3): $n linii, ilizibile $u, primul $f, ultimul $l, $(du -k "$M/keep/$1.txt.gz" | cut -f1) KB comprimat"; }
echo "=== 1: camera și Continuity Camera la acceptanța S2"
w camera-s2 "2026-12-09 22:01:30" "2026-12-09 22:16:00"
echo "=== 2: pornirea Vremii, căderile MTLCompilerService"
w vremea "2026-12-09 23:26:30" "2026-12-09 23:28:30"
REM
"${SSH[@]}" 'cd "$HOME/Developer/GG-FERESTRE" && tar -cf - keep' 2>/dev/null | (cd "$OUT" && tar -xf -) && echo "  date pe iMac: $OUT/keep ($(find "$OUT/keep" -type f | wc -l | tr -d ' ') fișiere)" || echo "  INFO datele nu au venit pe iMac"
"${SSH[@]}" 'rm -rf "${HOME:?}/Developer/GG-FERESTRE"; [ -e "$HOME/Developer/GG-FERESTRE" ] && echo "ATENȚIE: a rămas GG-FERESTRE" || echo "ZERO LEFTOVERS"'
ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1
n=$(find "$OUT/keep" -name '*.txt.gz' -size +1k 2>/dev/null | wc -l | tr -d ' ')
echo "GG_JURNAL_FERESTRE=$([ "$n" = 2 ] && echo DATE || echo "INCOMPLET ($n din 2 ferestre)")"
echo "GG_JURNAL_FERESTRE_END $(date '+%F %T')"
} 2>&1 | ts | tee "$OUT/raport.txt"
echo; echo "Raport: $OUT/raport.txt"; grep -m1 -o 'GG_JURNAL_FERESTRE=.*' "$OUT/raport.txt"

#!/bin/bash
# GG-Retea-Procese r1 (09.12, GG-ISS-054) — DOAR CITIRE. O singură parolă (MacBook), fără sudo, ~2 min.
# Browse r1 (20:47) n-a putut numi procesul care caută rețeaua: mDNSResponder ascunde în jurnal tipul serviciului și numele
# procesului la majoritatea cererilor (format diferit de cel așteptat). Altă cale, care nu depinde de jurnal:
#   1  procesele care rulează pe iMac (referința) și LIPSESC pe MacBook (numele executabilelor, utilizator și sistem)
#   2  MacBook: serviciile launchd ale utilizatorului și ale sistemului care au ieșit cu eroare sau au murit de semnal
#      (coloana Status din launchctl list ≠ 0), cu accent pe rețea/partajare/Finder/NetAuth/SMB/descoperire
#   3  MacBook: rapoartele de cădere din ultimele 24 h, numărate pe proces
#   4  câte 4 linii brute DNSServiceBrowse de pe fiecare Mac (pentru formatul real al jurnalului; fără date personale)
# Linia finală: GG_RETEA_PROCESE_END. Rezultatele: GG-ETAPA2/retea/procese-<ora>/raport.txt.
set -u
G="$HOME/Desktop/Golden"; R="$G/GG-ETAPA2/retea"; S=$(date +%Y%m%d-%H%M%S); OUT="$R/procese-$S"; CP="/tmp/gg-retpr-%C"
mkdir -p "$OUT" || { echo "STOP: nu pot crea $OUT"; exit 1; }
PS1L='export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C; ps -axo comm= | sed "s#.*/##" | sort -u'
RAW=$(cat <<'SET'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
log show --last 3h --style compact --info --predicate 'process == "mDNSResponder" AND eventMessage CONTAINS "DNSServiceBrowse"' 2>/dev/null \
  | grep -v -E '^(Timestamp|Filtering)' | grep -m4 -i 'start' | cut -c1-300 | sed 's/^/    /'
SET
)
LD=$(cat <<'SET'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
K='net|share|sharing|smb|afp|finder|bonjour|discover|browse|mdns|filesystems|fileprovider|netauth|netbios|rapport|airdrop|companion'
echo "  utilizator (launchctl list): $(launchctl list 2>/dev/null | awk 'NR>1 && $2!=0' | wc -l | tr -d ' ') servicii cu Status ≠ 0; cele legate de rețea/partajare/Finder:"
launchctl list 2>/dev/null | awk 'NR>1 && $2!=0 {print "    status " $2 "  pid " $1 "  " $3}' | grep -i -E "$K" | head -25
echo "  sistem (launchctl print system, doar citire): servicii cu ultima ieșire ≠ 0, legate de rețea/partajare:"
launchctl print system 2>/dev/null | awk '/^\tservices = \{/{f=1;next} f&&/^\t\}/{f=0} f' | awk '$2!="0" && $2!="-" {print "    status " $2 "  pid " $1 "  " $3}' | grep -i -E "$K" | head -25
echo "=== 3: MacBook: rapoarte de cădere din ultimele 24 h, pe proces"
find "$HOME/Library/Logs/DiagnosticReports" /Library/Logs/DiagnosticReports -maxdepth 1 \( -name '*.ips' -o -name '*.crash' \) -mtime -1 2>/dev/null \
  | sed -E 's#.*/##; s/[-_][0-9]{4}-[0-9]{2}-[0-9]{2}.*//' | sort | uniq -c | sort -rn | head -25 | sed 's/^/    /'
SET
)
{
echo "GG_RETEA_PROCESE start $(date '+%F %T')"
bash -c "$PS1L" > "$OUT/procese-imac.txt"
echo "=== 4a: iMac: linii brute DNSServiceBrowse (formatul)"
bash -c "$RAW"
. "$G/GG-RETEA/gg-macbook.sh" || { echo "STOP: lipsește GG-RETEA/gg-macbook.sh"; exit 1; }
gg_mb_gaseste "${1:-}" || { echo "STOP: MacBook-ul nu a fost găsit în rețea"; exit 1; }; TARGET="$GG_MB_TINTA"
ssh -o ControlMaster=yes -o ControlPath="$CP" -o ControlPersist=5m -o ConnectTimeout=30 "${GG_MB_SSHID[@]}" -fN "$TARGET" || { echo "STOP: SSH"; exit 1; }
SS=(ssh -o ControlPath="$CP" "${GG_MB_SSHID[@]}" "$TARGET")
perl -e 'alarm 120; exec @ARGV' "${SS[@]}" 'bash -s' <<<"$PS1L" > "$OUT/procese-macbook.txt"
echo "=== 1: procese pe iMac care NU rulează pe MacBook ($(wc -l < "$OUT/procese-imac.txt" | tr -d ' ') pe iMac, $(wc -l < "$OUT/procese-macbook.txt" | tr -d ' ') pe MacBook)"
comm -23 "$OUT/procese-imac.txt" "$OUT/procese-macbook.txt" | tr '\n' ' ' | fold -s -w 200 | sed 's/^/    /'; echo
echo "  (invers, doar pe MacBook:)"
comm -13 "$OUT/procese-imac.txt" "$OUT/procese-macbook.txt" | tr '\n' ' ' | fold -s -w 200 | sed 's/^/    /'; echo
echo "=== 2: MacBook: servicii launchd ieșite cu eroare"
perl -e 'alarm 200; exec @ARGV' "${SS[@]}" 'bash -s' <<<"$LD"
echo "=== 4b: MacBook: linii brute DNSServiceBrowse (formatul)"
perl -e 'alarm 200; exec @ARGV' "${SS[@]}" 'bash -s' <<<"$RAW"
ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1
echo "Raport: $OUT/raport.txt"
echo "GG_RETEA_PROCESE_END $(date '+%F %T')"
} 2>&1 | tee "$OUT/raport.txt"

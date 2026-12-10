#!/bin/bash
# GG-Retea-Clienti r1 (09.12, GG-ISS-054) — DOAR CITIRE. O singură parolă (MacBook), fără sudo, ~3 min, un gest pe MacBook.
# Corecție la Bonjour r1 / Browse r1: cererile „DNSServiceBrowse START” numesc clientul ca „client pid: N (nume)”, nu ca
# „PID[N](nume)”; Bonjour r1 a căutat doar a doua formă, deci „Finder nativ: 0 cereri” și „sharingd pe MacBook: doar
# enumerarea domeniilor” NU sunt dovedite. Tipul serviciului e mascat în jurnal, dar masca e stabilă pe același Mac:
# comanda o învață lansând ea însăși câte 3 s „dns-sd -B” pentru 5 tipuri, apoi atribuie fiecărui client tipurile căutate.
#   1  iMac (nativ, „Rețea” apare): de la pornire, client → tip → cereri START și rezultate ADD/RMV
#   2  MacBook: fereastra ⇧⌘K — ce cereri pornesc când deschizi Rețea în Finder, cine le face, ce primesc, ce vezi tu
#   3  MacBook: același tabel de la pornire
#   4  MacBook: ultima cădere a lui sharingd (7 zile): excepția și primele cadre ale firului căzut
# „dns-sd -B” doar întreabă rețeaua (ca Finder); nimic nu se instalează sau se modifică. Rezultate: retea/clienti-<ora>/.
set -u
G="$HOME/Desktop/Golden"; R="$G/GG-ETAPA2/retea"; S=$(date +%Y%m%d-%H%M%S); OUT="$R/clienti-$S"; CP="/tmp/gg-retcl-%C"
mkdir -p "$OUT" || { echo "STOP: nu pot crea $OUT"; exit 1; }
TAB=$(cat <<'SET'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
W=/tmp/gg-cl.$$; mkdir -p "$W"; TL="_smb._tcp _afpovertcp._tcp _device-info._tcp _rfb._tcp _adisk._tcp"
b=$(sysctl -n kern.boottime | sed -E 's/^\{ sec = ([0-9]+),.*/\1/'); a=$(date -r "$b" '+%Y-%m-%d %H:%M:%S')
echo "  pornire: $a | macOS $(sw_vers -productVersion) $(sw_vers -buildVersion)"
t0=$(date '+%Y-%m-%d %H:%M:%S')
: > "$W/pids"
for ty in $TL; do { perl -e 'alarm 3; exec @ARGV' dns-sd -B "$ty" local. > "$W/ds-$ty" 2>&1 & echo "$! $ty" >> "$W/pids"; wait $!; } 2>/dev/null; sleep 1; done
printf '  dns-sd vede acum:'; for ty in $TL; do printf ' %s %s' "$ty" "$(grep -c ' Add ' "$W/ds-$ty")"; done; echo
sleep 2
log show --start "$a" --style compact --info --predicate 'process == "mDNSResponder" AND eventMessage CONTAINS "DNSServiceBrowse"' 2>/dev/null \
  | grep -v -E '^(Timestamp|Filtering)' > "$W/br"
grep 'DNSServiceBrowse START --' "$W/br" | sed -n -E 's/^([0-9-]+ [0-9:.]+) .*\[(R[0-9]+)\] DNSServiceBrowse START -- service type: (<mask\.hash: [^>]*>|<private> <dn:[^>]*>|[^,]*), domain: (<mask\.hash: [^>]*>|<private> <dn:[^>]*>|[^,]*),.*client pid: ([0-9]+) \(([^)]*)\).*/\1|\2|\3|\4|\6|\5/p' > "$W/st"
echo "  linii DNSServiceBrowse de la pornire: $(grep -c . "$W/br"); cereri START cu client citit: $(grep -c . "$W/st")"
awk -v t0="$t0" -v tl="$TL" -v w0="${W0:-}" -v w1="${W1:-}" -v pl="$(tr '\n' ' ' < "$W/pids")" '
BEGIN { FS="|"; nt=split(tl, T, " "); np=split(pl, PP, " "); for (i=1;i<np;i+=2) PT[PP[i]]=PP[i+1] }
FNR==1 { p++ }
p==1 { if (($6 in PT) && !($3 in L)) { L[$3]=PT[$6]; DM=$4; byp++ }
       else if (!byp && $5=="dns-sd" && $1>=t0 && !($3 in L) && k<nt) { k++; L[$3]=T[k]; DM=$4 }
       next }
p==2 { if (($6 in PT) || ($5=="dns-sd" && $1>=t0)) next
       lab=(($3 in L)?L[$3]:"alt tip"); g=$5 " | " lab
       C[g]++; G[$2]=g; tot++; if ($4==DM) dmo++
       if (w0!="" && $1>=w0 && $1<=w1) { CW[g]++; GW[$2]=g; totw++ }
       next }
p==3 { if ($0 !~ /START|STOP/ && match($0, /\[R[0-9]+(->|\])/)) { id=substr($0, RSTART+1, RLENGTH-1); sub(/(->|\])$/, "", id)
         a=($0 ~ /[ (]ADD[ ):,]/)?1:0; r=($0 ~ /[ (]RMV[ ):,]/)?1:0
         if (id in G) { A[G[id]]+=a; R[G[id]]+=r }
         if (id in GW) { AW[GW[id]]+=a; RW[GW[id]]+=r } } }
END {
  printf "  măști învățate:"; for (i=1;i<=nt;i++) { f=0; for (m in L) if (L[m]==T[i]) f=1; printf " %s %s", T[i], (f?"da":"NU") }; print ""
  printf "  măștile învățate %s\n", (byp ? "după pid-ul lui dns-sd" : "după numele dns-sd și ordinea în timp")
  printf "  stabilitatea măștii: cereri vechi cu domeniul mascat ca local. al lui dns-sd: %d din %d\n", dmo, tot
  if (w0!="") {
    printf "  FEREASTRA %s – %s: %d cereri START\n", w0, w1, totw
    cmd="sort -t\"|\" -k1,1nr | head -25"
    for (g in CW) printf "    %5d | %s | ADD %d RMV %d\n", CW[g], g, AW[g], RW[g] | cmd
    close(cmd)
  }
  print "  DE LA PORNIRE, tipurile învățate: cereri START | client | tip | rezultate"
  cmd="sort -t\"|\" -k1,1nr | head -40"
  for (g in C) if (g !~ /alt tip$/) printf "    %5d | %s | ADD %d RMV %d\n", C[g], g, A[g], R[g] | cmd
  close(cmd)
  print "  DE LA PORNIRE, alte tipuri (primii 12 clienți):"
  cmd="sort -t\"|\" -k1,1nr | head -12"
  for (g in C) if (g ~ /alt tip$/) printf "    %5d | %s | ADD %d RMV %d\n", C[g], g, A[g], R[g] | cmd
  close(cmd)
}' "$W/st" "$W/st" "$W/br"
rm -rf "$W"
SET
)
CR=$(cat <<'SET'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
f=$(ls -t "$HOME/Library/Logs/DiagnosticReports"/sharingd*.ips /Library/Logs/DiagnosticReports/sharingd*.ips 2>/dev/null | head -1)
[ -n "$f" ] && find "$f" -mtime -7 2>/dev/null | grep -q . && cat "$f"
SET
)
PYIPS=$(cat <<'SET'
import json, sys
t = open(sys.argv[1], encoding='utf-8', errors='replace').read().split('\n', 1)
if len(t) < 2: print('    (raport gol)'); sys.exit()
h = json.loads(t[0]); b = json.loads(t[1])
e = b.get('exception', {}); tm = b.get('termination', {})
print('    %s | %s %s %s | proces %s %s | %s' % (h.get('timestamp', b.get('captureTime', '?')), e.get('type'), e.get('signal'),
      e.get('subtype', ''), b.get('procName', '?'), b.get('cpuType', '?'), tm.get('indicator', '')))
imgs = b.get('usedImages', []); ft = b.get('faultingThread', 0); th = (b.get('threads') or [{}])[ft]
print('    firul căzut %s (%s):' % (ft, th.get('queue', th.get('name', ''))))
for fr in (th.get('frames') or [])[:12]:
    im = imgs[fr['imageIndex']] if 'imageIndex' in fr and fr['imageIndex'] < len(imgs) else {}
    print('      %-28s %-60s +%#x' % ((im.get('name') or im.get('path', '?')).split('/')[-1][:28], (fr.get('symbol') or '?')[:60], fr.get('imageOffset', 0)))
asi = b.get('asi') or {}
for k, v in list(asi.items())[:3]: print('    asi %s: %s' % (k, ' '.join(map(str, v))[:220]))
SET
)
{
echo "GG_RETEA_CLIENTI start $(date '+%F %T')"
echo "=== 1: iMac (nativ, referința): cine caută rețeaua de la pornire"
bash -c "$TAB"
. "$G/GG-RETEA/gg-macbook.sh" || { echo "STOP: lipsește GG-RETEA/gg-macbook.sh"; exit 1; }
gg_mb_gaseste "${1:-}" || { echo "STOP: MacBook-ul nu a fost găsit în rețea"; exit 1; }; TARGET="$GG_MB_TINTA"
ssh -o ControlMaster=yes -o ControlPath="$CP" -o ControlPersist=10m -o ConnectTimeout=30 "${GG_MB_SSHID[@]}" -fN "$TARGET" || { echo "STOP: SSH"; exit 1; }
SS=(ssh -o ControlPath="$CP" "${GG_MB_SSHID[@]}" "$TARGET")
echo "=== 2: MacBook: fereastra ⇧⌘K"
P0=$("${SS[@]}" 'echo "sharingd $(pgrep -x sharingd | tr "\n" " ")| Finder $(pgrep -x Finder | tr "\n" " ")"')
W0=$("${SS[@]}" 'date "+%Y-%m-%d %H:%M:%S"')
echo "  ACUM, pe MacBook: dă clic pe Finder, apasă ⇧⌘K (Go → Network / Mergi → Rețea) și lasă fereastra deschisă 20 de secunde."
echo "  Apoi revino aici și scrie ce vezi în fereastra Rețea:"
echo "    1 = calculatoare (iMac, P5Q, Primul…)   2 = fereastra e goală   3 = altceva / nu se deschide"
ANS=""; read -r -t 600 -p "  Cifra + Enter: " ANS < /dev/tty; echo
echo "  răspuns: ${ANS:-(fără răspuns în 10 min)}"
sleep 3
W1=$("${SS[@]}" 'date "+%Y-%m-%d %H:%M:%S"')
P1=$("${SS[@]}" 'echo "sharingd $(pgrep -x sharingd | tr "\n" " ")| Finder $(pgrep -x Finder | tr "\n" " ")"')
echo "  procese înainte: $P0 | după: $P1"
echo "=== 3: MacBook (prin HAO): fereastra și tabelul de la pornire"
perl -e 'alarm 400; exec @ARGV' "${SS[@]}" "W0='$W0' W1='$W1' bash -s" <<<"$TAB"
echo "  jurnalul Finder/sharingd în fereastră (erori, defecte, HAO):"
"${SS[@]}" "log show --start '$W0' --end '$W1' --style compact --predicate '(process == \"Finder\" OR process == \"sharingd\") AND (messageType == 16 OR messageType == 17 OR eventMessage CONTAINS \"hao\")' 2>/dev/null | grep -v -E '^(Timestamp|Filtering)' | wc -l | tr -d ' '" | sed 's/^/    linii: /'
echo "=== 4: MacBook: ultima cădere sharingd (7 zile)"
"${SS[@]}" 'bash -s' <<<"$CR" > "$OUT/sharingd-ultima.ips"
if [ -s "$OUT/sharingd-ultima.ips" ]; then /usr/bin/python3 -I -c "$PYIPS" "$OUT/sharingd-ultima.ips" 2>&1 | head -24
else echo "    niciun raport sharingd în 7 zile"; rm -f "$OUT/sharingd-ultima.ips"; fi
ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1
echo "Raport: $OUT/raport.txt"
echo "GG_RETEA_CLIENTI_END $(date '+%F %T')"
} 2>&1 | tee "$OUT/raport.txt"

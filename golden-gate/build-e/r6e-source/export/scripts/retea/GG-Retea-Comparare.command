#!/bin/bash
# GG-Retea-Comparare r1 (09.12, GG-ISS-054: „Rețea” lipsește din bara laterală Finder pe MacBookPro9,1) — DOAR CITIRE.
# Compară trei mașini, fără să scrie nimic pe ele:
#   A  iMac (local): versiunea și fișierele listei laterale (referință; aici se verifică și că setul de citiri nu lasă urme)
#   B  Core 2 / P5Q (unde „Rețea” apare): aceleași fișiere și jurnalul sharedfilelistd. SSH, parola o tastează Alex.
#      R-C2-01: doar ls/cat/defaults read/log show; la final ZERO_TRACES_PASS/FAIL (rapoarte .ips și fișiere noi în TMPDIR).
#      Urme pe care nu le controlăm: intrarea de login SSH și jurnalul unificat macOS (declarate aici).
#   C  MacBook (gg-macbook.sh, parola MacBook-ului): ce i-a răspuns sharedfilelistd lui Finder la pornire
#      (abonamentele listelor laterale, accesul refuzat, lista NetworkBrowser).
# Nimic nu se oprește și nu se repornește. Durată ~2–4 min. Linia finală: GG_RETEA_COMP_END.
set -u
G="$HOME/Desktop/Golden"; R="$G/GG-ETAPA2/retea"; S=$(date +%Y%m%d-%H%M%S); OUT="$R/comparare-$S"; CP="/tmp/gg-retcmp-%C"
mkdir -p "$OUT/keep/imac" "$OUT/keep/core2" || { echo "STOP: nu pot crea $OUT"; exit 1; }
CITIRI=$(cat <<'SET'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
SF="$HOME/Library/Application Support/com.apple.sharedfilelist"
echo "  sistem: $(sw_vers -productVersion) $(sw_vers -buildVersion) | $(sysctl -n hw.model) | $(uname -m)"
echo "  dosarul listelor laterale:"; ls -la "$SF" 2>&1 | grep -v '^total' | sed 's/^/    /'
echo "  Finder (chei Sidebar/Network/Bonjour):"
defaults read com.apple.finder 2>/dev/null | grep -i -E 'sidebar|network|bonjour|server' | sort -u | sed 's/^/    /'
for d in com.apple.sidebarlists com.apple.NetworkBrowser; do
  echo "  $d:"; defaults read "$d" 2>&1 | grep -i -E 'bonjour|connected|network|browse|not found' | head -8 | sed 's/^/    /'
done
SET
)
BLOC_B=$(cat <<B
T0=\$(date '+%Y-%m-%d %H:%M:%S'); IPS0=\$(ls ~/Library/Logs/DiagnosticReports 2>/dev/null | wc -l | tr -d ' ')
$CITIRI
echo "  sharedfilelistd și Finder despre rețea, ultimele 6 ore (ce componentă dă „Rețea”):"
log show --last 6h --style compact --predicate '(process == "sharedfilelistd" OR process == "Finder") AND (eventMessage CONTAINS[c] "NetworkBrowser" OR eventMessage CONTAINS[c] "nwnode" OR eventMessage CONTAINS[c] "Bonjour" OR eventMessage CONTAINS "denied")' 2>/dev/null | grep -v '^Timestamp' | tail -15 | cut -c1-230 | sed 's/^/    /'
sleep 1; IPS1=\$(ls ~/Library/Logs/DiagnosticReports 2>/dev/null | wc -l | tr -d ' ')
NOI=\$(find "\${TMPDIR:-/tmp}" -maxdepth 1 -user "\$(id -un)" -newermt "\$T0" 2>/dev/null | wc -l | tr -d ' ')
[ "\$IPS0" = "\$IPS1" ] && [ "\$NOI" = 0 ] && echo "  ZERO_TRACES_PASS (rapoarte .ips \$IPS0→\$IPS1, fișiere noi în TMPDIR 0)" || echo "  ZERO_TRACES_FAIL (rapoarte .ips \$IPS0→\$IPS1, fișiere noi în TMPDIR \$NOI)"
B
)
{
echo "GG_RETEA_COMP start $(date '+%F %T')"
echo "=== A: iMac (local): referința și proba de urme a setului de citiri (R-C2-01: întâi pe iMac)"
A_OUT=$(bash -s <<< "$BLOC_B" 2>&1); printf '%s\n' "$A_OUT"
( cd "$HOME/Library/Application Support/com.apple.sharedfilelist" 2>/dev/null && for f in *FavoriteVolumes* *FavoriteItems* *NetworkBrowser* *TopSidebar*; do [ -f "$f" ] && cp -p "$f" "$OUT/keep/imac/"; done )
echo "  copiate: $(ls "$OUT/keep/imac" | tr '\n' ' ')"

echo "=== B: Core 2 / P5Q (parola P5Q)"
P5Q=""; for h in 192.0.2.242 CORE2-TEST.local CORE2-TEST.local; do
  nc -z -G 3 "$h" 22 >/dev/null 2>&1 && { P5Q="user@$h"; break; }; done
if printf '%s' "$A_OUT" | grep -q 'rapoarte .ips \([0-9]*\)→\1,' ; then :; else echo "  pe iMac setul de citiri a produs un raport .ips: NU îl rulez pe P5Q"; P5Q=""; fi
if [ -z "$P5Q" ]; then echo "  sar partea B (P5Q nu răspunde pe portul SSH la 192.0.2.242 / CORE2-TEST.local, sau proba de urme de pe iMac a picat)"
else
  echo "  țintă: $P5Q"
  ssh -o ControlMaster=yes -o ControlPath="$CP" -o ControlPersist=5m -o ConnectTimeout=20 -fN "$P5Q" || echo "  STOP B: SSH P5Q"
  PS=(ssh -o ControlPath="$CP" -o ConnectTimeout=20 "$P5Q")
  perl -e 'alarm 240; exec @ARGV' "${PS[@]}" 'bash -s' <<< "$BLOC_B"
  "${PS[@]}" 'cd "$HOME/Library/Application Support/com.apple.sharedfilelist" 2>/dev/null && tar cf - *.sfl* 2>/dev/null' | tar xf - -C "$OUT/keep/core2" 2>&1 | head -3
  echo "  copiate: $(ls "$OUT/keep/core2" | tr '\n' ' ')"
  ssh -O exit -o ControlPath="$CP" "$P5Q" >/dev/null 2>&1
fi

echo "=== C: MacBook (parola MacBook-ului)"
. "$G/GG-RETEA/gg-macbook.sh" || { echo "STOP: lipsește GG-RETEA/gg-macbook.sh"; exit 1; }
if gg_mb_gaseste "${1:-}"; then
  TARGET="$GG_MB_TINTA"; CPM="/tmp/gg-retcmb-%C"
  ssh -o ControlMaster=yes -o ControlPath="$CPM" -o ControlPersist=5m -o ConnectTimeout=30 "${GG_MB_SSHID[@]}" -fN "$TARGET" || echo "  STOP C: SSH"
  perl -e 'alarm 300; exec @ARGV' ssh -o ControlPath="$CPM" "${GG_MB_SSHID[@]}" "$TARGET" 'bash -s' <<'REMOTE'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
fp=$(pgrep -x Finder | head -1); st=$(ps -o lstart= -p "$fp" 2>/dev/null | sed 's/^ *//')
a=$(date -j -f '%a %b %d %T %Y' "$st" '+%Y-%m-%d %H:%M:%S' 2>/dev/null); b=$(date -j -v+3M -f '%a %b %d %T %Y' "$st" '+%Y-%m-%d %H:%M:%S' 2>/dev/null)
echo "  Finder pid $fp pornit $a; sharedfilelistd în primele 3 minute:"
log show --start "$a" --end "$b" --style compact --info --debug --predicate 'process == "sharedfilelistd"' 2>/dev/null | grep -v '^Timestamp' | grep -E "pid=$fp|com.apple.finder|NetworkBrowser|denied|Subscriber|TopSidebar|FavoriteVolumes" | cut -c1-230 | head -40 | sed 's/^/    /'
echo "  sharedfilelistd ultimele 24 h: NetworkBrowser / acces refuzat pentru Finder:"
log show --last 24h --style compact --predicate 'process == "sharedfilelistd" AND (eventMessage CONTAINS "NetworkBrowser" OR (eventMessage CONTAINS "denied" AND eventMessage CONTAINS "finder"))' 2>/dev/null | grep -v '^Timestamp' | tail -15 | cut -c1-230 | sed 's/^/    /'
for d in com.apple.NetworkBrowser; do echo "  $d:"; defaults read "$d" 2>&1 | head -8 | sed 's/^/    /'; done
REMOTE
  ssh -O exit -o ControlPath="$CPM" "$TARGET" >/dev/null 2>&1
else echo "  MacBook-ul nu a fost găsit; sar partea C"; fi
echo "Raport: $OUT/raport.txt"
echo "GG_RETEA_COMP_END $(date '+%F %T')"
} 2>&1 | tee "$OUT/raport.txt"

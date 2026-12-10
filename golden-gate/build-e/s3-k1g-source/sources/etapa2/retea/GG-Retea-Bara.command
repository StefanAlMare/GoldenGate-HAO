#!/bin/bash
# GG-Retea-Bara r1 (09.12, GG-ISS-054) — DOAR CITIRE. O singură parolă (MacBook), fără sudo, ~1 min, niciun gest.
# Lanț 21:29–21:31: fereastra ⇧⌘K e goală și pe iMac (răspunsul lui Alex: 2) și pe niciun Mac nu pornește vreo căutare
# când se deschide ⇧⌘K ⇒ fereastra NU deosebește cele două Mac-uri (proba era greșit aleasă; eroarea mea). Diferența
# raportată e în bara laterală: pe MacBook lipsește „Rețea” din Locații. Pe MacBook jurnalul lui Finder nu se poate citi
# (<compose failure [shared UUID]>: mesajele codului oaspete vin din cache-ul arm64e), deci se compară starea, nu jurnalul:
#   1  iMac (referința) și 2  MacBook: preferințele Finder despre bara laterală (Bonjour, rețea, servere) și listele
#      barei laterale (com.apple.sharedfilelist: FavoriteVolumes, FavoriteServers…), copiate întregi în raport
#   3  MacBook: sharingd viu (pid, cât rulează) și eșantionul lui de 3 s (sample, ca utilizator; dacă e refuzat, se scrie)
# Nimic nu se instalează sau se modifică. Rezultate: retea/bara-<ora>/.
set -u
G="$HOME/Desktop/Golden"; R="$G/GG-ETAPA2/retea"; S=$(date +%Y%m%d-%H%M%S); OUT="$R/bara-$S"; CP="/tmp/gg-retba-%C"
mkdir -p "$OUT/iMac" "$OUT/MacBook" || { echo "STOP: nu pot crea $OUT"; exit 1; }
BR=$(cat <<'SET'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
SF="$HOME/Library/Application Support/com.apple.sharedfilelist"
echo "  macOS $(sw_vers -productVersion) $(sw_vers -buildVersion) | Finder pid $(pgrep -x Finder | tr '\n' ' ')| sharingd pid $(pgrep -x sharingd | tr '\n' ' ')"
echo "  preferințele Finder (bara laterală, Bonjour, rețea, servere):"
defaults read com.apple.finder 2>/dev/null | grep -i -E 'sidebar|bonjour|network|server|ShowExternal|ShowHardDrives|ShowRemovable|ShowMounted|ShowRecentTags' | sed -E 's/^ +/    /' | cut -c1-160 | head -30
echo "  listele barei laterale:"
ls -l "$SF" 2>&1 | grep -v '^total' | awk '{printf "    %8s %s %s %s  %s\n", $5, $6, $7, $8, $NF}' | head -30
for f in "$SF"/*.sfl*; do
  [ -f "$f" ] || continue
  case "$(basename "$f")" in *Favorite*|*Server*|*Network*|*Volume*) ;; *) continue;; esac
  n=$(plutil -p "$f" 2>/dev/null | grep -c -i -E 'nwnode|bonjour|network')
  v=$(plutil -p "$f" 2>/dev/null | grep -i -E 'visib|IsComputer|nwnode|Bonjour|Network|Server' | sed -E 's/^ +//' | sort | uniq -c | sort -rn | head -12 | sed 's/^/      /')
  echo "    $(basename "$f"): rânduri despre rețea/Bonjour $n"; [ -n "$v" ] && echo "$v" | cut -c1-170
done
SET
)
SM=$(cat <<'SET'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
p=$(pgrep -x sharingd | head -1); [ -n "$p" ] || { echo "  sharingd nu rulează"; exit 0; }
echo "  sharingd pid $p, pornit $(ps -o lstart= -p "$p"), CPU $(ps -o time= -p "$p" | tr -d ' '), fire $(ps -M -p "$p" 2>/dev/null | tail -n +2 | wc -l | tr -d ' ')"
perl -e 'alarm 40; exec @ARGV' sample "$p" 3 -file /tmp/gg-ba-sample.$$ > /tmp/gg-ba-sample-err.$$ 2>&1
if [ -s /tmp/gg-ba-sample.$$ ]; then
  echo "  eșantion 3 s: $(grep -c -E '^ +[0-9]+ Thread_' /tmp/gg-ba-sample.$$) fire; firul principal:"
  awk '/^Call graph:/{f=1;next} f&&/^ *[0-9]+ Thread_/{n++} f&&n==1' /tmp/gg-ba-sample.$$ | head -14 | sed -E 's/^ +//; s/^[+!:| ]+//' | cut -c1-150 | sed 's/^/    /'
  echo "GG_BA_SAMPLE_BEGIN"; cat /tmp/gg-ba-sample.$$; echo "GG_BA_SAMPLE_END"
else echo "  sample refuzat/gol: $(head -2 /tmp/gg-ba-sample-err.$$ | tr '\n' ' ' | cut -c1-200)"; fi
rm -f /tmp/gg-ba-sample.$$ /tmp/gg-ba-sample-err.$$
SET
)
CPY=$(cat <<'SET'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
cd "$HOME/Library/Application Support/com.apple.sharedfilelist" 2>/dev/null || exit 0
ls | grep -E 'Favorite|Server|Network|Volume' | tar -cf - -T - 2>/dev/null
SET
)
FP='export PATH=/usr/bin:/bin:/usr/sbin:/sbin; defaults export com.apple.finder - 2>/dev/null'
{
echo "GG_RETEA_BARA start $(date '+%F %T')"
echo "=== 1: iMac (nativ, referința): bara laterală"
bash -c "$BR"
bash -c "$CPY" | (cd "$OUT/iMac" && tar -xf - 2>/dev/null); bash -c "$FP" > "$OUT/iMac/com.apple.finder.plist"
echo "  copiate: $(ls "$OUT/iMac" | wc -l | tr -d ' ') fișiere în $OUT/iMac"
. "$G/GG-RETEA/gg-macbook.sh" || { echo "STOP: lipsește GG-RETEA/gg-macbook.sh"; exit 1; }
gg_mb_gaseste "${1:-}" || { echo "STOP: MacBook-ul nu a fost găsit în rețea"; exit 1; }; TARGET="$GG_MB_TINTA"
ssh -o ControlMaster=yes -o ControlPath="$CP" -o ControlPersist=10m -o ConnectTimeout=30 "${GG_MB_SSHID[@]}" -fN "$TARGET" || { echo "STOP: SSH"; exit 1; }
SS=(ssh -o ControlPath="$CP" "${GG_MB_SSHID[@]}" "$TARGET")
echo "=== 2: MacBook (prin HAO): bara laterală"
"${SS[@]}" 'bash -s' <<<"$BR"
"${SS[@]}" 'bash -s' <<<"$CPY" | (cd "$OUT/MacBook" && tar -xf - 2>/dev/null); "${SS[@]}" "$FP" > "$OUT/MacBook/com.apple.finder.plist"
echo "  copiate: $(ls "$OUT/MacBook" | wc -l | tr -d ' ') fișiere în $OUT/MacBook"
echo "=== 3: MacBook: sharingd viu"
"${SS[@]}" 'bash -s' <<<"$SM" > "$OUT/sm.txt"
sed '/^GG_BA_SAMPLE_BEGIN$/,/^GG_BA_SAMPLE_END$/d' "$OUT/sm.txt"
sed -n '/^GG_BA_SAMPLE_BEGIN$/,/^GG_BA_SAMPLE_END$/p' "$OUT/sm.txt" | sed '1d;$d' > "$OUT/MacBook/sample-sharingd.txt"
[ -s "$OUT/MacBook/sample-sharingd.txt" ] || rm -f "$OUT/MacBook/sample-sharingd.txt"; rm -f "$OUT/sm.txt"
ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1
echo "Raport: $OUT/raport.txt"
echo "GG_RETEA_BARA_END $(date '+%F %T')"
} 2>&1 | tee "$OUT/raport.txt"

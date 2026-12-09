#!/bin/bash
# GG-Retea-Finder r1 (09.12, GG-ISS-054) — DOAR CITIRE. O singură parolă (MacBook), fără sudo, ~2 min.
# Corecție la r1 Cauza: „NetworkBrowser failed to load” apare la fel pentru ~20 de liste fără fișier (Safari, Mail,
# iCloudItems…), deci e cel mai probabil zgomot normal; NetFSServer/NetFS/NetAuth sunt în cache-ul dyld pe ambele Mac-uri.
# Rămâne decizia lui Finder (pe MacBook rulează prin HAO, pe iMac nativ). Comanda citește:
#   1  iMac: apare și aici „failed to load” pentru NetworkBrowser la pornirea sharedfilelistd? (7 zile)
#   2  MacBook: ApplicationRecentDocuments are fișierele listelor care „nu se încarcă”? (zgomot = fișier lipsă)
#   3  MacBook: ce apeluri a refuzat HAO în Finder de la pornire (hao-refusal) și ce subsisteme raportează erori în
#      Finder (subsistem:categorie, numărate), plus același tabel pentru Finder pe iMac (referința nativă)
# Linia finală: GG_RETEA_FINDER_END. Rezultatele: GG-ETAPA2/retea/finder-<ora>/raport.txt.
set -u
G="$HOME/Desktop/Golden"; R="$G/GG-ETAPA2/retea"; S=$(date +%Y%m%d-%H%M%S); OUT="$R/finder-$S"; CP="/tmp/gg-retfd-%C"
mkdir -p "$OUT" || { echo "STOP: nu pot crea $OUT"; exit 1; }
SUBS=$(cat <<'SET'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
fp=$(pgrep -x Finder | head -1); st=$(ps -o lstart= -p "$fp" 2>/dev/null | sed 's/^ *//')
a=$(date -j -f '%a %b %d %T %Y' "$st" '+%Y-%m-%d %H:%M:%S' 2>/dev/null)
echo "  Finder pid $fp pornit $a"
log show --last 12h --style compact --predicate "processID == $fp AND (messageType == 16 OR messageType == 17)" 2>/dev/null > /tmp/gg-fd.$$ 
echo "  erori/defecte în Finder (ultimele 12 h): $(grep -c -E '^[0-9]{4}-' /tmp/gg-fd.$$); pe subsistem:categorie (primele 25):"
grep -o -E '\] \[[^]]+\]|^[0-9-]+ [0-9:.]+ +[EF]  Finder\[[0-9a-f:]+\] \[[^]]+\]' /tmp/gg-fd.$$ | grep -o '\[[a-zA-Z][^]]*\]$' | sort | uniq -c | sort -rn | head -25 | sed 's/^/    /'
echo "  mesaje lizibile cu rețea/Bonjour/NetFS/nwnode/sidebar (ultimele 12):"
grep -i -E 'network|bonjour|netfs|nwnode|sidebar|smb|browse' /tmp/gg-fd.$$ | grep -v 'compose failure' | tail -12 | cut -c1-230 | sed 's/^/    /'
rm -f /tmp/gg-fd.$$
SET
)
{
echo "GG_RETEA_FINDER start $(date '+%F %T')"
echo "=== 1: iMac: NetworkBrowser la pornirea sharedfilelistd (7 zile)"
log show --last 7d --style compact --predicate 'process == "sharedfilelistd" AND eventMessage CONTAINS "failed to load"' 2>/dev/null | grep -v -E '^(Timestamp|Filtering)' > /tmp/gg-sfl.$$
echo "  „failed to load” pe iMac: $(grep -c . /tmp/gg-sfl.$$) linii, din care NetworkBrowser: $(grep -c NetworkBrowser /tmp/gg-sfl.$$)"
grep NetworkBrowser /tmp/gg-sfl.$$ | tail -3 | cut -c1-200 | sed 's/^/    /'; grep -v NetworkBrowser /tmp/gg-sfl.$$ | tail -3 | cut -c1-200 | sed 's/^/    /'; rm -f /tmp/gg-sfl.$$
echo "  pornirea iMac-ului: $(sysctl -n kern.boottime | sed 's/.*} //')"
echo "=== 3b: iMac: Finder nativ (referința)"
bash -c "$SUBS"
. "$G/GG-RETEA/gg-macbook.sh" || { echo "STOP: lipsește GG-RETEA/gg-macbook.sh"; exit 1; }
gg_mb_gaseste "${1:-}" || { echo "STOP: MacBook-ul nu a fost găsit în rețea"; exit 1; }; TARGET="$GG_MB_TINTA"
ssh -o ControlMaster=yes -o ControlPath="$CP" -o ControlPersist=5m -o ConnectTimeout=30 "${GG_MB_SSHID[@]}" -fN "$TARGET" || { echo "STOP: SSH"; exit 1; }
echo "=== MacBook (prin SSH)"
perl -e 'alarm 300; exec @ARGV' ssh -o ControlPath="$CP" "${GG_MB_SSHID[@]}" "$TARGET" 'bash -s' <<REMOTE
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
echo "=== 2: listele care „nu se încarcă” au fișier?"
AR="\$HOME/Library/Application Support/com.apple.sharedfilelist/com.apple.LSSharedFileList.ApplicationRecentDocuments"
for n in com.apple.safari com.apple.mail com.apple.notes com.apple.diskutility com.apple.systempreferences com.apple.music com.apple.textedit com.apple.preview com.apple.dt.xcode; do
  f=\$(ls "\$AR" 2>/dev/null | grep -i -m1 "^\$n\.sfl"); echo "    \$n: \${f:-fără fișier}"; done
echo "=== 3: MacBook: apelurile refuzate de HAO în Finder și sharingd de la pornire"
for p in Finder sharingd; do pid=\$(pgrep -x \$p | head -1); st=\$(ps -o lstart= -p "\$pid" | sed 's/^ *//')
  a=\$(date -j -f '%a %b %d %T %Y' "\$st" '+%Y-%m-%d %H:%M:%S')
  log show --start "\$a" --style compact --predicate "processID == \$pid AND eventMessage CONTAINS \"hao\"" 2>/dev/null | grep -v -E '^(Timestamp|Filtering)' > /tmp/gg-hr.\$\$
  echo "  \$p pid \$pid (de la \$a): \$(grep -c . /tmp/gg-hr.\$\$) mesaje HAO, \$(grep -c -i refus /tmp/gg-hr.\$\$) refuzuri"
  grep -i refus /tmp/gg-hr.\$\$ | sed -E 's/^[0-9-]+ [0-9:.]+ +[A-Za-z]+ +[^ ]+ +//' | sed -E 's/0x[0-9a-f]+/0x…/g' | sort | uniq -c | sort -rn | head -15 | cut -c1-220 | sed 's/^/    /'
  rm -f /tmp/gg-hr.\$\$
done
echo "=== 3a: MacBook: Finder prin HAO"
$SUBS
REMOTE
ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1
echo "Raport: $OUT/raport.txt"
echo "GG_RETEA_FINDER_END $(date '+%F %T')"
} 2>&1 | tee "$OUT/raport.txt"

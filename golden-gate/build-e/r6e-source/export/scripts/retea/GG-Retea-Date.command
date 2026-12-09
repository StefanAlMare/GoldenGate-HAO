#!/bin/bash
# GG-Retea-Date r1 (09.12, problemă nouă: „Rețea” lipsește din bara laterală Finder pe MacBookPro9,1) — DOAR CITIRE.
# Pe MacBook nu se scrie, nu se oprește și nu se repornește nimic. O singură parolă (MacBook), prin SSH, fără sudo.
# Poate rula în paralel cu GG-S2-Construire (aceea lucrează doar pe iMac). Durată ~1 min.
#   1  sistemul și unde ține Finder lista din bara laterală (fișierele com.apple.sharedfilelist, copiate pe iMac pentru
#      decodare, și cheile Sidebar din preferințele Finder)
#   2  procesele care dau „Rețea”/„Computere Bonjour”: Finder, sharingd, sharedfilelistd, NetAuthAgent — rulează?
#      sub ce arhitectură? rulează prin HAO?
#   3  rapoartele de cădere din ultimele 3 zile ale acestor procese
#   4  descoperirea Bonjour din rețea (dns-sd, câte 4 s): SMB, AFP, informațiile dispozitivelor
#   5  jurnalul ultimelor 20 de minute al Finder/sharingd/sharedfilelistd, filtrat pe rețea/bara laterală
# Linia finală: GG_RETEA_DATE_END. Rezultatele: GG-ETAPA2/retea/date-<ora>/ (raport.txt + keep/).
set -u
G="$HOME/Desktop/Golden"; R="$G/GG-ETAPA2/retea"; S=$(date +%Y%m%d-%H%M%S); OUT="$R/date-$S"; CP="/tmp/gg-retea-%C"
mkdir -p "$OUT/keep" || { echo "STOP: nu pot crea $OUT"; exit 1; }
{
echo "GG_RETEA_DATE start $(date '+%F %T')"
. "$G/GG-RETEA/gg-macbook.sh" || { echo "STOP: lipsește GG-RETEA/gg-macbook.sh"; exit 1; }
gg_mb_gaseste "${1:-}" || { echo "STOP: MacBook-ul nu a fost găsit în rețea"; exit 1; }; TARGET="$GG_MB_TINTA"
SSH=(ssh -o ControlPath="$CP" -o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=20 "${GG_MB_SSHID[@]}" "$TARGET")
echo "=== conexiune MacBook (singura parolă)"
ssh -o ControlMaster=yes -o ControlPath="$CP" -o ControlPersist=10m -o ConnectTimeout=30 "${GG_MB_SSHID[@]}" -fN "$TARGET" || { echo "STOP: SSH"; exit 1; }
perl -e 'alarm 300; exec @ARGV' "${SSH[@]}" 'bash -s' <<'REMOTE'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
SF="$HOME/Library/Application Support/com.apple.sharedfilelist"
echo "=== 1: sistemul și lista din bara laterală"
echo "  $(sw_vers -productVersion) $(sw_vers -buildVersion) | $(sysctl -n hw.model) | $(uname -m)"
echo "  dosarul $SF:"
ls -la "$SF" 2>&1 | sed 's/^/    /'
ls -la "$SF/com.apple.LSSharedFileList.ApplicationRecentDocuments" 2>/dev/null | head -3 | sed 's/^/    /'
echo "  preferințele Finder (chei Sidebar/Network/Server/Bonjour):"
defaults read com.apple.finder 2>/dev/null | grep -i -E 'sidebar|network|server|bonjour|ShowHardDrives|ShowExternal|ShowRemovable|ShowMounted' | sed 's/^/    /'
defaults read com.apple.sidebarlists 2>&1 | head -5 | sed 's/^/    sidebarlists: /'
echo "=== 2: procesele"
for p in Finder sharingd sharedfilelistd NetAuthAgent NetAuthSysAgent netbiosd mDNSResponder; do
  pids=$(pgrep -x "$p" | tr '\n' ' ')
  if [ -z "$pids" ]; then echo "  $p: NU rulează"; continue; fi
  for pid in $pids; do
    exe=$(ps -o comm= -p "$pid" 2>/dev/null); user=$(ps -o user= -p "$pid" 2>/dev/null | tr -d ' ')
    start=$(ps -o lstart= -p "$pid" 2>/dev/null)
    arch=$(lipo -archs "$exe" 2>/dev/null)
    hao="?"; if [ "$user" = "$(id -un)" ]; then n=$(lsof -p "$pid" 2>/dev/null | grep -c -E '/usr/lib/hao|libhao'); [ "$n" -gt 0 ] && hao="DA ($n)" || hao="nu"; fi
    echo "  $p pid $pid ($user) pornit $start | fișier: $exe | arhitecturi: ${arch:-?} | prin HAO: $hao"
  done
done
echo "=== 3: căderi în ultimele 3 zile"
for d in "$HOME/Library/Logs/DiagnosticReports" /Library/Logs/DiagnosticReports; do
  find "$d" -maxdepth 1 -mtime -3 \( -iname 'Finder*' -o -iname 'sharingd*' -o -iname 'sharedfilelist*' -o -iname 'NetAuth*' -o -iname 'netbiosd*' -o -iname 'mDNSResponder*' -o -iname 'NetFS*' \) 2>/dev/null | sort | while IFS= read -r f; do
    echo "  $(basename "$f") ($(stat -f '%Sm' -t '%F %T' "$f"))"
    grep -o '"symbol":"[^"]*"' "$f" 2>/dev/null | head -6 | cut -d'"' -f4 | tr '\n' ' ' | cut -c1-220 | sed 's/^/      /'; echo
  done
done
echo "  (sfârșitul listei)"
echo "=== 4: Bonjour în rețea (câte 4 s)"
for s in _smb._tcp _afpovertcp._tcp _device-info._tcp; do
  f=$(mktemp /tmp/ggr.XXXXXX); dns-sd -B "$s" local. > "$f" 2>&1 & p=$!; sleep 4; kill $p 2>/dev/null; wait $p 2>/dev/null
  echo "  $s: $(grep -c ' Add ' "$f") anunțuri"; grep ' Add ' "$f" | awk '{for(i=7;i<=NF;i++) printf "%s ", $i; print ""}' | sort -u | head -8 | sed 's/^/    /'
  rm -f "$f"
done
echo "=== 5: jurnalul ultimelor 20 de minute (Finder, sharingd, sharedfilelistd)"
log show --last 20m --style compact --predicate '(process == "Finder" OR process == "sharingd" OR process == "sharedfilelistd") AND (eventMessage CONTAINS[c] "network" OR eventMessage CONTAINS[c] "sidebar" OR eventMessage CONTAINS[c] "bonjour" OR eventMessage CONTAINS[c] "browser" OR eventMessage CONTAINS[c] "NetFS" OR messageType == 16 OR messageType == 17)' 2>/dev/null | tail -40 | cut -c1-240 | sed 's/^/  /'
REMOTE
echo "=== copiez fișierele listei laterale pe iMac (doar citire pe MacBook)"
"${SSH[@]}" 'cd "$HOME/Library/Application Support/com.apple.sharedfilelist" 2>/dev/null && tar cf - *.sfl* 2>/dev/null' | tar xf - -C "$OUT/keep" 2>&1 | head -3
ls -la "$OUT/keep" | sed 's/^/  /'
ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1
echo "Raport: $OUT/raport.txt"
echo "GG_RETEA_DATE_END $(date '+%F %T')"
} 2>&1 | tee "$OUT/raport.txt"

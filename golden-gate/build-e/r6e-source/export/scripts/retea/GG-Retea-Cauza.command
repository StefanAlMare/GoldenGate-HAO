#!/bin/bash
# GG-Retea-Cauza r1 (09.12, GG-ISS-054) — DOAR CITIRE. O singură parolă (MacBook), fără sudo, ~1 min.
# Comparația din 16:27 a găsit cauza imediată: pe MacBook, sharedfilelistd (nativ x86_64, fără HAO) scrie la fiecare
# pornire „SharedFileList com.apple.LSSharedFileList.NetworkBrowser failed to load”, iar „Rețea” din Locații vine din
# această listă. Pe iMac (Tahoe 26.7.3) eroarea nu apare. Comanda aceasta citește DE CE nu se încarcă:
#   1  tot ce a scris sharedfilelistd în cele 25 s dinaintea ultimului eșec (eroarea exactă: arhitectură, clasă,
#      selector, fișier lipsă)
#   2  componentele listei pe disc: ce plugin/bundle/framework numește sharedfilelistd și ce felii are fiecare
#   3  aceleași componente pe iMac (referința Tahoe)
# Linia finală: GG_RETEA_CAUZA_END. Rezultatele: GG-ETAPA2/retea/cauza-<ora>/raport.txt.
set -u
G="$HOME/Desktop/Golden"; R="$G/GG-ETAPA2/retea"; S=$(date +%Y%m%d-%H%M%S); OUT="$R/cauza-$S"; CP="/tmp/gg-retcz-%C"
mkdir -p "$OUT" || { echo "STOP: nu pot crea $OUT"; exit 1; }
COMP=$(cat <<'SET'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
echo "  sistem: $(sw_vers -productVersion) $(sw_vers -buildVersion) | $(sysctl -n hw.model)"
B=/System/Library/CoreServices/sharedfilelistd
echo "  sharedfilelistd: $(lipo -archs $B 2>&1) | $(shasum -a 256 $B | cut -c1-16)"
echo "  ce numește sharedfilelistd (șiruri):"
strings -a $B 2>/dev/null | grep -i -E 'networkbrowser|plugin|\.bundle|\.sfl|PlugIns|nwnode|Bonjour' | sort -u | head -30 | sed 's/^/    /'
echo "  bibliotecile lui sharedfilelistd:"; otool -L $B 2>/dev/null | tail -n +2 | sed 's/^/   /' | head -30
echo "  componente pe disc (nume cu NetworkBrowser / SharedFileList / sfl / NetFS / NetAuth):"
for d in /System/Library/CoreServices /System/Library/PrivateFrameworks /System/Library/Frameworks /System/Library/Frameworks/CoreServices.framework/Versions/A/Frameworks /usr/libexec; do
  find "$d" -maxdepth 3 \( -iname '*NetworkBrowser*' -o -iname '*SharedFileList*' -o -iname '*.sflplugin' -o -iname '*NetFS*' -o -iname 'NetAuth*' \) 2>/dev/null
done | sort -u | while IFS= read -r f; do
  x=""; [ -d "$f" ] && x=$(find "$f" -maxdepth 4 -type f -perm -u+x 2>/dev/null | head -1) || x="$f"
  a=$( [ -n "$x" ] && lipo -archs "$x" 2>/dev/null ); echo "    $f | ${x:+exec $(basename "$x")} ${a:-(fără executabil pe disc / în cache)}"
  [ -d "$f" ] && find "$f" -maxdepth 4 \( -name '*.plist' -o -name '*.sflplugin' -o -name 'PlugIns' \) 2>/dev/null | head -4 | sed 's/^/        /'
done
SET
)
{
echo "GG_RETEA_CAUZA start $(date '+%F %T')"
. "$G/GG-RETEA/gg-macbook.sh" || { echo "STOP: lipsește GG-RETEA/gg-macbook.sh"; exit 1; }
gg_mb_gaseste "${1:-}" || { echo "STOP: MacBook-ul nu a fost găsit în rețea"; exit 1; }; TARGET="$GG_MB_TINTA"
ssh -o ControlMaster=yes -o ControlPath="$CP" -o ControlPersist=5m -o ConnectTimeout=30 "${GG_MB_SSHID[@]}" -fN "$TARGET" || { echo "STOP: SSH"; exit 1; }
echo "=== MacBook (macOS 27, prin SSH)"
perl -e 'alarm 240; exec @ARGV' ssh -o ControlPath="$CP" "${GG_MB_SSHID[@]}" "$TARGET" 'bash -s' <<REMOTE
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
echo "=== 1: ultimul eșec NetworkBrowser și ce l-a precedat"
L=\$(log show --last 30h --style compact --predicate 'process == "sharedfilelistd" AND eventMessage CONTAINS "NetworkBrowser"' 2>/dev/null | grep -v -E '^(Timestamp|Filtering)' | tail -1)
echo "  ultimul: \$L" | cut -c1-230
T=\$(printf '%s' "\$L" | cut -c1-19); P=\$(printf '%s' "\$L" | sed -n 's/.*sharedfilelistd\[\([0-9]*\):.*/\1/p')
if [ -n "\$T" ] && [ -n "\$P" ]; then
  a=\$(date -j -v-25S -f '%Y-%m-%d %H:%M:%S' "\$T" '+%Y-%m-%d %H:%M:%S'); b=\$(date -j -v+3S -f '%Y-%m-%d %H:%M:%S' "\$T" '+%Y-%m-%d %H:%M:%S')
  echo "  tot ce a scris sharedfilelistd pid \$P între \$a și \$b:"
  log show --start "\$a" --end "\$b" --style compact --info --debug --predicate "processID == \$P" 2>/dev/null | grep -v -E '^(Timestamp|Filtering)' | cut -c1-260 | tail -70 | sed 's/^/    /'
fi
echo "  alte mesaje sharedfilelistd cu 'load'/'plugin'/'class'/'selector'/'architecture' (30 h):"
log show --last 30h --style compact --predicate 'process == "sharedfilelistd" AND (eventMessage CONTAINS[c] "plugin" OR eventMessage CONTAINS[c] "failed to load" OR eventMessage CONTAINS[c] "class" OR eventMessage CONTAINS[c] "selector" OR eventMessage CONTAINS[c] "architecture" OR eventMessage CONTAINS[c] "dlopen")' 2>/dev/null | grep -v -E '^(Timestamp|Filtering)' | sed -E 's/^[0-9-]+ [0-9:.]+ +//' | sort | uniq -c | sort -rn | head -20 | cut -c1-230 | sed 's/^/    /'
echo "  imaginile încărcate acum în sharedfilelistd (fără cele din cache):"
lsof -p \$(pgrep -x sharedfilelistd | head -1) 2>/dev/null | awk '\$4=="txt"{print \$NF}' | sort -u | head -30 | sed 's/^/    /'
echo "=== 2: componentele listei pe MacBook"
$COMP
REMOTE
ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1
echo "=== 3: aceleași componente pe iMac (referința Tahoe, local)"
bash -c "$COMP"
echo "Raport: $OUT/raport.txt"
echo "GG_RETEA_CAUZA_END $(date '+%F %T')"
} 2>&1 | tee "$OUT/raport.txt"

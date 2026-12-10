#!/bin/bash
# GG-Xcode-Referinte-Diag r1 (10.12.2026) — DOAR CITIRE pe MacBook (fără sudo, nimic modificat).
# Înainte de mutarea Xcode-ului real (/Applications/Xcode-27.2.app) în afara Aplicațiilor: TOATE locurile care îi conțin calea,
# ca mutarea să le actualizeze pe toate. Copiază pe iMac (în dosarul raportului) fișierele text ale lansatorului care o conțin.
# Linia finală: GG_XCODE_REFERINTE=GATA dosar=…
set -u
G="$HOME/Desktop/Golden"; R="$G/GG-ETAPA2"; S=$(date +%Y%m%d-%H%M%S); D="$R/rapoarte/Xcode-Referinte-$S"; mkdir -p "$D/fisiere" || exit 1
OUT="$D/raport.txt"; CP="/tmp/gg-xr-%C"; T="${1:-}"
. "$G/GG-RETEA/gg-macbook.sh" || { echo "STOP: lipsește ~/Desktop/Golden/GG-RETEA/gg-macbook.sh"; exit 1; }; GG_MB_ORA=0
exec > >(tee "$OUT") 2>&1
echo "GG_XCODE_REFERINTE r1 start $(date '+%F %T')"
gg_mb_gaseste "$T" || { echo "GG_XCODE_REFERINTE=STOP (MacBook negăsit)"; exit 1; }; T=$GG_MB_TINTA
SSH=(ssh -o ConnectTimeout=30 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=10m "${GG_MB_SSHID[@]}" "$T")
"${SSH[@]}" true || { echo "STOP: MacBook-ul nu răspunde prin SSH la $T"; exit 1; }
gg_mb_noteaza "$("${SSH[@]}" 'scutil --get LocalHostName' 2>/dev/null)"
perl -e 'alarm 900; exec @ARGV' "${SSH[@]}" 'bash -s' > "$D/lista.txt" <<'REMOTE'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
X=/Applications/Xcode-27.2.app; A=/Applications/Xcode.app; L="$HOME/Library/Application Support/GoldenGate"
echo "=== 1: setări"
echo "xcode-select: $(xcode-select -p 2>&1)"
echo "DEVELOPER_DIR în launchctl: $(launchctl getenv DEVELOPER_DIR 2>/dev/null)"
for k in SWBBUILDSERVICE_PATH XCBBUILDSERVICE_PATH; do echo "$k în launchctl: $(launchctl getenv $k 2>/dev/null)"; done
defaults read com.apple.dt.Xcode 2>/dev/null | grep -n 'Xcode-27.2' | head -5 | sed 's/^/com.apple.dt.Xcode: /'
echo "=== 2: lansatorul $A — fișiere care conțin calea (text și binare)"
grep -r -l -a 'Xcode-27\.2' "$A" 2>/dev/null | while read -r f; do echo "REF $(file -b "$f" | cut -c1-40) | $f"; done
echo "=== 3: proiecția și dosarul GoldenGate"
ls -la "$L/Xcode-Locations" 2>/dev/null
for v in "$L/Xcode-Locations"/*/Xcode.app; do echo "--- $v"; ls -la "$v/Contents" 2>/dev/null | head -20
  find "$v" -maxdepth 4 -type l -exec sh -c 'printf "LNK %s -> %s\n" "$1" "$(readlink "$1")"' _ {} \; 2>/dev/null | grep 'Xcode-27' | head -20
  echo "    legături spre Xcode-27.2 (toate adâncimile): $(find "$v" -type l -lname '*Xcode-27.2*' 2>/dev/null | wc -l | tr -d ' ')"
done
grep -r -l -a --exclude-dir=Xcode.app 'Xcode-27\.2' "$L" 2>/dev/null | head -20 | sed 's/^/REF /'
echo "=== 4: agenți de login, unelte GoldenGate, ~/Developer"
grep -l 'Xcode-27\.2' "$HOME/Library/LaunchAgents"/*.plist 2>/dev/null | sed 's/^/REF /'
for f in "$HOME/Library/LaunchAgents"/ro.goldengate*.plist; do [ -f "$f" ] && { echo "--- $f"; plutil -p "$f" 2>/dev/null | head -30; }; done
grep -r -l -a 'Xcode-27\.2' "$HOME/Developer/GoldenGateToolchain" 2>/dev/null | head -10 | sed 's/^/REF /'
grep -l -a 'Xcode-27\.2' /usr/local/bin/* /opt/local/bin/* 2>/dev/null | head -10 | sed 's/^/REF /'
echo "=== 5: legături simbolice din sistem spre Xcode-27.2 (Data, fără volumul sigilat)"
find /Applications /Library/Developer "$HOME/Library/Developer" -maxdepth 4 -type l -lname '*Xcode-27.2*' 2>/dev/null | head -20 | sed 's/^/LNK /'
echo "=== 6: procese care rulează acum din Xcode-27.2"
ps -axo pid,command | grep 'Xcode-27\.2' | grep -v grep | cut -c1-160 | head
REMOTE
cat "$D/lista.txt"
# fișierele text ale lansatorului care conțin calea, aduse pe iMac pentru citire
grep '^REF ' "$D/lista.txt" | grep -i -E 'text|script|xml|ascii|utf-8|json' | sed 's/^REF [^|]*| //' | while IFS= read -r f; do
  scp -q -o ControlPath="$CP" "${GG_MB_SSHID[@]}" "$T:$f" "$D/fisiere/$(echo "$f" | tr '/ ' '__')" 2>/dev/null; done
grep '^REF /' "$D/lista.txt" | sed 's/^REF //' | while IFS= read -r f; do
  scp -q -o ControlPath="$CP" "${GG_MB_SSHID[@]}" "$T:$f" "$D/fisiere/$(echo "$f" | tr '/ ' '__')" 2>/dev/null; done
echo "fișiere aduse: $(ls "$D/fisiere" | wc -l | tr -d ' ')"
echo "GG_XCODE_REFERINTE=GATA dosar=$D"
ssh -O exit -o ControlPath="$CP" "$T" >/dev/null 2>&1

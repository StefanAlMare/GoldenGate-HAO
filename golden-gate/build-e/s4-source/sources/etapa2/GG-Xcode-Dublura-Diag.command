#!/bin/bash
# GG-Xcode-Dublura-Diag r1 (10.12.2026) — DOAR CITIRE pe MacBook (fără sudo, nimic modificat, nimic șters).
# Alex vede în „Aplicații” din Dock două intrări: „Xcode” și „Xcode 27.2”; în folderul Aplicații din Finder doar „Xcode”.
# Proba arată ce este fiecare: unde e pachetul, ce arhitecturi are, dacă e ascuns, ce pornește lansatorul,
# ce are LaunchServices înregistrat sub com.apple.dt.Xcode și ce plăci are Dock-ul.
# Linia finală: GG_XCODE_DUBLURA=GATA dosar=…  (date, nu verdict).
set -u
G="$HOME/Desktop/Golden"; R="$G/GG-ETAPA2"; S=$(date +%Y%m%d-%H%M%S); D="$R/rapoarte/Xcode-Dublura-$S"; mkdir -p "$D" || exit 1
OUT="$D/raport.txt"; CP="/tmp/gg-xd-%C"; T="${1:-}"
. "$G/GG-RETEA/gg-macbook.sh" || { echo "STOP: lipsește ~/Desktop/Golden/GG-RETEA/gg-macbook.sh"; exit 1; }; GG_MB_ORA=0
exec > >(tee "$OUT") 2>&1
echo "GG_XCODE_DUBLURA r1 start $(date '+%F %T')"
gg_mb_gaseste "$T" || { echo "GG_XCODE_DUBLURA=STOP (MacBook negăsit)"; exit 1; }; T=$GG_MB_TINTA
SSH=(ssh -o ConnectTimeout=30 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=5m "${GG_MB_SSHID[@]}" "$T")
"${SSH[@]}" true || { echo "STOP: MacBook-ul nu răspunde prin SSH la $T"; exit 1; }
gg_mb_noteaza "$("${SSH[@]}" 'scutil --get LocalHostName' 2>/dev/null)"
perl -e 'alarm 300; exec @ARGV' "${SSH[@]}" 'bash -s' <<'REMOTE'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
echo "=== 1: pachetele Xcode din /Applications și ~/Applications (inclusiv ascunse)"
for d in /Applications "$HOME/Applications"; do [ -d "$d" ] && ls -ldO "$d"/Xcode* "$d"/.Xcode* 2>/dev/null; done
for a in /Applications/Xcode*.app "$HOME/Applications"/Xcode*.app; do [ -d "$a" ] || continue
  ex=$(defaults read "$a/Contents/Info" CFBundleExecutable 2>/dev/null)
  echo "--- $a"
  echo "    id=$(defaults read "$a/Contents/Info" CFBundleIdentifier 2>/dev/null) nume=$(defaults read "$a/Contents/Info" CFBundleName 2>/dev/null) afișat=$(defaults read "$a/Contents/Info" CFBundleDisplayName 2>/dev/null) versiune=$(defaults read "$a/Contents/Info" CFBundleShortVersionString 2>/dev/null)"
  echo "    executabil=$ex arhitecturi=[$(lipo -archs "$a/Contents/MacOS/$ex" 2>/dev/null)] tip=$(file -b "$a/Contents/MacOS/$ex" 2>/dev/null | cut -c1-80) mărime=$(du -sh "$a" 2>/dev/null | cut -f1)"
  echo "    legătură simbolică: $( [ -L "$a" ] && readlink "$a" || echo nu)  ascuns(flag): $(ls -ldO "$a" | grep -q hidden && echo da || echo nu)"
  grep -a -o -E '/Applications/Xcode[^"<> ]*\.app' "$a/Contents/MacOS/$ex" 2>/dev/null | sort -u | head -3 | sed 's/^/    referă: /'
done
echo "=== 2: ce înregistrează LaunchServices pentru com.apple.dt.Xcode"
LSR=/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister
"$LSR" -dump 2>/dev/null | awk '/^path:/{p=$0} /^identifier:/{ if ($0 ~ /com\.apple\.dt\.Xcode$/) print p }' | sort -u | head -10
echo "=== 3: plăcile Dock-ului care conțin Xcode"
defaults read com.apple.dock persistent-apps 2>/dev/null | grep -E '"_CFURLString"|file-label' | grep -i -B1 -A1 xcode | head -12
defaults read com.apple.dock persistent-others 2>/dev/null | grep -E '"_CFURLString"|file-label' | head -12
echo "=== 4: lansatorul GoldenGate și proiecția Locations"
ls -d "$HOME/Library/Application Support/GoldenGate/Xcode-Locations"/*/Xcode.app 2>/dev/null
ls "$HOME/Library/LaunchAgents" 2>/dev/null | grep -i -E 'xcode|goldengate'
REMOTE
echo "GG_XCODE_DUBLURA=GATA dosar=$D"
ssh -O exit -o ControlPath="$CP" "$T" >/dev/null 2>&1

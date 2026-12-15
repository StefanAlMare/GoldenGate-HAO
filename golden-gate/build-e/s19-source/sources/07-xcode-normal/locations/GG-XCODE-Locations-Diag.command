#!/bin/bash
# GG-XCODE-Locations-Diag r1 (15.12.2026 20:58) — Xcode → Settings → Locations → Command Line Tools: câmpul gol, „determining”, fără cale;
#   alegerea „Xcode 27.2” cere parola, dar nu rămâne. Pe 05.12 câmpul arăta „Xcode 27.2 (27B52)”, prin lansatorul GoldenGate
#   (pornea Xcode cu jurnalul ajutorului xcode-select: -IDEXcodeSelectHelperLogToFile), arhivat de normalizare pe 15.12 20:14.
# DOAR CITIRE: fără sudo, fără mutări, fără schimbarea lui xcode-select. Nu pornește Xcode.
#   1 starea lui xcode-select (calea activă, legătura /var/db/xcode_select_link și ora ei)
#   2 xcrun cu calea activă și xcrun cu DEVELOPER_DIR = Xcode (fără să schimbe nimic): ar merge uneltele dacă s-ar alege Xcode?
#   3 ajutorul Xcode pentru xcode-select (unde e, ce arhitectură are, ce job launchd), rapoartele de cădere din ultimele 3 ore
#   4 jurnalul sistemului din ultimele 60 min pentru xcode-select (încercarea lui Alex cu parola)
#   5 ce făcea lansatorul arhivat pentru Locations (prepare.py din arhivă, copiat ca text)
# Linia finală: GG_XCODE_LOCATIONS_DIAG=GATA. Raport: ~/Desktop/Golden/GG-ETAPA2/rapoarte/Xcode-Locations-Diag-<ora>.txt (+ dosarul lui)
set -u
G="$HOME/Desktop/Golden"; R="$G/GG-ETAPA2"; mkdir -p "$R/rapoarte"; T="${1:-}"
S=$(date +%Y%m%d-%H%M%S); OUT="$R/rapoarte/Xcode-Locations-Diag-$S.txt"; D="$R/rapoarte/Xcode-Locations-Diag-$S"; mkdir -p "$D"
DP=$(pgrep -f 'GG-S1[0-9]-[A-Za-z]+\.command|GG-SPM-R[0-9]\.command|GG-CFID-[A-Za-z0-9-]+\.command|GG-K1[a-z]-[A-Za-z]+\.command|GG-L1[0-9]-[A-Za-z0-9]+\.command|GG-Xcode-Mutare|GG-XCODE-NORMAL-[A-Za-z]+\.command' | tr '\n' ' ')
[ -z "${DP// /}" ] || { echo "STOP: altă comandă GG rulează încă pe iMac (pid $DP); las-o să termine, apoi pornește din nou"; exit 1; }
. "$G/GG-RETEA/gg-macbook.sh" || { echo "STOP: lipsește ~/Desktop/Golden/GG-RETEA/gg-macbook.sh"; exit 1; }; GG_MB_ORA=0
CP="/tmp/gg-xl-%C"
r(){ perl -e 'alarm shift; exec @ARGV' "$1" "${SSH[@]}" "export PATH=/usr/bin:/bin:/usr/sbin:/sbin; $2" 2>/dev/null; }
rb(){ perl -e 'alarm shift; exec @ARGV' "$1" "${SSH[@]}" "export PATH=/usr/bin:/bin:/usr/sbin:/sbin; /bin/bash -s" 2>/dev/null <<< "$2"; }
fin(){ echo "Raport: $OUT"; echo "GG_XL_END $(date '+%F %T')"; echo "Spune-mi „gata Locations”."; ssh -O exit -o ControlPath="$CP" "$T" >/dev/null 2>&1
  exec >/dev/null 2>&1; i=0
  if [ -n "${OP:-}" ]; then while kill -0 "$OP" 2>/dev/null && [ $i -lt 150 ]; do sleep 0.1; i=$((i+1)); done; else sleep 3; fi; }
exec > >(while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done | tee "$OUT") 2>&1
OP=$!
echo "GG-XCODE-Locations-Diag r1 start $(date '+%F %T') (≈3–5 min; doar citire)"
gg_mb_gaseste "$T" || { echo "GG_XL_END (MacBook negăsit)"; exit 1; }; T=$GG_MB_TINTA
SSH=(ssh -o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=20 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=30m "${GG_MB_SSHID[@]}" "$T")
echo "-- parola MacBook, dacă o cere (o singură dată)"
r 300 'echo GG_SSH_OK' < /dev/null | grep -q GG_SSH_OK || { echo "STOP: SSH la MacBook nu a mers"; fin; exit 1; }

read -r -d '' DIAG <<'EOF'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
X=/Applications/Xcode.app; XD="$X/Contents/Developer"; CLT=/Library/Developer/CommandLineTools
GGD="$HOME/Library/Application Support/GoldenGate"
t(){ perl -e 'alarm shift; exec @ARGV' "$@"; }
echo "@@ === 1: xcode-select"
echo "@@MODEL $(sysctl -n hw.model) $(sw_vers -buildVersion) acum $(date '+%F %T')"
echo "@@XSEL $(xcode-select -p 2>&1)"
echo "@@XLINK $(ls -l /var/db/xcode_select_link 2>&1 | sed 's/^[^ ]* *[^ ]* *[^ ]* *[^ ]* *[^ ]* *//')"
echo "@@XLINKT $(stat -f '%Sm' /var/db/xcode_select_link 2>&1)"
echo "@@ENVDEV ${DEVELOPER_DIR:-nesetat}"
echo "@@XAPP $(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' $X/Contents/Info.plist 2>&1) $(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' $X/Contents/Info.plist 2>&1)"
echo "@@XLIBXCRUN $(file -b $XD/usr/lib/libxcrun.dylib 2>&1 | tr '\n' ' ' | cut -c1-160)"
echo "@@CLTLIBXCRUN $(file -b $CLT/usr/lib/libxcrun.dylib 2>&1 | tr '\n' ' ' | cut -c1-160)"
echo "@@ === 2: xcrun (fără schimbări; DEVELOPER_DIR doar pentru o comandă)"
for c in "--find clang" "--show-sdk-path" "--find swift"; do
  o=$(t 60 xcrun $c 2>&1 | tail -2 | tr '\n' ' '); echo "@@XCRUN_ACTIV [$c] $o"
done
for c in "--find clang" "--show-sdk-path" "--find swift" "--find xcodebuild"; do
  o=$(DEVELOPER_DIR="$XD" t 90 xcrun $c 2>&1 | tail -2 | tr '\n' ' '); echo "@@XCRUN_XCODE [$c] $o"
done
o=$(DEVELOPER_DIR="$XD" t 120 xcrun clang --version 2>&1 | head -2 | tr '\n' ' '); echo "@@XCRUN_XCODE [clang --version] $o"
o=$(DEVELOPER_DIR="$XD" t 120 xcodebuild -version 2>&1 | head -3 | tr '\n' ' '); echo "@@XCODEBUILD_XCODE $o"
o=$(t 60 /usr/bin/clang --version 2>&1 | head -1); echo "@@CLANG_ACTIV $o"
echo "@@ === 3: ajutorul Xcode pentru xcode-select"
t 240 find $X/Contents \( -path "$XD/Platforms" -o -path "$XD/Toolchains" -o -path "$XD/usr" -o -name '*.lproj' -o -name Headers -o -name Modules \) -prune -o -maxdepth 8 \( -iname '*select*' -o -iname '*Helper*' \) -print 2>/dev/null | grep -v -E '\.(png|tiff|nib|car|strings|json|plist|swiftmodule|swiftinterface|tbd|h)$' | head -40 | while read -r f; do
  if [ -f "$f" ] && [ -x "$f" ]; then echo "@@HELPER $f :: $(file -b "$f" 2>&1 | tr '\n' ' ' | cut -c1-120)"; else echo "@@HELPERDIR $f"; fi
done
ls -la /Library/PrivilegedHelperTools 2>&1 | sed 's/^/@@PHT /'
launchctl print system 2>/dev/null | grep -i -E 'xcode|dt\.|select' | head -15 | sed 's/^/@@LCSYS /'
launchctl print gui/$(id -u) 2>/dev/null | grep -i -E 'xcode|dt\.|select' | head -15 | sed 's/^/@@LCGUI /'
find "$HOME/Library/Logs/DiagnosticReports" /Library/Logs/DiagnosticReports -maxdepth 1 -type f -mmin -180 2>/dev/null | grep -i -E 'select|helper|xcrun|xcode|hao' | head -20 | sed 's/^/@@CRASH /'
defaults read com.apple.dt.Xcode 2>/dev/null | grep -i -E 'select|DeveloperDir|Locations|commandline' | head -15 | sed 's/^/@@XPREF /'
ps -axo pid=,user=,command= | grep -i -E 'Xcode|select' | grep -v -E 'grep|bash -s' | cut -c1-200 | sed 's/^/@@PS /'
echo "@@ === 4: jurnalul sistemului, ultimele 60 min (xcode-select)"
t 240 log show --last 60m --style compact --predicate 'process CONTAINS[c] "xcode-select" OR process CONTAINS[c] "XcodeSelect" OR eventMessage CONTAINS[c] "xcode-select" OR eventMessage CONTAINS[c] "xcode_select" OR eventMessage CONTAINS[c] "XcodeSelect" OR (process == "authd" AND eventMessage CONTAINS[c] "xcode") OR (process == "Xcode" AND eventMessage CONTAINS[c] "developer dir")' 2>&1 | tail -60 | cut -c1-260 | sed 's/^/@@LOG /'
echo "@@ === 5: lansatorul arhivat"
A=$(ls -d "$GGD"/Arhiva-ocoliri-Xcode-*/Xcode-lansator.app.arhiva 2>/dev/null | tail -1); echo "@@ARH $A"
J=$(ls -d "$GGD"/Arhiva-ocoliri-Xcode-* 2>/dev/null | tail -1)
[ -n "$J" ] && head -40 "$J/jurnal.tsv" 2>/dev/null | cut -c1-240 | sed 's/^/@@JURNAL /'
if [ -n "$A" ]; then
  ls -la "$A/Contents/MacOS" "$A/Contents/Resources/GoldenGate" 2>&1 | sed 's/^/@@ARHLS /'
  plutil -p "$A/Contents/Info.plist" 2>&1 | grep -i -E -A6 'LSEnvironment|CFBundleExecutable|DEVELOPER' | head -30 | sed 's/^/@@ARHPLIST /'
  for m in "$A"/Contents/MacOS/*; do
    case "$(file -b "$m" 2>/dev/null)" in *text*) grep -n -i -E 'select|DEVELOPER_DIR|Locations|xcrun|IDE|exec|open ' "$m" | cut -c1-220 | head -40 | sed 's/^/@@ARHMAIN /';; esac
  done
  grep -n -i -E 'select|DEVELOPER_DIR|Locations|xcrun|environ|setenv|argv|IDE' "$A/Contents/Resources/GoldenGate/prepare.py" 2>/dev/null | cut -c1-220 | head -80 | sed 's/^/@@PREP /'
  echo "@@PREPARE_BEGIN"; cat "$A/Contents/Resources/GoldenGate/prepare.py" 2>/dev/null; echo; echo "@@PREPARE_END"
fi
S=$(ls -d "$GGD"/Arhiva-ocoliri-Xcode-*/Xcode-Locations 2>/dev/null | tail -1)
[ -n "$S" ] && find "$S" -maxdepth 2 2>/dev/null | head -30 | sed 's/^/@@PROIECTIE /'
[ -n "$S" ] && ls -t "$S"/Sessions/*/Select* 2>/dev/null | head -3 | while read -r f; do echo "@@SELLOG $f"; tail -25 "$f" | cut -c1-240 | sed 's/^/@@SELLOGL /'; done
echo "@@DIAG_END"
EOF
echo "=== citire pe MacBook (doar citire, ≈3–5 min)"
rb 900 "$DIAG" < /dev/null > "$D/diag.txt"
grep -q '^@@DIAG_END' "$D/diag.txt" && echo "INFO  citirea s-a terminat" || echo "INFO  citirea NU s-a terminat complet (vezi $D/diag.txt)"
sed -n '/^@@PREPARE_BEGIN$/,/^@@PREPARE_END$/p' "$D/diag.txt" | sed '1d;$d' > "$D/prepare.py"
sed '/^@@PREPARE_BEGIN$/,/^@@PREPARE_END$/d' "$D/diag.txt" | grep '^@@' | sed 's/^@@//' | grep -v '^DIAG_END'
echo "INFO  prepare.py din lansatorul arhivat: $(wc -l < "$D/prepare.py" | tr -d ' ') linii ($D/prepare.py)"
echo "GG_XCODE_LOCATIONS_DIAG=GATA"
fin

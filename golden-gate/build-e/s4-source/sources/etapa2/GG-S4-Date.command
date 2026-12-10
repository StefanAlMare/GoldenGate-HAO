#!/bin/bash
# GG-S4-Date r3 (10.12.2026) — date pentru reparațiile S4 rămase, DOAR CITIRE pe MacBook (fără sudo, fără instalare).
# Parola MacBook-ului: o singură dată, pentru SSH. Pe MacBook se scrie doar în ~/Developer/GG-S4D (șters la sfârșit).
#   pas 1  GG-ISS-062 symptomsd: ce selector cere -[WiFiShim networkProfileAttributes] (dezasamblare lldb, SymptomEvaluator
#          x86_64 din cache-ul MacBook-ului)
#   pas 2  GG-ISS-056 sharingd (AirDrop iMac → MacBook): jurnalul unificat al pid 536 în jurul căderii 17:59:19
#   pas 3  GG-ISS-063 logd_reporter: jurnalul pid 6979 în jurul căderii 17:31:35
# r2: lldb din CLT nu pornește pe MacBook (Python-ul lui lipsește) ⇒ pasul 1 folosește gg_wifisel (compilat pe iMac, x86_64 nativ,
#   doar citire: decodează selectorii din codul metodei); jurnalele arată și erorile lui `log show` (r1: 0 linii fără motiv).
# r3: calea SymptomEvaluator luată din otool -L /usr/libexec/symptomsd; /usr/bin/log (în zsh, `log` e o comandă internă).
# Linia finală: GG_S4_DATE=GATA dosar=…  (date, nu verdict).
set -u
G="$HOME/Desktop/Golden"; R="$G/GG-ETAPA2"; S=$(date +%Y%m%d-%H%M%S); D="$R/rapoarte/S4-Date-$S"; mkdir -p "$D" || exit 1
OUT="$D/raport.txt"; CP="/tmp/gg-s4d-%C"; T="${1:-}"
. "$G/GG-RETEA/gg-macbook.sh" || { echo "STOP: lipsește ~/Desktop/Golden/GG-RETEA/gg-macbook.sh"; exit 1; }; GG_MB_ORA=0
exec > >(while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done | tee "$OUT") 2>&1
echo "GG_S4_DATE r3 start $(date '+%F %T') dosar: $D"
gg_mb_gaseste "$T" || { echo "GG_S4_DATE=STOP (MacBook negăsit)"; exit 1; }; T=$GG_MB_TINTA
SSH=(ssh -o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=20 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=20m "${GG_MB_SSHID[@]}" "$T")
r(){ perl -e 'alarm shift; exec @ARGV' "$1" "${SSH[@]}" "export PATH=/usr/bin:/bin:/usr/sbin:/sbin; $2" 2>&1; }
echo "țintă $T"
"${SSH[@]}" true || { echo "STOP: MacBook-ul nu răspunde prin SSH la $T"; exit 1; }
gg_mb_noteaza "$(r 20 'scutil --get LocalHostName')"
r 20 'rm -rf ~/Developer/GG-S4D; mkdir -p ~/Developer/GG-S4D' >/dev/null
echo "  macOS $(r 20 'sw_vers -buildVersion'); lldb: $(r 30 'xcrun --find lldb 2>/dev/null || which lldb')"

echo "=== pas 1: symptomsd / CoreWiFi (GG-ISS-062)"
cc=$(xcrun --find clang 2>/dev/null); sdk=/Applications/Xcode.app/Contents/Developer/Platforms/MacOSX.platform/Developer/SDKs/MacOSX26.5.sdk
[ -d "$sdk" ] || sdk=$(xcrun --sdk macosx --show-sdk-path 2>/dev/null)
SRC="$G/GG-ETAPA2/tools/gg_wifisel.m"
[ "$(shasum -a 256 "$SRC" 2>/dev/null | cut -c1-8)" = 4ffc27d8 ] || { echo "STOP: $SRC lipsește sau alt sha"; exit 1; }
"$cc" -arch x86_64 -isysroot "$sdk" -mmacosx-version-min=13.0 -O1 -fobjc-arc "$SRC" -framework Foundation -lobjc -o "$D/gg_wifisel" 2>"$D/c.log" \
  && codesign -f -s - "$D/gg_wifisel" >/dev/null 2>&1 || { tail -8 "$D/c.log"; echo "STOP: gg_wifisel nu se compilează"; exit 1; }
scp -q -o ControlPath="$CP" "${GG_MB_SSHID[@]}" "$D/gg_wifisel" "$T:Developer/GG-S4D/gg_wifisel" || { echo "STOP: copierea pe MacBook"; exit 1; }
SE=$(r 30 "otool -L /usr/libexec/symptomsd | awk '/SymptomEvaluator/{print \$1; exit}'")
echo "  SymptomEvaluator: ${SE:-negăsit în otool -L}"
r 120 "cd ~/Developer/GG-S4D && arch -x86_64 ./gg_wifisel WiFiShim networkProfileAttributes '$SE'" > "$D/wifisel.txt"
cat "$D/wifisel.txt" | cut -c1-230 | sed 's/^/  /'
echo "=== pas 2: sharingd pid 536 (GG-ISS-056)"
r 240 "/usr/bin/log show --start '2026-12-10 17:58:40' --end '2026-12-10 17:59:25' --style compact --predicate 'processID == 536' 2>&1 | tail -600" > "$D/jurnal-sharingd-536.txt"
echo "  $(grep -c . "$D/jurnal-sharingd-536.txt") linii; hao: $(grep -c 'hao' "$D/jurnal-sharingd-536.txt"); ultimele 25:"
tail -25 "$D/jurnal-sharingd-536.txt" | cut -c1-230 | sed 's/^/    /'

echo "=== pas 3: logd_reporter pid 6979 (GG-ISS-063)"
r 180 "/usr/bin/log show --start '2026-12-10 17:31:15' --end '2026-12-10 17:31:40' --style compact --predicate 'processID == 6979' 2>&1 | tail -300" > "$D/jurnal-logd_reporter-6979.txt"
echo "  $(grep -c . "$D/jurnal-logd_reporter-6979.txt") linii; ultimele 15:"
tail -15 "$D/jurnal-logd_reporter-6979.txt" | cut -c1-230 | sed 's/^/    /'

r 20 'rm -rf ~/Developer/GG-S4D' >/dev/null
echo "GG_S4_DATE=GATA dosar=$D"

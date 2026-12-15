#!/bin/bash
# GG-XCODE-Locations-Proba r1 (15.12.2026 21:40) — prinde eroarea când alegi „Xcode 27.2” în Xcode → Settings → Locations → Command Line Tools.
#   Citirea 21:10 (Xcode-Locations-Diag-20261215-211008): parola e acceptată (authd 20:43:48 și 20:47:55), Xcode pornește serviciul
#   com.apple.dt.Xcode.XcodeSelectXPCService, dar /var/db/xcode_select_link rămâne pe CommandLineTools (ora lui: 05.12 17:14).
#   Serviciul nu a scris nimic în jurnalul persistent, deci eroarea se vede doar în direct.
# CE FACE:
#   A doar citire: starea xcode-select, serviciul (arhitectură, Info.plist, drepturi), referințele vechi la proiecția arhivată.
#   B două comutatoare de jurnal ale lui Xcode, temporare (IDEXcodeSelectHelperLogLevel 3 și LogToFile, aceleași pe care le dădea
#     lansatorul vechi), plus „log stream” în fundal pe MacBook. Nu schimbă xcode-select, nu cere sudo.
#   C aștept până la 10 minute să alegi Xcode 27.2 în Locations (cu parola), apoi încă 40 s.
#   D strâng jurnalele, opresc „log stream”, șterg cele două comutatoare și verific că au dispărut (și la oprire cu Ctrl-C).
# Linia finală: GG_XCODE_LOCATIONS_PROBA=GATA. Raport: ~/Desktop/Golden/GG-ETAPA2/rapoarte/Xcode-Locations-Proba-<ora>.txt (+ dosarul lui)
set -u
G="$HOME/Desktop/Golden"; R="$G/GG-ETAPA2"; mkdir -p "$R/rapoarte"; T="${1:-}"
S=$(date +%Y%m%d-%H%M%S); OUT="$R/rapoarte/Xcode-Locations-Proba-$S.txt"; D="$R/rapoarte/Xcode-Locations-Proba-$S"; mkdir -p "$D"
DP=$(pgrep -f 'GG-S1[0-9]-[A-Za-z]+\.command|GG-SPM-R[0-9]\.command|GG-CFID-[A-Za-z0-9-]+\.command|GG-K1[a-z]-[A-Za-z]+\.command|GG-L1[0-9]-[A-Za-z0-9]+\.command|GG-Xcode-Mutare|GG-XCODE-NORMAL-[A-Za-z]+\.command|GG-XCODE-Locations-Diag' | tr '\n' ' ')
[ -z "${DP// /}" ] || { echo "STOP: altă comandă GG rulează încă pe iMac (pid $DP); las-o să termine, apoi pornește din nou"; exit 1; }
. "$G/GG-RETEA/gg-macbook.sh" || { echo "STOP: lipsește ~/Desktop/Golden/GG-RETEA/gg-macbook.sh"; exit 1; }; GG_MB_ORA=0
CP="/tmp/gg-xp-%C"; W=/tmp/gg-xl2
r(){ perl -e 'alarm shift; exec @ARGV' "$1" "${SSH[@]}" "export PATH=/usr/bin:/bin:/usr/sbin:/sbin; $2" 2>/dev/null; }
rb(){ perl -e 'alarm shift; exec @ARGV' "$1" "${SSH[@]}" "export PATH=/usr/bin:/bin:/usr/sbin:/sbin; /bin/bash -s" 2>/dev/null <<< "$2"; }
CURATA="[ -f /tmp/gg-xl2/stream.pid ] && kill \$(cat /tmp/gg-xl2/stream.pid) 2>/dev/null; rm -f /tmp/gg-xl2/stream.pid
defaults delete com.apple.dt.Xcode IDEXcodeSelectHelperLogLevel >/dev/null 2>&1; defaults delete com.apple.dt.Xcode IDEXcodeSelectHelperLogToFile >/dev/null 2>&1
a=\$(defaults read com.apple.dt.Xcode IDEXcodeSelectHelperLogLevel 2>/dev/null); b=\$(defaults read com.apple.dt.Xcode IDEXcodeSelectHelperLogToFile 2>/dev/null)
[ -z \"\$a\$b\" ] && echo GG_CURAT_OK || echo \"GG_CURAT_RAMAS [\$a] [\$b]\""
ARMAT=0
fin(){ echo "Raport: $OUT"; echo "GG_XP_END $(date '+%F %T')"; echo "Spune-mi „gata proba Locations”."; ssh -O exit -o ControlPath="$CP" "$T" >/dev/null 2>&1
  exec >/dev/null 2>&1; i=0
  if [ -n "${OP:-}" ]; then while kill -0 "$OP" 2>/dev/null && [ $i -lt 150 ]; do sleep 0.1; i=$((i+1)); done; else sleep 3; fi; }
opreste(){ trap - INT TERM HUP; trap '' PIPE; [ "$ARMAT" = 1 ] && r 60 "$CURATA" < /dev/null > "$D/curatare-oprire.txt" 2>&1; M="OPRIRE cerută: comutatoarele de jurnal au fost strânse ($(cat "$D/curatare-oprire.txt" 2>/dev/null | tr '\n' ' '))"; echo "$M"; { echo "$M"; echo "Spune-mi „gata proba Locations”."; } > /dev/tty 2>/dev/null; fin; exit 1; }
exec > >(while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done | tee "$OUT") 2>&1
OP=$!
echo "GG-XCODE-Locations-Proba r1 start $(date '+%F %T') (până la ≈12 min; ai de ales Xcode 27.2 în Locations)"
gg_mb_gaseste "$T" || { echo "GG_XP_END (MacBook negăsit)"; exit 1; }; T=$GG_MB_TINTA
SSH=(ssh -o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=20 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=40m "${GG_MB_SSHID[@]}" "$T")
echo "-- parola MacBook, dacă o cere (o singură dată)"
r 300 'echo GG_SSH_OK' < /dev/null | grep -q GG_SSH_OK || { echo "STOP: SSH la MacBook nu a mers"; fin; exit 1; }
trap opreste INT TERM HUP

read -r -d '' FAZA_A <<'EOF'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
X=/Applications/Xcode.app; P="$X/Contents/Frameworks/IDEKit.framework/Versions/A/XPCServices/com.apple.dt.Xcode.XcodeSelectXPCService.xpc"
echo "@@ === A: înainte (doar citire)"
echo "@@XSEL_INAINTE $(xcode-select -p 2>&1)"
echo "@@XLINK_INAINTE $(ls -lO /var/db/xcode_select_link 2>&1 | sed 's/^[^ ]* *[^ ]* *//')"
echo "@@XLINKT_INAINTE $(stat -f '%Sm' /var/db/xcode_select_link 2>&1)"
echo "@@XCODE_RULEAZA $(ps -axo pid=,args= | grep -E 'Xcode\.app/Contents/MacOS/Xcode( |$)' | grep -v grep | cut -c1-120 | head -3 | tr '\n' ' ')"
for f in "$P"/Contents/MacOS/*; do echo "@@SVC_FILE $f :: $(file -b "$f" 2>&1 | tr '\n' ' ' | cut -c1-200)"; done
plutil -p "$P/Contents/Info.plist" 2>&1 | grep -v -E 'CFBundle(Development|InfoDictionary|Signature|Supported)|DT[A-Z]|BuildMachine' | head -40 | sed 's/^/@@SVC_PLIST /'
codesign -dvv "$P" 2>&1 | grep -E '^(Identifier|Format|Authority|TeamIdentifier|Runtime|CodeDirectory)' | head -8 | sed 's/^/@@SVC_SIGN /'
codesign -d --entitlements - --xml "$P" 2>/dev/null | perl -0ne 'while(/<key>([^<]+)<\/key>/g){print "@@SVC_ENT $1\n"}'
B=$(ls "$P"/Contents/MacOS/* 2>/dev/null | head -1)
[ -n "$B" ] && perl -ne 'while(/([\x20-\x7e]{6,})/g){my $s=$1; print "$s\n" if $s=~/xcode.?select|xcselect|developer|select_link|switch|usr\/bin|valid|fail|error|denied|authoriz|install|CommandLineTools/i}' "$B" | sort -u | head -90 | cut -c1-200 | sed 's/^/@@SVC_STR /'
for f in "$HOME"/Library/Preferences/*.plist; do grep -q -a 'Xcode-Locations/v1-' "$f" 2>/dev/null && echo "@@PREF_PROIECTIE $(basename "$f") $(grep -a -o 'Xcode-Locations/v1-' "$f" | wc -l | tr -d ' ')"; done
defaults read com.apple.dt.Xcode 2>/dev/null | awk '/^    [A-Za-z"]/{k=$0} /Xcode-Locations\/v1-/{c[k]++} END{for(x in c) print "@@XPREF_CHEIE " c[x] " :: " substr(x,1,120)}'
echo "@@A_END"
EOF

read -r -d '' FAZA_B <<'EOF'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
W=/tmp/gg-xl2; mkdir -p "$W"; chmod 700 "$W"
[ -f "$W/stream.pid" ] && kill "$(cat "$W/stream.pid")" 2>/dev/null
rm -f /tmp/gg-xl2/Selector.log /tmp/gg-xl2/stream.log /tmp/gg-xl2/stream.pid /tmp/gg-xl2/ps.txt /tmp/gg-xl2/t0
date '+%Y-%m-%d %H:%M:%S' > "$W/t0"
defaults write com.apple.dt.Xcode IDEXcodeSelectHelperLogLevel -int 3
defaults write com.apple.dt.Xcode IDEXcodeSelectHelperLogToFile -string "$W/Selector.log"
echo "@@COMUTATOARE $(defaults read com.apple.dt.Xcode IDEXcodeSelectHelperLogLevel 2>&1) $(defaults read com.apple.dt.Xcode IDEXcodeSelectHelperLogToFile 2>&1)"
PRED='process CONTAINS[c] "XcodeSelect" OR senderImagePath CONTAINS[c] "XcodeSelect" OR senderImagePath CONTAINS[c] "xcselect" OR process == "xcode-select" OR process == "authd" OR process == "xpcroleaccountd" OR (process == "launchd" AND eventMessage CONTAINS[c] "XcodeSelect") OR (process == "kernel" AND (eventMessage CONTAINS[c] "XcodeSelect" OR eventMessage CONTAINS "Sandbox" OR eventMessage CONTAINS[c] "hao")) OR (process == "hao" AND (senderImagePath CONTAINS[c] "IDE" OR senderImagePath CONTAINS[c] "DVT" OR messageType == error OR messageType == fault)) OR (process == "Xcode" AND (messageType == error OR messageType == fault OR eventMessage CONTAINS[c] "xcode-select" OR eventMessage CONTAINS[c] "XcodeSelect" OR eventMessage CONTAINS[c] "developer dir" OR eventMessage CONTAINS[c] "CommandLineTools"))'
nohup perl -e 'alarm 900; exec @ARGV' log stream --style compact --level debug --predicate "$PRED" > "$W/stream.log" 2>&1 < /dev/null &
echo $! > "$W/stream.pid"; sleep 3
kill -0 "$(cat "$W/stream.pid")" 2>/dev/null && echo "@@STREAM pornit pid $(cat "$W/stream.pid") ($(wc -l < "$W/stream.log" | tr -d ' ') linii)" || echo "@@STREAM NU a pornit: $(head -3 "$W/stream.log" | tr '\n' ' ')"
echo "@@B_END"
EOF

read -r -d '' FAZA_C <<'EOF'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
W=/tmp/gg-xl2; i=0; sel=0; auth=0; T0=$(cat "$W/t0" 2>/dev/null); L0=$(stat -f '%m' /var/db/xcode_select_link 2>/dev/null)
viu(){ kill -0 "$(cat "$W/stream.pid" 2>/dev/null)" 2>/dev/null; }
while [ $i -lt 600 ]; do
  if [ $sel = 0 ] && [ -s "$W/Selector.log" ]; then sel=1; echo "Xcode a pornit cu jurnalul selectorului (comutatorul a fost onorat)"; fi
  ps -axo pid=,ppid=,user=,comm=,args= | grep -i 'XcodeSelectXPCService' | grep -v grep | cut -c1-300 >> "$W/ps.txt"
  if grep -q "Succeeded authorizing right 'com.apple.dt.Xcode.XcodeSelectServiceRights'" "$W/stream.log" 2>/dev/null; then auth=1; echo "Parola acceptată; mai aștept 40 s să vedem ce face serviciul"; break; fi
  if ! viu && [ $((i % 20)) = 0 ] && perl -e 'alarm 60; exec @ARGV' log show --start "$T0" --style compact --predicate 'process == "authd" AND eventMessage CONTAINS "Succeeded authorizing right" AND eventMessage CONTAINS "XcodeSelectServiceRights"' 2>/dev/null | grep -q XcodeSelectServiceRights; then auth=1; echo "Parola acceptată (văzut în jurnalul persistent); mai aștept 40 s"; break; fi
  if [ "$(stat -f '%m' /var/db/xcode_select_link 2>/dev/null)" != "$L0" ]; then auth=1; echo "Legătura xcode-select s-a schimbat; mai aștept 40 s"; break; fi
  [ $((i % 60)) = 0 ] && [ $i -gt 0 ] && echo "aștept alegerea în Locations… $((i/60)) min din 10"
  sleep 2; i=$((i+2))
done
if [ $auth = 1 ]; then j=0; while [ $j -lt 40 ]; do ps -axo pid=,ppid=,user=,comm=,args= | grep -i 'XcodeSelectXPCService' | grep -v grep | cut -c1-300 >> "$W/ps.txt"; sleep 2; j=$((j+2)); done; fi
[ $sel = 0 ] && echo "ATENȚIE: jurnalul selectorului nu a apărut (Xcode nu a fost repornit sau comutatorul nu a fost onorat)"
echo "REZULTAT selector=$sel parola=$auth"
EOF

read -r -d '' FAZA_D <<'EOF'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
W=/tmp/gg-xl2; T0=$(cat "$W/t0" 2>/dev/null)
echo "@@ === D: după"
echo "@@XSEL_DUPA $(xcode-select -p 2>&1)"
echo "@@XLINK_DUPA $(ls -lO /var/db/xcode_select_link 2>&1 | sed 's/^[^ ]* *[^ ]* *//')"
echo "@@XLINKT_DUPA $(stat -f '%Sm' /var/db/xcode_select_link 2>&1)"
sort -u "$W/ps.txt" 2>/dev/null | head -10 | sed 's/^/@@SVC_PS /'
for p in $(sort -u "$W/ps.txt" 2>/dev/null | awk '{print $1}' | sort -u | head -4); do
  perl -e 'alarm 120; exec @ARGV' log show --start "$T0" --style compact --predicate "processID == $p" 2>&1 | tail -40 | cut -c1-300 | sed "s/^/@@SVC_LOG[$p] /"
done
find "$HOME/Library/Logs/DiagnosticReports" /Library/Logs/DiagnosticReports -maxdepth 1 -type f -mmin -20 2>/dev/null | grep -i -E 'select|hao|xcode' | head -10 | sed 's/^/@@CRASH /'
echo "@@SELECTOR_LINII $(wc -l < "$W/Selector.log" 2>/dev/null | tr -d ' ')"
tail -60 "$W/Selector.log" 2>/dev/null | cut -c1-300 | sed 's/^/@@SELECTOR /'
echo "@@STREAM_LINII $(wc -l < "$W/stream.log" 2>/dev/null | tr -d ' ')"
grep -i -E 'XcodeSelect|xcselect|xcode-select|xcode_select|Sandbox|deny|authd.*Xcode|EBADARCH|refus|denied|fail|error' "$W/stream.log" 2>/dev/null | grep -v -E 'log run noninteractively' | head -150 | cut -c1-320 | sed 's/^/@@STREAM /'
EOF

echo "=== A: ce văd acum (doar citire)"
rb 300 "$FAZA_A" < /dev/null > "$D/faza-a.txt"
grep '^@@' "$D/faza-a.txt" | sed 's/^@@//' | grep -v '^A_END'
grep -q '^@@A_END' "$D/faza-a.txt" || echo "INFO  faza A nu s-a terminat complet"
echo "=== B: pornesc jurnalele (temporar)"
ARMAT=1
rb 120 "$FAZA_B" < /dev/null > "$D/faza-b.txt"
grep '^@@' "$D/faza-b.txt" | sed 's/^@@//' | grep -v '^B_END'
grep -q '^@@B_END' "$D/faza-b.txt" || { echo "STOP: faza B nu s-a terminat; strâng comutatoarele"; r 60 "$CURATA" < /dev/null; fin; exit 1; }
echo ""
echo "================ ACUM, PE MACBOOK ================"
echo "1. Dacă Xcode e deschis, închide-l cu ⌘Q."
echo "2. Deschide Xcode din Dock."
echo "3. Xcode → Settings → Locations: la Command Line Tools alege Xcode 27.2 și dă parola."
echo "4. Închide fereastra Settings. Restul îl fac eu; aștept până la 10 minute. Nu închide Terminalul."
echo "=================================================="
rb 720 "$FAZA_C" < /dev/null | tee "$D/faza-c.txt"
echo "=== D: strâng jurnalele și șterg comutatoarele"
r 60 "$CURATA" < /dev/null | tee "$D/curatare.txt"
ARMAT=0; trap - INT TERM HUP
rb 600 "$FAZA_D" < /dev/null > "$D/faza-d.txt"
grep '^@@' "$D/faza-d.txt" | sed 's/^@@//'
r 120 "cat $W/stream.log" < /dev/null > "$D/stream.log"; r 60 "cat $W/Selector.log" < /dev/null > "$D/Selector.log"
echo "INFO  jurnale complete: $D/stream.log ($(wc -l < "$D/stream.log" | tr -d ' ') linii), $D/Selector.log ($(wc -l < "$D/Selector.log" | tr -d ' ') linii)"
grep -q GG_CURAT_OK "$D/curatare.txt" && echo "INFO  comutatoarele de jurnal au fost șterse (verificat)" || echo "ATENȚIE: comutatoarele de jurnal nu s-au putut verifica ca șterse"
echo "GG_XCODE_LOCATIONS_PROBA=GATA"
fin

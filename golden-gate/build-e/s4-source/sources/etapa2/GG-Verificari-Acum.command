#!/bin/bash
# GG-Verificari-Acum r3 (10.12.2026; r2: linia proprie a comenzii `log show` nu se mai numără; r3: ora pornirii citită corect,
#   xcodebuild cu DEVELOPER_DIR = Xcode-27.2 (xcode-select rămâne pe CLT, neatins), jurnalul Metal cu limită 25 min, fără matrice) — verificările din afara S4, pe MacBook, FĂRĂ sudo, FĂRĂ instalare.
# Parola MacBook-ului: o singură dată, pentru SSH. Pe MacBook se scrie doar în ~/Developer/GG-VA (șters la sfârșit).
#   pas 1  matricea de compilare: C, C++, Objective-C, Swift × x86_64 / arm64 / Universal (x86_64+arm64), fiecare binar rulat
#          (arm64 și felia arm64 a celui Universal rulează prin HAO)
#   pas 2  xcodebuild: un pachet SwiftPM nou (GG-ISS-009) pe x86_64 și arm64 + cel mai recent proiect .xcodeproj al lui Alex
#          (doar construire, cu DerivedData în ~/Developer/GG-VA; proiectul nu e modificat)
#   pas 3  GG-ISS-023 / GG-ISS-042: jurnalul de compilare Metal de la pornire, pe procese (eșecuri / reușite)
#   pas 4  GG-ISS-053: căderile findmylocateagent / WallpaperAgent de la pornire
#   pas 5  GG-ISS-054: sharingd (pid, ora pornirii față de pornirea sistemului, căderi de la pornire)
# Nu rulează în paralel cu altă probă pe MacBook (de ex. GG-L2-Construire): se oprește singur dacă vede una.
# Linia finală: GG_VERIFICARI=GATA dosar=…  (plus PASS/FAIL pe fiecare rând).
set -u
G="$HOME/Desktop/Golden"; R="$G/GG-ETAPA2"; S=$(date +%Y%m%d-%H%M%S); D="$R/rapoarte/Verificari-$S"; mkdir -p "$D" || exit 1
OUT="$D/raport.txt"; CP="/tmp/gg-va-%C"; T="${1:-}"
. "$G/GG-RETEA/gg-macbook.sh" || { echo "STOP: lipsește ~/Desktop/Golden/GG-RETEA/gg-macbook.sh"; exit 1; }; GG_MB_ORA=0
exec > >(while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done | tee "$OUT") 2>&1
echo "GG_VERIFICARI r3 start $(date '+%F %T') dosar: $D"
gg_mb_gaseste "$T" || { echo "GG_VERIFICARI=STOP (MacBook negăsit)"; exit 1; }; T=$GG_MB_TINTA
SSH=(ssh -o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=40 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=60m "${GG_MB_SSHID[@]}" "$T")
r(){ perl -e 'alarm shift; exec @ARGV' "$1" "${SSH[@]}" "export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C; $2" 2>&1; }
echo "țintă $T"
"${SSH[@]}" true || { echo "STOP: MacBook-ul nu răspunde prin SSH la $T"; exit 1; }
gg_mb_noteaza "$(r 20 'scutil --get LocalHostName')"
busy=$(r 20 'pgrep -f "Developer/GG-[A-Z0-9]+[-/]" | tr "\n" " "; pgrep -x make | tr "\n" " "')
[ -z "${busy// /}" ] || { echo "STOP: pe MacBook rulează altă probă (pid $busy). N-o întrerup; rulează din nou după ce se termină."; ssh -O exit -o ControlPath="$CP" "$T" >/dev/null 2>&1; exit 1; }
BTS=$(r 20 'date -r $(sysctl -n kern.boottime | sed -E "s/^[{] sec = ([0-9]+),.*/\1/") "+%Y-%m-%d %H:%M:%S"' | tail -1)   # r3: ora pornirii calculată pe MacBook
case "$BTS" in 2026-*) ;; *) echo "STOP: ora pornirii nu s-a putut citi ($BTS)"; exit 1;; esac
echo "  macOS $(r 20 'sw_vers -buildVersion'), pornit la $BTS, snapshot $(r 20 'diskutil info / | awk -F: "/Volume UUID|Snapshot UUID/{print \$2}" | tr -d " " | tr "\n" " "')"
r 20 'rm -rf ~/Developer/GG-VA; mkdir -p ~/Developer/GG-VA' >/dev/null
PASS=0; FAIL=0
ok(){ PASS=$((PASS+1)); echo "  PASS  $*"; }; ko(){ FAIL=$((FAIL+1)); echo "  FAIL  $*"; }

echo "=== pas 1: matricea de compilare — PASS 12/12 în r2 (Verificari-20261210-194804), nu se reface"

echo "=== pas 2: xcodebuild (pachet SwiftPM nou + cel mai recent proiect .xcodeproj)"
r 2400 'bash -s' > "$D/xcodebuild.txt" <<'REMOTE'
cd ~/Developer/GG-VA && mkdir -p pkg && cd pkg
lim(){ perl -e 'my $s=shift; my $p=fork; if(!$p){exec @ARGV or exit 127} $SIG{ALRM}=sub{kill "KILL",$p; exit 124}; alarm $s; waitpid $p,0; exit($?>>8)' "$@"; }
lim 300 xcrun swift package init --type executable --name GGPkg > init.log 2>&1 || echo "INFO swift package init: $(tail -2 init.log | tr '\n' ' ' | cut -c1-160)"
if [ -f Package.swift ]; then
  for A in x86_64 arm64; do s=$(date +%s)
    lim 900 env DEVELOPER_DIR=/Applications/Xcode-27.2.app/Contents/Developer xcodebuild -scheme GGPkg -destination "platform=macOS,arch=$A" -derivedDataPath ../dd-$A build > xb-$A.log 2>&1; rc=$?
    echo "REZ SPM $A rc=$rc $(( $(date +%s)-s ))s $(grep -m1 -E 'BUILD SUCCEEDED|BUILD FAILED|error:' xb-$A.log | cut -c1-160)"; done
else echo "REZ SPM init rc=1 pachetul nu s-a creat"; fi
P=$(find ~/Desktop ~/Documents ~/Developer -maxdepth 4 -name '*.xcodeproj' -not -path '*/GG-*' -print0 2>/dev/null | xargs -0 ls -dt 2>/dev/null | head -1)
if [ -n "$P" ]; then
  SC=$(lim 300 env DEVELOPER_DIR=/Applications/Xcode-27.2.app/Contents/Developer xcodebuild -list -project "$P" 2>/dev/null | awk '/Schemes:/{f=1;next} f&&NF{print $1; exit}')
  s=$(date +%s); lim 900 env DEVELOPER_DIR=/Applications/Xcode-27.2.app/Contents/Developer xcodebuild -project "$P" ${SC:+-scheme "$SC"} -configuration Debug -derivedDataPath ~/Developer/GG-VA/dd-proj build > ~/Developer/GG-VA/xb-proj.log 2>&1; rc=$?
  echo "REZ PROIECT $(basename "$P") schema=${SC:-implicită} rc=$rc $(( $(date +%s)-s ))s $(grep -m1 -E 'BUILD SUCCEEDED|BUILD FAILED|error:' ~/Developer/GG-VA/xb-proj.log | cut -c1-160)"
  grep -E 'warning:' ~/Developer/GG-VA/xb-proj.log | sort -u | head -3 | cut -c1-200 | sed 's/^/INFO avertisment: /'
else echo "INFO niciun .xcodeproj în Desktop/Documents/Developer (proiectul de la ⌘B se testează în Xcode)"; fi
REMOTE
sed 's/^/  /' "$D/xcodebuild.txt" | cut -c1-240
while IFS= read -r l; do case "$l" in
  "REZ "*"rc=0 "*BUILD\ SUCCEEDED*) ok "xcodebuild $(echo "$l" | awk '{print $2, $3}'): BUILD SUCCEEDED";;
  "REZ "*) ko "xcodebuild ${l#REZ }";; esac; done < "$D/xcodebuild.txt"

echo "=== pas 3: GG-ISS-023 / GG-ISS-042 — compilarea Metal de la pornire ($BTS), pe procese"
r 1500 "/usr/bin/log show --start '$BTS' --style compact --predicate 'eventMessage CONTAINS \"Compiler failed to build request\" OR eventMessage CONTAINS \"Compilation SUCCESS\" OR eventMessage CONTAINS \"renderbox precondition failure\" OR eventMessage CONTAINS \"_MTLFunctionInternal layouts\"' 2>&1" > "$D/metal.txt"
grep -v -E ' log\[[0-9]+:' "$D/metal.txt" > "$D/metal.f" && mv "$D/metal.f" "$D/metal.txt"
grep -q -E '^(Timestamp|[0-9]{4}-)' "$D/metal.txt" || [ ! -s "$D/metal.txt" ] || true
tail -1 "$D/metal.txt" | grep -q -E 'Alarm|Terminated' && ko "citirea jurnalului Metal a depășit limita de timp (rezultatul pasului 3 nu e valabil)"   # r2: fără linia comenzii log însăși (conține textul căutat)
echo "  $(grep -c . "$D/metal.txt") linii de jurnal"
awk '{ for(i=1;i<=NF;i++) if ($i ~ /\[[0-9]+:/) { split($i,a,"["); p=a[1]; break } }
     /Compiler failed to build request/ {f[p]++} /Compilation SUCCESS/ {s[p]++} /renderbox precondition failure/ {rb[p]++} /_MTLFunctionInternal layouts/ {ly[p]++}
     END { for (k in f) seen[k]=1; for (k in s) seen[k]=1; for (k in rb) seen[k]=1; for (k in ly) seen[k]=1;
           for (k in seen) printf "  %-28s eșecuri=%d reușite=%d renderbox=%d layouts=%d\n", k, f[k], s[k], rb[k], ly[k] }' "$D/metal.txt" | sort | tee "$D/metal-procese.txt"
nf=$(grep -c 'Compiler failed to build request' "$D/metal.txt"); nl=$(grep -c '_MTLFunctionInternal layouts' "$D/metal.txt")
grep -q -E '^(log|error)' "$D/metal.txt" && ko "citirea jurnalului: $(head -1 "$D/metal.txt" | cut -c1-160)"
[ -s "$D/metal.txt" ] || { ko "jurnalul Metal: 0 linii (nici reușite, nici eșecuri) — citire nevalabilă"; }
nsa=$(grep -i 'SecurityAgent' "$D/metal-procese.txt" | sed -E 's/.*eșecuri=([0-9]+).*/\1/'); nsa=${nsa:-0}
[ "$nsa" = 0 ] && ok "GG-ISS-023: SecurityAgent fără eșecuri de compilare Metal de la pornire" || ko "GG-ISS-023: SecurityAgent are $nsa eșecuri de compilare Metal"
[ "$nl" = 0 ] && ok "GG-ISS-042: 0 „_MTLFunctionInternal layouts” de la pornire" || ko "GG-ISS-042: $nl apariții „_MTLFunctionInternal layouts”"
echo "  total eșecuri de compilare Metal de la pornire: $nf (toate procesele)"

echo "=== pas 4: GG-ISS-053 — findmylocateagent / WallpaperAgent de la pornire"
r 60 "find ~/Library/Logs/DiagnosticReports /Library/Logs/DiagnosticReports -maxdepth 1 \( -name 'findmylocateagent*.ips' -o -name 'WallpaperAgent*.ips' \) -newermt '$BTS' 2>/dev/null" > "$D/c053.txt"
n53=$(grep -c . "$D/c053.txt"); sed 's/^/    /' "$D/c053.txt" | head -5
[ "$n53" = 0 ] && ok "GG-ISS-053: 0 căderi findmylocateagent/WallpaperAgent de la pornire" || ko "GG-ISS-053: $n53 căderi de la pornire"
echo "  48 h: $(r 60 "find ~/Library/Logs/DiagnosticReports /Library/Logs/DiagnosticReports -maxdepth 1 \( -name 'findmylocateagent*.ips' -o -name 'WallpaperAgent*.ips' \) -mtime -2 2>/dev/null | wc -l | tr -d ' '") rapoarte"

echo "=== pas 5: GG-ISS-054 — sharingd (Rețea în Finder depinde de el)"
r 60 "ps -A -o pid,lstart,comm | grep -E '/sharingd\$' | head -2" | sed 's/^/  /'
r 60 "find ~/Library/Logs/DiagnosticReports /Library/Logs/DiagnosticReports -maxdepth 1 -name 'sharingd*.ips' -newermt '$BTS' 2>/dev/null" > "$D/c054.txt"
n54=$(grep -c . "$D/c054.txt")
[ "$n54" = 0 ] && ok "GG-ISS-054: sharingd fără căderi de la pornire (Rețea se confirmă vizual în Finder)" || echo "  INFO  sharingd: $n54 căderi de la pornire (GG-ISS-056, garda în S4); verifică vizual Rețea în Finder"

r 20 'rm -rf ~/Developer/GG-VA' >/dev/null
echo; echo "REZULTAT: PASS=$PASS FAIL=$FAIL"
echo "GG_VERIFICARI=GATA dosar=$D"
ssh -O exit -o ControlPath="$CP" "$T" >/dev/null 2>&1

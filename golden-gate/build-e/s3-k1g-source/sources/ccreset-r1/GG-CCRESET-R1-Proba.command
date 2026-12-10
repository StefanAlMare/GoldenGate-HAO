#!/bin/bash
# GG-CCRESET-R1 — DOAR CITIRE (fără sudo, nimic modificat de script). Pe 3E52E2F0 (R3).
# Problema (Alex 07.12 16:16): Setări Sistem → Bară de meniu → jos → „Resetați Control Center” nu resetează;
# Control Center a trebuit repornit manual din Monitorul de activitate.
# Scop: ce face butonul (ce fișiere scrie, ce mesaje trimite, dacă ControlCenter primește, iese, e relansat de launchd)
# și unde se rupe lanțul sub HAO. O singură parolă SSH (conexiune multiplexată). Pașii manuali așteaptă Enter.
set -u
G="$HOME/Desktop/Golden"; D="$G/GG-CCRESET-R1/rapoarte"; mkdir -p "$D"; S=$(date +%Y%m%d-%H%M%S)
TARGET="${1:-<user>@<lan-ip>}"; OUT="$D/CCRESET-R1-$S.txt"
CP="/tmp/gg-ccr-$$"; SSHO=(-o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=20 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=900)
lim(){ perl -e 'alarm shift; exec @ARGV' "$@"; }
ts(){ while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done; }
R(){ lim "$1" ssh "${SSHO[@]}" "$TARGET" '/bin/bash -s'; }
exec > >(ts | tee "$OUT") 2>&1
echo "GG_CCRESET_R1 start $(date '+%F %T') țintă $TARGET"

echo "##### A: starea înainte de buton"
R 180 <<'REMOTE'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
l1(){ perl -e 'alarm shift; exec @ARGV' "$@"; }
U=$(id -u); B=/System/Library/CoreServices/ControlCenter.app/Contents/MacOS/ControlCenter
echo "=== A1: sistem"; sw_vers | tr '\n' ' '; echo; sysctl -n kern.bootsessionuuid 2>/dev/null; diskutil info / 2>/dev/null | grep -E 'Snapshot UUID' 
echo "=== A2: binarul ControlCenter"; ls -l "$B"; lipo -archs "$B" 2>/dev/null; shasum -a 256 "$B" | cut -c1-16
l1 5 codesign -dv "$B" 2>&1 | grep -E 'Identifier|TeamIdentifier|Format' | sed 's/^/  /'
echo "=== A3: procesul ControlCenter și jobul launchd"
P=$(pgrep -x ControlCenter | head -1); echo "  pid=$P"; [ -n "$P" ] && ps -o pid,ppid,lstart,%cpu,rss,state,comm -p "$P"
[ -n "$P" ] && l1 10 lsof -p "$P" 2>/dev/null | awk '{print $NF}' | grep -i -E 'hao|ControlCenter' | sort -u | head -12 | sed 's/^/  map /'
launchctl list 2>/dev/null | grep -i -E 'controlcenter|menubar' | sed 's/^/  list /'
for L in com.apple.controlcenter com.apple.ControlCenter; do
  l1 10 launchctl print "gui/$U/$L" 2>/dev/null | grep -E '^\s*(state|pid|program|path|runs|last exit|last terminating signal|spawn type|keepalive|properties|successful exit|immediate reason|job state)' | sed "s/^/  [$L] /"
done
l1 10 launchctl print "gui/$U" 2>/dev/null | grep -i -E 'controlcenter' | head -8 | sed 's/^/  gui /'
echo "=== A4: procesele Setări / extensii bară de meniu"
ps -axo pid,lstart,comm | grep -i -E 'System Settings|MenuBar|ControlCenter|controlcenter|Settings.*[Ee]xtension' | grep -v grep | sed 's/^/  /'
echo "=== A5: fișierele de configurare Control Center"
for f in "$HOME/Library/Preferences/com.apple.controlcenter.plist" "$HOME"/Library/Preferences/ByHost/com.apple.controlcenter*.plist; do
  [ -e "$f" ] && echo "  $(stat -f '%z B %Sm' "$f") $(shasum -a 256 "$f" | cut -c1-16) $f"; done
for d in "$HOME/Library/Group Containers/group.com.apple.controlcenter" "$HOME/Library/Containers/com.apple.controlcenter"; do
  [ -d "$d" ] && find "$d" -maxdepth 5 -type f 2>/dev/null | head -40 | while IFS= read -r f; do echo "  $(stat -f '%z B %Sm' "$f") $f"; done; done
l1 10 defaults read com.apple.controlcenter 2>/dev/null | head -60 | sed 's/^/  def /'
echo "=== A6: crash-uri ControlCenter / System Settings în ultimele 24 h"
find /Library/Logs/DiagnosticReports "$HOME/Library/Logs/DiagnosticReports" -maxdepth 2 -mtime -1 -name '*.ips' 2>/dev/null | grep -i -E 'ControlCenter|System ?Settings|MenuBar|cfprefsd' | sed 's#.*/#  #'
date '+%Y-%m-%d %H:%M:%S' > /tmp/gg-ccr-t0; touch /tmp/gg-ccr-t0m; echo "T0=$(cat /tmp/gg-ccr-t0)"
REMOTE

echo
echo ">>> PAS MANUAL pe MacBook:"
echo "    1. Dacă Control Center are aspectul implicit, mută sau scoate întâi un element (ca resetarea să se vadă)."
echo "    2. Setări Sistem → Bară de meniu → jos → „Resetați Control Center…” → confirmă „Resetați”."
echo "    3. Așteaptă ~20 de secunde. NU reporni nimic din Monitorul de activitate."
sleep 1
printf ">>> Apasă Enter aici după pasul 3: " > /dev/tty; read -r _ < /dev/tty
printf ">>> S-a resetat Control Center? (d = da / n = nu / p = parțial), apoi Enter: " > /dev/tty; read -r ANS < /dev/tty
echo "RĂSPUNS_ALEX_RESET=$ANS"

echo "##### B: după buton"
R 400 <<'REMOTE'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
l1(){ perl -e 'alarm shift; exec @ARGV' "$@"; }
U=$(id -u); T0=$(cat /tmp/gg-ccr-t0); T1=$(date '+%Y-%m-%d %H:%M:%S'); echo "fereastra $T0 → $T1"
echo "=== B1: procesul ControlCenter (același pid?)"
P=$(pgrep -x ControlCenter | head -1); echo "  pid=$P"; [ -n "$P" ] && ps -o pid,ppid,lstart,%cpu,rss,state,comm -p "$P"
for L in com.apple.controlcenter com.apple.ControlCenter; do
  l1 10 launchctl print "gui/$U/$L" 2>/dev/null | grep -E '^\s*(state|pid|runs|last exit|last terminating signal|immediate reason|job state)' | sed "s/^/  [$L] /"
done
echo "=== B2: fișiere scrise în fereastră (Preferences, Group Containers, Containers, Application Support)"
for d in "$HOME/Library/Preferences" "$HOME/Library/Group Containers" "$HOME/Library/Containers" "$HOME/Library/Application Support"; do
  find "$d" -maxdepth 5 -type f -newer /tmp/gg-ccr-t0m 2>/dev/null | grep -v -E '\.(db-wal|db-shm)$' | head -40 | while IFS= read -r f; do echo "  $(stat -f '%z B %Sm' "$f") $f"; done; done
for f in "$HOME/Library/Preferences/com.apple.controlcenter.plist" "$HOME"/Library/Preferences/ByHost/com.apple.controlcenter*.plist; do
  [ -e "$f" ] && echo "  după: $(stat -f '%z B %Sm' "$f") $(shasum -a 256 "$f" | cut -c1-16) $f"; done
l1 10 defaults read com.apple.controlcenter 2>/dev/null | head -60 | sed 's/^/  def /'
echo "=== B3: crash-uri noi în fereastră"
find /Library/Logs/DiagnosticReports "$HOME/Library/Logs/DiagnosticReports" -maxdepth 2 -newer /tmp/gg-ccr-t0m -name '*.ips' 2>/dev/null | sed 's#.*/#  #'
for f in $(find /Library/Logs/DiagnosticReports "$HOME/Library/Logs/DiagnosticReports" -maxdepth 2 -newer /tmp/gg-ccr-t0m -name '*.ips' 2>/dev/null | grep -i -E 'ControlCenter|Settings|MenuBar' | head -3); do
  echo "  --- $f"; grep -o -E '"(exception|termination|faultingThread|asi)"[^}]{0,300}' "$f" | head -4 | sed 's/^/    /'; done
echo "=== B4: jurnalul în fereastră — procesele implicate (fără duplicate)"
l1 150 /usr/bin/log show --start "$T0" --end "$T1" --info --style compact --predicate '
  process == "ControlCenter" OR process CONTAINS[c] "Settings" OR process CONTAINS[c] "MenuBar"
  OR ((process == "launchd" OR process == "runningboardd" OR process == "cfprefsd" OR process == "chronod") AND composedMessage CONTAINS[c] "controlcenter")
  OR composedMessage CONTAINS[c] "reset" ' 2>/dev/null \
  | grep -v '^Timestamp' | cut -c1-260 | awk '{k=$0; sub(/^[^ ]+ [^ ]+ /,"",k); gsub(/[0-9]+/,"#",k); if(!(k in s)){s[k]=1; print}}' > /tmp/gg-ccr-log.txt
echo "  rânduri unice: $(wc -l < /tmp/gg-ccr-log.txt | tr -d ' ')"
echo "  --- cu reset/controlcenter/terminate/exit/relaunch:"
grep -i -E 'reset|terminat|exit|relaunch|kill|signal|invalidat|interrupt|xpc|notif|controlcenter' /tmp/gg-ccr-log.txt | head -150 | sed 's/^/  /'
echo "  --- erori/fault:"
grep -E ' (E|F[a-z]*) ' /tmp/gg-ccr-log.txt | head -60 | sed 's/^/  /'
echo "  --- ultimele 60:"
tail -60 /tmp/gg-ccr-log.txt | sed 's/^/  /'
echo "=== B5: eșantion ControlCenter 3 s (blocat?)"
P=$(pgrep -x ControlCenter | head -1)
[ -n "$P" ] && l1 30 sample "$P" 3 -mayDie 2>/dev/null | sed -n '/Call graph/,/Total number in stack/p' | grep -E '^\s+[0-9]+ ' | head -45 | cut -c1-200 | sed 's/^/  /'
echo "=== B6: eșantion extensie Setări bară de meniu (dacă rulează)"
for E in $(pgrep -f -i -E 'MenuBar.*(Settings|Extension)|ControlCenterSettings' | head -2); do
  ps -o pid,comm -p "$E" | tail -1 | sed 's/^/  /'
  l1 30 sample "$E" 2 -mayDie 2>/dev/null | sed -n '/Call graph/,/Total number in stack/p' | grep -E '^\s+[0-9]+ ' | head -25 | cut -c1-200 | sed 's/^/  /'
done
echo "=== B7: binarul extensiei (arhitectura și ce simboluri de reset are)"
for X in $(find /System/Library/ExtensionKit/Extensions /System/Library/PreferencePanes -maxdepth 1 \( -iname '*MenuBar*' -o -iname '*ControlCenter*' \) 2>/dev/null); do
  M=$(find "$X/Contents/MacOS" -type f 2>/dev/null | head -1); echo "  $X | $(lipo -archs "$M" 2>/dev/null)"
  strings -a "$M" 2>/dev/null | grep -i -E 'reset' | sort -u | head -20 | sed 's/^/    str /'
done
strings -a /System/Library/CoreServices/ControlCenter.app/Contents/MacOS/ControlCenter 2>/dev/null | grep -i -E 'reset.*(layout|config|default|control)|resetToDefault' | sort -u | head -20 | sed 's/^/  cc str /'
rm -f /tmp/gg-ccr-t0 /tmp/gg-ccr-t0m /tmp/gg-ccr-log.txt
REMOTE
ssh -o ControlPath="$CP" -O exit "$TARGET" 2>/dev/null
echo "GG_CCRESET_R1 gata $(date '+%F %T')"
echo; echo "Raport: $OUT"

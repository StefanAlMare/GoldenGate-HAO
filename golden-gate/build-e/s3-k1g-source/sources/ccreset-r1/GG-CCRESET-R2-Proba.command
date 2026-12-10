#!/bin/bash
# GG-CCRESET-R2 — DOAR CITIRE (fără sudo). Pe 3E52E2F0 (R3). Urmare R1 (18:27): butonul scrie configurația, ControlCenter (pid 498,
# ARM prin HAO) nu iese și nu redesenează; extensia ControlCenterSettings (x86_64 nativ) conține „Could not reset bento boxes”.
# R2 separă: (a) Setări scrie aspectul implicit și ControlCenter nu-l reîncarcă; (b) ControlCenter îl rescrie înapoi cu aspectul vechi;
# (c) extensia eșuează la apelul către ControlCenter. Fotografiază configurația în 4 momente + jurnal live (debug) pe toată fereastra.
set -u
G="$HOME/Desktop/Golden"; D="$G/GG-CCRESET-R1/rapoarte"; mkdir -p "$D"; S=$(date +%Y%m%d-%H%M%S)
TARGET="${1:-<user>@<lan-ip>}"; OUT="$D/CCRESET-R2-$S.txt"
CP="/tmp/gg-ccr2-$$"; SSHO=(-o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=20 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=1800)
lim(){ perl -e 'alarm shift; exec @ARGV' "$@"; }
ts(){ while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done; }
R(){ lim "$1" ssh "${SSHO[@]}" "$TARGET" '/bin/bash -s' "${@:2}"; }
ask(){ printf '%s' "$1" > /dev/tty; read -r REPLY < /dev/tty; echo "$1 → [$REPLY]"; }
exec > >(ts | tee "$OUT") 2>&1
echo "GG_CCRESET_R2 start $(date '+%F %T') țintă $TARGET"

SNAP='export PATH=/usr/bin:/bin:/usr/sbin:/sbin
W=/tmp/gg-ccr2; mkdir -p $W; N=$1
P=$(pgrep -x ControlCenter | head -1); echo "=== FOTO $N: ControlCenter pid=$P $(ps -o lstart= -p "$P" 2>/dev/null)"
for f in "$HOME/Library/Preferences/com.apple.controlcenter.plist" "$HOME"/Library/Preferences/ByHost/com.apple.controlcenter*.plist "$HOME/Library/Group Containers/group.com.apple.controlcenter/Library/Preferences/group.com.apple.controlcenter.plist"; do
  [ -e "$f" ] || continue; b=$(basename "$f" .plist | sed "s/\.[0-9A-F-]\{36\}$//")
  echo "  $(stat -f "%z B %Sm" "$f") $(shasum -a 256 "$f" | cut -c1-16) $b"
  plutil -p "$f" 2>/dev/null > "$W/$N-$b.txt"
done
# aspectul: lista de chei/identificatori din bentoboxes (ordinea contează)
echo "  bentoboxes: $(wc -l < $W/$N-com.apple.controlcenter.bentoboxes.txt 2>/dev/null) rânduri; chei de nivel 1:"; grep -E "^  \"" $W/$N-com.apple.controlcenter.bentoboxes.txt 2>/dev/null | cut -c1-140 | sed "s/^/     /"
if [ "$N" != 0 ]; then for b in com.apple.controlcenter.bentoboxes com.apple.controlcenter com.apple.controlcenter.displayablemenuextras; do
  [ -e $W/0-$b.txt ] && { c=$(diff $W/0-$b.txt $W/$N-$b.txt | grep -c "^[<>]"); echo "  diff 0→$N $b: $c rânduri"; diff $W/0-$b.txt $W/$N-$b.txt | grep "^[<>]" | grep -v -i -E "LastHeartbeat|Analytics" | head -40 | cut -c1-200 | sed "s/^/     /"; }
done; fi'

echo "##### Pregătire: fotografia 0 + jurnal live"
R 120 0 <<REMOTE
$SNAP
rm -f /tmp/gg-ccr2/stream.txt
nohup /usr/bin/log stream --level debug --style compact --predicate 'process == "ControlCenter" OR process == "ControlCenterSettings" OR process == "System Settings" OR (process == "cfprefsd" AND composedMessage CONTAINS[c] "controlcenter") OR composedMessage CONTAINS[c] "bento" OR composedMessage CONTAINS[c] "resetControl"' > /tmp/gg-ccr2/stream.txt 2>&1 < /dev/null &
echo \$! > /tmp/gg-ccr2/stream.pid; sleep 2; echo "  jurnal live pid \$(cat /tmp/gg-ccr2/stream.pid), \$(wc -l < /tmp/gg-ccr2/stream.txt) rânduri"
echo "=== extensia: șiruri legate de reset/bento/servicii"
X=/System/Library/ExtensionKit/Extensions/ControlCenterSettings.appex/Contents/MacOS/ControlCenterSettings
strings -a -arch x86_64 "\$X" 2>/dev/null | grep -i -E 'bento|reset|com\.apple\.controlcenter\.|layout' | sort -u | head -40 | sed 's/^/  ext /'
nm -u -arch x86_64 "\$X" 2>/dev/null | grep -i -E 'bento|reset|ControlCenter|CFPreferences|notify_post|NSDistributed' | head -30 | sed 's/^/  ext-imp /'
C=/System/Library/CoreServices/ControlCenter.app/Contents/MacOS/ControlCenter
strings -a -arch arm64e "\$C" 2>/dev/null | grep -i -E 'bento' | sort -u | head -30 | sed 's/^/  cc /'
REMOTE

echo
echo ">>> PAS MANUAL 1 pe MacBook: dacă Control Center are aspectul implicit, mută un element."
echo "    Apoi Setări Sistem → Bară de meniu → jos → „Resetați Control Center…” → „Resetați”."
ask ">>> Imediat după ce ai apăsat „Resetați”, apasă Enter aici: "
R 120 1 <<REMOTE
$SNAP
REMOTE
echo
echo ">>> PAS MANUAL 2: deschide Control Center din bara de meniu și uită-te la aspect."
ask ">>> S-a resetat? (d/n/p), apoi Enter: "
R 120 2 <<REMOTE
$SNAP
REMOTE
echo
echo ">>> PAS MANUAL 3: repornește Control Center din Monitorul de activitate, ca data trecută (ControlCenter → Ieșire)."
echo "    Așteaptă să reapară icoana în bară, deschide Control Center."
ask ">>> Acum e resetat? (d/n/p), apoi Enter: "
R 300 3 <<REMOTE
$SNAP
kill \$(cat /tmp/gg-ccr2/stream.pid) 2>/dev/null; sleep 1
L=/tmp/gg-ccr2/stream.txt; echo "=== jurnal live: \$(wc -l < \$L) rânduri"
echo "--- bento/reset/eșec/scriere preferințe (unice):"
grep -i -E 'bento|reset|could not|fail|error|layout|preference|defaults|cfprefs|terminat|exit' \$L | grep -v -i -E 'siri|appintents|corespeech|ssr:|MobileGestalt|activating connection|cameracapture' \
  | cut -c1-280 | awk '{k=\$0; sub(/^[^ ]+ [^ ]+ /,"",k); gsub(/[0-9]+/,"#",k); if(!(k in s)){s[k]=1; print}}' | head -200 | sed 's/^/  /'
echo "--- ControlCenterSettings (toate, unice):"
grep 'ControlCenterSettings\[' \$L | grep -v 'activating connection' | cut -c1-280 | awk '{k=\$0; sub(/^[^ ]+ [^ ]+ /,"",k); gsub(/[0-9]+/,"#",k); if(!(k in s)){s[k]=1; print}}' | head -120 | sed 's/^/  /'
echo "--- ControlCenter fără chrono/camera (unice):"
grep 'ControlCenter\[' \$L | grep -v -E 'chrono|cameracapture|activating connection|sensor-indicators' | cut -c1-280 | awk '{k=\$0; sub(/^[^ ]+ [^ ]+ /,"",k); gsub(/[0-9]+/,"#",k); if(!(k in s)){s[k]=1; print}}' | head -120 | sed 's/^/  /'
echo "=== crash-uri noi"
find /Library/Logs/DiagnosticReports "\$HOME/Library/Logs/DiagnosticReports" -maxdepth 2 -newer /tmp/gg-ccr2/stream.pid -name '*.ips' 2>/dev/null | sed 's#.*/#  #'
tar -czf "/tmp/gg-ccr2.tgz" -C /tmp gg-ccr2 2>/dev/null; echo "arhivă /tmp/gg-ccr2.tgz \$(stat -f %z /tmp/gg-ccr2.tgz) B"
REMOTE
scp -o ControlPath="$CP" "$TARGET:/tmp/gg-ccr2.tgz" "$D/CCRESET-R2-$S-dovezi.tgz" && echo "dovezi: $D/CCRESET-R2-$S-dovezi.tgz"
R 30 <<'REMOTE'
rm -rf /tmp/gg-ccr2 /tmp/gg-ccr2.tgz
REMOTE
ssh -o ControlPath="$CP" -O exit "$TARGET" 2>/dev/null
echo "GG_CCRESET_R2 gata $(date '+%F %T')"
echo; echo "Raport: $OUT"

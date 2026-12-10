#!/bin/bash
# GG-C2-38 · CORE2 · în Golden ca USER, DOAR CITIRE (~2 min). (1) Safari: „problemă la încărcarea paginii” = procesul WebContent/GPU/Networking cade.
# Deschid google.com în Safari 30 s și citesc vârful stivei din rapoartele WebKit noi. (2) Photo Booth: camera listată, imagine neagră:
# 30 s cu Photo Booth deschis, apoi rapoartele noi (cmio, WindowServer, VDC, Photo Booth) și jurnalul camerei.
export PATH=/usr/bin:/bin:/usr/sbin:/sbin; t0=$(date '+%Y-%m-%d %H:%M:%S'); M=$(mktemp); touch "$M"
echo "JSC în domeniu: useJIT=$(launchctl getenv JSC_useJIT) RegExpJIT=$(launchctl getenv JSC_useRegExpJIT)"
open -a Safari https://www.google.com; sleep 30
echo "-- procese WebKit:"; ps -axo pid,etime,command | grep -E 'com.apple.WebKit|Safari.app' | grep -v grep | cut -c1-140
open -a "Photo Booth"; sleep 30
top(){ /opt/local/bin/python3.14 -I - "$1" <<'PY'
import json,sys
t=open(sys.argv[1]).read(); j=json.loads(t.split('\n',1)[1]); im=j.get('usedImages',[])
th=[x for x in j.get('threads',[]) if x.get('triggered')] or j.get('threads',[])[:1]; e=j.get('exception',{})
print('==',sys.argv[1].rsplit('/',1)[1], e.get('type'), e.get('signal'), (e.get('subtype') or '')[:80], '|', str(j.get('termination',{}).get('indicator',''))[:120])
for fr in (th[0]['frames'][:12] if th else []):
    i=im[fr['imageIndex']] if 'imageIndex' in fr else {}; print('   ',(i.get('name') or '?')[:40],(fr.get('symbol') or '?')[:100])
PY
}
echo "-- rapoarte noi:"; for f in $(find ~/Library/Logs/DiagnosticReports /Library/Logs/DiagnosticReports -name '*.ips' -newer "$M" 2>/dev/null | head -8); do top "$f"; done
echo "-- jurnal WebKit (erori):"; log show --start "$t0" --style compact --predicate '(process CONTAINS "WebKit" OR process == "Safari") AND messageType == error' 2>/dev/null | grep -v '^Timestamp' | awk '{$1=$2="";print}' | sort | uniq -c | sort -rn | head -12 | cut -c1-220
echo "-- jurnal cameră:"; log show --start "$t0" --style compact --predicate 'subsystem CONTAINS "cmio" OR process CONTAINS "Photo Booth" OR process CONTAINS "VDC" OR eventMessage CONTAINS[c] "UVC"' 2>/dev/null | grep -v '^Timestamp' | grep -i -E 'error|fail|timeout|format|stream' | awk '{$1=$2="";print}' | sort | uniq -c | sort -rn | head -15 | cut -c1-220
rm -f "$M"; echo GG_C2_38=GATA

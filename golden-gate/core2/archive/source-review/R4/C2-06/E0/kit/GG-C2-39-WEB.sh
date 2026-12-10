#!/bin/bash
# GG-C2-39 · CORE2 · în Golden ca USER, DOAR CITIRE (~70 s). GG-C2-38: Safari nu încarcă Google; procesul WebKit.GPU repornește la ~10 s
# (pid 1647→1659→1678→1705), fără .ips în primele 8; jurnalul e ilizibil (lipsește fișierul de șiruri al cache-ului R6E). Aici: variabilele JSC
# în domeniul grafic, toate rapoartele noi (orice nume, inclusiv .diag), și ce face procesul GPU când moare.
export PATH=/usr/bin:/bin:/usr/sbin:/sbin; M=$(mktemp); touch "$M"
echo "-- domeniul gui: $(launchctl print gui/$(id -u) 2>/dev/null | grep -E 'JSC_|DYLD_' | tr -s ' ' | tr '\n' ';')"
echo "-- agent JSC: $(launchctl print gui/$(id -u)/ro.goldengate.jsc-nojit 2>/dev/null | grep -E 'state|last exit' | tr -s ' ' | tr '\n' ';')"
pkill -x Safari; sleep 2; open -a Safari https://www.google.com
for i in 1 2 3 4 5 6 7 8 9 10 11 12; do sleep 5; echo "t=$((i*5))s $(pgrep -lf 'WebKit.(GPU|WebContent|Networking)' | awk '{print $1":"$NF}' | sed 's/com.apple.WebKit.//' | tr '\n' ' ')"; done
p=$(pgrep -f 'com.apple.WebKit.GPU' | tail -1); [ -n "$p" ] && { echo "-- GPU pid $p env JSC: $(ps eww -o command= -p $p | tr ' ' '\n' | grep -c JSC_)"; sample $p 3 -mayDie 2>/dev/null | grep -A25 'Call graph' | head -30 | cut -c1-160; }
echo "-- rapoarte noi (toate):"; find ~/Library/Logs/DiagnosticReports /Library/Logs/DiagnosticReports -type f -newer "$M" 2>/dev/null | sed 's|.*/||'
for f in $(find ~/Library/Logs/DiagnosticReports /Library/Logs/DiagnosticReports -type f -name '*WebKit*' -newer "$M" 2>/dev/null | head -3); do
/opt/local/bin/python3.14 -I - "$f" <<'PY'
import json,sys
t=open(sys.argv[1]).read(); j=json.loads(t.split('\n',1)[1]); im=j.get('usedImages',[]); e=j.get('exception',{})
th=[x for x in j.get('threads',[]) if x.get('triggered')] or j.get('threads',[])[:1]
print('==',sys.argv[1].rsplit('/',1)[1],e.get('type'),e.get('signal'),'|',str(j.get('termination',{}))[:300])
for fr in (th[0]['frames'][:14] if th else []):
    i=im[fr['imageIndex']] if 'imageIndex' in fr else {}; print('   ',(i.get('name') or '?')[:40],(fr.get('symbol') or '?')[:100])
PY
done
rm -f "$M"; echo GG_C2_39=GATA

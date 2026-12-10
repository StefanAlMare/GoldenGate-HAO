#!/bin/bash
# GG-C2-25b · CORE2 · în Golden ca utilizator, DOAR CITIRE (~10 s): ajunge garda libggmtlarchive în procesele noi?
export PATH=/usr/bin:/bin:/usr/sbin:/sbin; G=libggmtlarchive
echo "domeniu: DYLD_INSERT_LIBRARIES=$(launchctl getenv DYLD_INSERT_LIBRARIES)"
for n in Finder Dock Safari 'System Settings' LoginItems com.apple.WebKit.WebContent; do
  for p in $(pgrep -f "$n" | head -2); do echo "$n[$p] env:$(ps eww -o command= -p $p 2>/dev/null | grep -c DYLD_INSERT) încărcat:$(lsof -p $p 2>/dev/null | grep -c $G) pornit:$(ps -o lstart= -p $p)"; done; done
echo "sesiune (loginwindow pornit): $(ps -o lstart= -p $(pgrep -x loginwindow | head -1))"
for f in $(ls -t ~/Library/Logs/DiagnosticReports/{Safari,LoginItems,System\ Settings}*.ips 2>/dev/null | head -3); do
/opt/local/bin/python3.14 -I - "$f" <<'PY'
import json,sys
t=open(sys.argv[1]).read(); j=json.loads(t.split('\n',1)[1]); th=[x for x in j['threads'] if x.get('triggered')][0]; im=j['usedImages']
print('==',sys.argv[1].rsplit('/',1)[1], j.get('exception',{}).get('type'), 'garda încărcată:', any('libggmtlarchive' in (i.get('name') or '') for i in im))
for fr in th['frames'][:9]:
    i=im[fr['imageIndex']] if 'imageIndex' in fr else {}; print('   ',i.get('name','?'),fr.get('symbol','?')[:90])
PY
done
log show --last 30m --style compact --predicate 'eventMessage CONTAINS "GG_C2_ARCHIVE"' 2>/dev/null | tail -8
echo GG_C2_25b=GATA

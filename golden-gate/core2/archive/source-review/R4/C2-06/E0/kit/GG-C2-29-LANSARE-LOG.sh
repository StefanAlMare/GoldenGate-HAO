#!/bin/bash
# GG-C2-29 · CORE2 · în Golden ca utilizator, DOAR CITIRE (~5 s). GG-C2-27: lansatorul Xcode pornește și moare în 125 ms (lecția MBP: Lansare.log,
# interpretorul/prepare.py). Plus vârful stivei din rapoartele noi (hybridsearchd, corespotlightd, Safari ExcUserFault).
export PATH=/usr/bin:/bin:/usr/sbin:/sbin; A=/Applications/Xcode.app; L="$HOME/Library/Application Support/GoldenGate/Xcode-Locations"
echo "-- căi înscrise în GoldenGateStart:"; strings -a "$A/Contents/MacOS/GoldenGateStart" | grep -E '^/|\.py|python|Xcode-27|Locations' | sort -u | head -20
for p in $(strings -a "$A/Contents/MacOS/GoldenGateStart" | grep -E '^/(usr|opt|Applications)' | sort -u); do [ -e "$p" ] && echo "există: $p" || echo "LIPSEȘTE: $p"; done
echo "-- Lansare.log (ultimele 25):"; tail -25 "$L/Lansare.log" 2>&1 | cut -c1-250; ls "$L" 2>&1 | head
echo "-- Resources lansator:"; ls "$A/Contents/Resources" | head -20
for f in $(ls -t ~/Library/Logs/DiagnosticReports/{hybridsearchd,corespotlightd,ExcUserFault_Safari}*.ips 2>/dev/null | head -3); do
/opt/local/bin/python3.14 -I - "$f" <<'PY'
import json,sys
t=open(sys.argv[1]).read(); h,b=t.split('\n',1); j=json.loads(b); im=j.get('usedImages',[])
th=[x for x in j.get('threads',[]) if x.get('triggered')] or j.get('threads',[])[:1]
print('==',sys.argv[1].rsplit('/',1)[1], j.get('exception',{}).get('type'), j.get('exception',{}).get('signal'), (j.get('asi') or j.get('ktriageinfo') or '')and str(j.get('asi'))[:300])
for fr in (th[0]['frames'][:10] if th else []):
    i=im[fr['imageIndex']] if 'imageIndex' in fr else {}; print('   ',i.get('name','?'),fr.get('symbol','?')[:100])
PY
done
echo GG_C2_29=GATA

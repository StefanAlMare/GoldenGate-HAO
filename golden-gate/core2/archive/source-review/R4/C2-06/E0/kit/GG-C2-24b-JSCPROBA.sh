#!/bin/bash
# GG-C2-24b · CORE2 · în Golden ca utilizator, DOAR CITIRE (~1 min). GG-C2-24 21:12: jsc cade chiar și la „print(1)”, cu sau fără JSC_useJIT=false.
# Aici: jsc cu opțiunile pe linia de comandă (citite mereu de shell-ul jsc) vs. din mediu, și vârful stivei din raportul de cădere.
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
J=/System/Library/Frameworks/JavaScriptCore.framework/Versions/A/Helpers/jsc
r(){ local d=$1; shift; out=$("$@" 2>&1); echo "== $d · rc=$? · $(echo "$out" | grep -v '^dyld' | head -3 | tr '\n' ' ' | cut -c1-200)"; }
r 'simplu' "$J" -e 'print("gg-1")'
r 'linie de comandă --useJIT=false' "$J" --useJIT=false -e 'print("gg-1")'
r 'linie de comandă --useJIT=false --useRegExpJIT=false --useWasm=false' "$J" --useJIT=false --useRegExpJIT=false --useWasm=false -e 'print("gg-1")'
r 'mediu JSC_useJIT=false' env JSC_useJIT=false "$J" -e 'print("gg-1")'
r 'dumpOptions linie de comandă' "$J" --useJIT=false --dumpOptions=2 -e '1'
"$J" --useJIT=false --dumpOptions=2 -e '1' 2>&1 | grep -i -E 'useJIT|useRegExpJIT|useBaselineJIT' | head -4
sleep 3; f=$(ls -t ~/Library/Logs/DiagnosticReports/jsc-*.ips 2>/dev/null | head -1); echo "== raport: $f"
[[ -n $f ]] && /opt/local/bin/python3.14 -I - "$f" <<'PY'
import json,sys
t=open(sys.argv[1]).read(); j=json.loads(t.split('\n',1)[1]); print(j.get('exception'))
th=[x for x in j['threads'] if x.get('triggered')][0]; im=j['usedImages']
for fr in th['frames'][:14]:
    i=im[fr['imageIndex']] if 'imageIndex' in fr else {}; print('  ',i.get('name','?'),fr.get('symbol','?')[:110],hex(fr.get('imageOffset',0)))
print(' bytes:',th.get('instructionState',{}).get('instructionStream',{}).get('bytes',[])[:40])
PY
echo GG_C2_24b=GATA

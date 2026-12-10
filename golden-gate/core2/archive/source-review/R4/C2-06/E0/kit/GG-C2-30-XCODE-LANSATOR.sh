#!/bin/bash
# GG-C2-30 · CORE2 · în Golden ca USER, fără sudo. Rețeta MBP91 pentru iconița Xcode „inertă” (GG-XCODE-LANSATOR-Reparatie-R1 + Interpretor-R1),
# aplicată pe P5Q: (1) interpretorul din GoldenGateStart trebuie să existe (python3.12 HAO din C/D → /opt/local/bin/python3.14, pe loc, cu NUL);
# (2) hao din proiecția Xcode-Locations = /usr/libexec/hao de pe Golden (Penryn); (3) lsregister pe lansator; (4) xcodebuild -version prin proiecție.
# Scrie doar /Applications/Xcode.app (lansatorul GG) și proiecția din ~/Library. Backup întâi; --revert le pune înapoi.
set -u; export PATH=/usr/bin:/bin:/usr/sbin:/sbin
A=/Applications/Xcode.app; G="$A/Contents/MacOS/GoldenGateStart"; PY=/opt/local/bin/python3.14; OLD=/usr/local/lib/hao/python/bin/python3.12
L="$HOME/Library/Application Support/GoldenGate/Xcode-Locations"; HAO=/usr/libexec/hao; B="$HOME/Developer/GG-LSSLICE/lansator-c2-30"
LS=/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister
t(){ perl -e 'alarm shift; exec @ARGV' "$@"; }
[ "$(sw_vers -buildVersion)" = 26B131 ] && [ "$(id -u)" = 501 ] || { echo "STOP: altă mașină/utilizator"; exit 1; }
pgrep -f 'GoldenGateStart|Xcode-Locations/.*/MacOS/(Xcode|hao)|Xcode-27.2.app/Contents/MacOS/Xcode' >/dev/null && { echo "STOP: Xcode rulează, închide-l (Cmd-Q)"; exit 1; }
V=$(ls -d "$L"/v1-* 2>/dev/null | head -1); M="$V/Xcode.app/Contents/MacOS"
if [ "${1:-}" = --revert ]; then
  [ -d "$B/Xcode.app" ] && rm -rf "${A:?}" && ditto "$B/Xcode.app" "$A" && echo "lansator restaurat"
  [ -f "$B/hao.proiectie" ] && [ -n "$V" ] && cp -p "$B/hao.proiectie" "$M/hao" && echo "hao proiecție restaurat"
  t 60 $LS -f "$A"; echo GG_C2_30=REVERT; exit 0; fi
echo "proiecție: ${V:-LIPSEȘTE}"; echo "interpretor în GoldenGateStart: $(strings -a "$G" | grep -E 'python3\.[0-9]+$' | tr '\n' ' ')"
[ -x "$PY" ] || { echo "STOP: lipsește $PY"; exit 1; }
mkdir -p "$B"; [ -d "$B/Xcode.app" ] || ditto "$A" "$B/Xcode.app" || { echo "STOP: backup"; exit 1; }
echo "-- 1 interpretor"
if strings -a "$G" | grep -qxF "$OLD" && [ ! -e "$OLD" ]; then
  IMP=$(grep -E '^(import|from) ' "$A/Contents/Resources/GoldenGate/prepare.py" | sort -u)
  "$PY" -I -B -S -c "$IMP" || { echo "STOP: prepare.py nu se importă cu $PY"; exit 1; }
  "$PY" -I -B - "$G" "$OLD" "$PY" <<'PYX' || { echo "GG_C2_30=FAIL (patch)"; exit 1; }
import sys,os
g,old,new=sys.argv[1],sys.argv[2].encode(),sys.argv[3].encode(); d=bytearray(open(g,"rb").read())
if d.count(old+b"\0")!=1 or len(new)>=len(old): sys.exit("șir negăsit exact o dată")
i=d.find(old+b"\0"); d[i:i+len(old)+1]=new+b"\0"*(len(old)+1-len(new)); open(g+".nou","wb").write(d); os.chmod(g+".nou",0o755); os.replace(g+".nou",g); print("înlocuit la",i)
PYX
  codesign --force --sign - --preserve-metadata=identifier,entitlements,flags,runtime "$A" 2>&1 | tail -1
else echo "interpretorul existent e prezent pe disc, neatins"; fi
echo "-- 2 hao din proiecție"
if [ -n "$V" ] && [ -f "$M/hao" ]; then
  [ -f "$B/hao.proiectie" ] || cp -p "$M/hao" "$B/hao.proiectie"
  if cmp -s "$M/hao" "$HAO"; then echo "deja = /usr/libexec/hao"; else T=$(mktemp "$M/.hao.XXXX") && cat "$HAO" > "$T" && chmod "$(stat -f %Lp "$M/hao")" "$T" && mv -f "$T" "$M/hao" && echo "înlocuit cu hao Penryn de pe Golden"; fi
else echo "proiecția nu există încă: o creează prima pornire (prepare.py)"; fi
echo "-- 3 lsregister"; t 60 $LS -f "$A"; codesign --verify --strict "$A" && echo "semnătură lansator validă"
echo "-- 4 pornire"; open -a "$A"; sleep 30
pgrep -fl 'GoldenGateStart|prepare\.py|Xcode-Locations/.*/MacOS|Xcode-27.2' | cut -c1-150
echo "Lansare.log:"; tail -6 "$L/Lansare.log" 2>/dev/null | cut -c1-200
pgrep -f 'Xcode-Locations/.*/MacOS|Xcode-27.2.app/Contents/MacOS/Xcode' >/dev/null && echo GG_C2_30=PASS || echo "GG_C2_30=FAIL (Xcode nu rulează după 30 s; rollback: același script cu --revert)"

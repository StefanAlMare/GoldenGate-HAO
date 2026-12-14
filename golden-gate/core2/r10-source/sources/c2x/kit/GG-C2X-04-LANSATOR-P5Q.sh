#!/bin/bash
# GG-C2X-04-LANSATOR-P5Q R2 (R2 14.12 04:25: interpretorul se caută în lansator cu python3.14, nu cu strings — strings/lipo din /usr/bin sunt intrări CLT prin xcrun, care pe Core 2 nu merg până la PATCH-014; R1 a sărit astfel pasul 3 și lansarea a dat „Xcode prepare exec: No such file or directory”; verificarea finală citește acum eroarea lansatorului) · CORE2 · în Golden (C2N-B) ca gg-user, fără sudo. Lansatorul Xcode, rețeta MBP91 (GG-ISS-020/ISS-053) așa cum a mers pe
# vechiul Core 2, într-o singură trecere în ordinea finală (GG-C2-32 + GG-C2-34 + GG-C2-30, PATCH-019):
#   1 dosarele de lucru ale lansatorului (~/Library/Application Support/GoldenGate/Xcode-Locations/Sessions);
#   2 proiecția fixă v1-d82da1eaba5f8a885a4a/Xcode.app: legături spre Xcode-27.2.app/Contents, MacOS/hao = /usr/libexec/hao al Golden (Penryn),
#     MacOS/Xcode = executabilul real, Developer = dosar real cu legături (0700, cerința private_dir);
#   3 interpretorul din GoldenGateStart: python3.12 HAO (lipsă pe Core 2) → /opt/local/bin/python3.14 (MacPorts), pe loc, cu NUL; semnare ad hoc;
#   4 lsregister pe lansator; xcodebuild -version prin proiecție; Xcode pornit din Aplicații, viu după 60 s.
# Rezervă întâi (~/Developer/GG-LSSLICE/lansator-c2x-04); --revert pune lansatorul înapoi și șterge proiecția.
set -u; export PATH="$HOME/Developer/GG-C2-TC/CommandLineTools/usr/bin:/usr/bin:/bin:/usr/sbin:/sbin"
A=/Applications/Xcode.app; G="$A/Contents/MacOS/GoldenGateStart"; X=/Applications/Xcode-27.2.app/Contents
PY=/opt/local/bin/python3.14; OLD=/usr/local/lib/hao/python/bin/python3.12; HAO=/usr/libexec/hao
S="$HOME/Library/Application Support/GoldenGate"; B="$S/Xcode-Locations"; V="$B/v1-d82da1eaba5f8a885a4a"; C="$V/Xcode.app/Contents"
BK="$HOME/Developer/GG-LSSLICE/lansator-c2x-04"
LS=/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister
t(){ perl -e 'alarm shift; exec @ARGV' "$@"; }
die(){ echo "OPRIT: $*"; echo GG_C2X_04=FAIL; exit 1; }
[ "$(sw_vers -buildVersion)" = 26B131 ] && [ "$(id -u)" = 501 ] || die "altă mașină/utilizator"
pgrep -f 'GoldenGateStart|Xcode-Locations/.*/MacOS/(Xcode|hao)|Xcode-27.2.app/Contents/MacOS/Xcode' >/dev/null && die "Xcode rulează, închide-l (⌘Q)"
if [ "${1:-}" = --revert ]; then
  [ -d "$BK/Xcode.app" ] && rm -rf "${A:?}" && ditto "$BK/Xcode.app" "$A" && echo "lansator restaurat din rezervă"
  rm -rf "${V:?}" && echo "proiecția ștearsă"; t 60 $LS -f "$A"; echo GG_C2X_04=REVERT; exit 0; fi
[ -x "$PY" ] || die "lipsește $PY (întâi GG-C2X-01)"; [ -x "$HAO" ] && [ -d "$X/Developer" ] && [ -x "$G" ] || die "lipsește /usr/libexec/hao, Xcode-27.2.app sau lansatorul (întâi GG-C2X-02 copiere)"
mkdir -p "$BK"; [ -d "$BK/Xcode.app" ] || ditto "$A" "$BK/Xcode.app" || die "rezerva lansatorului"
echo "-- 1 dosarele de lucru"; mkdir -p "$B/Sessions" && echo "   $B/Sessions"
echo "-- 2 proiecția"
[ -e "$V" ] && { echo "   există, o refac"; rm -rf "${V:?}"; }
( umask 077; mkdir -p "$C/MacOS" "$C/Developer" )
for e in "$X"/*; do n=$(basename "$e"); case $n in MacOS|Developer) ;; *) ln -s "$e" "$C/$n";; esac; done
for e in "$X"/Developer/*; do ln -s "$e" "$C/Developer/$(basename "$e")"; done
cp "$HAO" "$C/MacOS/hao"; ln -s "$X/MacOS/Xcode" "$C/MacOS/Xcode"; chmod 700 "$C/MacOS/hao"
chmod 700 "$B" "$V" "$V/Xcode.app" "$C" "$C/MacOS" "$C/Developer"
echo "   Contents: $(ls "$C" | tr '\n' ' ')"
INTERP=$("$PY" -I -B -c 'import re,sys; print(" ".join(sorted({m.decode() for m in re.findall(rb"/[\x21-\x7e]*python3\.[0-9]+(?=\x00)", open(sys.argv[1],"rb").read())})))' "$G")
echo "-- 3 interpretorul din GoldenGateStart: ${INTERP:-NICIUNUL GĂSIT}"
[ -n "$INTERP" ] || die "nu găsesc calea interpretorului în GoldenGateStart"
case " $INTERP " in *" $OLD "*) ARE_OLD=1;; *) ARE_OLD=0;; esac
if [ $ARE_OLD = 1 ] && [ ! -e "$OLD" ]; then
  IMP=$(grep -E '^(import|from) ' "$A/Contents/Resources/GoldenGate/prepare.py" | sort -u)
  "$PY" -I -B -S -c "$IMP" || die "prepare.py nu se importă cu $PY"
  "$PY" -I -B - "$G" "$OLD" "$PY" <<'PYX' || die "înlocuirea interpretorului"
import sys,os
g,old,new=sys.argv[1],sys.argv[2].encode(),sys.argv[3].encode(); d=bytearray(open(g,"rb").read())
if d.count(old+b"\0")!=1 or len(new)>=len(old): sys.exit("șir negăsit exact o dată")
i=d.find(old+b"\0"); d[i:i+len(old)+1]=new+b"\0"*(len(old)+1-len(new)); open(g+".nou","wb").write(d); os.chmod(g+".nou",0o755); os.replace(g+".nou",g); print("   înlocuit la",i)
PYX
  codesign --force --sign - --preserve-metadata=identifier,entitlements,flags,runtime "$A" 2>&1 | grep -v '^dyld' | tail -1
elif [ "$INTERP" = "$PY" ]; then echo "   deja $PY"
else for i in $INTERP; do [ -x "$i" ] || die "interpretorul $i din lansator lipsește pe Core 2 și nu e calea cunoscută $OLD"; done; echo "   interpretorul din lansator există pe disc, neatins"; fi
echo "-- 4 verificare"
t 60 $LS -f "$A"; codesign --verify --strict "$A" 2>/dev/null && echo "   semnătura lansatorului validă" || die "semnătura lansatorului (--revert readuce originalul)"
xv=$(t 300 env -i HOME="$HOME" PATH=/usr/bin:/bin DEVELOPER_DIR="$C/Developer" "$C/MacOS/hao" -- "$C/Developer/usr/bin/xcodebuild" -version 2>&1 | grep -v -e '^hao:' -e '^dyld' | head -1)
echo "   xcodebuild -version prin proiecție: ${xv:-nimic}"
LO=$(open -a "$A" 2>&1); sleep 60; echo "$LO" | grep -v '^dyld' | head -3
tail -4 "$(ls -td "$B"/Sessions/Single-* 2>/dev/null | head -1)/Lansare.log" 2>/dev/null | cut -c1-200
pgrep -fl 'Xcode-Locations/.*/MacOS' | cut -c1-150
LL=$(tail -20 "$(ls -td "$B"/Sessions/Single-* 2>/dev/null | head -1)/Lansare.log" 2>/dev/null)
if printf '%s\n%s\n' "$LO" "$LL" | grep -q -E 'prepare exec|Pregătirea sesiunii a eșuat'; then die "lansatorul nu și-a putut porni pregătirea (interpretorul); rollback: --revert"
elif pgrep -f 'Xcode-Locations/.*/MacOS' >/dev/null; then echo "   Xcode pornit prin lansator și viu după 60 s (rămâne deschis)"; echo GG_C2X_04=PASS
else case "$xv" in "Xcode 27.2"*) echo "   lansarea din SSH nu a ajuns la sesiunea grafică; proiecția și xcodebuild sunt bune: deschide Xcode din Aplicații"; echo GG_C2X_04=PASS_FARA_GUI;;
  *) die "Xcode nu rulează după 60 s și xcodebuild prin proiecție nu răspunde (rollback: --revert)";; esac; fi

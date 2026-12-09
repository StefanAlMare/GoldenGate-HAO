#!/bin/bash
# GG-ISS045-R1 remote (MacBook). Probă PRIVATĂ a candidatului GG-METAL-LOWPOWER-ROUTE r1 (GG-ISS-045).
# O COPIE a TextMate (sau Open Core Configurator) cu bundle id de probă, semnată ad hoc, pornită o dată RECE cu
# adaptorul candidat inserat (DYLD_INSERT_LIBRARIES, alt install_name, deci nu se ciocnește cu cel din cache).
# Nu se instalează nimic, fără sudo; originalul, macOS, HAO, PSP, OCLP, EFI neatinse. La final se șterge tot.
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
D="$HOME/Developer/GG-ISS045-R1"; cd "$D" || exit 1; mkdir -p rap
say(){ printf '[%s] %s\n' "$(date +%T)" "$*" >> "$D/rap/progres.txt"; }
C=$(getconf DARWIN_USER_CACHE_DIR); S=$(cat stamp.txt)
if [ -d /Applications/TextMate.app ]; then SRC=/Applications/TextMate.app; EXE=TextMate
elif [ -d "/Applications/OpenCore Configurator.app" ]; then SRC="/Applications/OpenCore Configurator.app"; EXE="OpenCore Configurator"
else say "STOP: nici TextMate, nici OCC în /Applications"; touch rap/GATA; exit 1; fi
BID="com.gg.iss045.r1.$S"; echo "$SRC $BID" > rap/bundle.txt
ditto "$SRC" "$D/X.app" || { say "STOP: copiere"; touch rap/GATA; exit 1; }
plutil -replace CFBundleIdentifier -string "$BID" "$D/X.app/Contents/Info.plist"
xattr -cr "$D/X.app"; codesign -f -s - --deep "$D/X.app" > rap/semn.txt 2>&1
codesign -dv "$D/X.app" 2>&1 | egrep 'Identifier|flags' >> rap/semn.txt
chmod 644 "$D/"*.dylib   # 09.12 R6E: fără copia Kepler lângă candidat (R5B: result=2, INCONCLUSIV); Kepler se armează din /usr/lib/hao prin adaptorul din cache
{ shasum -a 256 cand.dylib /usr/lib/hao/libGGKeplerFramebuffer.dylib; dwarfdump --uuid cand.dylib; uptime
  system_profiler SPDisplaysDataType 2>/dev/null | egrep -i 'Chipset|Main Display|Online'; pmset -g | egrep -i gpuswitch
  diskutil info / 2>/dev/null | awk -F': *' '/Snapshot UUID/{print "snapshot "$2; exit}'; } > rap/context.txt 2>&1
say "rulare rece ($BID)"
log stream --style compact --predicate 'process == "MTLCompilerService" AND eventMessage CONTAINS "Compilation"' > rap/mtl.txt 2>&1 & LS=$!
log stream --style compact --predicate "processImagePath CONTAINS \"$D/X.app\"" > rap/app-log.txt 2>&1 & LA=$!
sleep 2; T0=$(date +%s)
DYLD_INSERT_LIBRARIES="$D/cand.dylib" "$D/X.app/Contents/MacOS/$EXE" > rap/app-stdout.txt 2> rap/app-stderr.txt & AP=$!
t=0; liber=0; probat=0
while kill -0 $AP 2>/dev/null && [ $t -lt 240 ]; do
  sleep 5; t=$((t+5))
  M=$(ps -axo pid=,pcpu=,command= | awk '/[M]TLCompilerService/ && $2>30 {print $1; exit}')
  echo "t=$t compilator_ocupat_pid=${M:-0}" >> rap/ps.txt
  if [ -n "$M" ] && [ $probat = 0 ] && [ $t -ge 15 ]; then probat=1; sample "$M" 10 -file "$D/rap/sample-mtl.txt" >/dev/null 2>&1; fi
  if [ -z "$M" ] && [ $t -ge 25 ]; then liber=$((liber+1)); else liber=0; fi
  [ $liber -ge 3 ] && break
done
viu=0; kill -0 $AP 2>/dev/null && viu=1
echo "durata_pana_la_liniste_s=$(( $(date +%s) - T0 )) aplicatia_vie_la_final=$viu" > rap/durata.txt
vmmap $AP 2>/dev/null | egrep -i 'cand.dylib|libGGMetalABI|IGIL|GeForceMTL|AppleIntelHD4000' | awk '{print $NF}' | sort -u > rap/imagini.txt
kill $AP 2>/dev/null; sleep 2; kill -9 $AP 2>/dev/null; sleep 1; kill $LS $LA 2>/dev/null
say "curățare"
rm -rf "$C$BID" "$HOME/Library/Caches/$BID" "$HOME/Library/HTTPStorages/$BID" "$HOME/Library/Saved Application State/$BID.savedState" "$HOME/Library/WebKit/$BID" 2>/dev/null
defaults delete "$BID" >/dev/null 2>&1; rm -f "$HOME/Library/Preferences/$BID.plist"
rm -rf "$D/X.app" "$D/libGGKeplerFramebuffer.dylib"
ls -d "$C$BID" "$HOME/Library/Preferences/$BID.plist" "$D/X.app" > rap/curatare.txt 2>&1; echo "curățare terminată" >> rap/curatare.txt
say "gata"; touch rap/GATA

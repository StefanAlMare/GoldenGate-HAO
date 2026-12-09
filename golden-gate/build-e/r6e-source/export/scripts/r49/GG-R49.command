#!/bin/bash
# [MBP91] GG-R49 — probă PRIVATĂ pe MacBook. Nimic instalat; nu se atinge /usr, /Library, /System, Xcode, OCLP sau EFI.
# Lucrează doar în ~/Developer/GG-R49 (șters la final). Durată tipică 6–10 min, maximum 30.
#  A) xcodebuild pe pachet SwiftPM: testul H3 care până acum era imposibil (HAO ignoră HAO_IF_DIR pentru programele cu
#     library validation). O COPIE privată a lui xcodebuild, semnată ad-hoc (fără LV), într-o oglindă de Xcode din
#     legături simbolice, rulată prin copia privată a lui hao, cu unitățile date prin HAO_IF_DIR:
#       X0 = doar cele 9 instalate (martor; trebuie să reproducă unableToFind)
#       X1 = X97D (cele 9 + 88 din R45 + thunks.thunks + optional-data-nil.thunks) — candidatul de instalat
#       X2 = setul complet R32 fără SkyLight 21acabfa (doar dacă X1 nu trece: spune dacă lista R45 e incompletă)
#     Dacă X1/X2 trece: build complet al pachetului (x86_64) și rularea produsului.
#  B) Recensământul refuzurilor HAO (jurnalul public com.hao/refusal, 24 h) pe toate procesele traduse; MenuBarAgent separat.
#  C) USDZ: Quick Look (miniatură + panou) și Preview pe un cub USDZ valid (generat pe iMac, usdchecker Success) și pe un
#     USDZ de sistem; procesele în viață, ferestrele, crash-urile noi și refuzurile HAO din fereastra probei.
set -u
D="$HOME/Desktop/Golden/GG-MBP91-R49"; R="$D/rapoarte"; mkdir -p "$R"; OUT="$R/Raport-R49-$(date +%Y%m%d-%H%M%S).txt"
CP="/tmp/gg-r49-%C"
IFT="$HOME/Desktop/Golden/GG-SWIFT-CC-R5/GG-R32/hao-if-497f126.tar.gz"; IFT_SHA=756160d6b10155d1621ce385b17f64137fed11e5bee9b6484384abff8df61fe0
UL="$HOME/Desktop/Golden/GG-SWIFT-CC-R5/GG-R45/units-xcodebuild.txt"
read -r -d '' PULS <<'PEOF'
RP=$1
ps -ax -o pid=,ppid=,etime=,comm= 2>/dev/null | awk -v r="$RP" '
function sec(e,  a,n,d,s,i,x){d=0; if(index(e,"-")){split(e,x,"-"); d=x[1]; e=x[2]} n=split(e,a,":"); s=0; for(i=1;i<=n;i++) s=s*60+a[i]; return d*86400+s}
{ pp[$1]=$2; et[$1]=$3; c=$4; for(i=5;i<=NF;i++) c=c" "$i; n=split(c,b,"/"); cm[$1]=b[n] }
END{ d[r]=1; ch=1; while(ch){ch=0; for(p in pp) if(!(p in d) && (pp[p] in d)){d[p]=1; ch=1}}
 best=""; bs=1e12; for(p in d){ if(p==r) continue; x=cm[p]; if(x ~ /^-?(bash|sh|perl|sleep|ps|awk|sed|cat|lsof|grep|tr|sort|wc|date|env|uniq|head|tail|cut)$/) continue; s=sec(et[p]); if(s<bs){bs=s; best=x" (pid "p", de "et[p]")"} }
 printf "%s", (best==""?"niciunul vizibil":best) }'
PEOF
read -r -d '' REMOTE <<'EOF'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
W="$HOME/Developer/GG-R49"
echo "VIATA_R49 $(date '+%F %T') pid $$"
[ -d "$W" ] || { echo "STOP: lipsește $W"; echo GG_R49_REMOTE_END; exit 1; }
cd "$HOME"; exec > >(while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done) 2>&1
cd "$W" || { echo "STOP: nu pot intra în $W"; echo GG_R49_REMOTE_END; exit 1; }
T0=$(date +%s); STAMP=$(date '+%Y-%m-%d %H:%M:%S')
t(){ perl -e 'my $s=shift; my $p=fork; if(!$p){setpgrp(0,0); exec @ARGV or exit 127} $SIG{ALRM}=sub{kill "KILL",-$p; exit 124}; alarm $s; waitpid $p,0; my $r=$?; exit(($r & 127) ? 128+($r & 127) : $r>>8)' "$@"; }
sig(){ case $1 in 124) echo "TIMEOUT";; 12[89]|13[0-9]|14[0-9]) echo "semnal $(( $1-128 ))";; *) echo "rc=$1";; esac; }
mine(){ { t 30 lsof -w -a -u "$(id -un)" -d cwd -Fpn 2>/dev/null | awk -v w="$W" '/^p/{p=substr($0,2)} /^n/ && index($0,w)==2 {print p}'; pgrep -f "$W/(DD-|SP-|rb-|Pkg|Xm.app|bin2|ql-)" 2>/dev/null; } | grep -v -x -E "$$|$PPID" | sort -u | tr '\n' ' '; }
MYPG=$(ps -o pgid= -p $$ | tr -d ' ')
alive(){ for p in $1; do kill -0 $p 2>/dev/null || continue; [ "$(ps -o pgid= -p $p 2>/dev/null | tr -d ' ')" = "$MYPG" ] && continue; printf '%s ' $p; done; }
clean(){ o=$(alive "$(mine)"); [ -n "$o" ] && kill -9 $o 2>/dev/null; sleep 1; r=$(alive "$(mine)"); [ -z "$r" ] && echo "    curat" || echo "    ATENȚIE rămas: $r"; }
PREV_WAS=0; pgrep -x Preview >/dev/null && PREV_WAS=1
fin(){ clean; if [ $PREV_WAS = 0 ] && pgrep -x Preview >/dev/null; then pkill -x Preview; fi; cd "$HOME"; rm -rf "$W"; echo GG_R49_REMOTE_END; }
stop(){ echo "STOP: $1"; fin; exit 0; }
flt(){ grep -v -E '^(hao-swift-audit|GG_E_R[0-9]_ABI|GG_KEPLER|hao: unresolved import|hao\[.*Swift value survey|hao: call-site layout)'; }
APP=$(ls -d /Applications/Xcode-27*.app 2>/dev/null | tail -1); DEV="$APP/Contents/Developer"
CLT=/Library/Developer/CommandLineTools
for f in "$DEV/usr/bin/xcodebuild" /usr/libexec/hao /usr/bin/codesign; do [ -e "$f" ] || stop "lipsește $f"; done
echo "start $(date +%T); sistem $(sw_vers -productVersion) ($(sysctl -n kern.osversion)); libhao $(shasum -a 256 /usr/lib/hao/libhao.dylib | cut -c1-8); if/: $(ls /usr/lib/hao/if | wc -l | tr -d ' ') fișiere; definiții: $(ls '/Library/Application Support/hao/definitions' 2>/dev/null | tr '\n' ' ')"
echo "Xcode: $APP; load: $(sysctl -n vm.loadavg | tr -d '{}')"

echo; echo "=== 0. pregătire: unitățile, copia hao, oglinda Xcode cu xcodebuild semnat ad-hoc (maximum 2 min)"
mkdir -p r32 && tar xzf hao-if.tar.gz -C r32 && [ -d r32/if ] || stop "despachetarea unităților a eșuat"
mkdir -p dX0 dX1 dX2
cp /usr/lib/hao/if/* dX0/ || stop "nu pot copia /usr/lib/hao/if"
cp dX0/* dX1/; for u in $(awk -F'\t' '$1 ~ /^NECESAR/{print $2}' units-x.txt); do [ -e dX1/$u ] || cp r32/if/$u dX1/; done
cp r32/if/thunks.thunks r32/if/optional-data-nil.thunks dX1/
cp r32/if/* dX2/; rm -f dX2/21acabfab6cc3ec9a3cf6d4d6b637f5a; cp -f dX0/* dX2/
echo "  X0=$(ls dX0 | wc -l | tr -d ' ') fișiere, X1=$(ls dX1 | wc -l | tr -d ' '), X2=$(ls dX2 | wc -l | tr -d ' ') (fără SkyLight; cele 9 instalate au prioritate)"
mkdir -p bin2 && cp /usr/libexec/hao bin2/hao || stop "nu pot copia /usr/libexec/hao"
M="$W/Xm.app/Contents"; mkdir -p "$M/Developer/usr/bin"
for e in "$APP/Contents/"*; do b=${e##*/}; [ "$b" = Developer ] || ln -s "$e" "$M/$b"; done
for e in "$DEV/"*; do b=${e##*/}; [ "$b" = usr ] || ln -s "$e" "$M/Developer/$b"; done
for e in "$DEV/usr/"*; do b=${e##*/}; [ "$b" = bin ] || ln -s "$e" "$M/Developer/usr/$b"; done
for e in "$DEV/usr/bin/"*; do b=${e##*/}; [ "$b" = xcodebuild ] || ln -s "$e" "$M/Developer/usr/bin/$b"; done
XB="$M/Developer/usr/bin/xcodebuild"; cp "$DEV/usr/bin/xcodebuild" "$XB" && t 60 /usr/bin/codesign -s - -f "$XB" >/dev/null 2>cs.err || { cat cs.err | head -3; stop "semnarea ad-hoc a copiei xcodebuild a eșuat"; }
echo "  copia xcodebuild: arhitecturi $(lipo -archs "$XB" 2>&1); semnătură: $(codesign -dv "$XB" 2>&1 | grep -E '^(Signature|CodeDirectory)' | sed 's/CodeDirectory v=[0-9]* size=[0-9]* //' | tr '\n' ' ' | cut -c1-120)"
echo "  rpath-uri: $(otool -l "$XB" 2>/dev/null | awk '/LC_RPATH/{getline;getline;print $2}' | tr '\n' ' ')"
mkdir -p Pkg/Sources/ggpkg
printf '// swift-tools-version:5.9\nimport PackageDescription\nlet package = Package(name: "ggpkg", targets: [ .executableTarget(name: "ggpkg") ])\n' > Pkg/Package.swift
printf 'print("GG_PKG_OK")\n' > Pkg/Sources/ggpkg/main.swift

echo; echo "=== A. xcodebuild -resolvePackageDependencies prin copia ad-hoc (fiecare maximum 240 s)"
rb(){ local n=$1 d=$2 s rc; s=$(date +%s); echo "pornește $n (HAO_IF_DIR=$d)"
  ( cd "$W/Pkg" && t 240 env HAO_VERBOSE=1 HAO_IF_DIR="$W/$d" DEVELOPER_DIR="$DEV" "$W/bin2/hao" -- "$XB" -resolvePackageDependencies -scheme ggpkg -derivedDataPath "$W/DD-$n" -clonedSourcePackagesDirPath "$W/SP-$n" -resultBundlePath "$W/rb-$n.xcresult" ) > $n.out 2>&1; rc=$?
  echo "--- $n: $(sig $rc) în $(( $(date +%s)-s )) s; unități din HAO_IF_DIR încărcate: $(grep -c "interface unit $W/$d/" $n.out); respinse: $(grep -c 'interface unit .* rejected' $n.out); refuzuri: $(grep -c 'hao-refusal' $n.out)"
  grep -i -E 'HAO_IF_DIR ignored|library validation' $n.out | sort -u | head -3 | cut -c1-200 | sed 's/^/    hao: /'
  grep -i -E 'required generated thunk|rejected' $n.out | sed 's/0x[0-9a-f]*/0x…/g' | sort | uniq -c | sort -rn | head -4 | cut -c1-200 | sed 's/^/    hao: /'
  flt < $n.out | grep -E 'unableToFind|error:|Resolved|resolved|SUCCEEDED|FAILED' | head -4 | cut -c1-220 | sed 's/^/    /'
  clean; return $rc; }
rb X0 dX0; X0=$?
rb X1 dX1; X1=$?
X2=-; if [ $X1 != 0 ]; then rb X2 dX2; X2=$?; fi
OKD=""; [ $X1 = 0 ] && OKD=dX1; [ -z "$OKD" ] && [ "$X2" = 0 ] && OKD=dX2
if [ -n "$OKD" ]; then
  echo; echo "--- A+. build complet al pachetului cu $OKD (x86_64, maximum 600 s), apoi rularea produsului"
  s=$(date +%s); ( cd "$W/Pkg" && t 600 env HAO_IF_DIR="$W/$OKD" DEVELOPER_DIR="$DEV" "$W/bin2/hao" -- "$XB" build -scheme ggpkg -destination 'platform=macOS,arch=x86_64' -derivedDataPath "$W/DD-B" -clonedSourcePackagesDirPath "$W/SP-B" ARCHS=x86_64 ) > B.out 2>&1; rb=$?
  echo "  build: $(sig $rb) în $(( $(date +%s)-s )) s"; flt < B.out | grep -E 'error:|BUILD SUCCEEDED|BUILD FAILED|unableToFind' | head -4 | cut -c1-220 | sed 's/^/    /'
  P=$(find "$W/DD-B" -type f -name ggpkg -perm -u+x 2>/dev/null | head -1)
  [ -n "$P" ] && echo "  produs: $(lipo -archs "$P" 2>&1); rulare: $(t 30 "$P" 2>&1 | tail -1)" || echo "  produs: negăsit"
  clean
fi

echo; echo "=== B. refuzuri HAO în ultimele 24 h (jurnal public com.hao, maximum 3 min)"
t 180 log show --last 24h --style compact --predicate 'subsystem == "com.hao" AND category == "refusal"' > ref.log 2>/dev/null; echo "  linii: $(grep -c . ref.log)"
awk '{for(i=1;i<=NF;i++) if($i ~ /\[[0-9]+:[0-9a-f]+\]$/){p=$i; sub(/\[.*/,"",p); print p; break}}' ref.log | sort | uniq -c | sort -rn | head -12 | sed 's/^/    /'
echo "  MenuBarAgent: pid $(pgrep -x MenuBarAgent | tr '\n' ' ')pornit $(ps -o lstart= -p "$(pgrep -x MenuBarAgent | head -1)" 2>/dev/null); refuzuri 24 h: $(grep -c 'MenuBarAgent' ref.log)"
grep 'MenuBarAgent' ref.log | sed -E 's/^.*(MenuBarAgent\[[0-9]+:[0-9a-f]+\] *)//; s/0x[0-9a-f]+/0x…/g' | cut -c1-170 | sort | uniq -c | sort -rn | head -6 | sed 's/^/    /'
echo "  crash-uri 7 zile: MenuBarAgent $(find ~/Library/Logs/DiagnosticReports /Library/Logs/DiagnosticReports -name 'MenuBarAgent*' -mtime -7 2>/dev/null | wc -l | tr -d ' '), ControlCenter $(find ~/Library/Logs/DiagnosticReports /Library/Logs/DiagnosticReports -name 'ControlCenter*' -mtime -7 2>/dev/null | wc -l | tr -d ' '), Dock $(find ~/Library/Logs/DiagnosticReports /Library/Logs/DiagnosticReports -name 'Dock*' -mtime -7 2>/dev/null | wc -l | tr -d ' ')"

echo; echo "=== C. USDZ în Quick Look și Preview"
for b in /System/Applications/Preview.app/Contents/MacOS/Preview /System/Library/CoreServices/QuickLookUIService.app/Contents/MacOS/QuickLookUIService; do echo "  $(basename $b): $(lipo -archs $b 2>&1)"; done
find /System/Library/Frameworks/QuickLook*.framework /System/Library/PrivateFrameworks/QuickLook*.framework /System/Library/ExtensionKit /System/Library/CoreServices/*.app -maxdepth 6 -name '*.appex' 2>/dev/null | grep -i -E '3d|usd|scene|reality|model' | while read x; do n=$(defaults read "$x/Contents/Info" CFBundleExecutable 2>/dev/null); echo "  extensie: ${x#/System/Library/} [$(lipo -archs "$x/Contents/MacOS/$n" 2>&1)]"; done | head -6
echo "  CoreUSDEdit pe disc: $([ -e /System/Library/PrivateFrameworks/CoreUSDEdit.framework ] && echo DA || echo nu)"
SYSU=$(ls /System/iOSSupport/System/Library/Frameworks/PencilKit.framework/Versions/A/Resources/*.usdz 2>/dev/null | head -1)
mkdir -p ql-out; cp cub.usdz ql-out/GG-R49-cub.usdz; [ -n "$SYSU" ] && cp "$SYSU" ql-out/GG-R49-sistem.usdz
for f in ql-out/*.usdz; do s=$(date +%s); t 60 qlmanage -t -s 256 -o ql-out "$f" > ql.log 2>&1; r=$?
  p=$(ls ql-out/$(basename "$f").png 2>/dev/null); echo "  miniatură $(basename "$f"): $(sig $r) în $(( $(date +%s)-s )) s; $( [ -n "$p" ] && echo "PNG $(sips -g pixelWidth -g pixelHeight "$p" 2>/dev/null | awk '/pixel/{printf "%s ",$2}')$(stat -f %z "$p") B" || echo "fără PNG: $(grep -v '^$' ql.log | tail -1 | cut -c1-120)")"; done
echo "  >>> UITE-TE ACUM LA MACBOOK: se deschide cubul portocaliu în Preview (20 s), apoi în panoul Quick Look (15 s)."
open -a Preview "$W/ql-out/GG-R49-cub.usdz" 2>&1 | head -2; sleep 20
pp=$(pgrep -x Preview | head -1); echo "  Preview: $([ -n "$pp" ] && echo "în viață (pid $pp, $(ps -o %cpu=,rss= -p $pp | awk '{printf "CPU %s%%, %d MB", $1, $2/1024}'))" || echo "NU MAI RULEAZĂ")"
./gg-win Preview | sed 's/^/    /'
[ $PREV_WAS = 1 ] && echo "  (Preview era deja deschis înainte: fereastra cubului rămâne deschisă, o închizi tu)"
( t 20 qlmanage -p "$W/ql-out/GG-R49-cub.usdz" > qlp.log 2>&1 ) & sleep 15
./gg-win | grep -i -E 'quick|ql|qlmanage|preview' | sed 's/^/    /'; echo "  panou Quick Look: $(pgrep -f 'qlmanage -p' >/dev/null && echo 'qlmanage în viață' || echo "qlmanage ieșit ($(tail -1 qlp.log | cut -c1-100))")"
pkill -f "qlmanage -p $W" 2>/dev/null; wait 2>/dev/null
echo "  crash-uri noi de la $STAMP:"; find ~/Library/Logs/DiagnosticReports /Library/Logs/DiagnosticReports -newermt "$STAMP" -type f 2>/dev/null | sed 's#.*/#    #' | head -8
echo "  refuzuri și mesaje HAO în fereastra probei (Preview/QuickLook/Thumbnail):"
t 90 log show --start "$STAMP" --style compact --predicate '(subsystem == "com.hao") OR (process CONTAINS "Preview" AND eventMessage CONTAINS[c] "usd") OR (process CONTAINS "QuickLook" AND messageType == error) OR (process CONTAINS "Thumbnail" AND messageType == error)' 2>/dev/null | grep -v -E '^(Timestamp|Filtering)' | sed -E 's/^[0-9-]+ [0-9:.]+ +[A-Za-z]+ +//; s/0x[0-9a-f]+/0x…/g' | cut -c1-180 | sort | uniq -c | sort -rn | head -10 | sed 's/^/    /'
echo; echo "=== D. citire automată"
if [ $X0 = 0 ]; then echo "  A: martorul X0 trece și el: semnarea ad-hoc singură schimbă rezultatul; H3 neclar (vezi X0.out)."
elif [ $X1 = 0 ]; then echo "  A: H3 DOVEDIT. Cu X97D, xcodebuild găsește swift; candidatul GG-CORE-IF-XCODEBUILD repară defectul."
elif [ "$X2" = 0 ]; then echo "  A: H3 DOVEDIT, dar lista R45 e INCOMPLETĂ: trece doar setul complet. Se reface lista (diferența X2−X1)."
elif grep -q 'HAO_IF_DIR ignored' X1.out; then echo "  A: unitățile tot refuzate (copia nu a ieșit din library validation); H3 netestat."
else echo "  A: unitățile au fost acceptate și eroarea rămâne în X1 și X2: H3 INFIRMAT. X97D NU repară xcodebuild; nu se instalează pentru asta."; fi
echo "REZULTAT R49 (sfârșit $(date +%T), $(( $(date +%s)-T0 )) s)"
fin
EOF
{
echo "GG_R49 start $(date '+%F %T')"
[ "$(shasum -a 256 "$IFT" | cut -c1-64)" = "$IFT_SHA" ] || { echo "STOP: arhiva unităților $IFT lipsește sau are alt hash"; exit 1; }
for f in "$UL" "$D/gg-cub.usdz" "$D/gg-win"; do [ -f "$f" ] || { echo "STOP: lipsește $f"; exit 1; }; done
. "$HOME/Desktop/Golden/GG-RETEA/gg-macbook.sh" || { echo "STOP: lipsește GG-RETEA/gg-macbook.sh"; exit 1; }
gg_mb_gaseste "${1:-}" || { echo "STOP: MacBook-ul nu a fost găsit în rețea"; exit 1; }; TARGET="$GG_MB_TINTA"
SSH=(ssh -o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=40 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=60m "${GG_MB_SSHID[@]}" "$TARGET")
echo "[$(date +%T)] țintă: $TARGET (dacă cere parola MacBook-ului, scrie-o o dată)"
busy=$("${SSH[@]}" 'pgrep -f "Developer/GG-[A-Z0-9]|GG-R6C|GG-GENRES|r5f3|gg-snapshot" | tr "\n" " "' 2>/dev/null) || { echo "STOP: MacBook-ul nu răspunde prin SSH"; exit 1; }
[ -z "${busy// /}" ] || { echo "STOP: pe MacBook rulează încă altă probă sau instalare (pid $busy). Lasă-le să termine."; ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1; exit 1; }
"${SSH[@]}" 'rm -rf "$HOME/Developer/GG-R49" /tmp/gg-r49.txt /tmp/gg-r49-puls.sh; mkdir -p "$HOME/Developer/GG-R49"' 2>&1
printf '%s\n' "$PULS" | "${SSH[@]}" 'cat > /tmp/gg-r49-puls.sh' 2>&1
echo "[$(date +%T)] copiez unitățile R32, lista R45, cubul USDZ și unealta de ferestre"
scp -q -o ControlPath="$CP" "${GG_MB_SSHID[@]}" "$IFT" "$TARGET:Developer/GG-R49/hao-if.tar.gz" && scp -q -o ControlPath="$CP" "${GG_MB_SSHID[@]}" "$UL" "$TARGET:Developer/GG-R49/units-x.txt" \
 && scp -q -o ControlPath="$CP" "${GG_MB_SSHID[@]}" "$D/gg-cub.usdz" "$TARGET:Developer/GG-R49/cub.usdz" && scp -q -o ControlPath="$CP" "${GG_MB_SSHID[@]}" "$D/gg-win" "$TARGET:Developer/GG-R49/gg-win" \
 || { echo "STOP: copierea pe MacBook a eșuat"; exit 1; }
st=$(printf '%s' "$REMOTE" | "${SSH[@]}" 'chmod +x "$HOME/Developer/GG-R49/gg-win"; cat > "$HOME/Developer/GG-R49/r49.sh"; nohup bash "$HOME/Developer/GG-R49/r49.sh" > /tmp/gg-r49.txt 2>&1 & echo "@@PID $!"' 2>&1)
RP=$(printf '%s\n' "$st" | sed -n 's/^@@PID \([0-9][0-9]*\)$/\1/p' | tail -1)
[ -n "$RP" ] || { echo "STOP: pornirea pe MacBook a eșuat: $st"; exit 1; }
echo "[$(date +%T)] pornit pe MacBook (pid $RP); aștept prima linie (maximum 30 s)"
ok=0; for i in 1 2 3 4 5 6; do sleep 5; "${SSH[@]}" 'grep -q "^VIATA_R49" /tmp/gg-r49.txt 2>/dev/null' && { ok=1; break; }; done
if [ $ok = 0 ]; then
  echo "STOP: testul de viață a eșuat: în 30 s scriptul de pe MacBook n-a scris prima linie."
  "${SSH[@]}" "kill -9 $RP 2>/dev/null; head -c 600 /tmp/gg-r49.txt; rm -rf \$HOME/Developer/GG-R49" 2>&1 | sed 's/^/    /'
  ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1; echo "GG_R49_END (eșuat la testul de viață)"; exit 1
fi
echo "[$(date +%T)] test de viață trecut"
n=0; fin=0; T0=$(date +%s); last=$T0; lastp=$T0; last2=$T0; pas="(start)"; fail=0
for i in $(seq 1 180); do
  sleep 10
  chunk=$("${SSH[@]}" "f=/tmp/gg-r49.txt; c=\$(wc -l < \$f 2>/dev/null | tr -d ' '); c=\${c:-0}; [ \$c -gt $n ] && sed -n \"$((n+1)),\${c}p\" \$f; echo \"@@C \$c\"; kill -0 $RP 2>/dev/null && echo '@@VIU 1' || echo '@@VIU 0'; echo \"@@PULS \$(bash /tmp/gg-r49-puls.sh $RP 2>/dev/null) | load \$(sysctl -n vm.loadavg 2>/dev/null | tr -d '{}' | awk '{print \$1, \$2, \$3}')\"" 2>/dev/null) || { fail=$((fail+1)); [ $fail -ge 6 ] && echo "[$(date +%T)] ATENȚIE: SSH nu răspunde de $((fail*10)) s"; continue; }
  fail=0
  c=$(printf '%s\n' "$chunk" | sed -n 's/^@@C \([0-9][0-9]*\)$/\1/p' | tail -1); [ -n "$c" ] || continue
  nou=$(printf '%s\n' "$chunk" | grep -v '^@@' | grep -v '^$'); [ -n "$nou" ] && { printf '%s\n' "$nou"; pas=$(printf '%s\n' "$nou" | grep -v -E '^\[[0-9:]+\] *$' | tail -1 | sed 's/^\[[0-9:]*\] *//' | cut -c1-90); }
  [ "$c" -gt "$n" ] && { n=$c; last=$(date +%s); lastp=$last; last2=$last; }
  printf '%s\n' "$chunk" | grep -q GG_R49_REMOTE_END && { fin=1; break; }
  if printf '%s\n' "$chunk" | grep -q '^@@VIU 0'; then
    sleep 2; rest=$("${SSH[@]}" "sed -n '$((n+1)),\$p' /tmp/gg-r49.txt" 2>/dev/null); [ -n "$rest" ] && printf '%s\n' "$rest"
    printf '%s\n' "$rest" | grep -q GG_R49_REMOTE_END && { fin=1; break; }
    echo "[$(date +%T)] STOP: procesul de pe MacBook (pid $RP) nu mai există și n-a ajuns la final"; break
  fi
  now=$(date +%s); fl=$(( now-last ))
  if [ $(( now-lastp )) -ge 30 ]; then lastp=$now
    pl=$(printf '%s\n' "$chunk" | sed -n 's/^@@PULS //p' | tail -1)
    echo "[$(date +%T)] (puls) pas: $pas · fără linii noi de $((fl/60))m$((fl%60))s · total $(( (now-T0)/60 ))m · activ: ${pl:-necunoscut}"; fi
  [ $(( now-last2 )) -ge 120 ] && { last2=$now; echo "[$(date +%T)] (iMac) fără linii noi de $((fl/60)) min; procesul de pe MacBook trăiește. Nu opresc nimic: pasul are propria limită de timp."; }
done
[ $fin = 1 ] || echo "ATENȚIE: R49 n-a terminat normal în 30 de minute; ieșirea rămâne pe MacBook în /tmp/gg-r49.txt"
[ $fin = 1 ] && "${SSH[@]}" 'rm -f /tmp/gg-r49.txt /tmp/gg-r49-puls.sh' 2>&1
ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1
echo "GG_R49_END $(date '+%F %T')"
} 2>&1 | tee "$OUT"
echo; echo "Raport: $OUT"

#!/bin/bash
# GG-SNAPSHOT-R3-Dupa — acceptanța de după pornirea MacBook-ului pe snapshotul creat de GG-SNAPSHOT-R3 (libhao R3 full d8a7b8c5,
# K1e, WSG r2, definițiile Dock 26B131-3, AOT v8 retras). Rulează pe iMac, lucrează pe MacBook prin SSH.
# Nu instalează și nu modifică nimic în sistem; scrie doar în ~/Developer/GG-SNAP-DUPA (șters la final). Raportul rămâne pe iMac.
# Ordinea = prioritatea lui owner:
#   pas 0 (≤60 s)   snapshotul de pornire, fișierele instalate, definițiile active, autentificarea, procesele sesiunii
#   pas 1 (≤90 s)   crash-uri de la pornire (WindowServer, loginwindow, ControlCenter, WeatherMenu, Dock, sharingd, nsurlsessiond,
#                   serviciul camerei...) + refuzuri HAO în jurnal
#   pas 2           Control Center: TU tragi sliderele; verific crash-ul
#   pas 3 (1 min)   WeatherMenu
#   pas 4           icoanele
#   pas 5 (≤12 min) toolchain: xcrun, A-SEC (V1–V4 față de nativ), DYLD la re-lansare (ca ld), LTO (GG_LTO 42), C/ObjC arm64, python3
#   pas 6           Partajează (sharingd)
#   pas 7 (≤8 min)  Vremea: pornire, fundal animat, miniatura hărții, harta mare
#   pas 8           Photo Booth și FaceTime: camera fără resetarea WindowServer
#   pas 9           Dock: programul _CPSEqualProcess prin HAO instalat (0 greșeli, unitatea din 26B131-3) + biluțe și Cmd+Tab
#   pas 10          AOT și performanța: regenerarea v10 (prima pornire) separat de starea stabilizată
# Argument opțional:  --scurt  (a doua pornire: pașii 0, 1, 9 și 10 + WeatherMenu exersat la cerere, Xcode ⌘B și nsurlsessiond după 10 min;
#                    cerut de handover-ul R4 07.12: WeatherMenu se reconfirmă doar exersat, nu doar fără crash)
# Progres live cu ora pe linii, test de viață în 30 s, puls la ~30 s fără linii noi. Întrebările apar aici; răspunzi cu o literă + Enter.
set -u
MOD=complet; TARGET=gg-user@192.0.2.10
for a in "$@"; do case "$a" in --scurt) MOD=scurt;; *@*) TARGET=$a;; *) echo "argument necunoscut: $a"; exit 2;; esac; done
D="$HOME/Desktop/Golden/GG-SNAPSHOT-R3/rapoarte"; mkdir -p "$D"
STAMP=$(date +%Y%m%d-%H%M%S); OUT="$D/Dupa-R3-$MOD-$STAMP.txt"; EV="$D/Dovezi-Dupa-R3-$MOD-$STAMP.tgz"
CP="/tmp/gg-snapd3-%C"
SSH=(ssh -o ConnectTimeout=30 -o ServerAliveInterval=30 -o ServerAliveCountMax=40 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=90m "$TARGET")
SNAPNOU=$(sed -n 's/.*"snapshot_nou": *"\([0-9A-Fa-f-]*\)".*/\1/p' "$HOME/Desktop/Golden/GG-SNAPSHOT-R3/GG-R3-reconciliere.json" 2>/dev/null | head -1)
read -r -d '' REMOTE <<'EOF'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
W="$HOME/Developer/GG-SNAP-DUPA"
echo "VIATA_SNAPD3 $(date '+%F %T') pid $$"
cd "$W" || { echo "STOP: nu pot intra în $W"; echo GG_SNAPD3_REMOTE_END; exit 1; }
exec > >(while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done) 2>&1
MOD=$(cat mod.txt 2>/dev/null); SNAPNOU=$(tr a-f A-F < snap.txt 2>/dev/null)
t(){ perl -e 'my $s=shift; my $p=fork; if(!$p){setpgrp(0,0); exec @ARGV or exit 127} $SIG{ALRM}=sub{kill "KILL",-$p; exit 124}; alarm $s; waitpid $p,0; my $r=$?; exit(($r & 127) ? 128+($r & 127) : $r>>8)' "$@"; }
sig(){ case $1 in 124) echo "TIMEOUT";; 13[0-9]|14[0-9]) echo "semnal $(( $1-128 ))";; *) echo "rc=$1";; esac; }
sha(){ shasum -a 256 "$1" 2>/dev/null | cut -c1-16; }
PASS=0; FAIL=0; INFO=0
ok(){ PASS=$((PASS+1)); echo "PASS  $*"; }; ko(){ FAIL=$((FAIL+1)); echo "FAIL  $*"; }; inf(){ INFO=$((INFO+1)); echo "INFO  $*"; }
mkdir -p dovezi; DR="$HOME/Library/Logs/DiagnosticReports"; DRS=/Library/Logs/DiagnosticReports
fin(){ echo; echo "REZULTAT R3-DUPA ($MOD): PASS=$PASS FAIL=$FAIL INFO=$INFO"
  echo "arhivez dovezile"; t 60 tar czf /tmp/gg-snapd3-dovezi.tgz -C "$W" dovezi 2>/dev/null && echo "dovezi: $(du -k /tmp/gg-snapd3-dovezi.tgz | cut -f1) KB"
  cd "$HOME"; rm -rf "$W"; echo GG_SNAPD3_REMOTE_END; exit 0; }
ask(){ rm -f "$W/ans-$1"; echo "@@ASK $1 $2 (? = nu știu / n-am apucat să văd)"; s=$(date +%s); while [ ! -f "$W/ans-$1" ] && [ $(( $(date +%s)-s )) -lt ${3:-180} ]; do sleep 1; done
  A=$(head -1 "$W/ans-$1" 2>/dev/null); echo "răspuns owner ($1): ${A:-fără răspuns}"; }
newcrash(){ find "$DR" "$DRS" -maxdepth 1 -name "$1-*.ips" -newer "$2" 2>/dev/null; }   # NUME MARCAJ
keep(){ newcrash "$1" "$2" | head -2 | while IFS= read -r f; do cp "$f" dovezi/ 2>/dev/null; echo "    $(basename "$f"): $(grep -a -m3 -o '"symbol" *: *"[^"]*"' "$f" | sed 's/"symbol" *: *//' | tr '\n' ' ')"; done; }
alive(){ pgrep -x "$1" >/dev/null; }
hx='function hx(s,  i,v){s=tolower(s); sub(/^0x/,"",s); v=0; for(i=1;i<=length(s);i++) v=v*16+index("0123456789abcdef",substr(s,i,1))-1; return v}'

echo "=== pas 0: snapshot, fișiere instalate, definiții, autentificare (≤60 s)"
BOOT=$(sysctl -n kern.boottime | sed 's/^{ sec = \([0-9]*\),.*/\1/'); echo "pornit la: $(date -r $BOOT '+%F %T'); uptime: $(uptime | sed 's/.*up/up/'); mod: $MOD"
[ "${BOOT:-0}" -gt 1700000000 ] 2>/dev/null || { echo "STOP: nu pot citi ora pornirii"; fin; }
touch -t $(date -r $BOOT +%Y%m%d%H%M.%S) tb
SU=$(diskutil info / 2>/dev/null | awk -F': *' '/Snapshot UUID/{print $2; exit}' | tr a-f A-F); echo "snapshot de pornire: ${SU:-?} (așteptat: ${SNAPNOU:-din raportul de aplicare})"
case "$SU" in 90FEAB55*|BE08ECE5*) ko "MacBook-ul a pornit pe un snapshot vechi ($SU), nu pe cel nou";;
  "") inf "snapshotul de pornire nu se vede în diskutil";;
  *) if [ -n "$SNAPNOU" ]; then [ "$SU" = "$SNAPNOU" ] && ok "pornit pe snapshotul R3 $SU" || ko "pornit pe $SU, nu pe snapshotul R3 $SNAPNOU"; else inf "pornit pe $SU (fără UUID așteptat de comparat)"; fi;;
esac
for x in "libhao.dylib d8a7b8c54ca0d356 libhao-R3-full" "libhao_identity.dylib 0c8c395f7f5b69c2 identitate" "libGGKeplerFramebuffer.dylib c3d4a1cdadd842d3 K1e" "libGGMetalABIIngress.dylib 97dc51c765677741 WSG-r2"; do
  set -- $x; h=$(sha "/usr/lib/hao/$1"); [ "$h" = "$2" ] && ok "$3 instalat ($1 = $2)" || ko "$1 = ${h:-lipsă}, aștept $2 ($3)"; done
h=$(sha /usr/libexec/hao); [ "${h:0:12}" = d838eee06c92 ] && ok "lansatorul hao neschimbat (d838eee0)" || ko "lansatorul hao = $h"
cat > if.sha <<'X'
62820710be17de9720ac14ae123edd7f6ea1bdc58e1162f62b57e0e2a815819a  0ce597f8a4db3f90a7248147a168bd48
6b44bd768c101bd05d669c2642e434cf8cba620d0bdb4afef36522a07eab63b2  3825ddec72013b968fe9ab77c58742cf
5b92e3a3373a3fede98b171e01a7c0a6569bb4a0fb6f0734b43ffe705f0a1875  49108603ba403392aba48e7815296603
c0b2cc8db6845973d4807a830493a96cb7ef3dfde8ce310550ee5bdbe9828e81  54f671eeb22d3f02930c2cc027116e14
1761838cc0b3ddf1884f21d4716510fd09902cfd749dc35fee203c5159720b1a  710e7a8a45ae3a1ead5fbaac223c3dee
50bad45f0647f19e77ea3d5c95592acc656c3f9a3c98900f1e0ffd4a8df5851d  a56d71461c963bb99fe47fa8b6a66c69
1848ef4ed10a402e3328d9d3407d9f3094951f8a35eb84bb1731ff3f4d34d1be  e6ffda98360b399e801cfb42cba208d6
de64ffaaa10d1de075bcd8960f3b61c98e0caa7ab4119eb8cabde84d8ae58e76  swift.thunks
c1d7ccf983d239d054af26138a8052ea27670717a16af0755b023b5ff0ec9572  e87ba82e89d6375fa93b64bde904a68d
X
NIF=$(ls /usr/lib/hao/if 2>/dev/null | wc -l | tr -d ' ')
( cd /usr/lib/hao/if 2>/dev/null && shasum -a 256 -c "$W/if.sha" >/dev/null 2>&1 ) && [ "$NIF" = 9 ] && ok "if/: cele 9 unități neschimbate" || ko "if/: $NIF fișiere sau hash diferit"
DD="/Library/Application Support/hao/definitions"; ls -le@O "$DD" > dovezi/defs-ls.txt 2>&1
V=$(ls "$DD" 2>/dev/null | sed -n 's/^26B131-\([0-9][0-9]*\)\.haodefs$/\1/p' | sort -n | tail -1); echo "definiții pe Data: $(ls "$DD" 2>/dev/null | tr '\n' ' ')(cea mai mare: ${V:-niciuna})"
[ "$V" = 3 ] && [ "$(sha "$DD/26B131-3.haodefs")" = 9560842e132c516c ] && ok "definiții: 26B131-3 (9560842e) e revizia activă" || ko "definiții: versiunea ${V:-?} / hash $(sha "$DD/26B131-3.haodefs")"
t 20 /usr/libexec/hao --defs-check "$DD/26B131-3.haodefs" > dovezi/defs-check.txt 2>&1; head -1 dovezi/defs-check.txt | cut -c1-200 | sed 's/^/    /'
grep -q 'accepted: format 1, build 26B131, version 3' dovezi/defs-check.txt && ok "libhao R3 acceptă 26B131-3 (hao --defs-check)" || ko "hao --defs-check nu acceptă 26B131-3"
CU=$(stat -f %Su /dev/console 2>/dev/null); echo "utilizator la consolă: ${CU:-?}"
[ -n "$CU" ] && [ "$CU" != root ] && ok "autentificare: sesiune deschisă ($CU la consolă)" || ko "autentificare: niciun utilizator la consolă"
for p in WindowServer loginwindow Dock Finder SystemUIServer ControlCenter; do alive $p && ok "proces viu: $p" || ko "proces lipsă: $p"; done
WS0=$(pgrep -x WindowServer | head -1); echo "WindowServer pid ${WS0:-?}"
if [ "$MOD" = complet ]; then
  ask AUTH "Autentificare: parola a fost acceptată la login din prima și ecranul a ajuns normal la desktop? (o = da, l = a durat foarte mult, n = probleme)" 300
  case "$A" in o*|l*) ok "autentificare confirmată de owner ($A)";; n*) ko "autentificare: probleme raportate";; *) inf "autentificare: fără răspuns clar";; esac
fi

echo; echo "=== pas 1: crash-uri de la pornire și refuzuri HAO (≤90 s)"
for p in WindowServer loginwindow authd SecurityAgent ControlCenter MenuBarAgent WeatherMenu Weather Dock Finder SystemUIServer sharingd nsurlsessiond com.apple.cmio.registerassistantservice FaceTime "Photo Booth" Preview Python python3.9; do
  n=$(newcrash "$p" tb | wc -l | tr -d ' '); [ "$n" -gt 0 ] && { echo "  crash-uri de la pornire: $p = $n"; keep "$p" tb; }; done
for p in WindowServer loginwindow ControlCenter Dock; do n=$(newcrash $p tb | wc -l | tr -d ' '); [ "$n" = 0 ] && ok "$p: 0 crash-uri de la pornire" || ko "$p: $n crash-uri de la pornire"; done
n=$(newcrash nsurlsessiond tb | wc -l | tr -d ' '); [ "$n" = 0 ] && ok "nsurlsessiond: 0 crash-uri de la pornire (GG-ISS-027)" || ko "nsurlsessiond: $n crash-uri de la pornire (GG-ISS-027)"
t 80 log show --start "$(date -r $BOOT '+%F %T')" --style compact --predicate 'eventMessage CONTAINS "hao-refusal" OR eventMessage CONTAINS "REFUSED call" OR eventMessage CONTAINS "thunk library" OR eventMessage CONTAINS "ifunit"' > dovezi/hao-refuzuri.txt 2>/dev/null
echo "  linii HAO refuz/thunk/ifunit în jurnal: $(grep -c . dovezi/hao-refuzuri.txt)"
grep -a -o 'process="[^"]*"' dovezi/hao-refuzuri.txt | sort | uniq -c | sort -rn | head -6 | sed 's/^/    /'
grep -a -q 'required generated thunk pair not loaded' dovezi/hao-refuzuri.txt && ko "refuzuri „thunk pair not loaded” (swift.thunks nu se încarcă)" || ok "niciun refuz „thunk pair not loaded”"

if [ "$MOD" = scurt ]; then
echo; echo "=== pas 3s: WeatherMenu exersat la cerere"
touch t3s; echo "WeatherMenu înainte: $(pgrep -x WeatherMenu | tr '\n' ' ')"
ask WMENU "Deschide vremea din bara de meniu sus (clic pe vreme/temperatură; dacă nu e acolo, adaug-o din Centrul de control sau deschide widgetul Vremea) și uită-te 10 s la prognoză. Apoi Enter. (o = se deschide și arată vremea, n = nu se deschide sau e gol, c = s-a închis, s = n-am de unde s-o deschid)" 300
sleep 5; WA=$A; n=$(newcrash WeatherMenu t3s | wc -l | tr -d ' '); nw=$(newcrash Weather t3s | wc -l | tr -d ' ')
echo "WeatherMenu după: $(pgrep -x WeatherMenu | tr '\n' ' ')"
if [ "$n" != 0 ] || [ "$nw" != 0 ]; then ko "WeatherMenu exersat: crash-uri WeatherMenu $n, Weather $nw"; keep WeatherMenu t3s; keep Weather t3s
else case "$WA" in
  o*) if alive WeatherMenu || grep -a -q WeatherMenu <(t 30 log show --last 2m --style compact --predicate 'process == "WeatherMenu"' 2>/dev/null | head -3); then ok "WeatherMenu RECONFIRMAT FIZIC: exersat la cerere, arată vremea (owner), 0 crash-uri"; else inf "WeatherMenu: owner vede vremea, dar procesul WeatherMenu nu apare (altă componentă servește meniul), 0 crash-uri"; fi;;
  n*) ko "WeatherMenu exersat: nu se deschide sau e gol (owner), 0 crash-uri";;
  c*) ko "WeatherMenu exersat: s-a închis (owner), fără .ips găsit";;
  *) inf "WeatherMenu: neexersat ($WA); NU se declară reconfirmat";;
esac; fi
echo; echo "=== pas 5s: Xcode ⌘B"
touch t5s
ask XCODE "În Xcode deschide proiectul tău de test și apasă ⌘B. Build Succeeded? (o = da, x = eroare, s = sar peste)" 420
case "$A" in o*) ok "Xcode ⌘B reconfirmat (owner)";; x*) ko "Xcode ⌘B: eroare (owner)";; *) inf "Xcode ⌘B: nefăcut, NU se declară reconfirmat";; esac
for p in Xcode xcodebuild swift-build SWBBuildService; do n=$(newcrash "$p" t5s | wc -l | tr -d ' '); [ "$n" = 0 ] || { ko "$p: $n crash-uri la ⌘B"; keep "$p" t5s; }; done
up=$(( $(date +%s)-BOOT )); if [ $up -lt 600 ]; then echo "  aștept ca nsurlsessiond să aibă 10 min de la pornire ($(( (600-up+59)/60 )) min)"; sleep $(( 600-up )); fi
n=$(newcrash nsurlsessiond tb | wc -l | tr -d ' '); [ "$n" = 0 ] && ok "nsurlsessiond stabil: 0 crash-uri în $(( ($(date +%s)-BOOT)/60 )) min de la pornire (GG-ISS-027, a doua pornire)" || { ko "nsurlsessiond: $n crash-uri de la pornire (GG-ISS-027)"; keep nsurlsessiond tb; }
fi

if [ "$MOD" = complet ]; then
echo; echo "=== pas 2: Control Center (≤4 min)"
touch t2; CC0=$(pgrep -x ControlCenter | head -1)
ask CC "Deschide Control Center și TRAGE sliderul de luminozitate, apoi pe cel de sunet (de 2-3 ori). Apoi Enter. (o = ok, c = crash/s-a închis, i = sliderele încă inversate)" 300
sleep 5; n=$(newcrash ControlCenter t2 | wc -l | tr -d ' ')
[ "$n" = 0 ] && ok "Control Center: niciun crash la slidere" || { ko "Control Center: $n crash-uri la slidere"; keep ControlCenter t2; }
CC1=$(pgrep -x ControlCenter | head -1); [ "$CC0" = "$CC1" ] && ok "ControlCenter același proces (pid $CC1)" || inf "ControlCenter repornit ($CC0 → ${CC1:-lipsă})"
case "$A" in *i*) inf "sliderele încă inversate (GG-ISS-004, în afara R3)";; esac

echo; echo "=== pas 3: WeatherMenu (1 min)"
touch t3; echo "WeatherMenu: $(pgrep -x WeatherMenu | tr '\n' ' ')"; sleep 60
n=$(newcrash WeatherMenu t3 | wc -l | tr -d ' ')
if [ "$n" != 0 ]; then ko "WeatherMenu: $n crash-uri într-un minut"; keep WeatherMenu t3
elif alive WeatherMenu; then ok "WeatherMenu viu, 0 crash-uri într-un minut"
else inf "WeatherMenu nu rulează (pornit doar la cerere), 0 crash-uri"; fi

echo; echo "=== pas 4: icoanele"
ask ICOANE "Icoanele din Dock, Finder și bara de meniu apar toate (nu goale, nu pătrate gri)? (o = toate, g = unele goale)" 300
case "$A" in o*) ok "icoane: toate vizibile (owner)";; g*) ko "icoane: unele goale (owner)";; *) inf "icoane: fără răspuns clar";; esac

echo; echo "=== pas 5: toolchain (≤12 min)"
SDK=$(t 60 xcrun --sdk macosx --show-sdk-path 2>/dev/null); [ -n "$SDK" ] && ok "xcrun --show-sdk-path: $SDK" || ko "xcrun --show-sdk-path a eșuat"
LD=$(t 60 xcrun --find ld 2>/dev/null); [ -n "$LD" ] && ok "xcrun --find ld: $LD" || ko "xcrun --find ld a eșuat"
cat > rx.c <<'X'
#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>
#include <dlfcn.h>
extern char **environ;
int main(int c, char **v){ int pas = c > 1 ? atoi(v[1]) : 0; const char *d = getenv("DYLD_LIBRARY_PATH");
  if (pas == 0) { setenv("DYLD_LIBRARY_PATH", getenv("GG_LIBDIR"), 1); execve(v[0], (char*[]){v[0], "1", NULL}, environ); perror("execve"); return 2; }
  void *h = dlopen("libggsec.dylib", RTLD_NOW);
  printf("REZ env=%s dlopen=%s\n", d ? "DA" : "NU", h ? "GASIT" : "NEGASIT"); return 0; }
X
printf 'int ggsec(void){return 7;}\n' > l.c
cat > ent.plist <<'X'
<?xml version="1.0" encoding="UTF-8"?><!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict><key>com.apple.security.cs.allow-dyld-environment-variables</key><true/><key>com.apple.security.cs.disable-library-validation</key><true/></dict></plist>
X
mkdir -p libx liba
for a in x86_64 arm64; do
  t 180 clang -arch $a -isysroot "$SDK" -dynamiclib l.c -o lib-$a.dylib 2>>dovezi/asec.err && t 180 clang -arch $a -isysroot "$SDK" rx.c -o rx-$a-V1 2>>dovezi/asec.err \
    && t 180 clang -arch $a -isysroot "$SDK" rx.c -Wl,-sectcreate,__RESTRICT,__restrict,/dev/null -o rx-$a-V4 2>>dovezi/asec.err || { ko "A-SEC: compilarea $a a eșuat"; continue; }
  cp rx-$a-V1 rx-$a-V2; cp rx-$a-V1 rx-$a-V3
  codesign -s - -f rx-$a-V1 2>/dev/null; codesign -s - -f -o runtime rx-$a-V2 2>/dev/null; codesign -s - -f -o runtime --entitlements ent.plist rx-$a-V3 2>/dev/null; codesign -s - -f rx-$a-V4 2>/dev/null
done
cp lib-x86_64.dylib libx/libggsec.dylib 2>/dev/null; cp lib-arm64.dylib liba/libggsec.dylib 2>/dev/null; codesign -s - -f libx/libggsec.dylib liba/libggsec.dylib 2>/dev/null
for v in V1 V2 V3 V4; do
  n=$(GG_LIBDIR="$W/libx" t 15 ./rx-x86_64-$v 2>&1 | grep REZ | sed 's/REZ //'); a=$(GG_LIBDIR="$W/liba" t 15 ./rx-arm64-$v 2>&1 | grep REZ | sed 's/REZ //')
  echo "  A-SEC $v nativ x86_64: ${n:-fără rezultat} | ARM prin HAO: ${a:-fără rezultat}"
  ne=${n#env=}; ne=${ne%% *}; ae=${a#env=}; ae=${ae%% *}; nd=${n##*dlopen=}; ad=${a##*dlopen=}
  if [ -z "$n" ]; then inf "A-SEC $v: nativul fără rezultat"
  elif [ -z "$a" ]; then case $v in V3) inf "A-SEC V3: ARM nu rulează prin HAO (ad hoc cu entitlements: mai strict decât nativ, ca înainte)";; *) ko "A-SEC $v: ARM fără rezultat";; esac
  elif [ "$ne" = "$ae" ] && { [ "$ad" = NEGASIT ] || [ "$nd" = GASIT ]; }; then ok "A-SEC $v: ca nativ (env=$ae; încărcarea nu e mai permisivă)"
  else ko "A-SEC $v: nativ env=$ne dlopen=$nd, HAO env=$ae dlopen=$ad"; fi
done
printf 'int f(int x){return x*3;}\n' > l1.c; printf '#include <stdio.h>\nint f(int);\nint main(void){printf("GG_LTO %%d\\n", f(14));return 0;}\n' > l2.c
printf '#include <stdio.h>\nint main(void){puts("GG-C-OK");return 0;}\n' > c.c
printf '#import <Foundation/Foundation.h>\nint main(void){@autoreleasepool{NSArray*a=@[@1,@2,@3]; printf("GG-OBJC %%lu\\n",(unsigned long)a.count);}return 0;}\n' > o.m
t 300 clang -arch arm64 -isysroot "$SDK" -flto -O2 l1.c l2.c -o lto-arm 2>dovezi/lto.err; r=$?; [ $r = 0 ] && ok "clang -flto arm64 (ld + libLTO prin HAO)" || { ko "clang -flto arm64 ($(sig $r))"; tail -3 dovezi/lto.err | cut -c1-200 | sed 's/^/    /'; }
[ -x lto-arm ] && { o=$(t 30 ./lto-arm 2>&1); [ "$o" = "GG_LTO 42" ] && ok "LTO autentic: $o" || ko "LTO rulat: $o"; }
t 300 clang -arch arm64 -isysroot "$SDK" c.c -o c-arm 2>/dev/null && { o=$(t 30 ./c-arm 2>&1); [ "$o" = GG-C-OK ] && ok "C arm64 rulează" || ko "C arm64: $o"; } || ko "compilare C arm64"
t 300 clang -arch arm64 -isysroot "$SDK" -fobjc-arc -framework Foundation o.m -o o-arm 2>/dev/null && { o=$(t 30 ./o-arm 2>&1); case "$o" in "GG-OBJC 3"*) ok "ObjC/Foundation arm64 rulează";; *) ko "ObjC arm64: $o";; esac; } || ko "compilare ObjC arm64"
o=$(t 60 /usr/bin/python3 -c 'import platform;print("PY-OK",platform.machine())' 2>dovezi/py.err | tail -1)
case "$o" in PY-OK*) ok "python3 din CLT pornește ($o; GG-ISS-029)";; *) ko "python3: ${o:-nimic} $(head -c 160 dovezi/py.err)";; esac
nb=$(grep -c 'dyld_stub_binder' dovezi/py.err); [ "$nb" -gt 0 ] && inf "python3: $nb linii „unresolved import dyld_stub_binder” (GG-ISS-030, în afara R3)"
ask XCODE "Opțional: în Xcode, proiectul tău de test → ⌘B. Merge? (o = da, x = eroare, s = sar peste)" 300
case "$A" in o*) ok "Xcode ⌘B (owner)";; x*) ko "Xcode ⌘B: eroare (owner)";; *) inf "Xcode ⌘B: nefăcut";; esac

echo; echo "=== pas 6: Partajează (sharingd)"
touch t6; SH0=$(pgrep -x sharingd | head -1)
ask SHARE "În Finder: clic dreapta pe un fișier → Partajează. Ce vezi? (t = ținte AirDrop/Mail/Mesaje/Notițe, m = doar foaia mică cu Copiați, x = nimic)" 300
sleep 3; n=$(newcrash sharingd t6 | wc -l | tr -d ' ')
[ "$n" = 0 ] && ok "sharingd: 0 crash-uri la Partajează (GG-ISS-026)" || { ko "sharingd: $n crash-uri la Partajează"; keep sharingd t6; }
case "$A" in t*) ok "Partajează: ținte vizibile (owner)";; m*) ko "Partajează: doar foaia minimă (owner)";; *) inf "Partajează: răspuns $A";; esac

echo; echo "=== pas 7: Vremea (≤8 min)"
wcheck(){ sleep 3; n=$(newcrash Weather t7 | wc -l | tr -d ' '); a=$(alive Weather && echo da || echo nu); echo "  după „$1”: Weather viu=$a, crash-uri=$n"; [ "$n" = 0 ] && [ $a = da ]; }
pkill -x Weather 2>/dev/null; sleep 2; touch t7; open -a Weather || echo "open Weather a eșuat"; sleep 20
wcheck "pornire (20 s)" && ok "Vremea pornește și rămâne deschisă" || ko "Vremea cade la pornire"
ask FUNDAL "Vremea: fundalul prognozei? (a = animat, s = static, n = negru/lipsă, x = s-a închis)" 300
case "$A" in a*) ok "Vremea: fundal animat (K1e, GG-ISS-007)";; s*) inf "Vremea: fundal static";; *) ko "Vremea: fundal $A";; esac
ask MINI "Derulează la miniatura hărții. (h = hartă, c = cerc care se învârte, e = eroare, x = s-a închis)" 300
wcheck "miniatură" && ok "Vremea: fără crash la miniatură" || ko "Vremea: crash la miniatură"
case "$A" in h*) ok "Vremea: miniatura hărții se vede (GG-ISS-008)";; *) inf "Vremea: miniatura = $A";; esac
ask HARTA "Click pe miniatură → harta mare; așteaptă, apoi revino la prognoză și Enter. (o = ok, g = hartă goală, x = s-a închis)" 300
wcheck "hartă mare și înapoi" && ok "Vremea: fără crash la harta mare" || { ko "Vremea: crash la harta mare"; keep Weather t7; }

echo; echo "=== pas 8: Photo Booth și FaceTime (camera)"
touch t8; WSa=$(pgrep -x WindowServer | head -1)
ask PB "Deschide Photo Booth, lasă camera pornită ~20 s, apoi închide-l. (o = imagine ok, r = ecranul s-a resetat, x = aplicația a căzut, n = fără imagine)" 300
sleep 3; WSb=$(pgrep -x WindowServer | head -1)
[ "$WSa" = "$WSb" ] && [ "$(newcrash WindowServer t8 | wc -l | tr -d ' ')" = 0 ] && ok "Photo Booth: WindowServer neresetat (pid $WSb; GG-ISS-025)" || { ko "Photo Booth: WindowServer resetat/crash ($WSa → $WSb)"; keep WindowServer t8; }
case "$A" in o*) ok "Photo Booth: imagine ok (owner)";; *) inf "Photo Booth: $A";; esac
touch t8b; WSa=$(pgrep -x WindowServer | head -1)
ask FT "Deschide FaceTime (camera pornește singură), ~20 s, apoi închide-l. (o = imagine ok, r = ecranul s-a resetat, x = aplicația a căzut, n = fără imagine)" 300
sleep 3; WSb=$(pgrep -x WindowServer | head -1)
[ "$WSa" = "$WSb" ] && [ "$(newcrash WindowServer t8b | wc -l | tr -d ' ')" = 0 ] && ok "FaceTime: WindowServer neresetat (pid $WSb)" || { ko "FaceTime: WindowServer resetat/crash ($WSa → $WSb)"; keep WindowServer t8b; }
case "$A" in o*) ok "FaceTime: imagine ok (owner)";; *) inf "FaceTime: $A";; esac
n=$(newcrash com.apple.cmio.registerassistantservice t8 | wc -l | tr -d ' '); [ "$n" = 0 ] && ok "serviciul camerei: 0 crash-uri (GG-ISS-028)" || { inf "serviciul camerei: $n crash-uri (GG-ISS-028)"; keep com.apple.cmio.registerassistantservice t8; }
fi

echo; echo "=== pas 9: Dock (_CPSEqualProcess prin HAO instalat)"
cat > cps.c <<'C'
#include <stdio.h>
#include <stdint.h>
#include <stdlib.h>
#include <dlfcn.h>
typedef struct { uint32_t hi, lo; } PSN;
extern uint32_t _CPSEqualProcess(const PSN *, const PSN *);
int main(int argc, char **argv) {
    void *f = dlsym(RTLD_DEFAULT, "_CPSEqualProcess");
    int n = argc - 1 > 8 ? 8 : argc - 1; PSN p[8];
    for (int i = 0; i < n; i++) { p[i].hi = 0; p[i].lo = (uint32_t)strtoul(argv[i + 1], 0, 0); }
    for (int i = 0; i < n; i++) for (int j = 0; j < n; j++) {
        uint32_t r = _CPSEqualProcess(&p[i], &p[j]);
        uint32_t r2 = f ? ((uint32_t (*)(const PSN *, const PSN *))f)(&p[i], &p[j]) : 0;
        printf("PERECHE a 0x%x 0x%x egale=%d import_w0=0x%08x dlsym_w0=0x%08x\n", p[i].lo, p[j].lo, i == j, r, r2);
    }
    return 0;
}
C
SDK=${SDK:-$(t 60 xcrun --sdk macosx --show-sdk-path 2>/dev/null)}
t 180 clang -O1 -arch arm64 -isysroot "$SDK" cps.c -o cps-arm -framework CoreGraphics -Wl,-undefined,dynamic_lookup 2>dovezi/cps.err
if [ -x cps-arm ]; then
  t 30 lsappinfo list > dovezi/ls.txt 2>&1
  ASNS=$(grep -o 'ASN:0x0-0x[0-9a-f]*' dovezi/ls.txt | sed 's/ASN:0x0-//' | awk '!s[$0]++' | head -4 | tr '\n' ' ')
  t 60 env HAO_VERBOSE=1 ./cps-arm $ASNS > dovezi/cps.txt 2> dovezi/cps-hao.txt
  grep -a -i '21acabfab6cc3ec9a3cf6d4d6b637f5a\|definitions file' dovezi/cps-hao.txt | head -3 | cut -c1-230 | sed 's/^/    /'
  NP=$(grep -c ^PERECHE dovezi/cps.txt); F=$(awk "$hx"' /^PERECHE/{e=substr($5,7); split($6,a,"="); split($7,b,"="); if(e==0 && (hx(a[2])!=0 || hx(b[2])!=0)) c++; if(e==1 && (hx(a[2])!=1 || hx(b[2])!=1)) c++} END{print c+0}' dovezi/cps.txt)
  UL=$(grep -a -o '[0-9]* records, [0-9]* at their addresses' dovezi/cps-hao.txt | head -1)
  echo "  $NP perechi (procese: $ASNS); greșeli: $F; unitate: ${UL:-nevizibilă în jurnal}"
  [ "$NP" -ge 4 ] && [ "$F" = 0 ] && ok "Dock: _CPSEqualProcess corect prin HAO instalat ($NP perechi, 0 greșeli; GG-ISS-013)" || ko "Dock: $F greșeli din $NP perechi"
  [ "$UL" = "8 records, 4 at their addresses" ] && ok "Dock: unitatea fuzionată din 26B131-3 încărcată (8 records, 4 at their addresses)" || inf "Dock: linia unității: ${UL:-absentă (HAO_VERBOSE nu ajunge pe ruta instalată?)}"
else ko "Dock: programul de probă nu s-a compilat"; fi
touch t9
ask DOCK "Deschide pe rând 5 aplicații din Dock (ex.: Calendar, Notițe, Calculator, Previzualizare, Găsire), apoi Enter. Biluța rămâne sub fiecare și iconița nu mai sare? (o = da, b = biluțe dispar, s = iconița sare)" 300
case "$A" in o*) ok "Dock: biluțele rămân (owner)";; b*|s*) ko "Dock: $A (owner)";; *) inf "Dock: $A";; esac
ask CMDTAB "Ține Cmd+Tab: apar toate aplicațiile deschise? (o = da, l = lipsesc unele)" 300
case "$A" in o*) ok "Cmd+Tab complet (owner)";; l*) ko "Cmd+Tab incomplet (owner)";; *) inf "Cmd+Tab: $A";; esac
for p in Dock Preview Calendar Notes Calculator; do n=$(newcrash "$p" t9 | wc -l | tr -d ' '); [ "$n" = 0 ] || { ko "$p: $n crash-uri la deschidere"; keep "$p" t9; }; done

echo; echo "=== pas 10: AOT și performanța"
M=$(head -1 /private/var/db/hao/auto-aot.done 2>/dev/null); echo "marker auto-aot.done: ${M:-necitibil/absent}"
perl -e 'my ($n,%v,$e)=(0); for my $f (glob "/private/var/db/hao/*.aot"){ $n++; if(open my $h,"<:raw",$f){ my $d; read($h,$d,48); close $h; $v{ substr($d,0,7) eq "HAOAOT2" ? "v".unpack("V",substr($d,8,4))." libhao ".uc(unpack("H8",substr($d,32,4))) : "alt antet" }++ } else { $e++ } } printf "  cache-uri .aot: %d; %s%s\n", $n, join(", ", map {"$_: $v{$_}"} sort keys %v), $e ? "; necitibile: $e" : ""' 2>&1
AR=$(pgrep -f 'hao --aot' | tr '\n' ' ')
case "$M" in
  "libhao 62007fa8"*) ok "AOT v10: regenerarea automată s-a încheiat pentru libhao R3 (62007FA8) ⇒ stare STABILIZATĂ";;
  "libhao f3960130"*) if [ -n "$AR" ]; then inf "AOT: markerul e încă al libhao-ului vechi; regenerarea v10 rulează (pid $AR) ⇒ PRIMA PORNIRE"; else inf "AOT: markerul e încă al libhao-ului vechi și regenerarea nu rulează acum (pornește la ~2 min după login) ⇒ PRIMA PORNIRE"; fi;;
  *) if [ -n "$AR" ]; then inf "AOT: regenerarea v10 rulează (pid $AR) ⇒ PRIMA PORNIRE; performanța se judecă din nou după ce se termină"
     else inf "AOT: markerul nu e încă pentru R3 și regenerarea nu rulează acum (pornește la ~2 min după login; altfel se reia la următoarea pornire) ⇒ PRIMA PORNIRE"; fi;;
esac
echo "  load: $(sysctl -n vm.loadavg | tr -d '{}'); uptime: $(uptime | sed 's/.*up/up/')"
ps -axo pcpu=,comm= | sort -rn | head -5 | sed 's/^/    top: /'
fin
EOF
{
echo "GG_SNAPD3 start $(date '+%F %T') mod $MOD"
echo "[$(date +%T)] verific MacBook-ul prin SSH"
busy=$("${SSH[@]}" 'pgrep -f "Developer/GG-(NSURL|PYSPAWN|AGGSPI|MODA|R3-DOCK|DOCK-R|SNAP-DUPA|A-SEC|R4-K1F|VREME-P[0-9]+|NVFLICKER-P[0-9]+|ORIENT)" | tr "\n" " "' 2>/dev/null) || { echo "STOP: MacBook-ul nu răspunde prin SSH"; exit 1; }
[ -z "${busy// /}" ] || { echo "STOP: pe MacBook rulează deja o probă (pid $busy); las-o să termine"; exit 1; }
"${SSH[@]}" "rm -rf \"\$HOME/Developer/GG-SNAP-DUPA\" /tmp/gg-snapd3.txt /tmp/gg-snapd3-dovezi.tgz; mkdir -p \"\$HOME/Developer/GG-SNAP-DUPA\" && echo $MOD > \"\$HOME/Developer/GG-SNAP-DUPA/mod.txt\" && echo '${SNAPNOU}' > \"\$HOME/Developer/GG-SNAP-DUPA/snap.txt\"" 2>&1
st=$(printf '%s' "$REMOTE" | "${SSH[@]}" 'cat > "$HOME/Developer/GG-SNAP-DUPA/d.sh"; nohup bash "$HOME/Developer/GG-SNAP-DUPA/d.sh" > /tmp/gg-snapd3.txt 2>&1 & echo "@@PID $!"' 2>&1)
RP=$(printf '%s\n' "$st" | sed -n 's/^@@PID \([0-9][0-9]*\)$/\1/p' | tail -1)
[ -n "$RP" ] || { echo "STOP: pornirea pe MacBook a eșuat: $st"; exit 1; }
echo "[$(date +%T)] pornit pe MacBook (pid $RP); aștept prima linie (maximum 30 s)"
ok=0; for i in 1 2 3 4 5 6; do sleep 5; "${SSH[@]}" 'grep -q "^VIATA_SNAPD3" /tmp/gg-snapd3.txt 2>/dev/null' && { ok=1; break; }; done
if [ $ok = 0 ]; then
  echo "STOP: testul de viață a eșuat (fără prima linie în 30 s). Stare:"
  "${SSH[@]}" "ps -o pid,etime,stat,command -p $RP 2>&1 | cut -c1-200; head -c 600 /tmp/gg-snapd3.txt; kill -9 $RP 2>/dev/null; rm -rf \$HOME/Developer/GG-SNAP-DUPA /tmp/gg-snapd3.txt" 2>&1 | sed 's/^/    /'
  ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1; echo "GG_SNAPD3_END (eșuat la testul de viață)"; exit 1
fi
echo "[$(date +%T)] test de viață trecut"
n=0; fin=0; t0=$(date +%s); last=$t0; lp=$t0; fail=0; pas="(început)"
PULS='ps -axo pid=,ppid=,etime=,pcpu=,comm= | awk -v r='"$RP"' '"'"'{pp[$1]=$2; l[$1]=$0} END{for(p in pp){q=p; n=0; while(q!="" && q!=r && n<50){q=pp[q]; n++} if(q==r && p!=r) print l[p]}}'"'"' | awk '"'"'$5 !~ /(bash|sh|sleep|perl|ps|awk|date|sed|grep|tr|cut|wc|cat|tee)$/ {c=$5; sub(/.*\//,"",c); printf "%s %s %s%%; ", c, $3, $4}'"'"'; echo; uptime | sed "s/.*load averages*: *//"'
for i in $(seq 1 720); do
  sleep 5
  chunk=$("${SSH[@]}" "f=/tmp/gg-snapd3.txt; c=\$(wc -l < \$f 2>/dev/null | tr -d ' '); c=\${c:-0}; [ \$c -gt $n ] && sed -n \"$((n+1)),\${c}p\" \$f; echo \"@@C \$c\"; kill -0 $RP 2>/dev/null && echo '@@VIU 1' || echo '@@VIU 0'" 2>/dev/null) || { fail=$((fail+1)); [ $fail -ge 6 ] && echo "[$(date +%T)] ATENȚIE: SSH nu răspunde de $((fail*5)) s"; continue; }
  fail=0
  c=$(printf '%s\n' "$chunk" | sed -n 's/^@@C \([0-9][0-9]*\)$/\1/p' | tail -1); [ -n "$c" ] || continue
  new=$(printf '%s\n' "$chunk" | grep -v '^@@' | grep -v '^$'); [ -n "$new" ] && { printf '%s\n' "$new" | grep -v '\] @@ASK '; pas=$(printf '%s\n' "$new" | tail -1 | sed 's/^\[[0-9:]*\] *//' | cut -c1-90); }
  [ "$c" -gt "$n" ] && { n=$c; last=$(date +%s); lp=$last; }
  printf '%s\n' "$new" | grep '\] @@ASK ' | while IFS= read -r q; do
    key=$(printf '%s' "$q" | sed 's/.*@@ASK \([A-Z0-9]*\) .*/\1/'); txt=$(printf '%s' "$q" | sed 's/.*@@ASK [A-Z0-9]* //')
    printf '\n>>> %s\n>>> răspuns: ' "$txt"; ans=""; read -t 295 -r ans </dev/tty; echo "[$(date +%T)] răspuns owner ($key): ${ans:-fără răspuns}"
    ans=$(printf '%s' "$ans" | tr -cd 'a-zA-Z0-9 ' | cut -c1-40)
    "${SSH[@]}" "printf '%s\n' '${ans:-gol}' > \$HOME/Developer/GG-SNAP-DUPA/ans-$key" 2>/dev/null
  done
  printf '%s\n' "$chunk" | grep -q GG_SNAPD3_REMOTE_END && { fin=1; break; }
  if printf '%s\n' "$chunk" | grep -q '^@@VIU 0'; then
    sleep 2; rest=$("${SSH[@]}" "sed -n '$((n+1)),\$p' /tmp/gg-snapd3.txt" 2>/dev/null); [ -n "$rest" ] && printf '%s\n' "$rest"
    printf '%s\n' "$rest" | grep -q GG_SNAPD3_REMOTE_END && { fin=1; break; }
    echo "[$(date +%T)] STOP: procesul de pe MacBook (pid $RP) nu mai există și n-a ajuns la final"; break
  fi
  now=$(date +%s)
  if [ $((now-last)) -ge 30 ] && [ $((now-lp)) -ge 30 ]; then lp=$now
    pl=$("${SSH[@]}" "$PULS" 2>/dev/null); act=$(printf '%s\n' "$pl" | sed -n 1p); ld=$(printf '%s\n' "$pl" | sed -n 2p)
    echo "[$(date +%T)] (puls) $(( (now-last)/60 ))m$(( (now-last)%60 ))s fără linii noi, total $(( (now-t0)/60 )) min | pas: $pas | activ: ${act:-nimic în afară de script} | load: ${ld:-?}"
  fi
done
[ $fin = 1 ] || echo "ATENȚIE: proba n-a terminat normal; ieșirea rămâne pe MacBook în /tmp/gg-snapd3.txt"
scp -q -o ControlPath="$CP" "$TARGET:/tmp/gg-snapd3-dovezi.tgz" "$EV" 2>/dev/null && echo "[$(date +%T)] dovezi copiate: $EV" || echo "[$(date +%T)] dovezi: nimic de copiat"
[ $fin = 1 ] && "${SSH[@]}" 'rm -f /tmp/gg-snapd3.txt /tmp/gg-snapd3-dovezi.tgz; ls -d "$HOME/Developer/GG-SNAP-DUPA" 2>/dev/null || echo "curățare MacBook: ZERO LEFTOVERS (în afară de ~/Developer/GG-R3, păstrat până la acceptanță)"' 2>&1
ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1
echo "GG_SNAPD3_END $(date '+%F %T')"
} 2>&1 | tee "$OUT"
echo; echo "Raport: $OUT"; echo "Spune-mi „Gata”."

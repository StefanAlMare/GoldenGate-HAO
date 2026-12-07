#!/bin/bash
# GG-AGGSPI-R1b-Proba — reluarea R1 (în R1 compilarea candidatului a atins limita de 45 min fără eroare; jurnalul s-a șters la curățenie).
# R1b: bară de stare vie pe ecran (la 3 s: pasul, fișierul compilat acum, de cât timp, timp CPU, %CPU, mărimea ieșirii, load); limită 100 min, la fiecare minut timpul CPU al compilatorului (progres vs. blocaj), la eșec sample + make1.log aduse pe iMac.
# GG-ISS-026 / GG-ISSUE-46 (Partajează). Probă PRIVATĂ pe MacBook. Nimic instalat:
# /usr/lib/hao, /usr/libexec/hao, macOS, OCLP, PSP, EFI neatinse. Rulează pe iMac, lucrează pe MacBook prin SSH (nohup: dacă se închide terminalul, proba continuă;
# ieșirea rămâne în /tmp/gg-aggspi.txt pe MacBook).
# Rețeta GG-CORE-AGGSPI-ORDER r1 = UN rând în src/aggspi_gen.inc:  _SFProcessCanShareURL  "B" AUDIT_TOKEN "^v"  →  "B^v" AUDIT_TOKEN
#   (dovedit: crash sharingd ×5 + apelul ARM din sharingd: x0 = NSURL, x1 = &audit_token; auditul R3c–R3e: celelalte 62 de rânduri cu apelanți sunt corecte).
# Baza = exact candidatul A2: ~/Developer/GG-RECON-R1/source (680bbd02) + GG-MODA-R1R2-complet.patch (64bd83ff) → libhao R2 08026b68. Deci libhao-ul probat = R2 + acest rând.
#   pas 0 (≤30 s)    stare, sursa, rândul exact în sursă
#   pas 1 (≤2 min)   copia sursei + patch MODA R1R2 + rândul corectat
#   pas 2 (≤100 min) libhao privat (ar trebui să recompileze doar interpose.c) — verific că diferă de R2 DOAR prin acest rând (build R2 de control din aceeași copie)
#   pas 3 (≤15 min)  hao privat (ca la MODA-R2: __RESTRICT, rpath spre libhao privat)
#   pas 4 (≤5 min)   probă: același program (ObjC) x86_64 nativ = ORACOL, arm64 prin HAO INSTALAT = CONTROL (aștept crash), arm64 prin hao privat = CANDIDAT
#                    SFProcessCanShareURL pe 5 căi × 2 tokenuri (al meu = pozitiv/negativ după cale, token zero = negativ) + regresii pe rânduri neschimbate:
#                    audit_token_to_pid (rând manual), TCCAccessPreflightWithAuditToken (rând generat). PASS = candidat identic cu oracolul, linie cu linie.
#   pas 5            livrabile pe iMac: patch-ul rândului, hash-uri; pe MacBook rămâne DOAR ~/Developer/GG-AGGSPI-R1/priv (libhao candidat)
set -u
D="$HOME/Desktop/Golden/GG-AGGSPI-R1"; TARGET="${1:-gg-user@192.0.2.10}"; mkdir -p "$D/rapoarte"
STAMP=$(date +%Y%m%d-%H%M%S); OUT="$D/rapoarte/AGGSPI-R1b-$STAMP.txt"; P1="$HOME/Desktop/Golden/GG-MODA-R2/GG-MODA-R1R2-complet.patch"
CP="/tmp/gg-aggspi-%C"
SSH=(ssh -o ConnectTimeout=30 -o ServerAliveInterval=30 -o ServerAliveCountMax=40 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=90m "$TARGET")
read -r -d '' REMOTE <<'EOF'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
M="$HOME/Developer/GG-AGGSPI-R1"
echo "VIATA_AGGSPI $(date '+%F %T') pid $$"
cd "${M:?}" || { echo "STOP: nu pot intra în $M"; echo GG_AGGSPI_REMOTE_END; exit 1; }
caffeinate -ims -w $$ &
exec > >(while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done) 2>&1
t(){ perl -e 'my $s=shift; my $p=fork; if(!$p){setpgrp(0,0); exec @ARGV or exit 127} $SIG{ALRM}=sub{kill "KILL",-$p; exit 124}; alarm $s; waitpid $p,0; my $r=$?; exit(($r & 127) ? 128+($r & 127) : $r>>8)' "$@"; }
sig(){ case $1 in 124) echo "TIMEOUT";; 13[0-9]|14[0-9]) echo "semnal $(( $1-128 ))";; *) echo "rc=$1";; esac; }
PASS=0; FAIL=0; INFO=0
ok(){ PASS=$((PASS+1)); echo "PASS  $*"; }; ko(){ FAIL=$((FAIL+1)); echo "FAIL  $*"; }; inf(){ INFO=$((INFO+1)); echo "INFO  $*"; }
fin(){ kill $SL 2>/dev/null; cd "${M:?}" || exit 1
  for x in $(ls -A); do case "$x" in priv|GG-AGGSPI-R1.patch|sha.txt) ;; *) rm -rf "./${x:?}";; esac; done
  echo; echo "REZULTAT AGGSPI-R1: PASS=$PASS FAIL=$FAIL INFO=$INFO"; echo "rămâne pe MacBook: $(ls -A | tr '\n' ' ')"; echo GG_AGGSPI_REMOTE_END; exit 0; }
stop(){ ko "STOP: $1"; fin; }
lung(){ local lim=$1 desc=$2; shift 2; local s=$(date +%s) m=0; t $lim "$@" & local k=$!
  while kill -0 $k 2>/dev/null; do sleep 5; local e=$(( $(date +%s)-s )); [ $((e/60)) -gt $m ] && { m=$((e/60)); kill -0 $k 2>/dev/null && echo "  $desc: $m min (limită $((lim/60)) min)"; }; done
  wait $k; local r=$?; echo "  $desc: $(sig $r) în $(( $(date +%s)-s )) s"; return $r; }
S0="$HOME/Developer/GG-RECON-R1/source"
SDK=$(ls -d /Library/Developer/CommandLineTools/SDKs/MacOSX27*.sdk 2>/dev/null | tail -1); [ -n "$SDK" ] || SDK=$(xcrun --sdk macosx --show-sdk-path 2>/dev/null)
X="$HOME/Developer/GoldenGate-XCRUN-R1"; if [ -x "$X/toolchain/clang" ]; then CC="$X/toolchain/clang"; export PATH="$X/bin:$PATH"; else CC="xcrun --sdk macosx clang"; fi
ROW='_SFProcessCanShareURL'
PF=/tmp/gg-aggspi-pas.txt; SF=/tmp/gg-aggspi-status.txt
pas(){ echo "$(date +%s) $*" > $PF; }
# bara de stare (la 3 s): pasul, de cât timp, fișierul compilat acum, timp CPU, %CPU, mărimea ieșirii, load
( while kill -0 $$ 2>/dev/null; do
  read -r p0 ptxt < $PF 2>/dev/null; now=$(date +%s); el=$(( now-${p0:-$now} ))
  job=$(ps -axo pid=,etime=,time=,pcpu=,command= | grep -E '[c]lang.*-cc1 |[ /]ld64|/ld -|[l]d -arch|[c]odesign ' | grep -v -e 'grep -E' -e 'ps -axo' | tail -1)
  if [ -n "$job" ]; then
    set -- $job; jp=$1; je=$2; jt=$3; jc=$4
    src=$(printf '%s' "$job" | grep -oE '(src|tests|front)/[A-Za-z0-9_/.-]+\.(c|m|S)' | tail -1)
    o=$(printf '%s' "$job" | grep -oE ' -o [^ ]+' | tail -1 | cut -c5-)
    sz=""; [ -n "$o" ] && [ -f "$o" ] && sz=" ieșire $(( $(stat -f %z "$o") / 1024 )) KB"
    case "$job" in *-cc1*) what="compilez ${src:-?}";; *codesign*) what="semnez";; *) what="leg (ld) ${o##*/}";; esac
    line="$what | de $je | CPU $jt ($jc%)$sz"
  else line="(niciun compilator activ)"; fi
  printf '%s | %s | %dm%02ds | load %s\n' "$(date +%T)" "${ptxt:-?}" $((el/60)) $((el%60)) "$(sysctl -n vm.loadavg | awk '{print $2}')" > $SF.tmp
  printf '%s\n' "$line" >> $SF.tmp; mv -f $SF.tmp $SF; sleep 3; done ) >/dev/null 2>&1 &
SL=$!

pas "pas 0: stare și sursă"; echo "=== pas 0: stare și sursă (≤30 s)"
echo "libhao instalat $(shasum -a 256 /usr/lib/hao/libhao.dylib | cut -c1-16); identitate $(shasum -a 256 /usr/lib/hao/libhao_identity.dylib | cut -c1-16); snapshot $(diskutil info / 2>/dev/null | awk -F': *' '/Snapshot UUID/{print $2; exit}')"
for f in "$S0/Makefile" "$S0/src/aggspi_gen.inc" "$S0/src/interpose.c" "$SDK" moda.patch; do [ -e "$f" ] || stop "lipsește $f"; done
[ "$(shasum -a 256 moda.patch | cut -c1-16)" = 64bd83ffc58ba750 ] || stop "GG-MODA-R1R2-complet.patch nu e cel probat (64bd83ff)"
L=$(grep -n "\"$ROW\"" "$S0/src/aggspi_gen.inc"); echo "rând în sursă: $L" | tr -s ' '
[ "$(printf '%s\n' "$L" | grep -c .)" = 1 ] && printf '%s' "$L" | grep -q '"B" AUDIT_TOKEN "^v"}' && ok "sursa are exact rândul greșit, o singură dată" || stop "rândul din sursă nu e cel așteptat"
[ "$(grep -c "\"$ROW\"" "$S0/src/sigdb_gen.inc" "$S0/src/interpose.c" 2>/dev/null | awk -F: '{s+=$2} END{print s+0}')" = 0 ] && ok "nicio altă intrare pentru $ROW (sigdb, intrările manuale)" || stop "$ROW apare și în altă tabelă"

pas "pas 1: copia sursei + MODA R1R2"; echo; echo "=== pas 1: copia sursei, MODA R1R2, rândul (≤2 min)"
mkdir -p priv; t 100 cp -Rp "$S0" source || stop "copierea sursei a eșuat"; echo "copiat ($(du -sh source | cut -f1))"
cd source || stop "nu pot intra în source"
patch -p1 --dry-run < ../moda.patch > ../moda.log 2>&1 || { tail -5 ../moda.log; stop "MODA R1R2 nu se aplică (dry-run)"; }
patch -p1 < ../moda.patch >> ../moda.log 2>&1 || stop "MODA R1R2 a eșuat"; ok "MODA R1R2 aplicat (baza candidatului A2)"
pas "pas 1: libhao R2 de control"; echo "--- libhao R2 de control (aceeași copie, fără rândul nou)"
lung 2700 "compilare R2 control" make CC="$CC" B=build HAO_LIBDIR="$M/priv" build/libhao.dylib > ../make0.log 2>&1 || { grep -E 'error' ../make0.log | head -6 | cut -c1-200; stop "R2 de control nu s-a construit"; }
cp build/libhao.dylib ../libhao-R2ctl.dylib; echo "  R2 control: $(shasum -a 256 ../libhao-R2ctl.dylib | cut -c1-16) (R2 probat: 08026b68f401a7ae)"
cp src/aggspi_gen.inc ../aggspi.orig
perl -pi -e 's/^(\s*\{"_SFProcessCanShareURL",\s*)"B" AUDIT_TOKEN "\^v"\}/$1"B^v" AUDIT_TOKEN}/' src/aggspi_gen.inc
diff -u ../aggspi.orig src/aggspi_gen.inc | sed "s|\.\./aggspi.orig|a/src/aggspi_gen.inc|; s|src/aggspi_gen.inc	|b/src/aggspi_gen.inc	|" > ../GG-AGGSPI-R1.patch
n=$(grep -c '^[-+][^-+]' ../GG-AGGSPI-R1.patch); grep '^[-+][^-+]' ../GG-AGGSPI-R1.patch | tr -s ' ' | sed 's/^/  /'
[ "$n" = 2 ] && grep -q '^+.*"_SFProcessCanShareURL", *"B^v" AUDIT_TOKEN}' ../GG-AGGSPI-R1.patch && ok "rândul corectat: exact 1 linie scoasă, 1 adăugată" || stop "schimbarea rândului nu e cea așteptată ($n linii)"

pas "pas 2: libhao candidat"; echo; echo "=== pas 2: libhao candidat (≤100 min)"
find build -name 'interpose*.o' -delete 2>/dev/null; touch src/interpose.c
make -n CC="$CC" B=build HAO_LIBDIR="$M/priv" build/libhao.dylib 2>/dev/null | grep -o 'src/[A-Za-z0-9_/]*\.c' | sort -u | tr '\n' ' ' | sed 's/^/  de recompilat: /'; echo
( mm=0; while sleep 60; do mm=$((mm+1)); [ $mm = 25 ] && for p in $(ps -axo pid=,command= | grep -E '[c]lang.*-cc1' | awk '{print $1}'); do sample $p 5 -file "$M/priv/sample-$p.txt" >/dev/null 2>&1 && echo "  [monitor] sample la 25 min: sample-$p.txt"; done; ps -axo pid=,time=,pcpu=,command= | grep -E '[c]lang.*-cc1|[l]d64|/[l]d ' | grep -v grep | awk '{c=$0; sub(/^ *[0-9]+ +[^ ]+ +[^ ]+ +/,"",c); f=c; if (match(c,/src\/[A-Za-z0-9_\/]*\.c/)) f=substr(c,RSTART,RLENGTH); else f=substr(c,1,60); printf "  [monitor] pid %s cpu-total %s cpu%% %s %s\n",$1,$2,$3,f}'; done ) & MON=$!
lung 6000 "compilare libhao candidat" make CC="$CC" B=build HAO_LIBDIR="$M/priv" build/libhao.dylib > ../make1.log 2>&1; rb=$?; kill $MON 2>/dev/null
if [ $rb != 0 ]; then
  grep -E 'error|warning: .*interpose' ../make1.log | head -8 | cut -c1-220
  cp ../make1.log "$M/priv/make1.log"; tail -5 ../make1.log | cut -c1-220 | sed 's/^/  make: /'
  stop "libhao nu s-a construit ($(sig $rb))"; fi
echo "  fișiere recompilate: $(grep -c ' -c ' ../make1.log) ($(grep ' -c ' ../make1.log | grep -o 'src/[A-Za-z0-9_/]*\.c' | tr '\n' ' '))"
cp build/libhao.dylib "$M/priv/"; cp /usr/lib/hao/libhao_identity.dylib "$M/priv/"
[ "$(shasum -a 256 "$M/priv/libhao.dylib" | cut -c1-16)" != "$(shasum -a 256 ../libhao-R2ctl.dylib | cut -c1-16)" ] && ok "candidatul diferă de R2 de control (interpose.c recompilat)" || stop "candidatul e identic cu R2: rândul nu a intrat în build"
strings -a ../libhao-R2ctl.dylib | grep -n 'B{?=\[8I\]}^v$' >/dev/null && echo "  control: semnătura veche „B{?=[8I]}^v” prezentă în R2"
strings -a "$M/priv/libhao.dylib" | grep -q -x 'B^v{?=\[8I\]}' && ok "candidatul conține semnătura nouă B^v{?=[8I]}" || inf "nu găsesc textual semnătura nouă (poate fi internată/împărțită); decide proba"
pas "pas 3: hao privat"; echo; echo "=== pas 3: hao privat (≤15 min)"
lung 900 "compilare hao-r" make CC="$CC" B=build HAO_LIBDIR="$M/priv" FRONT_LD="-Wl,-rpath,$M/priv -Wl,-sectcreate,__RESTRICT,__restrict,/dev/null" build/hao > ../make2.log 2>&1 || { grep -E 'error' ../make2.log | head -6 | cut -c1-200; stop "hao privat nu s-a construit"; }
cp build/hao "$M/priv/hao-r"; H="$M/priv/hao-r"
cd "$M" && mkdir -p t && cd t || stop "nu pot crea t/"

pas "pas 4: probe"; echo; echo "=== pas 4: probe (≤5 min; fiecare rulare ≤20 s)"
tbd(){ printf -- "--- !tapi-tbd\ntbd-version: 4\ntargets: [ x86_64-macos, arm64-macos, arm64e-macos ]\ninstall-name: '%s'\nexports:\n  - targets: [ x86_64-macos, arm64-macos, arm64e-macos ]\n    symbols: [ %s ]\n...\n" "$1" "$2"; }
tbd /System/Library/PrivateFrameworks/Sharing.framework/Versions/A/Sharing _SFProcessCanShareURL > Sharing.tbd
tbd /System/Library/PrivateFrameworks/TCC.framework/Versions/A/TCC _TCCAccessPreflightWithAuditToken > TCC.tbd
mkdir -p d; echo gg > d/fisier-gg.txt; DIRF="$(pwd -P)/d/fisier-gg.txt"
cat > p.m <<'X'
#import <Foundation/Foundation.h>
#include <mach/mach.h>
#include <bsm/libbsm.h>
#include <unistd.h>
extern BOOL SFProcessCanShareURL(NSURL *url, audit_token_t token);
extern int TCCAccessPreflightWithAuditToken(CFStringRef service, audit_token_t token) __attribute__((weak_import));
int main(int argc, char **argv){ @autoreleasepool {
  audit_token_t me; mach_msg_type_number_t n = TASK_AUDIT_TOKEN_COUNT;
  if (task_info(mach_task_self(), TASK_AUDIT_TOKEN, (task_info_t)&me, &n) != KERN_SUCCESS) { puts("REZ task_info EȘUAT"); return 2; }
  audit_token_t zero; memset(&zero, 0, sizeof zero);
  printf("REZ pid %s\n", audit_token_to_pid(me) == getpid() ? "EGAL" : "DIFERIT");
  printf("REZ euid %s\n", audit_token_to_euid(me) == geteuid() ? "EGAL" : "DIFERIT");
  NSArray *paths = @[ @(argv[1]), [NSHomeDirectory() stringByAppendingPathComponent:@"Desktop"], @"/etc/master.passwd", @"/System/Library/Kernels", @"/nonexistent/gg-aggspi" ];
  int k = 0;
  for (NSString *p in paths) { NSURL *u = [NSURL fileURLWithPath:p];
    printf("REZ share cale%d token-propriu=%d\n", k, (int)SFProcessCanShareURL(u, me));
    printf("REZ share cale%d token-zero=%d\n", k, (int)SFProcessCanShareURL(u, zero)); k++; }
  if (&TCCAccessPreflightWithAuditToken) {
  printf("REZ tcc camera token-propriu=%d\n", TCCAccessPreflightWithAuditToken(CFSTR("kTCCServiceCamera"), me));
  printf("REZ tcc camera token-zero=%d\n", TCCAccessPreflightWithAuditToken(CFSTR("kTCCServiceCamera"), zero)); } else puts("REZ tcc absent");
  puts("REZ SFARSIT");
  } return 0; }
X
for a in x86_64 arm64; do t 120 clang -arch $a -isysroot "$SDK" -fobjc-arc -framework Foundation p.m Sharing.tbd -Wl,-weak_library,TCC.tbd -o p-$a > cc-$a.log 2>&1 || { head -5 cc-$a.log; stop "compilarea p $a"; }; done
codesign -s - -f p-x86_64 p-arm64 2>/dev/null; echo "compilat: oracol x86_64 + arm64 ($(lipo -archs p-arm64))"
o=$(t 20 ./p-x86_64 "$DIRF" 2>&1); r=$?; printf '%s\n' "$o" | grep '^REZ' > oracol.txt; echo "--- ORACOL x86_64 nativ ($(sig $r))"; sed 's/^/  /' oracol.txt
grep -q 'REZ SFARSIT' oracol.txt || stop "oracolul nativ nu a terminat — proba nu are referință"
o=$(t 20 ./p-arm64 "$DIRF" 2>&1); r=$?; printf '%s\n' "$o" | grep '^REZ' > control.txt
echo "--- CONTROL arm64 prin HAO INSTALAT dc4bd934 ($(sig $r)): $(grep -c . control.txt) linii"
diff oracol.txt control.txt > /dev/null && inf "controlul (HAO instalat) dă același rezultat ca nativul: defectul nu se reproduce în program; candidatul se judecă doar față de oracol" || { inf "control ≠ oracol (defectul reprodus cu HAO instalat)"; diff oracol.txt control.txt | head -6 | sed 's/^/    /'; printf '%s\n' "$o" | grep -v '^REZ' | tail -2 | cut -c1-200 | sed 's/^/    /'; }
f="$(pwd -P)/p-arm64"; o=$(t 20 "$H" -- "$f" "$DIRF" 2>&1); r=$?; printf '%s\n' "$o" | grep '^REZ' > candidat.txt
echo "--- CANDIDAT arm64 prin hao privat (R2 + rândul corectat) ($(sig $r))"; sed 's/^/  /' candidat.txt
if diff oracol.txt candidat.txt > /dev/null; then ok "candidat IDENTIC cu oracolul nativ: $(grep -c . oracol.txt) linii (share pozitiv/negativ, token zero, pid/euid, TCC)"
else ko "candidat diferit de oracol"; diff oracol.txt candidat.txt | sed 's/^/    /' | head -12; printf '%s\n' "$o" | grep -v '^REZ' | tail -3 | cut -c1-200 | sed 's/^/    /'; fi
grep -q 'token-propriu=1' oracol.txt && grep -q 'token-zero=0' oracol.txt && ok "oracolul are și rezultate pozitive (1), și negative (0): proba deosebește" || inf "oracolul nu are ambele rezultate (1 și 0) la share: $(grep share oracol.txt | awk '{print $NF}' | sort | uniq -c | tr '\n' ' ')"
f2="$(pwd -P)/p-arm64"; o=$(t 20 env DYLD_PRINT_LIBRARIES=0 "$M/priv/hao-r" -- "$f2" "$DIRF" 2>&1 | grep -c 'REZ'); [ "$o" -ge 10 ] && ok "rulare repetată stabilă ($o linii)" || ko "rulare repetată: $o linii"
printf '#include <stdio.h>\nint main(void){puts("GG-C-OK");return 0;}\n' > c.c
t 120 clang -arch arm64 -isysroot "$SDK" c.c -o c-arm && { o=$(t 15 "$H" -- "$(pwd -P)/c-arm" 2>&1 | tail -1); [ "$o" = GG-C-OK ] && ok "C arm64 prin hao privat" || ko "C arm64: $o"; }

pas "pas 5: livrabile"; echo; echo "=== pas 5: livrabile"
cd "$M" || stop "nu pot intra în $M"
{ echo "GG_AGGSPI_R1_LIBHAO_SHA256=$(shasum -a 256 priv/libhao.dylib | cut -d' ' -f1)"; echo "GG_AGGSPI_R1_BASE=MODA-R2 (680bbd02 + GG-MODA-R1R2-complet.patch 64bd83ff)"; echo "GG_AGGSPI_R1_R2CTL_SHA256=$(shasum -a 256 libhao-R2ctl.dylib | cut -d' ' -f1)"; echo "GG_AGGSPI_R1_IDENTITY_SHA256=$(shasum -a 256 priv/libhao_identity.dylib | cut -d' ' -f1)"; echo "GG_AGGSPI_R1_PATCH_SHA256=$(shasum -a 256 GG-AGGSPI-R1.patch | cut -d' ' -f1)"; } > sha.txt
sed 's/^/  /' sha.txt
rm -f priv/hao-r
fin
EOF
{
echo "GG_AGGSPI_R1 start $(date '+%F %T')"
[ -f "$P1" ] || { echo "STOP: lipsește $P1"; exit 1; }
busy=$("${SSH[@]}" 'pgrep -f "Developer/GG-(MODA-R2|AGGSPI-R1|A-SEC)/|cc1.*GG-AGGSPI" | tr "\n" " "' 2>/dev/null) || { echo "STOP: MacBook-ul nu răspunde prin SSH"; exit 1; }
[ -z "${busy// /}" ] || { echo "STOP: pe MacBook rulează deja o probă (pid $busy)"; exit 1; }
"${SSH[@]}" 'rm -rf "${HOME:?}/Developer/GG-AGGSPI-R1" /tmp/gg-aggspi.txt; mkdir -p "${HOME:?}/Developer/GG-AGGSPI-R1"' 2>&1
scp -q -o ControlPath="$CP" "$P1" "$TARGET:Developer/GG-AGGSPI-R1/moda.patch" || { echo "STOP: copierea pe MacBook a eșuat"; exit 1; }
st=$(printf '%s' "$REMOTE" | "${SSH[@]}" 'cat > "$HOME/Developer/GG-AGGSPI-R1/m.sh"; nohup bash "$HOME/Developer/GG-AGGSPI-R1/m.sh" > /tmp/gg-aggspi.txt 2>&1 & echo "@@PID $!"' 2>&1)
RP=$(printf '%s\n' "$st" | sed -n 's/^@@PID \([0-9][0-9]*\)$/\1/p' | tail -1); [ -n "$RP" ] || { echo "STOP: pornirea a eșuat: $st"; exit 1; }
echo "[$(date +%T)] pornit pe MacBook (pid $RP), cu nohup"
n=0; fin=0; last=$(date +%s)
TTY=/dev/tty; [ -w /dev/tty ] || TTY=/dev/null
for i in $(seq 1 3000); do
  sleep 3
  chunk=$("${SSH[@]}" "f=/tmp/gg-aggspi.txt; c=\$(wc -l < \$f 2>/dev/null | tr -d ' '); c=\${c:-0}; [ \$c -gt $n ] && sed -n \"$((n+1)),\${c}p\" \$f; echo \"@@C \$c\"; kill -0 $RP 2>/dev/null && echo '@@VIU 1' || echo '@@VIU 0'; sed 's/^/@@S /' /tmp/gg-aggspi-status.txt 2>/dev/null" 2>/dev/null) || continue
  sl=$(printf '%s\n' "$chunk" | sed -n 's/^@@S //p' | awk '{if(NR>1) printf "  ▸  "; printf "%s",$0}' | cut -c1-$(( $(tput cols 2>/dev/null || echo 160) - 2 )))
  printf '\r\033[K' > $TTY
  c=$(printf '%s\n' "$chunk" | sed -n 's/^@@C \([0-9][0-9]*\)$/\1/p' | tail -1); [ -n "$c" ] || continue
  printf '%s\n' "$chunk" | grep -v '^@@' | grep -v '^$'
  [ "$c" -gt "$n" ] && { n=$c; last=$(date +%s); }
  printf '%s\n' "$chunk" | grep -q GG_AGGSPI_REMOTE_END && { fin=1; break; }
  printf '%s\n' "$chunk" | grep -q '^@@VIU 0' && { sleep 2; "${SSH[@]}" "sed -n '$((n+1)),\$p' /tmp/gg-aggspi.txt" 2>/dev/null; echo "[$(date +%T)] STOP: procesul de pe MacBook nu mai există"; break; }
  [ -n "$sl" ] && printf '\033[7m %s \033[0m' "$sl" > $TTY
  now=$(date +%s); [ $((now-last)) -ge 300 ] && [ $(( (now-last) % 300 )) -lt 3 ] && echo "[$(date +%T)] (puls) $(( (now-last)/60 )) min fără linii noi | ${sl:-fără stare}"
done
printf '\r\033[K' > $TTY
if [ $fin = 1 ]; then
  scp -q -o ControlPath="$CP" "$TARGET:Developer/GG-AGGSPI-R1/GG-AGGSPI-R1.patch" "$D/GG-AGGSPI-R1.patch" 2>/dev/null && echo "[$(date +%T)] patch: $D/GG-AGGSPI-R1.patch"
  scp -q -o ControlPath="$CP" "$TARGET:Developer/GG-AGGSPI-R1/sha.txt" "$D/sha-AGGSPI-R1.txt" 2>/dev/null && echo "[$(date +%T)] hash-uri: $D/sha-AGGSPI-R1.txt"
  for f in make1.log $("${SSH[@]}" 'cd Developer/GG-AGGSPI-R1/priv 2>/dev/null && ls sample-*.txt 2>/dev/null'); do scp -q -o ControlPath="$CP" "$TARGET:Developer/GG-AGGSPI-R1/priv/$f" "$D/rapoarte/R1b-$STAMP-$f" 2>/dev/null && echo "[$(date +%T)] diagnostic: $D/rapoarte/R1b-$STAMP-$f"; done
  "${SSH[@]}" 'rm -f /tmp/gg-aggspi.txt /tmp/gg-aggspi-pas.txt /tmp/gg-aggspi-status.txt; cd Developer/GG-AGGSPI-R1/priv 2>/dev/null && rm -f make1.log sample-*.txt' 2>&1
else echo "ATENȚIE: proba n-a terminat normal aici; ieșirea rămâne pe MacBook în /tmp/gg-aggspi.txt"; fi
ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1
echo "GG_AGGSPI_R1_END $(date '+%F %T')"
} 2>&1 | tee "$OUT"
echo; echo "Raport: $OUT"; echo "Spune-mi „Gata”."

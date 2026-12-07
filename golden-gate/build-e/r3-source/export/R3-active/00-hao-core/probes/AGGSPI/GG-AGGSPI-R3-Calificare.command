#!/bin/bash
# GG-AGGSPI-R3-Calificare — calificarea funcțională a GG-CORE-AGGSPI-ORDER r1 pe baza R3 (HAO e0422273), FĂRĂ compilare de libhao. Nimic instalat.
# Candidați: ~/Developer/GG-R3/priv/full/hao-r (decide PASS) și, dacă există, priv/core/hao-r (informativ); fiecare hao-r are rpath spre libhao-ul din directorul lui.
# De ce e nevoie de probă funcțională, nu doar de sursă: upstream a adăugat apeluri fuzionate spre stub-urile de import și funcții leaf chemate direct din JIT;
# deci apelul SFProcessCanShareURL se exersează și rece (o dată) și cald (în buclă de 3000, ca să intre pe drumul JIT).
#   pas 1 (≤1 min)  candidații: hash libhao, rpath hao-r, semnătura corectată în imagine; HAO instalat (control)
#   pas 2 (≤3 min)  program de probă x86_64 (ORACOL nativ) + arm64; profil sandbox care interzice citirea unui director „secret”
#   pas 3 (≤4 min)  rulări: A normal, B sub sandbox (ramura negativă), C buclă caldă; fiecare: ORACOL / CONTROL (HAO instalat) / CANDIDAT full (/ core)
#   pas 4           verdict + curățenie (pe MacBook nu rămâne nimic de la probă)
# PASS = candidatul full identic cu oracolul nativ în A, B și C (linie cu linie), stabil la a doua rulare, C arm64 OK,
#        iar în B oracolul dă 0 la calea interzisă (ramura negativă chiar exersată). Dacă oracolul nu dă 0 nici sub sandbox → INFO + limită documentată.
set -u
D="$HOME/Desktop/Golden/GG-AGGSPI-R1"; TARGET="${1:-gg-user@192.0.2.10}"; S=$(date +%Y%m%d-%H%M%S); mkdir -p "$D/rapoarte"; OUT="$D/rapoarte/AGGSPI-R3-Calificare-$S.txt"
CP="/tmp/gg-aggspi-r3-%C"; SSH=(ssh -o ConnectTimeout=30 -o ServerAliveInterval=15 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=10m "$TARGET")
{
echo "GG_AGGSPI_R3 start $(date '+%F %T')"
"${SSH[@]}" 'bash -s' <<'EOF' 2>&1
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
exec > >(while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done) 2>&1
R="$HOME/Developer/GG-R3/priv"; W="$HOME/Developer/GG-AGGSPI-R3T"
t(){ perl -e 'my $s=shift; my $p=fork; if(!$p){setpgrp(0,0); exec @ARGV or exit 127} $SIG{ALRM}=sub{kill "KILL",-$p; exit 124}; alarm $s; waitpid $p,0; my $r=$?; exit(($r & 127) ? 128+($r & 127) : $r>>8)' "$@"; }
sig(){ case $1 in 124) echo "TIMEOUT";; 13[0-9]|14[0-9]) echo "semnal $(( $1-128 ))";; *) echo "rc=$1";; esac; }
PASS=0; FAIL=0; INFO=0
ok(){ PASS=$((PASS+1)); echo "PASS  $*"; }; ko(){ FAIL=$((FAIL+1)); echo "FAIL  $*"; }; inf(){ INFO=$((INFO+1)); echo "INFO  $*"; }
fin(){ [ -e "$W/.start" ] && find "$HOME/Library/Logs/DiagnosticReports" -maxdepth 1 \( -name 'p-arm64*' -o -name 'p-x86_64*' -o -name 'hao-r*' -o -name 'c-arm*' \) -newer "$W/.start" -print -delete 2>/dev/null | sed 's/^/șters raport de crash al probei: /'; cd "$HOME" && rm -rf "${W:?}"; echo; echo "REZULTAT AGGSPI-R3: PASS=$PASS FAIL=$FAIL INFO=$INFO"; [ -e "$W" ] && echo "ATENȚIE: $W a rămas" || echo "ZERO LEFTOVERS ($W șters; priv/ din GG-R3 neatins)"; echo GG_AGGSPI_R3_END; exit 0; }
stop(){ ko "STOP: $1"; fin; }
SDK=$(ls -d /Library/Developer/CommandLineTools/SDKs/MacOSX27*.sdk 2>/dev/null | tail -1); [ -n "$SDK" ] || SDK=$(xcrun --sdk macosx --show-sdk-path 2>/dev/null)
echo "=== pas 1: candidații"
echo "HAO instalat (CONTROL): libhao $(shasum -a 256 /usr/lib/hao/libhao.dylib | cut -c1-16), identitate $(shasum -a 256 /usr/lib/hao/libhao_identity.dylib | cut -c1-16)"
C=""
for v in full core; do H="$R/$v/hao-r"; L="$R/$v/libhao.dylib"
  if [ -x "$H" ] && [ -f "$L" ]; then
    rp=$(otool -l "$H" | grep -A2 LC_RPATH | awk '/ path /{print $2}' | tr '\n' ' ')
    echo "$v: libhao $(shasum -a 256 "$L" | cut -c1-16) ($(stat -f %z "$L") B), identitate $(shasum -a 256 "$R/$v/libhao_identity.dylib" 2>/dev/null | cut -c1-16), hao-r rpath: $rp, __RESTRICT: $(otool -l "$H" | grep -c __RESTRICT)"
    case " $rp " in *" $R/$v "*|*" $R/$v/ "*) ok "$v: hao-r se leagă de libhao-ul din $R/$v";; *) ko "$v: rpath-ul hao-r nu e $R/$v"; continue;; esac
    strings -a "$L" | grep -q -x 'B^v{?=\[8I\]}' && ok "$v: imaginea conține semnătura corectată B^v{?=[8I]}" || ko "$v: semnătura corectată lipsește din imagine"
    C="$C $v"
  else inf "$v: lipsește ($H sau $L)"; fi
done
case " $C " in *" full "*) ;; *) stop "candidatul full nu există: rulează întâi GG-R3-Build.command";; esac
rm -rf "$W"; mkdir -p "$W" && cd "$W" || stop "nu pot crea $W"; touch .start
echo; echo "=== pas 2: programul de probă"
tbd(){ printf -- "--- !tapi-tbd\ntbd-version: 4\ntargets: [ x86_64-macos, arm64-macos, arm64e-macos ]\ninstall-name: '%s'\nexports:\n  - targets: [ x86_64-macos, arm64-macos, arm64e-macos ]\n    symbols: [ %s ]\n...\n" "$1" "$2"; }
tbd /System/Library/PrivateFrameworks/Sharing.framework/Versions/A/Sharing _SFProcessCanShareURL > Sharing.tbd
tbd /System/Library/PrivateFrameworks/TCC.framework/Versions/A/TCC _TCCAccessPreflightWithAuditToken > TCC.tbd
mkdir -p d secret; echo gg > d/fisier-gg.txt; echo gg > secret/interzis.txt
DIRF="$(pwd -P)/d/fisier-gg.txt"; SEC="$(pwd -P)/secret/interzis.txt"
printf '(version 1)\n(allow default)\n(deny file-read* (subpath "%s"))\n' "$(pwd -P)/secret" > sb.prof
cat > p.m <<'X'
#import <Foundation/Foundation.h>
#include <mach/mach.h>
#include <bsm/libbsm.h>
#include <unistd.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
extern BOOL SFProcessCanShareURL(NSURL *url, audit_token_t token);
extern int TCCAccessPreflightWithAuditToken(CFStringRef service, audit_token_t token) __attribute__((weak_import));
int main(int argc, char **argv){ @autoreleasepool {
  const char *mode = argv[1]; const char *f = argv[2]; const char *sec = argv[3];
  audit_token_t me; mach_msg_type_number_t n = TASK_AUDIT_TOKEN_COUNT;
  if (task_info(mach_task_self(), TASK_AUDIT_TOKEN, (task_info_t)&me, &n) != KERN_SUCCESS) { puts("REZ task_info EȘUAT"); return 2; }
  audit_token_t zero; memset(&zero, 0, sizeof zero);
  printf("REZ %s pid %s euid %s\n", mode, audit_token_to_pid(me) == getpid() ? "EGAL" : "DIFERIT", audit_token_to_euid(me) == geteuid() ? "EGAL" : "DIFERIT");
  FILE *h = fopen(sec, "r"); printf("REZ %s citire-secret %s\n", mode, h ? "DA" : "NU"); if (h) fclose(h);
  NSArray *paths = @[ @(f), @(sec), [NSHomeDirectory() stringByAppendingPathComponent:@"Desktop"], @"/etc/master.passwd", @"/nonexistent/gg-aggspi" ];
  if (!strcmp(mode, "cald")) {
    long s1 = 0, s0 = 0; NSURL *u1 = [NSURL fileURLWithPath:@(f)], *u0 = [NSURL fileURLWithPath:@(sec)];
    for (int i = 0; i < 3000; i++) { s1 += SFProcessCanShareURL(u1, me); s0 += SFProcessCanShareURL(u0, me); s0 += SFProcessCanShareURL(u0, zero); }
    printf("REZ cald 3000x fisier=%ld secret+zero=%ld\n", s1, s0);
  } else {
    int k = 0;
    for (NSString *p in paths) { NSURL *u = [NSURL fileURLWithPath:p];
      printf("REZ %s share cale%d token-propriu=%d token-zero=%d\n", mode, k, (int)SFProcessCanShareURL(u, me), (int)SFProcessCanShareURL(u, zero)); k++; }
    if (&TCCAccessPreflightWithAuditToken)
      printf("REZ %s tcc camera token-propriu=%d token-zero=%d\n", mode, TCCAccessPreflightWithAuditToken(CFSTR("kTCCServiceCamera"), me), TCCAccessPreflightWithAuditToken(CFSTR("kTCCServiceCamera"), zero));
    else printf("REZ %s tcc absent\n", mode);
  }
  printf("REZ %s SFARSIT\n", mode);
  } return 0; }
X
for a in x86_64 arm64; do echo "compilez programul de probă ($a)"; t 150 clang -arch $a -isysroot "$SDK" -fobjc-arc -framework Foundation -lbsm p.m Sharing.tbd -Wl,-weak_library,TCC.tbd -o p-$a > cc-$a.log 2>&1 || { head -6 cc-$a.log; stop "compilarea p $a"; }; done
codesign -s - -f p-x86_64 p-arm64 2>/dev/null; echo "compilat: $(lipo -archs p-x86_64) + $(lipo -archs p-arm64); profil sandbox: interzice citirea $(pwd -P)/secret"
printf '#include <stdio.h>\nint main(void){puts("GG-C-OK");return 0;}\n' > c.c; t 120 clang -arch arm64 -isysroot "$SDK" c.c -o c-arm 2>/dev/null
echo; echo "=== pas 3: rulări (fiecare ≤30 s)"
F="$(pwd -P)/p-arm64"
run(){ # $1 = cine (oracol|control|full|core), $2 = mod (normal|sandbox|cald)
  local pre=() cmd=()
  [ "$2" = sandbox ] && pre=(sandbox-exec -f "$(pwd -P)/sb.prof")
  case $1 in oracol) cmd=(./p-x86_64);; control) cmd=(./p-arm64);; *) cmd=("$R/$1/hao-r" -- "$F");; esac
  t 30 "${pre[@]}" "${cmd[@]}" "$2" "$DIRF" "$SEC" > out-$1-$2.raw 2>&1; local r=$?
  grep '^REZ' out-$1-$2.raw > out-$1-$2.txt; echo "  $1/$2: $(sig $r), $(grep -c . out-$1-$2.txt) linii"
  [ $r = 0 ] || grep -v '^REZ' out-$1-$2.raw | tail -2 | cut -c1-200 | sed 's/^/      /'; }
for m in normal sandbox cald; do
  echo "--- mod $m"
  for w in oracol control $C; do run $w $m; done
  sed 's/^/    oracol: /' out-oracol-$m.txt
  grep -q "REZ $m SFARSIT" out-oracol-$m.txt || { ko "oracolul nativ nu a terminat în modul $m: nu există referință"; continue; }
  diff -q out-oracol-$m.txt out-control-$m.txt >/dev/null && inf "$m: HAO instalat = nativ (defectul nu apare în acest mod)" || inf "$m: HAO instalat ≠ nativ (defectul reprodus: $(grep -o 'addr 0x[0-9a-f]*' out-control-$m.raw | head -1))"
  for v in $C; do
    if diff out-oracol-$m.txt out-$v-$m.txt > dif-$v-$m.txt; then
      [ $v = full ] && ok "full/$m: IDENTIC cu oracolul nativ ($(grep -c . out-oracol-$m.txt) linii)" || inf "core/$m: identic cu oracolul"
    else
      [ $v = full ] && ko "full/$m: diferit de oracol" || inf "core/$m: diferit de oracol"; sed 's/^/      /' dif-$v-$m.txt | head -10; fi
  done
done
grep -q 'citire-secret NU' out-oracol-sandbox.txt && ok "sandbox activ în oracol (citirea directorului secret refuzată)" || ko "sandbox-ul nu a refuzat citirea în oracol: modul sandbox nu e valid"
grep -q 'citire-secret NU' out-full-sandbox.txt && ok "sandbox activ și în candidat (aceeași politică de acces)" || ko "candidatul citește directorul secret sub sandbox (politica de acces NU e păstrată)"
neg=$(grep 'sandbox share cale1 ' out-oracol-sandbox.txt | grep -o 'token-propriu=[01]')
negc=$(grep 'sandbox share cale1 ' out-full-sandbox.txt | grep -o 'token-propriu=[01]')
if [ "$neg" = "token-propriu=0" ]; then [ "$negc" = "$neg" ] && ok "ramura NEGATIVĂ exersată: nativ, sub sandbox, SFProcessCanShareURL(cale interzisă, token propriu) = 0, iar candidatul dă tot 0" || ko "ramura negativă: nativ 0, candidat ${negc:-fără rezultat}"
else inf "ramura negativă NU s-a putut provoca nici sub sandbox (nativ: $neg pentru calea interzisă): limita rămâne documentată, verdictul se sprijină pe egalitatea cu nativul"; fi
o=$(t 30 "$R/full/hao-r" -- "$F" normal "$DIRF" "$SEC" 2>&1 | grep '^REZ' | diff - out-oracol-normal.txt >/dev/null && echo ok); [ "$o" = ok ] && ok "full: a doua rulare identică" || ko "full: a doua rulare diferă"
o=$(t 15 "$R/full/hao-r" -- "$(pwd -P)/c-arm" 2>&1 | tail -1); [ "$o" = GG-C-OK ] && ok "full: C arm64 OK" || ko "full: C arm64: $o"
echo; echo "=== pas 4: verdict"
[ $FAIL = 0 ] && echo "VERDICT: PASS (candidat full = nativ în normal, sandbox și cald)" || echo "VERDICT: FAIL ($FAIL)"
fin
EOF
ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1
echo "GG_AGGSPI_R3 gata $(date '+%F %T')"
} 2>&1 | tee "$OUT"
echo; echo "Raport: $OUT"; echo "Spune-mi „Gata”."

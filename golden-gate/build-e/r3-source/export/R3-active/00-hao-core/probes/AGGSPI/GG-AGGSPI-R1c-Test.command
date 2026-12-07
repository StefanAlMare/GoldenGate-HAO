#!/bin/bash
# GG-AGGSPI-R1c-Test — doar pasul de probă din R1b, FĂRĂ recompilare. Nimic instalat (/usr/lib/hao, /usr/libexec/hao neatinse).
# R1b a construit candidatul (libhao 4.719.504 B = MODA-R2 + rândul SFProcessCanShareURL; diferă de R2 de control, conține semnătura nouă) și hao-r privat,
# dar programul de probă nu s-a legat: lipsea -lbsm (audit_token_to_pid/euid). R1c folosește exact ~/Developer/GG-AGGSPI-R1/priv.
#   pas 1 (≤1 min)  verific candidatul rămas (hash, hao-r, legătura hao-r → libhao privat)
#   pas 2 (≤4 min)  același program: ORACOL x86_64 nativ / CONTROL arm64 prin HAO instalat / CANDIDAT arm64 prin hao privat
#                   SFProcessCanShareURL pe 5 căi × (token propriu, token zero) + regresii pid/euid (rânduri manuale) + TCC (rând generat)
#   pas 3           livrabile pe iMac (sha + patch); pe MacBook rămân DOAR priv/libhao.dylib, priv/libhao_identity.dylib, patch, sha
set -u
D="$HOME/Desktop/Golden/GG-AGGSPI-R1"; TARGET="${1:-gg-user@192.0.2.10}"; S=$(date +%Y%m%d-%H%M%S); OUT="$D/rapoarte/AGGSPI-R1c-$S.txt"
CP="/tmp/gg-aggspi-c-%C"; SSH=(ssh -o ConnectTimeout=30 -o ServerAliveInterval=15 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=10m "$TARGET")
{
echo "GG_AGGSPI_R1c start $(date '+%F %T')"
"${SSH[@]}" 'bash -s' <<'EOF' 2>&1
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
exec > >(while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done) 2>&1
M="$HOME/Developer/GG-AGGSPI-R1"; H="$M/priv/hao-r"
t(){ perl -e 'my $s=shift; my $p=fork; if(!$p){setpgrp(0,0); exec @ARGV or exit 127} $SIG{ALRM}=sub{kill "KILL",-$p; exit 124}; alarm $s; waitpid $p,0; my $r=$?; exit(($r & 127) ? 128+($r & 127) : $r>>8)' "$@"; }
sig(){ case $1 in 124) echo "TIMEOUT";; 13[0-9]|14[0-9]) echo "semnal $(( $1-128 ))";; *) echo "rc=$1";; esac; }
PASS=0; FAIL=0; INFO=0
ok(){ PASS=$((PASS+1)); echo "PASS  $*"; }; ko(){ FAIL=$((FAIL+1)); echo "FAIL  $*"; }; inf(){ INFO=$((INFO+1)); echo "INFO  $*"; }
fin(){ cd "$M" 2>/dev/null && { rm -rf t; rm -f priv/hao-r priv/sample-*.txt; }; echo; echo "REZULTAT AGGSPI-R1c: PASS=$PASS FAIL=$FAIL INFO=$INFO"; echo "rămâne pe MacBook: $(cd "$M" && find . -type f | sed 's|^\./||' | tr '\n' ' ')"; echo GG_AGGSPI_R1c_END; exit 0; }
stop(){ ko "STOP: $1"; fin; }
SDK=$(ls -d /Library/Developer/CommandLineTools/SDKs/MacOSX27*.sdk 2>/dev/null | tail -1); [ -n "$SDK" ] || SDK=$(xcrun --sdk macosx --show-sdk-path 2>/dev/null)
echo "=== pas 1: candidatul rămas din R1b"
[ -f "$M/priv/libhao.dylib" ] && [ -x "$H" ] || stop "lipsește priv/libhao.dylib sau priv/hao-r"
echo "libhao instalat $(shasum -a 256 /usr/lib/hao/libhao.dylib | cut -c1-16) | candidat $(shasum -a 256 $M/priv/libhao.dylib | cut -c1-16) ($(stat -f %z $M/priv/libhao.dylib) B) | R2 probat 08026b68f401a7ae"
otool -L "$H" | grep -q '@rpath/libhao.dylib\|/libhao.dylib' && otool -l "$H" | grep -A2 LC_RPATH | grep -q "$M/priv" && ok "hao-r se leagă de libhao-ul privat (rpath $M/priv)" || stop "hao-r nu indică spre priv/"
strings -a "$M/priv/libhao.dylib" | grep -q -x 'B^v{?=\[8I\]}' && ok "candidatul conține semnătura corectată" || ko "semnătura corectată lipsește"
mkdir -p "$M/t" && cd "$M/t" || stop "nu pot crea t/"
echo; echo "=== pas 2: probe (fiecare rulare ≤20 s)"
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
for a in x86_64 arm64; do echo "compilez programul de probă ($a)"; t 120 clang -arch $a -isysroot "$SDK" -fobjc-arc -framework Foundation -lbsm p.m Sharing.tbd -Wl,-weak_library,TCC.tbd -o p-$a > cc-$a.log 2>&1 || { head -6 cc-$a.log; stop "compilarea p $a"; }; done
codesign -s - -f p-x86_64 p-arm64 2>/dev/null; echo "compilat: oracol $(lipo -archs p-x86_64) + $(lipo -archs p-arm64)"
echo "rulez ORACOLUL (x86_64 nativ)"; o=$(t 20 ./p-x86_64 "$DIRF" 2>&1); r=$?; printf '%s\n' "$o" | grep '^REZ' > oracol.txt; echo "--- ORACOL ($(sig $r))"; sed 's/^/  /' oracol.txt
grep -q 'REZ SFARSIT' oracol.txt || stop "oracolul nativ nu a terminat — proba nu are referință"
echo "rulez CONTROLUL (arm64 prin HAO instalat)"; o=$(t 20 ./p-arm64 "$DIRF" 2>&1); r=$?; printf '%s\n' "$o" | grep '^REZ' > control.txt
echo "--- CONTROL ($(sig $r)): $(grep -c . control.txt) linii"
if diff oracol.txt control.txt > /dev/null; then inf "controlul (HAO instalat) = nativ: defectul nu se reproduce în program; candidatul se judecă doar față de oracol"
else inf "control ≠ oracol: defectul reprodus cu HAO instalat"; diff oracol.txt control.txt | head -6 | sed 's/^/    /'; printf '%s\n' "$o" | grep -v '^REZ' | tail -2 | cut -c1-200 | sed 's/^/    /'; fi
echo "rulez CANDIDATUL (arm64 prin hao privat)"; f="$(pwd -P)/p-arm64"; o=$(t 20 "$H" -- "$f" "$DIRF" 2>&1); r=$?; printf '%s\n' "$o" | grep '^REZ' > candidat.txt
echo "--- CANDIDAT ($(sig $r))"; sed 's/^/  /' candidat.txt
if diff oracol.txt candidat.txt > /dev/null; then ok "candidat IDENTIC cu oracolul nativ: $(grep -c . oracol.txt) linii (share pozitiv/negativ, token zero, pid/euid, TCC)"
else ko "candidat diferit de oracol"; diff oracol.txt candidat.txt | sed 's/^/    /' | head -12; printf '%s\n' "$o" | grep -v '^REZ' | tail -3 | cut -c1-200 | sed 's/^/    /'; fi
sv=$(grep 'share' oracol.txt | awk -F= '{print $NF}' | sort -u | tr '\n' ' '); case "$sv" in *0*1*|*1*0*) ok "oracolul are la share și 1, și 0: proba deosebește pozitiv de negativ";; *) inf "la share oracolul dă doar: $sv";; esac
o=$(t 20 "$H" -- "$f" "$DIRF" 2>&1 | grep '^REZ' | diff - oracol.txt >/dev/null && echo ok); [ "$o" = ok ] && ok "a doua rulare a candidatului: identică" || ko "a doua rulare a candidatului diferă"
printf '#include <stdio.h>\nint main(void){puts("GG-C-OK");return 0;}\n' > c.c
t 120 clang -arch arm64 -isysroot "$SDK" c.c -o c-arm && { o=$(t 15 "$H" -- "$(pwd -P)/c-arm" 2>&1 | tail -1); [ "$o" = GG-C-OK ] && ok "C arm64 prin hao privat" || ko "C arm64: $o"; }
echo; echo "=== pas 3: livrabile"
cd "$M" || stop "nu pot intra în $M"
{ echo "GG_AGGSPI_R1_LIBHAO_SHA256=$(shasum -a 256 priv/libhao.dylib | cut -d' ' -f1)"; echo "GG_AGGSPI_R1_BASE=MODA-R2 (680bbd02 + GG-MODA-R1R2-complet.patch 64bd83ff; R2 control 08026b68 reprodus)"; echo "GG_AGGSPI_R1_IDENTITY_SHA256=$(shasum -a 256 priv/libhao_identity.dylib | cut -d' ' -f1)"; echo "GG_AGGSPI_R1_PATCH_SHA256=$(shasum -a 256 GG-AGGSPI-R1.patch | cut -d' ' -f1)"; echo "GG_AGGSPI_R1_SRC=Users/gg-user/Developer/GG-AGGSPI-R1/priv"; } > sha.txt
sed 's/^/  /' sha.txt
fin
EOF
scp -q -o ControlPath="$CP" "$TARGET:Developer/GG-AGGSPI-R1/sha.txt" "$D/sha-AGGSPI-R1.txt" 2>/dev/null && echo "hash-uri: $D/sha-AGGSPI-R1.txt"
ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1
echo "GG_AGGSPI_R1c gata $(date '+%F %T')"
} 2>&1 | tee "$OUT"
echo; echo "Raport: $OUT"; echo "Spune-mi „Gata”."

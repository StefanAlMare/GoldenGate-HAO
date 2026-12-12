#!/bin/bash
# GG-L9-XUS-Root r2 (12.12; GG-ISS-068 AirDrop) — PROBĂ PE MACBOOK, NIMIC INSTALAT.
# Testul ca root al candidatului L9 cu 28 GG-HAO-XPC-USERSESSION r2 (ținta xpc_connection_set_target_uid pusă la activarea
#   conexiunii). Rulează singur după GG-L9-Construire r2 (parola vine de acolo, pe un descriptor) sau separat (cere parola o dată).
#   Testează exact build/libhao-L9.dylib cu sha-ul din build/L9-candidat.txt, fără recompilare; refuză candidatul r1 (periculos).
#   Contextul = al lui bluetoothd: un job launchd real din domeniul sistem (root), pornit temporar din /private/var/tmp/gg-l9x și
#   scos la final (bootout + ștergere). Criteriul = evenimentul conexiunii (INVALID = căutare eșuată; INTERRUPTED/NONE = serviciul
#   găsit) și codul de ieșire (niciun program oprit de libxpc), plus liniile de jurnal GG-HAO-XPC-USERSESSION ale fiecărui pid.
# Pași: 0 intrări + parola; 1 priv = /usr/lib/hao instalat cu libhao.dylib = L9; 2 hao-r privat; 3 programele de test (C și NSXPC:
#   oaspete arm64 sub hao-r, nativ x86_64 simplu și nativ x86_64 cu L9 legat în proces, ca să treacă prin interpunere și apelurile
#   SPI); 4 ca utilizator (L9 inert); 5 jobul din domeniul sistem: martorii nativi (fără țintă = defectul), controalele native
#   (ținta pusă corect, privileged, suspend), L9 în proces (resume, activate, suspend, privileged pus după creare, ținta pusă de
#   apelant, trustd), L6 instalat (martor sub HAO), L9 oaspete (NSXPC = calea lui RPClient, NSXPC cu ținta pusă de apelant, C, trustd).
# Rezultat: GG-ETAPA2/build/L9-xus-root.txt; raport GG-ETAPA2/rapoarte/L9-XUS-Root-<ora>.txt (+ dosarul cu ieșirile brute).
# Linia finală: GG_L9_XUS_ROOT=PASS|FAIL.
set -u
G="$HOME/Desktop/Golden"; D="$G/GG-ETAPA2"; S=$(date +%Y%m%d-%H%M%S); mkdir -p "$D/rapoarte" "$D/build"; OUT="$D/rapoarte/L9-XUS-Root-$S.txt"; RD="$D/rapoarte/L9-XUS-Root-$S"
CP="/tmp/gg-l9x-%C"; LB="$D/build/libhao-L9.dylib"; CAND="$D/build/L9-candidat.txt"
{
echo "GG_L9_XUS_ROOT start $(date '+%F %T') (r2)"
echo "=== 0: intrări"
LSHA=$(sed -n 's/^GG_L9_LIBHAO_SHA256=//p' "$CAND" 2>/dev/null | tail -1)
printf '%s' "$LSHA" | grep -q -E '^[0-9a-f]{64}$' || { echo "STOP: $CAND lipsește sau nu are GG_L9_LIBHAO_SHA256"; exit 1; }
grep -q '^GG_L9_TREE=.*XPC-USERSESSION r2' "$CAND" || { echo "STOP: candidatul din build/ nu e construit cu 28 XPC-USERSESSION r2 (r1 oprește procesele; nu se testează). Rulează întâi GG-L9-Construire r2."; exit 1; }
[ "$(shasum -a 256 "$LB" 2>/dev/null | cut -d' ' -f1)" = "$LSHA" ] || { echo "STOP: $LB lipsește sau nu are sha256 ${LSHA:0:8} din L9-candidat.txt"; exit 1; }
echo "  libhao L9 de testat: build/libhao-L9.dylib ${LSHA:0:8}; $(grep -m1 '^GG_L9_TREE=' "$CAND" | cut -c1-220)"
. "$G/GG-RETEA/gg-macbook.sh" || { echo "STOP: lipsește GG-RETEA/gg-macbook.sh"; exit 1; }
gg_mb_gaseste "${1:-}" || { echo "STOP: MacBook-ul nu a fost găsit în rețea"; exit 1; }; TARGET="$GG_MB_TINTA"
SSH=(ssh -o ControlPath="$CP" -o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=40 "${GG_MB_SSHID[@]}" "$TARGET")
SCP=(scp -q -o ControlPath="$CP" "${GG_MB_SSHID[@]}")
echo "=== conexiune MacBook"
ssh -o ControlMaster=yes -o ControlPath="$CP" -o ControlPersist=30m -o ConnectTimeout=30 "${GG_MB_SSHID[@]}" -fN "$TARGET" || { echo "STOP: SSH"; exit 1; }
busy=$("${SSH[@]}" 'pgrep -f "Developer/GG-[A-Z0-9]+[-/]" | tr "\n" " "; pgrep -x make | tr "\n" " "' 2>/dev/null)
[ -z "${busy// /}" ] || { echo "STOP: pe MacBook rulează altă probă sau o compilare (pid $busy). N-o întrerup; rulează din nou după ce se termină."; ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1; exit 1; }
PW=""; XS=0
if [ -n "${GG_PW_FD:-}" ]; then
  echo "=== parola sudo a MacBook-ului: primită de la GG-L9-Construire (cerută acolo la început)"
  IFS= read -r PW <&"$GG_PW_FD"
  printf '%s\n' "$PW" | perl -e 'alarm 60; exec @ARGV' "${SSH[@]}" "sudo -S -p '' -k -v" > /dev/null 2>&1 && XS=1
else
  echo "=== parola sudo a MacBook-ului (o dată, acum; pentru jobul de test din domeniul sistem)"
  sleep 1
  for n in 1 2 3; do printf '\a\n  Parola MacBook-ului (sudo; nu se afișează și nu se salvează): ' > /dev/tty; IFS= read -r -s PW < /dev/tty; echo > /dev/tty
    printf '%s\n' "$PW" | perl -e 'alarm 60; exec @ARGV' "${SSH[@]}" "sudo -S -p '' -k -v" > /dev/null 2>&1 && { XS=1; break; }; echo "  sudo a refuzat parola (încercarea $n din 3)"; done
fi
[ $XS = 1 ] || { PW=""; echo "STOP: sudo a refuzat parola; pe MacBook nu s-a pornit nimic"; ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1; exit 1; }
echo "  parola acceptată (ținută doar în memorie); de aici merge singur, câteva minute"
"${SSH[@]}" 'rm -rf "${HOME:?}/Developer/GG-L9X"; mkdir -p "${HOME:?}/Developer/GG-L9X"' && "${SCP[@]}" "$LB" "$TARGET:Developer/GG-L9X/libhao-L9.dylib" || { PW=""; echo "STOP: copierea pe MacBook"; exit 1; }
"${SSH[@]}" 'cat > "$HOME/Developer/GG-L9X/run.sh"' <<'REMOTE'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
M="$HOME/Developer/GG-L9X"; PV="$M/priv"; HL=/usr/lib/hao; H="$M/hao-r"; LBL=com.goldengate.l9x-test; TD=/private/var/tmp/gg-l9x
LSHA="${1:-}"; ME=$(id -un)
IFS= read -r PW
su_(){ local lim=$1; shift; printf '%s\n' "$PW" | perl -e 'alarm shift; exec @ARGV' "$lim" sudo -S -p '' "$@"; }
nou(){ rm -f "$2.nou" && cp "$1" "$2.nou" && mv -f "$2.nou" "$2"; }
PASS=0; FAIL=0; INFO=0; NEED=27
ok(){ PASS=$((PASS+1)); echo "  PASS  $*"; }; ko(){ FAIL=$((FAIL+1)); echo "  FAIL  $*"; }; inf(){ INFO=$((INFO+1)); echo "  INFO  $*"; }
JOB=0
fin(){ if [ $JOB = 1 ]; then su_ 30 /bin/launchctl bootout system/$LBL > /dev/null 2>&1; fi
  su_ 30 /bin/rm -rf "$TD" > /dev/null 2>&1; su_ 30 /usr/sbin/chown -R "$ME" "$M" > /dev/null 2>&1
  su_ 30 /bin/launchctl print system/$LBL > /dev/null 2>&1 && echo "  ATENȚIE: jobul $LBL e încă încărcat" || echo "  jobul de test scos din launchd; $TD șters"
  PW=""; echo; echo "REZULTAT L9-XUS-Root: PASS=$PASS FAIL=$FAIL INFO=$INFO (necesare: $NEED)"
  echo "GG_L9_XUS_ROOT=$([ $FAIL = 0 ] && [ $PASS -ge $NEED ] && echo PASS || echo FAIL)"; echo GG_L9X_REMOTE_END; exit 0; }
stop(){ ko "STOP: $1"; fin; }
cd "$M" || { echo "GG_L9_XUS_ROOT=FAIL"; exit 0; }
printf '%s' "$LSHA" | grep -q -E '^[0-9a-f]{64}$' || stop "sha-ul candidatului lipsește"
su_ 30 -k -v > /dev/null 2>&1 || stop "sudo a refuzat parola"
X="$HOME/Developer/GoldenGate-XCRUN-R1"; if [ -x "$X/toolchain/clang" ]; then CC="$X/toolchain/clang"; export PATH="$X/bin:$PATH"; else CC="xcrun --sdk macosx clang"; fi
SDK=$(ls -d /Library/Developer/CommandLineTools/SDKs/MacOSX27*.sdk 2>/dev/null | tail -1)
echo "=== 1: mediul privat = /usr/lib/hao instalat, cu libhao.dylib = L9 ${LSHA:0:8}"
[ "$(shasum -a 256 "$HL/libhao.dylib" | cut -d' ' -f1)" = 1758a308c62bf8b0d0cae9be4a1139e7f1e98519d8fbf7480ef45d41df2c3910 ] && ok "instalat = libhao L6 1758a308 (S8–S10; martorul defectului)" || stop "libhao instalat nu e L6 1758a308"
[ "$(shasum -a 256 "$M/libhao-L9.dylib" | cut -d' ' -f1)" = "$LSHA" ] || stop "libhao L9 copiat diferă"
nm -u "$M/libhao-L9.dylib" | grep -q '_xpc_connection_set_target_user_session_uid$' && stop "candidatul importă xpc_connection_set_target_user_session_uid (r1)"
mkdir -p "$PV" && cp -Rp "$HL/." "$PV/" 2> cp.log || { cat cp.log; stop "copierea /usr/lib/hao în priv"; }
nou "$M/libhao-L9.dylib" "$PV/libhao.dylib" && [ "$(shasum -a 256 "$PV/libhao.dylib" | cut -d' ' -f1)" = "$LSHA" ] || stop "libhao L9 în priv"
dif=0; while IFS= read -r f; do r=${f#$HL/}; [ "$r" = libhao.dylib ] && continue; [ "$(shasum -a 256 "$f" | cut -c1-64)" = "$(shasum -a 256 "$PV/$r" 2>/dev/null | cut -c1-64)" ] || dif=$((dif+1)); done < <(find "$HL" -type f)
[ $dif = 0 ] && ok "priv = /usr/lib/hao instalat, cu libhao.dylib = L9 ${LSHA:0:8} (fără importul r1)" || stop "oglinda priv diferă în $dif fișiere"
chmod -R go-w "$PV"
echo "=== 2: hao-r privat (frontul CLI din arborele L9, legat de priv, ca în GG-L9-Construire)"
cat > cli.c <<'XC'
/* hao: command-line / kext launcher front end (see src/main.c). */
int hao_cli_main(int argc, char **argv, char **envp);
/* Marks the CLI launcher for libhao_identity (src/process_identity.c): only
 * in this main executable does it take the guest path from HAO_EXEC. An
 * embedded program's stub never does, so its environment cannot make it
 * load another program under the stub's code identity. */
__attribute__((used, section("__TEXT,__hao_cli"))) static const char hao_cli_marker = 1;
int main(int argc, char **argv, char **envp) { return hao_cli_main(argc, argv, envp); }

/* The format libhao_identity sends a guest's composed os_log text with (src/oslog.c). It must be in the
 * main executable's __cstring: logd resolves a format from the uuidtext of the image the record names. */
__attribute__((used, visibility("default"))) const char *const hao_oslog_format = "%{public}s";
XC
cat > hao.entitlements <<'XE'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>com.apple.security.cs.allow-jit</key><true/>
<key>com.apple.security.cs.disable-library-validation</key><true/>
</dict></plist>
XE
[ "$(shasum -a 256 cli.c | cut -c1-8)" = fff79fef ] && [ "$(shasum -a 256 hao.entitlements | cut -c1-8)" = 16566910 ] || stop "cli.c / hao.entitlements diferă de arborele L9"
$CC -arch x86_64 -mmacosx-version-min=27.0 -march=x86-64-v2 -O2 -Wall -Wextra -Wno-unused-parameter -Wno-missing-field-initializers -o "$H" cli.c -L"$PV" -lhao -lhao_identity -Wl,-rpath,"$PV" -Wl,-sectcreate,__RESTRICT,__restrict,/dev/null < /dev/null > cc-h.log 2>&1 \
  && codesign -s - -f --entitlements hao.entitlements "$H" > /dev/null 2>&1 || { head -5 cc-h.log; stop "hao-r nu se compilează"; }
rp=$(otool -l "$H" | awk '/cmd LC_RPATH/{getline;getline;print $2}' | tr '\n' ' '); lk=$(otool -L "$H" | tail -n +2 | awk '{print $1}' | grep -c -E '^@rpath/libhao(_identity)?\.dylib$')
[ "$rp" = "$PV " ] && [ "$lk" = 2 ] && ok "hao-r: o singură cale rpath = priv, leagă @rpath/libhao.dylib și @rpath/libhao_identity.dylib" || ko "hao-r: rpath [$rp], legături libhao $lk"
echo "=== 3: programele de test (afișează pid-ul la pornire, pentru lsof și jurnal)"
cat > xusa.c <<'XA'
/* Client C. Moduri: base (create, resume), act (activate), susp (suspend, resume, resume), priv (xpc_connection_set_privileged
 * după creare), tgt:<uid> (xpc_connection_set_target_uid pus de apelant). Funcțiile SPI se iau prin dlsym, ca la apelanții reali. */
#include <xpc/xpc.h>
#include <dispatch/dispatch.h>
#include <dlfcn.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
int main(int argc, char **argv) {
    const char *name = argc > 1 ? argv[1] : "com.apple.rapport";
    const char *mode = argc > 2 ? argv[2] : "base";
    printf("GG-XUS start pid=%d\n", getpid()); fflush(stdout); sleep(1);
    __block int ev = 0; int spi = 1;
    xpc_connection_t c = xpc_connection_create_mach_service(name, dispatch_get_global_queue(0, 0), 0);
    if (!strcmp(mode, "priv")) {
        void (*f)(xpc_connection_t) = (void (*)(xpc_connection_t))dlsym(RTLD_DEFAULT, "xpc_connection_set_privileged");
        if (f) f(c); else spi = 0;
    } else if (!strncmp(mode, "tgt:", 4)) {
        void (*f)(xpc_connection_t, uid_t) = (void (*)(xpc_connection_t, uid_t))dlsym(RTLD_DEFAULT, "xpc_connection_set_target_uid");
        if (f) f(c, (uid_t)atoi(mode + 4)); else spi = 0;
    }
    xpc_connection_set_event_handler(c, ^(xpc_object_t e) { if (!ev) ev = e == XPC_ERROR_CONNECTION_INVALID ? 1 : e == XPC_ERROR_CONNECTION_INTERRUPTED ? 2 : 3; });
    if (!strcmp(mode, "act")) xpc_connection_activate(c);
    else if (!strcmp(mode, "susp")) { xpc_connection_suspend(c); xpc_connection_resume(c); xpc_connection_resume(c); }
    else xpc_connection_resume(c);
    xpc_object_t m = xpc_dictionary_create(NULL, NULL, 0);
    xpc_dictionary_set_string(m, "gg", "xus");
    xpc_connection_send_message(c, m);
    sleep(2);
    printf("GG-XUS a pid=%d euid=%d name=%s mode=%s spi=%d ev=%s\n", getpid(), (int)geteuid(), name, mode, spi, ev == 1 ? "INVALID" : ev == 2 ? "INTERRUPTED" : ev == 3 ? "OTHER" : "NONE");
    fflush(stdout);
    xpc_connection_cancel(c);
    return 0;
}
XA
cat > xusb.m <<'XB'
/* Client NSXPCConnection (calea lui RPClient). Moduri: base; tgt:<uid> (-_setTargetUserIdentifier:, ca CBDaemonServer). */
#import <Foundation/Foundation.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
@protocol GGXusPing
- (void)ggPing;
@end
@interface NSXPCConnection (GGPriv)
- (void)_setTargetUserIdentifier:(uid_t)uid;
@end
int main(int argc, char **argv) {
    @autoreleasepool {
        NSString *name = argc > 1 ? @(argv[1]) : @"com.apple.rapport";
        const char *mode = argc > 2 ? argv[2] : "base";
        printf("GG-XUS start pid=%d\n", getpid()); fflush(stdout); sleep(1);
        __block int ev = 0;
        NSXPCConnection *c = [[NSXPCConnection alloc] initWithMachServiceName:name options:0];
        if (!strncmp(mode, "tgt:", 4)) [c _setTargetUserIdentifier:(uid_t)atoi(mode + 4)];
        c.remoteObjectInterface = [NSXPCInterface interfaceWithProtocol:@protocol(GGXusPing)];
        c.invalidationHandler = ^{ if (!ev) ev = 1; };
        c.interruptionHandler = ^{ if (!ev) ev = 2; };
        [c resume];
        [[c remoteObjectProxyWithErrorHandler:^(NSError *e) { if (!ev) ev = 3; }] ggPing];
        sleep(2);
        printf("GG-XUS b pid=%d euid=%d name=%s mode=%s spi=1 ev=%s\n", getpid(), (int)geteuid(), name.UTF8String, mode, ev == 1 ? "INVALID" : ev == 2 ? "INTERRUPTED" : ev == 3 ? "ERROR" : "NONE");
        fflush(stdout);
        [c invalidate];
    }
    return 0;
}
XB
cat > xusk.c <<'XK'
#include <servers/bootstrap.h>
#include <mach/mach.h>
#include <stdio.h>
#include <unistd.h>
int main(int argc, char **argv) {
    for (int i = 1; i < argc; i++) {
        mach_port_t p = MACH_PORT_NULL;
        kern_return_t kr = bootstrap_look_up(bootstrap_port, argv[i], &p);
        printf("GG-XUSK euid=%d %s: kr=%d (%s)\n", (int)geteuid(), argv[i], kr, kr == KERN_SUCCESS ? "gasit" : bootstrap_strerror(kr));
        if (kr == KERN_SUCCESS && MACH_PORT_VALID(p)) mach_port_deallocate(mach_task_self(), p);
    }
    return 0;
}
XK
xc=0
for a in arm64 x86_64; do x=${a/x86_64/x86}; x=${x/arm64/arm}
  $CC -arch $a -isysroot "$SDK" -mmacosx-version-min=11.0 xusa.c -o "$M/xusa-$x" < /dev/null >> xus-cc.log 2>&1 || xc=1
  $CC -arch $a -isysroot "$SDK" -mmacosx-version-min=11.0 -fobjc-arc xusb.m -framework Foundation -o "$M/xusb-$x" < /dev/null >> xus-cc.log 2>&1 || xc=1; done
$CC -arch x86_64 -isysroot "$SDK" -mmacosx-version-min=27.0 xusa.c -L"$PV" -lhao -Wl,-rpath,"$PV" -o "$M/xusa-n9" < /dev/null >> xus-cc.log 2>&1 || xc=1
$CC -arch x86_64 -isysroot "$SDK" -mmacosx-version-min=11.0 xusk.c -o "$M/xusk-x86" < /dev/null >> xus-cc.log 2>&1 || xc=1
codesign -s - -f "$M/xusa-arm" "$M/xusa-x86" "$M/xusa-n9" "$M/xusb-arm" "$M/xusb-x86" "$M/xusk-x86" > /dev/null 2>&1 || xc=1
[ $xc = 0 ] && ok "programele de test compilate (C și NSXPC: arm64 oaspete, x86_64 nativ; C x86_64 cu L9 în proces; sonda launchd)" || stop "programele de test nu s-au compilat: $(grep -m2 error xus-cc.log | cut -c1-160 | tr '\n' ' ')"
n9l=$(otool -L "$M/xusa-n9" | tail -n +2 | awk '{print $1}' | grep -c '^@rpath/libhao\.dylib$'); n9r=$(otool -l "$M/xusa-n9" | awk '/cmd LC_RPATH/{getline;getline;print $2}' | tr '\n' ' ')
[ "$n9l" = 1 ] && [ "$n9r" = "$PV " ] && ok "xusa-n9 leagă @rpath/libhao.dylib cu rpath = priv (L9 în proces de la lansare, deci interpunerea se aplică)" || stop "xusa-n9: legături libhao $n9l, rpath [$n9r]"
cat > "$M/xus-sys.sh" <<'XS'
#!/bin/bash
# Jobul launchd temporar din domeniul sistem (root, ca bluetoothd). Rulează doar programele de test din dosarul lui.
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
M="${0%/*}"; H="$M/hao-r"; cd "$M" || exit 1
t(){ perl -e 'my $s=shift; my $p=fork; if(!$p){setpgrp(0,0); exec @ARGV or exit 127} $SIG{ALRM}=sub{kill "KILL",-$p; exit 124}; alarm $s; waitpid $p,0; my $r=$?; exit(($r & 127) ? 128+($r & 127) : $r>>8)' "$@"; }
echo "SYS uid=$(id -u) ppid=$PPID consola=$(stat -f %u /dev/console)" > xs-ctx.out
"$M/xusk-x86" com.apple.rapport com.apple.trustd > xs-k.out 2>&1
run(){ local tag=$1; shift; ( t 40 /usr/bin/env HAO_NO_AOT=1 "$@" < /dev/null > "xs-$tag.out" 2>&1; echo $? > "xs-$tag.rc" ) &
  local w=0 p=""; while [ $w -lt 100 ]; do p=$(grep -m1 -o 'start pid=[0-9]*' "xs-$tag.out" 2>/dev/null | cut -d= -f2); [ -n "$p" ] && break; sleep 0.2; w=$((w+1)); done
  [ -n "$p" ] && lsof -p "$p" -Fn 2>/dev/null | grep -E '^n.*/libhao\.dylib$' | head -1 | cut -c2- > "xs-$tag.lib"
  wait; }
CU=$(stat -f %u /dev/console); R=com.apple.rapport
run nat-b "$M/xusb-x86"
run nat-a "$M/xusa-x86" $R base
run nat-t "$M/xusa-x86" $R "tgt:$CU"
run nat-p "$M/xusa-x86" $R priv
run nat-s "$M/xusa-x86" $R susp
run n9-a "$M/xusa-n9" $R base
run n9-v "$M/xusa-n9" $R act
run n9-s "$M/xusa-n9" $R susp
run n9-p "$M/xusa-n9" $R priv
run n9-t "$M/xusa-n9" $R "tgt:$CU"
run n9-k "$M/xusa-n9" com.apple.trustd base
run l6-b /usr/libexec/hao -- "$M/xusb-arm"
run l9-b "$H" -- "$M/xusb-arm"
run l9-u "$H" -- "$M/xusb-arm" $R "tgt:$CU"
run l9-a "$H" -- "$M/xusa-arm"
run l9-k "$H" -- "$M/xusa-arm" com.apple.trustd base
date "+%F %T" > xs-done
XS
chmod 755 "$M/xus-sys.sh"
echo "=== 4: ca utilizator: L9 se încarcă din priv și nu redirecționează nimic"
uu(){ local tag=$1; shift; local T0 w=0 p="" l=""; T0=$(date "+%Y-%m-%d %H:%M:%S")
  ( env HAO_NO_AOT=1 "$@" < /dev/null > "xu-$tag.out" 2>&1; echo $? > "xu-$tag.rc" ) &
  while [ $w -lt 100 ]; do p=$(grep -m1 -o 'start pid=[0-9]*' "xu-$tag.out" 2>/dev/null | cut -d= -f2); [ -n "$p" ] && break; sleep 0.2; w=$((w+1)); done
  [ -n "$p" ] && l=$(lsof -p "$p" -Fn 2>/dev/null | grep -E '^n.*/libhao\.dylib$' | head -1 | cut -c2-); wait; sleep 2
  local us=0; [ -n "$p" ] && us=$(log show --start "$T0" --style compact --predicate "processID == $p" 2>/dev/null | grep -a -c 'GG-HAO-XPC-USERSESSION')
  local rc ev; rc=$(cat "xu-$tag.rc" 2>/dev/null); ev=$(grep -m1 -o ' ev=[A-Z]*' "xu-$tag.out" 2>/dev/null | cut -d= -f2)
  echo "${p:-?} ${l:--} $us ${rc:-?} ${ev:-?}"; }
read -r up ul uus urc uev <<< "$(uu l9 "$H" -- "$M/xusa-arm")"
[ "$ul" = "$PV/libhao.dylib" ] && ok "hao-r încarcă L9 din priv ($ul, pid $up)" || ko "hao-r a încărcat [$ul] (trebuie $PV/libhao.dylib)"
[ "$up" != "?" ] && [ "$uus" = 0 ] && [ "$urc" = 0 ] && ok "ca utilizator L9 oaspete nu redirecționează nimic (ev $uev, rc 0)" || ko "ca utilizator, L9 oaspete: pid [$up], redirecționări $uus, rc $urc"
read -r np nl nus nrc nev <<< "$(uu n9 "$M/xusa-n9")"
[ "$nl" = "$PV/libhao.dylib" ] && [ "$nus" = 0 ] && [ "$nrc" = 0 ] && ok "ca utilizator L9 în proces nu redirecționează nimic (ev $nev, rc 0, libhao din priv)" || ko "ca utilizator, L9 în proces: pid [$np], libhao [$nl], redirecționări $nus, rc $nrc"
echo "=== 5: job launchd temporar în domeniul sistem (root, ca bluetoothd)"
printf '%s\n' '<?xml version="1.0" encoding="UTF-8"?>' '<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">' \
  '<plist version="1.0"><dict>' "<key>Label</key><string>$LBL</string>" \
  "<key>ProgramArguments</key><array><string>/bin/bash</string><string>$M/xus-sys.sh</string></array>" \
  '<key>RunAtLoad</key><true/>' "<key>StandardOutPath</key><string>$M/xus-sys.log</string>" "<key>StandardErrorPath</key><string>$M/xus-sys.log</string>" \
  '</dict></plist>' > "$M/l9x.plist"
plutil -lint "$M/l9x.plist" > /dev/null 2>&1 || stop "plist-ul jobului nu e valid"
su_ 30 /bin/launchctl bootout system/$LBL > /dev/null 2>&1
su_ 30 /bin/mkdir -p "$TD" && su_ 30 /usr/sbin/chown root:wheel "$TD" && su_ 30 /bin/chmod 755 "$TD" && su_ 30 /usr/bin/install -o root -g wheel -m 644 "$M/l9x.plist" "$TD/$LBL.plist" || stop "plist-ul jobului în $TD"
T1=$(date "+%Y-%m-%d %H:%M:%S")
su_ 30 /bin/launchctl bootstrap system "$TD/$LBL.plist" > bs.log 2>&1 && JOB=1 || { cat bs.log; stop "launchctl bootstrap system"; }
ok "jobul $LBL pornit în domeniul sistem ($T1)"
w=0; while [ ! -f "$M/xs-done" ] && [ $w -lt 200 ]; do sleep 2; w=$((w+1)); done
[ -f "$M/xs-done" ] || inf "jobul nu a terminat în 400 s; ieșire: $(tail -3 "$M/xus-sys.log" 2>/dev/null | tr '\n' ' ' | cut -c1-200)"
su_ 30 /bin/launchctl bootout system/$LBL > /dev/null 2>&1; JOB=0
su_ 30 /usr/sbin/chown -R "$ME" "$M" > /dev/null 2>&1; sleep 2
inf "context: $(cat xs-ctx.out 2>/dev/null)"
while IFS= read -r l; do [ -n "$l" ] && inf "launchd în job: ${l#GG-XUSK }"; done < xs-k.out
kr=$(grep -m1 -o 'com.apple.rapport: kr=[0-9]*' xs-k.out | cut -d= -f2); kt=$(grep -m1 -o 'com.apple.trustd: kr=[0-9]*' xs-k.out | cut -d= -f2)
grep -q 'SYS uid=0 ' xs-ctx.out && [ "$kr" = 1102 ] && [ "$kt" = 0 ] && ok "contextul = al lui bluetoothd: root, com.apple.rapport necunoscut (1102 BOOTSTRAP_UNKNOWN_SERVICE), com.apple.trustd găsit" || ko "contextul jobului nu e cel așteptat: $(cat xs-ctx.out 2>/dev/null), rapport kr=$kr, trustd kr=$kt"
# an TAG -> pid redirecționări servicii rc euid eveniment libhao
an(){ local tag=$1 pid us=0 nm="" lib eu ev rc
  pid=$(grep -m1 -o 'start pid=[0-9]*' "xs-$tag.out" 2>/dev/null | cut -d= -f2)
  if [ -n "$pid" ]; then log show --start "$T1" --style compact --predicate "processID == $pid" 2>/dev/null > "xs-$tag.log"
    us=$(grep -a -c 'GG-HAO-XPC-USERSESSION' "xs-$tag.log")
    nm=$(grep -a -o 'GG-HAO-XPC-USERSESSION: [^ ]*' "xs-$tag.log" | cut -d' ' -f2 | sort -u | tr '\n' ',' | sed 's/,$//'); fi
  lib=$(cat "xs-$tag.lib" 2>/dev/null); rc=$(cat "xs-$tag.rc" 2>/dev/null)
  eu=$(grep -m1 -o 'euid=[0-9]*' "xs-$tag.out" 2>/dev/null | cut -d= -f2); ev=$(grep -m1 -o ' ev=[A-Z]*' "xs-$tag.out" 2>/dev/null | cut -d= -f2)
  echo "${pid:-?} $us ${nm:--} ${rc:-?} ${eu:-?} ${ev:-?} ${lib:--}"; }
sig(){ case $1 in 0) echo "rc 0";; 124) echo "TIMEOUT";; 13[0-9]|14[0-9]) echo "semnal $(( $1-128 ))";; *) echo "rc $1";; esac; }
show(){ inf "$1: pid $2, $(sig $5), euid $6, eveniment $7, redirecționări $3 ($4), libhao $8"; }
reached(){ [ "$1" = INTERRUPTED ] || [ "$1" = NONE ]; }
hasr(){ printf '%s' ",$1," | grep -q ',com.apple.rapport,'; }
read -r pB uB sB rB eB vB lB <<< "$(an nat-b)"; show "nativ NSXPC, fără țintă (martorul)" $pB $uB $sB $rB $eB $vB $lB
read -r pA uA sA rA eA vA lA <<< "$(an nat-a)"; show "nativ C, fără țintă (martorul)" $pA $uA $sA $rA $eA $vA $lA
read -r pT uT sT rT eT vT lT <<< "$(an nat-t)"; show "nativ C, ținta pusă corect (xpc_connection_set_target_uid)" $pT $uT $sT $rT $eT $vT $lT
read -r pP uP sP rP eP vP lP <<< "$(an nat-p)"; show "nativ C, privileged după creare" $pP $uP $sP $rP $eP $vP $lP
read -r pS uS sS rS eS vS lS <<< "$(an nat-s)"; show "nativ C, suspend + resume înainte de activare" $pS $uS $sS $rS $eS $vS $lS
read -r p1 u1 s1 r1 e1 v1 l1 <<< "$(an n9-a)"; show "L9 în proces, C resume" $p1 $u1 $s1 $r1 $e1 $v1 $l1
read -r p2 u2 s2 r2 e2 v2 l2 <<< "$(an n9-v)"; show "L9 în proces, C activate" $p2 $u2 $s2 $r2 $e2 $v2 $l2
read -r p3 u3 s3 r3 e3 v3 l3 <<< "$(an n9-s)"; show "L9 în proces, C suspend + resume + resume" $p3 $u3 $s3 $r3 $e3 $v3 $l3
read -r p4 u4 s4 r4 e4 v4 l4 <<< "$(an n9-p)"; show "L9 în proces, C privileged după creare" $p4 $u4 $s4 $r4 $e4 $v4 $l4
read -r p5 u5 s5 r5 e5 v5 l5 <<< "$(an n9-t)"; show "L9 în proces, C ținta pusă de apelant" $p5 $u5 $s5 $r5 $e5 $v5 $l5
read -r p6 u6 s6 r6 e6 v6 l6 <<< "$(an n9-k)"; show "L9 în proces, C → com.apple.trustd" $p6 $u6 $s6 $r6 $e6 $v6 $l6
read -r p7 u7 s7 r7 e7 v7 l7 <<< "$(an l6-b)"; show "HAO instalat (L6), NSXPC (martor sub HAO)" $p7 $u7 $s7 $r7 $e7 $v7 $l7
read -r p8 u8 s8 r8 e8 v8 l8 <<< "$(an l9-b)"; show "L9 oaspete, NSXPC (calea lui RPClient)" $p8 $u8 $s8 $r8 $e8 $v8 $l8
read -r p9 u9 s9 r9 e9 v9 l9 <<< "$(an l9-u)"; show "L9 oaspete, NSXPC cu -_setTargetUserIdentifier: (ca CBDaemonServer)" $p9 $u9 $s9 $r9 $e9 $v9 $l9
read -r pa ua sa ra ea va la <<< "$(an l9-a)"; show "L9 oaspete, C resume" $pa $ua $sa $ra $ea $va $la
read -r pk uk sk rk ek vk lk <<< "$(an l9-k)"; show "L9 oaspete, C → com.apple.trustd" $pk $uk $sk $rk $ek $vk $lk
echo "--- martori și controale native (fără HAO)"
[ "$rB" = 0 ] && [ "$eB" = 0 ] && [ "$vB" = INVALID ] && [ "$rA" = 0 ] && [ "$vA" = INVALID ] && ok "martorii nativi ca root reproduc defectul: NSXPC și C fără țintă → INVALID" || ko "martorii nativi nu reproduc defectul: NSXPC $(sig $rB) $vB, C $(sig $rA) $vA"
[ "$rT" = 0 ] && reached "$vT" && ok "controlul nativ: cu xpc_connection_set_target_uid, com.apple.rapport se găsește ($vT) = comportamentul corect" || ko "controlul nativ cu ținta: $(sig $rT), $vT"
[ "$rP" = 0 ] && ok "controlul nativ privileged după creare: rc 0, eveniment $vP (referința pentru L9)" || ko "controlul nativ privileged: $(sig $rP), $vP"
SUSP=0; [ "$rS" = 0 ] && SUSP=1
[ $SUSP = 1 ] && inf "controlul nativ suspend înainte de activare: rc 0, eveniment $vS (cazul se testează și pe L9)" || inf "controlul nativ suspend înainte de activare: $(sig $rS) (libxpc nu permite; cazul L9 se raportează doar informativ)"
echo "--- L9 în proces (x86_64, interpunerea aplicată apelurilor directe și celor prin dlsym)"
[ "$l1" = "$PV/libhao.dylib" ] && [ "$l4" = "$PV/libhao.dylib" ] && ok "testele L9 în proces rulează cu L9 din priv (lsof)" || ko "testele în proces nu au încărcat L9 din priv: [$l1] [$l4]"
[ "$r1" = 0 ] && reached "$v1" && [ "$u1" -ge 1 ] && hasr "$s1" && ok "L9 în proces, resume: com.apple.rapport găsit în sesiunea utilizatorului ($v1), redirecționat: $s1" || ko "L9 în proces, resume: $(sig $r1), $v1, redirecționări $u1 ($s1)"
[ "$r2" = 0 ] && reached "$v2" && [ "$u2" -ge 1 ] && hasr "$s2" && ok "L9 în proces, activate: găsit ($v2), redirecționat: $s2" || ko "L9 în proces, activate: $(sig $r2), $v2, redirecționări $u2 ($s2)"
if [ $SUSP = 1 ]; then [ "$r3" = 0 ] && reached "$v3" && [ "$u3" -ge 1 ] && hasr "$s3" && ok "L9 în proces, suspend + resume înainte de activare: ținta pusă abia la activare, găsit ($v3)" || ko "L9 în proces, suspend: $(sig $r3), $v3, redirecționări $u3 ($s3)"
else inf "L9 în proces, suspend: $(sig $r3), $v3, redirecționări $u3"; fi
[ "$r4" = 0 ] && [ "$u4" = 0 ] && [ "$v4" = "$vP" ] && ok "L9 în proces, privileged după creare: nu se oprește, nu redirecționează, eveniment $v4 = nativ" || ko "L9 în proces, privileged după creare: $(sig $r4), redirecționări $u4, eveniment $v4 (nativ $vP)"
[ "$r5" = 0 ] && [ "$u5" = 0 ] && reached "$v5" && ok "L9 în proces, ținta pusă de apelant: rămâne a apelantului (0 redirecționări), găsit ($v5), nu se oprește" || ko "L9 în proces, ținta pusă de apelant: $(sig $r5), redirecționări $u5, $v5"
[ "$r6" = 0 ] && [ "$u6" = 0 ] && reached "$v6" && ok "L9 în proces nu atinge com.apple.trustd (serviciu de sistem): 0 redirecționări, $v6" || ko "L9 în proces → trustd: $(sig $r6), redirecționări $u6, $v6"
echo "--- HAO (oaspete arm64 sub hao-r)"
[ "$r7" = 0 ] && [ "$v7" = INVALID ] && ok "HAO instalat (L6) = martorul defectului sub HAO: INVALID" || ko "HAO instalat (L6): $(sig $r7), $v7"
[ "$l8" = "$PV/libhao.dylib" ] && [ "$la" = "$PV/libhao.dylib" ] && ok "testele L9 oaspete rulează cu L9 din priv (lsof)" || ko "testele oaspete nu au încărcat L9 din priv: [$l8] [$la]"
[ "$r8" = 0 ] && reached "$v8" && [ "$u8" -ge 1 ] && hasr "$s8" && ok "L9 oaspete, NSXPC (calea lui RPClient): com.apple.rapport găsit ($v8), redirecționat: $s8" || ko "L9 oaspete, NSXPC: $(sig $r8), $v8, redirecționări $u8 ($s8); $(head -3 xs-l9-b.out | tr '\n' ' ' | cut -c1-160)"
[ "$r9" = 0 ] && [ "$u9" = 0 ] && reached "$v9" && ok "L9 oaspete, NSXPC cu ținta pusă de apelant: rămâne a apelantului, găsit ($v9), nu se oprește" || ko "L9 oaspete, NSXPC cu ținta apelantului: $(sig $r9), redirecționări $u9, $v9"
[ "$ra" = 0 ] && reached "$va" && [ "$ua" -ge 1 ] && hasr "$sa" && ok "L9 oaspete, C (importul oaspetelui prin punte): găsit ($va), redirecționat: $sa" || ko "L9 oaspete, C: $(sig $ra), $va, redirecționări $ua ($sa); $(head -3 xs-l9-a.out | tr '\n' ' ' | cut -c1-160)"
[ "$rk" = 0 ] && [ "$uk" = 0 ] && ok "L9 oaspete nu atinge com.apple.trustd: 0 redirecționări ($vk)" || ko "L9 oaspete → trustd: $(sig $rk), redirecționări $uk"
nr=0; for x in $r1 $r2 $r4 $r5 $r6 $r8 $r9 $ra $rk; do [ "$x" = 0 ] || nr=$((nr+1)); done; [ $SUSP = 1 ] && { [ "$r3" = 0 ] || nr=$((nr+1)); }
[ $nr = 0 ] && ok "niciun program cu L9 oprit de libxpc (toate rc 0; r1 dădea semnal 4)" || ko "$nr programe cu L9 nu au ieșit cu rc 0"
mkdir -p "$M/res" && cp xs-* xu-* xus-sys.log cc-h.log xus-cc.log "$M/res/" 2>/dev/null
[ $SUSP = 1 ] || NEED=$((NEED-1))
fin
REMOTE
[ $? = 0 ] || { PW=""; echo "STOP: scrierea scriptului pe MacBook"; exit 1; }
XO=$(printf '%s\n' "$PW" | perl -e 'alarm 1500; exec @ARGV' "${SSH[@]}" "bash \"\$HOME/Developer/GG-L9X/run.sh\" $LSHA" 2>&1); PW=""
printf '%s\n' "$XO"
R=$(printf '%s\n' "$XO" | grep -m1 -o 'GG_L9_XUS_ROOT=[A-Z]*' | cut -d= -f2)
mkdir -p "$RD" && "${SCP[@]}" -r "$TARGET:Developer/GG-L9X/res/" "$RD/" 2>/dev/null && echo "ieșirile brute: rapoarte/L9-XUS-Root-$S/" || echo "INFO ieșirile brute nu au venit pe iMac"
{ echo "GG_L9_XUS_ROOT=${R:-FAIL}"; echo "GG_L9_XUS_ROOT_LIBHAO_SHA256=$LSHA"; echo "GG_L9_XUS_ROOT_RAPORT=rapoarte/L9-XUS-Root-$S.txt"; } > "$D/build/L9-xus-root.txt"
"${SSH[@]}" 'rm -rf "${HOME:?}/Developer/GG-L9X"; [ -e "$HOME/Developer/GG-L9X" ] && echo "ATENȚIE: a rămas GG-L9X" || echo "ZERO LEFTOVERS pe MacBook"'
ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1
echo "GG_L9_XUS_ROOT_END $(date '+%F %T')"
} 2>&1 | tee "$OUT"
R=$(grep -m1 -o 'GG_L9_XUS_ROOT=[A-Z]*' "$OUT" | cut -d= -f2)
echo; echo "Raport: $OUT"; echo "GG_L9_XUS_ROOT=${R:-FAIL}"

#!/bin/bash
# GG-ORIENT-R2 — calificarea PRIVATĂ a reparației pentru orientarea inversată (GG-ISS-004 / GG-ISSUE-24) pe baza R3 (HAO e0422273), pentru R4.
# Cauza (RTL-R1/R2, 07.12): SkyLight _SLSGetSystemUIHasRTLDirectionLegacy („interfața e dreapta→stânga?”) întoarce un octet; codul x86
#   scrie doar octetul de jos, iar codul arm64 (AppKit, HIToolbox, MenuBarAgent) primește restul registrului murdar => citește „RTL” la întâmplare.
# Reparația = aceeași metodă ca Dock-ul din R3: unitatea SkyLight 21acabfa din definiții (azi 8 înregistrări, sha 29112cb6) primește înregistrări TYPED.
#   min = 8 + _SLSGetSystemUIHasRTLDirectionLegacy (C)                                   9 înregistrări, sha fb4c956eda92a045
#   fam = 8 + toate cele 42 de funcții SkyLight cu rezultat îngust dovedit (result-only-v1)  50 înregistrări, sha d6a9d814686cdf45 (RECOMANDAT)
#   Fără thunks.thunks, fără fișiere în /usr/lib/hao/if, fără libhao nou: se schimbă doar rândul ifunit 21acabfa din 26B131-N.haodefs (Data).
# Întrebări: (1) pe R3, fără reparație, răspunsul e murdar? (2) min și fam îl curăță? (3) Dock-ul (_CPSEqualProcess) rămâne reparat cu min și fam?
#            (4) revizia 26B131-(N+1) cu min și cu fam e acceptată de HAO instalat (R3) și de R3 privat, doar rândul 21acabfa schimbat?
# Metoda = GG-R3-Dock (program arm64 încorporat privat, stub R3 din ~/Developer/GG-R3/arbore, HAO_IF_DIR fără / min / fam).
# DOAR CITIRE pe sistem: nu atinge bara, Dock-ul, /usr/lib/hao, definițiile instalate; scrie doar în ~/Developer/GG-ORIENT-R2 (șters la final).
#   pas 0 (≤30 s) stare · pas 1 (≤10 min) stub R3 · pas 2 (≤2 min) programele · pas 3 (≤3 min) rulări fără/min/fam · pas 4 (≤2 min) definițiile
# Progres live cu ora pe linii, test de viață în 30 s, puls la ~30 s fără linii noi (doar afișează).
set -u
export LC_ALL=C
caffeinate -dimsu -w $$ >/dev/null 2>&1 &
D="$HOME/Desktop/Golden/GG-ORIENT-R2"; TARGET="${1:-<user>@<lan-ip>}"; mkdir -p "$D/rapoarte"
STAMP=$(date +%Y%m%d-%H%M%S); OUT="$D/rapoarte/Orient-R2-$STAMP.txt"; EV="$D/rapoarte/Dovezi-Orient-R2-$STAMP.tgz"
CP="/tmp/gg-orient2-%C"
SSH=(ssh -o ConnectTimeout=30 -o ServerAliveInterval=30 -o ServerAliveCountMax=40 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=60m "$TARGET")
read -r -d '' REMOTE <<'EOF'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
export LC_ALL=C
M="$HOME/Developer/GG-R3"; A="$M/arbore/hao-runtime-e0422273"; B="$A/build"; W="$HOME/Developer/GG-ORIENT-R2"
FULL=d8a7b8c54ca0d35627e6990a6deba06284038cedf99ca8743081754fdfbf2a09
UNIT=21acabfab6cc3ec9a3cf6d4d6b637f5a; UBASE=29112cb6cd9c4868ccdde63c952aa9273832e1a7852e974fc105e7b9075f6d62
SMIN=fb4c956eda92a045ffa9df15d9a1ae25a471b971270039338d4206b8eda64963; SFAM=d6a9d814686cdf456564c0803e4076bf87a513ece061e0c1c1170a4747fcc953
DD="/Library/Application Support/hao/definitions"; SD=/usr/lib/hao/definitions
echo "VIATA_ORIENT2 $(date '+%F %T') pid $$"
cd "$W" || { echo "STOP: nu pot intra în $W"; echo GG_ORIENT2_REMOTE_END; exit 1; }
caffeinate -dimsu -w $$ & CAF=$!
exec > >(while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done) 2>&1
t(){ perl -e 'my $s=shift; my $p=fork; if(!$p){setpgrp(0,0); exec @ARGV or exit 127} $SIG{ALRM}=sub{kill "KILL",-$p; exit 124}; alarm $s; waitpid $p,0; my $r=$?; exit(($r & 127) ? 128+($r & 127) : $r>>8)' "$@"; }
sha(){ shasum -a 256 "$1" 2>/dev/null | cut -d' ' -f1; }
PASS=0; FAIL=0; INFO=0
ok(){ PASS=$((PASS+1)); echo "PASS  $*"; }; ko(){ FAIL=$((FAIL+1)); echo "FAIL  $*"; }; inf(){ INFO=$((INFO+1)); echo "INFO  $*"; }
mkdir -p dovezi cand/min cand/fam
STUB_HAD=1; STO_HAD=1; FRONT_HAD=1; NEC=""; RMIN=""; RFAM=""; DOCK=""; DEFS=""
fin(){ kill $CAF 2>/dev/null
  [ $STUB_HAD = 0 ] && rm -f "$B/hao-stub"; [ $STO_HAD = 0 ] && rm -f "$B/front/stub.o"; [ $FRONT_HAD = 0 ] && rmdir "$B/front" 2>/dev/null
  [ "$(sha "$B/libhao.dylib")" = $FULL ] && echo "arbore/build: libhao full neatins; artefactele stub-ului scoase" || echo "ATENȚIE: arbore/build/libhao.dylib nu mai e full"
  echo; echo "REZULTAT ORIENT-R2: PASS=$PASS FAIL=$FAIL INFO=$INFO"
  echo "VERDICT ORIENT-R2: necesară=${NEC:-?} min=${RMIN:-?} fam=${RFAM:-?} dock=${DOCK:-?} definiții=${DEFS:-?}"
  t 60 tar czf /tmp/gg-orient2-dovezi.tgz -C "$W" dovezi cand 2>/dev/null && echo "dovezi: $(du -k /tmp/gg-orient2-dovezi.tgz | cut -f1) KB"
  cd "$HOME"; rm -rf "$W"; echo GG_ORIENT2_REMOTE_END; exit 0; }
stop(){ ko "STOP: $1"; fin; }

X="$HOME/Developer/GoldenGate-XCRUN-R1"; MKPATH="$PATH"; if [ -x "$X/toolchain/clang" ]; then CC="$X/toolchain/clang"; MKPATH="$X/bin:$PATH"; else CC="xcrun --sdk macosx clang"; fi
PY=""; for p in /opt/local/bin/python3.14 /opt/local/bin/python3; do [ -x "$p" ] && { PY=$p; break; }; done
CACHE=/System/Volumes/Preboot/Cryptexes/OS/System/Library/dyld

echo "=== pas 0: stare (≤30 s)"
echo "snapshot: $(t 20 diskutil info / 2>/dev/null | awk -F': *' '/Snapshot UUID/{print $2; exit}'); libhao instalat $(sha /usr/lib/hao/libhao.dylib | cut -c1-16); if/: $(ls /usr/lib/hao/if 2>/dev/null | wc -l | tr -d ' ') fișiere"
[ "$(sha "$M/priv/full/libhao.dylib")" = $FULL ] && ok "priv/full/libhao.dylib = R3 full d8a7b8c5" || stop "priv/full/libhao.dylib nu e d8a7b8c5"
[ "$(sha /usr/lib/hao/libhao.dylib)" = $FULL ] && ok "libhao instalat = R3 full (baza R4)" || inf "libhao instalat diferă de R3 full ($(sha /usr/lib/hao/libhao.dylib | cut -c1-16))"
[ "$(sha "$B/libhao.dylib")" = $FULL ] && ok "arbore/build/libhao.dylib = R3 full" || stop "arbore/build/libhao.dylib nu e full"
[ -f "$B/libhao_identity.dylib" ] || stop "lipsește arbore/build/libhao_identity.dylib"
[ -x "$M/priv/full/hao-r" ] || stop "lipsește priv/full/hao-r"
[ -n "$PY" ] && echo "python pentru hao-embed: $PY" || stop "lipsește python3 MacPorts (pentru hao-embed)"
[ -e "$B/hao-stub" ] || STUB_HAD=0; [ -e "$B/front/stub.o" ] || STO_HAD=0; [ -d "$B/front" ] || FRONT_HAD=0

echo; echo "=== pas 1: stub-ul R3 (≤10 min; doar src/front/stub.c)"
cd "$A" || stop "nu pot intra în arbore"
t 120 env PATH="$MKPATH" make -n CC="$CC" B=build HAO_LIBDIR="$M/priv/full" build/front/stub.o build/hao-stub > "$W/dovezi/make-plan.txt" 2>&1
grep -E '\.(c|S|m)( |$)' "$W/dovezi/make-plan.txt" | grep -v 'src/front/stub\.c' > "$W/dovezi/make-altele.txt"
if [ -s "$W/dovezi/make-altele.txt" ] || grep -q -- '-dynamiclib' "$W/dovezi/make-plan.txt"; then head -3 "$W/dovezi/make-altele.txt" | cut -c1-200; stop "make ar recompila și altceva decât stub.c"; fi
ok "planul make: doar stub.c"
s=$(date +%s); t 600 env PATH="$MKPATH" make CC="$CC" B=build HAO_LIBDIR="$M/priv/full" build/front/stub.o build/hao-stub > "$W/dovezi/make-stub.log" 2>&1; r=$?
echo "  make stub: rc=$r în $(( $(date +%s)-s )) s"
[ $r = 0 ] && [ -x "$B/hao-stub" ] && ok "stub R3 construit (hao-stub $(sha "$B/hao-stub" | cut -c1-12))" || { tail -5 "$W/dovezi/make-stub.log" | cut -c1-200; stop "stub-ul nu s-a construit"; }
[ "$(sha "$B/libhao.dylib")" = $FULL ] && ok "libhao din build neschimbat după make" || stop "make a schimbat libhao din build"
cd "$W" || stop "nu pot intra în $W"

echo; echo "=== pas 2: programele de probă (≤2 min)"
cat > rtl.c <<'C'
#include <stdio.h>
#include <stdint.h>
#include <dlfcn.h>
extern uint32_t SLSGetSystemUIHasRTLDirectionLegacy(void);          /* tip lărgit intenționat: vedem tot registrul */
extern uint32_t SLSGetAppearanceThemeSwitchesAutomatically(void);
int main(void) {
#if defined(__x86_64__)
    const char *arch = "x86_64";
#else
    const char *arch = "arm64";
#endif
    dlopen("/System/Library/PrivateFrameworks/SkyLight.framework/SkyLight", RTLD_NOW);
    uint32_t (*f1)(void) = (uint32_t (*)(void))dlsym(RTLD_DEFAULT, "SLSGetSystemUIHasRTLDirectionLegacy");
    uint32_t (*f2)(void) = (uint32_t (*)(void))dlsym(RTLD_DEFAULT, "SLSGetAppearanceThemeSwitchesAutomatically");
    int m1 = 0, m1d = 0, m2 = 0, rtl = 0; uint32_t ex = 0, lo = 0;
    for (int i = 0; i < 300; i++) {
        uint32_t a = SLSGetSystemUIHasRTLDirectionLegacy(), b = f1 ? f1() : 0, c = SLSGetAppearanceThemeSwitchesAutomatically();
        if (a > 0xff) { m1++; if (!ex) ex = a; } if (b > 0xff) m1d++; if (c > 0xff) m2++; if (a) rtl++; lo |= 1u << (a & 0xff ? 1 : 0);
        if (f2) (void)f2();
    }
    printf("RTL %s import_murdar=%d/300 dlsym_murdar=%d/300 citit_RTL=%d/300 exemplu=0x%08x | tema_murdar=%d/300\n", arch, m1, m1d, rtl, ex, m2);
    return 0;
}
C
cat > cps.c <<'C'
#include <stdio.h>
#include <stdint.h>
#include <stdlib.h>
#include <dlfcn.h>
typedef struct { uint32_t hi, lo; } PSN;
extern uint32_t _CPSEqualProcess(const PSN *, const PSN *);
int main(int argc, char **argv) {
#if defined(__x86_64__)
    const char *arch = "x86_64";
#else
    const char *arch = "arm64";
#endif
    void *f = dlsym(RTLD_DEFAULT, "_CPSEqualProcess");
    int n = argc - 1 > 8 ? 8 : argc - 1; PSN p[8];
    for (int i = 0; i < n; i++) { p[i].hi = 0; p[i].lo = (uint32_t)strtoul(argv[i + 1], 0, 0); }
    for (int i = 0; i < n; i++) for (int j = 0; j < n; j++) {
        uint32_t r = _CPSEqualProcess(&p[i], &p[j]);
        uint32_t r2 = f ? ((uint32_t (*)(const PSN *, const PSN *))f)(&p[i], &p[j]) : 0;
        printf("PERECHE %s 0x%x 0x%x egale=%d import_w0=0x%08x dlsym_w0=0x%08x\n", arch, p[i].lo, p[j].lo, i == j, r, r2);
    }
    return 0;
}
C
for p in rtl cps; do
  t 90 xcrun clang -O1 -arch x86_64 $p.c -o $p-x86 -framework CoreGraphics -Wl,-undefined,dynamic_lookup 2>&1 | tail -3
  t 90 xcrun clang -O1 -arch arm64 $p.c -o $p-arm -framework CoreGraphics -Wl,-undefined,dynamic_lookup 2>&1 | tail -3
done
[ -x rtl-x86 ] && [ -x rtl-arm ] && [ -x cps-x86 ] && [ -x cps-arm ] && ok "compilat rtl + cps, x86_64 + arm64" || stop "compilarea programelor de probă a eșuat"
mkdir -p d-fara d-min d-fam
printf '%s' "SEFPSUYwMQACAAAAQAAAACGsq/q2zD7Jo89tTWtjf1oJAAAAGAAAABgBAADMAAAA5AEAAAAAAAB9pR1IlgyYKQEAAAAAAAAAAAAAAAAAAAAAAAJDAAAAABYAAAAAAAAAAAAAAAAAAAAAAAJDAAAAADAAAAAAAAAAAAAAAAAAAAAAAAJCAAAAAEEAAAAAAAAAAAAAAAAAAAAAAAJCAAAAAFMAAAAAAAAAAAAAAAAAAAAAAAJDAAAAAHgAAAAAAAAAAAAAAAAAAAAAAAJDAAAAAI0AAAAAAAAAAAAAAAAAAAAAAAJDAAAAAKcAAAAAAAAAAAAAAAAAAAAAAAJCAAAAALkAAAAAAAAAAAAAAAAAAAAAAAJCAAAAAABfQ0dTSW5wdXRCdXR0b25TdGF0ZQBfQ0dTSW5wdXRNb2RpZmllcktleVN0YXRlAF9DUFNFcXVhbFByb2Nlc3MAX1NMUFNFcXVhbFByb2Nlc3MAX1NMU0dldFN5c3RlbVVJSGFzUlRMRGlyZWN0aW9uTGVnYWN5AF9TTFNJbnB1dEJ1dHRvblN0YXRlAF9TTFNJbnB1dE1vZGlmaWVyS2V5U3RhdGUAX19DUFNFcXVhbFByb2Nlc3MAX19TTFBTRXF1YWxQcm9jZXNzAA==" > min.b64; printf '%s' "SEFPSUYwMQACAAAAQAAAACGsq/q2zD7Jo89tTWtjf1oyAAAAGAAAAPAEAADQBQAAwAoAAAAAAAAoEVhMd1K1EAEAAAAAAAAAAAAAAAAAAAAAAAJCAAAAACAAAAAAAAAAAAAAAAAAAAAAAAJTAAAAAD0AAAAAAAAAAAAAAAAAAAAAAAJTAAAAAFYAAAAAAAAAAAAAAAAAAAAAAAJCAAAAAHEAAAAAAAAAAAAAAAAAAAAAAAJDAAAAAIYAAAAAAAAAAAAAAAAAAAAAAAJDAAAAAKAAAAAAAAAAAAAAAAAAAAAAAAJCAAAAALQAAAAAAAAAAAAAAAAAAAAAAAJCAAAAANAAAAAAAAAAAAAAAAAAAAAAAAJCAAAAAOsAAAAAAAAAAAAAAAAAAAAAAAJCAAAAAAUBAAAAAAAAAAAAAAAAAAAAAAJCAAAAACEBAAAAAAAAAAAAAAAAAAAAAAJCAAAAAEEBAAAAAAAAAAAAAAAAAAAAAAJCAAAAAFoBAAAAAAAAAAAAAAAAAAAAAAJCAAAAAGsBAAAAAAAAAAAAAAAAAAAAAAJCAAAAAIoBAAAAAAAAAAAAAAAAAAAAAAJCAAAAAJwBAAAAAAAAAAAAAAAAAAAAAAJTAAAAALkBAAAAAAAAAAAAAAAAAAAAAAJTAAAAANIBAAAAAAAAAAAAAAAAAAAAAAJCAAAAAO4BAAAAAAAAAAAAAAAAAAAAAAJCAAAAAAgCAAAAAAAAAAAAAAAAAAAAAAJCAAAAAC0CAAAAAAAAAAAAAAAAAAAAAAJCAAAAAEUCAAAAAAAAAAAAAAAAAAAAAAJCAAAAAHYCAAAAAAAAAAAAAAAAAAAAAAJCAAAAAJoCAAAAAAAAAAAAAAAAAAAAAAJCAAAAAMcCAAAAAAAAAAAAAAAAAAAAAAJCAAAAAPACAAAAAAAAAAAAAAAAAAAAAAJCAAAAAB4DAAAAAAAAAAAAAAAAAAAAAAJCAAAAAD8DAAAAAAAAAAAAAAAAAAAAAAJCAAAAAGwDAAAAAAAAAAAAAAAAAAAAAAJCAAAAAJYDAAAAAAAAAAAAAAAAAAAAAAJCAAAAALMDAAAAAAAAAAAAAAAAAAAAAAJCAAAAANkDAAAAAAAAAAAAAAAAAAAAAAJCAAAAAPQDAAAAAAAAAAAAAAAAAAAAAAJCAAAAACAEAAAAAAAAAAAAAAAAAAAAAAJDAAAAAEUEAAAAAAAAAAAAAAAAAAAAAAJCAAAAAGkEAAAAAAAAAAAAAAAAAAAAAAJDAAAAAH4EAAAAAAAAAAAAAAAAAAAAAAJDAAAAAJgEAAAAAAAAAAAAAAAAAAAAAAJCAAAAALMEAAAAAAAAAAAAAAAAAAAAAAJCAAAAAMcEAAAAAAAAAAAAAAAAAAAAAAJCAAAAAOMEAAAAAAAAAAAAAAAAAAAAAAJCAAAAAP4EAAAAAAAAAAAAAAAAAAAAAAJCAAAAABgFAAAAAAAAAAAAAAAAAAAAAAJCAAAAADQFAAAAAAAAAAAAAAAAAAAAAAJCAAAAAFQFAAAAAAAAAAAAAAAAAAAAAAJCAAAAAG0FAAAAAAAAAAAAAAAAAAAAAAJCAAAAAI8FAAAAAAAAAAAAAAAAAAAAAAJCAAAAAKsFAAAAAAAAAAAAAAAAAAAAAAJCAAAAAL0FAAAAAAAAAAAAAAAAAAAAAAJCAAAAAABfQ0dEaXNwbGF5VXNlc0ludmVydGVkUG9sYXJpdHkAX0NHU0NvbmZpZ3VyZURpc3BsYXlNaXJyb3JlZABfQ0dTQ29uZmlndXJlRGlzcGxheU1vZGUAX0NHU0V2ZW50SXNBcHBVbnJlc3BvbnNpdmUAX0NHU0lucHV0QnV0dG9uU3RhdGUAX0NHU0lucHV0TW9kaWZpZXJLZXlTdGF0ZQBfQ0dTSXNIb3RLZXlFbmFibGVkAF9DR1NJc01lbnVCYXJWaXNpYmxlT25TcGFjZQBfQ0dTSXNTY3JlZW5XYXRjaGVyUHJlc2VudABfQ0dTSXNTZWN1cmVFdmVudElucHV0U2V0AF9DR1NJc1N5bWJvbGljSG90S2V5RW5hYmxlZABfQ0dTU2VydmVyTWlnaHRIYXZlQWNjZWxlcmF0aW9uAF9DR1NTZXJ2ZXJPcGVyYXRpb25TdGF0ZQBfQ1BTRXF1YWxQcm9jZXNzAF9TTERpc3BsYXlVc2VzSW52ZXJ0ZWRQb2xhcml0eQBfU0xQU0VxdWFsUHJvY2VzcwBfU0xTQ29uZmlndXJlRGlzcGxheU1pcnJvcmVkAF9TTFNDb25maWd1cmVEaXNwbGF5TW9kZQBfU0xTRGlzcGxheUNhbGlicmF0aW9uQmVnaW4AX1NMU0Rpc3BsYXlDYWxpYnJhdGlvbkVuZABfU0xTRGlzcGxheUNhbGlicmF0aW9uVG9vbGJveENvbW1hbmQAX1NMU0Rpc3BsYXlGYWN0b3J5UmVzZXQAX1NMU0Rpc3BsYXlJbnZhbGlkYXRlTGl2ZVVzZXJBZGp1c3RtZW50Rm9yUHJlc2V0AF9TTFNEaXNwbGF5SW52YWxpZGF0ZVVzZXJBZGp1c3RtZW50AF9TTFNEaXNwbGF5SW52YWxpZGF0ZVVzZXJBZGp1c3RtZW50Rm9yUHJlc2V0AF9TTFNEaXNwbGF5SXNMaXZlVXNlckFkanVzdG1lbnRTdXBwb3J0ZWQAX1NMU0Rpc3BsYXlJc1BlclByZXNldFVzZXJBZGp1c3RtZW50U3VwcG9ydGVkAF9TTFNEaXNwbGF5SXNVc2VyQWRqdXN0bWVudFZhbGlkAF9TTFNEaXNwbGF5SXNVc2VyQWRqdXN0bWVudFZhbGlkRm9yQW55UHJlc2V0AF9TTFNEaXNwbGF5SXNVc2VyQWRqdXN0bWVudFZhbGlkRm9yUHJlc2V0AF9TTFNEaXNwbGF5U2V0VXNlckFkanVzdG1lbnQAX1NMU0Rpc3BsYXlTZXRVc2VyQWRqdXN0bWVudEZvclByZXNldABfU0xTRXZlbnRJc0FwcFVucmVzcG9uc2l2ZQBfU0xTR2V0QXBwZWFyYW5jZVRoZW1lU3dpdGNoZXNBdXRvbWF0aWNhbGx5AF9TTFNHZXRTeXN0ZW1VSUhhc1JUTERpcmVjdGlvbkxlZ2FjeQBfU0xTSW5pdGlhbENvbmZpZ3VyYXRpb25XYXNEZWZlcnJlZABfU0xTSW5wdXRCdXR0b25TdGF0ZQBfU0xTSW5wdXRNb2RpZmllcktleVN0YXRlAF9TTFNJc0Rpc3BsYXlNb2RlUHJvTW90aW9uAF9TTFNJc0hvdEtleUVuYWJsZWQAX1NMU0lzTWVudUJhclZpc2libGVPblNwYWNlAF9TTFNJc1NjcmVlbldhdGNoZXJQcmVzZW50AF9TTFNJc1NlY3VyZUV2ZW50SW5wdXRTZXQAX1NMU0lzU3ltYm9saWNIb3RLZXlFbmFibGVkAF9TTFNTZXJ2ZXJNaWdodEhhdmVBY2NlbGVyYXRpb24AX1NMU1NlcnZlck9wZXJhdGlvblN0YXRlAF9TTFNTaWRlY2FyR2VzdHVyZUV2ZW50c1N1cHBvcnRlZABfU0xTV2luZG93SXRlcmF0b3JJc0luU3BhY2UAX19DUFNFcXVhbFByb2Nlc3MAX19TTFBTRXF1YWxQcm9jZXNzAA==" > fam.b64
for c in min fam; do base64 -D -i $c.b64 -o "d-$c/$UNIT" 2>/dev/null || base64 -d < $c.b64 > "d-$c/$UNIT"; done
[ "$(sha d-min/$UNIT)" = $SMIN ] && [ "$(sha d-fam/$UNIT)" = $SFAM ] && ok "unitățile candidat scrise privat: min ${SMIN:0:8} (9 înregistrări), fam ${SFAM:0:8} (50 înregistrări)" || stop "unitățile candidat au alt hash"
chmod -R u+rwX,go+rX d-fara d-min d-fam
t 30 ./rtl-x86 > dovezi/rtl-x86.txt 2>&1; echo "  nativ: $(cat dovezi/rtl-x86.txt)"
grep -q 'citit_RTL=0/300' dovezi/rtl-x86.txt && ok "nativ x86_64: răspunsul real e LTR (0/300 RTL)" || inf "nativ x86_64: $(cat dovezi/rtl-x86.txt)"
t 30 lsappinfo list > dovezi/ls.txt 2>&1
ASNS=$(grep -o 'ASN:0x0-0x[0-9a-f]*' dovezi/ls.txt | sed 's/ASN:0x0-//' | awk '!s[$0]++' | head -4 | tr '\n' ' ')
echo "procese folosite pentru perechile Dock (ASN): $ASNS"

echo; echo "=== pas 3: încorporare privată cu stub-ul R3 și rulări fără / min / fam (≤3 min)"
mkdir -p prog
for p in rtl cps; do
  ( cd "$A" && t 180 "$PY" tools/hao-embed --stub "$B/hao-stub" --host-test --translate --x86-cache "$CACHE" -o "$W/prog/$p" "$W/$p-arm" ) > dovezi/emb-$p.log 2>&1
  [ -x prog/$p ] && ok "încorporat privat: prog/$p" || { tail -3 dovezi/emb-$p.log | tr -cd '[:print:]\n' | cut -c1-300; stop "hao-embed $p a eșuat"; }
done
cnt(){ awk 'function hx(s,  i,v){s=tolower(s); sub(/^0x/,"",s); v=0; for(i=1;i<=length(s);i++) v=v*16+index("0123456789abcdef",substr(s,i,1))-1; return v} /^PERECHE/{e=substr($5,7); split($6,a,"="); split($7,b,"="); if(e==0 && (hx(a[2])!=0 || hx(b[2])!=0)) c++; if(e==1 && (hx(a[2])!=1 || hx(b[2])!=1)) c++} END{print c+0}' "$1"; }
for c in fara min fam; do
  for k in 1 2 3; do t 60 env HAO_VERBOSE=1 HAO_IF_DIR="$W/d-$c" ./prog/rtl > dovezi/rtl-$c-$k.txt 2> dovezi/rtl-$c-$k.err; done
  t 60 env HAO_VERBOSE=1 HAO_IF_DIR="$W/d-$c" ./prog/cps $ASNS > dovezi/cps-$c.txt 2> dovezi/cps-$c.err
  M1=$(cat dovezi/rtl-$c-*.txt | sed -n 's/.*import_murdar=\([0-9]*\).*/\1/p' | awk '{s+=$1} END{print s+0}')
  RT=$(cat dovezi/rtl-$c-*.txt | sed -n 's/.*citit_RTL=\([0-9]*\).*/\1/p' | awk '{s+=$1} END{print s+0}')
  NR=$(cat dovezi/rtl-$c-*.txt | grep -c '^RTL arm64'); REF=$(cat dovezi/rtl-$c-*.err dovezi/cps-$c.err | grep -a -ci 'refus\|not loaded\|rejected')
  UL=$(grep -a -o "interface unit [^ ]*$UNIT[^:]*: [0-9]* records, [0-9]* at their addresses" dovezi/rtl-$c-1.err | head -1 | sed 's/.*: //')
  echo "  $c: $NR/3 rulări; murdar (import) $M1/900; citit RTL $RT/900; unitatea: ${UL:-?}; refuzuri HAO: $REF; Dock greșeli: $(cnt dovezi/cps-$c.txt) din $(grep -c ^PERECHE dovezi/cps-$c.txt) perechi"
  sed -n 1p dovezi/rtl-$c-1.txt | sed 's/^/    /'
  eval "M1_$c=$M1; RT_$c=$RT; NR_$c=$NR; REF_$c=$REF; UL_$c='$UL'; DK_$c=$(cnt dovezi/cps-$c.txt); NP_$c=$(grep -c ^PERECHE dovezi/cps-$c.txt)"
done
[ "$NR_fara" = 3 ] && [ $((M1_fara + RT_fara)) -gt 0 ] && { NEC=DA; ok "pe R3, fără reparație, răspunsul ajunge murdar la arm64 ($M1_fara/900 murdar, $RT_fara/900 citit RTL): reparația e necesară"; } || { NEC=NU; inf "pe R3 fără reparație nu apare murdărie (murdar $M1_fara, RTL $RT_fara, rulări $NR_fara/3)"; }
for c in min fam; do eval "n=\$NR_$c; m=\$M1_$c; r=\$RT_$c; f=\$REF_$c; u=\$UL_$c"; exp=9; [ $c = fam ] && exp=50
  if [ "$n" = 3 ] && [ "$m" = 0 ] && [ "$r" = 0 ] && [ "$f" = 0 ] && echo "$u" | grep -q "^$exp records"; then eval "R$(echo $c | tr a-z A-Z)=DA"; ok "$c: 0/900 murdar, 0/900 RTL, „$u”, 0 refuzuri"
  else eval "R$(echo $c | tr a-z A-Z)=NU"; ko "$c: murdar $m, RTL $r, rulări $n/3, refuzuri $f, unitate „${u:-neîncărcată}” (aștept $exp records)"; fi
done
if [ "$NP_fara" -ge 4 ] && [ "$DK_fara" = 0 ] && [ "$DK_min" = 0 ] && [ "$DK_fam" = 0 ]; then DOCK=DA; ok "Dock (_CPSEqualProcess) rămâne reparat: 0 greșeli cu definițiile active, cu min și cu fam ($NP_fam perechi)"
else DOCK=NU; ko "Dock: greșeli fără=$DK_fara min=$DK_min fam=$DK_fam (perechi $NP_fara)"; fi

echo; echo "=== pas 4: definițiile (≤2 min)"
vmax(){ ls "$1" 2>/dev/null | grep -E '^26B131-[0-9]+\.haodefs$' | sed -E 's/^26B131-([0-9]+)\.haodefs$/\1/' | sort -n | tail -1; }
CUR=$(vmax "$DD"); BASEV=$(vmax "$SD")
echo "Data: $(ls "$DD" 2>/dev/null | tr '\n' ' '); activ: ${CUR:-niciuna}"
[ -n "$CUR" ] || stop "nu există definiții pe Data"
P="$DD/26B131-$CUR.haodefs"; NV=$((CUR+1))
echo "predecesor: $P ($(stat -f '%z B %Su:%Sg %Sp' "$P"), sha $(sha "$P" | cut -c1-16))"
DP=$(UNIT=$UNIT perl -MMIME::Base64 -MDigest::SHA=sha256_hex -ne 'my ($c)=split /#/; my @t=grep{length}split /[ \t]+/,$c; next unless @t==3 && $t[0] eq "ifunit"; (my $i=lc $t[1])=~s/-//g; print sha256_hex(decode_base64($t[2])),"\n" if $i eq $ENV{UNIT};' "$P")
[ "$DP" = $UBASE ] && ok "rândul 21acabfa din definițiile active = unitatea Dock fuzionată 29112cb6 (baza candidaților)" || stop "rândul 21acabfa activ are alt conținut (${DP:0:16}); candidații au fost construiți peste 29112cb6"
t 30 /usr/libexec/hao --defs-check "$P" > dovezi/defs-pred-instalat.txt 2>&1; r1=$?
t 30 "$M/priv/full/hao-r" --defs-check "$P" > dovezi/defs-pred-r3.txt 2>&1
cp "$P" "cand/26B131-$CUR.haodefs.predecesor"
rows(){ sed -n '2,$p' "$1"; }
DEFS=OK
for c in min fam; do C="$W/cand/$c/26B131-$NV.haodefs"; [ $c = min ] && US=$SMIN || US=$SFAM
  perl -e '
    use strict; use Digest::SHA qw(sha256_hex);
    my ($in, $out, $b64f, $uuid, $nv) = @ARGV;
    open my $f, "<", $in or die "citire\n"; my $d = do { local $/; <$f> }; close $f;
    my ($h1, $h2, $body) = $d =~ /\A([^\n]*)\n([^\n]*)\n(.*)\z/s or die "format\n";
    $h1 =~ /^hao-defs 1 build=26B131 version=(\d+)$/ or die "antet: $h1\n";
    $h2 eq "sha256 " . sha256_hex($body) or die "sha-ul predecesorului nu corespunde\n";
    open my $u, "<", $b64f or die; my $b64 = do { local $/; <$u> }; $b64 =~ s/\s+//g;
    my @l = split /\n/, $body, -1; my $hit = 0;
    for my $x (@l) {
      my ($code) = split /#/, $x, 2; my @t = grep { length } split /[ \t]+/, $code;
      next unless @t == 3 && $t[0] eq "ifunit";
      (my $id = lc $t[1]) =~ s/-//g; next unless $id eq $uuid;
      $x =~ s/\Q$t[2]\E/$b64/ or die "înlocuire\n"; $hit++;
    }
    $hit == 1 or die "rânduri ifunit $uuid: $hit (aștept 1)\n";
    my $nb = join "\n", @l;
    open my $o, ">", $out or die; print $o "hao-defs 1 build=26B131 version=$nv\nsha256 " . sha256_hex($nb) . "\n" . $nb; close $o;' "$P" "$C" $c.b64 "$UNIT" "$NV" 2>&1 | sed 's/^/    /'
  [ -s "$C" ] || { DEFS=NU; ko "$c: revizia nu s-a generat"; continue; }
  ND=$(diff "$P" "$C" | grep -c '^[<>]')
  DU=$(UNIT=$UNIT perl -MMIME::Base64 -MDigest::SHA=sha256_hex -ne 'my ($c)=split /#/; my @t=grep{length}split /[ \t]+/,$c; next unless @t==3 && $t[0] eq "ifunit"; (my $i=lc $t[1])=~s/-//g; print sha256_hex(decode_base64($t[2])),"\n" if $i eq $ENV{UNIT};' "$C")
  t 30 /usr/libexec/hao --defs-check --no-owner-check "$C" > dovezi/defs-$c-instalat.txt 2>&1; r3=$?
  t 30 "$M/priv/full/hao-r" --defs-check --no-owner-check "$C" > dovezi/defs-$c-r3.txt 2>&1; r4=$?
  sed 's/^/    instalat: /' dovezi/defs-$c-instalat.txt | head -3
  if [ "$ND" = 6 ] && [ "$DU" = $US ] && [ $r3 = 0 ] && [ $r4 = 0 ] && grep -q "accepted: format 1, build 26B131, version $NV" dovezi/defs-$c-instalat.txt && [ "$(rows dovezi/defs-$c-instalat.txt)" = "$(rows dovezi/defs-pred-instalat.txt)" ]; then
    ok "$c: revizia 26B131-$NV acceptată de HAO instalat și de R3 privat; doar rândul 21acabfa schimbat (unitatea decodată ${US:0:8})"
  else DEFS=NU; ko "$c: revizia 26B131-$NV: diferențe=$ND (aștept 6), unitate=${DU:0:12}, instalat rc=$r3, R3 rc=$r4"; fi
  echo "PAYLOAD_DEFS_${c}=26B131-$NV $(sha "$C")"
done
echo "PAYLOAD_DEFS_PRED=26B131-$CUR $(sha "$P")"
( cd cand && shasum -a 256 */* *.predecesor ) > cand/SHA256SUMS.txt; sed 's/^/    /' cand/SHA256SUMS.txt
fin
EOF
{
echo "GG_ORIENT2 start $(date '+%F %T')"
echo "[$(date +%T)] verific MacBook-ul prin SSH"
busy=$("${SSH[@]}" 'pgrep -f "Developer/GG-(NSURL|PYSPAWN|AGGSPI|MODA|R3-DOCK|DOCK-R|SNAP-DUPA|ORIENT|R4)" | tr "\n" " "; pgrep -x make | tr "\n" " "' 2>/dev/null) || { echo "STOP: MacBook-ul nu răspunde prin SSH"; exit 1; }
[ -z "${busy// /}" ] || { echo "STOP: pe MacBook rulează deja o probă sau o compilare (pid $busy); las-o să termine și pornește din nou"; exit 1; }
"${SSH[@]}" 'rm -rf "$HOME/Developer/GG-ORIENT-R2" /tmp/gg-orient2.txt /tmp/gg-orient2-dovezi.tgz; mkdir -p "$HOME/Developer/GG-ORIENT-R2"' 2>&1
st=$(printf '%s' "$REMOTE" | "${SSH[@]}" 'cat > "$HOME/Developer/GG-ORIENT-R2/d.sh"; nohup bash "$HOME/Developer/GG-ORIENT-R2/d.sh" > /tmp/gg-orient2.txt 2>&1 & echo "@@PID $!"' 2>&1)
RP=$(printf '%s\n' "$st" | sed -n 's/^@@PID \([0-9][0-9]*\)$/\1/p' | tail -1)
[ -n "$RP" ] || { echo "STOP: pornirea pe MacBook a eșuat: $st"; exit 1; }
echo "[$(date +%T)] pornit pe MacBook (pid $RP); aștept prima linie (maximum 30 s)"
ok=0; for i in 1 2 3 4 5 6; do sleep 5; "${SSH[@]}" 'grep -q "^VIATA_ORIENT2" /tmp/gg-orient2.txt 2>/dev/null' && { ok=1; break; }; done
if [ $ok = 0 ]; then
  echo "STOP: testul de viață a eșuat (fără prima linie în 30 s). Stare:"
  "${SSH[@]}" "ps -o pid,etime,stat,command -p $RP 2>&1 | cut -c1-200; head -c 600 /tmp/gg-orient2.txt; kill -9 $RP 2>/dev/null; rm -rf \$HOME/Developer/GG-ORIENT-R2 /tmp/gg-orient2.txt" 2>&1 | sed 's/^/    /'
  ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1; echo "GG_ORIENT2_END (eșuat la testul de viață)"; exit 1
fi
echo "[$(date +%T)] test de viață trecut"
n=0; fin=0; t0=$(date +%s); last=$t0; lp=$t0; fail=0; pas="(început)"
PULS='ps -axo pid=,ppid=,etime=,pcpu=,comm= | awk -v r='"$RP"' '"'"'{pp[$1]=$2; l[$1]=$0} END{for(p in pp){q=p; n=0; while(q!="" && q!=r && n<50){q=pp[q]; n++} if(q==r && p!=r) print l[p]}}'"'"' | awk '"'"'$5 !~ /(bash|sh|sleep|perl|ps|awk|date|sed|grep|tr|cut|wc|cat|tee)$/ {c=$5; sub(/.*\//,"",c); printf "%s %s %s%%; ", c, $3, $4}'"'"'; echo; uptime | sed "s/.*load averages*: *//"'
for i in $(seq 1 600); do
  sleep 5
  chunk=$("${SSH[@]}" "f=/tmp/gg-orient2.txt; c=\$(wc -l < \$f 2>/dev/null | tr -d ' '); c=\${c:-0}; [ \$c -gt $n ] && sed -n \"$((n+1)),\${c}p\" \$f; echo \"@@C \$c\"; kill -0 $RP 2>/dev/null && echo '@@VIU 1' || echo '@@VIU 0'" 2>/dev/null) || { fail=$((fail+1)); [ $fail -ge 6 ] && echo "[$(date +%T)] ATENȚIE: SSH nu răspunde de $((fail*5)) s"; continue; }
  fail=0
  c=$(printf '%s\n' "$chunk" | sed -n 's/^@@C \([0-9][0-9]*\)$/\1/p' | tail -1); [ -n "$c" ] || continue
  new=$(printf '%s\n' "$chunk" | grep -v '^@@' | grep -v '^$'); [ -n "$new" ] && { printf '%s\n' "$new"; pas=$(printf '%s\n' "$new" | tail -1 | sed 's/^\[[0-9:]*\] *//' | cut -c1-90); }
  [ "$c" -gt "$n" ] && { n=$c; last=$(date +%s); lp=$last; }
  printf '%s\n' "$chunk" | grep -q GG_ORIENT2_REMOTE_END && { fin=1; break; }
  if printf '%s\n' "$chunk" | grep -q '^@@VIU 0'; then
    sleep 2; rest=$("${SSH[@]}" "sed -n '$((n+1)),\$p' /tmp/gg-orient2.txt" 2>/dev/null); [ -n "$rest" ] && printf '%s\n' "$rest"
    printf '%s\n' "$rest" | grep -q GG_ORIENT2_REMOTE_END && { fin=1; break; }
    echo "[$(date +%T)] STOP: procesul de pe MacBook (pid $RP) nu mai există și n-a ajuns la final"; break
  fi
  now=$(date +%s)
  if [ $((now-last)) -ge 30 ] && [ $((now-lp)) -ge 30 ]; then lp=$now
    pl=$("${SSH[@]}" "$PULS" 2>/dev/null); act=$(printf '%s\n' "$pl" | sed -n 1p); ld=$(printf '%s\n' "$pl" | sed -n 2p)
    echo "[$(date +%T)] (puls) $(( (now-last)/60 ))m$(( (now-last)%60 ))s fără linii noi, total $(( (now-t0)/60 )) min | pas: $pas | activ: ${act:-nimic în afară de script} | load: ${ld:-?}"
  fi
done
[ $fin = 1 ] || echo "ATENȚIE: proba n-a terminat normal; ieșirea rămâne pe MacBook în /tmp/gg-orient2.txt"
if scp -q -o ControlPath="$CP" "$TARGET:/tmp/gg-orient2-dovezi.tgz" "$EV" 2>/dev/null; then
  echo "[$(date +%T)] dovezi copiate: $EV"
  PD="$D/payload-r4"; mkdir -p "$PD"; TX=$(mktemp -d /tmp/gg-orient2.XXXXXX)
  tar xzf "$EV" -C "$TX" cand 2>/dev/null && cp -R "$TX"/cand/* "$PD/" && echo "[$(date +%T)] payload definiții pentru R4: $PD (min/, fam/, predecesor, SHA256SUMS.txt)"
  rm -rf "${TX:?}"
else echo "[$(date +%T)] dovezi: nimic de copiat"; fi
[ $fin = 1 ] && "${SSH[@]}" 'rm -f /tmp/gg-orient2.txt /tmp/gg-orient2-dovezi.tgz; ls -d "$HOME/Developer/GG-ORIENT-R2" /tmp/gg-orient2* 2>/dev/null || echo "curățare MacBook: ZERO LEFTOVERS (în afară de ~/Developer/GG-R3, păstrat)"' 2>&1
ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1
echo "GG_ORIENT2_END $(date '+%F %T')"
} 2>&1 | tee "$OUT"
echo; echo "Raport: $OUT"; echo "Spune-mi „Gata”."

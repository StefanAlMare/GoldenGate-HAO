#!/bin/bash
# GG-MODA-R1 — modulul A (ld + libLTO), test PRIVAT pe MacBook, nimic instalat, /usr/lib/hao și /usr/libexec/hao neatinse.
# Patch GG-MODA-R1.patch peste sursa 680bbd02 (copie a ~/Developer/GG-RECON-R1/source, originalul neatins):
#  - libhao_identity (process_identity.c): la un exec rutat către HAO, intrările DYLD_* sunt purtate ca HAO_ROUTED_DYLD_<n>;
#  - libhao (main.c, etapa 2): le scoate mereu din mediu; le redă programului ARM ca text doar dacă sunt legate de fișierul rulat
#    (același HAO_ROUTED_PATH) și programul n-ar fi restricționat nativ (set-ID, flag SF_RESTRICTED). Nimic nu se încarcă din ele.
# Probă: un hao privat cu segment __RESTRICT (dyld golește DYLD_* exact ca la /usr/libexec/hao) + programul rx care se re-lansează ca ld.
# Rămâne pe MacBook ~/Developer/GG-MODA-R1 (sursa patch-uită + priv/, pentru pachetul consolidat). Raportul pe iMac.
set -u
D="$HOME/Desktop/Golden/GG-SWIFT-CC-R5"; TARGET="${1:-gg-user@192.0.2.10}"
OUT="$D/Raport-MODA-R1-$(date +%Y%m%d-%H%M%S).txt"; PATCH="$D/GG-MODA-R1.patch"
CP="/tmp/gg-moda-%C"
SSH=(ssh -o ConnectTimeout=60 -o ServerAliveInterval=30 -o ServerAliveCountMax=40 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=90m "$TARGET")
read -r -d '' REMOTE <<'EOF'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
M="$HOME/Developer/GG-MODA-R1"; cd "$M" || exit 1
stop(){ echo "STOP: $1"; echo GG_MODA_REMOTE_END; exit 0; }
t(){ perl -e 'my $s=shift; my $p=fork; if(!$p){setpgrp(0,0); exec @ARGV or exit 127} $SIG{ALRM}=sub{kill "KILL",-$p; exit 124}; alarm $s; waitpid $p,0; my $r=$?; exit(($r & 127) ? 128+($r & 127) : $r>>8)' "$@"; }
sig(){ case $1 in 124) echo "TIMEOUT";; 13[0-9]|14[0-9]) echo "semnal $(( $1-128 ))";; *) echo "rc=$1";; esac; }
R="$HOME/Developer/GG-RECON-R1"; S0="$R/source"; I="$HOME/Developer/GG-MENUBAR-R1-in/r30"; X="$HOME/Developer/GoldenGate-XCRUN-R1"
SDK=$(ls -d /Library/Developer/CommandLineTools/SDKs/MacOSX27*.sdk 2>/dev/null | tail -1)
for f in "$S0/Makefile" "$S0/build/libhao.dylib" "$S0/src/main.c" "$I/native_bundle_identity.gg.c" "$SDK"; do [ -e "$f" ] || stop "lipsește $f"; done
if [ -x "$X/toolchain/clang" ]; then CC="$X/toolchain/clang"; export PATH="$X/bin:$PATH"; else CC="xcrun --sdk macosx clang"; fi
echo "start $(date +%T); libhao instalat $(shasum -a 256 /usr/lib/hao/libhao.dylib | cut -c1-8), sursa R30 $(shasum -a 256 $S0/build/libhao.dylib | cut -c1-8); load: $(uptime | sed 's/.*load/load/')"

echo; echo "=== 1. copia sursei și patch-ul"
rm -rf source priv; s=$(date +%s); cp -Rp "$S0" source || stop "copierea sursei a eșuat"; echo "copiat în $(( $(date +%s)-s )) s ($(du -sh source | cut -f1))"
cd source; patch -p1 --dry-run < ../a.patch > ../patch.log 2>&1 && patch -p1 < ../a.patch >> ../patch.log 2>&1; r=$?; sed 's/^/  /' ../patch.log | tail -6; [ $r = 0 ] || stop "patch-ul nu se aplică"
mkdir -p "$M/priv"

echo; echo "=== 2. libhao privat (doar main.c se recompilează, dacă marcajele de timp s-au păstrat)"
s=$(date +%s); t 2700 make CC="$CC" B=build HAO_LIBDIR="$M/priv" build/libhao.dylib > ../make1.log 2>&1 & k=$!
while kill -0 $k 2>/dev/null; do sleep 60; kill -0 $k 2>/dev/null && echo "  compilare în curs: $(( ($(date +%s)-s)/60 )) min; fișiere compilate: $(grep -c ' -c ' ../make1.log)"; done; wait $k; r=$?
echo "libhao: $(sig $r) în $(( $(date +%s)-s )) s; fișiere compilate: $(grep -c ' -c ' ../make1.log) ($(grep ' -c ' ../make1.log | grep -o 'src/[A-Za-z0-9_/]*\.c' | head -5 | tr '\n' ' '))"
[ $r = 0 ] || { grep -E 'error' ../make1.log | head -8 | cut -c1-200; stop "libhao nu s-a construit"; }
cp build/libhao.dylib "$M/priv/"

echo; echo "=== 3. libhao_identity K1 + upstream + patch"
mkdir -p ../id/o; cp src/process_identity.c src/oslog.c ../id/; cp "$I/native_bundle_identity.gg.c" "$I"/*.h ../id/
F=(-arch x86_64 -isysroot "$SDK" -mmacosx-version-min=27.0 -march=x86-64-v2 -O2 -Wall -Wextra -Wno-unused-parameter -Wno-missing-field-initializers -I "$M/source/include" -I "$M/id")
for f in process_identity oslog native_bundle_identity.gg; do $CC "${F[@]}" -c "../id/$f.c" -o "../id/o/$f.o" 2>"../id/o/$f.log" || { tail -8 "../id/o/$f.log" | cut -c1-200; stop "compilarea $f a eșuat"; }; done
$CC "${F[@]}" -dynamiclib -install_name @rpath/libhao_identity.dylib -Wl,-not_for_dyld_shared_cache ../id/o/process_identity.o ../id/o/oslog.o ../id/o/native_bundle_identity.gg.o -lobjc -Wl,-U,_hao_cli_routed_start_version -o "$M/priv/libhao_identity.dylib" 2>../id/o/link.log || { tail -8 ../id/o/link.log; stop "legarea identității a eșuat"; }
codesign -s - -f "$M/priv/libhao_identity.dylib" >/dev/null 2>&1
echo "exporturi: instalat $(nm -gU /usr/lib/hao/libhao_identity.dylib | wc -l | tr -d ' '), nou $(nm -gU $M/priv/libhao_identity.dylib | wc -l | tr -d ' ')"

echo; echo "=== 4. hao privat cu segment __RESTRICT (restricționat ca /usr/libexec/hao)"
t 900 make CC="$CC" B=build HAO_LIBDIR="$M/priv" FRONT_LD="-Wl,-rpath,$M/priv -Wl,-sectcreate,__RESTRICT,__restrict,/dev/null" build/hao > ../make2.log 2>&1 || { grep -E 'error' ../make2.log | head -6 | cut -c1-200; stop "hao privat nu s-a construit"; }
cp build/hao "$M/priv/hao-r"; echo "hao-r: __RESTRICT $(otool -l $M/priv/hao-r | grep -c __RESTRICT); rpath $(otool -l $M/priv/hao-r | grep -A2 LC_RPATH | grep path | awk '{print $2}' | tr '\n' ' ')"
echo "sha: libhao $(shasum -a 256 $M/priv/libhao.dylib | cut -c1-16)  identitate $(shasum -a 256 $M/priv/libhao_identity.dylib | cut -c1-16)  hao-r $(shasum -a 256 $M/priv/hao-r | cut -c1-16)"
cd "$M"

echo; echo "=== 5. probe"
cat > rx.c <<'C'
#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>
#include <mach-o/dyld.h>
static const char *e(const char *k){ const char *v = getenv(k); return v ? v : "(lipsa)"; }
int main(int argc, char **argv){
  const char *d = getenv("GG_DEPTH"); int n = d ? atoi(d) : 0;
  printf("    pas %d: DYLD_LIBRARY_PATH=%s GG_MARK=%s purtator=%s\n", n, e("DYLD_LIBRARY_PATH"), e("GG_MARK"), e("HAO_ROUTED_DYLD_0")); fflush(stdout);
  if (getenv("GG_NOEXEC") || n >= 2) return 0;
  char p[4096]; uint32_t sz = sizeof p; if (_NSGetExecutablePath(p, &sz) != 0) return 3;
  char b[16]; snprintf(b, sizeof b, "%d", n + 1); setenv("GG_DEPTH", b, 1);
  setenv("DYLD_LIBRARY_PATH", "/tmp/gg-moda-lto", 1); setenv("GG_MARK", "1", 1);
  execv(p, argv); perror("execv"); return 4;
}
C
/usr/bin/clang -arch arm64 -isysroot "$SDK" rx.c -o rx-arm || stop "rx nu s-a compilat"
RX="$(pwd -P)/rx-arm"; H="$M/priv/hao-r"
echo "--- A. control: hao privat restricționat golește DYLD_* (așteptat: lipsa)"
t 30 env GG_NOEXEC=1 DYLD_LIBRARY_PATH=/tmp/gg-moda-a "$H" -- ./rx-arm; echo "    $(sig $?)"
echo "--- B. purtătorul legat de fișierul rulat (așteptat: DYLD_LIBRARY_PATH=/tmp/gg-moda-a, purtator=lipsa)"
t 30 env GG_NOEXEC=1 DYLD_LIBRARY_PATH=/tmp/gg-moda-a HAO_ROUTED_PATH="$RX" HAO_ROUTED_ARGV0=rx-arm HAO_ROUTED_DYLD_0=DYLD_LIBRARY_PATH=/tmp/gg-moda-a "$H" -- ./rx-arm; echo "    $(sig $?)"
echo "--- C. purtător pentru alt fișier (așteptat: lipsa, purtator=lipsa)"
t 30 env GG_NOEXEC=1 HAO_ROUTED_PATH=/tmp/alt-fisier HAO_ROUTED_ARGV0=rx-arm HAO_ROUTED_DYLD_0=DYLD_LIBRARY_PATH=/tmp/gg-moda-a "$H" -- ./rx-arm; echo "    $(sig $?)"
echo "--- D. producerea: rx pornit prin hao privat se re-lansează; copilul rulează pe HAO-ul instalat (vechi)"
echo "       (așteptat la pas 1: purtator=DYLD_LIBRARY_PATH=/tmp/gg-moda-lto; DYLD lipsă pentru că HAO-ul instalat nu-l redă încă)"
t 30 "$H" -- ./rx-arm; echo "    $(sig $?)"
echo "--- E. programe obișnuite prin hao privat (C, Swift)"
printf '#include <stdio.h>\nint main(void){puts("GG-C-OK");return 0;}\n' > c.c; /usr/bin/clang -arch arm64 -isysroot "$SDK" c.c -o c-arm
echo "    C: $(t 30 "$H" -- ./c-arm 2>&1 | tail -1) / instalat: $(./c-arm 2>&1 | tail -1)"
rm -f rx.c c.c

echo; echo "REZULTAT MODA-R1 (sfârșit $(date +%T)); rămâne pe MacBook: $M (sursa patch-uită și priv/)"
echo GG_MODA_REMOTE_END
EOF
{
echo "GG_MODA_R1 start $(date '+%F %T')"
[ -f "$PATCH" ] || { echo "STOP: lipsește $PATCH"; exit 1; }
echo "patch: $(shasum -a 256 "$PATCH" | cut -c1-16)"
"${SSH[@]}" 'rm -rf "$HOME/Developer/GG-MODA-R1" /tmp/gg-moda.txt; mkdir -p "$HOME/Developer/GG-MODA-R1"' 2>&1
scp -q -o ControlPath="$CP" "$PATCH" "$TARGET:Developer/GG-MODA-R1/a.patch" || { echo "STOP: copierea pe MacBook a eșuat"; exit 1; }
printf '%s' "$REMOTE" | "${SSH[@]}" 'cat > "$HOME/Developer/GG-MODA-R1/moda.sh"; nohup bash "$HOME/Developer/GG-MODA-R1/moda.sh" > /tmp/gg-moda.txt 2>&1 & echo "pornit pe MacBook (pid $!); progresul apare mai jos"' 2>&1
n=0; fin=0
for i in $(seq 1 420); do
  sleep 10
  chunk=$("${SSH[@]}" "f=/tmp/gg-moda.txt; c=\$(wc -l < \$f 2>/dev/null | tr -d ' '); c=\${c:-0}; [ \$c -gt $n ] && sed -n \"$((n+1)),\${c}p\" \$f; echo \"@@C \$c\"" 2>/dev/null) || continue
  c=$(printf '%s\n' "$chunk" | sed -n 's/^@@C \([0-9][0-9]*\)$/\1/p' | tail -1); [ -n "$c" ] || continue
  printf '%s\n' "$chunk" | grep -v '^@@C ' | grep -v '^$' ; [ "$c" -gt "$n" ] && n=$c
  printf '%s\n' "$chunk" | grep -q GG_MODA_REMOTE_END && { fin=1; break; }
done
[ $fin = 1 ] || echo "ATENȚIE: MODA-R1 n-a terminat în 70 de minute; rulează încă pe MacBook (/tmp/gg-moda.txt)"
[ $fin = 1 ] && "${SSH[@]}" 'rm -f /tmp/gg-moda.txt' 2>&1
ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1
echo "GG_MODA_R1_END"
} 2>&1 | tee "$OUT"
echo; echo "Raport: $OUT"; echo "Spune-mi „Gata”."

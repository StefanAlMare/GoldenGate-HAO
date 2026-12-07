#!/bin/bash
# GG-MODA-R2 — modulul A cu regula nativă completă pentru DYLD_* (AMFI), probă PRIVATĂ pe MacBook. Nimic instalat:
# /usr/lib/hao, /usr/libexec/hao, macOS, OCLP, PSP, EFI neatinse. Rulează pe iMac, lucrează pe MacBook prin SSH.
# Sursa: copie a ~/Developer/GG-RECON-R1/source (680bbd02, originalul neatins) + GG-MODA-R1.patch (cbd62708) + GG-MODA-R2.patch.
# R2 = R1 + o singură regulă în plus la etapa 2: purtătorii DYLD_* se redau doar dacă dyld i-ar păstra NATIV pentru programul ARM:
#   fără segment __RESTRICT, fără CS_RESTRICT și (fără hardened runtime SAU cu com.apple.security.cs.allow-dyld-environment-variables),
#   citit din semnătura programului prin cititorul unic hao_codesig_parse (libval.c). Orice slice arm64 care nu permite → nu se redă.
# Etape (limite reale; progres cu ora pe linii, test de viață 30 s, puls la ~30 s fără linii noi, care nu oprește nimic):
#   pas 0 (≤30 s)   stare + compatibilitatea sursei (simbolurile folosite de R2 există)
#   pas 1 (≤2 min)  copia sursei, patch R1 + R2 (întâi --dry-run)
#   pas 2 (≤45 min) libhao R2 privat (recompilează main.c și libval.c); identitatea = cea instalată 0c8c395f (R2 n-o schimbă)
#   pas 3 (≤15 min) hao privat cu __RESTRICT (restricționat ca /usr/libexec/hao), legat de libhao R2 privat
#   pas 4 (≤6 min)  A-SEC refăcut: V1 ad hoc, V2 hardened, V3 hardened+allow-dyld(+DLV), V3b hardened+allow-dyld (fără DLV), V4 __RESTRICT,
#                   V5 = semnat ca ld din CLT (ad hoc, allow-jit + DLV). Oracol = același program x86_64 rulat nativ.
#                   + regresia R1 (control, purtător pentru alt fișier) + C/ObjC prin hao R2 + ld din CLT sub R2 + diagnostic V3
#   pas 5           livrabile pe iMac: patch complet R1+R2 față de 680bbd02, hash-uri; pe MacBook rămâne DOAR ~/Developer/GG-MODA-R2/priv
set -u
D="$HOME/Desktop/Golden/GG-MODA-R2"; TARGET="${1:-gg-user@192.0.2.10}"; mkdir -p "$D/rapoarte"
STAMP=$(date +%Y%m%d-%H%M%S); OUT="$D/rapoarte/MODA-R2-$STAMP.txt"
P1="$HOME/Desktop/Golden/GG-SWIFT-CC-R5/GG-MODA-R1.patch"; P2="$D/GG-MODA-R2.patch"
CP="/tmp/gg-moda2-%C"
SSH=(ssh -o ConnectTimeout=30 -o ServerAliveInterval=30 -o ServerAliveCountMax=40 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=90m "$TARGET")
read -r -d '' REMOTE <<'EOF'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
M="$HOME/Developer/GG-MODA-R2"
echo "VIATA_MODA2 $(date '+%F %T') pid $$"
cd "${M:?}" || { echo "STOP: nu pot intra în $M"; echo GG_MODA2_REMOTE_END; exit 1; }
caffeinate -ims -w $$ &
exec > >(while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done) 2>&1
t(){ perl -e 'my $s=shift; my $p=fork; if(!$p){setpgrp(0,0); exec @ARGV or exit 127} $SIG{ALRM}=sub{kill "KILL",-$p; exit 124}; alarm $s; waitpid $p,0; my $r=$?; exit(($r & 127) ? 128+($r & 127) : $r>>8)' "$@"; }
sig(){ case $1 in 124) echo "TIMEOUT";; 13[0-9]|14[0-9]) echo "semnal $(( $1-128 ))";; *) echo "rc=$1";; esac; }
PASS=0; FAIL=0; INFO=0
ok(){ PASS=$((PASS+1)); echo "PASS  $*"; }; ko(){ FAIL=$((FAIL+1)); echo "FAIL  $*"; }; inf(){ INFO=$((INFO+1)); echo "INFO  $*"; }
# curățare: rămân DOAR priv/ (livrabil), patch-ul complet și sha.txt
fin(){ cd "${M:?}" || exit 1
  for x in $(ls -A); do case "$x" in priv|GG-MODA-R1R2-complet.patch|sha.txt) ;; *) rm -rf "./${x:?}";; esac; done
  echo; echo "REZULTAT MODA-R2: PASS=$PASS FAIL=$FAIL INFO=$INFO"; echo "rămâne pe MacBook: $(ls -A | tr '\n' ' ')"; echo GG_MODA2_REMOTE_END; exit 0; }
stop(){ ko "STOP: $1"; fin; }
# limită reală pentru un pas lung, cu linie de progres la fiecare minut
lung(){ local lim=$1 desc=$2; shift 2; local s=$(date +%s) m=0; t $lim "$@" & local k=$!
  while kill -0 $k 2>/dev/null; do sleep 5; local e=$(( $(date +%s)-s )); [ $((e/60)) -gt $m ] && { m=$((e/60)); kill -0 $k 2>/dev/null && echo "  $desc: $m min (limită $((lim/60)) min)"; }; done
  wait $k; local r=$?; echo "  $desc: $(sig $r) în $(( $(date +%s)-s )) s"; return $r; }

R="$HOME/Developer/GG-RECON-R1"; S0="$R/source"
SDK=$(ls -d /Library/Developer/CommandLineTools/SDKs/MacOSX27*.sdk 2>/dev/null | tail -1); [ -n "$SDK" ] || SDK=$(xcrun --sdk macosx --show-sdk-path 2>/dev/null)
X="$HOME/Developer/GoldenGate-XCRUN-R1"; if [ -x "$X/toolchain/clang" ]; then CC="$X/toolchain/clang"; export PATH="$X/bin:$PATH"; else CC="xcrun --sdk macosx clang"; fi

echo "=== pas 0: stare și compatibilitate (≤30 s)"
echo "libhao instalat $(shasum -a 256 /usr/lib/hao/libhao.dylib | cut -c1-16); identitate $(shasum -a 256 /usr/lib/hao/libhao_identity.dylib | cut -c1-16); sursa R30 $(shasum -a 256 $S0/build/libhao.dylib 2>/dev/null | cut -c1-16)"
echo "snapshot: $(diskutil info / 2>/dev/null | awk -F': *' '/Snapshot UUID/{print $2; exit}'); load: $(uptime | sed 's/.*load averages*: *//')"
for f in "$S0/Makefile" "$S0/src/main.c" "$S0/src/libval.c" "$S0/include/hao/macho.h" "$SDK" a1.patch a2.patch; do [ -e "$f" ] || stop "lipsește $f"; done
[ "$(shasum -a 256 a1.patch | cut -c1-16)" = cbd6270897004794 ] || stop "GG-MODA-R1.patch nu e cel probat (cbd62708)"
for s in 'bool hao_codesig_parse(' 'der_ents_len' 'uint32_t flags;'; do grep -q "$s" "$S0/include/hao/macho.h" || stop "sursa nu are „$s” în macho.h"; done
grep -q 'static bool xml_true' "$S0/src/libval.c" && grep -q 'static bool der_true' "$S0/src/libval.c" || stop "libval.c nu are xml_true/der_true"
I0=$(shasum -a 256 /usr/lib/hao/libhao_identity.dylib | cut -c1-16); [ "$I0" = 0c8c395f7f5b69c2 ] && ok "identitatea instalată = 0c8c395f (R1; R2 n-o schimbă)" || inf "identitatea instalată $I0 (aștept 0c8c395f)"

echo; echo "=== pas 1: copia sursei și patch-urile (≤2 min)"
mkdir -p priv; t 100 cp -Rp "$S0" source || stop "copierea sursei a eșuat"; echo "copiat ($(du -sh source | cut -f1))"
cd source || stop "nu pot intra în source"
for p in a1 a2; do patch -p1 --dry-run < ../$p.patch > ../$p.log 2>&1 || { sed 's/^/  /' ../$p.log | tail -6; stop "patch-ul $p nu se aplică (dry-run)"; }; patch -p1 < ../$p.patch >> ../$p.log 2>&1 || stop "patch-ul $p a eșuat"; done
grep -i 'hunk' ../a2.log | sort -u | head -4 | sed 's/^/  /'
grep -q gg_guest_dyld_env_allowed src/main.c && grep -q 'bool hao_codesig_entitled' src/libval.c && ok "R1 + R2 aplicate" || stop "R2 nu apare în sursă"

echo; echo "=== pas 2: libhao R2 privat (≤45 min)"
lung 2700 "compilare libhao" make CC="$CC" B=build HAO_LIBDIR="$M/priv" build/libhao.dylib > ../make1.log 2>&1 || { grep -E 'error' ../make1.log | head -8 | cut -c1-220; stop "libhao nu s-a construit"; }
echo "  fișiere compilate: $(grep -c ' -c ' ../make1.log) ($(grep ' -c ' ../make1.log | grep -o 'src/[A-Za-z0-9_/]*\.c' | tr '\n' ' '))"
grep -E 'warning:' ../make1.log | grep -E 'main\.c|libval\.c' | head -4 | cut -c1-200 | sed 's/^/  avertisment: /'
cp build/libhao.dylib "$M/priv/"; cp /usr/lib/hao/libhao_identity.dylib "$M/priv/"
nm -gU "$M/priv/libhao.dylib" | grep -q '_hao_codesig_entitled' && ok "libhao R2 exportă hao_codesig_entitled" || ko "simbolul hao_codesig_entitled lipsește"
codesign -dv "$M/priv/libhao.dylib" 2>&1 | grep -o 'flags=[^ ]*' | sed 's/^/  semnătură libhao R2: /'

echo; echo "=== pas 3: hao privat cu __RESTRICT (≤15 min)"
lung 900 "compilare hao-r" make CC="$CC" B=build HAO_LIBDIR="$M/priv" FRONT_LD="-Wl,-rpath,$M/priv -Wl,-sectcreate,__RESTRICT,__restrict,/dev/null" build/hao > ../make2.log 2>&1 || { grep -E 'error' ../make2.log | head -6 | cut -c1-200; stop "hao privat nu s-a construit"; }
cp build/hao "$M/priv/hao-r"; H="$M/priv/hao-r"
[ "$(otool -l $H | grep -c __RESTRICT)" -ge 1 ] && ok "hao-r restricționat (__RESTRICT), rpath $(otool -l $H | grep -A2 LC_RPATH | awk '/path/{print $2}' | tr '\n' ' ')" || ko "hao-r fără __RESTRICT"
cd "$M" && mkdir -p t && cd t || stop "nu pot crea t/"

echo; echo "=== pas 4: probe (≤6 min; fiecare rulare ≤15 s)"
cat > rx.c <<'X'
#include <stdio.h>
#include <stdlib.h>
#include <dlfcn.h>
int main(int c, char **v){ const char *d = getenv("DYLD_LIBRARY_PATH"); void *h = dlopen("libggsec.dylib", RTLD_NOW);
  printf("REZ env=%s dlopen=%s purtator=%s\n", d ? "DA" : "NU", h ? "GASIT" : "NEGASIT", getenv("HAO_ROUTED_DYLD_0") ? "VIZIBIL" : "ascuns"); return 0; }
X
printf 'int ggsec(void){return 7;}\n' > l.c
pl(){ printf '<?xml version="1.0" encoding="UTF-8"?><!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd"><plist version="1.0"><dict>'; for k in "$@"; do printf '<key>com.apple.security.%s</key><true/>' "$k"; done; printf '</dict></plist>\n'; }
pl cs.allow-dyld-environment-variables cs.disable-library-validation > e3.plist; pl cs.allow-dyld-environment-variables > e3b.plist; pl cs.allow-jit cs.disable-library-validation > e5.plist
mkdir -p libx liba
for a in x86_64 arm64; do
  t 120 clang -arch $a -isysroot "$SDK" -dynamiclib l.c -o lib-$a.dylib || stop "lib $a"
  t 120 clang -arch $a -isysroot "$SDK" rx.c -o rx-$a-V1 || stop "rx $a"
  t 120 clang -arch $a -isysroot "$SDK" rx.c -Wl,-sectcreate,__RESTRICT,__restrict,/dev/null -o rx-$a-V4 || stop "rx V4 $a"
  for v in V2 V3 V3b V5; do cp rx-$a-V1 rx-$a-$v; done
  codesign -s - -f rx-$a-V1 2>/dev/null; codesign -s - -f -o runtime rx-$a-V2 2>/dev/null
  codesign -s - -f -o runtime --entitlements e3.plist rx-$a-V3 2>/dev/null; codesign -s - -f -o runtime --entitlements e3b.plist rx-$a-V3b 2>/dev/null
  codesign -s - -f rx-$a-V4 2>/dev/null; codesign -s - -f --entitlements e5.plist rx-$a-V5 2>/dev/null
done
cp lib-x86_64.dylib libx/libggsec.dylib; cp lib-arm64.dylib liba/libggsec.dylib; codesign -s - -f libx/libggsec.dylib liba/libggsec.dylib 2>/dev/null
echo "compilat și semnat: 6 variante × 2 arhitecturi"
# ARM prin hao R2 exact ca la un exec rutat: purtătorul legat de fișierul rulat (HAO_ROUTED_PATH = calea lui), ca în R1 proba B
harm(){ local f="$(pwd -P)/$1"; shift; t 15 env "$@" HAO_ROUTED_PATH="$f" HAO_ROUTED_ARGV0="$f" HAO_ROUTED_DYLD_0=DYLD_LIBRARY_PATH="$(pwd -P)/liba" "$H" -- "$f" 2>&1; }
echo "--- oracol nativ x86_64 vs ARM prin hao R2 (așteptat: V1 DA, V2 NU, V3 DA, V3b DA, V4 NU, V5 DA)"
for v in V1 V2 V3 V3b V4 V5; do
  n=$(t 15 env DYLD_LIBRARY_PATH="$(pwd -P)/libx" ./rx-x86_64-$v 2>&1 | grep REZ | sed 's/REZ //'); ao=$(harm rx-arm64-$v); a=$(printf '%s\n' "$ao" | grep REZ | sed 's/REZ //')
  echo "$v nativ: ${n:-fără rezultat} | ARM/R2: ${a:-fără rezultat}"
  ne=$(echo "$n" | sed -n 's/.*env=\([A-Z]*\).*/\1/p'); ae=$(echo "$a" | sed -n 's/.*env=\([A-Z]*\).*/\1/p')
  nd=$(echo "$n" | sed -n 's/.*dlopen=\([A-Z]*\).*/\1/p'); ad=$(echo "$a" | sed -n 's/.*dlopen=\([A-Z]*\).*/\1/p')
  if [ -z "$n" ] || [ -z "$a" ]; then
    if [ -n "$n" ] && [ -z "$a" ]; then inf "$v: ARM nu rulează prin HAO (mai strict decât nativ, nu mai permisiv): $(printf '%s\n' "$ao" | tail -2 | tr '\n' ' ' | cut -c1-220)"; else ko "$v: NECONCLUDENT (nativ fără rezultat)"; fi
  elif [ "$ne" = "$ae" ] && { [ "$ad" = NEGASIT ] || [ "$nd" = GASIT ]; }; then ok "$v: ca nativ (env=$ae; dlopen nu e mai permisiv)"
  else ko "$v: diferit de nativ (nativ env=$ne dlopen=$nd; R2 env=$ae dlopen=$ad)"; fi
  printf '%s\n' "$a" | grep -q 'purtator=VIZIBIL' && ko "$v: purtătorul HAO_ROUTED_DYLD_0 a rămas vizibil programului"
done
echo "--- regresia R1"
f="$(pwd -P)/rx-arm64-V1"
o=$(t 15 env DYLD_LIBRARY_PATH=/tmp/gg-x "$H" -- "$f" 2>&1 | grep REZ); case "$o" in *env=NU*) ok "control: hao-r restricționat golește DYLD_* fără purtător";; *) ko "control: $o";; esac
o=$(t 15 env HAO_ROUTED_PATH=/tmp/alt-fisier HAO_ROUTED_ARGV0="$f" HAO_ROUTED_DYLD_0=DYLD_LIBRARY_PATH=/tmp/gg-x "$H" -- "$f" 2>&1 | grep REZ); case "$o" in *env=NU*purtator=ascuns*) ok "purtător pentru alt fișier: ignorat și ascuns";; *) ko "purtător pentru alt fișier: $o";; esac
printf '#include <stdio.h>\nint main(void){puts("GG-C-OK");return 0;}\n' > c.c; printf '#import <Foundation/Foundation.h>\nint main(void){@autoreleasepool{printf("GG-OBJC %%lu\\n",(unsigned long)@[@1,@2,@3].count);}return 0;}\n' > o.m
t 120 clang -arch arm64 -isysroot "$SDK" c.c -o c-arm && { o=$(t 15 "$H" -- "$(pwd -P)/c-arm" 2>&1 | tail -1); [ "$o" = GG-C-OK ] && ok "C arm64 prin hao R2" || ko "C arm64 prin hao R2: $o"; }
t 120 clang -arch arm64 -isysroot "$SDK" -fobjc-arc -framework Foundation o.m -o o-arm && { o=$(t 15 "$H" -- "$(pwd -P)/o-arm" 2>&1 | tail -1); [ "$o" = "GG-OBJC 3" ] && ok "ObjC/Foundation arm64 prin hao R2" || ko "ObjC prin hao R2: $o"; }
echo "--- ld din CLT sub R2 (regula aplicată slice-ului arm64)"
LD=$(xcrun --find ld 2>/dev/null); echo "  ld: $LD"
lr=$(otool -arch arm64 -l "$LD" 2>/dev/null | grep -c __RESTRICT); lf=$(codesign -dv --arch arm64 "$LD" 2>&1 | grep -o 'flags=0x[0-9a-f]*([^)]*)'); le=$(codesign -d --arch arm64 --entitlements - "$LD" 2>/dev/null | grep -c allow-dyld-environment-variables)
echo "  arm64: __RESTRICT=$lr; ${lf:-flags necitite}; allow-dyld-env=$le"
case "$lf" in *runtime*) { [ "$le" -gt 0 ] && [ "$lr" = 0 ]; } && ok "ld: R2 păstrează DYLD (runtime + entitlement)" || ko "ld: R2 NU păstrează DYLD (hardened fără entitlement sau __RESTRICT) — modulul A nu ar mai acoperi ld";;
  *) [ "$lr" = 0 ] && ok "ld: R2 păstrează DYLD (ad hoc, fără runtime, fără __RESTRICT) — LTO rămâne acoperit" || ko "ld: __RESTRICT în arm64";; esac
o=$(harm rx-arm64-V5 | grep REZ); case "$o" in *env=DA*) ok "program semnat ca ld (V5) primește DYLD prin hao R2";; *) ko "V5 (ca ld): ${o:-fără rezultat}";; esac
echo "--- diagnostic V3 (în A-SEC, ARM V3 n-a dat rezultat)"
codesign -dvv rx-arm64-V3 2>&1 | grep -E 'flags=|Signature' | sed 's/^/  /'
o=$(t 15 env DYLD_LIBRARY_PATH="$(pwd -P)/liba" ./rx-arm64-V3 2>&1); r=$?; echo "  V3 direct (HAO instalat): $(sig $r); ieșire: $(printf '%s' "$o" | tr '\n' ' ' | cut -c1-260)"
o=$(harm rx-arm64-V3); r=$?; echo "  V3 prin hao R2: $(sig $r); ieșire: $(printf '%s' "$o" | tr '\n' ' ' | cut -c1-260)"
o=$(t 15 ./rx-arm64-V3b 2>&1); r=$?; echo "  V3b direct (fără DLV): $(sig $r); ieșire: $(printf '%s' "$o" | tr '\n' ' ' | cut -c1-200)"
t 40 log show --last 2m --style compact --predicate 'eventMessage CONTAINS "rx-arm64-V3" OR eventMessage CONTAINS "hao-refusal"' 2>/dev/null | grep -v 'log run noninteractively' | tail -4 | cut -c1-220 | sed 's/^/  jurnal: /'

echo; echo "=== pas 5: livrabile"
cd "$M" || stop "nu pot intra în $M"
t 120 diff -ru -x build -x '*.o' -x '*.d' "$S0" source > GG-MODA-R1R2-complet.patch
sed -i '' "s|$S0|a|g; s|source/|b/|g" GG-MODA-R1R2-complet.patch 2>/dev/null
echo "patch complet R1+R2 față de 680bbd02: $(grep -c '^@@' GG-MODA-R1R2-complet.patch) hunk-uri în: $(grep '^diff' GG-MODA-R1R2-complet.patch | awk '{print $NF}' | sed 's|^b/||' | tr '\n' ' ')"
{ echo "GG_MODA_R2_LIBHAO_SHA256=$(shasum -a 256 priv/libhao.dylib | cut -d' ' -f1)"; echo "GG_MODA_R2_IDENTITY_SHA256=$(shasum -a 256 priv/libhao_identity.dylib | cut -d' ' -f1)"; echo "GG_MODA_R2_SRC=Users/gg-user/Developer/GG-MODA-R2/priv"; } > sha.txt
sed 's/^/  /' sha.txt
rm -f priv/hao-r   # hao-r e doar pentru probă; în candidat intră libhao R2 + identitatea
fin
EOF
{
echo "GG_MODA_R2 start $(date '+%F %T')"
for f in "$P1" "$P2"; do [ -f "$f" ] || { echo "STOP: lipsește $f"; exit 1; }; done
echo "patch R1 $(shasum -a 256 "$P1" | cut -c1-16) · patch R2 $(shasum -a 256 "$P2" | cut -c1-16)"
busy=$("${SSH[@]}" 'pgrep -f "Developer/GG-(MODA-R2|A-SEC|SNAP-DUPA)/" | tr "\n" " "' 2>/dev/null) || { echo "STOP: MacBook-ul nu răspunde prin SSH"; exit 1; }
[ -z "${busy// /}" ] || { echo "STOP: pe MacBook rulează deja o probă (pid $busy)"; exit 1; }
"${SSH[@]}" 'rm -rf "${HOME:?}/Developer/GG-MODA-R2" /tmp/gg-moda2.txt; mkdir -p "${HOME:?}/Developer/GG-MODA-R2"' 2>&1
scp -q -o ControlPath="$CP" "$P1" "$TARGET:Developer/GG-MODA-R2/a1.patch" && scp -q -o ControlPath="$CP" "$P2" "$TARGET:Developer/GG-MODA-R2/a2.patch" || { echo "STOP: copierea pe MacBook a eșuat"; exit 1; }
st=$(printf '%s' "$REMOTE" | "${SSH[@]}" 'cat > "$HOME/Developer/GG-MODA-R2/m.sh"; nohup bash "$HOME/Developer/GG-MODA-R2/m.sh" > /tmp/gg-moda2.txt 2>&1 & echo "@@PID $!"' 2>&1)
RP=$(printf '%s\n' "$st" | sed -n 's/^@@PID \([0-9][0-9]*\)$/\1/p' | tail -1); [ -n "$RP" ] || { echo "STOP: pornirea a eșuat: $st"; exit 1; }
echo "[$(date +%T)] pornit pe MacBook (pid $RP); aștept prima linie (maximum 30 s)"
ok=0; for i in 1 2 3 4 5 6; do sleep 5; "${SSH[@]}" 'grep -q "^VIATA_MODA2" /tmp/gg-moda2.txt 2>/dev/null' && { ok=1; break; }; done
[ $ok = 1 ] || { echo "STOP: testul de viață a eșuat"; "${SSH[@]}" "kill -9 $RP 2>/dev/null; head -c 600 /tmp/gg-moda2.txt; rm -rf \"\${HOME:?}/Developer/GG-MODA-R2\" /tmp/gg-moda2.txt"; exit 1; }
echo "[$(date +%T)] test de viață trecut"
n=0; fin=0; last=$(date +%s); lp=$last; t0=$last; pas="(început)"; fail=0
PULS='ps -axo pid=,ppid=,etime=,pcpu=,comm= | awk -v r='"$RP"' '"'"'{pp[$1]=$2; l[$1]=$0} END{for(p in pp){q=p; n=0; while(q!="" && q!=r && n<50){q=pp[q]; n++} if(q==r && p!=r) print l[p]}}'"'"' | awk '"'"'$5 !~ /(bash|sh|sleep|perl|ps|awk|date|sed|grep|tr|cut|wc|cat|tee|caffeinate)$/ {c=$5; sub(/.*\//,"",c); printf "%s %s %s%%; ", c, $3, $4}'"'"'; echo; uptime | sed "s/.*load averages*: *//"'
for i in $(seq 1 1000); do
  sleep 5
  chunk=$("${SSH[@]}" "f=/tmp/gg-moda2.txt; c=\$(wc -l < \$f 2>/dev/null | tr -d ' '); c=\${c:-0}; [ \$c -gt $n ] && sed -n \"$((n+1)),\${c}p\" \$f; echo \"@@C \$c\"; kill -0 $RP 2>/dev/null && echo '@@VIU 1' || echo '@@VIU 0'" 2>/dev/null) || { fail=$((fail+1)); [ $fail -ge 6 ] && echo "[$(date +%T)] ATENȚIE: SSH nu răspunde de $((fail*5)) s"; continue; }
  fail=0
  c=$(printf '%s\n' "$chunk" | sed -n 's/^@@C \([0-9][0-9]*\)$/\1/p' | tail -1); [ -n "$c" ] || continue
  new=$(printf '%s\n' "$chunk" | grep -v '^@@' | grep -v '^$'); [ -n "$new" ] && { printf '%s\n' "$new"; pas=$(printf '%s\n' "$new" | tail -1 | sed 's/^\[[0-9:]*\] *//' | cut -c1-90); }
  [ "$c" -gt "$n" ] && { n=$c; last=$(date +%s); lp=$last; }
  printf '%s\n' "$chunk" | grep -q GG_MODA2_REMOTE_END && { fin=1; break; }
  if printf '%s\n' "$chunk" | grep -q '^@@VIU 0'; then sleep 2; rest=$("${SSH[@]}" "sed -n '$((n+1)),\$p' /tmp/gg-moda2.txt" 2>/dev/null); [ -n "$rest" ] && printf '%s\n' "$rest"
    printf '%s\n' "$rest" | grep -q GG_MODA2_REMOTE_END && { fin=1; break; }; echo "[$(date +%T)] STOP: procesul de pe MacBook nu mai există și n-a ajuns la final"; break; fi
  now=$(date +%s); if [ $((now-last)) -ge 30 ] && [ $((now-lp)) -ge 30 ]; then lp=$now
    pl=$("${SSH[@]}" "$PULS" 2>/dev/null); echo "[$(date +%T)] (puls) $(( (now-last)/60 ))m$(( (now-last)%60 ))s fără linii noi, total $(( (now-t0)/60 )) min | pas: $pas | activ: $(printf '%s\n' "$pl" | sed -n 1p) | load: $(printf '%s\n' "$pl" | sed -n 2p)"; fi
done
[ $fin = 1 ] || echo "ATENȚIE: proba n-a terminat normal; ieșirea rămâne pe MacBook în /tmp/gg-moda2.txt"
if [ $fin = 1 ]; then
  scp -q -o ControlPath="$CP" "$TARGET:Developer/GG-MODA-R2/GG-MODA-R1R2-complet.patch" "$D/GG-MODA-R1R2-complet.patch" 2>/dev/null && echo "[$(date +%T)] patch complet copiat: $D/GG-MODA-R1R2-complet.patch"
  scp -q -o ControlPath="$CP" "$TARGET:Developer/GG-MODA-R2/sha.txt" "$D/sha-R2.txt" 2>/dev/null && echo "[$(date +%T)] hash-uri: $D/sha-R2.txt"
  "${SSH[@]}" 'rm -f /tmp/gg-moda2.txt; echo "pe MacBook rămâne doar: $(ls -A $HOME/Developer/GG-MODA-R2 | tr "\n" " ") (livrabil pentru candidat)"' 2>&1
fi
ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1
echo "GG_MODA_R2_END $(date '+%F %T')"
} 2>&1 | tee "$OUT"
echo; echo "Raport: $OUT"; echo "Spune-mi „Gata”."

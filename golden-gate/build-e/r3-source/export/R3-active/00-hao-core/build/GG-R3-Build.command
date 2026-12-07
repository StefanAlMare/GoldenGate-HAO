#!/bin/bash
# GG-R3-Build — libhao R3 = hao-runtime e0422273 + reparațiile GG încă necesare + candidații (decizia owner 07.12, E1-3).
# Compilare PRIVATĂ, UNICĂ, pe MacBook. Nimic instalat: /usr/lib/hao, /usr/libexec/hao, macOS, OCLP, PSP, EFI, Cryptex neatinse.
# Rulează pe iMac, lucrează pe MacBook prin SSH. Sursa și seria de patch-uri: GG-R3-UPSTREAM/R3-sursa/SERIES.
#   core = e0422273 + 01 XCRUN-MAIN/DYLD-IMAGE-VERSIONS + 02 MODA R1+R2 (ROUTED-DYLD complet) + 03 AGGSPI-ORDER
#   full = core + 04 UNRESOLVED-DATA + 05 SPAWN-ARMPREF (intră în imaginea finală doar dacă NSURL-R2d / PYSPAWN-R2 trec pe full)
# O singură compilare completă (core), apoi full INCREMENTAL în același arbore (doar runtime.c, spawn_pref.c și dependenții).
# Etape (limite reale; progres cu ora, test de viață 30 s, puls la ~30 s fără linii noi, care nu oprește nimic):
#   pas 0 (≤30 s)    stare; NU pornește dacă rulează altă probă sau o compilare
#   pas 1 (≤3 min)   sursa: sha256 arhivă + patch-uri, aplicare cu dry-run, digest arbore base/core = SERIES
#   pas 2 (≤150 min) libhao core (compilare completă) + hao-r-core (__RESTRICT, rpath priv/core)
#   pas 3 (≤60 min)  04 + 05, digest full = SERIES, libhao full incremental + hao-r-full
#   pas 4 (≤10 min)  contracte: dependențe, exporturi, cele 19 simboluri private cerute identității, UUID;
#                    C + ObjC arm64; ROUTED-DYLD V1/V2/V4 față de oracolul nativ și purtătorul ascuns (core și full)
#   pas 5            livrabile: sha.txt + jurnale pe iMac; pe MacBook rămân ~/Developer/GG-R3/priv (candidații pentru probele
#                    firelor MODA, AGGSPI, NSURL, PYSPAWN) și ~/Developer/GG-R3/arbore (obiectele, pentru recompilare incrementală)
set -u
D="$HOME/Desktop/Golden/GG-R3-UPSTREAM"; S="$D/R3-sursa"; TARGET="${1:-gg-user@192.0.2.10}"; mkdir -p "$D/rapoarte"
STAMP=$(date +%Y%m%d-%H%M%S); OUT="$D/rapoarte/R3-Build-$STAMP.txt"
CP="/tmp/gg-r3-%C"
SSH=(ssh -o ConnectTimeout=30 -o ServerAliveInterval=30 -o ServerAliveCountMax=40 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=300m "$TARGET")
read -r -d '' REMOTE <<'EOF'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
M="$HOME/Developer/GG-R3"
echo "VIATA_R3 $(date '+%F %T') pid $$"
cd "${M:?}" || { echo "STOP: nu pot intra în $M"; echo GG_R3_REMOTE_END; exit 1; }
caffeinate -ims -w $$ &
exec > >(while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done) 2>&1
t(){ perl -e 'my $s=shift; my $p=fork; if(!$p){setpgrp(0,0); exec @ARGV or exit 127} $SIG{ALRM}=sub{kill "KILL",-$p; exit 124}; alarm $s; waitpid $p,0; my $r=$?; exit(($r & 127) ? 128+($r & 127) : $r>>8)' "$@"; }
sig(){ case $1 in 124) echo "TIMEOUT";; 13[0-9]|14[0-9]) echo "semnal $(( $1-128 ))";; *) echo "rc=$1";; esac; }
PASS=0; FAIL=0; INFO=0
ok(){ PASS=$((PASS+1)); echo "PASS  $*"; }; ko(){ FAIL=$((FAIL+1)); echo "FAIL  $*"; }; inf(){ INFO=$((INFO+1)); echo "INFO  $*"; }
fin(){ cd "${M:?}" || exit 1
  for x in $(ls -A); do case "$x" in priv|arbore|sha.txt|make-*.log) ;; *) rm -rf "./${x:?}";; esac; done
  echo; echo "REZULTAT R3-BUILD: PASS=$PASS FAIL=$FAIL INFO=$INFO"; echo "rămâne pe MacBook: $(ls -A | tr '\n' ' ')"; echo GG_R3_REMOTE_END; exit 0; }
stop(){ ko "STOP: $1"; fin; }
lung(){ local lim=$1 desc=$2; shift 2; local s=$(date +%s) m=0; t $lim "$@" & local k=$!
  while kill -0 $k 2>/dev/null; do sleep 5; local e=$(( $(date +%s)-s )); [ $((e/60)) -gt $m ] && { m=$((e/60)); kill -0 $k 2>/dev/null && echo "  $desc: $m min (limită $((lim/60)) min)"; }; done
  wait $k; local r=$?; echo "  $desc: $(sig $r) în $(( $(date +%s)-s )) s"; return $r; }
dig(){ find . -type f ! -path './build/*' -print0 | sort -z | xargs -0 shasum -a 256 | shasum -a 256 | cut -c1-64; }
want(){ awk -v k="$1" '$1=="#" && $2==k {print $3}' "$M/in/SERIES"; }
psha(){ awk -v f="$1" '$1==f {print $2}' "$M/in/SERIES"; }

SDK=$(ls -d /Library/Developer/CommandLineTools/SDKs/MacOSX27*.sdk 2>/dev/null | tail -1); [ -n "$SDK" ] || SDK=$(xcrun --sdk macosx --show-sdk-path 2>/dev/null)
X="$HOME/Developer/GoldenGate-XCRUN-R1"; if [ -x "$X/toolchain/clang" ]; then CC="$X/toolchain/clang"; export PATH="$X/bin:$PATH"; else CC="xcrun --sdk macosx clang"; fi

echo "=== pas 0: stare (≤30 s)"
L0=$(shasum -a 256 /usr/lib/hao/libhao.dylib | cut -d' ' -f1); I0=$(shasum -a 256 /usr/lib/hao/libhao_identity.dylib | cut -d' ' -f1)
echo "snapshot: $(diskutil info / 2>/dev/null | awk -F': *' '/Snapshot UUID/{print $2; exit}'); libhao ${L0:0:16}; identitate ${I0:0:16}; load: $(uptime | sed 's/.*load averages*: *//')"
[ "${L0:0:16}" = dc4bd9346b939bfd ] && ok "libhao instalat = dc4bd934 (90FEAB55)" || inf "libhao instalat ${L0:0:16} (aștept dc4bd934)"
[ "${I0:0:16}" = 0c8c395f7f5b69c2 ] && ok "identitatea instalată = 0c8c395f (conține jumătatea ROUTED-DYLD din 02)" || stop "identitatea instalată ${I0:0:16} ≠ 0c8c395f: perechea ROUTED-DYLD n-ar fi completă"
echo "compilator: $CC; SDK: $SDK"; [ -n "$SDK" ] || stop "lipsește SDK-ul macOS 27"

echo; echo "=== pas 1: sursa (≤3 min)"
cd "$M/in" || stop "lipsește in/"
[ "$(shasum -a 256 hao-runtime-e0422273.tar.gz | cut -d' ' -f1)" = be131f4c53cc6230a53c22d1419fceae5d9004ed7e1096524b2c3c610a3c3683 ] && ok "arhiva e0422273 are sha256 fixat" || stop "arhiva e0422273 nu are sha256 fixat"
for p in 01-XCRUN-MAIN+DYLD-IMAGE-VERSIONS.diff 02-MODA-R1R2-ROUTED-DYLD.patch 03-AGGSPI-ORDER-r1.patch 04-UNRESOLVED-DATA-r1.patch 05-SPAWN-ARMPREF-r1.patch; do
  [ "$(shasum -a 256 "$p" | cut -d' ' -f1)" = "$(psha "$p")" ] || stop "$p nu are sha256 din SERIES"; done; ok "cele 5 patch-uri au sha256 din SERIES"
mkdir -p "$M/arbore" && cd "$M/arbore" && t 100 tar xzf "$M/in/hao-runtime-e0422273.tar.gz" && cd hao-runtime-e0422273 || stop "despachetarea a eșuat"
A="$M/arbore/hao-runtime-e0422273"
[ "$(dig)" = "$(want base)" ] && ok "arbore base = e0422273 (digest SERIES)" || stop "digest base diferit"
for p in 01-XCRUN-MAIN+DYLD-IMAGE-VERSIONS.diff 02-MODA-R1R2-ROUTED-DYLD.patch 03-AGGSPI-ORDER-r1.patch; do
  patch -p1 --dry-run < "$M/in/$p" > "$M/patch.log" 2>&1 || { tail -5 "$M/patch.log"; stop "$p nu se aplică (dry-run)"; }
  patch -p1 -s --no-backup-if-mismatch < "$M/in/$p" || stop "$p a eșuat"; done
[ "$(dig)" = "$(want core)" ] && ok "arbore core = SERIES (01+02+03)" || stop "digest core diferit"
mkdir -p "$M/priv/core" "$M/priv/full"

echo; echo "=== pas 2: libhao core (≤150 min, compilare completă)"
lung 9000 "compilare libhao core" make CC="$CC" B=build HAO_LIBDIR="$M/priv/core" build/libhao.dylib > "$M/make-core.log" 2>&1 || { grep -E 'error' "$M/make-core.log" | head -8 | cut -c1-220; stop "libhao core nu s-a construit"; }
echo "  fișiere compilate: $(grep -c ' -c ' "$M/make-core.log")"
cp build/libhao.dylib "$M/priv/core/libhao.dylib"; cp /usr/lib/hao/libhao_identity.dylib "$M/priv/core/"
lung 1200 "compilare hao-r core" make CC="$CC" B=build HAO_LIBDIR="$M/priv/core" FRONT_LD="-Wl,-rpath,$M/priv/core -Wl,-sectcreate,__RESTRICT,__restrict,/dev/null" build/hao > "$M/make-hao-core.log" 2>&1 || stop "hao-r core nu s-a construit"
cp build/hao "$M/priv/core/hao-r"

echo; echo "=== pas 3: full = core + 04 + 05 (≤60 min, incremental)"
for p in 04-UNRESOLVED-DATA-r1.patch 05-SPAWN-ARMPREF-r1.patch; do
  patch -p1 --dry-run < "$M/in/$p" > "$M/patch.log" 2>&1 || { tail -5 "$M/patch.log"; stop "$p nu se aplică (dry-run)"; }
  patch -p1 -s --no-backup-if-mismatch < "$M/in/$p" || stop "$p a eșuat"; done
[ "$(dig)" = "$(want full)" ] && ok "arbore full = SERIES (core+04+05)" || stop "digest full diferit"
rm -f build/hao build/libhao.dylib
lung 3600 "compilare libhao full" make CC="$CC" B=build HAO_LIBDIR="$M/priv/full" build/libhao.dylib > "$M/make-full.log" 2>&1 || { grep -E 'error' "$M/make-full.log" | head -8 | cut -c1-220; stop "libhao full nu s-a construit"; }
echo "  fișiere recompilate: $(grep -c ' -c ' "$M/make-full.log") ($(grep ' -c ' "$M/make-full.log" | grep -o 'src/[A-Za-z0-9_/]*\.c' | tr '\n' ' ' | cut -c1-200))"
cp build/libhao.dylib "$M/priv/full/libhao.dylib"; cp /usr/lib/hao/libhao_identity.dylib "$M/priv/full/"
lung 1200 "compilare hao-r full" make CC="$CC" B=build HAO_LIBDIR="$M/priv/full" FRONT_LD="-Wl,-rpath,$M/priv/full -Wl,-sectcreate,__RESTRICT,__restrict,/dev/null" build/hao > "$M/make-hao-full.log" 2>&1 || stop "hao-r full nu s-a construit"
cp build/hao "$M/priv/full/hao-r"

echo; echo "=== pas 4: contracte și probe de bază (≤10 min)"
nm -gU /usr/lib/hao/libhao_identity.dylib | awk '{print $3}' > idexp.txt
miss=""; for s in bundle_hooks bundle_hooks2 exec_env exec_env2 image mask_hook method_epoch methods_changed original os_log_internal_v oslog_hook real_sigaction routed_start set_bundle_principal set_image_list set_image_lookup set_symbol_lookup sig_hook vm_gen; do grep -qx "_hao_identity_$s" idexp.txt || miss="$miss $s"; done
[ -z "$miss" ] && ok "identitatea 0c8c395f exportă cele 19 simboluri private cerute de libhao e0422273 (dlsym)" || ko "identității îi lipsesc:$miss"
d0=$(otool -L /usr/lib/hao/libhao.dylib | tail -n +2 | awk '{print $1}' | sort | tr '\n' ' ')
cd "$M" && mkdir -p t && cd t || stop "nu pot crea t/"
printf '#include <stdio.h>\nint main(void){puts("GG-C-OK");return 0;}\n' > c.c; printf '#import <Foundation/Foundation.h>\nint main(void){@autoreleasepool{printf("GG-OBJC %%lu\\n",(unsigned long)@[@1,@2,@3].count);}return 0;}\n' > o.m
printf '#include <stdio.h>\n#include <stdlib.h>\nint main(void){const char*d=getenv("DYLD_LIBRARY_PATH");printf("REZ env=%%s purtator=%%s\\n",d?"DA":"NU",getenv("HAO_ROUTED_DYLD_0")?"VIZIBIL":"ascuns");return 0;}\n' > rx.c
t 180 clang -arch arm64 -isysroot "$SDK" c.c -o c-arm || stop "c-arm"; t 180 clang -arch arm64 -isysroot "$SDK" -fobjc-arc -framework Foundation o.m -o o-arm || stop "o-arm"
for a in x86_64 arm64; do t 180 clang -arch $a -isysroot "$SDK" rx.c -o rx-$a-V1 || stop "rx $a"; cp rx-$a-V1 rx-$a-V2; t 180 clang -arch $a -isysroot "$SDK" rx.c -Wl,-sectcreate,__RESTRICT,__restrict,/dev/null -o rx-$a-V4 || stop "rx V4 $a"
  codesign -s - -f rx-$a-V1 rx-$a-V4 2>/dev/null; codesign -s - -f -o runtime rx-$a-V2 2>/dev/null; done
codesign -s - -f c-arm o-arm 2>/dev/null
for v in core full; do
  N="$M/priv/$v/libhao.dylib"; H="$M/priv/$v/hao-r"; u=$(otool -l "$N" | awk '/LC_UUID/{getline;getline;print $2; exit}')
  echo "--- $v: $(stat -f %z "$N") B, sha256 $(shasum -a 256 "$N" | cut -c1-16), UUID $u"
  d1=$(otool -L "$N" | tail -n +2 | awk '{print $1}' | sort | tr '\n' ' '); [ "$d0" = "$d1" ] && ok "$v: dependențe identice cu dc4bd934" || ko "$v: dependențe diferite [$d1]"
  for s in _hao_cli_main _hao_self_main _hao_cli_routed_start_version _hao_codesig_entitled; do nm -gU "$N" | grep -q " $s\$" || ko "$v: lipsește exportul $s"; done; ok "$v: exporturile contractului (cli, stub, identitate, MODA-R2)"
  [ "$(otool -l "$H" | grep -c __RESTRICT)" -ge 1 ] || ko "$v: hao-r fără __RESTRICT"
  o=$(t 20 "$H" -- "$(pwd -P)/c-arm" 2>&1 | tail -1); [ "$o" = GG-C-OK ] && ok "$v: C arm64" || ko "$v: C arm64: $o"
  o=$(t 30 "$H" -- "$(pwd -P)/o-arm" 2>&1 | tail -1); [ "$o" = "GG-OBJC 3" ] && ok "$v: ObjC/Foundation arm64" || ko "$v: ObjC: $o"
  for w in V1 V2 V4; do
    n=$(t 15 env DYLD_LIBRARY_PATH=/tmp/gg-x ./rx-x86_64-$w 2>&1 | grep REZ | sed 's/REZ //'); f="$(pwd -P)/rx-arm64-$w"
    a=$(t 15 env HAO_ROUTED_PATH="$f" HAO_ROUTED_ARGV0="$f" HAO_ROUTED_DYLD_0=DYLD_LIBRARY_PATH=/tmp/gg-x "$H" -- "$f" 2>&1 | grep REZ | sed 's/REZ //')
    ne=$(echo "$n" | sed -n 's/.*env=\([A-Z]*\).*/\1/p'); ae=$(echo "$a" | sed -n 's/.*env=\([A-Z]*\).*/\1/p')
    if [ -n "$ne" ] && [ "$ne" = "$ae" ] && echo "$a" | grep -q 'purtator=ascuns'; then ok "$v: ROUTED-DYLD $w ca nativul (env=$ae), purtător ascuns"; else ko "$v: ROUTED-DYLD $w: nativ [$n] / R3 [$a]"; fi
  done
  f="$(pwd -P)/rx-arm64-V1"; o=$(t 15 env HAO_ROUTED_PATH=/tmp/alt-fisier HAO_ROUTED_ARGV0="$f" HAO_ROUTED_DYLD_0=DYLD_LIBRARY_PATH=/tmp/gg-x "$H" -- "$f" 2>&1 | grep REZ)
  case "$o" in *env=NU*purtator=ascuns*) ok "$v: purtător legat de alt fișier: ignorat și ascuns";; *) ko "$v: purtător pentru alt fișier: $o";; esac
done
grep -q '"_SFProcessCanShareURL", *"B^v" AUDIT_TOKEN' "$A/src/aggspi_gen.inc" && ok "AGGSPI: rândul corectat e în sursă (proba funcțională: firul Partajează, R1c pe priv/)" || ko "AGGSPI: rândul lipsește"

echo; echo "=== pas 5: livrabile"
cd "$M" || stop "nu pot intra în $M"
{ for v in core full; do V=$(echo $v | tr a-z A-Z); echo "GG_R3_${V}_LIBHAO_SHA256=$(shasum -a 256 priv/$v/libhao.dylib | cut -d' ' -f1)"; echo "GG_R3_${V}_LIBHAO_SIZE=$(stat -f %z priv/$v/libhao.dylib)"
    echo "GG_R3_${V}_LIBHAO_UUID=$(otool -l priv/$v/libhao.dylib | awk '/LC_UUID/{getline;getline;print $2; exit}')"; echo "GG_R3_${V}_HAO_R=Users/gg-user/Developer/GG-R3/priv/$v/hao-r"; done
  echo "GG_R3_IDENTITY_SHA256=$(shasum -a 256 /usr/lib/hao/libhao_identity.dylib | cut -d' ' -f1)"; echo "GG_R3_TREE=Users/gg-user/Developer/GG-R3/arbore/hao-runtime-e0422273 (full; core = full fără 04+05)"; } > sha.txt
sed 's/^/  /' sha.txt
fin
EOF
{
echo "GG_R3_BUILD start $(date '+%F %T')"
for f in SERIES hao-runtime-e0422273.tar.gz 01-XCRUN-MAIN+DYLD-IMAGE-VERSIONS.diff 02-MODA-R1R2-ROUTED-DYLD.patch 03-AGGSPI-ORDER-r1.patch 04-UNRESOLVED-DATA-r1.patch 05-SPAWN-ARMPREF-r1.patch; do [ -f "$S/$f" ] || { echo "STOP: lipsește $S/$f"; exit 1; }; done
busy=$("${SSH[@]}" 'pgrep -f "Developer/GG-(NSURL|PYSPAWN|AGGSPI|MODA|A-SEC|SNAP-DUPA|R3)" | tr "\n" " "; pgrep -x make | tr "\n" " "' 2>/dev/null) || { echo "STOP: MacBook-ul nu răspunde prin SSH"; exit 1; }
[ -z "${busy// /}" ] || { echo "STOP: pe MacBook rulează o probă sau o compilare (pid $busy). N-o întrerup; rulează din nou după ce se termină."; exit 1; }
"${SSH[@]}" 'rm -rf "${HOME:?}/Developer/GG-R3" /tmp/gg-r3.txt; mkdir -p "${HOME:?}/Developer/GG-R3/in"' 2>&1
scp -q -o ControlPath="$CP" "$S"/SERIES "$S"/hao-runtime-e0422273.tar.gz "$S"/0*.diff "$S"/0*.patch "$TARGET:Developer/GG-R3/in/" || { echo "STOP: copierea pe MacBook a eșuat"; exit 1; }
st=$(printf '%s' "$REMOTE" | "${SSH[@]}" 'cat > "$HOME/Developer/GG-R3/m.sh"; nohup bash "$HOME/Developer/GG-R3/m.sh" > /tmp/gg-r3.txt 2>&1 & echo "@@PID $!"' 2>&1)
RP=$(printf '%s\n' "$st" | sed -n 's/^@@PID \([0-9][0-9]*\)$/\1/p' | tail -1); [ -n "$RP" ] || { echo "STOP: pornirea a eșuat: $st"; exit 1; }
echo "[$(date +%T)] pornit pe MacBook (pid $RP); aștept prima linie (maximum 30 s)"
ok=0; for i in 1 2 3 4 5 6; do sleep 5; "${SSH[@]}" 'grep -q "^VIATA_R3" /tmp/gg-r3.txt 2>/dev/null' && { ok=1; break; }; done
[ $ok = 1 ] || { echo "STOP: testul de viață a eșuat"; "${SSH[@]}" "kill -9 $RP 2>/dev/null; head -c 600 /tmp/gg-r3.txt; rm -rf \"\${HOME:?}/Developer/GG-R3\" /tmp/gg-r3.txt"; exit 1; }
echo "[$(date +%T)] test de viață trecut"
n=0; fin=0; last=$(date +%s); lp=$last; t0=$last; pas="(început)"; fail=0
PULS='ps -axo pid=,ppid=,etime=,pcpu=,comm= | awk -v r='"$RP"' '"'"'{pp[$1]=$2; l[$1]=$0} END{for(p in pp){q=p; n=0; while(q!="" && q!=r && n<50){q=pp[q]; n++} if(q==r && p!=r) print l[p]}}'"'"' | awk '"'"'$5 !~ /(bash|sh|sleep|perl|ps|awk|date|sed|grep|tr|cut|wc|cat|tee|caffeinate)$/ {c=$5; sub(/.*\//,"",c); printf "%s %s %s%%; ", c, $3, $4}'"'"'; echo; uptime | sed "s/.*load averages*: *//"'
for i in $(seq 1 4000); do
  sleep 5
  chunk=$("${SSH[@]}" "f=/tmp/gg-r3.txt; c=\$(wc -l < \$f 2>/dev/null | tr -d ' '); c=\${c:-0}; [ \$c -gt $n ] && sed -n \"$((n+1)),\${c}p\" \$f; echo \"@@C \$c\"; kill -0 $RP 2>/dev/null && echo '@@VIU 1' || echo '@@VIU 0'" 2>/dev/null) || { fail=$((fail+1)); [ $fail -ge 6 ] && echo "[$(date +%T)] ATENȚIE: SSH nu răspunde de $((fail*5)) s"; continue; }
  fail=0
  c=$(printf '%s\n' "$chunk" | sed -n 's/^@@C \([0-9][0-9]*\)$/\1/p' | tail -1); [ -n "$c" ] || continue
  new=$(printf '%s\n' "$chunk" | grep -v '^@@' | grep -v '^$'); [ -n "$new" ] && { printf '%s\n' "$new"; pas=$(printf '%s\n' "$new" | tail -1 | sed 's/^\[[0-9:]*\] *//' | cut -c1-90); }
  [ "$c" -gt "$n" ] && { n=$c; last=$(date +%s); lp=$last; }
  printf '%s\n' "$chunk" | grep -q GG_R3_REMOTE_END && { fin=1; break; }
  if printf '%s\n' "$chunk" | grep -q '^@@VIU 0'; then sleep 2; rest=$("${SSH[@]}" "sed -n '$((n+1)),\$p' /tmp/gg-r3.txt" 2>/dev/null); [ -n "$rest" ] && printf '%s\n' "$rest"
    printf '%s\n' "$rest" | grep -q GG_R3_REMOTE_END && { fin=1; break; }; echo "[$(date +%T)] STOP: procesul de pe MacBook nu mai există și n-a ajuns la final"; break; fi
  now=$(date +%s); if [ $((now-last)) -ge 30 ] && [ $((now-lp)) -ge 30 ]; then lp=$now
    pl=$("${SSH[@]}" "$PULS" 2>/dev/null); echo "[$(date +%T)] (puls) $(( (now-last)/60 ))m$(( (now-last)%60 ))s fără linii noi, total $(( (now-t0)/60 )) min | pas: $pas | activ: $(printf '%s\n' "$pl" | sed -n 1p) | load: $(printf '%s\n' "$pl" | sed -n 2p)"; fi
done
[ $fin = 1 ] || echo "ATENȚIE: compilarea n-a terminat normal; ieșirea rămâne pe MacBook în /tmp/gg-r3.txt"
if [ $fin = 1 ]; then
  scp -q -o ControlPath="$CP" "$TARGET:Developer/GG-R3/sha.txt" "$D/sha-R3.txt" 2>/dev/null && echo "[$(date +%T)] hash-uri: $D/sha-R3.txt"
  for l in make-core.log make-full.log make-hao-core.log make-hao-full.log; do scp -q -o ControlPath="$CP" "$TARGET:Developer/GG-R3/$l" "$D/rapoarte/R3-$STAMP-$l" 2>/dev/null; done
  "${SSH[@]}" 'rm -f /tmp/gg-r3.txt; echo "pe MacBook rămâne: $(ls -A $HOME/Developer/GG-R3 | tr "\n" " ")"' 2>&1
fi
ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1
echo "GG_R3_BUILD_END $(date '+%F %T')"
} 2>&1 | tee "$OUT"
echo; echo "Raport: $OUT"; echo "Spune-mi „Gata”."

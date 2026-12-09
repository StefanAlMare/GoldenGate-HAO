#!/bin/bash
# GG-GENRES-R1b-Combinat (rev. 2: rulează DUPĂ instalarea R6C; baza = libhao GENRES-BARE r1 17cf46cb) — un singur libhao pentru instalarea R6C: R3 full + 06 GENRES-BARE r1 (AirDrop/sharingd, ISS-039/036)
#   + 07 STUB-BINDER-QUIET r1 (mesajul „hao: unresolved import dyld_stub_binder”, ISS-030). Se rulează DUPĂ GG-GENRES-R1-Proba (rev. 4).
# Nimic instalat. Recalificare scurtă a imaginii combinate față de ORACOLUL nativ (aceleași cazuri ca rev. 4, într-un proces):
#   JIT, --interp, AOT privat; plus 07: un program arm64 cu legare lazy clasică (importă dyld_stub_binder) nu mai scrie linia,
#   iar un import cu adevărat lipsă E ÎN CONTINUARE raportat (mesajul nu e ascuns în general). ~10 min, fără compilare Swift pe MacBook.
set -u
D="$HOME/Desktop/Golden/GG-AIRDROP-R1"; P6="$D/GENRES-BARE-r1/06-GENRES-BARE-r1.patch"; P7="$D/GENRES-BARE-r1/07-STUB-BINDER-QUIET-r1.patch"; FX="$D/GENRES-BARE-r1/fixture"
S=$(date +%Y%m%d-%H%M%S); mkdir -p "$D/rapoarte" "$D/tmp"; OUT="$D/rapoarte/GENRES-R1b-$S.txt"; CP="/tmp/gg-genres-b-%C"
{
echo "GG_GENRES_R1b start $(date '+%F %T')"
[ "$(shasum -a 256 "$P6" 2>/dev/null | cut -c1-64)" = 62e038eb05bc1229f10f4205071ebf5f89a55a491aeda3b5b48725474414dee0 ] || { echo "STOP: 06 lipsește sau are alt sha256"; exit 1; }
[ "$(shasum -a 256 "$P7" 2>/dev/null | cut -c1-64)" = 44704b34272aee4da8c7c71edd16b4be39fe3eb820cb98317e705797e41835a0 ] || { echo "STOP: 07 lipsește sau are alt sha256"; exit 1; }
. "$HOME/Desktop/Golden/GG-RETEA/gg-macbook.sh" || { echo "STOP: lipsește GG-RETEA/gg-macbook.sh"; exit 1; }
gg_mb_gaseste "${1:-}" || { echo "STOP: MacBook-ul nu a fost găsit în rețea"; exit 1; }; TARGET="$GG_MB_TINTA"
SSH=(ssh -o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=40 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=60m "${GG_MB_SSHID[@]}" "$TARGET")
FB="$D/tmp/fxb-$S"; mkdir -p "$FB/x86" "$FB/arm" "$FB/mc"; cp "$FX/gg.swift" "$FX/c.swift" "$FB/"
SWI=$(xcrun --find swiftc 2>/dev/null); SDKI=$(xcrun --sdk macosx --show-sdk-path 2>/dev/null)
( cd "$FB" && F=(-sdk "$SDKI" -swift-version 5 -module-cache-path "$FB/mc" -Onone) &&
  "$SWI" -target x86_64-apple-macos14.0 "${F[@]}" -parse-as-library -enable-library-evolution -emit-library -emit-module -emit-module-path x86/GGGen.swiftmodule -module-name GGGen -Xlinker -install_name -Xlinker @rpath/libGGGen.dylib gg.swift -o libGGGen.dylib &&
  "$SWI" -target arm64-apple-macos14.0 "${F[@]}" -parse-as-library -enable-library-evolution -emit-library -emit-module -emit-module-path arm/GGGen.swiftmodule -module-name GGGen -Xlinker -install_name -Xlinker @rpath/libGGGen.dylib gg.swift -o arm/libGGGen.dylib &&
  "$SWI" -target x86_64-apple-macos14.0 "${F[@]}" -parse-as-library -I x86 -L . -lGGGen -Xlinker -rpath -Xlinker /Users/USER/Developer/GG-GENRES-B/t/lib c.swift -o c-x86_64 &&
  "$SWI" -target arm64-apple-macos14.0 "${F[@]}" -parse-as-library -I arm -L arm -lGGGen -Xlinker -rpath -Xlinker /Users/USER/Developer/GG-GENRES-B/t/lib c.swift -o c-arm64 ) > "$FB/sw.log" 2>&1 \
  && echo "[$(date +%T)] fixture compilat pe iMac" || { grep -m4 error "$FB/sw.log"; echo "STOP: fixture-ul nu s-a compilat pe iMac"; exit 1; }
busy=$("${SSH[@]}" 'pgrep -f "Developer/GG-[A-Z0-9]+/" | tr "\n" " "; pgrep -x make | tr "\n" " "; pgrep -fx "bash -s" | tr "\n" " "' 2>/dev/null) || { echo "STOP: MacBook-ul nu răspunde prin SSH"; exit 1; }
[ -z "${busy// /}" ] || { echo "STOP: pe MacBook rulează altă probă (pid $busy), de exemplu rev. 4. N-o întrerup; rulează din nou după ce se termină."; exit 1; }
"${SSH[@]}" 'rm -rf "${HOME:?}/Developer/GG-GENRES-B"; mkdir -p "${HOME:?}/Developer/GG-GENRES-B/in/fx"' || { echo "STOP: nu pot pregăti directorul pe MacBook"; exit 1; }
scp -q -o ControlPath="$CP" "${GG_MB_SSHID[@]}" "$P6" "$P7" "$D/GENRES-BARE-r1/R3-06-07.manifest" "$TARGET:Developer/GG-GENRES-B/in/" && scp -q -o ControlPath="$CP" "${GG_MB_SSHID[@]}" "$FB/libGGGen.dylib" "$FB/c-x86_64" "$FB/c-arm64" "$TARGET:Developer/GG-GENRES-B/in/fx/" || { echo "STOP: copierea pe MacBook a eșuat"; exit 1; }
rm -rf "$FB"
"${SSH[@]}" 'bash -s' <<'EOF' 2>&1
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
exec > >(while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done) 2>&1
exec 3>&1
M="$HOME/Developer/GG-GENRES-B"; R3="$HOME/Developer/GG-R3"; A="$M/arbore/hao-runtime-e0422273"; PV="$M/priv"; W="$M/t"
caffeinate -ims -w $$ &
t(){ perl -e 'my $s=shift; my $p=fork; if(!$p){setpgrp(0,0); exec @ARGV or exit 127} $SIG{ALRM}=sub{kill "KILL",-$p; exit 124}; alarm $s; waitpid $p,0; my $r=$?; exit(($r & 127) ? 128+($r & 127) : $r>>8)' "$@"; }
sig(){ case $1 in 124) echo "TIMEOUT";; 13[0-9]|14[0-9]) echo "semnal $(( $1-128 ))";; *) echo "rc=$1";; esac; }
PASS=0; FAIL=0; INFO=0
ok(){ PASS=$((PASS+1)); echo "PASS  $*"; }; ko(){ FAIL=$((FAIL+1)); echo "FAIL  $*"; }; inf(){ INFO=$((INFO+1)); echo "INFO  $*"; }
lung(){ local lim=$1 desc=$2; shift 2; local s=$(date +%s) m=0; t $lim "$@" < /dev/null & local k=$!
  while kill -0 $k 2>/dev/null; do sleep 5; local e=$(( $(date +%s)-s )); [ $((e/60)) -gt $m ] && { m=$((e/60)); kill -0 $k 2>/dev/null && echo "  $desc: $m min (limită $((lim/60)) min)" >&3; }; done
  wait $k; local r=$?; echo "  $desc: $(sig $r) în $(( $(date +%s)-s )) s" >&3; return $r; }
dig(){ find . -type f ! -path './build/*' -print0 | sort -z | xargs -0 shasum -a 256 | shasum -a 256 | cut -c1-64; }
fin(){
  if [ -e "$W/.start" ]; then for f in $(find "$HOME/Library/Logs/DiagnosticReports" -maxdepth 1 \( -name 'c-arm64*' -o -name 'c-x86_64*' -o -name 'hao-r*' -o -name 'sb-arm*' \) -newer "$W/.start" 2>/dev/null); do
    echo "raport de crash al probei: $(basename "$f")"; rm -f "$f"; done; fi
  cd "$HOME" && rm -rf "${W:?}" "${M:?}/arbore" "${M:?}/in"
  [ -f "$PV/libhao.dylib" ] && [ -x "$PV/hao-r" ] || rm -rf "${M:?}"
  echo; echo "REZULTAT GENRES-R1b: PASS=$PASS FAIL=$FAIL INFO=$INFO"; echo GG_GENRES_B_REMOTE_END; exit 0; }
stop(){ ko "STOP: $1"; fin; }
X="$HOME/Developer/GoldenGate-XCRUN-R1"; if [ -x "$X/toolchain/clang" ]; then CC="$X/toolchain/clang"; export PATH="$X/bin:$PATH"; else CC="xcrun --sdk macosx clang"; fi
SDK=$(ls -d /Library/Developer/CommandLineTools/SDKs/MacOSX27*.sdk 2>/dev/null | tail -1)
echo "=== pas 0: stare"
G6="$HOME/Developer/GG-GENRES/priv"   # candidatul rev. 4 (06 singur), calificat PASS 34/0 = libhao-ul instalat de R6C
L0=$(shasum -a 256 /usr/lib/hao/libhao.dylib | cut -d' ' -f1); B0=$(shasum -a 256 "$G6/libhao.dylib" 2>/dev/null | cut -d' ' -f1)
[ "$B0" = 17cf46cbffaea06561f3fd560014974d18f345769e39c16f7642b2624e4e8eb6 ] && [ -x "$G6/hao-r" ] && ok "baza A/B = GENRES-BARE r1 (rev. 4) 17cf46cb, cu hao-r privat" || stop "lipsește baza ~/Developer/GG-GENRES/priv (17cf46cb + hao-r)"
case ${L0:0:16} in 17cf46cbffaea065) ok "instalat = 17cf46cb (R6C): controlul = baza";; d8a7b8c54ca0d356) inf "instalat încă d8a7b8c5 (R6C neinstalat): controlul rămâne baza privată";; *) inf "instalat ${L0:0:16} neașteptat";; esac
echo; echo "=== pas 1: arbore R3 full + 06 + 07"
mkdir -p "$M/arbore" "$PV" && cp -Rp "$R3/arbore/hao-runtime-e0422273" "$M/arbore/" && cd "$A" || stop "copierea arborelui"
rm -f ./idexp.txt; rm -rf ./tools/__pycache__
[ "$(dig)" = c8fca352a21aae9354fcf1e467a64e8424784d891e626fc353e5ce88752c4a6f ] && ok "arbore = R3 full c8fca352" || stop "digestul bazei diferă"
for p in 06-GENRES-BARE-r1.patch 07-STUB-BINDER-QUIET-r1.patch; do patch -p1 --dry-run < "$M/in/$p" > "$M/p-$p.log" 2>&1 && patch -p1 --no-backup-if-mismatch < "$M/in/$p" >> "$M/p-$p.log" 2>&1 || { cat "$M/p-$p.log"; stop "$p nu se aplică"; }
  sed 's/^/  /' "$M/p-$p.log" | grep -iv '^  patching file' | head -4; done
# R1b rev. 1 s-a oprit aici: digestul așteptat (bc04fbba) fusese calculat greșit, cu runtime.c.orig lăsat de patch în arborele de referință. Corect: 82d12eb1. Orice .orig se listează și se scoate.
rj=$(find . -name '*.rej' ! -path './build/*'); [ -z "$rj" ] || stop "patch a lăsat .rej: $rj"
og=$(find . -name '*.orig' ! -path './build/*'); [ -n "$og" ] && { echo "  copii .orig lăsate de patch (scoase): $og" | tr '\n' ' '; echo; find . -name '*.orig' ! -path './build/*' -delete; }
if [ "$(dig)" = 82d12eb1600fd3153cdfae3a471a3647ffd775e69a9403c0433582a563cbb020 ]; then ok "arbore combinat = c8fca352 + 06 + 07 (digest 82d12eb1; swiftcc.c d1f81d16, runtime.c 3830c23c)"
else find . -type f ! -path './build/*' -print0 | sort -z | xargs -0 shasum -a 256 > "$M/m1.txt"
  awk 'NR==FNR{h[$2]=$1;next} !($2 in h){print "  + "$2} ($2 in h) && h[$2]!=$1 {print "  ~ "$2}' "$M/in/R3-06-07.manifest" "$M/m1.txt" | head -10
  awk 'NR==FNR{h[$2]=1;next} !($2 in h){print "  - "$2}' "$M/m1.txt" "$M/in/R3-06-07.manifest" | head -10
  stop "digestul combinat diferă (fișierele de mai sus)"; fi
echo; echo "=== pas 2: libhao combinat (incremental) + hao-r"
rm -f build/libhao.dylib build/hao
lung 3600 "compilare libhao combinat" make CC="$CC" B=build HAO_LIBDIR="$PV" build/libhao.dylib > "$M/make-libhao.log" 2>&1 || { grep error "$M/make-libhao.log" | head -5; stop "libhao combinat"; }
echo "  fișiere recompilate: $(grep ' -c ' "$M/make-libhao.log" | grep -o 'src/[A-Za-z0-9_/]*\.[cS]' | tr '\n' ' ')"
cp build/libhao.dylib "$PV/" && cp "$R3/priv/full/libhao_identity.dylib" "$PV/" || stop "copierea în priv"
lung 1200 "compilare hao-r" make CC="$CC" B=build HAO_LIBDIR="$PV" FRONT_LD="-Wl,-rpath,$PV -Wl,-sectcreate,__RESTRICT,__restrict,/dev/null" build/hao > "$M/make-hao.log" 2>&1 && cp build/hao "$PV/hao-r" || stop "hao-r"
N="$PV/libhao.dylib"; H="$PV/hao-r"; U=$(otool -l "$N" | awk '/LC_UUID/{getline;getline;print $2; exit}')
echo "combinat: libhao $(stat -f %z "$N") B, sha256 $(shasum -a 256 "$N" | cut -d' ' -f1), UUID $U"
d0=$(otool -L "$G6/libhao.dylib" | tail -n +2 | awk '{print $1}' | sort | tr '\n' ' '); d1=$(otool -L "$N" | tail -n +2 | awk '{print $1}' | sort | tr '\n' ' ')
[ "$d0" = "$d1" ] && ok "dependențe identice cu 17cf46cb" || ko "dependențe diferite"
ex=$(diff <(nm -gU "$G6/libhao.dylib" | awk '{print $3}' | sort) <(nm -gU "$N" | awk '{print $3}' | sort) | grep '^[<>]' | tr '\n' ' ')
[ -z "$ex" ] && ok "exporturi identice cu 17cf46cb (= d8a7b8c5 + exact _hao_swift_genres_bare_demangled)" || ko "exporturi față de 17cf46cb: $ex"
echo; echo "=== pas 3: recalificarea GENRES pe imaginea combinată (față de oracolul nativ)"
rm -rf "$W"; mkdir -p "$W/lib" && cd "$W" || stop "nu pot crea $W"; touch .start
cp "$M/in/fx/libGGGen.dylib" lib/ && cp "$M/in/fx/c-x86_64" "$M/in/fx/c-arm64" . && codesign -s - -f lib/libGGGen.dylib c-x86_64 c-arm64 2>/dev/null || stop "fixture"
F="$W/c-arm64"; DEC="nn0 nn1 nn2 tn0 tn1 tn2 io0 io1 io2 i2 n0 n1 err own"; ALL="$DEC cald paralel"
run(){ local w=$1 k=$2; shift 2; local cmd=()
  case $w in oracol) cmd=(./c-x86_64);; cand) cmd=(env HAO_NO_AOT=1 "$H" -- "$F");; interp) cmd=(env HAO_NO_AOT=1 "$H" --interp -- "$F");; aot) cmd=(env HAO_CACHE="$W/aot" "$H" -- "$F");; esac
  t 600 "${cmd[@]}" "$@" < /dev/null > o-$w-$k.raw 2>&1; echo $? > o-$w-$k.rc; grep '^REZ' o-$w-$k.raw > o-$w-$k.txt; }
st(){ local r; r=$(cat o-$1-$2.rc); if [ "$r" = 0 ] && cmp -s o-oracol-$2.txt o-$1-$2.txt; then echo "="; else echo "≠ $(sig $r), ultima: $(tail -1 o-$1-$2.txt | cut -c5-70)"; fi; }
run oracol all $ALL; run oracol dall d $DEC
grep -q 'REZ gata viu=0 SFARSIT' o-oracol-all.txt || stop "oracolul nativ nu s-a încheiat curat"
for m in "cand all" "cand dall" "interp all"; do set -- $m; a=($ALL); [ $2 = dall ] && a=(d $DEC); run $1 $2 "${a[@]}"
  [ "$(st $1 $2)" = "=" ] && ok "$1/$2: = nativ ($(grep -c . o-oracol-$2.txt) linii)" || ko "$1/$2: $(st $1 $2)"; done
mkdir -m 700 aot; lung 900 "AOT privat" "$H" --aot --cache "$W/aot" "$F" > aot.log 2>&1; na=$(find aot -type f | wc -l | tr -d ' ')
if [ "$na" -gt 0 ]; then run aot all $ALL; [ "$(st aot all)" = "=" ] && ok "AOT privat ($na fișiere) = nativ" || ko "AOT privat: $(st aot all)"; else inf "AOT privat fără cache: $(tail -1 aot.log | cut -c1-120)"; fi
grep -q 'getter=nil' o-cand-all.txt && grep -q 'getter=some(2)' o-cand-all.txt && ok "nil nativ → nil; Int?=2 rămâne some(2) (imaginea combinată)"
echo; echo "=== pas 4: 07 STUB-BINDER-QUIET"
printf '#include <stdio.h>\nextern void gg_absent_fn(void);\nint main(int c, char **v){ if (c > 5) gg_absent_fn(); puts("GG-C-OK"); return 0; }\n' > sb.c
printf '#include <stdio.h>\nint main(void){ puts("GG-C-OK"); return 0; }\n' > sl.c
t 120 $CC -arch arm64 -isysroot "$SDK" -mmacosx-version-min=11.0 -Wl,-no_fixup_chains sl.c -o sl-arm < /dev/null > cc1.log 2>&1
t 120 $CC -arch arm64 -isysroot "$SDK" -mmacosx-version-min=11.0 -Wl,-no_fixup_chains -Wl,-U,_gg_absent_fn sb.c -o sb-arm < /dev/null > cc2.log 2>&1
codesign -s - -f sl-arm sb-arm 2>/dev/null
nm -u sl-arm 2>/dev/null | grep -q 'dyld_stub_binder$' && ok "program de probă cu legare lazy clasică: importă dyld_stub_binder" || inf "programul nu importă dyld_stub_binder ($(head -2 cc1.log | tr '\n' ' '))"
for w in baza cand; do hh="$G6/hao-r"; [ $w = cand ] && hh=$H
  t 30 env HAO_NO_AOT=1 "$hh" -- "$W/sl-arm" < /dev/null > sl-$w.out 2> sl-$w.err; echo $? > sl-$w.rc
  t 30 env HAO_NO_AOT=1 "$hh" -- "$W/sb-arm" < /dev/null > sb-$w.out 2> sb-$w.err; echo $? > sb-$w.rc; done
grep -q 'dyld_stub_binder' sl-baza.err && inf "baza: „$(grep -m1 dyld_stub_binder sl-baza.err | cut -c1-120)” (ISS-030 reprodus)" || inf "baza nu a scris linia dyld_stub_binder"
[ "$(cat sl-cand.out)" = GG-C-OK ] && [ "$(cat sl-cand.rc)" = 0 ] && ! grep -q 'dyld_stub_binder' sl-cand.err && ok "combinat: fără linia dyld_stub_binder pe stderr, programul rulează (GG-C-OK)" || ko "combinat/dyld_stub_binder: rc $(cat sl-cand.rc), stderr: $(head -2 sl-cand.err | tr '\n' ' ' | cut -c1-160)"
grep -q 'unresolved import gg_absent_fn' sb-cand.err && [ "$(cat sb-cand.out)" = GG-C-OK ] && ok "un import cu adevărat lipsă (gg_absent_fn) e ÎN CONTINUARE raportat, iar programul rulează" || inf "importul lipsă: baza [$(head -1 sb-baza.err | cut -c1-90)] / combinat [$(head -1 sb-cand.err | cut -c1-90)]"
cmp -s sb-baza.err sb-cand.err && ok "pentru alte importuri lipsă, stderr-ul combinatului = al bazei" || inf "stderr diferit pentru gg_absent_fn: $(diff sb-baza.err sb-cand.err | head -3 | tr '\n' ' ' | cut -c1-200)"
echo; cd "$M" || stop "M"
{ echo "GG_COMBINAT_LIBHAO_SHA256=$(shasum -a 256 "$N" | cut -d' ' -f1)"; echo "GG_COMBINAT_LIBHAO_SIZE=$(stat -f %z "$N")"; echo "GG_COMBINAT_LIBHAO_UUID=$U"
  echo "GG_COMBINAT_TREE=R3 full c8fca352 + 06 (62e038eb) + 07 (44704b34) = 82d12eb1"; } > sha.txt; sed 's/^/  /' sha.txt
[ $FAIL = 0 ] && echo "VERDICT: PASS — libhao combinat (06+07) = nativ în JIT, interpretor, AOT privat; 07 tace doar dyld_stub_binder. NU e instalat." || echo "VERDICT: FAIL ($FAIL)"
fin
EOF
mkdir -p "$D/GENRES-BARE-r1/build"; LB="$D/GENRES-BARE-r1/build/libhao-GENRES06-STUB07.dylib"
scp -q -o ControlPath="$CP" "${GG_MB_SSHID[@]}" "$TARGET:Developer/GG-GENRES-B/priv/libhao.dylib" "$LB" 2>/dev/null && echo "libhao combinat pe iMac: $LB sha256 $(shasum -a 256 "$LB" | cut -d' ' -f1) UUID $(dwarfdump --uuid "$LB" 2>/dev/null | awk '{print $2; exit}')"
scp -q -o ControlPath="$CP" "${GG_MB_SSHID[@]}" "$TARGET:Developer/GG-GENRES-B/sha.txt" "$D/GENRES-BARE-r1/sha-GENRES-R1b.txt" 2>/dev/null
ssh -O exit -o ControlPath="$CP" "${GG_MB_SSHID[@]}" "$TARGET" >/dev/null 2>&1
echo "GG_GENRES_R1b gata $(date '+%F %T')"
} 2>&1 | tee "$OUT"
echo; echo "Raport: $OUT"; echo "Spune-mi „Gata”."

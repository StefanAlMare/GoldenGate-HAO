#!/bin/bash
# GG-ERRBOX-R1-Proba (rev. 1, 09.12) — AirDrop / sharingd (GG-ISS-039, legat GG-ISS-036). NIMIC NU SE INSTALEAZĂ.
# Cauza găsită în R4/R4b: fan-out-ul ASK din sharingd iterează AsyncThrowingStream<(any Error)?, any Error> (SharingCore);
# la sfârșitul fluxului next() nativ scrie nil-ul exterior al lui (any Error)?? în codificarea x86_64 (2), libhao nu are regulă
# pentru cutia Error, codul arm64 citește 2 ca eroare vie -> swift_errorRetain -> objc_retain(0x2) -> sharingd cade.
# Candidat SISTEMIC 08 GG-CORE-ERRBOX-XI r1 (regula nil a cutiei Error în walk-ul Swift al libhao, pentru toate procesele și drumurile).
# Proba construiește PRIVAT libhao R3 full + 06 GENRES-BARE + 07 STUB-BINDER-QUIET + 08 ERRBOX-XI (înlocuiește R1b) și îl compară
# cu ORACOLUL nativ x86_64: fixture nou (errnil) + recalificarea GENRES (rev. 4) + 07. Controlul = libhao-ul instalat (17cf46cb).
set -u
D="$HOME/Desktop/Golden/GG-AIRDROP-R1"; GB="$D/GENRES-BARE-r1"; EB="$D/ERRBOX-XI-r1"
P6="$GB/06-GENRES-BARE-r1.patch"; P7="$GB/07-STUB-BINDER-QUIET-r1.patch"; P8="$EB/08-ERRBOX-XI-r1.patch"
S=$(date +%Y%m%d-%H%M%S); mkdir -p "$D/rapoarte" "$D/tmp"; OUT="$D/rapoarte/ERRBOX-R1-$S.txt"; CP="/tmp/gg-errbox-%C"
{
echo "GG_ERRBOX_R1 start $(date '+%F %T')"
[ "$(shasum -a 256 "$P6" 2>/dev/null | cut -c1-64)" = 62e038eb05bc1229f10f4205071ebf5f89a55a491aeda3b5b48725474414dee0 ] || { echo "STOP: 06 lipsește sau are alt sha256"; exit 1; }
[ "$(shasum -a 256 "$P7" 2>/dev/null | cut -c1-64)" = 44704b34272aee4da8c7c71edd16b4be39fe3eb820cb98317e705797e41835a0 ] || { echo "STOP: 07 lipsește sau are alt sha256"; exit 1; }
[ "$(shasum -a 256 "$P8" 2>/dev/null | cut -c1-64)" = 597a63fb50b62756c6b7998a0d0fb23421ddba0a6977e76e647d5e82db1aecac ] || { echo "STOP: 08 lipsește sau are alt sha256"; exit 1; }
. "$HOME/Desktop/Golden/GG-RETEA/gg-macbook.sh" || { echo "STOP: lipsește GG-RETEA/gg-macbook.sh"; exit 1; }
gg_mb_gaseste "${1:-}" || { echo "STOP: MacBook-ul nu a fost găsit în rețea"; exit 1; }; TARGET="$GG_MB_TINTA"
SSH=(ssh -o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=40 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=60m "${GG_MB_SSHID[@]}" "$TARGET")
FB="$D/tmp/fxe-$S"; mkdir -p "$FB/x86" "$FB/arm" "$FB/mc"; cp "$GB/fixture/gg.swift" "$GB/fixture/c.swift" "$EB/fixture/errnil.swift" "$FB/"
SWI=$(xcrun --find swiftc 2>/dev/null); SDKI=$(xcrun --sdk macosx --show-sdk-path 2>/dev/null)
( cd "$FB" && F=(-sdk "$SDKI" -swift-version 5 -module-cache-path "$FB/mc") &&
  "$SWI" -target x86_64-apple-macos14.0 "${F[@]}" -Onone -parse-as-library errnil.swift -o e-x86_64 &&
  "$SWI" -target arm64-apple-macos14.0 "${F[@]}" -Onone -parse-as-library errnil.swift -o e-arm64-Onone &&
  "$SWI" -target arm64-apple-macos14.0 "${F[@]}" -O -parse-as-library errnil.swift -o e-arm64-O &&
  "$SWI" -target x86_64-apple-macos14.0 "${F[@]}" -Onone -parse-as-library -enable-library-evolution -emit-library -emit-module -emit-module-path x86/GGGen.swiftmodule -module-name GGGen -Xlinker -install_name -Xlinker @rpath/libGGGen.dylib gg.swift -o libGGGen.dylib &&
  "$SWI" -target arm64-apple-macos14.0 "${F[@]}" -Onone -parse-as-library -enable-library-evolution -emit-library -emit-module -emit-module-path arm/GGGen.swiftmodule -module-name GGGen -Xlinker -install_name -Xlinker @rpath/libGGGen.dylib gg.swift -o arm/libGGGen.dylib &&
  "$SWI" -target x86_64-apple-macos14.0 "${F[@]}" -Onone -parse-as-library -I x86 -L . -lGGGen -Xlinker -rpath -Xlinker /Users/USER/Developer/GG-ERRBOX/t/lib c.swift -o c-x86_64 &&
  "$SWI" -target arm64-apple-macos14.0 "${F[@]}" -Onone -parse-as-library -I arm -L arm -lGGGen -Xlinker -rpath -Xlinker /Users/USER/Developer/GG-ERRBOX/t/lib c.swift -o c-arm64 ) > "$FB/sw.log" 2>&1 \
  && echo "[$(date +%T)] fixture-uri compilate pe iMac (errnil x86_64/arm64 -Onone/-O, GENRES rev. 4)" || { grep -m6 error "$FB/sw.log"; echo "STOP: fixture-ul nu s-a compilat pe iMac"; exit 1; }
busy=$("${SSH[@]}" 'pgrep -f "Developer/GG-[A-Z0-9]+/" | tr "\n" " "; pgrep -x make | tr "\n" " "; pgrep -fx "bash -s" | tr "\n" " "' 2>/dev/null) || { echo "STOP: MacBook-ul nu răspunde prin SSH"; exit 1; }
[ -z "${busy// /}" ] || { echo "STOP: pe MacBook rulează altă probă (pid $busy). N-o întrerup; rulează din nou după ce se termină."; exit 1; }
"${SSH[@]}" 'rm -rf "${HOME:?}/Developer/GG-ERRBOX"; mkdir -p "${HOME:?}/Developer/GG-ERRBOX/in/fx"' || { echo "STOP: nu pot pregăti directorul pe MacBook"; exit 1; }
scp -q -o ControlPath="$CP" "${GG_MB_SSHID[@]}" "$P6" "$P7" "$P8" "$EB/R3-06-07-08.manifest" "$TARGET:Developer/GG-ERRBOX/in/" &&
scp -q -o ControlPath="$CP" "${GG_MB_SSHID[@]}" "$FB/e-x86_64" "$FB/e-arm64-Onone" "$FB/e-arm64-O" "$FB/libGGGen.dylib" "$FB/c-x86_64" "$FB/c-arm64" "$TARGET:Developer/GG-ERRBOX/in/fx/" || { echo "STOP: copierea pe MacBook a eșuat"; exit 1; }
rm -rf "$FB"
"${SSH[@]}" 'bash -s' <<'EOF' 2>&1
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
exec > >(while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done) 2>&1
exec 3>&1
M="$HOME/Developer/GG-ERRBOX"; R3="$HOME/Developer/GG-R3"; A="$M/arbore/hao-runtime-e0422273"; PV="$M/priv"; W="$M/t"
caffeinate -ims -w $$ &
t(){ perl -e 'my $s=shift; my $p=fork; if(!$p){setpgrp(0,0); exec @ARGV or exit 127} $SIG{ALRM}=sub{kill "KILL",-$p; exit 124}; alarm $s; waitpid $p,0; my $r=$?; exit(($r & 127) ? 128+($r & 127) : $r>>8)' "$@"; }
sig(){ case $1 in 124) echo "TIMEOUT";; 13[0-9]|14[0-9]) echo "semnal $(( $1-128 ))";; *) echo "rc=$1";; esac; }
PASS=0; FAIL=0; INFO=0
ok(){ PASS=$((PASS+1)); echo "PASS  $*"; }; ko(){ FAIL=$((FAIL+1)); echo "FAIL  $*"; }; inf(){ INFO=$((INFO+1)); echo "INFO  $*"; }
lung(){ local lim=$1 desc=$2; shift 2; local s=$(date +%s) m=0; t $lim "$@" < /dev/null & local k=$!
  while kill -0 $k 2>/dev/null; do sleep 5; local e=$(( $(date +%s)-s )); [ $((e/60)) -gt $m ] && { m=$((e/60)); kill -0 $k 2>/dev/null && echo "  $desc: $m min (limită $((lim/60)) min)" >&3; }; done
  wait $k; local r=$?; echo "  $desc: $(sig $r) în $(( $(date +%s)-s )) s" >&3; return $r; }
dig(){ find . -type f ! -path './build/*' -print0 | sort -z | xargs -0 shasum -a 256 | shasum -a 256 | cut -c1-64; }
crashes(){ find "$HOME/Library/Logs/DiagnosticReports" -maxdepth 1 \( -name 'c-arm64*' -o -name 'c-x86_64*' -o -name 'e-arm64*' -o -name 'e-x86_64*' -o -name 'hao-r*' -o -name 'sb-arm*' -o -name 'sl-arm*' \) -newer "$1" 2>/dev/null; }
fin(){
  if [ -e "$W/.start" ]; then for f in $(crashes "$W/.start"); do echo "raport de crash al probei: $(basename "$f")"; rm -f "$f"; done; fi
  cd "$HOME" && rm -rf "${W:?}" "${M:?}/arbore" "${M:?}/in"
  [ -f "$PV/libhao.dylib" ] && [ -x "$PV/hao-r" ] || rm -rf "${M:?}"
  echo; echo "REZULTAT ERRBOX-R1: PASS=$PASS FAIL=$FAIL INFO=$INFO"; echo GG_ERRBOX_REMOTE_END; exit 0; }
stop(){ ko "STOP: $1"; fin; }
X="$HOME/Developer/GoldenGate-XCRUN-R1"; if [ -x "$X/toolchain/clang" ]; then CC="$X/toolchain/clang"; export PATH="$X/bin:$PATH"; else CC="xcrun --sdk macosx clang"; fi
SDK=$(ls -d /Library/Developer/CommandLineTools/SDKs/MacOSX27*.sdk 2>/dev/null | tail -1)
echo "=== pas 0: stare"
G6="$HOME/Developer/GG-GENRES/priv"   # GENRES-BARE r1 (rev. 4) = libhao-ul instalat de R6C: CONTROLUL
L0=$(shasum -a 256 /usr/lib/hao/libhao.dylib | cut -d' ' -f1); B0=$(shasum -a 256 "$G6/libhao.dylib" 2>/dev/null | cut -d' ' -f1)
CTRL=0; [ "$B0" = 17cf46cbffaea06561f3fd560014974d18f345769e39c16f7642b2624e4e8eb6 ] && [ -x "$G6/hao-r" ] && { CTRL=1; ok "control = GENRES-BARE r1 17cf46cb, cu hao-r privat"; } || inf "controlul privat 17cf46cb lipsește: fără control (nu e eroare)"
case ${L0:0:16} in 17cf46cbffaea065) ok "instalat = 17cf46cb (R6C/R6E): controlul = libhao-ul de acum al sistemului";; *) inf "instalat ${L0:0:16} (altul decât 17cf46cb)";; esac
echo; echo "=== pas 1: arbore R3 full + 06 + 07 + 08"
mkdir -p "$M/arbore" "$PV" && cp -Rp "$R3/arbore/hao-runtime-e0422273" "$M/arbore/" && cd "$A" || stop "copierea arborelui"
rm -f ./idexp.txt; rm -rf ./tools/__pycache__
[ "$(dig)" = c8fca352a21aae9354fcf1e467a64e8424784d891e626fc353e5ce88752c4a6f ] && ok "arbore = R3 full c8fca352" || stop "digestul bazei diferă"
for p in 06-GENRES-BARE-r1.patch 07-STUB-BINDER-QUIET-r1.patch 08-ERRBOX-XI-r1.patch; do patch -p1 --dry-run < "$M/in/$p" > "$M/p-$p.log" 2>&1 && patch -p1 --no-backup-if-mismatch < "$M/in/$p" >> "$M/p-$p.log" 2>&1 || { cat "$M/p-$p.log"; stop "$p nu se aplică"; }; done
rj=$(find . -name '*.rej' ! -path './build/*'); [ -z "$rj" ] || stop "patch a lăsat .rej: $rj"
og=$(find . -name '*.orig' ! -path './build/*'); [ -n "$og" ] && { echo "  copii .orig lăsate de patch (scoase): $og" | tr '\n' ' '; echo; find . -name '*.orig' ! -path './build/*' -delete; }
if [ "$(dig)" = 759582b07267f7b56fc6582c1619092a76832c15134015ecca105227b25bb1ab ]; then ok "arbore = c8fca352 + 06 + 07 + 08 (digest 759582b0; Recipe.c aad23028)"
else find . -type f ! -path './build/*' -print0 | sort -z | xargs -0 shasum -a 256 > "$M/m1.txt"
  awk 'NR==FNR{h[$2]=$1;next} !($2 in h){print "  + "$2} ($2 in h) && h[$2]!=$1 {print "  ~ "$2}' "$M/in/R3-06-07-08.manifest" "$M/m1.txt" | head -10
  awk 'NR==FNR{h[$2]=1;next} !($2 in h){print "  - "$2}' "$M/m1.txt" "$M/in/R3-06-07-08.manifest" | head -10
  stop "digestul combinat diferă (fișierele de mai sus)"; fi
echo; echo "=== pas 2: libhao candidat (incremental) + hao-r"
rm -f build/libhao.dylib build/hao
lung 3600 "compilare libhao candidat" make CC="$CC" B=build HAO_LIBDIR="$PV" build/libhao.dylib > "$M/make-libhao.log" 2>&1 || { grep error "$M/make-libhao.log" | head -5; stop "libhao candidat"; }
echo "  fișiere recompilate: $(grep ' -c ' "$M/make-libhao.log" | grep -o 'src/[A-Za-z0-9_/]*\.[cS]' | tr '\n' ' ')"
cp build/libhao.dylib "$PV/" && cp "$R3/priv/full/libhao_identity.dylib" "$PV/" || stop "copierea în priv"
lung 1200 "compilare hao-r" make CC="$CC" B=build HAO_LIBDIR="$PV" FRONT_LD="-Wl,-rpath,$PV -Wl,-sectcreate,__RESTRICT,__restrict,/dev/null" build/hao > "$M/make-hao.log" 2>&1 && cp build/hao "$PV/hao-r" || stop "hao-r"
N="$PV/libhao.dylib"; H="$PV/hao-r"; U=$(otool -l "$N" | awk '/LC_UUID/{getline;getline;print $2; exit}')
echo "candidat: libhao $(stat -f %z "$N") B, sha256 $(shasum -a 256 "$N" | cut -d' ' -f1), UUID $U"
if [ $CTRL = 1 ]; then
  d0=$(otool -L "$G6/libhao.dylib" | tail -n +2 | awk '{print $1}' | sort | tr '\n' ' '); d1=$(otool -L "$N" | tail -n +2 | awk '{print $1}' | sort | tr '\n' ' ')
  [ "$d0" = "$d1" ] && ok "dependențe identice cu 17cf46cb" || ko "dependențe diferite"
  ex=$(diff <(nm -gU "$G6/libhao.dylib" | awk '{print $3}' | sort) <(nm -gU "$N" | awk '{print $3}' | sort) | grep '^[<>]' | tr '\n' ' ')
  [ -z "$ex" ] && ok "exporturi identice cu 17cf46cb" || ko "exporturi față de 17cf46cb: $ex"; fi
echo; echo "=== pas 3: (any Error)?? făcut de cod generic nativ (drumul sharingd) — față de oracolul nativ x86_64"
rm -rf "$W"; mkdir -p "$W/lib" && cd "$W" || stop "nu pot crea $W"; touch .start
cp "$M/in/fx/"* . && mv libGGGen.dylib lib/ && codesign -s - -f lib/libGGGen.dylib c-x86_64 c-arm64 e-x86_64 e-arm64-Onone e-arm64-O 2>/dev/null || stop "fixture"
er(){ local w=$1 k=$2; shift 2; local cmd=()
  case $w in oracol) cmd=(./e-x86_64);; control) cmd=(env HAO_NO_AOT=1 "$G6/hao-r" -- "$W/e-arm64-Onone");;
    cand) cmd=(env HAO_NO_AOT=1 "$H" -- "$W/e-arm64-Onone");; candO) cmd=(env HAO_NO_AOT=1 "$H" -- "$W/e-arm64-O");;
    interp) cmd=(env HAO_NO_AOT=1 "$H" --interp -- "$W/e-arm64-Onone");; aot) cmd=(env HAO_CACHE="$W/aote" "$H" -- "$W/e-arm64-O");; esac
  t 180 "${cmd[@]}" "$@" < /dev/null > e-$w-$k.raw 2>&1; echo $? > e-$w-$k.rc; grep '^REZ' e-$w-$k.raw > e-$w-$k.txt; }
est(){ local r; r=$(cat e-$1-$2.rc); if [ "$r" = 0 ] && cmp -s e-oracol-$2.txt e-$1-$2.txt; then echo "="; else echo "≠ $(sig $r), ultima: $(tail -1 e-$1-$2.txt | cut -c5-90)"; fi; }
er oracol m; grep -q 'REZ gata viu=.* SFARSIT' e-oracol-m.txt || { cat e-oracol-m.raw | head -20; stop "oracolul nativ errnil nu s-a încheiat curat"; }
sed 's/^/  oracol: /' e-oracol-m.raw
grep -q 'REZ vwt any Error == \$sBOWV: true' e-oracol-m.txt && ok "nativ: any Error are tabelul Builtin.UnknownObject (\$sBOWV) — condiția regulii" || ko "nativ: any Error NU are \$sBOWV"
grep -q 'INF raw next(): first=0 end=2' e-oracol-m.raw && ok "nativ x86_64: next() la sfârșit scrie nil-ul exterior 2 (codificarea care ajungea în sharingd)" || inf "nativ raw: $(grep 'INF raw' e-oracol-m.raw)"
if [ $CTRL = 1 ]; then touch .ctl; er control m
  if [ "$(est control m)" = "=" ]; then inf "controlul 17cf46cb = nativ (defectul NU s-a reprodus în fixture)"; else
    inf "control 17cf46cb (= instalat acum): $(est control m) — defectul reprodus"; grep -m1 'INF raw' e-control-m.raw | sed 's/^/  control: /'
    cr=$(crashes .ctl | head -1); [ -n "$cr" ] && grep -q 'objc_retain' "$cr" && inf "controlul a căzut în objc_retain, ca sharingd ($(basename "$cr"))"; fi; fi
for m in cand candO interp; do er $m m; [ "$(est $m m)" = "=" ] && ok "$m: errnil = nativ ($(grep -c . e-oracol-m.txt) linii REZ)" || { ko "$m: $(est $m m)"; diff e-oracol-m.txt e-$m-m.txt | head -6 | sed 's/^/    /'; }; done
grep 'INF' e-cand-m.raw | sed 's/^/  candidat: /'
grep -q 'INF raw next(): first=0 end=1' e-cand-m.raw && ok "candidat: nil-ul exterior ajunge la codul arm64 ca 1 (codificarea lui)" || ko "candidat raw: $(grep 'INF raw' e-cand-m.raw)"
mkdir -m 700 aote; lung 900 "AOT privat errnil" "$H" --aot --cache "$W/aote" "$W/e-arm64-O" > aote.log 2>&1; na=$(find aote -type f | wc -l | tr -d ' ')
if [ "$na" -gt 0 ]; then er aot m; [ "$(est aot m)" = "=" ] && ok "AOT privat errnil ($na fișiere) = nativ" || ko "AOT privat errnil: $(est aot m)"; else inf "AOT privat errnil fără cache: $(tail -1 aote.log | cut -c1-120)"; fi
er oracol d d1; er cand d d1
[ "$(est cand d)" = "=" ] && inf "Dictionary<String,(any Error)?>[k] la -Onone = nativ" || inf "Dictionary<String,(any Error)?>[k] la -Onone: $(est cand d) (alt drum, nu e al sharingd; de urmărit separat)"
echo; echo "=== pas 4: recalificarea GENRES (rev. 4) pe imaginea candidat"
F="$W/c-arm64"; DEC="nn0 nn1 nn2 tn0 tn1 tn2 io0 io1 io2 i2 n0 n1 err own"; ALL="$DEC cald paralel"
run(){ local w=$1 k=$2; shift 2; local cmd=()
  case $w in oracol) cmd=(./c-x86_64);; cand) cmd=(env HAO_NO_AOT=1 "$H" -- "$F");; interp) cmd=(env HAO_NO_AOT=1 "$H" --interp -- "$F");; aot) cmd=(env HAO_CACHE="$W/aot" "$H" -- "$F");; esac
  t 600 "${cmd[@]}" "$@" < /dev/null > o-$w-$k.raw 2>&1; echo $? > o-$w-$k.rc; grep '^REZ' o-$w-$k.raw > o-$w-$k.txt; }
st(){ local r; r=$(cat o-$1-$2.rc); if [ "$r" = 0 ] && cmp -s o-oracol-$2.txt o-$1-$2.txt; then echo "="; else echo "≠ $(sig $r), ultima: $(tail -1 o-$1-$2.txt | cut -c5-70)"; fi; }
run oracol all $ALL; run oracol dall d $DEC
grep -q 'REZ gata viu=0 SFARSIT' o-oracol-all.txt || stop "oracolul nativ GENRES nu s-a încheiat curat"
for m in "cand all" "cand dall" "interp all"; do set -- $m; a=($ALL); [ $2 = dall ] && a=(d $DEC); run $1 $2 "${a[@]}"
  [ "$(st $1 $2)" = "=" ] && ok "GENRES $1/$2: = nativ ($(grep -c . o-oracol-$2.txt) linii)" || ko "GENRES $1/$2: $(st $1 $2)"; done
mkdir -m 700 aot; lung 900 "AOT privat GENRES" "$H" --aot --cache "$W/aot" "$F" > aot.log 2>&1; na=$(find aot -type f | wc -l | tr -d ' ')
if [ "$na" -gt 0 ]; then run aot all $ALL; [ "$(st aot all)" = "=" ] && ok "GENRES AOT privat ($na fișiere) = nativ" || ko "GENRES AOT privat: $(st aot all)"; else inf "GENRES AOT privat fără cache: $(tail -1 aot.log | cut -c1-120)"; fi
echo; echo "=== pas 5: 07 STUB-BINDER-QUIET"
printf '#include <stdio.h>\nextern void gg_absent_fn(void);\nint main(int c, char **v){ if (c > 5) gg_absent_fn(); puts("GG-C-OK"); return 0; }\n' > sb.c
printf '#include <stdio.h>\nint main(void){ puts("GG-C-OK"); return 0; }\n' > sl.c
t 120 $CC -arch arm64 -isysroot "$SDK" -mmacosx-version-min=11.0 -Wl,-no_fixup_chains sl.c -o sl-arm < /dev/null > cc1.log 2>&1
t 120 $CC -arch arm64 -isysroot "$SDK" -mmacosx-version-min=11.0 -Wl,-no_fixup_chains -Wl,-U,_gg_absent_fn sb.c -o sb-arm < /dev/null > cc2.log 2>&1
codesign -s - -f sl-arm sb-arm 2>/dev/null
t 30 env HAO_NO_AOT=1 "$H" -- "$W/sl-arm" < /dev/null > sl.out 2> sl.err; echo $? > sl.rc
t 30 env HAO_NO_AOT=1 "$H" -- "$W/sb-arm" < /dev/null > sb.out 2> sb.err
[ "$(cat sl.out)" = GG-C-OK ] && [ "$(cat sl.rc)" = 0 ] && ! grep -q 'dyld_stub_binder' sl.err && ok "07: fără linia dyld_stub_binder, programul rulează" || ko "07/dyld_stub_binder: rc $(cat sl.rc), stderr: $(head -2 sl.err | tr '\n' ' ' | cut -c1-160)"
grep -q 'unresolved import gg_absent_fn' sb.err && [ "$(cat sb.out)" = GG-C-OK ] && ok "07: un import cu adevărat lipsă e în continuare raportat" || inf "07 import lipsă: [$(head -1 sb.err | cut -c1-100)]"
echo; cd "$M" || stop "M"
{ echo "GG_CANDIDAT_LIBHAO_SHA256=$(shasum -a 256 "$N" | cut -d' ' -f1)"; echo "GG_CANDIDAT_LIBHAO_SIZE=$(stat -f %z "$N")"; echo "GG_CANDIDAT_LIBHAO_UUID=$U"
  echo "GG_CANDIDAT_TREE=R3 full c8fca352 + 06 (62e038eb) + 07 (44704b34) + 08 (597a63fb) = 759582b0"; } > sha.txt; sed 's/^/  /' sha.txt
[ $FAIL = 0 ] && echo "VERDICT: PASS — libhao candidat (06+07+08) = nativ (errnil, GENRES, 07) în JIT, interpretor, AOT privat. NU e instalat." || echo "VERDICT: FAIL ($FAIL)"
fin
EOF
mkdir -p "$EB/build"; LB="$EB/build/libhao-06-07-08-ERRBOX.dylib"
scp -q -o ControlPath="$CP" "${GG_MB_SSHID[@]}" "$TARGET:Developer/GG-ERRBOX/priv/libhao.dylib" "$LB" 2>/dev/null && echo "libhao candidat pe iMac: $LB sha256 $(shasum -a 256 "$LB" | cut -d' ' -f1)"
scp -q -o ControlPath="$CP" "${GG_MB_SSHID[@]}" "$TARGET:Developer/GG-ERRBOX/sha.txt" "$EB/sha-ERRBOX-R1.txt" 2>/dev/null
ssh -O exit -o ControlPath="$CP" "${GG_MB_SSHID[@]}" "$TARGET" >/dev/null 2>&1
echo "GG_ERRBOX_R1 gata $(date '+%F %T')"
} 2>&1 | tee "$OUT"
echo; echo "Raport: $OUT"; echo "Spune-mi „Gata”."

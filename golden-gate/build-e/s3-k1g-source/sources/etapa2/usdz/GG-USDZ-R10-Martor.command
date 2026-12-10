#!/bin/bash
# GG-USDZ-R10 martor diferențial (09.12, GG-ISS-032, mandatul GG-USDZ-INITIALIZATION-R8 §4–§7, §10) — PROBĂ PRIVATĂ, NIMIC INSTALAT.
# /usr/lib/hao, /usr/libexec/hao, Cryptex, macOS, OCLP, PSP, EFI neatinse. MacBook prin SSH, fără sudo, o singură parolă.
# Pe MacBook se lucrează doar în ~/Developer/GG-USDZR10 (șters la final; datele rămân pe iMac). Durată ~15–20 min.
# R9 r2 (19:06): 15 r2 a citit 12 imagini cu TLV fără nicio oprire, dar martorul r1 nu a atins OpenUSD oaspete: ajungea la el
# prin dlopen/dlsym, iar sub HAO dlopen-ul unui cod oaspete a dat copia NATIVĂ x86_64 a libusd_ms (refuzul punții la
# FindByName, căderea în TfGetCurrentScopeDescriptionStack nativ) și „no such file” pentru CoreUSDEdit. B și C identice.
# R10 schimbă doar martorul (r2): OpenUSD se leagă prin comenzile de încărcare, exact drumul lui Preview (libusd_ms legat
# direct, CoreUSDEdit legat slab). HAO, patch-urile și 15 r2 rămân cele din R9.
#   1  același arbore ca r7/R9 (S2fT, digest ca8333e9) compilat de două ori: B = S2fT, C = S2fT + 15 r2 (sha verificate).
#   2  mediul privat = oglinda completă a /usr/lib/hao instalat (R6E), doar libhao.dylib înlocuit cu B sau C.
#   3  martorul r2: felia x86_64 nativă (oracol) și felia arm64 sub hao-r cu B și cu C; tlv-packed, tlv-classic, init.
#   4  DOAR dacă martorul cu C = oracolul nativ: Preview cu cubul USDZ (GG-MBP91-R49/gg-cub.usdz) sub hao-r + C, 120 s
#      (Preview se deschide o dată pe ecranul MacBook-ului). Fereastră? Cădere? Copii native OpenUSD?
# Linia de verdict: GG_USDZ_R10=<martor>; Preview=<FEREASTRA|VIU-FARA-FEREASTRA|CADE|BLOCAT|NERULAT> ; ultima: GG_USDZ_R10_END.
set -u
G="$HOME/Desktop/Golden"; D="$G/GG-ETAPA2"; U="$D/usdz"; S=$(date +%Y%m%d-%H%M%S); OUT="$U/r10-$S"; mkdir -p "$OUT"
P6="$G/GG-AIRDROP-R1/GENRES-BARE-r1/06-GENRES-BARE-r1.patch"; P7="$G/GG-AIRDROP-R1/GENRES-BARE-r1/07-STUB-BINDER-QUIET-r1.patch"
P8="$D/libhao/08-CXXSTR-VEC-r1.patch"; P9="$D/libhao/09-CXX-TYPEINFO-r1.patch"; P10="$D/libhao/10-USD-GUEST-r4.patch"; P11="$D/libhao/11-SWIFT-LAYOUT-STATE-r1.patch"; P12="$D/libhao/12-OBJC-DATA-MASK-r1.patch"; P13="$D/libhao/13-DYLD-IMAGE-NOTIFY-r1.patch"; P14="$D/libhao/14-OBJC-BATCH-PREPARE-r1.patch"; PT="$U/T-GUEST-STIVA-r1.patch"
P15="$D/libhao/15-DSC-TLV-TEMPLATE-r2.patch"; PS="$U/gg_dsc_sym.py"; PM="$U/r10/gg_usd_martor.cpp"
CUB="$G/GG-MBP91-R49/gg-cub.usdz"; WIN="$G/GG-MBP91-R49/gg-win.c"
CUE=/System/Library/PrivateFrameworks/CoreUSDEdit.framework/Versions/A/CoreUSDEdit; LUSD=/usr/lib/usd/libusd_ms.dylib; CP="/tmp/gg-usdzr10-%C"
ts(){ while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done; }
{
echo "GG_USDZ_R10 start $(date '+%F %T')"
for f in "$P6" "$P7" "$P8" "$P9" "$P10" "$P11" "$P12" "$P13" "$P14" "$PT" "$P15" "$PS" "$PM" "$CUB" "$WIN"; do [ -f "$f" ] || { echo "STOP: lipsește $f"; exit 1; }; done
pin(){ [ "$(shasum -a 256 "$1" | cut -c1-8)" = "$2" ] || { echo "STOP: $1 nu are sha256 $2…"; exit 1; }; }
pin "$P6" 62e038eb; pin "$P7" 44704b34; pin "$P8" 14ca3a53; pin "$P9" d5cf2fdd; pin "$P10" 1e4488cd; pin "$P11" 56a6c236; pin "$P12" cedcc836; pin "$P13" 4a451966; pin "$P14" 063f1b6f; pin "$PT" 78895fc9
pin "$P15" f24f92db; pin "$PS" 459023f0; pin "$PM" a0bba5fd
echo "=== martorul OpenUSD r2: compilat pe iMac, felia arm64 (oaspete) și x86_64 (nativ), legat ca Preview (fără dlopen)"
B="$OUT/b"; mkdir -p "$B"
xcrun clang++ -arch arm64 -arch x86_64 -std=c++17 -dynamiclib -DGG_CIOT_USD -install_name "$LUSD" -o "$B/libusd_ms.dylib" "$PM" 2> "$B/g.log" && \
xcrun clang++ -arch arm64 -arch x86_64 -std=c++17 -dynamiclib -DGG_CIOT_CUE -install_name "$CUE" -o "$B/CoreUSDEdit" "$PM" 2>> "$B/g.log" || { tail -6 "$B/g.log"; echo "STOP: cioturile de legare"; exit 1; }
for a in arm64 x86_64; do
  xcrun clang++ -arch $a -std=c++17 -O1 -Wall "$PM" "$B/libusd_ms.dylib" -Wl,-weak_library,"$B/CoreUSDEdit" -o "$B/martor-$a" 2> "$B/g-$a.log" && codesign -f -s - "$B/martor-$a" > /dev/null 2>&1 || { tail -6 "$B/g-$a.log"; echo "STOP: martorul $a nu se compilează pe iMac"; exit 1; }
  lu=$(otool -l "$B/martor-$a" | grep -A2 -E 'cmd LC_LOAD_DYLIB$' | grep -c "name $LUSD "); lc=$(otool -l "$B/martor-$a" | grep -A2 'cmd LC_LOAD_WEAK_DYLIB' | grep -c "name $CUE "); dl=$(nm -u "$B/martor-$a" | grep -c -E '^_dl(open|sym)$')
  echo "  martor-$a sha $(shasum -a 256 "$B/martor-$a" | cut -c1-8) | libusd_ms legat direct: $lu | CoreUSDEdit legat slab: $lc | dlopen/dlsym: $dl"
  [ "$lu" = 1 ] && [ "$lc" = 1 ] && [ "$dl" = 0 ] || { echo "STOP: martorul $a nu e legat ca Preview"; exit 1; }
done
xcrun clang -arch x86_64 -O1 "$WIN" -framework CoreGraphics -framework CoreFoundation -o "$B/gg-win" 2>"$B/g-win.log" && codesign -f -s - "$B/gg-win" >/dev/null 2>&1 || { tail -4 "$B/g-win.log"; echo "STOP: gg-win"; exit 1; }
. "$G/GG-RETEA/gg-macbook.sh" || { echo "STOP: lipsește GG-RETEA/gg-macbook.sh"; exit 1; }
gg_mb_gaseste "${1:-}" || { echo "STOP: MacBook-ul nu a fost găsit în rețea"; exit 1; }; TARGET="$GG_MB_TINTA"
SSH=(ssh -o ControlPath="$CP" -o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=40 "${GG_MB_SSHID[@]}" "$TARGET")
SCP=(scp -q -o ControlPath="$CP" "${GG_MB_SSHID[@]}")
echo "=== conexiune MacBook (singura parolă)"
ssh -o ControlMaster=yes -o ControlPath="$CP" -o ControlPersist=90m -o ConnectTimeout=30 "${GG_MB_SSHID[@]}" -fN "$TARGET" || { echo "STOP: SSH"; exit 1; }
busy=$("${SSH[@]}" 'pgrep -f "Developer/GG-[A-Z0-9]+[-/]" | tr "\n" " "; pgrep -x make | tr "\n" " "' 2>/dev/null)
[ -z "${busy// /}" ] || { echo "STOP: pe MacBook rulează altă probă sau o compilare (pid $busy). N-o întrerup; rulează din nou după ce se termină."; ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1; exit 1; }
"${SSH[@]}" 'rm -rf "${HOME:?}/Developer/GG-USDZR10"; mkdir -p "${HOME:?}/Developer/GG-USDZR10/in"' && \
"${SCP[@]}" "$P6" "$P7" "$P8" "$P9" "$P10" "$P11" "$P12" "$P13" "$P14" "$PT" "$P15" "$PS" "$CUB" "$B/gg-win" "$B/martor-arm64" "$B/martor-x86_64" "$TARGET:Developer/GG-USDZR10/in/" || { echo "STOP: copierea pe MacBook"; exit 1; }
echo "  (dacă martorul trece, Preview se deschide pe ecranul MacBook-ului o dată, cel mult ~2 min)"
perl -e 'alarm 5400; exec @ARGV' "${SSH[@]}" 'bash -s' <<'REMOTE'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
exec 3>&1
M="$HOME/Developer/GG-USDZR10"; PB=/System/Applications/Preview.app/Contents/MacOS/Preview; R3="$HOME/Developer/GG-R3"; A="$M/arbore/hao-runtime-e0422273"; PV="$M/priv"; W="$M/t"; KP="$M/keep"
PY=/opt/local/bin/python3.14; DR="$HOME/Library/Logs/DiagnosticReports"; HL=/usr/lib/hao
caffeinate -ims -w $$ &
t(){ perl -e 'my $s=shift; my $p=fork; if(!$p){setpgrp(0,0); exec @ARGV or exit 127} $SIG{ALRM}=sub{kill "KILL",-$p; exit 124}; alarm $s; waitpid $p,0; my $r=$?; exit(($r & 127) ? 128+($r & 127) : $r>>8)' "$@"; }
sig(){ case $1 in 0) echo "rc=0";; 124) echo "TIMEOUT";; 134) echo "SIGABRT";; 13[0-9]|14[0-9]) echo "semnal $(( $1-128 ))";; *) echo "rc=$1";; esac; }
lung(){ local lim=$1 desc=$2; shift 2; local s=$(date +%s) m=0; t $lim "$@" < /dev/null & local k=$!
  while kill -0 $k 2>/dev/null; do sleep 5; local e=$(( $(date +%s)-s )); [ $((e/60)) -gt $m ] && { m=$((e/60)); kill -0 $k 2>/dev/null && echo "  [$(date +%T)] $desc: $m min (limită $((lim/60)) min)" >&3; }; done
  wait $k; local r=$?; echo "  $desc: $(sig $r) în $(( $(date +%s)-s )) s" >&3; return $r; }
dig(){ find . -type f ! -path './build/*' -print0 | sort -z | xargs -0 shasum -a 256 | shasum -a 256 | cut -c1-64; }
VERDICT=""
fin(){ pkill -f "$M/" 2>/dev/null; cd "$HOME" && rm -rf "${W:?}" "${M:?}/arbore" "${M:?}/in" "${M:?}/priv"
  echo "GG_USDZ_R10=${VERDICT:-NEDETERMINAT}"; echo "GG_USDZ_R10_REMOTE_END"; exit 0; }
stop(){ echo "  STOP: $1"; VERDICT="OPRIT ($1)"; fin; }
ipsum(){ "$PY" -I - "$1" <<'PYX' 2>&1 | cut -c1-240
import json, sys
p = sys.argv[1]
raw = open(p, encoding='utf-8', errors='replace').read()
nl = raw.find('\n')
try:
    hdr = json.loads(raw[:nl]); b = json.loads(raw[nl + 1:])
except Exception as e:
    print('    (raport ilizibil:', e, ')'); sys.exit(0)
ex = b.get('exception', {}); print('    excepție', ex.get('type'), ex.get('signal'), ex.get('subtype'))
te = b.get('termination', {}); print('    terminare', te.get('indicator'), te.get('reasons'))
imgs = b.get('usedImages', []); th = b.get('threads', []); ft = b.get('faultingThread', 0)
if ft < len(th):
    for fr in th[ft].get('frames', [])[:8]:
        ii = fr.get('imageIndex'); im = imgs[ii] if isinstance(ii, int) and ii < len(imgs) else {}
        print('      %s +0x%x %s' % (im.get('name') or str(im.get('path', '?')).split('/')[-1], fr.get('imageOffset', 0), fr.get('symbol', '')))
PYX
}
mkdir -p "$KP" "$W" "$PV"
C=""; for c in /System/Cryptexes/OS/System/Library/dyld/dyld_shared_cache_arm64e /System/Volumes/Preboot/Cryptexes/OS/System/Library/dyld/dyld_shared_cache_arm64e /System/Library/dyld/dyld_shared_cache_arm64e; do [ -r "$c" ] && { C=$c; break; }; done
[ -n "$C" ] || stop "cache-ul arm64e nu e lizibil în niciuna din cele 3 căi ale HAO"
echo "  (recensământul TLV al cache-ului: PASS în R9 18:57, 113 imagini, 0 respinse; cache-ul e același, nu se repetă)"
echo "=== 1: arborele r7 (S2fT), apoi B = S2fT și C = S2fT + 15 r2 (singura diferență; aceleași ca în R9)"
[ -d "$R3/arbore/hao-runtime-e0422273" ] || stop "lipsește arborele R3 (~/Developer/GG-R3/arbore)"
mkdir -p "$M/arbore" && cp -Rp "$R3/arbore/hao-runtime-e0422273" "$M/arbore/" && cd "$A" || stop "copierea arborelui"
rm -f ./idexp.txt; rm -rf ./tools/__pycache__
[ "$(dig)" = c8fca352a21aae9354fcf1e467a64e8424784d891e626fc353e5ce88752c4a6f ] || stop "digestul bazei R3 diferă"
ap(){ patch -p1 --dry-run < "$M/in/$1" > "$M/p-$1.log" 2>&1 && patch -p1 --no-backup-if-mismatch < "$M/in/$1" >> "$M/p-$1.log" 2>&1 || { cat "$M/p-$1.log"; stop "$1 nu se aplică"; }; find . -name '*.orig' ! -path './build/*' -delete; }
for p in 06-GENRES-BARE-r1.patch 07-STUB-BINDER-QUIET-r1.patch 08-CXXSTR-VEC-r1.patch 09-CXX-TYPEINFO-r1.patch 10-USD-GUEST-r4.patch 11-SWIFT-LAYOUT-STATE-r1.patch 12-OBJC-DATA-MASK-r1.patch 13-DYLD-IMAGE-NOTIFY-r1.patch 14-OBJC-BATCH-PREPARE-r1.patch T-GUEST-STIVA-r1.patch; do ap $p; done
[ "$(dig)" = ca8333e96d2a3e457c2cf4b8153df93da3e85b08b19770ad1c736c92251cc468 ] && echo "  PASS arborele S2fT (ca r7): digest ca8333e9" || stop "digestul arborelui S2fT diferă de r7"
X="$HOME/Developer/GoldenGate-XCRUN-R1"; if [ -x "$X/toolchain/clang" ]; then CC="$X/toolchain/clang"; export PATH="$X/bin:$PATH"; else CC="xcrun --sdk macosx clang"; fi
rm -f build/libhao.dylib build/hao
lung 3600 "compilare libhao B (S2fT)" make CC="$CC" B=build HAO_LIBDIR="$PV" build/libhao.dylib > "$M/make-B.log" 2>&1 || { grep -E 'error' "$M/make-B.log" | head -8; stop "libhao B nu se compilează"; }
cp build/libhao.dylib "$M/libhao-B.dylib" && cp build/libhao.dylib "$PV/libhao.dylib" || stop "copierea B"
lung 1200 "compilare hao-r" make CC="$CC" B=build HAO_LIBDIR="$PV" FRONT_LD="-Wl,-rpath,$PV -Wl,-sectcreate,__RESTRICT,__restrict,/dev/null" build/hao > "$M/make-hao.log" 2>&1 && cp build/hao "$M/hao-r" || stop "hao-r"
ap 15-DSC-TLV-TEMPLATE-r2.patch
[ "$(shasum -a 256 src/dsc.c | cut -c1-64)" = d215441572fd394f0a780addce14845317ef5604eddb8146911fc99ef0e7806a ] && [ "$(shasum -a 256 src/interpose.c | cut -c1-64)" = a687fa2c3b2da14aefb221577b4af21d3b3b631283bafdc0e8a41866d9873063 ] && echo "  PASS S2fT+15: dsc.c și interpose.c identice cu cele verificate offline; digest $(dig | cut -c1-8)" || stop "dsc.c/interpose.c după 15 diferă de cele verificate"
lung 3600 "compilare libhao C (S2fT+15, incremental)" make CC="$CC" B=build HAO_LIBDIR="$PV" build/libhao.dylib > "$M/make-C.log" 2>&1 || { grep -E 'error' "$M/make-C.log" | head -8; stop "libhao C nu se compilează"; }
echo "  avertismente în dsc.c/interpose.c (C): $(grep -c -E '(dsc|interpose)\.c:[0-9]+:[0-9]+: warning' "$M/make-C.log")"
cp build/libhao.dylib "$M/libhao-C.dylib" || stop "copierea C"
SB=$(shasum -a 256 "$M/libhao-B.dylib" | cut -c1-64); SC=$(shasum -a 256 "$M/libhao-C.dylib" | cut -c1-64)
echo "  libhao B: sha $SB uuid $(dwarfdump --uuid "$M/libhao-B.dylib" 2>/dev/null | awk '{print $2; exit}') (R9 și r7: 6d185d85…; $([ "${SB:0:8}" = 6d185d85 ] && echo identic || echo 'diferă: calea HAO_LIBDIR a probei'))"
echo "  libhao C: sha $SC uuid $(dwarfdump --uuid "$M/libhao-C.dylib" 2>/dev/null | awk '{print $2; exit}') (R9: 89b97f0c…; $([ "${SC:0:8}" = 89b97f0c ] && echo identic || echo 'diferă: calea HAO_LIBDIR a probei'))"
[ "$SB" != "$SC" ] || stop "B și C sunt identice (15 nu s-a compilat)"
strings -a "$M/libhao-C.dylib" | grep -q 'names nothing in the template' && strings -a "$M/libhao-C.dylib" | grep -q 'thread-local template that spans segments' && ! strings -a "$M/libhao-B.dylib" | grep -q 'names nothing in the template' && echo "  PASS 15 e doar în C" || stop "15 lipsește din C sau apare în B"
cp "$M/libhao-C.dylib" "$KP/libhao-S2fT15.dylib"   # artefact de probă, doar în keep/
echo "=== 2: mediul privat = oglinda /usr/lib/hao instalat (R6E), doar libhao.dylib înlocuit"
cp -Rp "$HL/." "$PV/" 2>"$M/cp.log" || { cat "$M/cp.log"; stop "copierea /usr/lib/hao în priv"; }
dif=0; n=0; while IFS= read -r f; do r=${f#$HL/}; [ "$r" = libhao.dylib ] && continue; n=$((n+1))
  [ "$(shasum -a 256 "$f" | cut -c1-64)" = "$(shasum -a 256 "$PV/$r" 2>/dev/null | cut -c1-64)" ] || { dif=$((dif+1)); echo "  DIFERĂ: $r"; }; done < <(find "$HL" -type f | sort)
[ $dif = 0 ] && echo "  PASS $n fișiere din /usr/lib/hao identice în priv (fără libhao.dylib): $(cd "$PV" && ls | tr '\n' ' ')" || stop "oglinda priv diferă de /usr/lib/hao"
chmod -R go-w "$PV"; cp "$M/hao-r" "$W/hao-r"; H="$W/hao-r"
cp "$M/in/martor-arm64" "$M/in/martor-x86_64" "$W/" && chmod +x "$W/martor-arm64" "$W/martor-x86_64" || stop "copierea martorului"
mkdir -p "$W/q" && cp "$M/in/gg-cub.usdz" "$W/q/GG-cub.usdz" && cp "$M/in/gg-win" "$W/gg-win" && chmod +x "$W/gg-win" || stop "copierea cubului și a gg-win"
echo "=== 3: martorul OpenUSD minimal r2, legat ca Preview (comenzi de încărcare, fără dlopen): nativ (oracol) | oaspete B (fără 15) | oaspete C (cu 15); fără Preview, fără Metal"
# o rulare: $1 eticheta, $2 testul, $3 nativ|B|C
run1(){ local n=$1 tst=$2 mode=$3 s pid e=0 rc lim=180 held=0 T
  if [ $mode != nativ ]; then cp "$M/libhao-$mode.dylib" "$PV/libhao.dylib"; local want=$SB; [ $mode = C ] && want=$SC
    [ "$(shasum -a 256 "$PV/libhao.dylib" | cut -c1-64)" = "$want" ] || stop "libhao $mode în priv"; fi
  s=$(date +%s); T=$(date '+%F %T'); touch "$W/.s-$n"; sleep 1
  if [ $mode = nativ ]; then "$W/martor-x86_64" "$tst" < /dev/null > "$KP/$n.out" 2> "$KP/$n.err" &
  else env HAO_NO_AOT=1 HAO_VERBOSE=1 GG_MARTOR_HOLD=$([ "$n" = C-init ] && echo 8 || echo 0) "$H" -- "$W/martor-arm64" "$tst" < /dev/null > "$KP/$n.out" 2> "$KP/$n.err" & fi
  pid=$!
  while [ $e -lt $lim ] && kill -0 $pid 2>/dev/null; do sleep 2; e=$(( $(date +%s)-s ))
    if [ $held = 0 ] && grep -q '^GG_M HOLD' "$KP/$n.out" 2>/dev/null; then held=1
      t 60 vmmap -w $pid < /dev/null 2>/dev/null | grep -E "$HL/|$PV/|/hao-r" | awk '{print $NF}' | sort | uniq -c > "$KP/$n.vmmap.txt"; fi; done
  kill -0 $pid 2>/dev/null && { kill -9 $pid 2>/dev/null; wait $pid 2>/dev/null; rc="TIMEOUT la $lim s"; } || { wait $pid; rc="$(sig $?) după $e s"; }
  local fin_=$(grep -m1 -o '^GG_M END .*' "$KP/$n.out" | awk '{print $4}')
  eval "R_${n//-/_}=\"${fin_:-NIMIC}\""
  echo "  [$n] $rc | rezultat: ${fin_:-niciun rezultat (procesul nu a ajuns la capăt)}"
  grep -E '^GG_M (packed|classic|init FindByName|NA|legat)' "$KP/$n.out" | cut -c1-230 | sed 's/^/      /'
  if [ $mode != nativ ]; then local E="$KP/$n.err"
    echo "      TLV (15): $(grep -E 'thread-local variables: [0-9]+ descriptors' "$E" | grep -E '/libusd_ms\.dylib:|/CoreUSDEdit:' | sed -E 's#.*/([^/:]+): thread-local variables: ([0-9]+) descriptors \(([0-9]+) cache-optimized\).*#\1=\2(\3 optimizați)#' | tr '\n' ' ')| imagini cu TLV citite: $(grep -c 'thread-local variables: [0-9]* descriptors' "$E") | oprite de 15: $(grep -c 'names nothing in the template' "$E")"
    echo "      libusd_ms din cache-ul arm64e: $(grep -c 'mapped /usr/lib/usd/libusd_ms.dylib from the arm64e shared cache' "$E") | lumea USD: $(grep -m1 -o 'hao: USD world: [a-z]*' "$E" | awk '{print $4}') | copii native OpenUSD după decizie: $(grep -c 'USD world: NATIVE copy of' "$E"), înainte: $(grep -c 'before the decision' "$E") | „[libArch]”: $(grep -c 'libArch\]' "$E") „TfDiagnosticType”: $(grep -c TfDiagnosticType "$E")"
    grep -E 'guest dylib not loaded|hao-refusal|REFUSED call' "$E" | head -3 | cut -c1-220 | sed 's/^/      ATENȚIE /'
    if grep -q 'host fault sig=' "$E"; then
      t 300 "$PY" -I "$M/in/gg_dsc_sym.py" "$C" "$E" "$KP/$n.stiva.txt" < /dev/null > /dev/null 2>&1
      grep -E 'host fault sig=|^  g#[0-9]+ ' "$KP/$n.stiva.txt" 2>/dev/null | head -6 | cut -c1-220 | sed 's/^/      cădere: /'; fi
  fi
  case "$rc" in rc=0*|rc=2*|TIMEOUT*) ;; *) local w=0 f=""
    while [ $w -lt 60 ] && [ -z "$f" ]; do sleep 5; w=$((w+5)); f=$(grep -l -E "\"pid\" *: *$pid[^0-9]" $(find "$DR" -maxdepth 1 -name '*.ips' -newer "$W/.s-$n" 2>/dev/null) /dev/null 2>/dev/null | head -1); done
    [ -n "$f" ] && { echo "      .ips $(basename "$f")"; ipsum "$f"; cp "$f" "$KP/"; } || echo "      .ips: niciunul în 60 s";; esac
  [ "$n" = C-init ] && t 90 log show --start "$T" --style compact --predicate "processID == $pid" < /dev/null 2>/dev/null | grep -E 'GG_E_|hao-refusal' > "$KP/$n.jurnal.txt"
  [ "$n" = C-init ] && { echo "      Kepler în mediul privat: $(grep -m1 -o 'GG_E_KEPLER [A-Z]*.*' "$KP/$n.jurnal.txt" | cut -c1-160 || true)"
    echo "      module HAO încărcate (vmmap în timpul pauzei de 8 s):"; sed 's/^/        /' "$KP/$n.vmmap.txt" 2>/dev/null | head -12
    echo "      din /usr/lib/hao instalat (trebuie 0): $(grep -c "$HL/" "$KP/$n.vmmap.txt" 2>/dev/null)"; }
  return 0; }
for tst in tlv-packed tlv-classic init; do
  echo "--- test $tst"
  run1 "N-$tst" $tst nativ; run1 "B-$tst" $tst B; run1 "C-$tst" $tst C
done
norm(){ grep -E "^GG_M ($2)" "$KP/$1.out" 2>/dev/null | sed -E 's/0x[0-9a-f]+/P/g'; }
EQ_CL=$([ -n "$(norm N-tlv-classic classic)" ] && [ "$(norm N-tlv-classic classic)" = "$(norm C-tlv-classic classic)" ] && echo da || echo NU)
EQ_IN=$([ -n "$(norm N-init 'init FindByName')" ] && [ "$(norm N-init 'init FindByName')" = "$(norm C-init 'init FindByName')" ] && echo da || echo NU)
echo "=== verdictul martorului"
echo "  nativ:  packed=$R_N_tlv_packed classic=$R_N_tlv_classic init=$R_N_init"
echo "  B (fără 15): packed=$R_B_tlv_packed classic=$R_B_tlv_classic init=$R_B_init"
echo "  C (cu 15):   packed=$R_C_tlv_packed classic=$R_C_tlv_classic init=$R_C_init"
echo "  C = nativ: classic $EQ_CL, init $EQ_IN"
DUPC=$(cat "$KP"/C-*.err 2>/dev/null | grep -c 'USD world: NATIVE copy of'); STOPC=$(cat "$KP"/C-*.err 2>/dev/null | grep -c 'names nothing in the template')
NATL=$(cat "$KP"/C-*.out 2>/dev/null | grep -c -E '^GG_M legat .* 0x7ff')
echo "  C: copii native OpenUSD după decizie $DUPC | funcții OpenUSD legate la cod nativ (0x7ff…) $NATL | opriri 15: $STOPC"
if [ "$R_C_tlv_packed" = PASS ] && [ "$R_C_tlv_classic" = PASS ] && [ "$R_C_init" = PASS ] && [ "$R_N_tlv_classic" = PASS ] && [ "$R_N_init" = PASS ] && [ $EQ_CL = da ] && [ $EQ_IN = da ] && [ "$DUPC" = 0 ] && [ "$NATL" = 0 ] && [ "$STOPC" = 0 ]; then
  if [ "$R_B_tlv_classic" != PASS ] && [ "$R_B_init" != PASS ]; then VM="PASS (15 închide frontiera: B cade, C = nativ; packed B=$R_B_tlv_packed C=PASS)"
  else VM="PASS-FARA-FRONTIERA (C = nativ, dar B nu a căzut: classic=$R_B_tlv_classic init=$R_B_init)"; fi
else VM="FAIL (C: packed=$R_C_tlv_packed classic=$R_C_tlv_classic init=$R_C_init; C=nativ classic $EQ_CL init $EQ_IN; copii native $DUPC; legate nativ $NATL; opriri 15: $STOPC)"; fi
echo "  martor: $VM"
VERDICT="$VM; Preview=NERULAT (martorul nu a trecut)"
case "$VM" in PASS*) ;; *) fin;; esac
echo "=== 4: Preview + cubul USDZ sub hao-r + libhao C (S2fT + 15 r2), 120 s, mediul privat; nimic instalat"
cp "$M/libhao-C.dylib" "$PV/libhao.dylib" && [ "$(shasum -a 256 "$PV/libhao.dylib" | cut -c1-64)" = "$SC" ] || stop "libhao C în priv pentru Preview"
s=$(date +%s); T=$(date '+%F %T'); touch "$W/.s-pv"; sleep 1
env HAO_NO_AOT=1 HAO_VERBOSE=1 HAO_BRIDGE_STATS=1 "$H" -- "$PB" "$W/q/GG-cub.usdz" < /dev/null > "$KP/pv-C.out" 2> "$KP/pv-C.err" &
pid=$!; e=0
while [ $e -lt 120 ] && kill -0 $pid 2>/dev/null; do sleep 5; e=$(( $(date +%s)-s )); done
VIU=0; kill -0 $pid 2>/dev/null && VIU=1
WINS=$("$W/gg-win" 2>/dev/null | grep " pid=$pid " | head -3 | sed 's/^WIN //' | tr '\n' ';')
[ $VIU = 1 ] && t 40 sample $pid 1 -file "$KP/sample-pv-C.txt" < /dev/null > /dev/null 2>&1
kill $pid 2>/dev/null; sleep 2; kill -9 $pid 2>/dev/null; wait $pid 2>/dev/null; rc=$?
[ $VIU = 1 ] && RCP="în viață la $e s (oprit de probă)" || RCP="$(sig $rc) după $e s"
E="$KP/pv-C.err"
echo "  [Preview C] pid $pid: $RCP | ferestre: ${WINS:-niciuna} | stderr $(wc -l < "$E" | tr -d ' ') linii"
t 60 log show --start "$T" --style compact --predicate "processID == $pid" < /dev/null 2>/dev/null | grep -v -E '^(Timestamp|Filtering)' > "$KP/jurnal-pv-C.txt"
echo "    jurnal unificat: $(grep -c . "$KP/jurnal-pv-C.txt") linii, refuzuri HAO: $(grep -c 'hao-refusal' "$KP/jurnal-pv-C.txt")"
echo "    lumea USD: $(grep -m1 -o 'hao: USD world: .*' "$E" | cut -c1-200 || true)"
echo "    TLV (15): $(grep -E 'thread-local variables: [0-9]+ descriptors' "$E" | grep -E '/libusd_ms\.dylib:|/CoreUSDEdit:' | sed -E 's#.*/([^/:]+): thread-local variables: ([0-9]+) descriptors \(([0-9]+) cache-optimized\).*#\1=\2(\3 optimizați)#' | tr '\n' ' ')| imagini cu TLV citite: $(grep -c 'thread-local variables: [0-9]* descriptors' "$E") | oprite de 15: $(grep -c 'names nothing in the template' "$E")"
echo "    imagini USD pe cod oaspete: $(grep -c 'hao: USD closure: .* runs as guest code' "$E") | copii native după decizie: $(grep -c 'USD world: NATIVE copy of' "$E") (punte 16:46: 62, toate din AppKit nativ → WritingTools) | clase ObjC duble: $(grep -c 'is implemented in both' "$E")"
echo "    OpenUSD: „[libArch]” $(grep -c 'libArch\]' "$E") | „TfDiagnosticType” $(grep -c TfDiagnosticType "$E") | importuri refuzate de punte: $(grep -E 'bridge: REFUSED call' "$E" | sed 's/.*REFUSED call to //' | awk '{print $1}' | sort -u | grep -c .)"
grep -E 'guest dylib not loaded|bridge: REFUSED call|hao-refusal' "$E" | head -3 | cut -c1-240 | sed 's/^/    ATENȚIE /'
if grep -q 'host fault sig=' "$E"; then
  t 300 "$PY" -I "$M/in/gg_dsc_sym.py" "$C" "$E" "$KP/stiva-pv-C.txt" < /dev/null > /dev/null 2>&1
  echo "    cadrele oaspete la cădere (numite din cache-ul arm64e): $(head -1 "$KP/stiva-pv-C.txt" 2>/dev/null)"
  grep -E 'host fault sig=|^  g#[0-9]+ ' "$KP/stiva-pv-C.txt" 2>/dev/null | head -16 | cut -c1-240 | sed 's/^/    /'
fi
if [ $VIU = 0 ]; then w=0; f=""
  while [ $w -lt 60 ] && [ -z "$f" ]; do sleep 5; w=$((w+5)); f=$(grep -l -E "\"pid\" *: *$pid[^0-9]" $(find "$DR" -maxdepth 1 -name '*.ips' -newer "$W/.s-pv" 2>/dev/null) /dev/null 2>/dev/null | head -1); done
  [ -n "$f" ] && { echo "    .ips $(basename "$f") (după $w s)"; ipsum "$f"; cp "$f" "$KP/"; } || echo "    .ips: niciunul în 60 s"
fi
grep -v -E '^hao: (dsc|type names|bind|load|guest|C\+\+|libc|USD)|^ *#[0-9]+ |^GG_' "$E" | grep -v '^[[:space:]]*$' | tail -10 | cut -c1-220 | sed 's/^/    stderr: /'
NB=$(grep -c -E '^hao: (dsc bind|lazy-loaded|mapped) ' "$E"); BLOC=""
if [ $VIU = 1 ] && [ -z "$WINS" ] && [ -f "$KP/sample-pv-C.txt" ]; then
  echo "    firul principal (sample, primele cadre):"
  awk '/^Call graph:/{f=1;next} f&&/^ *[0-9]+ Thread_/{n++} f&&n==1' "$KP/sample-pv-C.txt" | head -20 | sed -E 's/^ +//; s/^[+!:| ]+//' | cut -c1-150 | sed 's/^/      /'
  awk '/^Call graph:/{f=1;next} f&&/^ *[0-9]+ Thread_/{n++} f&&n==1' "$KP/sample-pv-C.txt" | grep -q -E 'hao_load_main_image|load_image ' && [ "$NB" -lt 3 ] && BLOC=1
fi
if [ -n "$BLOC" ]; then VP="BLOCAT (Preview nu termină încărcarea imaginilor în 120 s)"
elif [ $VIU = 1 ] && [ -n "$WINS" ]; then VP="FEREASTRA (Preview ține fereastra cu cubul 120 s sub libhao C)"
elif [ $VIU = 1 ]; then VP="VIU-FARA-FEREASTRA (Preview trăiește 120 s, fără fereastră)"
else why=$(grep -m1 -o -E 'REFUSED call to [^ ]+|call to unresolved import [^ ]+|guest dylib not loaded: .{0,120}' "$E" | cut -c1-200); VP="CADE ($RCP${why:+; $why})"; fi
echo "  Preview: $VP"
VERDICT="$VM; Preview=$VP"
fin
REMOTE
mkdir -p "$OUT" && "${SCP[@]}" -r "$TARGET:Developer/GG-USDZR10/keep" "$OUT/" 2>/dev/null && echo "  date pe iMac: $OUT/keep ($(ls "$OUT/keep" 2>/dev/null | wc -l | tr -d ' ') fișiere)" || echo "  INFO datele nu au venit pe iMac"
"${SSH[@]}" 'rm -rf "${HOME:?}/Developer/GG-USDZR10"; [ -e "$HOME/Developer/GG-USDZR10" ] && echo "ATENȚIE: a rămas GG-USDZR10" || echo "ZERO LEFTOVERS"'
ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1
echo "GG_USDZ_R10_END $(date '+%F %T')"
} 2>&1 | ts | tee "$OUT/raport.txt"
echo; echo "Raport: $OUT/raport.txt"; grep -m1 -o 'GG_USDZ_R10=.*' "$OUT/raport.txt"

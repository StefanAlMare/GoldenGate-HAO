#!/bin/bash
# GG-USDZ-R12 (09.12, GG-ISS-032/055, mandatul GG-USDZ-INITIALIZATION-R8 §6, §18) — PROBĂ PRIVATĂ, NIMIC INSTALAT.
# /usr/lib/hao, /usr/libexec/hao, Cryptex, macOS, OCLP, PSP, EFI neatinse. MacBook prin SSH, fără sudo, o singură parolă.
# Pe MacBook se lucrează doar în ~/Developer/GG-USDZR12 (șters la final; datele rămân pe iMac). Durată ~10–15 min.
# R11 (20:27): 16 r1 închide frontiera dlopen (martor PASS), Preview ajunge la randare și cade la 56 s: abort în malloc sub
# -[MTKView draw]. Cauza: SpatialPreviewServices (oaspete) deschide cu dlopen o imagine din lumea RealityKit printr-o cale scrisă
# altfel decât numele ei de instalare; 16 r1 compară căile literă cu literă și o trimite tăcut la dyld nativ, care încarcă 17 copii
# NATIVE ale unor imagini deja rezidente ca oaspete (RealityKit, RealityIO, USDKit, CoreRE, USDObjCKit, CoreOC…).
# Reparația, sistemică: patch 16 r2 (src/dsc.c + src/runtime.c): o imagine din cache = o singură cale, oricum ar fi scrisă (alias din
# tabel, legături simbolice rezolvate pe disc, formele scurte ale framework-ului), în tot încărcătorul (load_cache_image, hao_dsc_has,
# dlopen-ul oaspete); sub HAO_VERBOSE, orice cale din cache lăsată la dyld nativ e scrisă cu motivul.
#   0  tabelul cache-ului arm64e: conține formele scurte (alias)? (doar citire, informativ: explică drumul din R11)
#   1  arborele S2fT + 15 r2 + 16 r1 → C (= C din R11); 16 r1 scos, 16 r2 pus → D (singura diferență; sha-urile verificate).
#   2  mediul privat = oglinda completă a /usr/lib/hao instalat (R6E), doar libhao.dylib înlocuit cu C sau D.
#   3  martorul r4: testul alias: nativ (oracol) | C | D; plus testul dlopen din R11 pe D (16 r2 nu trebuie să strice nimic din r1).
#   4  DOAR dacă martorul D trece: Preview cu cubul USDZ sub hao-r + D, 120 s (HAO_CRASH_TRACE=1: la abort, pc/lr oaspete).
# Linia de verdict: GG_USDZ_R12=<martor>; Preview=<FEREASTRA|VIU-FARA-FEREASTRA|CADE|BLOCAT|NERULAT> ; ultima: GG_USDZ_R12_END.
set -u
G="$HOME/Desktop/Golden"; D="$G/GG-ETAPA2"; U="$D/usdz"; S=$(date +%Y%m%d-%H%M%S); OUT="$U/r12-$S"; mkdir -p "$OUT"
P6="$G/GG-AIRDROP-R1/GENRES-BARE-r1/06-GENRES-BARE-r1.patch"; P7="$G/GG-AIRDROP-R1/GENRES-BARE-r1/07-STUB-BINDER-QUIET-r1.patch"
P8="$D/libhao/08-CXXSTR-VEC-r1.patch"; P9="$D/libhao/09-CXX-TYPEINFO-r1.patch"; P10="$D/libhao/10-USD-GUEST-r4.patch"; P11="$D/libhao/11-SWIFT-LAYOUT-STATE-r1.patch"; P12="$D/libhao/12-OBJC-DATA-MASK-r1.patch"; P13="$D/libhao/13-DYLD-IMAGE-NOTIFY-r1.patch"; P14="$D/libhao/14-OBJC-BATCH-PREPARE-r1.patch"; PT="$U/T-GUEST-STIVA-r1.patch"
P15="$D/libhao/15-DSC-TLV-TEMPLATE-r2.patch"; P16="$D/libhao/16-GUEST-DLOPEN-PLACEMENT-r1.patch"; P16B="$D/libhao/16-GUEST-DLOPEN-PLACEMENT-r2.patch"; PS="$U/gg_dsc_sym.py"; PM="$U/r12/gg_usd_martor.cpp"
CUB="$G/GG-MBP91-R49/gg-cub.usdz"; WIN="$G/GG-MBP91-R49/gg-win.c"
CUE=/System/Library/PrivateFrameworks/CoreUSDEdit.framework/Versions/A/CoreUSDEdit; LUSD=/usr/lib/usd/libusd_ms.dylib; CP="/tmp/gg-usdzr12-%C"
ts(){ while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done; }
{
echo "GG_USDZ_R12 start $(date '+%F %T')"
for f in "$P6" "$P7" "$P8" "$P9" "$P10" "$P11" "$P12" "$P13" "$P14" "$PT" "$P15" "$P16" "$P16B" "$PS" "$PM" "$CUB" "$WIN"; do [ -f "$f" ] || { echo "STOP: lipsește $f"; exit 1; }; done
pin(){ [ "$(shasum -a 256 "$1" | cut -c1-8)" = "$2" ] || { echo "STOP: $1 nu are sha256 $2…"; exit 1; }; }
pin "$P6" 62e038eb; pin "$P7" 44704b34; pin "$P8" 14ca3a53; pin "$P9" d5cf2fdd; pin "$P10" 1e4488cd; pin "$P11" 56a6c236; pin "$P12" cedcc836; pin "$P13" 4a451966; pin "$P14" 063f1b6f; pin "$PT" 78895fc9
pin "$P15" f24f92db; pin "$P16" dea1c193; pin "$P16B" 1d8d7acc; pin "$PS" 459023f0; pin "$PM" 3e9e3cb9
echo "=== martorul OpenUSD r4: compilat pe iMac, felia arm64 (oaspete) și x86_64 (nativ), legat ca Preview + testele dlopen și alias"
B="$OUT/b"; mkdir -p "$B"
xcrun clang++ -arch arm64 -arch x86_64 -std=c++17 -dynamiclib -DGG_CIOT_USD -install_name "$LUSD" -o "$B/libusd_ms.dylib" "$PM" 2> "$B/g.log" && \
xcrun clang++ -arch arm64 -arch x86_64 -std=c++17 -dynamiclib -DGG_CIOT_CUE -install_name "$CUE" -o "$B/CoreUSDEdit" "$PM" 2>> "$B/g.log" || { tail -6 "$B/g.log"; echo "STOP: cioturile de legare"; exit 1; }
for a in arm64 x86_64; do
  xcrun clang++ -arch $a -std=c++17 -O1 -Wall "$PM" "$B/libusd_ms.dylib" -Wl,-weak_library,"$B/CoreUSDEdit" -o "$B/martor-$a" 2> "$B/g-$a.log" && codesign -f -s - "$B/martor-$a" > /dev/null 2>&1 || { tail -6 "$B/g-$a.log"; echo "STOP: martorul $a nu se compilează pe iMac"; exit 1; }
  lu=$(otool -l "$B/martor-$a" | grep -A2 -E 'cmd LC_LOAD_DYLIB$' | grep -c "name $LUSD "); lc=$(otool -l "$B/martor-$a" | grep -A2 'cmd LC_LOAD_WEAK_DYLIB' | grep -c "name $CUE "); dl=$(nm -u "$B/martor-$a" | grep -c -E '^_dl(open|sym)$')
  echo "  martor-$a sha $(shasum -a 256 "$B/martor-$a" | cut -c1-8) | libusd_ms legat direct: $lu | CoreUSDEdit legat slab: $lc | dlopen/dlsym (testul dlopen): $dl"
  [ "$lu" = 1 ] && [ "$lc" = 1 ] && [ "$dl" = 2 ] || { echo "STOP: martorul $a nu e legat ca Preview"; exit 1; }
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
"${SSH[@]}" 'rm -rf "${HOME:?}/Developer/GG-USDZR12"; mkdir -p "${HOME:?}/Developer/GG-USDZR12/in"' && \
"${SCP[@]}" "$P6" "$P7" "$P8" "$P9" "$P10" "$P11" "$P12" "$P13" "$P14" "$PT" "$P15" "$P16" "$P16B" "$PS" "$CUB" "$B/gg-win" "$B/martor-arm64" "$B/martor-x86_64" "$TARGET:Developer/GG-USDZR12/in/" || { echo "STOP: copierea pe MacBook"; exit 1; }
echo "  (dacă martorul trece, Preview se deschide pe ecranul MacBook-ului o dată, cel mult ~2 min)"
perl -e 'alarm 5400; exec @ARGV' "${SSH[@]}" 'bash -s' <<'REMOTE'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
exec 3>&1
M="$HOME/Developer/GG-USDZR12"; PB=/System/Applications/Preview.app/Contents/MacOS/Preview; R3="$HOME/Developer/GG-R3"; A="$M/arbore/hao-runtime-e0422273"; PV="$M/priv"; W="$M/t"; KP="$M/keep"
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
  echo "GG_USDZ_R12=${VERDICT:-NEDETERMINAT}"; echo "GG_USDZ_R12_REMOTE_END"; exit 0; }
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
echo "  (recensământul TLV: PASS în R9 18:57; 15 r2 dovedit în R10 19:31; 16 r1 dovedit în R11 20:26; nu se repetă)"
echo "=== 0: tabelul imaginilor din cache-ul arm64e: conține formele scurte? (doar citire)"
"$PY" -I - "$C" <<'PYT' 2>&1 | cut -c1-220 | sed 's/^/  /'
import struct, sys
f = open(sys.argv[1], 'rb'); h = f.read(0x200)
io, ic = struct.unpack_from('<II', h, 0x1c0)
if not ic: io, ic = struct.unpack_from('<II', h, 0x18)
f.seek(io); t = f.read(32 * ic); paths = {}; addrs = set()
for k in range(ic):
    a, _, _, po, _ = struct.unpack_from('<QQQII', t, 32 * k)
    f.seek(po); p = f.read(512).split(b'\0', 1)[0].decode('utf-8', 'replace'); paths[p] = a; addrs.add(a)
print('imagini în tabel: %d, adrese distincte: %d (intrări alias: %d)' % (ic, len(addrs), ic - len(addrs)))
for x, d in (('RealityKit', 'Frameworks'), ('_USDKit_RealityKit', 'Frameworks'), ('ModelIO', 'Frameworks'), ('CoreUSDEdit', 'PrivateFrameworks')):
    b = '/System/Library/%s/%s.framework/' % (d, x)
    print('%s: Versions/A %s | forma scurtă %s | Versions/Current %s' % (x, 'da' if b + 'Versions/A/' + x in paths else 'nu',
          'da' if b + x in paths else 'NU', 'da' if b + 'Versions/Current/' + x in paths else 'NU'))
PYT
for x in RealityKit _USDKit_RealityKit ModelIO; do l=/System/Library/Frameworks/$x.framework; echo "  pe disc $x: $( [ -L "$l/$x" ] && echo "$x -> $(readlink "$l/$x")" || echo "fără legătura $x"); $( [ -L "$l/Versions/Current" ] && echo "Current -> $(readlink "$l/Versions/Current")" || echo "fără Versions/Current")"; done
echo "=== 1: arborele S2fT + 15 r2 + 16 r1 → C (= C din R11), apoi 16 r1 → 16 r2 → D (singura diferență)"
[ -d "$R3/arbore/hao-runtime-e0422273" ] || stop "lipsește arborele R3 (~/Developer/GG-R3/arbore)"
mkdir -p "$M/arbore" && cp -Rp "$R3/arbore/hao-runtime-e0422273" "$M/arbore/" && cd "$A" || stop "copierea arborelui"
rm -f ./idexp.txt; rm -rf ./tools/__pycache__
[ "$(dig)" = c8fca352a21aae9354fcf1e467a64e8424784d891e626fc353e5ce88752c4a6f ] || stop "digestul bazei R3 diferă"
ap(){ patch -p1 --dry-run < "$M/in/$1" > "$M/p-$1.log" 2>&1 && patch -p1 --no-backup-if-mismatch < "$M/in/$1" >> "$M/p-$1.log" 2>&1 || { cat "$M/p-$1.log"; stop "$1 nu se aplică"; }; find . -name '*.orig' ! -path './build/*' -delete; }
for p in 06-GENRES-BARE-r1.patch 07-STUB-BINDER-QUIET-r1.patch 08-CXXSTR-VEC-r1.patch 09-CXX-TYPEINFO-r1.patch 10-USD-GUEST-r4.patch 11-SWIFT-LAYOUT-STATE-r1.patch 12-OBJC-DATA-MASK-r1.patch 13-DYLD-IMAGE-NOTIFY-r1.patch 14-OBJC-BATCH-PREPARE-r1.patch T-GUEST-STIVA-r1.patch; do ap $p; done
[ "$(dig)" = ca8333e96d2a3e457c2cf4b8153df93da3e85b08b19770ad1c736c92251cc468 ] && echo "  PASS arborele S2fT (ca r7): digest ca8333e9" || stop "digestul arborelui S2fT diferă de r7"
ap 15-DSC-TLV-TEMPLATE-r2.patch
[ "$(shasum -a 256 src/dsc.c | cut -c1-64)" = d215441572fd394f0a780addce14845317ef5604eddb8146911fc99ef0e7806a ] && [ "$(shasum -a 256 src/interpose.c | cut -c1-64)" = a687fa2c3b2da14aefb221577b4af21d3b3b631283bafdc0e8a41866d9873063 ] && echo "  PASS S2fT+15: dsc.c și interpose.c identice cu cele verificate offline" || stop "dsc.c/interpose.c după 15 diferă"
ap 16-GUEST-DLOPEN-PLACEMENT-r1.patch
[ "$(shasum -a 256 src/runtime.c | cut -c1-64)" = 607acf481e636c135a949d717fbbe1feb8d365e113ae60eb6332a62e68205852 ] && echo "  PASS S2fT+15+16 r1: runtime.c identic cu cel din R11" || stop "runtime.c după 16 r1 diferă de R11"
X="$HOME/Developer/GoldenGate-XCRUN-R1"; if [ -x "$X/toolchain/clang" ]; then CC="$X/toolchain/clang"; export PATH="$X/bin:$PATH"; else CC="xcrun --sdk macosx clang"; fi
rm -f build/libhao.dylib build/hao
lung 3600 "compilare libhao C (S2fT+15+16 r1)" make CC="$CC" B=build HAO_LIBDIR="$PV" build/libhao.dylib > "$M/make-C.log" 2>&1 || { grep -E 'error' "$M/make-C.log" | head -8; stop "libhao C nu se compilează"; }
cp build/libhao.dylib "$M/libhao-C.dylib" && cp build/libhao.dylib "$PV/libhao.dylib" || stop "copierea C"
lung 1200 "compilare hao-r" make CC="$CC" B=build HAO_LIBDIR="$PV" FRONT_LD="-Wl,-rpath,$PV -Wl,-sectcreate,__RESTRICT,__restrict,/dev/null" build/hao > "$M/make-hao.log" 2>&1 && cp build/hao "$M/hao-r" || stop "hao-r"
patch -p1 -R --dry-run < "$M/in/16-GUEST-DLOPEN-PLACEMENT-r1.patch" > "$M/p-16r.log" 2>&1 && patch -p1 -R --no-backup-if-mismatch < "$M/in/16-GUEST-DLOPEN-PLACEMENT-r1.patch" >> "$M/p-16r.log" 2>&1 || { cat "$M/p-16r.log"; stop "16 r1 nu se scoate"; }
find . -name '*.orig' ! -path './build/*' -delete
ap 16-GUEST-DLOPEN-PLACEMENT-r2.patch
[ "$(shasum -a 256 src/runtime.c | cut -c1-64)" = cac316da1aa69e6f69ffd4a45d703cda55d845d56ebba249fbcc90a1bdabc348 ] && [ "$(shasum -a 256 src/dsc.c | cut -c1-64)" = c70d9469bb8f016e01fae4e5d70e17e50f36b24e39fdb8e6962e0767dd585050 ] && echo "  PASS S2fT+15+16 r2: runtime.c și dsc.c identice cu cele verificate offline" || stop "runtime.c/dsc.c după 16 r2 diferă de cele verificate"
lung 3600 "compilare libhao D (S2fT+15+16 r2, incremental)" make CC="$CC" B=build HAO_LIBDIR="$PV" build/libhao.dylib > "$M/make-D.log" 2>&1 || { grep -E 'error' "$M/make-D.log" | head -8; stop "libhao D nu se compilează"; }
echo "  avertismente în runtime.c/dsc.c: D $(grep -c -E '(runtime|dsc)\.c:[0-9]+:[0-9]+: warning' "$M/make-D.log"), C $(grep -c -E '(runtime|dsc)\.c:[0-9]+:[0-9]+: warning' "$M/make-C.log")"
cp build/libhao.dylib "$M/libhao-D.dylib" || stop "copierea D"
SC=$(shasum -a 256 "$M/libhao-C.dylib" | cut -c1-64); SD=$(shasum -a 256 "$M/libhao-D.dylib" | cut -c1-64)
echo "  libhao C: sha $SC uuid $(dwarfdump --uuid "$M/libhao-C.dylib" 2>/dev/null | awk '{print $2; exit}') (C din R11: 868b37f8…; $([ "${SC:0:8}" = 868b37f8 ] && echo identic || echo 'diferă'))"
echo "  libhao D: sha $SD uuid $(dwarfdump --uuid "$M/libhao-D.dylib" 2>/dev/null | awk '{print $2; exit}')"
[ "$SC" != "$SD" ] || stop "C și D sunt identice (16 r2 nu s-a compilat)"
strings -a "$M/libhao-D.dylib" | grep -q -F ' (alias of %s)' && ! strings -a "$M/libhao-C.dylib" | grep -q -F ' (alias of %s)' && strings -a "$M/libhao-C.dylib" | grep -q -F 'guest dlopen %s: %s%s' && echo "  PASS 16 r2 e doar în D; 16 r1 în C" || stop "16 r2 lipsește din D sau apare în C"
cp "$M/libhao-D.dylib" "$KP/libhao-S2fT15-16r2.dylib"   # artefact de probă, doar în keep/
echo "=== 2: mediul privat = oglinda /usr/lib/hao instalat (R6E), doar libhao.dylib înlocuit"
cp -Rp "$HL/." "$PV/" 2>"$M/cp.log" || { cat "$M/cp.log"; stop "copierea /usr/lib/hao în priv"; }
dif=0; n=0; while IFS= read -r f; do r=${f#$HL/}; [ "$r" = libhao.dylib ] && continue; n=$((n+1))
  [ "$(shasum -a 256 "$f" | cut -c1-64)" = "$(shasum -a 256 "$PV/$r" 2>/dev/null | cut -c1-64)" ] || { dif=$((dif+1)); echo "  DIFERĂ: $r"; }; done < <(find "$HL" -type f | sort)
[ $dif = 0 ] && echo "  PASS $n fișiere din /usr/lib/hao identice în priv (fără libhao.dylib): $(cd "$PV" && ls | tr '\n' ' ')" || stop "oglinda priv diferă de /usr/lib/hao"
chmod -R go-w "$PV"; cp "$M/hao-r" "$W/hao-r"; H="$W/hao-r"
cp "$M/in/martor-arm64" "$M/in/martor-x86_64" "$W/" && chmod +x "$W/martor-arm64" "$W/martor-x86_64" || stop "copierea martorului"
mkdir -p "$W/q" && cp "$M/in/gg-cub.usdz" "$W/q/GG-cub.usdz" && cp "$M/in/gg-win" "$W/gg-win" && chmod +x "$W/gg-win" || stop "copierea cubului și a gg-win"
echo "=== 3: martorul r3, testul dlopen: nativ (oracol) | oaspete B (S2fT+15) | oaspete C (S2fT+15+16); fără Preview, fără Metal"
# o rulare: $1 eticheta, $2 testul, $3 nativ|B|C
run1(){ local n=$1 tst=$2 mode=$3 s pid e=0 rc lim=180 held=0 T
  if [ $mode != nativ ]; then cp "$M/libhao-$mode.dylib" "$PV/libhao.dylib"; local want=$SD; [ $mode = C ] && want=$SC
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
  grep -E '^GG_M (packed|classic|init FindByName|NA|legat|dlopen|dlerror|alias)' "$KP/$n.out" | cut -c1-260 | sed 's/^/      /'
  if [ $mode != nativ ]; then local E="$KP/$n.err"
    echo "      TLV (15): $(grep -E 'thread-local variables: [0-9]+ descriptors' "$E" | grep -E '/libusd_ms\.dylib:|/CoreUSDEdit:' | sed -E 's#.*/([^/:]+): thread-local variables: ([0-9]+) descriptors \(([0-9]+) cache-optimized\).*#\1=\2(\3 optimizați)#' | tr '\n' ' ')| imagini cu TLV citite: $(grep -c 'thread-local variables: [0-9]* descriptors' "$E") | oprite de 15: $(grep -c 'names nothing in the template' "$E")"
    echo "      libusd_ms din cache-ul arm64e: $(grep -c 'mapped /usr/lib/usd/libusd_ms.dylib from the arm64e shared cache' "$E") | lumea USD: $(grep -m1 -o 'hao: USD world: [a-z]*' "$E" | awk '{print $4}') | copii native OpenUSD după decizie: $(grep -c 'USD world: NATIVE copy of' "$E"), înainte: $(grep -c 'before the decision' "$E") | „[libArch]”: $(grep -c 'libArch\]' "$E") „TfDiagnosticType”: $(grep -c TfDiagnosticType "$E")"
    echo "      16: dlopen-uri plasate ca oaspete: $(grep -c -E '^hao: guest dlopen /[^ ]*( \(alias of [^)]*\))?: (resident|OpenUSD|arm64e)' "$E") (prin alias: $(grep -c -E '^hao: guest dlopen /[^ ]* \(alias of ' "$E")), refuzate: $(grep -c -E '^hao: guest dlopen .*: refused' "$E"), lăsate la dyld nativ: $(grep -c -E '^hao: guest dlopen .*: native dyld \(' "$E")"
    grep -E '^hao: guest dlopen /' "$E" | grep -v '/module/' | head -8 | cut -c1-220 | sed 's/^/        /'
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
echo "--- test alias (16 r2) și dlopen (R11, pe D)"
run1 N-alias alias nativ; run1 C-alias alias C; run1 D-alias alias D; run1 D-dlopen dlopen D
echo "=== verdictul martorului"
echo "  alias: nativ=$R_N_alias C (16 r1)=$R_C_alias D (16 r2)=$R_D_alias | dlopen (R11) pe D: $R_D_dlopen"
DUPD=$(( $(grep -c 'USD world: NATIVE copy of' "$KP/D-alias.err" 2>/dev/null) + $(grep -c 'USD world: NATIVE copy of' "$KP/D-dlopen.err" 2>/dev/null) ))
DUPC=$(grep -c 'USD world: NATIVE copy of' "$KP/C-alias.err" 2>/dev/null)
SAMED=$(grep -c 'aceeași copie: da' "$KP/D-alias.out" 2>/dev/null); NOTD=$(grep -c 'aceeași copie: NU' "$KP/D-alias.out" 2>/dev/null)
echo "  D: căi alias cu aceeași copie $SAMED, cu altă copie $NOTD | copii native după decizie (alias + dlopen) $DUPD | C: copii native după decizie $DUPC"
# oracolul nativ arată doar că formele scurte sunt căi valide pe acest disc; criteriul e al lui D (aceeași adresă oaspete pe toate căile)
if [ "$R_D_alias" = PASS ] && [ "$R_D_dlopen" = PASS ] && [ "$NOTD" = 0 ] && [ "$SAMED" -ge 6 ] && [ "$DUPD" = 0 ]; then
  if [ "$R_C_alias" != PASS ]; then VM="PASS (16 r2 închide frontiera alias: C=$R_C_alias, D = aceeași copie pe toate căile, 0 copii native; dlopen R11 pe D PASS)"
  else VM="PASS-FARA-FRONTIERA (D trece, dar și C: $R_C_alias)"; fi
else VM="FAIL (alias: nativ=$R_N_alias C=$R_C_alias D=$R_D_alias; dlopen pe D $R_D_dlopen; aceeași copie $SAMED/NU $NOTD; copii native D $DUPD)"; fi
echo "  martor: $VM"
VERDICT="$VM; Preview=NERULAT (martorul nu a trecut)"
case "$VM" in PASS*) ;; *) fin;; esac
echo "=== 4: Preview + cubul USDZ sub hao-r + libhao D (S2fT + 15 r2 + 16 r2), 120 s, mediul privat; nimic instalat"
cp "$M/libhao-D.dylib" "$PV/libhao.dylib" && [ "$(shasum -a 256 "$PV/libhao.dylib" | cut -c1-64)" = "$SD" ] || stop "libhao D în priv pentru Preview"
s=$(date +%s); T=$(date '+%F %T'); touch "$W/.s-pv"; sleep 1
env HAO_NO_AOT=1 HAO_VERBOSE=1 HAO_BRIDGE_STATS=1 HAO_CRASH_TRACE=1 "$H" -- "$PB" "$W/q/GG-cub.usdz" < /dev/null > "$KP/pv-D.out" 2> "$KP/pv-D.err" &
pid=$!; e=0
while [ $e -lt 120 ] && kill -0 $pid 2>/dev/null; do sleep 5; e=$(( $(date +%s)-s )); done
VIU=0; kill -0 $pid 2>/dev/null && VIU=1
WINS=$("$W/gg-win" 2>/dev/null | grep " pid=$pid " | head -3 | sed 's/^WIN //' | tr '\n' ';')
[ $VIU = 1 ] && t 40 sample $pid 1 -file "$KP/sample-pv-D.txt" < /dev/null > /dev/null 2>&1
kill $pid 2>/dev/null; sleep 2; kill -9 $pid 2>/dev/null; wait $pid 2>/dev/null; rc=$?
[ $VIU = 1 ] && RCP="în viață la $e s (oprit de probă)" || RCP="$(sig $rc) după $e s"
E="$KP/pv-D.err"
echo "  [Preview D] pid $pid: $RCP | ferestre: ${WINS:-niciuna} | stderr $(wc -l < "$E" | tr -d ' ') linii"
t 60 log show --start "$T" --style compact --predicate "processID == $pid" < /dev/null 2>/dev/null | grep -v -E '^(Timestamp|Filtering)' > "$KP/jurnal-pv-D.txt"
echo "    jurnal unificat: $(grep -c . "$KP/jurnal-pv-D.txt") linii, refuzuri HAO: $(grep -c 'hao-refusal' "$KP/jurnal-pv-D.txt")"
echo "    lumea USD: $(grep -m1 -o 'hao: USD world: .*' "$E" | cut -c1-200 || true)"
echo "    TLV (15): $(grep -E 'thread-local variables: [0-9]+ descriptors' "$E" | grep -E '/libusd_ms\.dylib:|/CoreUSDEdit:' | sed -E 's#.*/([^/:]+): thread-local variables: ([0-9]+) descriptors \(([0-9]+) cache-optimized\).*#\1=\2(\3 optimizați)#' | tr '\n' ' ')| imagini cu TLV citite: $(grep -c 'thread-local variables: [0-9]* descriptors' "$E") | oprite de 15: $(grep -c 'names nothing in the template' "$E")"
NDL=$(awk '/USD world: NATIVE copy of/{if(c&&d)n++; c=1; d=0; next} /USD world:   #/{if(c&&$0~/bundle_dlopen/)d=1; next} {if(c&&d)n++; c=0; d=0} END{if(c&&d)n++; print n+0}' "$E")
echo "    imagini USD pe cod oaspete: $(grep -c 'hao: USD closure: .* runs as guest code' "$E") | copii native după decizie: $(grep -c 'USD world: NATIVE copy of' "$E") (R11: 79 = 62 din AppKit nativ → WritingTools + 17 din dlopen oaspete) | din dlopen oaspete (bundle_dlopen): $NDL (R11: 17; trebuie 0) | clase ObjC duble: $(grep -c 'is implemented in both' "$E")"
echo "    16: dlopen-uri plasate ca oaspete: $(grep -c -E '^hao: guest dlopen /[^ ]*( \(alias of [^)]*\))?: (resident|OpenUSD|arm64e)' "$E") (module CoreUSDEdit: $(grep -c -E '^hao: guest dlopen /[^ ]*/CoreUSDEdit\.framework/Versions/A/module/[^ ]*: (resident|OpenUSD|arm64e)' "$E") din 55; prin alias: $(grep -c -E '^hao: guest dlopen /[^ ]* \(alias of ' "$E")), refuzate: $(grep -c -E '^hao: guest dlopen .*: refused' "$E"), lăsate la dyld nativ: $(grep -c -E '^hao: guest dlopen .*: native dyld \(' "$E")"
grep -E '^hao: guest dlopen /[^ ]* \(alias of ' "$E" | sort | uniq -c | sort -rn | head -6 | cut -c1-220 | sed 's/^/    alias: /'
grep -E '^hao: guest dlopen .*: native dyld \(' "$E" | sed -E 's/^hao: guest dlopen //' | sort | uniq -c | sort -rn | head -8 | cut -c1-220 | sed 's/^/    la dyld nativ: /'
grep -E '^hao: guest dlopen .*: refused' "$E" | head -3 | cut -c1-220 | sed 's/^/    ATENȚIE /'
echo "    OpenUSD: „[libArch]” $(grep -c 'libArch\]' "$E") | „TfDiagnosticType” $(grep -c TfDiagnosticType "$E") | importuri refuzate de punte: $(grep -E 'bridge: REFUSED call' "$E" | sed 's/.*REFUSED call to //' | awk '{print $1}' | sort -u | grep -c .)"
grep -E 'guest dylib not loaded|bridge: REFUSED call|hao-refusal' "$E" | head -3 | cut -c1-240 | sed 's/^/    ATENȚIE /'
grep -E 'signal [0-9]+ guest pc=' "$E" | head -2 | cut -c1-240 | sed 's/^/    abort (HAO_CRASH_TRACE): /'
if grep -q -E 'host fault sig=|signal [0-9]+ guest pc=' "$E"; then
  t 300 "$PY" -I "$M/in/gg_dsc_sym.py" "$C" "$E" "$KP/stiva-pv-D.txt" < /dev/null > /dev/null 2>&1
  echo "    cadrele oaspete la cădere (numite din cache-ul arm64e): $(head -1 "$KP/stiva-pv-D.txt" 2>/dev/null)"
  grep -E 'host fault sig=|signal [0-9]+ guest|^  g#[0-9]+ ' "$KP/stiva-pv-D.txt" 2>/dev/null | head -16 | cut -c1-240 | sed 's/^/    /'
fi
if [ $VIU = 0 ]; then w=0; f=""
  while [ $w -lt 60 ] && [ -z "$f" ]; do sleep 5; w=$((w+5)); f=$(grep -l -E "\"pid\" *: *$pid[^0-9]" $(find "$DR" -maxdepth 1 -name '*.ips' -newer "$W/.s-pv" 2>/dev/null) /dev/null 2>/dev/null | head -1); done
  [ -n "$f" ] && { echo "    .ips $(basename "$f") (după $w s)"; ipsum "$f"; cp "$f" "$KP/"; } || echo "    .ips: niciunul în 60 s"
fi
grep -v -E '^hao: (dsc|type names|bind|load|guest|C\+\+|libc|USD)|^ *#[0-9]+ |^GG_' "$E" | grep -v '^[[:space:]]*$' | tail -10 | cut -c1-220 | sed 's/^/    stderr: /'
NB=$(grep -c -E '^hao: (dsc bind|lazy-loaded|mapped) ' "$E"); BLOC=""
if [ $VIU = 1 ] && [ -z "$WINS" ] && [ -f "$KP/sample-pv-D.txt" ]; then
  echo "    firul principal (sample, primele cadre):"
  awk '/^Call graph:/{f=1;next} f&&/^ *[0-9]+ Thread_/{n++} f&&n==1' "$KP/sample-pv-D.txt" | head -20 | sed -E 's/^ +//; s/^[+!:| ]+//' | cut -c1-150 | sed 's/^/      /'
  awk '/^Call graph:/{f=1;next} f&&/^ *[0-9]+ Thread_/{n++} f&&n==1' "$KP/sample-pv-D.txt" | grep -q -E 'hao_load_main_image|load_image ' && [ "$NB" -lt 3 ] && BLOC=1
fi
if [ -n "$BLOC" ]; then VP="BLOCAT (Preview nu termină încărcarea imaginilor în 120 s)"
elif [ $VIU = 1 ] && [ -n "$WINS" ]; then VP="FEREASTRA (Preview ține fereastra cu cubul 120 s sub libhao D = S2fT+15+16 r2)"
elif [ $VIU = 1 ]; then VP="VIU-FARA-FEREASTRA (Preview trăiește 120 s, fără fereastră)"
else why=$(grep -m1 -o -E 'REFUSED call to [^ ]+|call to unresolved import [^ ]+|guest dylib not loaded: .{0,120}' "$E" | cut -c1-200); VP="CADE ($RCP${why:+; $why})"; fi
echo "  Preview: $VP"
VERDICT="$VM; Preview=$VP"
fin
REMOTE
mkdir -p "$OUT" && "${SCP[@]}" -r "$TARGET:Developer/GG-USDZR12/keep" "$OUT/" 2>/dev/null && echo "  date pe iMac: $OUT/keep ($(ls "$OUT/keep" 2>/dev/null | wc -l | tr -d ' ') fișiere)" || echo "  INFO datele nu au venit pe iMac"
"${SSH[@]}" 'rm -rf "${HOME:?}/Developer/GG-USDZR12"; [ -e "$HOME/Developer/GG-USDZR12" ] && echo "ATENȚIE: a rămas GG-USDZR12" || echo "ZERO LEFTOVERS"'
ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1
echo "GG_USDZ_R12_END $(date '+%F %T')"
} 2>&1 | ts | tee "$OUT/raport.txt"
echo; echo "Raport: $OUT/raport.txt"; grep -m1 -o 'GG_USDZ_R12=.*' "$OUT/raport.txt"

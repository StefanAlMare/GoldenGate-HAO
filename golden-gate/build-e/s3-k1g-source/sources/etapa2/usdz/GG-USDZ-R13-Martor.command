#!/bin/bash
# GG-USDZ-R13 Martor (09.12, GG-ISS-032, mandatul GG-USDZ-INITIALIZATION-R8 §6, §18) — PROBĂ PRIVATĂ, NIMIC INSTALAT.
# /usr/lib/hao, /usr/libexec/hao, Cryptex, macOS, OCLP, PSP, EFI neatinse. MacBook prin SSH, fără sudo, o singură parolă.
# Pe MacBook se lucrează doar în ~/Developer/GG-USDZR13 (șters la final; datele rămân pe iMac). Durată ~12–18 min.
# R12 (21:01): 16 r2 dovedit; Preview cade la 62 s (SIGSEGV 0x10 în libusd_ms). Înainte: „post-load callback
# 'USDLib_PostPluginLoadCallback' not found” → „No renderer plugins found!”. R13 Fapte (21:14): plug-in-ul hdRealityKit are
# biblioteca _USDKit_RealityKit, care nu exportă simbolul; îl exportă dependența ei USDKit. dyld îl găsește prin dlsym(handle)
# (caută și în dependențe), HAO nu (caută doar în imagine și în re-exporturi).
# Reparația, sistemică: patch 18 GG-CORE-GUEST-DLSYM-DEPENDENTS r1 (src/runtime.c): orice dlsym(handle) al codului oaspete
# fără RTLD_FIRST caută ca dyld, în imagine și apoi în dependențe (în adâncime, ordinea comenzilor, fără upward), întâi lumea
# oaspete, apoi dependențele native. RTLD_FIRST rămâne doar imaginea.
#   1  arborele S2fT + 15 r2 + 16 r2 → D (= D din R12); + 18 → E (singura diferență; sha-urile verificate).
#   2  mediul privat = oglinda completă a /usr/lib/hao instalat, doar libhao.dylib înlocuit cu D sau E.
#   3  martorul r5: dlsym-dep (biblioteci de test libgga → libggb, libggc → libgga) și dlsym-real (_USDKit_RealityKit →
#      USDKit): nativ (oracol) | D | E; plus alias (R12) pe E: 18 nu strică nimic din 16 r2.
#   4  DOAR dacă dlsym-dep trece pe E: Preview cu cubul USDZ sub hao-r + E, 120 s. Dacă Preview nu cade pe E (fereastră
#      sau viu 120 s), aceeași probă pe D: martorul diferențial pe același sistem (S2 schimbă mediul față de R12).
# Linia de verdict: GG_USDZ_R13=<martor>; Preview=<FEREASTRA|VIU-FARA-FEREASTRA|CADE|BLOCAT|NERULAT> ; ultima: GG_USDZ_R13_END.
set -u
G="$HOME/Desktop/Golden"; D="$G/GG-ETAPA2"; U="$D/usdz"; S=$(date +%Y%m%d-%H%M%S); OUT="$U/r13-$S"; mkdir -p "$OUT"
P6="$G/GG-AIRDROP-R1/GENRES-BARE-r1/06-GENRES-BARE-r1.patch"; P7="$G/GG-AIRDROP-R1/GENRES-BARE-r1/07-STUB-BINDER-QUIET-r1.patch"
P8="$D/libhao/08-CXXSTR-VEC-r1.patch"; P9="$D/libhao/09-CXX-TYPEINFO-r1.patch"; P10="$D/libhao/10-USD-GUEST-r4.patch"; P11="$D/libhao/11-SWIFT-LAYOUT-STATE-r1.patch"; P12="$D/libhao/12-OBJC-DATA-MASK-r1.patch"; P13="$D/libhao/13-DYLD-IMAGE-NOTIFY-r1.patch"; P14="$D/libhao/14-OBJC-BATCH-PREPARE-r1.patch"; PT="$U/T-GUEST-STIVA-r1.patch"
P15="$D/libhao/15-DSC-TLV-TEMPLATE-r2.patch"; P16B="$D/libhao/16-GUEST-DLOPEN-PLACEMENT-r2.patch"; P18="$D/libhao/18-GUEST-DLSYM-DEPENDENTS-r1.patch"; PS="$U/gg_dsc_sym.py"; PM="$U/r13/gg_usd_martor.cpp"; PL="$U/r13/gg_dlsym_libs.c"
CUB="$G/GG-MBP91-R49/gg-cub.usdz"; WIN="$G/GG-MBP91-R49/gg-win.c"
CUE=/System/Library/PrivateFrameworks/CoreUSDEdit.framework/Versions/A/CoreUSDEdit; LUSD=/usr/lib/usd/libusd_ms.dylib; CP="/tmp/gg-usdzr13-%C"
ts(){ while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done; }
{
echo "GG_USDZ_R13 start $(date '+%F %T')"
for f in "$P6" "$P7" "$P8" "$P9" "$P10" "$P11" "$P12" "$P13" "$P14" "$PT" "$P15" "$P16B" "$P18" "$PS" "$PM" "$PL" "$CUB" "$WIN"; do [ -f "$f" ] || { echo "STOP: lipsește $f"; exit 1; }; done
pin(){ [ "$(shasum -a 256 "$1" | cut -c1-8)" = "$2" ] || { echo "STOP: $1 nu are sha256 $2…"; exit 1; }; }
pin "$P6" 62e038eb; pin "$P7" 44704b34; pin "$P8" 14ca3a53; pin "$P9" d5cf2fdd; pin "$P10" 1e4488cd; pin "$P11" 56a6c236; pin "$P12" cedcc836; pin "$P13" 4a451966; pin "$P14" 063f1b6f; pin "$PT" 78895fc9
pin "$P15" f24f92db; pin "$P16B" 1d8d7acc; pin "$P18" e491740a; pin "$PS" 459023f0; pin "$PM" 6fed174d; pin "$PL" 3bb44f68
echo "=== martorul OpenUSD r5: compilat pe iMac, felia arm64 (oaspete) și x86_64 (nativ), legat ca Preview + testele dlsym, alias"
B="$OUT/b"; mkdir -p "$B"
xcrun clang++ -arch arm64 -arch x86_64 -std=c++17 -dynamiclib -DGG_CIOT_USD -install_name "$LUSD" -o "$B/libusd_ms.dylib" "$PM" 2> "$B/g.log" && \
xcrun clang++ -arch arm64 -arch x86_64 -std=c++17 -dynamiclib -DGG_CIOT_CUE -install_name "$CUE" -o "$B/CoreUSDEdit" "$PM" 2>> "$B/g.log" || { tail -6 "$B/g.log"; echo "STOP: cioturile de legare"; exit 1; }
for a in arm64 x86_64; do
  xcrun clang++ -arch $a -std=c++17 -O1 -Wall "$PM" "$B/libusd_ms.dylib" -Wl,-weak_library,"$B/CoreUSDEdit" -o "$B/martor-$a" 2> "$B/g-$a.log" && codesign -f -s - "$B/martor-$a" > /dev/null 2>&1 || { tail -6 "$B/g-$a.log"; echo "STOP: martorul $a nu se compilează pe iMac"; exit 1; }
  lu=$(otool -l "$B/martor-$a" | grep -A2 -E 'cmd LC_LOAD_DYLIB$' | grep -c "name $LUSD "); lc=$(otool -l "$B/martor-$a" | grep -A2 'cmd LC_LOAD_WEAK_DYLIB' | grep -c "name $CUE "); dl=$(nm -u "$B/martor-$a" | grep -c -E '^_dl(open|sym)$')
  echo "  martor-$a sha $(shasum -a 256 "$B/martor-$a" | cut -c1-8) | libusd_ms legat direct: $lu | CoreUSDEdit legat slab: $lc | dlopen/dlsym (testul dlopen): $dl"
  [ "$lu" = 1 ] && [ "$lc" = 1 ] && [ "$dl" = 2 ] || { echo "STOP: martorul $a nu e legat ca Preview"; exit 1; }
done
for a in arm64 x86_64; do L="$B/dl-$a"; mkdir -p "$L"
  xcrun clang -arch $a -O1 -dynamiclib -DGG_LIB_B -install_name @loader_path/libggb.dylib -o "$L/libggb.dylib" "$PL" 2>> "$B/g-dl.log" && \
  xcrun clang -arch $a -O1 -dynamiclib -DGG_LIB_A -install_name @loader_path/libgga.dylib -o "$L/libgga.dylib" "$PL" "$L/libggb.dylib" 2>> "$B/g-dl.log" && \
  xcrun clang -arch $a -O1 -dynamiclib -DGG_LIB_C -install_name @loader_path/libggc.dylib -o "$L/libggc.dylib" "$PL" "$L/libgga.dylib" 2>> "$B/g-dl.log" && \
  codesign -f -s - "$L"/libgg?.dylib > /dev/null 2>&1 || { tail -6 "$B/g-dl.log"; echo "STOP: bibliotecile de test dlsym $a"; exit 1; }
  da=$(otool -L "$L/libgga.dylib" | grep -c '@loader_path/libggb.dylib'); dc=$(otool -L "$L/libggc.dylib" | grep -c '@loader_path/libgga.dylib'); dcb=$(otool -L "$L/libggc.dylib" | grep -c 'libggb')
  echo "  dl-$a: libgga → libggb $da | libggc → libgga $dc, → libggb direct $dcb (trebuie 0) | felii: $(lipo -archs "$L/libgga.dylib")"
  [ "$da" = 1 ] && [ "$dc" = 1 ] && [ "$dcb" = 0 ] && [ "$(lipo -archs "$L/libgga.dylib")" = $a ] || { echo "STOP: bibliotecile de test dlsym $a nu au forma cerută"; exit 1; }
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
"${SSH[@]}" 'rm -rf "${HOME:?}/Developer/GG-USDZR13"; mkdir -p "${HOME:?}/Developer/GG-USDZR13/in"' && \
"${SCP[@]}" "$P6" "$P7" "$P8" "$P9" "$P10" "$P11" "$P12" "$P13" "$P14" "$PT" "$P15" "$P16B" "$P18" "$PS" "$CUB" "$B/gg-win" "$B/martor-arm64" "$B/martor-x86_64" "$TARGET:Developer/GG-USDZR13/in/" && \
"${SCP[@]}" -r "$B/dl-arm64" "$B/dl-x86_64" "$TARGET:Developer/GG-USDZR13/in/" || { echo "STOP: copierea pe MacBook"; exit 1; }
echo "  (dacă martorul trece, Preview se deschide pe ecranul MacBook-ului o dată, cel mult ~2 min)"
perl -e 'alarm 5400; exec @ARGV' "${SSH[@]}" 'bash -s' <<'REMOTE'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
exec 3>&1
M="$HOME/Developer/GG-USDZR13"; PB=/System/Applications/Preview.app/Contents/MacOS/Preview; R3="$HOME/Developer/GG-R3"; A="$M/arbore/hao-runtime-e0422273"; PV="$M/priv"; W="$M/t"; KP="$M/keep"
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
  echo "GG_USDZ_R13=${VERDICT:-NEDETERMINAT}"; echo "GG_USDZ_R13_REMOTE_END"; exit 0; }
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
echo "  (TLV: R9/R10; 16 r1: R11; 16 r2: R12 21:01 PASS; tabelul alias: R12; nu se repetă)"
echo "=== 1: arborele S2fT + 15 r2 + 16 r2 → D (= D din R12), apoi + 18 → E (singura diferență)"
[ -d "$R3/arbore/hao-runtime-e0422273" ] || stop "lipsește arborele R3 (~/Developer/GG-R3/arbore)"
mkdir -p "$M/arbore" && cp -Rp "$R3/arbore/hao-runtime-e0422273" "$M/arbore/" && cd "$A" || stop "copierea arborelui"
rm -f ./idexp.txt; rm -rf ./tools/__pycache__
[ "$(dig)" = c8fca352a21aae9354fcf1e467a64e8424784d891e626fc353e5ce88752c4a6f ] || stop "digestul bazei R3 diferă"
ap(){ patch -p1 --dry-run < "$M/in/$1" > "$M/p-$1.log" 2>&1 && patch -p1 --no-backup-if-mismatch < "$M/in/$1" >> "$M/p-$1.log" 2>&1 || { cat "$M/p-$1.log"; stop "$1 nu se aplică"; }; find . -name '*.orig' ! -path './build/*' -delete; }
for p in 06-GENRES-BARE-r1.patch 07-STUB-BINDER-QUIET-r1.patch 08-CXXSTR-VEC-r1.patch 09-CXX-TYPEINFO-r1.patch 10-USD-GUEST-r4.patch 11-SWIFT-LAYOUT-STATE-r1.patch 12-OBJC-DATA-MASK-r1.patch 13-DYLD-IMAGE-NOTIFY-r1.patch 14-OBJC-BATCH-PREPARE-r1.patch T-GUEST-STIVA-r1.patch; do ap $p; done
[ "$(dig)" = ca8333e96d2a3e457c2cf4b8153df93da3e85b08b19770ad1c736c92251cc468 ] && echo "  PASS arborele S2fT (ca r7): digest ca8333e9" || stop "digestul arborelui S2fT diferă de r7"
ap 15-DSC-TLV-TEMPLATE-r2.patch
[ "$(shasum -a 256 src/dsc.c | cut -c1-64)" = d215441572fd394f0a780addce14845317ef5604eddb8146911fc99ef0e7806a ] && [ "$(shasum -a 256 src/interpose.c | cut -c1-64)" = a687fa2c3b2da14aefb221577b4af21d3b3b631283bafdc0e8a41866d9873063 ] && echo "  PASS S2fT+15: dsc.c și interpose.c identice cu cele verificate offline" || stop "dsc.c/interpose.c după 15 diferă"
ap 16-GUEST-DLOPEN-PLACEMENT-r2.patch
[ "$(shasum -a 256 src/runtime.c | cut -c1-64)" = cac316da1aa69e6f69ffd4a45d703cda55d845d56ebba249fbcc90a1bdabc348 ] && [ "$(shasum -a 256 src/dsc.c | cut -c1-64)" = c70d9469bb8f016e01fae4e5d70e17e50f36b24e39fdb8e6962e0767dd585050 ] && echo "  PASS S2fT+15+16 r2: runtime.c și dsc.c identice cu cele din R12" || stop "runtime.c/dsc.c după 16 r2 diferă de R12"
X="$HOME/Developer/GoldenGate-XCRUN-R1"; if [ -x "$X/toolchain/clang" ]; then CC="$X/toolchain/clang"; export PATH="$X/bin:$PATH"; else CC="xcrun --sdk macosx clang"; fi
rm -f build/libhao.dylib build/hao
lung 3600 "compilare libhao D (S2fT+15+16 r2)" make CC="$CC" B=build HAO_LIBDIR="$PV" build/libhao.dylib > "$M/make-D.log" 2>&1 || { grep -E 'error' "$M/make-D.log" | head -8; stop "libhao D nu se compilează"; }
cp build/libhao.dylib "$M/libhao-D.dylib" && cp build/libhao.dylib "$PV/libhao.dylib" || stop "copierea D"
lung 1200 "compilare hao-r" make CC="$CC" B=build HAO_LIBDIR="$PV" FRONT_LD="-Wl,-rpath,$PV -Wl,-sectcreate,__RESTRICT,__restrict,/dev/null" build/hao > "$M/make-hao.log" 2>&1 && cp build/hao "$M/hao-r" || stop "hao-r"
ap 18-GUEST-DLSYM-DEPENDENTS-r1.patch
[ "$(shasum -a 256 src/runtime.c | cut -c1-64)" = 42665bc49a2fdeaa0396a51e4d5d97d5d77cbf5278759c056850b17503af4d75 ] && [ "$(shasum -a 256 src/dsc.c | cut -c1-64)" = c70d9469bb8f016e01fae4e5d70e17e50f36b24e39fdb8e6962e0767dd585050 ] && echo "  PASS S2fT+15+16 r2+18: runtime.c identic cu cel verificat offline, dsc.c neschimbat" || stop "runtime.c după 18 diferă de cel verificat offline"
lung 3600 "compilare libhao E (S2fT+15+16 r2+18, incremental)" make CC="$CC" B=build HAO_LIBDIR="$PV" build/libhao.dylib > "$M/make-E.log" 2>&1 || { grep -E 'error' "$M/make-E.log" | head -8; stop "libhao E nu se compilează"; }
echo "  avertismente în runtime.c: E $(grep -c -E 'runtime\.c:[0-9]+:[0-9]+: warning' "$M/make-E.log"), D $(grep -c -E 'runtime\.c:[0-9]+:[0-9]+: warning' "$M/make-D.log")"
cp build/libhao.dylib "$M/libhao-E.dylib" || stop "copierea E"
SD=$(shasum -a 256 "$M/libhao-D.dylib" | cut -c1-64); SE=$(shasum -a 256 "$M/libhao-E.dylib" | cut -c1-64)
echo "  libhao D: sha $SD uuid $(dwarfdump --uuid "$M/libhao-D.dylib" 2>/dev/null | awk '{print $2; exit}') (D din R12: a38d1fa4…; $([ "${SD:0:8}" = a38d1fa4 ] && echo identic || echo 'diferă'))"
echo "  libhao E: sha $SE uuid $(dwarfdump --uuid "$M/libhao-E.dylib" 2>/dev/null | awk '{print $2; exit}')"
[ "$SD" != "$SE" ] || stop "D și E sunt identice (18 nu s-a compilat)"
strings -a "$M/libhao-E.dylib" | grep -q -F 'dependency (dyld order)' && ! strings -a "$M/libhao-D.dylib" | grep -q -F 'dependency (dyld order)' && echo "  PASS 18 e doar în E" || stop "18 lipsește din E sau apare în D"
cp "$M/libhao-E.dylib" "$KP/libhao-S2fT15-16r2-18.dylib"   # artefact de probă, doar în keep/
echo "=== 2: mediul privat = oglinda /usr/lib/hao instalat (R6E), doar libhao.dylib înlocuit"
cp -Rp "$HL/." "$PV/" 2>"$M/cp.log" || { cat "$M/cp.log"; stop "copierea /usr/lib/hao în priv"; }
dif=0; n=0; while IFS= read -r f; do r=${f#$HL/}; [ "$r" = libhao.dylib ] && continue; n=$((n+1))
  [ "$(shasum -a 256 "$f" | cut -c1-64)" = "$(shasum -a 256 "$PV/$r" 2>/dev/null | cut -c1-64)" ] || { dif=$((dif+1)); echo "  DIFERĂ: $r"; }; done < <(find "$HL" -type f | sort)
[ $dif = 0 ] && echo "  PASS $n fișiere din /usr/lib/hao identice în priv (fără libhao.dylib): $(cd "$PV" && ls | tr '\n' ' ')" || stop "oglinda priv diferă de /usr/lib/hao"
chmod -R go-w "$PV"; cp "$M/hao-r" "$W/hao-r"; H="$W/hao-r"
cp "$M/in/martor-arm64" "$M/in/martor-x86_64" "$W/" && chmod +x "$W/martor-arm64" "$W/martor-x86_64" && cp -Rp "$M/in/dl-arm64" "$M/in/dl-x86_64" "$W/" || stop "copierea martorului"
mkdir -p "$W/q" && cp "$M/in/gg-cub.usdz" "$W/q/GG-cub.usdz" && cp "$M/in/gg-win" "$W/gg-win" && chmod +x "$W/gg-win" || stop "copierea cubului și a gg-win"
echo "=== 3: martorul r5, testele dlsym: nativ (oracol) | oaspete D (S2fT+15+16 r2) | oaspete E (+18); fără Preview, fără Metal"
# o rulare: $1 eticheta, $2 testul, $3 nativ|D|E
run1(){ local n=$1 tst=$2 mode=$3 s pid e=0 rc lim=180 held=0 T
  local x=""; [ "$tst" = dlsym-dep ] && x="$W/dl-$([ $mode = nativ ] && echo x86_64 || echo arm64)"
  if [ $mode != nativ ]; then cp "$M/libhao-$mode.dylib" "$PV/libhao.dylib"; local want=$SE; [ $mode = D ] && want=$SD
    [ "$(shasum -a 256 "$PV/libhao.dylib" | cut -c1-64)" = "$want" ] || stop "libhao $mode în priv"; fi
  s=$(date +%s); T=$(date '+%F %T'); touch "$W/.s-$n"; sleep 1
  if [ $mode = nativ ]; then "$W/martor-x86_64" "$tst" ${x:+"$x"} < /dev/null > "$KP/$n.out" 2> "$KP/$n.err" &
  else env HAO_NO_AOT=1 HAO_VERBOSE=1 GG_MARTOR_HOLD=$([ "$n" = C-init ] && echo 8 || echo 0) "$H" -- "$W/martor-arm64" "$tst" ${x:+"$x"} < /dev/null > "$KP/$n.out" 2> "$KP/$n.err" & fi
  pid=$!
  while [ $e -lt $lim ] && kill -0 $pid 2>/dev/null; do sleep 2; e=$(( $(date +%s)-s ))
    if [ $held = 0 ] && grep -q '^GG_M HOLD' "$KP/$n.out" 2>/dev/null; then held=1
      t 60 vmmap -w $pid < /dev/null 2>/dev/null | grep -E "$HL/|$PV/|/hao-r" | awk '{print $NF}' | sort | uniq -c > "$KP/$n.vmmap.txt"; fi; done
  kill -0 $pid 2>/dev/null && { kill -9 $pid 2>/dev/null; wait $pid 2>/dev/null; rc="TIMEOUT la $lim s"; } || { wait $pid; rc="$(sig $?) după $e s"; }
  local fin_=$(grep -m1 -o '^GG_M END .*' "$KP/$n.out" | awk '{print $4}')
  eval "R_${n//-/_}=\"${fin_:-NIMIC}\""
  echo "  [$n] $rc | rezultat: ${fin_:-niciun rezultat (procesul nu a ajuns la capăt)}"
  grep -E '^GG_M (packed|classic|init FindByName|NA|legat|dlopen|dlerror|alias|dlsym)' "$KP/$n.out" | cut -c1-260 | sed 's/^/      /'
  if [ $mode != nativ ]; then local E="$KP/$n.err"
    echo "      TLV (15): $(grep -E 'thread-local variables: [0-9]+ descriptors' "$E" | grep -E '/libusd_ms\.dylib:|/CoreUSDEdit:' | sed -E 's#.*/([^/:]+): thread-local variables: ([0-9]+) descriptors \(([0-9]+) cache-optimized\).*#\1=\2(\3 optimizați)#' | tr '\n' ' ')| imagini cu TLV citite: $(grep -c 'thread-local variables: [0-9]* descriptors' "$E") | oprite de 15: $(grep -c 'names nothing in the template' "$E")"
    echo "      libusd_ms din cache-ul arm64e: $(grep -c 'mapped /usr/lib/usd/libusd_ms.dylib from the arm64e shared cache' "$E") | lumea USD: $(grep -m1 -o 'hao: USD world: [a-z]*' "$E" | awk '{print $4}') | copii native OpenUSD după decizie: $(grep -c 'USD world: NATIVE copy of' "$E"), înainte: $(grep -c 'before the decision' "$E") | „[libArch]”: $(grep -c 'libArch\]' "$E") „TfDiagnosticType”: $(grep -c TfDiagnosticType "$E")"
    echo "      16: dlopen-uri plasate ca oaspete: $(grep -c -E '^hao: guest dlopen /[^ ]*( \(alias of [^)]*\))?: (resident|OpenUSD|arm64e)' "$E") (prin alias: $(grep -c -E '^hao: guest dlopen /[^ ]* \(alias of ' "$E")), refuzate: $(grep -c -E '^hao: guest dlopen .*: refused' "$E"), lăsate la dyld nativ: $(grep -c -E '^hao: guest dlopen .*: native dyld \(' "$E")"
    grep -E '^hao: guest dlopen /' "$E" | grep -v '/module/' | head -8 | cut -c1-220 | sed 's/^/        /'
    echo "      18: dlsym găsite în dependențe: oaspete $(grep -c 'found in a guest dependency (dyld order)' "$E"), native $(grep -c 'found in a native dependency (dyld order)' "$E")"
    grep -E '^hao: dlsym .*: found in a (guest|native) dependency' "$E" | head -4 | cut -c1-220 | sed 's/^/        /'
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
echo "--- dlsym-dep (biblioteci de test), dlsym-real (_USDKit_RealityKit → USDKit), alias (R12) pe E"
run1 N-dep dlsym-dep nativ; run1 D-dep dlsym-dep D; run1 E-dep dlsym-dep E
run1 N-real dlsym-real nativ; run1 D-real dlsym-real D; run1 E-real dlsym-real E
run1 E-alias alias E
echo "=== verdictul martorului"
echo "  dlsym-dep: nativ=$R_N_dep D=$R_D_dep E=$R_E_dep | dlsym-real: nativ=$R_N_real D=$R_D_real E=$R_E_real | alias pe E: $R_E_alias"
DUPE=$(( $(grep -c 'USD world: NATIVE copy of' "$KP/E-alias.err" 2>/dev/null) + $(grep -c 'USD world: NATIVE copy of' "$KP/E-real.err" 2>/dev/null) ))
echo "  E: copii native după decizie (alias + real) $DUPE | căi alias cu aceeași copie $(grep -c 'aceeași copie: da' "$KP/E-alias.out" 2>/dev/null), cu altă copie $(grep -c 'aceeași copie: NU' "$KP/E-alias.out" 2>/dev/null)"
if [ "$R_N_dep" = PASS ] && [ "$R_E_dep" = PASS ] && [ "$R_E_alias" = PASS ] && [ "$DUPE" = 0 ] && [ "$R_E_real" != FAIL ]; then
  if [ "$R_D_dep" != PASS ]; then VM="PASS (18 închide frontiera dlsym: D=$R_D_dep, E=PASS ca nativul; real: D=$R_D_real E=$R_E_real; alias pe E PASS)"
  else VM="PASS-FARA-FRONTIERA (E trece, dar și D: $R_D_dep; real: D=$R_D_real E=$R_E_real)"; fi
else VM="FAIL (dlsym-dep: nativ=$R_N_dep D=$R_D_dep E=$R_E_dep; real: nativ=$R_N_real D=$R_D_real E=$R_E_real; alias pe E $R_E_alias; copii native E $DUPE)"; fi
echo "  martor: $VM"
VERDICT="$VM; Preview=NERULAT (martorul nu a trecut)"
case "$VM" in PASS*) ;; *) fin;; esac
echo "=== 4: Preview + cubul USDZ sub hao-r + libhao E (S2fT + 15 r2 + 16 r2 + 18), 120 s, mediul privat; nimic instalat"
pv1(){ local L=$1 want=$SE; [ $1 = D ] && want=$SD
cp "$M/libhao-$L.dylib" "$PV/libhao.dylib" && [ "$(shasum -a 256 "$PV/libhao.dylib" | cut -c1-64)" = "$want" ] || stop "libhao $L în priv pentru Preview"
s=$(date +%s); T=$(date '+%F %T'); touch "$W/.s-pv$L"; sleep 1
env HAO_NO_AOT=1 HAO_VERBOSE=1 HAO_BRIDGE_STATS=1 HAO_CRASH_TRACE=1 "$H" -- "$PB" "$W/q/GG-cub.usdz" < /dev/null > "$KP/pv-$L.out" 2> "$KP/pv-$L.err" &
pid=$!; e=0
while [ $e -lt 120 ] && kill -0 $pid 2>/dev/null; do sleep 5; e=$(( $(date +%s)-s )); done
VIU=0; kill -0 $pid 2>/dev/null && VIU=1
WINS=$("$W/gg-win" 2>/dev/null | grep " pid=$pid " | head -3 | sed 's/^WIN //' | tr '\n' ';')
[ $VIU = 1 ] && t 40 sample $pid 1 -file "$KP/sample-pv-$L.txt" < /dev/null > /dev/null 2>&1
kill $pid 2>/dev/null; sleep 2; kill -9 $pid 2>/dev/null; wait $pid 2>/dev/null; rc=$?
[ $VIU = 1 ] && RCP="în viață la $e s (oprit de probă)" || RCP="$(sig $rc) după $e s"
E="$KP/pv-$L.err"
echo "  [Preview $L] pid $pid: $RCP | ferestre: ${WINS:-niciuna} | stderr $(wc -l < "$E" | tr -d ' ') linii"
t 60 log show --start "$T" --style compact --predicate "processID == $pid" < /dev/null 2>/dev/null | grep -v -E '^(Timestamp|Filtering)' > "$KP/jurnal-pv-$L.txt"
echo "    jurnal unificat: $(grep -c . "$KP/jurnal-pv-$L.txt") linii, refuzuri HAO: $(grep -c 'hao-refusal' "$KP/jurnal-pv-$L.txt")"
echo "    lumea USD: $(grep -m1 -o 'hao: USD world: .*' "$E" | cut -c1-200 || true)"
echo "    TLV (15): $(grep -E 'thread-local variables: [0-9]+ descriptors' "$E" | grep -E '/libusd_ms\.dylib:|/CoreUSDEdit:' | sed -E 's#.*/([^/:]+): thread-local variables: ([0-9]+) descriptors \(([0-9]+) cache-optimized\).*#\1=\2(\3 optimizați)#' | tr '\n' ' ')| imagini cu TLV citite: $(grep -c 'thread-local variables: [0-9]* descriptors' "$E") | oprite de 15: $(grep -c 'names nothing in the template' "$E")"
NDL=$(awk '/USD world: NATIVE copy of/{if(c&&d)n++; c=1; d=0; next} /USD world:   #/{if(c&&$0~/bundle_dlopen/)d=1; next} {if(c&&d)n++; c=0; d=0} END{if(c&&d)n++; print n+0}' "$E")
echo "    imagini USD pe cod oaspete: $(grep -c 'hao: USD closure: .* runs as guest code' "$E") | copii native după decizie: $(grep -c 'USD world: NATIVE copy of' "$E") (R12: 62, toate din AppKit nativ → WritingTools) | din dlopen oaspete (bundle_dlopen): $NDL (R12: 0; trebuie 0) | clase ObjC duble: $(grep -c 'is implemented in both' "$E")"
echo "    16: dlopen-uri plasate ca oaspete: $(grep -c -E '^hao: guest dlopen /[^ ]*( \(alias of [^)]*\))?: (resident|OpenUSD|arm64e)' "$E") (module CoreUSDEdit: $(grep -c -E '^hao: guest dlopen /[^ ]*/CoreUSDEdit\.framework/Versions/A/module/[^ ]*: (resident|OpenUSD|arm64e)' "$E") din 55; prin alias: $(grep -c -E '^hao: guest dlopen /[^ ]* \(alias of ' "$E")), refuzate: $(grep -c -E '^hao: guest dlopen .*: refused' "$E"), lăsate la dyld nativ: $(grep -c -E '^hao: guest dlopen .*: native dyld \(' "$E")"
grep -E '^hao: guest dlopen /[^ ]* \(alias of ' "$E" | sort | uniq -c | sort -rn | head -6 | cut -c1-220 | sed 's/^/    alias: /'
grep -E '^hao: guest dlopen .*: native dyld \(' "$E" | sed -E 's/^hao: guest dlopen //' | sort | uniq -c | sort -rn | head -8 | cut -c1-220 | sed 's/^/    la dyld nativ: /'
grep -E '^hao: guest dlopen .*: refused' "$E" | head -3 | cut -c1-220 | sed 's/^/    ATENȚIE /'
echo "    OpenUSD: „[libArch]” $(grep -c 'libArch\]' "$E") | „TfDiagnosticType” $(grep -c TfDiagnosticType "$E") | importuri refuzate de punte: $(grep -E 'bridge: REFUSED call' "$E" | sed 's/.*REFUSED call to //' | awk '{print $1}' | sort -u | grep -c .)"
grep -E 'guest dylib not loaded|bridge: REFUSED call|hao-refusal' "$E" | head -3 | cut -c1-240 | sed 's/^/    ATENȚIE /'
PLC=$(grep -c "post-load callback 'USDLib_PostPluginLoadCallback' not found" "$E"); NRP=$(grep -c 'No renderer plugins found' "$E")
echo "    18: dlsym găsite în dependențe: oaspete $(grep -c 'found in a guest dependency (dyld order)' "$E"), native $(grep -c 'found in a native dependency (dyld order)' "$E") | USDLib_PostPluginLoadCallback găsit: $(grep -c 'dlsym _USDLib_PostPluginLoadCallback in .*: found in a' "$E")"
grep -E '^hao: dlsym .*: found in a (guest|native) dependency' "$E" | sed -E 's/^hao: dlsym ([^ ]+) in .*: found in a ([a-z]+) .*/\1 (\2)/' | sort | uniq -c | sort -rn | head -8 | cut -c1-200 | sed 's/^/      /'
echo "    OpenUSD plug-in: „post-load callback … not found” $PLC (R12: 1; trebuie 0) | „No renderer plugins found!” $NRP (R12: 1; trebuie 0) | „Coding Error” $(grep -c 'Coding Error' "$E")"
grep -E 'Coding Error|Runtime Error|Fatal Error' "$E" | sort | uniq -c | sort -rn | head -5 | cut -c1-220 | sed 's/^/      /'
grep -E 'signal [0-9]+ guest pc=' "$E" | head -2 | cut -c1-240 | sed 's/^/    abort (HAO_CRASH_TRACE): /'
if grep -q -E 'host fault sig=|signal [0-9]+ guest pc=' "$E"; then
  t 300 "$PY" -I "$M/in/gg_dsc_sym.py" "$C" "$E" "$KP/stiva-pv-$L.txt" < /dev/null > /dev/null 2>&1
  echo "    cadrele oaspete la cădere (numite din cache-ul arm64e): $(head -1 "$KP/stiva-pv-$L.txt" 2>/dev/null)"
  grep -E 'host fault sig=|signal [0-9]+ guest|^  g#[0-9]+ ' "$KP/stiva-pv-$L.txt" 2>/dev/null | head -16 | cut -c1-240 | sed 's/^/    /'
fi
if [ $VIU = 0 ]; then w=0; f=""
  while [ $w -lt 60 ] && [ -z "$f" ]; do sleep 5; w=$((w+5)); f=$(grep -l -E "\"pid\" *: *$pid[^0-9]" $(find "$DR" -maxdepth 1 -name '*.ips' -newer "$W/.s-pv$L" 2>/dev/null) /dev/null 2>/dev/null | head -1); done
  [ -n "$f" ] && { echo "    .ips $(basename "$f") (după $w s)"; ipsum "$f"; cp "$f" "$KP/"; } || echo "    .ips: niciunul în 60 s"
fi
grep -v -E '^hao: (dsc|type names|bind|load|guest|C\+\+|libc|USD)|^ *#[0-9]+ |^GG_' "$E" | grep -v '^[[:space:]]*$' | tail -10 | cut -c1-220 | sed 's/^/    stderr: /'
NB=$(grep -c -E '^hao: (dsc bind|lazy-loaded|mapped) ' "$E"); BLOC=""
if [ $VIU = 1 ] && [ -z "$WINS" ] && [ -f "$KP/sample-pv-$L.txt" ]; then
  echo "    firul principal (sample, primele cadre):"
  awk '/^Call graph:/{f=1;next} f&&/^ *[0-9]+ Thread_/{n++} f&&n==1' "$KP/sample-pv-$L.txt" | head -20 | sed -E 's/^ +//; s/^[+!:| ]+//' | cut -c1-150 | sed 's/^/      /'
  awk '/^Call graph:/{f=1;next} f&&/^ *[0-9]+ Thread_/{n++} f&&n==1' "$KP/sample-pv-$L.txt" | grep -q -E 'hao_load_main_image|load_image ' && [ "$NB" -lt 3 ] && BLOC=1
fi
if [ -n "$BLOC" ]; then VP="BLOCAT (Preview nu termină încărcarea imaginilor în 120 s)"
elif [ $VIU = 1 ] && [ -n "$WINS" ]; then VP="FEREASTRA (Preview ține fereastra cu cubul 120 s sub libhao $L)"
elif [ $VIU = 1 ]; then VP="VIU-FARA-FEREASTRA (Preview trăiește 120 s, fără fereastră)"
else why=$(grep -m1 -o -E 'REFUSED call to [^ ]+|call to unresolved import [^ ]+|guest dylib not loaded: .{0,120}' "$E" | cut -c1-200); VP="CADE ($RCP${why:+; $why})"; fi
echo "  Preview $L: $VP"; }
pv1 E; VPE=$VP
case "$VPE" in FEREASTRA*|VIU-FARA-FEREASTRA*)
  echo "=== 4b: aceeași probă pe D (S2fT + 15 r2 + 16 r2, fără 18), pe același sistem: martorul diferențial"
  pv1 D; VP="E $VPE | D $VP";; esac
VERDICT="$VM; Preview=$VP"
fin
REMOTE
mkdir -p "$OUT" && "${SCP[@]}" -r "$TARGET:Developer/GG-USDZR13/keep" "$OUT/" 2>/dev/null && echo "  date pe iMac: $OUT/keep ($(ls "$OUT/keep" 2>/dev/null | wc -l | tr -d ' ') fișiere)" || echo "  INFO datele nu au venit pe iMac"
"${SSH[@]}" 'rm -rf "${HOME:?}/Developer/GG-USDZR13"; [ -e "$HOME/Developer/GG-USDZR13" ] && echo "ATENȚIE: a rămas GG-USDZR13" || echo "ZERO LEFTOVERS"'
ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1
echo "GG_USDZ_R13_END $(date '+%F %T')"
} 2>&1 | ts | tee "$OUT/raport.txt"
echo; echo "Raport: $OUT/raport.txt"; grep -m1 -o 'GG_USDZ_R13=.*' "$OUT/raport.txt"

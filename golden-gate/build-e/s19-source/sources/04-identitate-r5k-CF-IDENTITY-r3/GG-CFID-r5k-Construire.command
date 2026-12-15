#!/bin/bash
# GG-CFID-r5k-Construire r3 (15.12.2026 16:50) — GG-ISS-010 (identitatea), cauza comună pentru GG-ISS-009 și GG-ISS-011 (SwiftPM / xcodebuild).
# NU INSTALEAZĂ NIMIC. Fără sudo. ≈5–10 min, automat. Pe MacBook se lucrează doar în ~/Developer/GG-CFID (șters la final).
# HAO: lythka și contributorii; rețeta identității r5j (GG-ISS075, KGP / HAO-X299 pentru 0004) rămâne neschimbată, r5k o extinde.
# CE ȘTIM (R3–R5, 15.12): un program arm64 pornit prin lansatorul HAO protejat se vede în CoreFoundation ca /usr/libexec/hao
#   (Bundle.main, numele procesului „hao”), deci swift-driver își caută uneltele lângă hao, cade pe CommandLineTools (fără x86_64)
#   și SwiftPM / xcodebuild nu găsesc „swift”. R5: scrierea drumului programului în variabilele CoreFoundation (_CFGetProcessPath /
#   _CFGetProgname) înainte de prima folosire repară Bundle.main și numele, chiar sub lansatorul instalat.
# REPARAȚIA SISTEMICĂ GG-HAO-CF-IDENTITY r3 (biblioteca de identitate HAO r5k = r5j + a2 r3; libhao și cache-urile AOT neatinse):
#   pentru ORICE program pornit prin lansatorul HAO, identitatea scrie drumul și numele programului în CoreFoundation
#   (1) după încărcarea imaginilor lui, înainte de inițializatorii și main-ul lui; (2) după orice dlopen care încarcă CoreFoundation târziu.
#   Fără nume de procese, fără căi speciale; în stub-urile încorporate (aplicații) nu face nimic: acolo drumul e deja al programului.
# r1 (16:23) și r2 (16:46): construirea a trecut de două ori (r5j reconstruită = cea instalată), dar un martor în afara sistemului nu se poate face:
#   lansatoarele construite aici nu arată defectul, iar /usr/libexec/hao are un steag de sistem pe care o copie nu-l poate avea (cp -p: chflags EPERM).
#   r3 face DOAR construirea și verificările statice și aduce r5k pe iMac; proba pe lansatorul real se face în GG-S19-Dupa, după S19.
# Pași: 0 (iMac) intrări fixate · 1 (MacBook) reconstruiește r5j și o compară cu identitatea instalată (dovada rețetei), apoi r5k:
#   aceleași exporturi, biblioteci, interpuneri, UUID-uri admise și mărci · 3 (iMac) r5k în GG-ETAPA2/build/ ca fișier candidat; zero rămășițe pe MacBook.
# Rezultat: GG-S18/CFID/rapoarte/CFID-r5k-<ora>.txt. Linia finală: GG_CFID_R5K=PASS|FAIL r5k_sha=…
set -u
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
G="$HOME/Desktop/Golden"; C="$G/GG-S18/CFID"; TARGET="${1:-}"
STAMP=$(date +%Y%m%d-%H%M%S); mkdir -p "$C/rapoarte" "$C/build"; OUT="$C/rapoarte/CFID-r5k-$STAMP.txt"
L="$C/build/lucru-$STAMP"; mkdir -p "$L" || { echo "STOP: nu pot crea $L"; exit 1; }
IDK="$G/GG-ETAPA2/build/libhao_identity-r5k.dylib"; ST=$(date +%s)
CP="/tmp/gg-cfid-%C"
[[ $EUID == 0 ]] && { echo 'Pornește comanda din contul obișnuit (fără sudo).'; exit 2; }
. "$G/GG-RETEA/gg-macbook.sh" || { echo "STOP: lipsește GG-RETEA/gg-macbook.sh"; exit 1; }; GG_MB_ORA=0
sha() { shasum -a 256 "$1" | awk '{print $1}'; }
exec > >(while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done | tee "$OUT") 2>&1
OP=$!
fin(){ echo "GG_CFID_R5K=$1${2:+ $2}"; echo "Raport: $OUT"; echo "Spune-mi „gata r5k”."; ssh -O exit -o ControlPath="$CP" "${TARGET:-x}" >/dev/null 2>&1
  exec >/dev/null 2>&1; i=0; while kill -0 "$OP" 2>/dev/null && [ $i -lt 150 ]; do sleep 0.1; i=$((i+1)); done; exit 0; }
echo "GG_CFID_R5K r3 start $(date '+%F %T')"

echo "=== pas 0: intrări fixate (iMac)"
DP=$(pgrep -f 'GG-S1[1-9]-(Dupa|Restart|Instalare|Pregatire|Final|AirDrop|Urmarire)\.command|GG-L1[0-9]-Construire\.command|GG-K1[a-z]-Construire\.command|GG-ISS0[0-9]{2}-[A-Za-z0-9-]+\.command' | tr '\n' ' ')
[ -z "${DP// /}" ] || { echo "STOP: altă comandă rulează încă pe iMac (pid $DP); las-o să termine, apoi pornește din nou"; fin FAIL; }
P1="$G/GG-SWIFT-CC-R5/GG-MODA-R1.patch"; H5H="$G/GG-ETAPA2/build/r5h/gg_cache_provider.h"; IDJ="$G/GG-ETAPA2/build/libhao_identity-r5j.dylib"
A="$G/GG-ISS075-AKS57-R1"; AH="$A/src/gg_aks57.h"; I5J="$A/src/native_bundle_identity-r5j.gg.c"; MO="$A/test/mo.pl"
K="$G/GG-METAL-KEPLER-R1-Candidat/source"
I5K="$C/src/native_bundle_identity-r5k.gg.c"; A2="$C/src/a2-GG-HAO-CF-IDENTITY-r3.patch"
pin(){ [ "$(sha "$1" 2>/dev/null)" = "$2" ] && echo "  neschimbat: ${1#$G/} ${2:0:8}" || { echo "STOP: $1 lipsește sau nu are sha256 ${2:0:8}…"; fin FAIL; }; }
pin "$P1" cbd6270897004794775ef40ec33185250699d739ba2bef624f2c42625f0b097e
pin "$H5H" 01fe82dbb2c2ce6672aa5a68d7d4a2172af77880672eea6e0e17f0f73c2537cb
pin "$AH" 792dbcaa5c63c3520f1d8399b91c65007485fcad307feea44d826d06e29ea71d
pin "$I5J" fbf5cf87e33f3d54121ccedee3d99b1552ae377ee4d2b5dbeae5dba0d21f9ae6
pin "$MO" bf3753b9f7f337920c5d108227675d5a81b00426548ec87812e9f2b604281885
pin "$IDJ" 3f3fa2282dbcf742497433f978eaba9710704d45b4cc4fec4689a5adc62e8800
pin "$I5K" b5866a0a7d6cd20052ba148b53f9754aa08f3aa84add9f4a42fae6a4b30f21b3
pin "$A2" 2d2ead91e653d1ea1440bc2d55c7176b08dbaf8e594fcba7b5dfe461222a5e6b
for f in "$K/archive_guard.h" "$K/gg_archive_activation.h" "$K/gg_kepler_activation.h"; do [ -f "$f" ] || { echo "STOP: lipsește $f"; fin FAIL; }; done
n=$(diff "$I5J" "$I5K" | grep -c '^[<>]'); echo "  r5j→r5k: $n linii schimbate în native_bundle_identity (dlopen anunță identitatea după fiecare încărcare); process_identity.c primește a2 r3"
echo "=== pas 1: pe MacBook (≈5–10 min, maximum 40, automat; nimic instalat)"
# xfind rulează și în shell-ul de login al MacBook-ului (zsh sau bash), deci fără construcții doar-bash
read -r -d '' XFIND <<'XF'
xok(){ [ -x "$1/Contents/Developer/usr/bin/xcodebuild" ] && [ -x "$1/Contents/Developer/Toolchains/XcodeDefault.xctoolchain/usr/bin/swift" ]; }
xfind(){
  for a in "$HOME/Library/Application Support/GoldenGate/Xcode-Real/Xcode-27.2.app" "/Applications/Xcode-27.2.app"; do xok "$a" && { echo "$a"; return 0; }; done
  xs=$(xcode-select -p 2>/dev/null)
  if [ -n "$xs" ] && [ -x "$xs/usr/bin/xcodebuild" ]; then
    rp=$(perl -MCwd -e 'print Cwd::abs_path($ARGV[0])' "$xs/usr/bin/xcodebuild" 2>/dev/null); a=${rp%/Contents/Developer/usr/bin/xcodebuild}
    [ -n "$rp" ] && [ "$a" != "$rp" ] && xok "$a" && { echo "$a"; return 0; }
  fi
  return 1; }
xver(){ perl -0ne 'print $1 if /CFBundleShortVersionString<\/key>\s*<string>([^<]*)/' "$1/Contents/version.plist" 2>/dev/null; }
XF
read -r -d '' REMOTE <<'EOF'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
M="$HOME/Developer/GG-CFID"; PATH0="$PATH"
echo "VIATA_CFID $(date '+%F %T') pid $$"
cd "$M" || { echo "STOP: nu pot intra în $M"; echo GG_CFID_REMOTE_END; exit 1; }
exec > >(while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done) 2>&1
touch "$M/t0"
t(){ perl -e 'my $s=shift; my $p=fork; if(!$p){setpgrp(0,0); exec @ARGV or exit 127} $SIG{ALRM}=sub{kill "KILL",-$p; exit 124}; alarm $s; waitpid $p,0; my $r=$?; exit(($r & 127) ? 128+($r & 127) : $r>>8)' "$@"; }
PASS=0; FAIL=0; ok(){ PASS=$((PASS+1)); echo "  PASS $1"; }; ko(){ FAIL=$((FAIL+1)); echo "  FAIL $1"; }; inf(){ echo "  INFO $1"; }
flt(){ grep -a -v -E '^(hao-swift-audit|GG_E_R[0-9]+_ABI|GG_KEPLER|hao: unresolved import|hao\[[^]]*\] *Swift value (survey|report))|Swift value report-only'; }
CAND="$HOME/Library/Caches/org.swift.swiftpm $HOME/Library/org.swift.swiftpm $HOME/.swiftpm $HOME/Library/Caches/com.apple.dt.xcodebuild $HOME/Library/Developer/Xcode/DerivedData"
NOI=""; for c in $CAND; do [ -e "$c" ] || NOI="$NOI $c"; done
mine(){ for p in $(pgrep -f 'XcodeDefault.xctoolchain|Xcode-27.2.app|GG-CFID/(id-[jk]/|a/|k/)' 2>/dev/null); do [ "$p" = $$ ] && continue; d=$(lsof -a -p $p -d cwd -Fn 2>/dev/null | sed -n 's/^n//p'); case "$d" in "$M"|"$M"/*) echo $p;; esac; done; }
clean(){ for p in $(mine); do kill -9 $p 2>/dev/null; done; sleep 1; r=$(mine | tr '\n' ' '); [ -z "${r// /}" ] || echo "  ATENȚIE rămas: $r"; }
fin_r(){ cd "$M"; clean
  for c in $NOI; do [ -e "$c" ] && { rm -rf "$c"; echo "  șters (creat acum): ${c#$HOME/}"; }; done
  DD="$HOME/Library/Developer/Xcode/DerivedData"; [ -d "$DD" ] && find "$DD" -maxdepth 1 -name 'ggpkg-*' -newer "$M/t0" -print 2>/dev/null | while read -r d; do rm -rf "$d"; echo "  șters (creat acum): DerivedData/${d##*/}"; done
  rm -rf "$M/a" "$M/k" "$M/id-j" "$M/id-k" "$M/sysj" "$M/sysk" "$M/T" "$M/P15"
  rest=$(pgrep -fl 'Contents/Developer/(usr/bin/xcodebuild|Toolchains)|SWBBuildService' 2>/dev/null | cut -c1-160 | head -5)
  [ -n "$rest" ] && { echo "  INFO procese Xcode încă vii (nu le opresc, pot fi ale lui Alex):"; echo "$rest" | sed 's/^/    /'; }
  echo "=== rezumat MacBook: PASS $PASS / FAIL $FAIL"; [ "$FAIL" = 0 ] && echo "GG_CFID_MB=PASS" || echo "GG_CFID_MB=FAIL"; echo GG_CFID_REMOTE_END; exit 0; }
XAPP=$(xfind) || { ko "nu găsesc Xcode pe MacBook"; fin_r; }
DEV="$XAPP/Contents/Developer"; XT="$DEV/Toolchains/XcodeDefault.xctoolchain"; TC="$XT/usr/bin"; XB="$DEV/usr/bin/xcodebuild"
SDK="$DEV/Platforms/MacOSX.platform/Developer/SDKs/MacOSX27.2.sdk"; [ -d "$SDK" ] || SDK="$DEV/Platforms/MacOSX.platform/Developer/SDKs/MacOSX.sdk"
unset DEVELOPER_DIR SDKROOT CCC_OVERRIDE_OPTIONS SWIFT_EXEC SWIFT_DRIVER_SWIFT_EXEC SWIFT_DRIVER_SWIFT_FRONTEND_EXEC

echo "=== pas 1: r5j (reproducere) și r5k (aceeași rețetă, pe MacBook)"
S0="$HOME/Developer/GG-RECON-R1/source"; X="$HOME/Developer/GoldenGate-XCRUN-R1"
SDKC=$(ls -d /Library/Developer/CommandLineTools/SDKs/MacOSX27*.sdk 2>/dev/null | tail -1)
if [ -x "$X/toolchain/clang" ]; then CC="$X/toolchain/clang"; export PATH="$X/bin:$PATH"; else CC="xcrun --sdk macosx clang"; fi
for f in "$S0/src/process_identity.c" "$S0/src/main.c" "$S0/src/oslog.c" "$S0/include" "$SDKC" in/a1.patch in/a2.patch in/r5j.gg.c in/r5k.gg.c in/gg_aks57.h in/mo.pl in/h/gg_cache_provider.h; do [ -e "$f" ] || { ko "lipsește $f"; fin_r; }; done
mkdir -p a/src k/src; cp "$S0/src/main.c" "$S0/src/process_identity.c" a/src/; (cd a && patch -p1 -s < ../in/a1.patch) || { ko "patch-ul MODA-R1 nu se aplică"; fin_r; }
[ "$(shasum -a 256 a/src/process_identity.c | cut -d' ' -f1)" = a960cc3d1a2b3bda50fde7e3283ef85f1665ae9f36089b714777c0d12a1c8f93 ] && ok "S0 + MODA-R1 = process_identity.c a960cc3d (baza lui a2)" || { ko "process_identity.c după MODA-R1 nu e a960cc3d"; fin_r; }
cp a/src/process_identity.c k/src/; (cd k && patch -p1 -s < ../in/a2.patch) || { ko "a2 r3 nu se aplică"; fin_r; }
[ "$(shasum -a 256 k/src/process_identity.c | cut -d' ' -f1)" = c30b8e9cc50ffdd2f6bc2bf3c6a9baaee81370c96373c9643b83487cf7c3c365 ] && ok "+ a2 GG-HAO-CF-IDENTITY r3 = process_identity.c c30b8e9c (exact sursa simulată)" || { ko "process_identity.c după a2 nu e c30b8e9c"; fin_r; }
F=(-arch x86_64 -isysroot "$SDKC" -mmacosx-version-min=27.0 -march=x86-64-v2 -O2 -Wall -Wextra -Wno-unused-parameter -Wno-missing-field-initializers -I "$S0/include")
bid(){ local n=$1 pi=$2 src=$3; shift 3; rm -rf id-$n; mkdir -p id-$n/o; cp "$pi" "$S0/src/oslog.c" in/*.h id-$n/; cp "$src" id-$n/native_bundle_identity.gg.c; cp in/h/gg_cache_provider.h id-$n/gg_cache_provider.h
  for f in process_identity oslog native_bundle_identity.gg; do t 300 $CC "${F[@]}" -I id-$n -c id-$n/$f.c -o id-$n/o/$f.o 2>id-$n/o/$f.log || { tail -8 id-$n/o/$f.log | cut -c1-200; return 1; }; done
  t 200 $CC "${F[@]}" -dynamiclib -install_name @rpath/libhao_identity.dylib -Wl,-not_for_dyld_shared_cache id-$n/o/process_identity.o id-$n/o/oslog.o id-$n/o/native_bundle_identity.gg.o -lobjc "$@" -Wl,-U,_hao_cli_routed_start_version -o id-$n/libhao_identity.dylib 2>id-$n/o/link.log || { tail -6 id-$n/o/link.log; return 1; }
  codesign -s - -f id-$n/libhao_identity.dylib >/dev/null 2>&1; }
bid j a/src/process_identity.c in/r5j.gg.c -framework IOKit || { ko "r5j (reproducere) nu s-a construit"; fin_r; }
bid k k/src/process_identity.c in/r5k.gg.c -framework IOKit || { ko "r5k nu s-a construit"; fin_r; }
for f in process_identity native_bundle_identity.gg; do
  nw=$(grep 'warning:' id-k/o/$f.log | sed 's/^[^:]*:[0-9]*:[0-9]*: //' | grep -v -x -F -f <(grep 'warning:' id-j/o/$f.log | sed 's/^[^:]*:[0-9]*:[0-9]*: //') | sort -u)
  [ -z "$nw" ] && ok "r5k: niciun avertisment nou în $f.c" || { inf "avertismente noi în $f.c:"; printf '%s\n' "$nw" | head -4 | cut -c1-200 | sed 's/^/    /'; }; done
IS=$(shasum -a 256 /usr/lib/hao/libhao_identity.dylib | cut -d' ' -f1); RJ=$(shasum -a 256 id-j/libhao_identity.dylib | cut -d' ' -f1); RK=$(shasum -a 256 id-k/libhao_identity.dylib | cut -d' ' -f1)
echo "  instalată ${IS:0:16} | r5j reconstruită ${RJ:0:16} | r5k ${RK:0:16} ($(stat -f %z id-k/libhao_identity.dylib) B; r5j $(stat -f %z id-j/libhao_identity.dylib) B)"
[ "$IS" = 3f3fa2282dbcf742497433f978eaba9710704d45b4cc4fec4689a5adc62e8800 ] && ok "identitatea instalată = r5j 3f3fa228 (S15)" || ko "identitatea instalată nu e r5j 3f3fa228 (${IS:0:8})"
[ "$RJ" = "$IS" ] && ok "reproducere: r5j reconstruită acum = identitatea instalată (rețeta e aceeași)" || ko "r5j reconstruită ≠ instalată: rețeta s-a schimbat, r5k nu e de încredere"
[ "$RK" != "$RJ" ] && ok "r5k e un fișier nou (alt sha)" || ko "r5k identic cu r5j (a2 nu a intrat)"
mo(){ perl in/mo.pl "$@"; }
mo id-j/libhao_identity.dylib e | sort > e0; mo id-k/libhao_identity.dylib e | sort > e1
[ "$(grep -c . e0)" -ge 10 ] || ko "mo.pl nu a citit exporturile lui r5j"
cmp -s e0 e1 && ok "r5k: aceleași exporturi ca r5j ($(wc -l < e0 | tr -d ' ')); hao_identity_cf_late e ascunsă" || ko "r5k: exporturi diferite: $(diff e0 e1 | tr '\n' ' ' | cut -c1-200)"
mo id-j/libhao_identity.dylib l > d0; mo id-k/libhao_identity.dylib l > d1
[ "$(grep -c . d0)" -ge 2 ] && cmp -s d0 d1 && ok "r5k: aceleași biblioteci ca r5j ($(grep -c . d0))" || ko "r5k: biblioteci diferite: $(diff d0 d1 | grep '^[<>]' | tr '\n' ' ' | cut -c1-200)"
ij=$(mo id-j/libhao_identity.dylib i 2>&1); ik=$(mo id-k/libhao_identity.dylib i 2>&1)
case "$ij$ik" in *[!0-9]*|'') ko "mo.pl nu a citit secțiunea __interpose ($ij / $ik)";; *) [ "$ij" = "$ik" ] && ok "r5k: aceleași interpuneri ca r5j ($ik)" || ko "r5k: __interpose $ij → $ik";; esac
mo id-j/libhao_identity.dylib u | sort > u0; mo id-k/libhao_identity.dylib u | sort > u1
nu=$(comm -13 u0 u1 | tr '\n' ' '); bad=$(comm -13 u0 u1 | grep -v -x -E '_dlopen|_dlsym|_dlclose|_strdup|_strrchr' | tr '\n' ' ')
[ "$(grep -c . u0)" -ge 10 ] && [ -z "${bad// /}" ] && ok "r5k: importuri noi doar din dyld/libc: ${nu:-niciunul}" || ko "r5k: importuri noi neașteptate: ${bad:-?} (u0 $(grep -c . u0))"
for m in _CFGetProcessPath _CFGetProgname; do c0=$(grep -a -c "$m" id-j/libhao_identity.dylib); c1=$(grep -a -c "$m" id-k/libhao_identity.dylib)
  [ "$c0" = 0 ] && [ "$c1" -ge 1 ] && ok "r5k conține „${m}” (r5j nu)" || ko "„${m}”: r5j $c0, r5k $c1"; done
grep -a -q '/System/Library/Frameworks/CoreFoundation.framework/CoreFoundation' id-k/libhao_identity.dylib && ok "r5k numește CoreFoundation după drumul lui de sistem" || ko "r5k: lipsește drumul CoreFoundation"
for u in bac8cc00a717302d d75133438ee13fab eca7a4a4cef73969 41549e3b08273def 17b4a9e9cf233f07 f68f36c2acb33658 4def3949bef53069; do
  perl -0777 -e 'my $h=pack("H*",shift); local $/; my $b=<STDIN>; exit(index($b,$h)<0)' "$u" < id-k/libhao_identity.dylib && ok "r5k admite UUID-ul ${u:0:8}" || ko "r5k nu conține UUID-ul ${u:0:8}"; done
for m in GG_E_AKS57 GG_E_AKS_BADARG AppleKeyStore GG_E_R5I_ARCHIVE gg_metal_abi_status /usr/lib/hao/libGGMetalABI.dylib; do
  grep -a -q "$m" id-k/libhao_identity.dylib && ok "r5k păstrează „${m}” (r5j)" || ko "r5k: lipsește „${m}”"; done
pn_=0; for w in sharingd xcodebuild swift-driver swift-build; do a5=$(grep -a -c "$w" id-j/libhao_identity.dylib); a6=$(grep -a -c "$w" id-k/libhao_identity.dylib)
  [ "$a5" = "$a6" ] || { pn_=1; ko "r5k adaugă un nume de proces ($w: $a5 → $a6)"; }; done
[ $pn_ = 0 ] && ok "r5k nu leagă reparația de un proces anume (sharingd, xcodebuild, swift-driver, swift-build: aceleași apariții ca r5j)"
[ "$FAIL" = 0 ] || { ko "pasul 1 are erori: testele cu lansatoare nu mai rulează"; fin_r; }

export PATH="$PATH0"
echo "== păstrez r5k pentru iMac"
mkdir -p keep && cp id-k/libhao_identity.dylib keep/libhao_identity-r5k.dylib && [ "$(shasum -a 256 keep/libhao_identity-r5k.dylib | cut -d' ' -f1)" = "$RK" ] && echo "  r5k ${RK:0:16} gata de adus pe iMac" || ko "copia r5k pentru iMac"
fin_r
EOF
gg_mb_gaseste "$TARGET" || { echo "STOP: MacBook-ul nu e găsit în rețea"; fin FAIL; }; TARGET=$GG_MB_TINTA
SSH=(ssh -o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=20 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=45m "${GG_MB_SSHID[@]}" "$TARGET")
SCP=(scp -q -o ControlPath="$CP" "${GG_MB_SSHID[@]}")
echo ">>> Parola MacBook-ului pentru SSH (o singură dată):"
"${SSH[@]}" true </dev/null || { echo "STOP: MacBook-ul nu răspunde prin SSH; pe MacBook nu s-a pornit nimic"; fin FAIL; }
gg_mb_noteaza "$("${SSH[@]}" 'scutil --get LocalHostName' 2>/dev/null </dev/null)"
r(){ perl -e 'alarm shift; exec @ARGV' "$1" "${SSH[@]}" "export PATH=/usr/bin:/bin:/usr/sbin:/sbin; $2" 2>/dev/null < /dev/null; }
busy=$(r 30 'pgrep -f "Developer/GG-[A-Z0-9]+[-/]|gg_userservice_relay|/tmp/gg-(a28|dif|s8|s9|s10|s16|s17|s18|s19|avcq|l13|spm|cfid)" | tr "\n" " "; pgrep -x make | tr "\n" " "')
[ -z "${busy// /}" ] || { echo "STOP: pe MacBook rulează altă probă sau o compilare (pid $busy). N-o întrerup; rulează din nou după ce se termină."; fin FAIL; }
x=$(r 30 "$XFIND"$'\n''a=$(xfind) && echo "DA $a | $(xver "$a")"')
case "$x" in "DA "*) echo "Xcode pe MacBook: ${x#DA }";;
  *) echo "STOP: pe MacBook nu găsesc Xcode cu xcodebuild și swift (căutat în ~/Library/Application Support/GoldenGate/Xcode-Real, /Applications/Xcode-27.2.app și ținta lui xcode-select)"; fin FAIL;; esac
REMOTE="$XFIND"$'\n'"$REMOTE"
r 30 'rm -rf "$HOME/Developer/GG-CFID"; mkdir -p -m 700 "$HOME/Developer/GG-CFID/in/h"'
"${SCP[@]}" "$P1" "$TARGET:Developer/GG-CFID/in/a1.patch" && "${SCP[@]}" "$A2" "$TARGET:Developer/GG-CFID/in/a2.patch" && \
"${SCP[@]}" "$I5J" "$TARGET:Developer/GG-CFID/in/r5j.gg.c" && "${SCP[@]}" "$I5K" "$TARGET:Developer/GG-CFID/in/r5k.gg.c" && \
"${SCP[@]}" "$K"/*.h "$AH" "$TARGET:Developer/GG-CFID/in/" && "${SCP[@]}" "$MO" "$TARGET:Developer/GG-CFID/in/mo.pl" && \
"${SCP[@]}" "$H5H" "$TARGET:Developer/GG-CFID/in/h/gg_cache_provider.h" \
  || { echo "STOP: copierea pe MacBook a eșuat"; r 30 'rm -rf "$HOME/Developer/GG-CFID"'; fin FAIL; }
rk=$(r 60 'cd "$HOME/Developer/GG-CFID/in" && shasum -a 256 a1.patch a2.patch r5j.gg.c r5k.gg.c gg_aks57.h mo.pl h/gg_cache_provider.h | cut -c1-64 | tr "\n" " "')
ex="$(sha "$P1") $(sha "$A2") $(sha "$I5J") $(sha "$I5K") $(sha "$AH") $(sha "$MO") $(sha "$H5H") "
[ "$rk" = "$ex" ] && echo "intrările copiate pe MacBook (7 fișiere, SHA identic)" || { echo "STOP: copiile de pe MacBook diferă"; r 30 'rm -rf "$HOME/Developer/GG-CFID"'; fin FAIL; }
st=$(printf '%s' "$REMOTE" | "${SSH[@]}" 'cat > "$HOME/Developer/GG-CFID/p.sh"; nohup bash "$HOME/Developer/GG-CFID/p.sh" > /tmp/gg-cfid.txt 2>&1 & echo "@@PID $!"' 2>&1)
RP=$(printf '%s\n' "$st" | sed -n 's/^@@PID \([0-9][0-9]*\)$/\1/p' | tail -1)
[ -n "$RP" ] || { echo "STOP: pornirea pe MacBook a eșuat: $st"; r 30 'rm -rf "$HOME/Developer/GG-CFID"'; fin FAIL; }
echo "pornit pe MacBook (pid $RP); aștept prima linie (maximum 30 s)"
ok=0; for i in 1 2 3 4 5 6; do sleep 5; r 20 'grep -q "^VIATA_CFID" /tmp/gg-cfid.txt' && { ok=1; break; }; done
if [ $ok = 0 ]; then
  echo "STOP: testul de viață a eșuat (fără prima linie în 30 s). Stare:"
  r 30 "ps -o pid,etime,stat,command -p $RP 2>&1 | cut -c1-200; head -c 600 /tmp/gg-cfid.txt; kill -9 $RP 2>/dev/null; rm -rf \$HOME/Developer/GG-CFID /tmp/gg-cfid.txt" | sed 's/^/    /'
  fin FAIL
fi
L1="$L/remote.txt"; touch "$L1"
n=0; done_=0; t0=$(date +%s); last=$t0; lp=$t0
while [ $(( $(date +%s)-t0 )) -lt 2400 ]; do
  sleep 5
  chunk=$(r 30 "f=/tmp/gg-cfid.txt; c=\$(wc -l < \$f 2>/dev/null | tr -d ' '); c=\${c:-0}; [ \$c -gt $n ] && sed -n \"$((n+1)),\${c}p\" \$f; echo \"@@C \$c\"; kill -0 $RP 2>/dev/null && echo '@@VIU 1' || echo '@@VIU 0'") || continue
  c=$(printf '%s\n' "$chunk" | sed -n 's/^@@C \([0-9][0-9]*\)$/\1/p' | tail -1); [ -n "$c" ] || continue
  new=$(printf '%s\n' "$chunk" | grep -v '^@@' | grep -v '^$'); [ -n "$new" ] && printf '%s\n' "$new" | tee -a "$L1"
  [ "$c" -gt "$n" ] && { n=$c; last=$(date +%s); lp=$last; }
  printf '%s\n' "$chunk" | grep -q GG_CFID_REMOTE_END && { done_=1; break; }
  if printf '%s\n' "$chunk" | grep -q '^@@VIU 0'; then
    sleep 2; rest=$(r 30 "sed -n '$((n+1)),\$p' /tmp/gg-cfid.txt"); [ -n "$rest" ] && printf '%s\n' "$rest" | tee -a "$L1"
    printf '%s\n' "$rest" | grep -q GG_CFID_REMOTE_END && { done_=1; break; }
    echo "STOP: procesul de pe MacBook (pid $RP) nu mai există și n-a ajuns la final"; break
  fi
  now=$(date +%s); [ $((now-last)) -ge 60 ] && [ $((now-lp)) -ge 60 ] && { lp=$now; echo "(puls) $(( (now-last) ))s fără linii noi, total $(( (now-t0)/60 )) min"; }
done
echo "=== pas 3: r5k pe iMac și curățarea MacBook-ului"
if [ $done_ = 1 ] && grep -a -q 'GG_CFID_MB=PASS' "$L1"; then
  "${SCP[@]}" "$TARGET:Developer/GG-CFID/keep/libhao_identity-r5k.dylib" "$IDK.nou" 2>/dev/null && mv -f "$IDK.nou" "$IDK" \
    && echo "  IDENTITATE r5k pe iMac (candidat, neinstalat): ${IDK#$G/} sha $(sha "$IDK")" || echo "  FAIL identitatea r5k nu a ajuns pe iMac"
fi
CL=""; if [ $done_ = 1 ]; then CL=$(r 30 'rm -rf "$HOME/Developer/GG-CFID" /tmp/gg-cfid.txt; ls -d "$HOME/Developer/GG-CFID" /tmp/gg-cfid.txt 2>/dev/null || echo "curățare MacBook: ZERO LEFTOVERS"'); echo "$CL"
else echo "ATENȚIE: proba n-a terminat normal; ieșirea rămâne pe MacBook în /tmp/gg-cfid.txt și ~/Developer/GG-CFID"; fi
echo "=== rezumat"
grep -a -E '^\[[0-9:]+\] +(PASS|FAIL|INFO) ' "$L1" | sed 's/^\[[0-9:]*\] *//' | grep -c '^PASS' | sed 's/^/  verificări PASS pe MacBook: /'
grep -a -E '^\[[0-9:]+\] +FAIL ' "$L1" | sed 's/^\[[0-9:]*\] *//; s/^/  /' | head -8
mot=""
[ $done_ = 1 ] || mot="proba de pe MacBook nu s-a terminat"
[ -z "$mot" ] && ! grep -a -q 'GG_CFID_MB=PASS' "$L1" && mot="$(grep -a -m1 -E '^\[[0-9:]+\] +FAIL ' "$L1" | sed 's/^\[[0-9:]*\] *//')"
[ -z "$mot" ] && ! printf '%s' "$CL" | grep -q 'ZERO LEFTOVERS' && mot="MacBook-ul nu e curat"
[ -z "$mot" ] && ! [ -f "$IDK" ] && mot="r5k lipsă pe iMac"
[ -z "$mot" ] && [ "$(stat -f %m "$IDK" 2>/dev/null || echo 0)" -lt "$ST" ] && mot="r5k din altă rulare"
echo "=== ce înseamnă"
if [ -z "$mot" ]; then
  echo "  r5k e construită cu rețeta dovedită (r5j reconstruită = cea instalată) și trece toate verificările statice; e pe iMac ca fișier candidat."
  echo "  Pasul următor (doar cu acordul lui Alex): S19 = instalarea unui singur fișier, /usr/lib/hao/libhao_identity.dylib r5j → r5k, ca S15;"
  echo "  proba pe lansatorul real (Bundle.main, swift-driver, legarea x86_64, SwiftPM, xcodebuild) se face în GG-S19-Dupa."
  fin PASS "r5k_sha=$(sha "$IDK")"
else
  echo "  Nimic instalat. Motiv: $mot"
  fin FAIL "motiv=$(printf '%s' "$mot" | tr '\n' ' ' | cut -c1-200)"
fi

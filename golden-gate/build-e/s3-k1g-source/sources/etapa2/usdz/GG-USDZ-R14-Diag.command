#!/bin/bash
# GG-USDZ-R14 Diag (09.12, GG-ISS-032 + GG-ISS-057) — PROBĂ PRIVATĂ, NIMIC INSTALAT. MacBook prin SSH, fără sudo, o singură parolă.
# /usr/lib/hao, /usr/libexec/hao, Cryptex, macOS, OCLP, PSP, EFI neatinse. Pe MacBook se lucrează doar în ~/Developer/GG-USDZR14
# (șters la final; datele rămân pe iMac). Durată ~12–16 min.
# R13 (23:09): patch 18 PASS; Preview sub E cade după 66 s, SIGABRT în malloc_report, la prima desenare a vederii 3D
# (-[MTKView draw] → swift_once din RealityFoundation → CoreRE), ultimul apel objc_release(0x…648), adresă nealiniată la 16;
# mesajul alocatorului nu a apărut (stderr e fișier), jurnalul e ilizibil (ISS-057).
#   1  arborele E din R13 (S2fT + 15 r2 + 16 r2 + 18) + T-STEP-SEL r1 (DOAR PROBĂ: inelul pașilor 16 → 512, cu x1, x2, selectorul
#      mesajului ObjC și rezultatul fiecărui apel) → libhao „E-T” și hao-r.
#   2  Preview + cubul USDZ sub hao-r + E-T, 120 s, cu MallocDebugReport=stderr (mesajul exact al alocatorului); dacă tot cade,
#      încă o rulare cu NSZombieEnabled=YES (un obiect ObjC eliberat de două ori își spune clasa).
#   3  plăcile Metal ale MacBook-ului (familiile Mac2/Common/Metal3, placa implicită) și decodarea video hardware HEVC/H.264,
#      cu un program nativ compilat pe iMac.
#   4  fișierele de șiruri ale cache-urilor din /private/var/db/uuidtext/dsc (8B9DEF43 = cache-ul R7R4R1, 262FA161) copiate pe
#      iMac, doar citire: referința pentru generatorul GG-DIAG-DSC-UUIDTEXT (ISS-057).
# Linia de verdict: GG_USDZ_R14=<rezultat Preview>; ultima: GG_USDZ_R14_END.
set -u
G="$HOME/Desktop/Golden"; D="$G/GG-ETAPA2"; U="$D/usdz"; S=$(date +%Y%m%d-%H%M%S); OUT="$U/r14-$S"; mkdir -p "$OUT"
P6="$G/GG-AIRDROP-R1/GENRES-BARE-r1/06-GENRES-BARE-r1.patch"; P7="$G/GG-AIRDROP-R1/GENRES-BARE-r1/07-STUB-BINDER-QUIET-r1.patch"
P8="$D/libhao/08-CXXSTR-VEC-r1.patch"; P9="$D/libhao/09-CXX-TYPEINFO-r1.patch"; P10="$D/libhao/10-USD-GUEST-r4.patch"; P11="$D/libhao/11-SWIFT-LAYOUT-STATE-r1.patch"; P12="$D/libhao/12-OBJC-DATA-MASK-r1.patch"; P13="$D/libhao/13-DYLD-IMAGE-NOTIFY-r1.patch"; P14="$D/libhao/14-OBJC-BATCH-PREPARE-r1.patch"; PT="$U/T-GUEST-STIVA-r1.patch"
P15="$D/libhao/15-DSC-TLV-TEMPLATE-r2.patch"; P16B="$D/libhao/16-GUEST-DLOPEN-PLACEMENT-r2.patch"; P18="$D/libhao/18-GUEST-DLSYM-DEPENDENTS-r1.patch"; PSS="$U/T-STEP-SEL-r1.patch"; PMV="$U/gg-mtlvt.m"
CUB="$G/GG-MBP91-R49/gg-cub.usdz"; WIN="$G/GG-MBP91-R49/gg-win.c"; CP="/tmp/gg-usdzr14-%C"
ts(){ while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done; }
{
echo "GG_USDZ_R14 start $(date '+%F %T')"
for f in "$P6" "$P7" "$P8" "$P9" "$P10" "$P11" "$P12" "$P13" "$P14" "$PT" "$P15" "$P16B" "$P18" "$PSS" "$PMV" "$CUB" "$WIN"; do [ -f "$f" ] || { echo "STOP: lipsește $f"; exit 1; }; done
pin(){ [ "$(shasum -a 256 "$1" | cut -c1-8)" = "$2" ] || { echo "STOP: $1 nu are sha256 $2…"; exit 1; }; }
pin "$P6" 62e038eb; pin "$P7" 44704b34; pin "$P8" 14ca3a53; pin "$P9" d5cf2fdd; pin "$P10" 1e4488cd; pin "$P11" 56a6c236; pin "$P12" cedcc836; pin "$P13" 4a451966; pin "$P14" 063f1b6f; pin "$PT" 78895fc9
pin "$P15" f24f92db; pin "$P16B" 1d8d7acc; pin "$P18" e491740a; pin "$PSS" 833d254b
echo "=== 0: programele ajutătoare, compilate pe iMac (x86_64 nativ)"
B="$OUT/b"; mkdir -p "$B"
xcrun clang -arch x86_64 -O1 "$WIN" -framework CoreGraphics -framework CoreFoundation -o "$B/gg-win" 2>"$B/g-win.log" && codesign -f -s - "$B/gg-win" >/dev/null 2>&1 || { tail -4 "$B/g-win.log"; echo "STOP: gg-win"; exit 1; }
xcrun clang -arch x86_64 -O1 -fobjc-arc -mmacosx-version-min=13.0 "$PMV" -framework Foundation -framework Metal -framework VideoToolbox -framework CoreMedia -o "$B/gg-mtlvt" 2>"$B/g-mtlvt.log" && codesign -f -s - "$B/gg-mtlvt" >/dev/null 2>&1 || { tail -6 "$B/g-mtlvt.log"; echo "STOP: gg-mtlvt nu se compilează"; exit 1; }
echo "  gg-win $(shasum -a 256 "$B/gg-win" | cut -c1-8) | gg-mtlvt $(shasum -a 256 "$B/gg-mtlvt" | cut -c1-8)"
. "$G/GG-RETEA/gg-macbook.sh" || { echo "STOP: lipsește GG-RETEA/gg-macbook.sh"; exit 1; }
gg_mb_gaseste "${1:-}" || { echo "STOP: MacBook-ul nu a fost găsit în rețea"; exit 1; }; TARGET="$GG_MB_TINTA"
SSH=(ssh -o ControlPath="$CP" -o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=40 "${GG_MB_SSHID[@]}" "$TARGET")
SCP=(scp -q -o ControlPath="$CP" "${GG_MB_SSHID[@]}")
echo "=== conexiune MacBook (singura parolă)"
ssh -o ControlMaster=yes -o ControlPath="$CP" -o ControlPersist=90m -o ConnectTimeout=30 "${GG_MB_SSHID[@]}" -fN "$TARGET" || { echo "STOP: SSH"; exit 1; }
busy=$("${SSH[@]}" 'pgrep -f "Developer/GG-[A-Z0-9]+[-/]" | tr "\n" " "; pgrep -x make | tr "\n" " "' 2>/dev/null)
[ -z "${busy// /}" ] || { echo "STOP: pe MacBook rulează altă probă sau o compilare (pid $busy). N-o întrerup; rulează din nou după ce se termină."; ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1; exit 1; }
"${SSH[@]}" 'rm -rf "${HOME:?}/Developer/GG-USDZR14"; mkdir -p "${HOME:?}/Developer/GG-USDZR14/in"' && \
"${SCP[@]}" "$P6" "$P7" "$P8" "$P9" "$P10" "$P11" "$P12" "$P13" "$P14" "$PT" "$P15" "$P16B" "$P18" "$PSS" "$CUB" "$B/gg-win" "$B/gg-mtlvt" "$TARGET:Developer/GG-USDZR14/in/" || { echo "STOP: copierea pe MacBook"; exit 1; }
echo "  (Preview se deschide pe ecranul MacBook-ului cel mult de două ori, câte 2 minute; nu-l atinge)"
perl -e 'alarm 5400; exec @ARGV' "${SSH[@]}" 'bash -s' <<'REMOTE'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
exec 3>&1
M="$HOME/Developer/GG-USDZR14"; PB=/System/Applications/Preview.app/Contents/MacOS/Preview; R3="$HOME/Developer/GG-R3"; A="$M/arbore/hao-runtime-e0422273"; PV="$M/priv"; W="$M/t"; KP="$M/keep"
DR="$HOME/Library/Logs/DiagnosticReports"; HL=/usr/lib/hao
caffeinate -ims -w $$ &
t(){ perl -e 'my $s=shift; my $p=fork; if(!$p){setpgrp(0,0); exec @ARGV or exit 127} $SIG{ALRM}=sub{kill "KILL",-$p; exit 124}; alarm $s; waitpid $p,0; my $r=$?; exit(($r & 127) ? 128+($r & 127) : $r>>8)' "$@"; }
sig(){ case $1 in 0) echo "rc=0";; 124) echo "TIMEOUT";; 134) echo "SIGABRT";; 13[0-9]|14[0-9]) echo "semnal $(( $1-128 ))";; *) echo "rc=$1";; esac; }
lung(){ local lim=$1 desc=$2; shift 2; local s=$(date +%s) m=0; t $lim "$@" < /dev/null & local k=$!
  while kill -0 $k 2>/dev/null; do sleep 5; local e=$(( $(date +%s)-s )); [ $((e/60)) -gt $m ] && { m=$((e/60)); kill -0 $k 2>/dev/null && echo "  [$(date +%T)] $desc: $m min (limită $((lim/60)) min)" >&3; }; done
  wait $k; local r=$?; echo "  $desc: $(sig $r) în $(( $(date +%s)-s )) s" >&3; return $r; }
dig(){ find . -type f ! -path './build/*' -print0 | sort -z | xargs -0 shasum -a 256 | shasum -a 256 | cut -c1-64; }
VERDICT=""
fin(){ pkill -f "$M/" 2>/dev/null; cd "$HOME" && rm -rf "${W:?}" "${M:?}/arbore" "${M:?}/in" "${M:?}/priv"
  echo "GG_USDZ_R14=${VERDICT:-NEDETERMINAT}"; echo "GG_USDZ_R14_REMOTE_END"; exit 0; }
stop(){ echo "  STOP: $1"; VERDICT="OPRIT ($1)"; fin; }
mkdir -p "$KP" "$W" "$PV"
echo "=== 3: plăcile Metal și decodarea video (program nativ, doar citire)"
chmod +x "$M/in/gg-mtlvt" && t 60 "$M/in/gg-mtlvt" 2>/dev/null | sed 's/^/  /'
system_profiler SPDisplaysDataType 2>/dev/null | grep -E 'Chipset Model|Metal|Online|Main Display|Display Type|Automatic Graphics' | sed 's/^ */    /' | head -14
echo "=== 4: fișierele de șiruri ale cache-urilor (uuidtext/dsc), doar citire"
mkdir -p "$KP/dsc"
for u in 8B9DEF43660A3542B571A0FC6927BD84 262FA161F25B34F2B18BC7ED4369D620; do f=/private/var/db/uuidtext/dsc/$u
  if [ -r "$f" ]; then cp "$f" "$KP/dsc/$u" && echo "  $u: $(stat -f '%z B %Sp %Su:%Sg' "$f"), copiat, sha $(shasum -a 256 "$KP/dsc/$u" | cut -c1-12)"
  else echo "  $u: NU se poate citi fără sudo ($(stat -f '%Sp %Su:%Sg' "$f" 2>/dev/null || echo lipsește))"; fi
done
echo "=== 1: arborele E din R13 (S2fT + 15 r2 + 16 r2 + 18) + T-STEP-SEL r1 (doar probă) → libhao E-T, hao-r"
[ -d "$R3/arbore/hao-runtime-e0422273" ] || stop "lipsește arborele R3 (~/Developer/GG-R3/arbore)"
mkdir -p "$M/arbore" && cp -Rp "$R3/arbore/hao-runtime-e0422273" "$M/arbore/" && cd "$A" || stop "copierea arborelui"
rm -f ./idexp.txt; rm -rf ./tools/__pycache__ ./build
[ "$(dig)" = c8fca352a21aae9354fcf1e467a64e8424784d891e626fc353e5ce88752c4a6f ] || stop "digestul bazei R3 diferă"
ap(){ patch -p1 --dry-run < "$M/in/$1" > "$M/p-$1.log" 2>&1 && patch -p1 --no-backup-if-mismatch < "$M/in/$1" >> "$M/p-$1.log" 2>&1 || { cat "$M/p-$1.log"; stop "$1 nu se aplică"; }; find . -name '*.orig' ! -path './build/*' -delete; }
for p in 06-GENRES-BARE-r1.patch 07-STUB-BINDER-QUIET-r1.patch 08-CXXSTR-VEC-r1.patch 09-CXX-TYPEINFO-r1.patch 10-USD-GUEST-r4.patch 11-SWIFT-LAYOUT-STATE-r1.patch 12-OBJC-DATA-MASK-r1.patch 13-DYLD-IMAGE-NOTIFY-r1.patch 14-OBJC-BATCH-PREPARE-r1.patch T-GUEST-STIVA-r1.patch; do ap $p; done
[ "$(dig)" = ca8333e96d2a3e457c2cf4b8153df93da3e85b08b19770ad1c736c92251cc468 ] || stop "digestul arborelui S2fT diferă de r7"
ap 15-DSC-TLV-TEMPLATE-r2.patch; ap 16-GUEST-DLOPEN-PLACEMENT-r2.patch; ap 18-GUEST-DLSYM-DEPENDENTS-r1.patch
[ "$(dig)" = 2dbc17442b19dd5da285079e0505d6cacf9995a075546e2aec788063a2c0c36b ] && [ "$(shasum -a 256 src/runtime.c | cut -c1-64)" = 42665bc49a2fdeaa0396a51e4d5d97d5d77cbf5278759c056850b17503af4d75 ] && echo "  PASS arborele E = R13 (digest 2dbc1744, runtime.c 42665bc4)" || stop "arborele E diferă de R13"
ap T-STEP-SEL-r1.patch
[ "$(shasum -a 256 src/runtime.c | cut -c1-64)" = 3d7fde0fc87d85d819c437a09f43cbd56d0b2f35f7495e33125919387a0e1f3a ] && [ "$(shasum -a 256 include/hao/runtime.h | cut -c1-64)" = b004d39cf9b03ad9dcfddca7fbe0c28c43157dd8cd0418f0be72d1c4f7a90f9c ] && echo "  PASS E + T-STEP-SEL: runtime.c și runtime.h identice cu cele verificate offline" || stop "runtime.c/runtime.h după T-STEP-SEL diferă"
X="$HOME/Developer/GoldenGate-XCRUN-R1"; if [ -x "$X/toolchain/clang" ]; then CC="$X/toolchain/clang"; export PATH="$X/bin:$PATH"; else CC="xcrun --sdk macosx clang"; fi
lung 3600 "compilare libhao E-T" make CC="$CC" B=build HAO_LIBDIR="$PV" build/libhao.dylib > "$M/make-T.log" 2>&1 || { grep -E 'error' "$M/make-T.log" | head -8; stop "libhao E-T nu se compilează"; }
echo "  avertismente noi în runtime.c: $(grep -c -E 'runtime\.c:[0-9]+:[0-9]+: warning' "$M/make-T.log")"
cp build/libhao.dylib "$M/libhao-ET.dylib" || stop "copierea E-T"
lung 1200 "compilare hao-r" make CC="$CC" B=build HAO_LIBDIR="$PV" FRONT_LD="-Wl,-rpath,$PV -Wl,-sectcreate,__RESTRICT,__restrict,/dev/null" build/hao > "$M/make-hao.log" 2>&1 && cp build/hao "$M/hao-r" || stop "hao-r"
strings -a "$M/libhao-ET.dylib" | grep -q -F 'dependency (dyld order)' || stop "18 lipsește din E-T"
SET=$(shasum -a 256 "$M/libhao-ET.dylib" | cut -c1-64); echo "  libhao E-T: sha $SET (doar probă, nu se instalează)"
echo "=== mediul privat = oglinda /usr/lib/hao instalat, doar libhao.dylib înlocuit cu E-T"
cp -Rp "$HL/." "$PV/" 2>"$M/cp.log" || { cat "$M/cp.log"; stop "copierea /usr/lib/hao în priv"; }
dif=0; n=0; while IFS= read -r f; do r=${f#$HL/}; [ "$r" = libhao.dylib ] && continue; n=$((n+1))
  [ "$(shasum -a 256 "$f" | cut -c1-64)" = "$(shasum -a 256 "$PV/$r" 2>/dev/null | cut -c1-64)" ] || { dif=$((dif+1)); echo "  DIFERĂ: $r"; }; done < <(find "$HL" -type f | sort)
[ $dif = 0 ] && echo "  PASS $n fișiere din /usr/lib/hao identice în priv (fără libhao.dylib)" || stop "oglinda priv diferă de /usr/lib/hao"
cp "$M/libhao-ET.dylib" "$PV/libhao.dylib" && [ "$(shasum -a 256 "$PV/libhao.dylib" | cut -c1-64)" = "$SET" ] || stop "libhao E-T în priv"
chmod -R go-w "$PV"; cp "$M/hao-r" "$W/hao-r"; H="$W/hao-r"
mkdir -p "$W/q" && cp "$M/in/gg-cub.usdz" "$W/q/GG-cub.usdz" && cp "$M/in/gg-win" "$W/gg-win" && chmod +x "$W/gg-win" || stop "copierea cubului și a gg-win"
pv(){ local L=$1; shift
s=$(date +%s); touch "$W/.s-pv$L"; sleep 1
env HAO_NO_AOT=1 HAO_VERBOSE=1 HAO_BRIDGE_STATS=1 HAO_CRASH_TRACE=1 MallocDebugReport=stderr "$@" "$H" -- "$PB" "$W/q/GG-cub.usdz" < /dev/null > "$KP/pv-$L.out" 2> "$KP/pv-$L.err" &
pid=$!; e=0
while [ $e -lt 120 ] && kill -0 $pid 2>/dev/null; do sleep 5; e=$(( $(date +%s)-s )); done
VIU=0; kill -0 $pid 2>/dev/null && VIU=1
WINS=$("$W/gg-win" 2>/dev/null | grep " pid=$pid " | head -3 | sed 's/^WIN //' | tr '\n' ';')
kill $pid 2>/dev/null; sleep 2; kill -9 $pid 2>/dev/null; wait $pid 2>/dev/null; rc=$?
[ $VIU = 1 ] && RCP="în viață la $e s (oprit de probă)" || RCP="$(sig $rc) după $e s"
E="$KP/pv-$L.err"
echo "  [Preview $L] pid $pid: $RCP | ferestre: ${WINS:-niciuna} | stderr $(wc -l < "$E" | tr -d ' ') linii"
echo "    18: $(grep -c 'found in a guest dependency (dyld order)' "$E") | „No renderer plugins found!” $(grep -c 'No renderer plugins found' "$E") | refuzuri: $(grep -c -E 'bridge: REFUSED' "$E")"
echo "    alocatorul (MallocDebugReport=stderr):"; grep -E 'malloc: |\*\*\* error for object|pointer being freed|Corruption|incorrect checksum|freed pointer|was not allocated' "$E" | head -6 | cut -c1-230 | sed 's/^/      /'
grep -q -E 'deallocated instance|NSZombie' "$E" && { echo "    zombi:"; grep -E 'deallocated instance|NSZombie' "$E" | head -4 | cut -c1-230 | sed 's/^/      /'; }
grep -E 'signal [0-9]+ guest pc=|host fault sig=' "$E" | head -2 | cut -c1-230 | sed 's/^/    abort: /'
echo "    ultimele 40 de apeluri (din 512, cu selector și rezultat):"
grep -E '^hao\[[^]]*\]:   step -[0-9]+: ' "$E" | tail -40 | sed -E 's/^hao\[[^]]*\]:   //' | cut -c1-240 | sed 's/^/      /'
echo "    mesaje ObjC cu rezultat nil în ultimele 512 apeluri (selector: de câte ori):"
grep -E '^hao\[[^]]*\]:   step -[0-9]+: .*objc_msgSend[^ ]* \[[^]]+\].* => 0x0$' "$E" | sed -E 's/.*objc_msgSend[^ ]* \[([^]]+)\].*/\1/' | sort | uniq -c | sort -rn | head -20 | sed 's/^/      /'
if [ $VIU = 0 ]; then w=0; f=""
  while [ $w -lt 60 ] && [ -z "$f" ]; do sleep 5; w=$((w+5)); f=$(grep -l -E "\"pid\" *: *$pid[^0-9]" $(find "$DR" -maxdepth 1 -name '*.ips' -newer "$W/.s-pv$L" 2>/dev/null) /dev/null 2>/dev/null | head -1); done
  [ -n "$f" ] && { echo "    .ips $(basename "$f") (după $w s)"; cp "$f" "$KP/"; } || echo "    .ips: niciunul în 60 s"
fi
if [ $VIU = 1 ] && [ -n "$WINS" ]; then VP="FEREASTRA"; elif [ $VIU = 1 ]; then VP="VIU-FARA-FEREASTRA"; else VP="CADE ($RCP)"; fi
echo "  Preview $L: $VP"; }
echo "=== 2: Preview + cubul USDZ sub hao-r + E-T, 120 s, MallocDebugReport=stderr"
pv T; VT=$VP
case "$VT" in CADE*)
  echo "=== 2b: aceeași probă cu NSZombieEnabled=YES"
  pv Z NSZombieEnabled=YES; VERDICT="Preview: T $VT | Z $VP";;
*) VERDICT="Preview: T $VT";; esac
fin
REMOTE
mkdir -p "$OUT" && "${SCP[@]}" -r "$TARGET:Developer/GG-USDZR14/keep" "$OUT/" 2>/dev/null && echo "  date pe iMac: $OUT/keep ($(find "$OUT/keep" -type f | wc -l | tr -d ' ') fișiere)" || echo "  INFO datele nu au venit pe iMac"
"${SSH[@]}" 'rm -rf "${HOME:?}/Developer/GG-USDZR14"; [ -e "$HOME/Developer/GG-USDZR14" ] && echo "ATENȚIE: a rămas GG-USDZR14" || echo "ZERO LEFTOVERS"'
ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1
echo "GG_USDZ_R14_END $(date '+%F %T')"
} 2>&1 | ts | tee "$OUT/raport.txt"
echo; echo "Raport: $OUT/raport.txt"; grep -m1 -o 'GG_USDZ_R14=.*' "$OUT/raport.txt"

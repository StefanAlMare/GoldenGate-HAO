#!/bin/bash
# GG-USDZ-R15 Martor (10.12, GG-ISS-032) — PROBĂ PRIVATĂ, NIMIC INSTALAT. MacBook prin SSH, fără sudo, o singură parolă.
# /usr/lib/hao, /usr/libexec/hao, Cryptex, macOS, OCLP, PSP, EFI neatinse. Pe MacBook se lucrează doar în ~/Developer/GG-USDZR15
# (șters la final; datele rămân pe iMac). Durată ~25–45 min (două compilări libhao, Preview de două ori câte 2 minute).
# Martor diferențial pentru reparația HAO a căderii Preview (eliberarea obiectului _REArcObject din CoreRE):
#   C (martor)   = candidatul L1 (R3 c8fca352 + 06..17, 6db41e1f) + 18                      → libhao C
#   F (reparat)  = C + 19 DSC-A64-PAC-DECODE + 20 OBJC-SEL-BOUNDARY + 21 OBJC-IMP-EMPTY-TYPES (c3c11435) → libhao F
#   Preview + cubul USDZ, 120 s, în același mediu privat (oglinda /usr/lib/hao, doar libhao.dylib înlocuit), aceleași variabile:
#   C trebuie să cadă ca în R13/R14 („pointer being freed was not allocated”, selectorul dealloc din CoreRE nepatch-uit);
#   F: selectorul dealloc patch-uit, fără eliberarea greșită; ce face apoi Preview (fereastră, viu, altă cădere) se notează.
# Linia de verdict: GG_USDZ_R15=<C> | <F> | selectori nepatch-uiți C/F; ultima: GG_USDZ_R15_END.
set -u
G="$HOME/Desktop/Golden"; D="$G/GG-ETAPA2"; U="$D/usdz"; L="$D/libhao"; S=$(date +%Y%m%d-%H%M%S); OUT="$U/r15-$S"; mkdir -p "$OUT"
GB="$G/GG-AIRDROP-R1/GENRES-BARE-r1"; EB="$G/GG-AIRDROP-R1/ERRBOX-XI-r1"
CUB="$G/GG-MBP91-R49/gg-cub.usdz"; WIN="$G/GG-MBP91-R49/gg-win.c"; CP="/tmp/gg-usdzr15-%C"
PL="06=$GB/06-GENRES-BARE-r1.patch=62e038eb 07=$GB/07-STUB-BINDER-QUIET-r1.patch=44704b34 08=$L/08-CXXSTR-VEC-r1.patch=14ca3a53 09=$L/09-CXX-TYPEINFO-r1.patch=d5cf2fdd 10=$L/10-USD-GUEST-r4.patch=1e4488cd 11=$L/11-SWIFT-LAYOUT-STATE-r1.patch=56a6c236 12=$L/12-OBJC-DATA-MASK-r1.patch=cedcc836 13=$L/13-DYLD-IMAGE-NOTIFY-r1.patch=4a451966 14=$L/14-OBJC-BATCH-PREPARE-r1.patch=063f1b6f 15=$L/15-DSC-TLV-TEMPLATE-r2.patch=f24f92db 16=$L/16-GUEST-DLOPEN-PLACEMENT-r2.patch=1d8d7acc 17=$EB/08-ERRBOX-XI-r1.patch=597a63fb 18=$L/18-GUEST-DLSYM-DEPENDENTS-r1.patch=e491740a 19=$L/19-DSC-A64-PAC-DECODE-r1.patch=62c550ec 20=$L/20-OBJC-SEL-BOUNDARY-r1.patch=01768c08 21=$L/21-OBJC-IMP-EMPTY-TYPES-r1.patch=f8466977"
ts(){ while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done; }
{
echo "GG_USDZ_R15 start $(date '+%F %T')"
B="$OUT/b"; mkdir -p "$B/in"
for e in $PL; do n=${e%%=*}; r=${e#*=}; f=${r%=*}; h=${r##*=}
  [ "$(shasum -a 256 "$f" 2>/dev/null | cut -c1-8)" = "$h" ] || { echo "STOP: $n ($f) lipsește sau nu are sha256 $h…"; exit 1; }
  cp "$f" "$B/in/$n.patch" || { echo "STOP: copierea $n"; exit 1; }; done
echo "  16 patch-uri fixate (06..18 = C; 19 20 21 = reparația)"
for f in "$CUB" "$WIN"; do [ -f "$f" ] || { echo "STOP: lipsește $f"; exit 1; }; done
xcrun clang -arch x86_64 -O1 "$WIN" -framework CoreGraphics -framework CoreFoundation -o "$B/gg-win" 2>"$B/g-win.log" && codesign -f -s - "$B/gg-win" >/dev/null 2>&1 || { tail -4 "$B/g-win.log"; echo "STOP: gg-win"; exit 1; }
cp "$CUB" "$B/in/gg-cub.usdz"
. "$G/GG-RETEA/gg-macbook.sh" || { echo "STOP: lipsește GG-RETEA/gg-macbook.sh"; exit 1; }
gg_mb_gaseste "${1:-}" || { echo "STOP: MacBook-ul nu a fost găsit în rețea"; exit 1; }; TARGET="$GG_MB_TINTA"
SSH=(ssh -o ControlPath="$CP" -o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=40 "${GG_MB_SSHID[@]}" "$TARGET")
SCP=(scp -q -o ControlPath="$CP" "${GG_MB_SSHID[@]}")
echo "=== conexiune MacBook (singura parolă)"
ssh -o ControlMaster=yes -o ControlPath="$CP" -o ControlPersist=120m -o ConnectTimeout=30 "${GG_MB_SSHID[@]}" -fN "$TARGET" || { echo "STOP: SSH"; exit 1; }
busy=$("${SSH[@]}" 'pgrep -f "Developer/GG-[A-Z0-9]+[-/]" | tr "\n" " "; pgrep -x make | tr "\n" " "' 2>/dev/null)
[ -z "${busy// /}" ] || { echo "STOP: pe MacBook rulează altă probă sau o compilare (pid $busy). N-o întrerup; rulează din nou după ce se termină."; ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1; exit 1; }
"${SSH[@]}" 'rm -rf "${HOME:?}/Developer/GG-USDZR15"; mkdir -p "${HOME:?}/Developer/GG-USDZR15/in"' && \
"${SCP[@]}" "$B"/in/* "$B/gg-win" "$TARGET:Developer/GG-USDZR15/in/" || { echo "STOP: copierea pe MacBook"; exit 1; }
echo "  (Preview se deschide pe ecranul MacBook-ului de două ori, câte cel mult 2 minute; nu-l atinge)"
perl -e 'alarm 7200; exec @ARGV' "${SSH[@]}" 'bash -s' <<'REMOTE'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
exec 3>&1
M="$HOME/Developer/GG-USDZR15"; PB=/System/Applications/Preview.app/Contents/MacOS/Preview; R3="$HOME/Developer/GG-R3"; A="$M/arbore/hao-runtime-e0422273"; PV="$M/priv"; W="$M/t"; KP="$M/keep"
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
  echo "GG_USDZ_R15=${VERDICT:-NEDETERMINAT}"; echo "GG_USDZ_R15_REMOTE_END"; exit 0; }
stop(){ echo "  STOP: $1"; VERDICT="OPRIT ($1)"; fin; }
mkdir -p "$KP" "$W" "$PV"
echo "=== 1: arborele C = L1 + 18, apoi F = C + 19 + 20 + 21"
[ -d "$R3/arbore/hao-runtime-e0422273" ] || stop "lipsește arborele R3 (~/Developer/GG-R3/arbore)"
mkdir -p "$M/arbore" && cp -Rp "$R3/arbore/hao-runtime-e0422273" "$M/arbore/" && cd "$A" || stop "copierea arborelui"
rm -f ./idexp.txt; rm -rf ./tools/__pycache__
[ "$(dig)" = c8fca352a21aae9354fcf1e467a64e8424784d891e626fc353e5ce88752c4a6f ] || stop "digestul bazei R3 diferă"
ap(){ patch -p1 --fuzz=0 --dry-run < "$M/in/$1.patch" > "$M/p-$1.log" 2>&1 && patch -p1 --fuzz=0 --no-backup-if-mismatch < "$M/in/$1.patch" >> "$M/p-$1.log" 2>&1 || { cat "$M/p-$1.log"; stop "$1 nu se aplică fără fuzz"; }; }
for n in 06 07 08 09 10 11 12 13 14 15 16 17; do ap $n; done
[ "$(dig)" = 6db41e1f923271cda663f1f3734eb77c32c2dcdeab9e1bea4d3f4dbbe53b736a ] && echo "  PASS arborele L1 = 6db41e1f" || stop "digestul L1 diferă"
ap 18
[ "$(dig | cut -c1-8)" = e333f4da ] && echo "  PASS arborele C = L1 + 18 (e333f4da)" || stop "digestul C diferă"
X="$HOME/Developer/GoldenGate-XCRUN-R1"; if [ -x "$X/toolchain/clang" ]; then CC="$X/toolchain/clang"; export PATH="$X/bin:$PATH"; else CC="xcrun --sdk macosx clang"; fi
lung 3600 "compilare libhao C" make CC="$CC" B=build HAO_LIBDIR="$PV" build/libhao.dylib > "$M/make-C.log" 2>&1 || { grep -E 'error' "$M/make-C.log" | head -8; stop "libhao C nu se compilează"; }
cp build/libhao.dylib "$M/libhao-C.dylib" || stop "copierea C"
lung 1200 "compilare hao-r" make CC="$CC" B=build HAO_LIBDIR="$PV" FRONT_LD="-Wl,-rpath,$PV -Wl,-sectcreate,__RESTRICT,__restrict,/dev/null" build/hao > "$M/make-hao.log" 2>&1 && cp build/hao "$M/hao-r" || stop "hao-r"
ap 19; ap 20; ap 21
[ "$(dig | cut -c1-8)" = c3c11435 ] && echo "  PASS arborele F = C + 19 + 20 + 21 (c3c11435)" || stop "digestul F diferă"
lung 3600 "compilare libhao F (incremental)" make CC="$CC" B=build HAO_LIBDIR="$PV" build/libhao.dylib > "$M/make-F.log" 2>&1 || { grep -E 'error' "$M/make-F.log" | head -8; stop "libhao F nu se compilează"; }
echo "  avertismente în fișierele atinse (F): $(grep -c -E '(dsc|runtime|bridge|abi|objc)\.c:[0-9]+:[0-9]+: warning' "$M/make-F.log")"
cp build/libhao.dylib "$M/libhao-F.dylib" || stop "copierea F"
strings -a "$M/libhao-F.dylib" | grep -q -F 'native call or trap' || stop "20 lipsește din F"
strings -a "$M/libhao-C.dylib" | grep -q -F 'native call or trap' && stop "C conține 20"
echo "  libhao C: sha $(shasum -a 256 "$M/libhao-C.dylib" | cut -c1-16) | libhao F: sha $(shasum -a 256 "$M/libhao-F.dylib" | cut -c1-16) (doar probă, nu se instalează)"
echo "=== 2: mediul privat = oglinda /usr/lib/hao instalat, doar libhao.dylib înlocuit"
cp -Rp "$HL/." "$PV/" 2>"$M/cp.log" || { cat "$M/cp.log"; stop "copierea /usr/lib/hao în priv"; }
dif=0; n=0; while IFS= read -r f; do r=${f#$HL/}; [ "$r" = libhao.dylib ] && continue; n=$((n+1))
  [ "$(shasum -a 256 "$f" | cut -c1-64)" = "$(shasum -a 256 "$PV/$r" 2>/dev/null | cut -c1-64)" ] || { dif=$((dif+1)); echo "  DIFERĂ: $r"; }; done < <(find "$HL" -type f | sort)
[ $dif = 0 ] && echo "  PASS $n fișiere din /usr/lib/hao identice în priv (fără libhao.dylib)" || stop "oglinda priv diferă de /usr/lib/hao"
cp "$M/hao-r" "$W/hao-r"; H="$W/hao-r"
mkdir -p "$W/q" && cp "$M/in/gg-cub.usdz" "$W/q/GG-cub.usdz" && cp "$M/in/gg-win" "$W/gg-win" && chmod +x "$W/gg-win" || stop "copierea cubului și a gg-win"
pv(){ local L=$1
cp "$M/libhao-$L.dylib" "$PV/libhao.dylib" && chmod -R go-w "$PV" || stop "libhao $L în priv"
s=$(date +%s); touch "$W/.s-pv$L"; sleep 1
env HAO_NO_AOT=1 HAO_VERBOSE=1 HAO_BRIDGE_STATS=1 HAO_BRIDGE_CHECK=1 HAO_CRASH_TRACE=1 MallocDebugReport=stderr "$H" -- "$PB" "$W/q/GG-cub.usdz" < /dev/null > "$KP/pv-$L.out" 2> "$KP/pv-$L.err" &
pid=$!; e=0
while [ $e -lt 120 ] && kill -0 $pid 2>/dev/null; do sleep 5; e=$(( $(date +%s)-s )); done
VIU=0; kill -0 $pid 2>/dev/null && VIU=1
WINS=$("$W/gg-win" 2>/dev/null | grep " pid=$pid " | head -3 | sed 's/^WIN //' | tr '\n' ';')
kill $pid 2>/dev/null; sleep 2; kill -9 $pid 2>/dev/null; wait $pid 2>/dev/null; rc=$?
[ $VIU = 1 ] && RCP="în viață la $e s (oprit de probă)" || RCP="$(sig $rc) după $e s"
E="$KP/pv-$L.err"
NP=$(grep -E 'selectors built in code not patched' "$E" | sed -E 's/.*: ([0-9]+) of ([0-9]+) selectors.*/\1 \2/' | awk '{a+=$1; b+=$2} END {print a+0 "/" b+0}')
DL=$(grep -c 'CoreRE: selector dealloc built at' "$E"); MP=$(grep -c 'of the native call or trap' "$E")
echo "  [Preview $L] pid $pid: $RCP | ferestre: ${WINS:-niciuna} | stderr $(wc -l < "$E" | tr -d ' ') linii"
echo "    selectori construiți în cod nepatch-uiți (toate imaginile): $NP | „CoreRE: selector dealloc … not patched”: $DL | argumente potrivite la trecerea spre nativ (20): $MP"
grep -F 'of the native call or trap' "$E" | sed -E 's/^hao\[[^]]*\]: //' | sort | uniq -c | sort -rn | head -8 | cut -c1-200 | sed 's/^/      /'
echo "    refuzuri: $(grep -c -E 'bridge: REFUSED' "$E") | alocatorul:"; grep -E 'malloc: |\*\*\* error for object|pointer being freed|Corruption|incorrect checksum|was not allocated' "$E" | head -4 | cut -c1-230 | sed 's/^/      /'
grep -E 'signal [0-9]+ guest pc=|host fault sig=|bridge: REFUSED' "$E" | head -3 | cut -c1-230 | sed 's/^/    abort: /'
grep -E 'objc cache selectors mapped=' "$E" | tail -1 | grep -o -E 'objc cache selectors mapped=[^;]*' | sed 's/^/    /'
if [ $VIU = 0 ]; then w=0; f=""
  while [ $w -lt 60 ] && [ -z "$f" ]; do sleep 5; w=$((w+5)); f=$(grep -l -E "\"pid\" *: *$pid[^0-9]" $(find "$DR" -maxdepth 1 -name '*.ips' -newer "$W/.s-pv$L" 2>/dev/null) /dev/null 2>/dev/null | head -1); done
  [ -n "$f" ] && { echo "    .ips $(basename "$f") (după $w s)"; cp "$f" "$KP/"; } || echo "    .ips: niciunul în 60 s"
fi
FR=$(grep -c -E 'pointer being freed was not allocated|was not allocated' "$E")
if [ $VIU = 1 ] && [ -n "$WINS" ]; then VP="FEREASTRA"; elif [ $VIU = 1 ]; then VP="VIU-FARA-FEREASTRA"; else VP="CADE ($RCP)"; fi
[ "$FR" -gt 0 ] && VP="$VP, eliberare greșită"
echo "  Preview $L: $VP"; R[${#R[@]}]="$L $VP, nepatch-uiți $NP, dealloc nepatch-uit $DL"; }
R=()
echo "=== 3: Preview + cubul USDZ sub C (martorul), 120 s"
pv C
echo "=== 4: Preview + cubul USDZ sub F (reparat), 120 s"
pv F
VERDICT="${R[0]} | ${R[1]}"
fin
REMOTE
mkdir -p "$OUT" && "${SCP[@]}" -r "$TARGET:Developer/GG-USDZR15/keep" "$OUT/" 2>/dev/null && echo "  date pe iMac: $OUT/keep ($(find "$OUT/keep" -type f | wc -l | tr -d ' ') fișiere)" || echo "  INFO datele nu au venit pe iMac"
"${SSH[@]}" 'rm -rf "${HOME:?}/Developer/GG-USDZR15"; [ -e "$HOME/Developer/GG-USDZR15" ] && echo "ATENȚIE: a rămas GG-USDZR15" || echo "ZERO LEFTOVERS"'
ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1
echo "GG_USDZ_R15_END $(date '+%F %T')"
} 2>&1 | ts | tee "$OUT/raport.txt"
echo; echo "Raport: $OUT/raport.txt"; grep -m1 -o 'GG_USDZ_R15=.*' "$OUT/raport.txt"

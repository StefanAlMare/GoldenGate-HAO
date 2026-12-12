#!/bin/bash
# GG-ISS070-Garda r1 (11.12) — GG-ISS-070 (meniurile Finder blocate după Mission Control / blocarea ecranului): construiește K1m =
#   K1h d879e3c6 (instalat în S8) + GG-HAO-MENUGUARD r1 (MenuGuard.m + un apel în KeplerHAO.m) OFFLINE pe iMac și îl probează
#   AUTOMAT pe MacBook. Nimic instalat, nimic modificat în sistem, nicio parolă de sudo, niciun pas de la Alex.
#   WindowServer, macOS, OCLP, PSP, EFI, Cryptex: neatinse.
# De ce (captura blocată 11.12 17:53): Finder stă în -[NSMenuTrackingSession startRunningMenuEventLoop:] cu meniul deschis la cererea
#   MenuBarAgent, dar fereastra meniului nu e pe ecran; completionHandler-ul nu mai vine și MenuBarAgent scrie „Failed to trigger
#   menu action: BSServiceConnectionErrorDomain (3)” la fiecare clic. Garda (toate procesele AppKit în care K1 e armat) închide
#   o sesiune de meniu care durează ≥ 3 s fără nicio fereastră de meniu vizibilă de ≥ 2 s, și scrie dovada în jurnal.
#   pas 0 (≤30 s)  verificări: MacBook liber, Xcode/SDK, toate sursele cu sha-urile lor
#   pas 1 (≤3 min, iMac) K1h refăcut (trebuie = d879e3c6 instalat: restul obiectelor identice), K1m; exporturi noi = exact cele 2,
#                  niciun export pierdut, 0 constructori, aceleași dependențe, a doua legare identică; aplicația de probă
#   pas 2 (≤4 min, MacBook) proba gărzii într-o aplicație reală (meniu vizibil neatins; meniu fără fereastră închis în 2,5–7 s),
#                  controlul fără gardă (starea simulată chiar se agață), k1htest complet + control (Metal neschimbat)
#   Pe ecranul MacBook-ului apare ~40 s o fereastră mică „GG proba gărzii de meniu” cu un meniu; se închide singură.
# Rezultat păstrat: ~/Desktop/Golden/GG-ISS070-GARDA/build/ (biblioteca + SHA256SUMS.txt). ZERO LEFTOVERS pe MacBook și în /tmp.
# Linia finală: GG_ISS070_GARDA_VERDICT=PASS sha=… uuid=… | FAIL motiv=…
set -u
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
G="$HOME/Desktop/Golden"; D="$G/GG-R4"; S="$D/K1f-bc"; T="$D/K1f-tg"; DS="$G/GG-VREME-R2/DSGUARD"; CG="$G/GG-VREME-R3/CPUGUARD"; K4="$G/GG-VREME-R4/K1g"; K5="$G/GG-VREME-R5/K1h"; TARGET="${1:-}"
C="$G/GG-METAL-KEPLER-R1-Candidat"; E="$G/GG-VREME-R1/K1e"; M="$G/GG-ISS070-GARDA"
K1H_INST=d879e3c6041d4eafaec0a518085c8cf715016028eb12c63bbe756ae155caac00
STAMP=$(date +%Y%m%d-%H%M%S); OUT="$M/rapoarte/Raport-Garda-$STAMP.txt"; EV="$M/rapoarte/Dovezi-Garda-$STAMP.tgz"; mkdir -p "$M/rapoarte"
CP="/tmp/gg-iss070g-%C"
. "$G/GG-RETEA/gg-macbook.sh" || { echo "STOP: lipsește GG-RETEA/gg-macbook.sh"; exit 1; }
mkssh(){ SSH=(ssh -o ConnectTimeout=30 -o ServerAliveInterval=30 -o ServerAliveCountMax=40 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=30m "${GG_MB_SSHID[@]}" "$TARGET"); }
L=$(mktemp -d /tmp/gg-iss070g.XXXXXX); trap 'rm -rf "$L"' EXIT
sha() { shasum -a 256 "$1" | awk '{print $1}'; }
initc() { otool -l "$1" | perl -ne '$s=$1 if /sectname (__mod_init_func|__init_offsets)/; if($s && /^\s+size (0x[0-9a-f]+)/){ $n+=hex($1)/($s eq "__init_offsets"?4:8); $s="" } END{print $n+0}'; }
read -r -d '' REMOTE <<'EOF'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
export GG_KEPLER_DISABLE=1   # K-ul instalat nu se armează în programele de probă (doar biblioteca probată)
W="$HOME/Developer/GG-ISS070-GARDA"
echo "VIATA_DS $(date '+%F %T') pid $$"
cd "$W" || { echo "STOP: nu pot intra în $W"; echo GG_DS_REMOTE_END; exit 1; }
exec > >(while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done) 2>&1
t(){ perl -e 'my $s=shift; my $p=fork; if(!$p){setpgrp(0,0); exec @ARGV or exit 127} $SIG{ALRM}=sub{kill "KILL",-$p; exit 124}; alarm $s; waitpid $p,0; my $r=$?; exit(($r & 127) ? 128+($r & 127) : $r>>8)' "$@"; }
sig(){ case $1 in 124) echo "TIMEOUT";; 13[0-9]|14[0-9]) echo "semnal $(( $1-128 ))";; *) echo "rc=$1";; esac; }
LSR=/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister
APP="$W/MenuTest.app"; EXE="$APP/Contents/MacOS/menutest"
fin(){ pkill -f "$EXE" 2>/dev/null; mkdir -p dovezi; cp -f *.out *.err mt-*.txt mt-*.txt.err dovezi/ 2>/dev/null
  find "$HOME/Library/Logs/DiagnosticReports" -maxdepth 1 \( -name 'menutest*' -o -name 'k1htest*' \) -newer "$W/t0" -exec mv {} dovezi/ \; 2>/dev/null
  t 60 tar czf /tmp/gg-iss070g-dovezi.tgz -C "$W" dovezi 2>/dev/null && echo "dovezi: $(du -k /tmp/gg-iss070g-dovezi.tgz | cut -f1) KB"
  [ -x "$LSR" ] && "$LSR" -u "$APP" >/dev/null 2>&1
  cd "$HOME"; rm -rf "$W"; echo GG_DS_REMOTE_END; exit 0; }
touch "$W/t0"
K="$W/libGGKeplerFramebuffer.dylib"
echo "=== pas 2: pe MacBook (≤4 min, automat)"
echo "sistem: $(sw_vers -productVersion) ($(sw_vers -buildVersion)); instalat acum: K1 $(shasum -a 256 /usr/lib/hao/libGGKeplerFramebuffer.dylib 2>/dev/null | cut -c1-12)"
echo "probat (neinstalat): K1m $(shasum -a 256 "$K" | cut -c1-12)"
[ -x "$EXE" ] && [ -x k1htest ] && [ -f "$K" ] || { echo "STOP: lipsesc fișierele probei"; fin; }
# o rulare a aplicației de probă: întâi prin LaunchServices (sesiunea grafică), apoi, dacă nu pornește în 15 s, direct
mt(){ local mo=$1 f="$W/mt-$1.txt" lim=$2 s=$(date +%s) how=open
  rm -f "$f" "$f.err"
  open -n -a "$APP" --args "$K" "$f" "$mo" > open-$mo.err 2>&1
  for i in $(seq 1 15); do [ -s "$f" ] && break; sleep 1; done
  if [ ! -s "$f" ]; then how=direct; echo "  (open nu a pornit aplicația în 15 s: $(head -c 200 open-$mo.err | tr '\n' ' '); pornesc direct)"
    "$EXE" "$K" "$f" "$mo" > /dev/null 2>&1 & fi
  while [ $(( $(date +%s)-s )) -lt "$lim" ]; do grep -a -q '^MT REZULTAT' "$f" 2>/dev/null && break; sleep 1; done
  sleep 1; pkill -f "$EXE" 2>/dev/null
  echo "  pornită: $how; durată $(( $(date +%s)-s )) s"
  grep -a '^MT ' "$f" 2>/dev/null | sed 's/^MT /  /' | cut -c1-600
  grep -a -h 'GG_MENUGUARD' "$f.err" 2>/dev/null | head -12 | cut -c1-500 | sed 's/^/    jurnal: /'
  grep -a -q '^MT REZULTAT' "$f" 2>/dev/null || echo "  MT REZULTAT lipsă (aplicația nu a terminat în $lim s)"; }
echo "--- 2a: garda în aplicația de probă (A vizibil 5 s, B alfa 0, C în afara ecranelor, D orderOut, E vizibil după; ≤90 s)"
mt guard 90
echo "--- 2b: controlul fără gardă (B, C, D trebuie să rămână agățate până la plasa probei; ≤60 s)"
mt control 60
echo "--- 2c: K1m — k1htest complet pe ambele GPU (Metal neschimbat; GG_DIAG_STDERR=1; ≤150 s)"
s=$(date +%s); t 150 env GG_DIAG_STDERR=1 ./k1htest "$K" full > k1h.out 2> k1h.err; r=$?
echo "programul: $(sig $r) în $(( $(date +%s)-s )) s"
grep -a '^K1H' k1h.out | sed 's/^K1H /  /' | cut -c1-220
echo "--- 2d: K1m — k1htest de control (GG_ASTC_REPORT_RGBA8=1: defectul Vremii trebuie să reapară; ≤60 s)"
s=$(date +%s); t 60 env GG_DIAG_STDERR=1 GG_ASTC_REPORT_RGBA8=1 ./k1htest "$K" kill > k1hk.out 2> k1hk.err; r=$?
echo "programul: $(sig $r) în $(( $(date +%s)-s )) s"
grep -a -E '^K1H (REZULTAT|  (PASS|FAIL|INFO))' k1hk.out | sed 's/^K1H /  /' | cut -c1-220
sleep 3; ips=$(find "$HOME/Library/Logs/DiagnosticReports" -maxdepth 1 \( -name 'menutest*' -o -name 'k1htest-*' \) -newer "$W/t0" 2>/dev/null)
if [ -n "$ips" ]; then for f in $ips; do echo "  raport de crash al probei: $(basename "$f")"; done; else echo "  niciun raport de crash al probei"; fi
echo "=== concluzie pe MacBook"
nc=$(grep -a -l -E 'is implemented in both /usr/lib/hao/libGGKeplerFramebuffer|GG_E_KEPLER_NATIVE ADMISSION armed=1' *.err mt-*.txt.err 2>/dev/null | wc -l | tr -d ' ')
echo "  izolare: procese cu K-ul instalat încărcat lângă cel probat: $nc (așteptat 0)"
echo "  garda (aplicația de probă): $(grep -a '^MT REZULTAT' mt-guard.txt 2>/dev/null | sed 's/^MT REZULTAT //')"
echo "  control fără gardă: $(grep -a '^MT REZULTAT' mt-control.txt 2>/dev/null | sed 's/^MT REZULTAT //')"
echo "  K1m (k1htest complet): $(grep -a '^K1H REZULTAT' k1h.out | sed 's/^K1H REZULTAT //')"
echo "  K1m (k1htest control): $(grep -a '^K1H REZULTAT' k1hk.out | sed 's/^K1H REZULTAT //')"
fin
EOF
{
echo "GG_ISS070_GARDA start $(date '+%F %T')"
echo "=== pas 0: verificări (≤30 s)"
gg_mb_gaseste "$TARGET" || { echo "STOP: MacBook-ul nu e găsit în rețea"; echo "GG_ISS070_GARDA_END (MacBook negăsit)"; exit 1; }
TARGET=$GG_MB_TINTA; mkssh
echo "[$(date +%T)] verific MacBook-ul prin SSH ($TARGET)"
busy=$("${SSH[@]}" 'pgrep -f "Developer/GG-(R3[0-9]b?|R4[0-9]b?|R4-K1F|R4-K1G|R5-K1H|R4-BC|R2-DS|VREME-R2|R4-NVD|VREME-P[0-9]+|NVFLICKER-P[0-9]+|SNAP-DUPA|NSURL|PYSPAWN|AGGSPI|MODA|R3-DOCK|DOCK-R|A-SEC|ORIENT|ISS070)" | tr "\n" " "' 2>/dev/null) || { echo "STOP: MacBook-ul nu răspunde prin SSH"; exit 1; }
gg_mb_noteaza "$("${SSH[@]}" 'scutil --get LocalHostName' 2>/dev/null)"
[ -z "${busy// /}" ] || { echo "STOP: pe MacBook rulează deja o probă (pid $busy); las-o să termine"; exit 1; }
xcode-select -p >/dev/null 2>&1 || { echo "STOP: pe iMac nu e selectat Xcode/CLT (nu instalez nimic)"; exit 1; }
cc=$(xcrun --find clang 2>/dev/null); nmx=$(xcrun --find nm 2>/dev/null); sdk=/Applications/Xcode.app/Contents/Developer/Platforms/MacOSX.platform/Developer/SDKs/MacOSX26.5.sdk
[ -d "$sdk" ] || sdk=$(xcrun --sdk macosx --show-sdk-path 2>/dev/null)
[ -x "$cc" ] && [ -x "$nmx" ] && [ -d "$sdk" ] || { echo "STOP: lipsește clang, nm sau SDK-ul pe iMac"; exit 1; }
echo "[$(date +%T)] iMac: $("$cc" --version | head -1); SDK: $(basename "$sdk")"
ok=1
for w in "$C/kepler/Encoder.m b28f1da09b911dcd7a4b173c825e1281510dd98f947420221cc45a5d94c987c9" "$C/kepler/kepler_log.h 7275a0b5385f2db3fb350565e3f38fe89e0bea6db1957e9175bdebc9d2ab5f08" \
         "$C/kepler/frontend.h 3c16f895e158e75f4aa1e8b2547214b13094c5e853556479def5cb3219a5553f" "$E/gg_at.h 05e9af793b58f478af0536e8783db72bf46f4954518a45a398c42dc6f8714ef0" \
         "$T/TexGuard.m bca114e42b4d3c59c28c61ee2e472b92fa421c143e9e7a89d3c113d24d41c24d" \
         "$S/BufCoherence.m f70297905b240e020d93de2f3bea592ce3fa267c1d1458f63bb53859bfe202fd" "$S/bc_k1f.h b779349edcbc72493a165c551ec27a37cdeca014b15216a2bd8af5e7bb7e6723" \
         "$CG/K1f-ds4/DSGuard.m 42b99d7b87c54e483be3442b6e2ebdad54fae6ad1eeaee8f845091481f2e6463" \
         "$K4/WeatherRamp.m 9bd04032e239672aa001fc5da016ffdcca185c4cb582c101eaa6a408e7201a1c" "$K4/KeplerHAO.m 5a062c14a12efa2524140072d5b1482e2f22b2ca9b306bb67b9386d1a323d316" \
         "$K5/WeatherASTC.m b0ccd97f9c31f1a02fb86387da15cfd1f799593dc1159412d82f802587c91955" "$K5/CpuGuard.m 94ca898f0eb7fada78463c765d0aee89294f37c6056af761bcfd9c1f91fdd637" "$K5/k1htest.m 3b6eb2dd311af218f238a44f4529446adacc9158551abb35be3852b62ed2dcd1" \
         "$M/MenuGuard.m 34d8c1eb6c5790dae7014c6e459d98d18879538c83e5b1634327a336f7b22eac" "$M/KeplerHAO.m 70ea9af6945f98d6e85466365ec79741b6de4aaf509491329ddad6eef94847ed" "$M/menutest.m 802ce974bb6d16a82083459eefdbf2c69556a1d5cede81f7ac5cbff282483bd2" "$M/Info.plist 28e6075c3248b20731b5db44457573a17c37d29aa9889a0420f95c249a9125e8"; do
  set -- $w; [ -f "$1" ] && [ "$(sha "$1")" = "$2" ] && echo "neschimbat: ${1#$G/} ${2:0:8}" || { echo "STOP: $1 lipsește sau diferă"; ok=0; }
done
[ $ok = 1 ] || exit 1
echo "=== pas 1: construire pe iMac (≤3 min)"
KF=(-arch x86_64 -isysroot "$sdk" -mmacosx-version-min=15.0 -O2 -fobjc-arc -fblocks -Wno-deprecated-declarations)
MF=(-arch x86_64 -isysroot "$sdk" -mmacosx-version-min=15.0 -O2 -fno-objc-arc -fblocks -Wno-deprecated-declarations)
EF=(-include "$C/kepler/kepler_log.h" -DFBState=GGK1FBState -DFBFramebufferFunction=GGFramebufferFunction -DFBFramebufferVertexFunction=GGFramebufferVertexFunction -I "$C/kepler")
cb() { perl -e 'alarm 60; exec @ARGV' "$cc" "$@" >> "$L/cc.log" 2>&1; }
# LK <obiect KeplerHAO> <obiect suplimentar sau „-”> <ieșire>; ordinea obiectelor K1h neschimbată
LK() { local extra=(); [ "$2" = - ] || extra=("$2")
  cb "${KF[@]}" -dynamiclib -install_name /usr/lib/hao/libGGKeplerFramebuffer.dylib "$L/encoder.o" "$1" "$L/wr-k1g.o" "$L/astc-k1h.o" "$L/tgd.o" "$L/bcm.o" "$L/dsg.o" "$L/cpg-k1h.o" ${extra[@]+"${extra[@]}"} -framework Foundation -framework Metal -lobjc -o "$3" && codesign --force --sign - "$3" >/dev/null 2>&1 && codesign --verify --strict "$3" >/dev/null 2>&1; }
mkdir -p "$L/k1h" "$L/k1m" "$L/k1m2"
cb "${KF[@]}" "${EF[@]}" -c "$C/kepler/Encoder.m" -o "$L/encoder.o" && cb "${KF[@]}" -c "$K4/KeplerHAO.m" -o "$L/kh-k1g.o" && \
cb "${MF[@]}" -Wall -Wextra -Wno-unused-parameter -c "$K4/WeatherRamp.m" -o "$L/wr-k1g.o" && \
cb "${MF[@]}" -Wall -Wextra -Wno-unused-parameter -c "$T/TexGuard.m" -o "$L/tgd.o" && \
cb "${MF[@]}" -Wall -Wextra -Wno-unused-parameter -include "$S/bc_k1f.h" -c "$S/BufCoherence.m" -o "$L/bcm.o" && \
cb "${MF[@]}" -Wall -Wextra -Wno-unused-parameter -c "$CG/K1f-ds4/DSGuard.m" -o "$L/dsg.o" && \
cb "${MF[@]}" -Wall -Wextra -Wno-unused-parameter -Wno-unguarded-availability-new -I "$E" -c "$K5/WeatherASTC.m" -o "$L/astc-k1h.o" && \
cb "${MF[@]}" -Wall -Wextra -Wno-unused-parameter -c "$K5/CpuGuard.m" -o "$L/cpg-k1h.o" && \
LK "$L/kh-k1g.o" - "$L/k1h/libGGKeplerFramebuffer.dylib" || { echo "STOP: K1h nu se reconstruiește:"; grep -E 'error' "$L/cc.log" | tail -10 | cut -c1-200; exit 1; }
k1h=$(sha "$L/k1h/libGGKeplerFramebuffer.dylib")
[ "$k1h" = "$K1H_INST" ] && echo "[$(date +%T)] K1h refăcut = d879e3c6041d (identic cu cel instalat în S8): toate obiectele comune sunt cele instalate" \
  || echo "[$(date +%T)] ATENȚIE: K1h refăcut = ${k1h:0:12}, nu d879e3c6041d (toolchain diferit?)"
echo "--- K1m = K1h + MenuGuard.m r1 + apelul din KeplerHAO.m"
cb "${KF[@]}" -c "$M/KeplerHAO.m" -o "$L/kh-k1m.o" && \
cb "${MF[@]}" -Wall -Wextra -Wno-unused-parameter -c "$M/MenuGuard.m" -o "$L/mg.o" && \
LK "$L/kh-k1m.o" "$L/mg.o" "$L/k1m/libGGKeplerFramebuffer.dylib" || { echo "STOP: K1m nu se construiește:"; grep -E 'error|warning' "$L/cc.log" | grep -E 'MenuGuard|GG-ISS070-GARDA' | tail -15 | cut -c1-220; exit 1; }
k1m=$(sha "$L/k1m/libGGKeplerFramebuffer.dylib")
echo "[$(date +%T)] K1m construit: $k1m ($(stat -f %z "$L/k1m/libGGKeplerFramebuffer.dylib") octeți); avertismente MenuGuard.m: $(grep 'MenuGuard.m' "$L/cc.log" | grep -c 'warning:'), KeplerHAO.m (K1m): $(grep "$M/KeplerHAO.m" "$L/cc.log" | grep -c 'warning:')"
grep -E 'MenuGuard.m.*(warning|error)' "$L/cc.log" | head -6 | cut -c1-220 | sed 's/^/  /'
LK "$L/kh-k1m.o" "$L/mg.o" "$L/k1m2/libGGKeplerFramebuffer.dylib"
[ "$(sha "$L/k1m2/libGGKeplerFramebuffer.dylib")" = "$k1m" ] && echo "K1m refăcut identic (aceleași obiecte, a doua legare)" || echo "ATENȚIE: K1m nu se reface identic la a doua legare"
exh=$("$nmx" -gU "$L/k1h/libGGKeplerFramebuffer.dylib" | awk '{print $3}' | grep -E '^_gg_' | sort | tr '\n' ' ')
exm=$("$nmx" -gU "$L/k1m/libGGKeplerFramebuffer.dylib" | awk '{print $3}' | grep -E '^_gg_' | sort | tr '\n' ' ')
nx=$(comm -13 <(printf '%s\n' $exh) <(printf '%s\n' $exm) | tr '\n' ' '); echo "K1m: exporturi noi față de K1h: $nx"
[ "$nx" = "_gg_hao_menuguard_install _gg_hao_menuguard_stats " ] || { echo "STOP: exporturile noi nu sunt exact cele 2 ale gărzii"; exit 1; }
[ -z "$(comm -23 <(printf '%s\n' $exh) <(printf '%s\n' $exm))" ] || { echo "STOP: K1m a pierdut exporturi ale K1h"; exit 1; }
ci=$(initc "$L/k1m/libGGKeplerFramebuffer.dylib"); echo "K1m: constructori statici: $ci (așteptat 0)"; [ "$ci" = 0 ] || { echo "STOP: K1m are constructori"; exit 1; }
dh=$(otool -L "$L/k1h/libGGKeplerFramebuffer.dylib" | tail -n +2 | awk '{print $1}'); dm=$(otool -L "$L/k1m/libGGKeplerFramebuffer.dylib" | tail -n +2 | awk '{print $1}')
[ "$dh" = "$dm" ] && echo "K1m: dependențe = K1h ($(printf '%s\n' "$dm" | wc -l | tr -d ' ') biblioteci; fără AppKit/CoreGraphics legate)" || { echo "STOP: K1m are alte dependențe decât K1h"; exit 1; }
echo "--- programele de probă"
TF=(-arch x86_64 -isysroot "$sdk" -mmacosx-version-min=15.0 -O1 -fno-objc-arc -fobjc-exceptions -Wall -Wno-deprecated-declarations -Wno-unguarded-availability-new)
perl -e 'alarm 60; exec @ARGV' "$cc" "${TF[@]}" "$K5/k1htest.m" -I "$E" -framework Foundation -framework Metal -o "$L/k1htest" >> "$L/cc.log" 2>&1 || { echo "STOP: k1htest nu se construiește"; exit 1; }
mkdir -p "$L/MenuTest.app/Contents/MacOS"; cp "$M/Info.plist" "$L/MenuTest.app/Contents/Info.plist"
perl -e 'alarm 60; exec @ARGV' "$cc" -arch x86_64 -isysroot "$sdk" -mmacosx-version-min=15.0 -O1 -fobjc-arc -Wall -Wno-deprecated-declarations "$M/menutest.m" \
  -framework AppKit -framework CoreGraphics -o "$L/MenuTest.app/Contents/MacOS/menutest" >> "$L/cc.log" 2>&1 || { echo "STOP: menutest nu se construiește:"; grep -E 'menutest.m.*error' "$L/cc.log" | head -8 | cut -c1-220; exit 1; }
echo "menutest: avertismente $(grep 'menutest.m' "$L/cc.log" | grep -c 'warning:')"; grep -E 'menutest.m.*warning' "$L/cc.log" | head -4 | cut -c1-200 | sed 's/^/  /'
codesign --force --sign - "$L/k1htest" >/dev/null 2>&1; codesign --force --sign - "$L/MenuTest.app" >/dev/null 2>&1
mkdir -p "$M/build"; cp -f "$L/k1m/libGGKeplerFramebuffer.dylib" "$M/build/"
( cd "$M" && shasum -a 256 build/libGGKeplerFramebuffer.dylib MenuGuard.m KeplerHAO.m menutest.m Info.plist > build/SHA256SUMS.txt
  echo "baza: K1h $K1H_INST (instalat în S8; revenire); refăcut aici = $k1h" >> build/SHA256SUMS.txt )
echo "[$(date +%T)] păstrat: $M/build (K1m + SHA256SUMS.txt); nimic instalat"
"${SSH[@]}" 'rm -rf "$HOME/Developer/GG-ISS070-GARDA" /tmp/gg-iss070g.txt /tmp/gg-iss070g-dovezi.tgz; mkdir -p "$HOME/Developer/GG-ISS070-GARDA"' 2>&1
scp -q -r -o ControlPath="$CP" "${GG_MB_SSHID[@]}" "$L/k1m/libGGKeplerFramebuffer.dylib" "$L/k1htest" "$L/MenuTest.app" "$TARGET:Developer/GG-ISS070-GARDA/" || { echo "STOP: copierea a eșuat"; "${SSH[@]}" 'rm -rf "$HOME/Developer/GG-ISS070-GARDA"'; exit 1; }
st=$(printf '%s' "$REMOTE" | "${SSH[@]}" 'cat > "$HOME/Developer/GG-ISS070-GARDA/g.sh"; nohup bash "$HOME/Developer/GG-ISS070-GARDA/g.sh" > /tmp/gg-iss070g.txt 2>&1 & echo "@@PID $!"' 2>&1)
RP=$(printf '%s\n' "$st" | sed -n 's/^@@PID \([0-9][0-9]*\)$/\1/p' | tail -1)
[ -n "$RP" ] || { echo "STOP: pornirea pe MacBook a eșuat: $st"; exit 1; }
echo "[$(date +%T)] pornit pe MacBook (pid $RP); aștept prima linie (maximum 30 s)"
ok=0; for i in 1 2 3 4 5 6; do sleep 5; "${SSH[@]}" 'grep -q "^VIATA_DS" /tmp/gg-iss070g.txt 2>/dev/null' && { ok=1; break; }; done
if [ $ok = 0 ]; then
  echo "STOP: testul de viață a eșuat (fără prima linie în 30 s). Stare:"
  "${SSH[@]}" "ps -o pid,etime,stat,command -p $RP 2>&1 | cut -c1-200; head -c 600 /tmp/gg-iss070g.txt; kill -9 $RP 2>/dev/null; rm -rf \$HOME/Developer/GG-ISS070-GARDA /tmp/gg-iss070g.txt" 2>&1 | sed 's/^/    /'
  ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1; echo "GG_ISS070_GARDA_END (eșuat la testul de viață)"; exit 1
fi
echo "[$(date +%T)] test de viață trecut"
n=0; fin=0; t0=$(date +%s); last=$t0; lp=$t0; fail=0; pas="(început)"
for i in $(seq 1 120); do
  sleep 5
  chunk=$("${SSH[@]}" "f=/tmp/gg-iss070g.txt; c=\$(wc -l < \$f 2>/dev/null | tr -d ' '); c=\${c:-0}; [ \$c -gt $n ] && sed -n \"$((n+1)),\${c}p\" \$f; echo \"@@C \$c\"; kill -0 $RP 2>/dev/null && echo '@@VIU 1' || echo '@@VIU 0'" 2>/dev/null) || { fail=$((fail+1)); [ $fail -ge 6 ] && echo "[$(date +%T)] ATENȚIE: SSH nu răspunde de $((fail*5)) s"; continue; }
  fail=0
  c=$(printf '%s\n' "$chunk" | sed -n 's/^@@C \([0-9][0-9]*\)$/\1/p' | tail -1); [ -n "$c" ] || continue
  new=$(printf '%s\n' "$chunk" | grep -v '^@@' | grep -v '^$'); [ -n "$new" ] && { printf '%s\n' "$new"; pas=$(printf '%s\n' "$new" | tail -1 | sed 's/^\[[0-9:]*\] *//' | cut -c1-90); }
  [ "$c" -gt "$n" ] && { n=$c; last=$(date +%s); lp=$last; }
  printf '%s\n' "$chunk" | grep -q GG_DS_REMOTE_END && { fin=1; break; }
  if printf '%s\n' "$chunk" | grep -q '^@@VIU 0'; then
    sleep 2; rest=$("${SSH[@]}" "sed -n '$((n+1)),\$p' /tmp/gg-iss070g.txt" 2>/dev/null); [ -n "$rest" ] && printf '%s\n' "$rest"
    printf '%s\n' "$rest" | grep -q GG_DS_REMOTE_END && { fin=1; break; }
    echo "[$(date +%T)] STOP: procesul de pe MacBook (pid $RP) nu mai există și n-a ajuns la final"; break
  fi
  now=$(date +%s)
  if [ $((now-last)) -ge 30 ] && [ $((now-lp)) -ge 30 ]; then lp=$now
    echo "[$(date +%T)] (puls) $(( (now-last)/60 ))m$(( (now-last)%60 ))s fără linii noi, total $(( (now-t0)/60 )) min | pas: $pas"
  fi
done
[ $fin = 1 ] || echo "ATENȚIE: proba n-a terminat normal; ieșirea rămâne pe MacBook în /tmp/gg-iss070g.txt"
scp -q -o ControlPath="$CP" "${GG_MB_SSHID[@]}" "$TARGET:/tmp/gg-iss070g-dovezi.tgz" "$EV" 2>/dev/null && echo "[$(date +%T)] dovezi copiate: $EV" || echo "[$(date +%T)] dovezi: nimic de copiat"
[ $fin = 1 ] && "${SSH[@]}" 'rm -f /tmp/gg-iss070g.txt /tmp/gg-iss070g-dovezi.tgz; ls -d "$HOME/Developer/GG-ISS070-GARDA" /tmp/gg-iss070g.txt /tmp/gg-iss070g-dovezi.tgz 2>/dev/null || echo "curățare MacBook: ZERO LEFTOVERS"' 2>&1
ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1
echo "GG_ISS070_GARDA_END $(date '+%F %T')"
} 2>&1 | tee "$OUT"
# ---- verdictul, citit automat de instalare (o singură linie, la final)
KB="$M/build/libGGKeplerFramebuffer.dylib"; r=""
grep -a -q 'STOP:' "$OUT" && r="${r}STOP,"
grep -a -q 'GG_DS_REMOTE_END' "$OUT" && grep -a -q 'ZERO LEFTOVERS' "$OUT" || r="${r}proba_MacBook_neterminata,"
grep -a -q 'K1h refăcut = d879e3c6041d (identic' "$OUT" || r="${r}K1h_nereproductibil,"
grep -a -q 'K1m refăcut identic' "$OUT" || r="${r}K1m_nereproductibil,"
grep -a '  garda (aplicația de probă): ' "$OUT" | tail -1 | grep -q ': PASS' || r="${r}GARDA,"
grep -a '  control fără gardă: ' "$OUT" | tail -1 | grep -q -E ': (PASS|PARTIAL) \(agățate fără gardă: [23] din 3' || r="${r}CONTROL,"
grep -a '  K1m (k1htest complet): ' "$OUT" | tail -1 | grep -q ': PASS' || r="${r}K1H,"
grep -a '  K1m (k1htest control): ' "$OUT" | tail -1 | grep -q ': PASS' || r="${r}K1H_control,"
grep -a -q 'izolare: procese cu K-ul instalat încărcat lângă cel probat: 0 (așteptat 0)' "$OUT" || r="${r}proba_contaminata,"
[ -f "$KB" ] || r="${r}fara_binar,"
if [ -z "$r" ]; then
  ks=$(shasum -a 256 "$KB" | awk '{print $1}'); ku=$(otool -l "$KB" | awk '$1=="uuid"{print $2; exit}'); kz=$(stat -f %z "$KB")
  grep -q "^$ks  build/libGGKeplerFramebuffer.dylib" "$M/build/SHA256SUMS.txt" || r="${r}SHA256SUMS,"
fi
if [ -z "$r" ]; then VL="GG_ISS070_GARDA_VERDICT=PASS sha=$ks uuid=$ku size=$kz path=$KB"; RC=0
else VL="GG_ISS070_GARDA_VERDICT=FAIL motiv=${r%,}"; RC=1; fi
echo "$VL" | tee -a "$OUT"
echo; echo "Raport: $OUT"
exit $RC

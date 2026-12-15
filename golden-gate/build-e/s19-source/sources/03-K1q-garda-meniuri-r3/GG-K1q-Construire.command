#!/bin/bash
# GG-K1q-Construire r1 (15.12.2026 03:28) — GG-ISS-070 (meniul Apple din Finder): K1q = K1o 4519ed48 (instalat în S16/S17) cu garda de
#   meniuri GG-HAO-MENUGUARD r3 în locul lui r1. NU INSTALEAZĂ NIMIC. Fără sudo, fără pași de la Alex (doar parola SSH o dată).
# DE CE: proba K1p (garda r2, 15.12 03:21) a închis meniul invizibil în toate cazurile, iar refacerea legăturii (aplicația iese din
#   față și revine) a mers în 2 din 3. După revenirea din cazul C aplicația era activă, dar fereastra ei rămăsese în afara ecranului
#   (WindowServer), iar în D, pornit din starea asta, macOS a refuzat revenirea. r3: ține minte ferestrele vizibile înainte de
#   refacere și le readuce pe ecran după revenire; revenirea are trei trepte (activate; API-ul vechi + ferestrele; toate ferestrele).
#   Criteriile de detectare, închidere și declanșare rămân cele din r2. Verificarea constructorilor: aceiași ca la K1o (corectura
#   din GG-K1p-Construire r2: K1o instalat are deja 1, __GLOBAL__sub_I_AirI16.mm).
#   pas 0 (≤30 s) iMac și MacBook liberi, Xcode/SDK pe iMac, toate sursele cu sha-urile lor
#   pas 1 (≤3 min, iMac) K1o refăcut din sursele neschimbate (trebuie = 4519ed48 instalat), K1q = aceleași obiecte cu MenuGuard r3;
#                  exporturi = K1o, aceleași dependențe, aceiași constructori statici ca K1o, 0 avertismente în r3, a doua legare identică; aplicația de probă
#   pas 2 (≤4 min, MacBook) aplicația de probă cu K1q (K-ul instalat nu se armează în ea): A meniu vizibil neatins; B/C/D meniu
#                  invizibil închis în 2,5–7 s ȘI legătura refăcută (aplicația iese din față și revine, cu fereastra pe ecran); E vizibil
#                  după; G (doar INFO) aceeași stare fără nicio fereastră a aplicației, ca Finder doar cu biroul; F aceeași stare cu
#                  aplicația în spate: închis, dar fără mutarea aplicației; controlul fără gardă: B/C/D rămân agățate.
#   PE ECRANUL MACBOOK-ULUI apare ~2 min o fereastră mică „GG proba gărzii de meniu r3”, iar fereastra activă se schimbă singură de
#   câteva ori; nu scrie nimic pe MacBook cât rulează. Se închide singură.
# Rezultat păstrat: ~/Desktop/Golden/GG-S18/K1q/build/ (K1q + SHA256SUMS.txt). ZERO LEFTOVERS pe MacBook.
# Raport: GG-S18/K1q/rapoarte/K1q-Construire-<ora>.txt. Linia finală: GG_K1Q_CONSTRUIRE=PASS|FAIL k1q_sha=… k1q_uuid=…
set -u
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
G="$HOME/Desktop/Golden"; D="$G/GG-R4"; S="$D/K1f-bc"; T="$D/K1f-tg"; CG="$G/GG-VREME-R3/CPUGUARD"; K4="$G/GG-VREME-R4/K1g"; K5="$G/GG-VREME-R5/K1h"
C="$G/GG-METAL-KEPLER-R1-Candidat"; E="$G/GG-VREME-R1/K1e"; M="$G/GG-ISS070-GARDA"; N="$G/GG-S10"; O="$G/GG-S16/K1o"; P="$G/GG-S18/K1q"; TARGET="${1:-}"
K1O=4519ed48df533457837d7ba8e41b7f92c1a39d836bec3b59a0c6d3a7b85433b1
STAMP=$(date +%Y%m%d-%H%M%S); mkdir -p "$P/rapoarte" "$P/build"; OUT="$P/rapoarte/K1q-Construire-$STAMP.txt"
L="$P/build/lucru-$STAMP"; mkdir -p "$L/k1o" "$L/k1q" "$L/k1q2" || { echo "STOP: nu pot crea $L"; exit 1; }
CP="/tmp/gg-k1qc-%C"
. "$G/GG-RETEA/gg-macbook.sh" || { echo "STOP: lipsește GG-RETEA/gg-macbook.sh"; exit 1; }; GG_MB_ORA=0
sha() { shasum -a 256 "$1" | awk '{print $1}'; }
initc() { otool -l "$1" | perl -ne '$s=$1 if /sectname (__mod_init_func|__init_offsets)/; if($s && /^\s+size (0x[0-9a-f]+)/){ $n+=hex($1)/($s eq "__init_offsets"?4:8); $s="" } END{print $n+0}'; }
exec > >(while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done | tee "$OUT") 2>&1
OP=$!
fin(){ echo "GG_K1Q_CONSTRUIRE=$1${2:+ $2}"; echo "Raport: $OUT"; echo "Spune-mi „gata K1q”."; ssh -O exit -o ControlPath="$CP" "${TARGET:-x}" >/dev/null 2>&1
  exec >/dev/null 2>&1; i=0; while kill -0 "$OP" 2>/dev/null && [ $i -lt 150 ]; do sleep 0.1; i=$((i+1)); done; exit 0; }
echo "GG_K1Q_CONSTRUIRE r1 start $(date '+%F %T')"

echo "=== pas 0: verificări (≤30 s)"
DP=$(pgrep -f 'GG-S1[1-8]-(Dupa|Restart|Instalare|Pregatire|Final|AirDrop|Urmarire)\.command|GG-L1[0-9]-Construire\.command|GG-ISS0[0-9]{2}-[A-Za-z0-9-]+\.command' | tr '\n' ' ')
[ -z "${DP// /}" ] || { echo "STOP: altă comandă rulează încă pe iMac (pid $DP); las-o să termine, apoi pornește din nou"; fin FAIL; }
cc=$(xcrun --find clang 2>/dev/null); sdk=/Applications/Xcode.app/Contents/Developer/Platforms/MacOSX.platform/Developer/SDKs/MacOSX26.5.sdk
[ -d "$sdk" ] || sdk=$(xcrun --sdk macosx --show-sdk-path 2>/dev/null)
[ -x "$cc" ] && [ -d "$sdk" ] || { echo "STOP: lipsește clang sau SDK-ul pe iMac (nu instalez nimic)"; fin FAIL; }
echo "iMac: $("$cc" --version | head -1); SDK: $(basename "$sdk")"
ok=1
for w in "$C/kepler/Encoder.m b28f1da09b911dcd7a4b173c825e1281510dd98f947420221cc45a5d94c987c9" "$C/kepler/kepler_log.h 7275a0b5385f2db3fb350565e3f38fe89e0bea6db1957e9175bdebc9d2ab5f08" \
         "$C/kepler/frontend.h 3c16f895e158e75f4aa1e8b2547214b13094c5e853556479def5cb3219a5553f" "$E/gg_at.h 05e9af793b58f478af0536e8783db72bf46f4954518a45a398c42dc6f8714ef0" \
         "$T/TexGuard.m bca114e42b4d3c59c28c61ee2e472b92fa421c143e9e7a89d3c113d24d41c24d" \
         "$S/BufCoherence.m f70297905b240e020d93de2f3bea592ce3fa267c1d1458f63bb53859bfe202fd" "$S/bc_k1f.h b779349edcbc72493a165c551ec27a37cdeca014b15216a2bd8af5e7bb7e6723" \
         "$CG/K1f-ds4/DSGuard.m 42b99d7b87c54e483be3442b6e2ebdad54fae6ad1eeaee8f845091481f2e6463" \
         "$K4/WeatherRamp.m 9bd04032e239672aa001fc5da016ffdcca185c4cb582c101eaa6a408e7201a1c" \
         "$K5/WeatherASTC.m b0ccd97f9c31f1a02fb86387da15cfd1f799593dc1159412d82f802587c91955" "$K5/CpuGuard.m 94ca898f0eb7fada78463c765d0aee89294f37c6056af761bcfd9c1f91fdd637" \
         "$M/MenuGuard.m 34d8c1eb6c5790dae7014c6e459d98d18879538c83e5b1634327a336f7b22eac" \
         "$N/src/KeplerHAO.m e217591048645136d474b8c57619eb04df46702cd322c87f1b8d9f1a2dff9195" "$N/src/AirI16.mm a72cdaa57ec9ac66965c4b9c4a39150d1a4f87aeb47ef53a7946955165b604c0" \
         "$O/src/KeplerHAO.m 52cdadad3b14c8055db38a562626a6dd05a7624076e1b87205b1ffcf6de5dd24" "$O/src/ArchiveGuard.m 68a96d22c31ff96dcacc9fb3905f7e09473052286e7a673e0ae3db252f1a445f" \
         "$P/src/MenuGuard.m 0473b0bbb7be2f89c0ba9d5564f813e34a2758c8257efd28aefab024076ec41f" "$P/src/menutest.m 0d69436346aa343c05ea751d90a51178e8b83b2f5fedfd5b9df75e36bd0bf3f1" "$P/src/Info.plist 28e6075c3248b20731b5db44457573a17c37d29aa9889a0420f95c249a9125e8"; do
  set -- $w; [ -f "$1" ] && [ "$(sha "$1")" = "$2" ] && echo "neschimbat: ${1#$G/} ${2:0:8}" || { echo "STOP: $1 lipsește sau diferă"; ok=0; }
done
[ $ok = 1 ] || fin FAIL

echo "=== pas 1: construire pe iMac (≤3 min)"
KF=(-arch x86_64 -isysroot "$sdk" -mmacosx-version-min=15.0 -O2 -fobjc-arc -fblocks -Wno-deprecated-declarations)
MF=(-arch x86_64 -isysroot "$sdk" -mmacosx-version-min=15.0 -O2 -fno-objc-arc -fblocks -Wno-deprecated-declarations)
EF=(-include "$C/kepler/kepler_log.h" -DFBState=GGK1FBState -DFBFramebufferFunction=GGFramebufferFunction -DFBFramebufferVertexFunction=GGFramebufferVertexFunction -I "$C/kepler")
cb() { perl -e 'alarm 120; exec @ARGV' "$cc" "$@" >> "$L/cc.log" 2>&1; }
# LK <obiect KeplerHAO> <ieșire> [obiecte suplimentare…] — ordinea obiectelor din K1h/K1m/K1n/K1o neschimbată
LK() { local kh=$1 o=$2; shift 2
  cb "${KF[@]}" -dynamiclib -install_name /usr/lib/hao/libGGKeplerFramebuffer.dylib "$L/encoder.o" "$kh" "$L/wr-k1g.o" "$L/astc-k1h.o" "$L/tgd.o" "$L/bcm.o" "$L/dsg.o" "$L/cpg-k1h.o" "$@" \
     -framework Foundation -framework Metal -lobjc -o "$o" && codesign --force --sign - "$o" >/dev/null 2>&1 && codesign --verify --strict "$o" >/dev/null 2>&1; }
cb "${KF[@]}" "${EF[@]}" -c "$C/kepler/Encoder.m" -o "$L/encoder.o" && \
cb "${MF[@]}" -Wall -Wextra -Wno-unused-parameter -c "$K4/WeatherRamp.m" -o "$L/wr-k1g.o" && \
cb "${MF[@]}" -Wall -Wextra -Wno-unused-parameter -c "$T/TexGuard.m" -o "$L/tgd.o" && \
cb "${MF[@]}" -Wall -Wextra -Wno-unused-parameter -include "$S/bc_k1f.h" -c "$S/BufCoherence.m" -o "$L/bcm.o" && \
cb "${MF[@]}" -Wall -Wextra -Wno-unused-parameter -c "$CG/K1f-ds4/DSGuard.m" -o "$L/dsg.o" && \
cb "${MF[@]}" -Wall -Wextra -Wno-unused-parameter -Wno-unguarded-availability-new -I "$E" -c "$K5/WeatherASTC.m" -o "$L/astc-k1h.o" && \
cb "${MF[@]}" -Wall -Wextra -Wno-unused-parameter -c "$K5/CpuGuard.m" -o "$L/cpg-k1h.o" && \
cb "${MF[@]}" -Wall -Wextra -Wno-unused-parameter -c "$M/MenuGuard.m" -o "$L/mg.o" && \
cb -x objective-c++ -arch x86_64 -isysroot "$sdk" -mmacosx-version-min=15.0 -O2 -fobjc-arc -fblocks -std=c++17 -Wall -Wextra -Wno-unused-parameter -Wno-deprecated-declarations -c "$N/src/AirI16.mm" -o "$L/airi16.o" && \
cb "${KF[@]}" -c "$O/src/KeplerHAO.m" -o "$L/kh-k1o.o" && \
cb "${MF[@]}" -Wall -Wextra -Wno-unused-parameter -c "$O/src/ArchiveGuard.m" -o "$L/ag.o" && \
LK "$L/kh-k1o.o" "$L/k1o/libGGKeplerFramebuffer.dylib" "$L/mg.o" "$L/airi16.o" "$L/ag.o" -lc++ || { echo "STOP: K1o nu se reconstruiește:"; grep -E 'error' "$L/cc.log" | tail -10 | cut -c1-220; fin FAIL; }
k=$(sha "$L/k1o/libGGKeplerFramebuffer.dylib")
if [ "$k" = "$K1O" ]; then echo "PASS  K1o refăcut = 4519ed48 (identic cu cel instalat în S16/S17): restul obiectelor din K1q sunt cele instalate"; BAZA=1
else echo "FAIL  K1o refăcut = ${k:0:12}, nu 4519ed48 (unealta de pe iMac s-a schimbat?): K1q NU se poate califica drept „K1o + garda r3”"; BAZA=0; fi
echo "--- K1q = K1o cu MenuGuard r3 în locul lui r1"
cb "${MF[@]}" -Wall -Wextra -Wno-unused-parameter -c "$P/src/MenuGuard.m" -o "$L/mg2.o" && \
LK "$L/kh-k1o.o" "$L/k1q/libGGKeplerFramebuffer.dylib" "$L/mg2.o" "$L/airi16.o" "$L/ag.o" -lc++ || { echo "STOP: K1q nu se construiește:"; grep -E 'error|warning' "$L/cc.log" | grep 'GG-S18/K1q' | tail -15 | cut -c1-220; fin FAIL; }
K1Q=$(sha "$L/k1q/libGGKeplerFramebuffer.dylib"); K1QU=$(otool -l "$L/k1q/libGGKeplerFramebuffer.dylib" | awk '$1=="uuid" {print $2; exit}')
wmg=$(grep 'GG-S18/K1q/src/MenuGuard.m' "$L/cc.log" | grep -c 'warning:')
echo "K1q construit: $K1Q ($(stat -f %z "$L/k1q/libGGKeplerFramebuffer.dylib") octeți, UUID $K1QU); avertismente MenuGuard r3: $wmg"
[ "$wmg" = 0 ] && echo "PASS  0 avertismente în MenuGuard r3" || { echo "FAIL  avertismente în MenuGuard r3:"; grep 'GG-S18/K1q/src/MenuGuard.m' "$L/cc.log" | grep 'warning:' | head -8 | cut -c1-220; BAZA=0; }
LK "$L/kh-k1o.o" "$L/k1q2/libGGKeplerFramebuffer.dylib" "$L/mg2.o" "$L/airi16.o" "$L/ag.o" -lc++
[ "$(sha "$L/k1q2/libGGKeplerFramebuffer.dylib")" = "$K1Q" ] && echo "PASS  K1q refăcut identic (a doua legare)" || { echo "FAIL  K1q nu se reface identic la a doua legare"; BAZA=0; }
no=$(nm -gU "$L/k1o/libGGKeplerFramebuffer.dylib" | awk '{print $3}' | sort | tr '\n' ' '); np=$(nm -gU "$L/k1q/libGGKeplerFramebuffer.dylib" | awk '{print $3}' | sort | tr '\n' ' ')
[ "$no" = "$np" ] && echo "PASS  exporturile = K1o ($(printf '%s' "$np" | wc -w | tr -d ' '))" || { echo "FAIL  exporturile diferă de K1o"; BAZA=0; }
dk=$(otool -L "$L/k1o/libGGKeplerFramebuffer.dylib" | tail -n +2 | awk '{print $1}' | sort | tr '\n' ' '); dp=$(otool -L "$L/k1q/libGGKeplerFramebuffer.dylib" | tail -n +2 | awk '{print $1}' | sort | tr '\n' ' ')
[ "$dk" = "$dp" ] && echo "PASS  dependențele = K1o ($(printf '%s' "$dp" | wc -w | tr -d ' '); fără AppKit legat)" || { echo "FAIL  dependențele diferă: $dp"; BAZA=0; }
co=$(initc "$L/k1o/libGGKeplerFramebuffer.dylib"); ci=$(initc "$L/k1q/libGGKeplerFramebuffer.dylib")
so=$(nm "$L/k1o/libGGKeplerFramebuffer.dylib" | awk '$3 ~ /^__GLOBAL__sub_I_/ {print $3}' | sort | tr '\n' ' '); sp=$(nm "$L/k1q/libGGKeplerFramebuffer.dylib" | awk '$3 ~ /^__GLOBAL__sub_I_/ {print $3}' | sort | tr '\n' ' ')
[ "$ci" = "$co" ] && [ "$sp" = "$so" ] && echo "PASS  constructori statici = K1o ($ci: ${sp:-niciunul}; garda r3 nu adaugă niciunul)" || { echo "FAIL  constructori statici: K1q $ci ($sp), K1o $co ($so)"; BAZA=0; }
grep -a -q 'armed r3 pid=%d' "$L/k1q/libGGKeplerFramebuffer.dylib" && grep -a -q 'relink pid=%d how=%s' "$L/k1q/libGGKeplerFramebuffer.dylib" && echo "PASS  garda r3 e în binar (armed r3, relink)" || { echo "FAIL  textele gărzii r2 lipsesc din binar"; BAZA=0; }
echo "--- aplicația de probă"
mkdir -p "$L/MenuTest.app/Contents/MacOS"; cp "$P/src/Info.plist" "$L/MenuTest.app/Contents/Info.plist"
perl -e 'alarm 60; exec @ARGV' "$cc" -arch x86_64 -isysroot "$sdk" -mmacosx-version-min=15.0 -O1 -fobjc-arc -Wall -Wno-deprecated-declarations "$P/src/menutest.m" \
  -framework AppKit -framework CoreGraphics -o "$L/MenuTest.app/Contents/MacOS/menutest" >> "$L/cc.log" 2>&1 || { echo "STOP: menutest nu se construiește:"; grep -E 'menutest.m.*error' "$L/cc.log" | head -8 | cut -c1-220; fin FAIL; }
echo "menutest r3: avertismente $(grep 'menutest.m' "$L/cc.log" | grep -c 'warning:')"; grep -E 'menutest.m.*warning' "$L/cc.log" | head -4 | cut -c1-200 | sed 's/^/  /'
codesign --force --sign - "$L/MenuTest.app" >/dev/null 2>&1
cp -f "$L/k1q/libGGKeplerFramebuffer.dylib" "$P/build/libGGKeplerFramebuffer-K1q.dylib"
( cd "$P" && shasum -a 256 build/libGGKeplerFramebuffer-K1q.dylib src/MenuGuard.m src/menutest.m src/Info.plist > build/SHA256SUMS.txt
  echo "baza: K1o $K1O (instalat în S16/S17; revenire); K1o refăcut identic: $BAZA; UUID K1q $K1QU; obiectele intermediare: build/lucru-$STAMP" >> build/SHA256SUMS.txt )
echo "păstrat: GG-S18/K1q/build (K1q + SHA256SUMS.txt); nimic instalat"

echo "=== pas 2: proba pe MacBook (≤4 min, automat; nimic instalat)"
read -r -d '' REMOTE <<'EOF'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
W="$HOME/Developer/GG-K1QC"
echo "VIATA_K1Q $(date '+%F %T') pid $$"
cd "$W" || { echo "STOP: nu pot intra în $W"; echo GG_K1Q_REMOTE_END; exit 1; }
exec > >(while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done) 2>&1
LSR=/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister
APP="$W/MenuTest.app"; EXE="$APP/Contents/MacOS/menutest"; K="$W/libGGKeplerFramebuffer.dylib"
fin(){ pkill -f "$EXE" 2>/dev/null
  find "$HOME/Library/Logs/DiagnosticReports" -maxdepth 1 -name 'menutest*' -newer "$W/t0" 2>/dev/null | while read -r f; do echo "  raport de crash al probei: $(basename "$f")"; done
  [ -x "$LSR" ] && "$LSR" -u "$APP" >/dev/null 2>&1
  cd "$HOME"; rm -rf "$W"; echo GG_K1Q_REMOTE_END; exit 0; }
touch "$W/t0"
echo "sistem: $(sw_vers -productVersion) ($(sw_vers -buildVersion)); instalat acum: K1 $(shasum -a 256 /usr/lib/hao/libGGKeplerFramebuffer.dylib 2>/dev/null | cut -c1-12) (neatins)"
echo "probat (neinstalat): K1q $(shasum -a 256 "$K" | cut -c1-12)"
[ -x "$EXE" ] && [ -f "$K" ] || { echo "STOP: lipsesc fișierele probei"; fin; }
mt(){ local mo=$1 f="$W/mt-$1.txt" lim=$2 s=$(date +%s) how=open
  rm -f "$f" "$f.err"
  open -n -a "$APP" --args "$K" "$f" "$mo" > open-$mo.err 2>&1
  for i in $(seq 1 15); do [ -s "$f" ] && break; sleep 1; done
  if [ ! -s "$f" ]; then how=direct; echo "  (open nu a pornit aplicația în 15 s: $(head -c 200 open-$mo.err | tr '\n' ' '); pornesc direct)"
    GG_KEPLER_DISABLE=1 "$EXE" "$K" "$f" "$mo" > /dev/null 2>&1 & fi
  while [ $(( $(date +%s)-s )) -lt "$lim" ]; do grep -a -q '^MT REZULTAT' "$f" 2>/dev/null && break; sleep 1; done
  sleep 1; pkill -f "$EXE" 2>/dev/null
  echo "  pornită: $how; durată $(( $(date +%s)-s )) s"
  grep -a '^MT ' "$f" 2>/dev/null | sed 's/^MT /  /' | cut -c1-700
  grep -a -h 'GG_MENUGUARD' "$f.err" 2>/dev/null | head -24 | cut -c1-400 | sed 's/^/    jurnal: /'
  grep -a -q '^MT REZULTAT' "$f" 2>/dev/null || echo "  MT REZULTAT lipsă (aplicația nu a terminat în $lim s)"; }
echo "--- 2a: garda r3 în aplicația de probă (A, B, C, D cu refacere și fereastra pe ecran, E, G doar INFO, F fără refacere; ≤150 s)"
mt guard 150
echo "--- 2b: controlul fără gardă (B, C, D trebuie să rămână agățate până la plasa probei; ≤60 s)"
mt control 60
echo "=== concluzie pe MacBook"
nc=$(grep -a -l -E 'is implemented in both /usr/lib/hao/libGGKeplerFramebuffer|GG_E_KEPLER_NATIVE ADMISSION armed=1' mt-*.txt.err 2>/dev/null | wc -l | tr -d ' ')
echo "  izolare: procese cu K-ul instalat încărcat lângă cel probat: $nc (așteptat 0)"
echo "  garda r3 (aplicația de probă): $(grep -a '^MT REZULTAT' mt-guard.txt 2>/dev/null | sed 's/^MT REZULTAT //')"
echo "  control fără gardă: $(grep -a '^MT REZULTAT' mt-control.txt 2>/dev/null | sed 's/^MT REZULTAT //')"
fin
EOF
gg_mb_gaseste "$TARGET" || { echo "STOP: MacBook-ul nu e găsit în rețea"; fin FAIL; }; TARGET=$GG_MB_TINTA
SSH=(ssh -o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=20 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=15m "${GG_MB_SSHID[@]}" "$TARGET")
echo ">>> Parola MacBook-ului pentru SSH (o singură dată):"
"${SSH[@]}" true </dev/null || { echo "STOP: MacBook-ul nu răspunde prin SSH; pe MacBook nu s-a pornit nimic"; fin FAIL; }
gg_mb_noteaza "$("${SSH[@]}" 'scutil --get LocalHostName' 2>/dev/null </dev/null)"
r(){ perl -e 'alarm shift; exec @ARGV' "$1" "${SSH[@]}" "export PATH=/usr/bin:/bin:/usr/sbin:/sbin; $2" 2>/dev/null < /dev/null; }
busy=$(r 30 'pgrep -f "Developer/GG-[A-Z0-9]+[-/]|gg_userservice_relay|/tmp/gg-(a28|dif|s8|s9|s10|s16|s17|avcq)" | tr "\n" " "; pgrep -x make | tr "\n" " "')
[ -z "${busy// /}" ] || { echo "STOP: pe MacBook rulează altă probă sau o compilare (pid $busy). N-o întrerup; rulează din nou după ce se termină."; fin FAIL; }
r 30 'rm -rf "$HOME/Developer/GG-K1QC"; mkdir -p -m 700 "$HOME/Developer/GG-K1QC"'
scp -q -r -o ControlPath="$CP" "${GG_MB_SSHID[@]}" "$L/k1q/libGGKeplerFramebuffer.dylib" "$L/MenuTest.app" "$TARGET:Developer/GG-K1QC/" || { echo "STOP: copierea a eșuat"; r 30 'rm -rf "$HOME/Developer/GG-K1QC"'; fin FAIL; }
rk=$(r 30 'shasum -a 256 "$HOME/Developer/GG-K1QC/libGGKeplerFramebuffer.dylib" | cut -d" " -f1')
[ "$rk" = "$K1Q" ] && echo "K1q și aplicația de probă copiate pe MacBook (SHA identic)" || { echo "STOP: copia diferă ($rk)"; r 30 'rm -rf "$HOME/Developer/GG-K1QC"'; fin FAIL; }
st=$(printf '%s' "$REMOTE" | "${SSH[@]}" 'cat > "$HOME/Developer/GG-K1QC/p.sh"; nohup bash "$HOME/Developer/GG-K1QC/p.sh" > /tmp/gg-k1qc.txt 2>&1 & echo "@@PID $!"' 2>&1)
RP=$(printf '%s\n' "$st" | sed -n 's/^@@PID \([0-9][0-9]*\)$/\1/p' | tail -1)
[ -n "$RP" ] || { echo "STOP: pornirea pe MacBook a eșuat: $st"; r 30 'rm -rf "$HOME/Developer/GG-K1QC"'; fin FAIL; }
echo "pornit pe MacBook (pid $RP); aștept prima linie (maximum 30 s)"
ok=0; for i in 1 2 3 4 5 6; do sleep 5; r 20 'grep -q "^VIATA_K1Q" /tmp/gg-k1qc.txt' && { ok=1; break; }; done
if [ $ok = 0 ]; then
  echo "STOP: testul de viață a eșuat (fără prima linie în 30 s). Stare:"
  r 30 "ps -o pid,etime,stat,command -p $RP 2>&1 | cut -c1-200; head -c 600 /tmp/gg-k1qc.txt; kill -9 $RP 2>/dev/null; rm -rf \$HOME/Developer/GG-K1QC /tmp/gg-k1qc.txt" | sed 's/^/    /'
  fin FAIL
fi
n=0; done_=0; t0=$(date +%s); last=$t0; lp=$t0
for i in $(seq 1 90); do
  sleep 5
  chunk=$(r 30 "f=/tmp/gg-k1qc.txt; c=\$(wc -l < \$f 2>/dev/null | tr -d ' '); c=\${c:-0}; [ \$c -gt $n ] && sed -n \"$((n+1)),\${c}p\" \$f; echo \"@@C \$c\"; kill -0 $RP 2>/dev/null && echo '@@VIU 1' || echo '@@VIU 0'") || continue
  c=$(printf '%s\n' "$chunk" | sed -n 's/^@@C \([0-9][0-9]*\)$/\1/p' | tail -1); [ -n "$c" ] || continue
  new=$(printf '%s\n' "$chunk" | grep -v '^@@' | grep -v '^$'); [ -n "$new" ] && printf '%s\n' "$new" | tee -a "$L/remote.txt"
  [ "$c" -gt "$n" ] && { n=$c; last=$(date +%s); lp=$last; }
  printf '%s\n' "$chunk" | grep -q GG_K1Q_REMOTE_END && { done_=1; break; }
  if printf '%s\n' "$chunk" | grep -q '^@@VIU 0'; then
    sleep 2; rest=$(r 30 "sed -n '$((n+1)),\$p' /tmp/gg-k1qc.txt"); [ -n "$rest" ] && printf '%s\n' "$rest" | tee -a "$L/remote.txt"
    printf '%s\n' "$rest" | grep -q GG_K1Q_REMOTE_END && { done_=1; break; }
    echo "STOP: procesul de pe MacBook (pid $RP) nu mai există și n-a ajuns la final"; break
  fi
  now=$(date +%s); [ $((now-last)) -ge 30 ] && [ $((now-lp)) -ge 30 ] && { lp=$now; echo "(puls) $(( (now-last) ))s fără linii noi, total $(( (now-t0) )) s"; }
done
CL=""; if [ $done_ = 1 ]; then CL=$(r 30 'rm -f /tmp/gg-k1qc.txt; ls -d "$HOME/Developer/GG-K1QC" /tmp/gg-k1qc.txt 2>/dev/null || echo "curățare MacBook: ZERO LEFTOVERS"'); echo "$CL"
else echo "ATENȚIE: proba n-a terminat normal; ieșirea rămâne pe MacBook în /tmp/gg-k1qc.txt"; fi
RT="$L/remote.txt"; touch "$RT"
echo "=== verdict"
v=PASS
[ "$BAZA" = 1 ] || { echo "FAIL  baza K1o / construcția K1q (vezi pas 1)"; v=FAIL; }
grep -a -q 'GG_K1Q_REMOTE_END' "$RT" && printf '%s' "$CL" | grep -q 'ZERO LEFTOVERS' || { echo "FAIL  proba de pe MacBook nu s-a terminat curat"; v=FAIL; }
grep -a '  garda r3 (aplicația de probă): ' "$RT" | tail -1 | grep -q ': PASS' && echo "PASS  garda r3: meniul invizibil închis și legătura refăcută, cu fereastra pe ecran; meniurile vizibile neatinse" || { echo "FAIL  garda r3 în aplicația de probă"; v=FAIL; }
grep -a '  control fără gardă: ' "$RT" | tail -1 | grep -q -E ': (PASS|PARTIAL) \(agățate fără gardă: [23] din 3' && echo "PASS  controlul: fără gardă, starea simulată chiar se agață" || { echo "FAIL  controlul fără gardă"; v=FAIL; }
grep -a -q 'izolare: procese cu K-ul instalat încărcat lângă cel probat: 0 (așteptat 0)' "$RT" && echo "PASS  izolare (K-ul instalat nu s-a amestecat în probă)" || { echo "FAIL  izolarea probei"; v=FAIL; }
echo "K1q: $K1Q (UUID $K1QU)"
fin "$v" "k1q_sha=$K1Q k1q_uuid=$K1QU"

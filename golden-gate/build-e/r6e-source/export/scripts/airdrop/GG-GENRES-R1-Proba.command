#!/bin/bash
# GG-GENRES-R1-Proba (rev. 3: test gazdă corectat, swiftc -Onone în paralel, progres vizibil) — calificarea PRIVATĂ a reparației sistemice GG-CORE-GENRES-BARE r1 (firul AirDrop: GG-ISS-039, GG-ISS-036).
# Rulează pe iMac, lucrează pe MacBook prin SSH. NIMIC INSTALAT: /usr/lib/hao, /usr/libexec/hao, AOT de sistem, macOS, OCLP, PSP, EFI neatinse.
# Defectul: o funcție/getter ASYNC a unui tip generic NATIV (ex. SharingCore.SFProgressTask<A,B>.finalValue : B) face rezultatul
#   cu martorii x86_64; un Optional gol cu locuitori de pointer (Node??, (Int, Node?)?) e 0x2 pe x86_64 și 0x1 pe arm64, iar codul
#   arm64 citește 0x2 ca obiect viu -> objc_retain/swift_retain(0x2) -> sharingd cade -> AirDrop „Eșuat”, fereastra rămâne blocată.
# Reparația r1 (06-GENRES-BARE-r1.patch, doar src/swiftcc.c + testul gazdă): regula existentă pentru rezultate G? se extinde la
#   rezultatul „parametru generic gol” al apelurilor ASYNC; conversia rămâne condusă de TIP (doar tipurile ale căror goluri diferă).
# Etape:
#   pas 0 (≤1 min)   stare: HAO instalat (control), baza privată GG-R3/priv/full, patch-ul sosit cu sha256 fixat
#   pas 1 (≤10 min)  copie a arborelui R3 full (digest c8fca352), test_bridge pe bază
#   pas 2 (≤60 min)  patch 06 (dry-run), libhao candidat INCREMENTAL (doar swiftcc.c) + hao-r privat; contracte; test_bridge
#   pas 3 (≤80 min)  fixture: bibliotecă GGGen NATIVĂ x86_64 + client x86_64 (ORACOL) și arm64
#   pas 4-5          fiecare caz în proces separat: ORACOL / CONTROL (HAO instalat) / BAZA R3 / CANDIDAT; verdict pe cazuri
#   pas 6 (≤15 min)  candidat sub --interp și cu AOT PRIVAT (cache în directorul probei), a doua rulare, biblioteca încărcată
#   pas 7            sha.txt; pe MacBook rămâne doar ~/Developer/GG-GENRES/priv (candidatul) + jurnale mici
# PASS = candidatul identic cu nativul linie cu linie (Optional gol/plin, Int?=2 și Int=2 neatinse, ownership, eroare, sincron,
#        async cu și fără suspendare reală, 3000x cald, 64 sarcini paralele) în JIT, interpretor și AOT privat; contracte OK.
set -u
D="$HOME/Desktop/Golden/GG-AIRDROP-R1"; P="$D/GENRES-BARE-r1/06-GENRES-BARE-r1.patch"; PSHA=62e038eb05bc1229f10f4205071ebf5f89a55a491aeda3b5b48725474414dee0
FX="$D/GENRES-BARE-r1/fixture"; S=$(date +%Y%m%d-%H%M%S); mkdir -p "$D/rapoarte" "$D/tmp"; OUT="$D/rapoarte/GENRES-R1-$S.txt"
CP="/tmp/gg-genres-%C"
{
echo "GG_GENRES_R1 start $(date '+%F %T')"
[ "$(shasum -a 256 "$P" 2>/dev/null | cut -d' ' -f1)" = "$PSHA" ] || { echo "STOP: $P lipsește sau are alt sha256"; exit 1; }
[ -f "$FX/gg.swift" ] && [ -f "$FX/c.swift" ] || { echo "STOP: lipsesc sursele fixture-ului în $FX"; exit 1; }
# MacBook-ul prin sursa comună GG-RETEA (DHCP: adresa se poate schimba; identitatea = cheia de gazdă cunoscută)
. "$HOME/Desktop/Golden/GG-RETEA/gg-macbook.sh" || { echo "STOP: lipsește GG-RETEA/gg-macbook.sh"; exit 1; }
gg_mb_gaseste "${1:-}" || { echo "STOP: MacBook-ul nu a fost găsit în rețea"; exit 1; }; TARGET="$GG_MB_TINTA"
SSH=(ssh -o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=40 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=120m "${GG_MB_SSHID[@]}" "$TARGET")
echo "țintă: $TARGET"
# fixture-ul Swift se compilează pe iMac (rapid); dacă iMac-ul nu are swiftc, se compilează pe MacBook (lent, prin HAO)
FB="$D/tmp/fx-$S"; mkdir -p "$FB/x86" "$FB/arm" "$FB/mc"; cp "$FX/gg.swift" "$FX/c.swift" "$FB/"
SWI=$(xcrun --find swiftc 2>/dev/null); SDKI=$(xcrun --sdk macosx --show-sdk-path 2>/dev/null)
if [ -x "$SWI" ] && [ -d "$SDKI" ]; then
  echo "[$(date +%T)] compilez fixture-ul pe iMac: $("$SWI" --version 2>&1 | head -1)"
  ( cd "$FB" && F=(-sdk "$SDKI" -swift-version 5 -module-cache-path "$FB/mc" -Onone) &&
    "$SWI" -target x86_64-apple-macos14.0 "${F[@]}" -parse-as-library -enable-library-evolution -emit-library -emit-module -emit-module-path x86/GGGen.swiftmodule -module-name GGGen -Xlinker -install_name -Xlinker @rpath/libGGGen.dylib gg.swift -o libGGGen.dylib &&
    "$SWI" -target arm64-apple-macos14.0 "${F[@]}" -parse-as-library -enable-library-evolution -emit-library -emit-module -emit-module-path arm/GGGen.swiftmodule -module-name GGGen -Xlinker -install_name -Xlinker @rpath/libGGGen.dylib gg.swift -o arm/libGGGen.dylib &&
    "$SWI" -target x86_64-apple-macos14.0 "${F[@]}" -parse-as-library -I x86 -L . -lGGGen -Xlinker -rpath -Xlinker /Users/USER/Developer/GG-GENRES/t/lib c.swift -o c-x86_64 &&
    "$SWI" -target arm64-apple-macos14.0 "${F[@]}" -parse-as-library -I arm -L arm -lGGGen -Xlinker -rpath -Xlinker /Users/USER/Developer/GG-GENRES/t/lib c.swift -o c-arm64 ) > "$FB/sw.log" 2>&1 \
    && { echo "iMac: $("$SWI" --version 2>&1 | head -1); SDK $(basename "$SDKI"); -Onone, ținta macOS 14.0" > "$FB/compilator.txt"; echo "[$(date +%T)] fixture compilat pe iMac"; } \
    || { echo "[$(date +%T)] compilarea pe iMac a eșuat (se compilează pe MacBook):"; grep -m4 error "$FB/sw.log" | cut -c1-200; rm -f "$FB/libGGGen.dylib" "$FB/c-x86_64" "$FB/c-arm64"; }
else echo "[$(date +%T)] iMac-ul nu are swiftc: fixture-ul se compilează pe MacBook"; fi
echo ">>> Dacă MacBook-ul cere parola SSH, scrie-o (o singură dată; legătura se refolosește)."
busy=$("${SSH[@]}" 'pgrep -f "Developer/GG-[A-Z0-9]+/" | tr "\n" " "; pgrep -x make | tr "\n" " "; pgrep -fx "bash -s" | tr "\n" " "' 2>/dev/null) || { echo "STOP: MacBook-ul nu răspunde prin SSH"; exit 1; }
[ -z "${busy// /}" ] || { echo "STOP: pe MacBook rulează altă probă sau o compilare (pid $busy), de exemplu calificarea camerei. N-o întrerup și nu suprapun; rulează din nou după ce se termină."; exit 1; }
"${SSH[@]}" 'rm -rf "${HOME:?}/Developer/GG-GENRES"; mkdir -p "${HOME:?}/Developer/GG-GENRES/in/fx"' || { echo "STOP: nu pot pregăti directorul pe MacBook"; exit 1; }
scp -q -o ControlPath="$CP" "${GG_MB_SSHID[@]}" "$P" "$TARGET:Developer/GG-GENRES/in/" || { echo "STOP: copierea patch-ului a eșuat"; exit 1; }
fx=("$FB/gg.swift" "$FB/c.swift"); for x in libGGGen.dylib c-x86_64 c-arm64 compilator.txt; do [ -f "$FB/$x" ] && fx+=("$FB/$x"); done
scp -q -o ControlPath="$CP" "${GG_MB_SSHID[@]}" "${fx[@]}" "$TARGET:Developer/GG-GENRES/in/fx/" || { echo "STOP: copierea fixture-ului a eșuat"; exit 1; }
rm -rf "$FB"
"${SSH[@]}" 'bash -s' <<'EOF' 2>&1
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
exec > >(while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done) 2>&1
exec 3>&1   # progresul pașilor lungi merge aici, chiar când ieșirea comenzii e trimisă într-un jurnal
M="$HOME/Developer/GG-GENRES"; R3="$HOME/Developer/GG-R3"; A="$M/arbore/hao-runtime-e0422273"; PV="$M/priv"; W="$M/t"
PSHA=62e038eb05bc1229f10f4205071ebf5f89a55a491aeda3b5b48725474414dee0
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
  if [ -e "$W/.start" ]; then
    for f in $(find "$HOME/Library/Logs/DiagnosticReports" -maxdepth 1 \( -name 'c-arm64*' -o -name 'c-x86_64*' -o -name 'hao-r*' \) -newer "$W/.start" 2>/dev/null); do
      echo "raport de crash al probei: $(basename "$f") | $(grep -o 'KERN_INVALID_ADDRESS at 0x[0-9a-f]*' "$f" | head -1) | $(grep -o '"symbol":"[^"]*retain[^"]*"' "$f" | head -1)"; rm -f "$f"; done
  fi
  cd "$HOME" && rm -rf "${W:?}" "${M:?}/arbore" "${M:?}/in"
  for x in $(ls -A "$M" 2>/dev/null); do case $x in priv|sha.txt|tb.txt|tb-baza.txt|make-libhao.log) ;; *) rm -rf "${M:?}/$x";; esac; done
  [ -f "$PV/libhao.dylib" ] && [ -x "$PV/hao-r" ] || rm -rf "${M:?}"
  echo; echo "REZULTAT GENRES-R1: PASS=$PASS FAIL=$FAIL INFO=$INFO"
  [ -d "$M" ] && echo "rămâne pe MacBook: ~/Developer/GG-GENRES: $(ls -A "$M" | tr '\n' ' ')(candidatul privat, pentru calificarea AOT/R5; nimic instalat)" || echo "pe MacBook nu rămâne nimic de la probă"
  echo GG_GENRES_REMOTE_END; exit 0; }
stop(){ ko "STOP: $1"; fin; }
SDK=$(ls -d /Library/Developer/CommandLineTools/SDKs/MacOSX27*.sdk 2>/dev/null | tail -1); [ -n "$SDK" ] || SDK=$(xcrun --sdk macosx --show-sdk-path 2>/dev/null)
X="$HOME/Developer/GoldenGate-XCRUN-R1"; if [ -x "$X/toolchain/clang" ]; then CC="$X/toolchain/clang"; export PATH="$X/bin:$PATH"; else CC="xcrun --sdk macosx clang"; fi
SW=$(command -v swiftc); [ -n "$SW" ] || SW=/usr/bin/swiftc   # ca test_bridge (Makefile): swiftc din PATH, cu $X/bin înainte

echo "=== pas 0: stare (≤1 min)"
L0=$(shasum -a 256 /usr/lib/hao/libhao.dylib | cut -d' ' -f1); I0=$(shasum -a 256 /usr/lib/hao/libhao_identity.dylib | cut -d' ' -f1)
echo "snapshot: $(diskutil info / 2>/dev/null | awk -F': *' '/Snapshot UUID/{print $2; exit}'); libhao instalat ${L0:0:16}; identitate ${I0:0:16}; load: $(uptime | sed 's/.*load averages*: *//')"
[ "${L0:0:16}" = d8a7b8c54ca0d356 ] && ok "HAO instalat = libhao R3 full d8a7b8c5 (CONTROL; identitatea instalată ${I0:0:8})" || inf "libhao instalat ${L0:0:16} (aștept d8a7b8c5)"
B0=$(shasum -a 256 "$R3/priv/full/libhao.dylib" 2>/dev/null | cut -d' ' -f1)
[ -x "$R3/priv/full/hao-r" ] && [ -n "$B0" ] || stop "lipsește baza ~/Developer/GG-R3/priv/full (hao-r + libhao)"
[ "$B0" = "$L0" ] && ok "baza privată GG-R3/priv/full = libhao-ul instalat (${B0:0:16}): A/B curat, diferă doar patch-ul 06" || inf "baza privată ${B0:0:16} ≠ instalat ${L0:0:16}"
[ -d "$R3/arbore/hao-runtime-e0422273/build" ] || stop "lipsește arborele R3 cu obiectele compilate"
echo "arbore R3: $(du -sh "$R3/arbore" | cut -f1); spațiu liber: $(df -h "$HOME" | awk 'NR==2{print $4}'); compilator: $CC; swiftc: $($SW --version 2>&1 | head -1); SDK: $SDK"
[ -n "$SDK" ] && [ -x "$SW" ] || stop "lipsește SDK-ul sau swiftc"
[ "$(shasum -a 256 "$M/in/06-GENRES-BARE-r1.patch" | cut -d' ' -f1)" = "$PSHA" ] && ok "patch 06-GENRES-BARE-r1 ajuns pe MacBook cu sha256 ${PSHA:0:16}" || stop "patch-ul de pe MacBook are alt sha256"

echo; echo "=== pas 1: copia privată a arborelui R3 full (≤10 min)"
mkdir -p "$M/arbore" "$PV" || stop "nu pot crea $M"
lung 600 "copiere arbore (cp -Rp, păstrează datele fișierelor)" cp -Rp "$R3/arbore/hao-runtime-e0422273" "$M/arbore/" || stop "copierea arborelui a eșuat"
cd "$A" || stop "nu pot intra în $A"
# R1a (08.12 04:21): arborele R3 are exact sursele R3 full; în plus doar 6 artefacte necompilate (idexp.txt scris de pasul 4 al
# GG-R3-Build și tools/__pycache__ al Python-ului de instalare). Se scot DOAR din copie; ~/Developer/GG-R3 rămâne neatins.
x=$(ls idexp.txt tools/__pycache__/*.pyc 2>/dev/null | wc -l | tr -d ' '); rm -f ./idexp.txt; rm -rf ./tools/__pycache__; echo "  artefacte scoase din copie: $x (idexp.txt, tools/__pycache__)"
d=$(dig); [ "$d" = c8fca352a21aae9354fcf1e467a64e8424784d891e626fc353e5ce88752c4a6f ] && ok "arbore = R3 full (digest SERIES c8fca352)" || stop "digestul arborelui ($d) ≠ R3 full c8fca352"
[ "$(shasum -a 256 src/swiftcc.c | cut -d' ' -f1)" = ca8c0e5583357280c0ce91c3cc6d0f4eb692130175a18f73ef4ae41643e8b00e ] && ok "src/swiftcc.c = baza (ca8c0e55)" || stop "src/swiftcc.c diferă de bază"
n=$(make -n CC="$CC" B=build build/libhao.dylib 2>/dev/null | grep -c ' -c '); [ "$n" = 0 ] && ok "obiectele bazei sunt la zi (make nu cere nicio recompilare)" || inf "make cere $n recompilări înainte de patch (durata crește)"
echo "--- test_bridge pe bază (referința testelor gazdă)"
if lung 1200 "compilare test_bridge (bază)" make CC="$CC" B=build build/test_bridge > "$M/make-tb-baza.log" 2>&1; then
  t 120 build/test_bridge < /dev/null > "$M/tb-baza.txt" 2>&1; echo "  test_bridge bază: $(sig $?), $(grep -c ' PASS' "$M/tb-baza.txt") PASS, $(grep -c ' FAIL' "$M/tb-baza.txt") FAIL"
  grep ' FAIL' "$M/tb-baza.txt" | cut -c1-160 | sed 's/^/    bază: /'
else inf "test_bridge (bază) nu s-a compilat: $(grep -m2 -E 'error|Error' "$M/make-tb-baza.log" | cut -c1-160 | tr '\n' ' ')"; fi

echo; echo "=== pas 2: patch 06 + libhao candidat (incremental, ≤60 min)"
patch -p1 --dry-run < "$M/in/06-GENRES-BARE-r1.patch" > "$M/patch.log" 2>&1 || { tail -5 "$M/patch.log"; stop "06 nu se aplică (dry-run)"; }
patch -p1 -s --no-backup-if-mismatch < "$M/in/06-GENRES-BARE-r1.patch" || stop "06 a eșuat"
d=$(dig); [ "$d" = e7f3a65daacbde940a77f00c272e3d38cbdbc02563b6ba81402b07c2b386d19e ] && ok "arbore candidat = R3 full + 06 (digest e7f3a65d)" || stop "digestul arborelui candidat ($d) ≠ 485293ee"
[ "$(shasum -a 256 src/swiftcc.c | cut -d' ' -f1)" = d1f81d16943a289b642091ce63ff03a18ab1b8a1b4fc8d0ca692890b131a96c7 ] && ok "src/swiftcc.c candidat = d1f81d16" || stop "swiftcc.c candidat diferă"
rm -f build/libhao.dylib build/hao build/test_bridge
lung 3600 "compilare libhao candidat" make CC="$CC" B=build HAO_LIBDIR="$PV" build/libhao.dylib > "$M/make-libhao.log" 2>&1 || { grep -E 'error' "$M/make-libhao.log" | head -8 | cut -c1-220; stop "libhao candidat nu s-a construit"; }
nc=$(grep -c ' -c ' "$M/make-libhao.log"); echo "  fișiere recompilate: $nc ($(grep ' -c ' "$M/make-libhao.log" | grep -o 'src/[A-Za-z0-9_/]*\.[cS]' | tr '\n' ' '))"
grep -i 'warning' "$M/make-libhao.log" | grep -i swiftcc | head -3 | cut -c1-200 | sed 's/^/  avertisment: /'
cp build/libhao.dylib "$PV/libhao.dylib" && cp "$R3/priv/full/libhao_identity.dylib" "$PV/" || stop "copierea în priv a eșuat"
echo "  identitatea candidatului = a bazei GG-R3/priv/full ($(shasum -a 256 "$PV/libhao_identity.dylib" | cut -c1-8)), ca A/B să difere doar prin libhao; instalată acum: ${I0:0:8}"
lung 1200 "compilare hao-r candidat" make CC="$CC" B=build HAO_LIBDIR="$PV" FRONT_LD="-Wl,-rpath,$PV -Wl,-sectcreate,__RESTRICT,__restrict,/dev/null" build/hao > "$M/make-hao.log" 2>&1 || stop "hao-r candidat nu s-a construit"
cp build/hao "$PV/hao-r" || stop "copierea hao-r a eșuat"
N="$PV/libhao.dylib"; H="$PV/hao-r"; U=$(otool -l "$N" | awk '/LC_UUID/{getline;getline;print $2; exit}')
echo "candidat: libhao $(stat -f %z "$N") B, sha256 $(shasum -a 256 "$N" | cut -c1-16), UUID $U"
d0=$(otool -L /usr/lib/hao/libhao.dylib | tail -n +2 | awk '{print $1}' | sort | tr '\n' ' '); d1=$(otool -L "$N" | tail -n +2 | awk '{print $1}' | sort | tr '\n' ' ')
[ "$d0" = "$d1" ] && ok "candidat: dependențe identice cu libhao instalat" || ko "candidat: dependențe diferite [$d1]"
nm -gU /usr/lib/hao/libhao.dylib | awk '{print $3}' | sort > "$M/exp0.txt"; nm -gU "$N" | awk '{print $3}' | sort > "$M/exp1.txt"
ex=$(diff "$M/exp0.txt" "$M/exp1.txt" | grep '^[<>]' | tr '\n' ' ')
[ "$ex" = "> _hao_swift_genres_bare_demangled " ] && ok "candidat: exporturi = instalat + exact _hao_swift_genres_bare_demangled" || ko "candidat: exporturi diferite: ${ex:-(niciunul nou)}"
rp=$(otool -l "$H" | grep -A2 LC_RPATH | awk '/ path /{print $2}' | tr '\n' ' '); [ "$rp" = "$PV " ] && ok "hao-r candidat: rpath doar spre $PV" || ko "hao-r candidat: rpath [$rp]"
[ "$(otool -l "$H" | grep -c __RESTRICT)" -ge 1 ] || ko "hao-r candidat fără __RESTRICT"
echo "--- test_bridge pe candidat"
if lung 1200 "compilare test_bridge (candidat)" make CC="$CC" B=build build/test_bridge > "$M/make-tb.log" 2>&1; then
  t 120 build/test_bridge < /dev/null > "$M/tb.txt" 2>&1; echo "  test_bridge candidat: $(sig $?), $(grep -c ' PASS' "$M/tb.txt") PASS, $(grep -c ' FAIL' "$M/tb.txt") FAIL"
  grep -E '^(genres|genresbare|genthunk|genfree|gencall|gcprotos) ' "$M/tb.txt" | cut -c1-170 | sed 's/^/    /'
  grep -q '^genresbare PASS' "$M/tb.txt" && ok "test_bridge: genresbare PASS (numele SharingCore.SFProgressTask.finalValue.getter : B și 2 pozitive GGGen; 8 negative refuzate)" || ko "test_bridge: genresbare nu trece"
  grep -q '^genres  *PASS' "$M/tb.txt" && ok "test_bridge: genres (regula G? existentă) PASS, neschimbată" || ko "test_bridge: genres nu trece"
  if [ -f "$M/tb-baza.txt" ]; then
    nou=$(grep ' FAIL' "$M/tb.txt" | awk '{print $1}' | sort > "$M/f1"; grep ' FAIL' "$M/tb-baza.txt" | awk '{print $1}' | sort > "$M/f0"; comm -13 "$M/f0" "$M/f1" | tr '\n' ' ')
    [ -z "${nou// /}" ] && ok "test_bridge: nicio regresie față de bază (FAIL-urile bazei, dacă sunt, rămân aceleași)" || ko "test_bridge: FAIL noi față de bază: $nou"
  fi
else ko "test_bridge (candidat) nu s-a compilat: $(grep -m2 -E 'error' "$M/make-tb.log" | cut -c1-160 | tr '\n' ' ')"; fi

echo; echo "=== pas 3: fixture GGGen (bibliotecă NATIVĂ x86_64) + client x86_64/arm64"
rm -rf "$W"; mkdir -p "$W/lib" "$W/x86" "$W/arm" "$W/mc" && cd "$W" || stop "nu pot crea $W"; touch .start
cp "$M/in/fx/gg.swift" "$M/in/fx/c.swift" . || stop "lipsesc sursele fixture-ului"
echo "surse: gg.swift $(shasum -a 256 gg.swift | cut -c1-8), c.swift $(shasum -a 256 c.swift | cut -c1-8)"
if [ -f "$M/in/fx/libGGGen.dylib" ] && [ -f "$M/in/fx/c-x86_64" ] && [ -f "$M/in/fx/c-arm64" ]; then
  cp "$M/in/fx/libGGGen.dylib" lib/ && cp "$M/in/fx/c-x86_64" "$M/in/fx/c-arm64" . || stop "copierea binarelor fixture a eșuat"
  ok "fixture compilat pe iMac din aceleași surse (fără swiftc sub HAO pe MacBook): $(cat "$M/in/fx/compilator.txt" 2>/dev/null | head -1)"
else
echo "  fixture-ul nu a venit gata compilat de pe iMac: îl compilez aici (swiftc rulează prin HAO, lent; limită 40 min pe pereche)"
# swiftc rulează prin HAO pe MacBook (lent): -Onone (reprezentarea valorilor nu depinde de optimizare) și câte două compilări în paralel
par(){ # $1 descriere, $2 limită (s), apoi două comenzi separate de @@ (rulate în paralel)
  local desc=$1 lim=$2 i=0 x; shift 2; for x in "$@"; do [ "$x" = @@ ] && break; i=$((i+1)); done
  lung $lim "$desc" bash -c 'n=$1; shift; a=("${@:1:$n}"); b=("${@:$((n+2))}"); "${a[@]}" > sw-a.log 2>&1 & p=$!; "${b[@]}" > sw-b.log 2>&1 & q=$!; wait $p; r=$?; wait $q; s=$?; echo "rc $r / $s" > sw.rc; [ $r = 0 ] && [ $s = 0 ]' _ "$i" "$@"; }
SWF=(-sdk "$SDK" -swift-version 5 -module-cache-path "$W/mc" -Onone)
par "GGGen x86_64 (biblioteca reală) + arm64 (doar pentru legare)" 2400 \
  $SW -target x86_64-apple-macos27.0 "${SWF[@]}" -parse-as-library -enable-library-evolution -emit-library -emit-module -emit-module-path x86/GGGen.swiftmodule -module-name GGGen -Xlinker -install_name -Xlinker @rpath/libGGGen.dylib gg.swift -o lib/libGGGen.dylib @@ \
  $SW -target arm64-apple-macos27.0 "${SWF[@]}" -parse-as-library -enable-library-evolution -emit-library -emit-module -emit-module-path arm/GGGen.swiftmodule -module-name GGGen -Xlinker -install_name -Xlinker @rpath/libGGGen.dylib gg.swift -o arm/libGGGen.dylib \
  || { echo "  $(cat sw.rc 2>/dev/null)"; tail -4 sw-a.log sw-b.log 2>/dev/null | cut -c1-200; stop "biblioteca GGGen nu s-a compilat"; }
par "client x86_64 (ORACOL) + client arm64" 2400 \
  $SW -target x86_64-apple-macos27.0 "${SWF[@]}" -parse-as-library -I x86 -L lib -lGGGen -Xlinker -rpath -Xlinker /Users/USER/Developer/GG-GENRES/t/lib c.swift -o c-x86_64 @@ \
  $SW -target arm64-apple-macos27.0 "${SWF[@]}" -parse-as-library -I arm -L arm -lGGGen -Xlinker -rpath -Xlinker /Users/USER/Developer/GG-GENRES/t/lib c.swift -o c-arm64 \
  || { echo "  $(cat sw.rc 2>/dev/null)"; tail -4 sw-a.log sw-b.log 2>/dev/null | cut -c1-200; stop "clienții nu s-au compilat"; }
fi
codesign -s - -f lib/libGGGen.dylib c-x86_64 c-arm64 2>/dev/null
echo "biblioteca la rulare: $(lipo -archs lib/libGGGen.dylib) (singura din rpath); clienți: $(lipo -archs c-x86_64) + $(lipo -archs c-arm64)"
[ "$W" = /Users/USER/Developer/GG-GENRES/t ] || stop "directorul probei nu e /Users/USER/Developer/GG-GENRES/t (rpath-ul clienților)"
[ "$(lipo -archs lib/libGGGen.dylib)" = x86_64 ] && [ "$(lipo -archs c-arm64)" = arm64 ] && [ "$(lipo -archs c-x86_64)" = x86_64 ] || stop "arhitecturi greșite în fixture"
nm -gU lib/libGGGen.dylib | grep -c 'BoxV10finalValueq_vgTu$' | grep -q 1 && ok "GGGen exportă \$s5GGGen3BoxV10finalValueq_vgTu (aceeași formă ca SharingCore.SFProgressTask.finalValue)" || inf "simbolul async al getter-ului nu are forma așteptată"
nm -u c-arm64 | grep -q 'GGGen3BoxV10finalValueq_vgTu$' && ok "clientul arm64 importă getter-ul async prin înregistrarea Tu (ca sharingd)" || inf "clientul arm64 nu importă ...finalValueq_vgTu"
printf '#include <stdio.h>\nint main(void){puts("GG-C-OK");return 0;}\n' > cc.c; t 120 clang -arch arm64 -isysroot "$SDK" cc.c -o c-arm < /dev/null 2>/dev/null; codesign -s - -f c-arm 2>/dev/null
F="$W/c-arm64"; BH="$R3/priv/full/hao-r"

echo; echo "=== pas 4: rulări (fiecare ≤60 s): ORACOL nativ / CONTROL HAO instalat / BAZA R3 privată / CANDIDAT"
DEC="nn0 nn1 nn2 tn0 tn1 tn2 io0 io1 io2 i2 n0 n1 err own"; EXT="cald paralel"; INF="oaspete cls0 cls2"
run(){ # $1 cine, $2 cheie, rest = argumente
  local w=$1 k=$2; shift 2; local cmd=()
  case $w in oracol) cmd=(./c-x86_64);; control) cmd=(env HAO_NO_AOT=1 ./c-arm64);; baza) cmd=(env HAO_NO_AOT=1 "$BH" -- "$F");;
    cand) cmd=(env HAO_NO_AOT=1 "$H" -- "$F");; interp) cmd=(env HAO_NO_AOT=1 "$H" --interp -- "$F");; aot) cmd=(env HAO_CACHE="$W/aot" "$H" -- "$F");; esac
  t ${LIM:-60} "${cmd[@]}" "$@" < /dev/null > o-$w-$k.raw 2>&1; local r=$?; echo $r > o-$w-$k.rc
  grep '^REZ' o-$w-$k.raw > o-$w-$k.txt; }
st(){ # starea lui $1 pentru cheia $2 față de oracol
  local w=$1 k=$2 r; r=$(cat o-$w-$k.rc)
  if [ "$r" = 0 ] && cmp -s o-oracol-$k.txt o-$w-$k.txt; then echo "="; else
    echo "≠ $(sig $r), ultima: $(tail -1 o-$w-$k.txt | cut -c5-60)"; fi; }
KEYS=""
for c in $DEC $INF; do KEYS="$KEYS $c d-$c"; done; KEYS="$KEYS $EXT"
for k in $KEYS; do
  case $k in d-*) a=(d "${k#d-}");; *) a=("$k");; esac
  for w in oracol control baza cand; do run $w $k "${a[@]}"; done
  grep -q "REZ gata viu=0 SFARSIT" o-oracol-$k.txt || inf "$k: oracolul nu s-a încheiat curat ($(sig $(cat o-oracol-$k.rc)))"
  echo "  $k: control [$(st control $k)] | bază [$(st baza $k)] | candidat [$(st cand $k)]"
done
echo "--- valorile ORACOLULUI nativ (fără suspendare; cu suspendare identic dacă nu se spune altfel)"
for c in $DEC $EXT $INF; do grep -v ' viu=0$' o-oracol-$c.txt | grep -v 'REZ gata' | sed 's/^REZ /    /'; cmp -s o-oracol-$c.txt o-oracol-d-$c.txt 2>/dev/null || [ ! -f o-oracol-d-$c.txt ] || echo "    ($c cu suspendare diferă la oracol)"; done

echo; echo "=== pas 5: verdict pe cazuri"
rep=0; for k in nn0 d-nn0 tn0 d-tn0 own; do [ "$(st control $k)" = "=" ] || rep=1; done
[ $rep = 1 ] && inf "DEFECTUL REPRODUS de HAO instalat (control) pe nil-ul nativ: $(for k in nn0 tn0; do echo -n "$k [$(st control $k)] "; done)" || inf "HAO instalat NU reproduce defectul în fixture (verdictul se sprijină doar pe egalitatea cu nativul)"
cf=0; nd=0; for k in $KEYS; do case " $INF " in *" ${k#d-} "*) continue;; esac; nd=$((nd+1)); [ "$(st cand $k)" = "=" ] || { cf=1; ko "candidat ≠ nativ la $k: $(st cand $k)"; sed 's/^/      /' o-cand-$k.raw | grep -v '^      REZ' | tail -2 | cut -c1-200; }; done
[ $cf = 0 ] && ok "CANDIDAT (JIT) = ORACOL nativ, linie cu linie, în toate cele $nd rulări decisive (fără și cu suspendare reală, eroare, ownership, 3000x cald, 64 sarcini paralele)"
for k in nn0 d-nn0; do grep -q 'getter=nil' o-oracol-$k.txt && grep -q 'getter=nil' o-cand-$k.txt && ok "$k: Optional GOL nativ (Node?? = nil, 0x2 pe x86_64) ajunge la arm64 tot nil (getter async$( [ ${k%%-*} = d ] && echo ', după suspendare reală'))"; done
grep -q 'getter=some(nil)' o-cand-nn1.txt && grep -q 'getter=some(some(Node 7))' o-cand-nn2.txt && ok "Optional PLIN rămâne plin: some(nil) și some(some(Node 7)) neschimbate"
grep -q 'getter=some(2)' o-oracol-io1.txt && grep -q 'getter=some(2)' o-cand-io1.txt && ok "NU orice 0x2 devine nil: Int? = some(2) rămâne some(2)"
grep -q 'getter=2' o-cand-i2.txt && ok "NU orice 0x2 devine nil: Int = 2 rămâne 2"
grep -q 'getter=(2, nil)' o-cand-tn1.txt && grep -q 'getter=nil' o-cand-tn0.txt && ok "tuplu (Int, Node?)?: (2, nil) rămâne (2, nil), iar nil-ul nativ devine nil"
grep -q 'viu-final=0' o-oracol-own.txt && cmp -s o-oracol-own.txt o-cand-own.txt && ok "ownership: număr de obiecte vii identic cu nativul (1 cât e ținut, 0 la final; fără eliberare dublă sau scurgere)"
grep -q 'eroare=e' o-cand-err.txt && grep -q 'eroare0=e' o-cand-err.txt && grep -q 'dupa0=nil' o-cand-err.txt && ok "drumul cu eroare (async throws): eroarea trece, rezultatul neinițializat nu e atins, apelul următor corect"
grep -q 'sincron=nil' o-cand-nn0.txt && ok "apelul SINCRON (syncValue, getter sincron) = nativ (gencall existent, neschimbat)"
for k in $INF d-oaspete d-cls0 d-cls2; do inf "în afara r1 ($k): control [$(st control $k)] | bază [$(st baza $k)] | candidat [$(st cand $k)]"; done

echo; echo "=== pas 6: interpretor, AOT privat, a doua rulare, bibliotecă încărcată (≤15 min)"
ALL="$DEC $EXT"
LIM=600; run oracol all $ALL; run oracol dall d $DEC
run interp all $ALL; [ "$(st interp all)" = "=" ] && ok "candidat --interp = nativ (toate cazurile într-un proces)" || ko "candidat --interp: $(st interp all)"
run interp dall d $DEC; [ "$(st interp dall)" = "=" ] && ok "candidat --interp cu suspendare = nativ" || ko "candidat --interp cu suspendare: $(st interp dall)"
mkdir -m 700 aot; lung 900 "AOT privat pentru client (cache în $W/aot)" "$H" --aot --cache "$W/aot" "$F" > aot.log 2>&1; na=$(find aot -type f | wc -l | tr -d ' ')
if [ "$na" -gt 0 ]; then
  run aot all $ALL; [ "$(st aot all)" = "=" ] && ok "candidat cu AOT privat ($na fișiere cache) = nativ" || ko "candidat AOT: $(st aot all)"
  run aot dall d $DEC; [ "$(st aot dall)" = "=" ] && ok "candidat cu AOT privat, cu suspendare = nativ" || ko "candidat AOT cu suspendare: $(st aot dall)"
else inf "AOT privat nu a produs cache ($(tail -1 aot.log | cut -c1-150)); AOT rămâne de calificat separat"; fi
LIM=60; run cand all2 $ALL; cp o-oracol-all.txt o-oracol-all2.txt; cp o-oracol-all.rc o-oracol-all2.rc; [ "$(st cand all2)" = "=" ] && ok "candidat: a doua rulare (toate cazurile într-un proces) identică" || ko "candidat: a doua rulare: $(st cand all2)"
env HAO_NO_AOT=1 "$H" -- "$F" pauza < /dev/null > /dev/null 2>&1 & pp=$!; sleep 2
lib=$(lsof -p $pp 2>/dev/null | awk '/libhao\.dylib/{print $NF}' | head -1); kill $pp 2>/dev/null; wait $pp 2>/dev/null
[ "$lib" = "$PV/libhao.dylib" ] && ok "procesul candidat folosește libhao-ul candidat ($lib)" || inf "libhao încărcat de candidat: ${lib:-necitit}"
o=$(t 20 "$H" -- "$W/c-arm" < /dev/null 2>&1 | tail -1); [ "$o" = GG-C-OK ] && ok "candidat: C arm64 OK" || ko "candidat: C arm64: $o"
echo "--- legarea (HAO_BRIDGE_CHECK=1, nn0, informativ)"
for w in baza cand; do hh=$BH; [ $w = cand ] && hh=$H
  t 60 env HAO_NO_AOT=1 HAO_BRIDGE_CHECK=1 "$hh" -- "$F" nn0 < /dev/null 2> diag-$w.txt > /dev/null
  echo "  $w: $(grep -c 'native generic result.*GGGen' diag-$w.txt) linii despre GGGen"; grep 'native generic result.*GGGen\|generic result nil to guest' diag-$w.txt | sort | uniq -c | head -6 | cut -c1-230 | sed 's/^/    /'; done

echo; echo "=== pas 7: livrabile"
cd "$M" || stop "nu pot intra în $M"
{ echo "GG_GENRES_R1_LIBHAO_SHA256=$(shasum -a 256 "$PV/libhao.dylib" | cut -d' ' -f1)"; echo "GG_GENRES_R1_LIBHAO_SIZE=$(stat -f %z "$PV/libhao.dylib")"; echo "GG_GENRES_R1_LIBHAO_UUID=$U"
  echo "GG_GENRES_R1_HAO_R=Users/USER/Developer/GG-GENRES/priv/hao-r"; echo "GG_GENRES_R1_TREE=R3 full c8fca352 + 06-GENRES-BARE-r1 ($PSHA) = e7f3a65d"
  echo "GG_GENRES_R1_IDENTITY_SHA256=$(shasum -a 256 "$PV/libhao_identity.dylib" | cut -d' ' -f1)"; } > sha.txt
sed 's/^/  /' sha.txt
[ $FAIL = 0 ] && echo "VERDICT: PASS — candidatul privat GG-CORE-GENRES-BARE r1 = nativ în JIT, interpretor și AOT privat; NU e instalat; intră în R5 doar după calificarea și reconcilierea separată runtime + AOT de sistem" || echo "VERDICT: FAIL ($FAIL)"
fin
EOF
scp -q -o ControlPath="$CP" "${GG_MB_SSHID[@]}" "$TARGET:Developer/GG-GENRES/sha.txt" "$D/GENRES-BARE-r1/sha-GENRES-R1.txt" 2>/dev/null && echo "hash-uri candidat: $D/GENRES-BARE-r1/sha-GENRES-R1.txt"
mkdir -p "$D/GENRES-BARE-r1/build"; LB="$D/GENRES-BARE-r1/build/libhao-GENRES-BARE-r1.dylib"
scp -q -o ControlPath="$CP" "${GG_MB_SSHID[@]}" "$TARGET:Developer/GG-GENRES/priv/libhao.dylib" "$LB" 2>/dev/null \
  && echo "libhao candidat adus pe iMac (pentru instalarea comună R6C, NUMAI dacă verdictul e PASS): $LB sha256 $(shasum -a 256 "$LB" | cut -d' ' -f1) UUID $(dwarfdump --uuid "$LB" 2>/dev/null | awk '{print $2; exit}')"
for f in tb.txt tb-baza.txt make-libhao.log; do scp -q -o ControlPath="$CP" "${GG_MB_SSHID[@]}" "$TARGET:Developer/GG-GENRES/$f" "$D/rapoarte/GENRES-R1-$S-$f" 2>/dev/null; done
ssh -O exit -o ControlPath="$CP" "${GG_MB_SSHID[@]}" "$TARGET" >/dev/null 2>&1
echo "GG_GENRES_R1 gata $(date '+%F %T')"
} 2>&1 | tee "$OUT"
echo; echo "Raport: $OUT"; echo "Spune-mi „Gata”."

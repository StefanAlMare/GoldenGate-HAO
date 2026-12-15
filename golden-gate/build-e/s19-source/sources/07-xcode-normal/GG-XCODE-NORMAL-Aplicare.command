#!/bin/bash
# GG-XCODE-NORMAL-Aplicare r1b (15.12.2026 20:09; r1: parola SSH avea doar 60 s) — Xcode normal pe MBP91, după reparația numelui (identitatea HAO r5k, S19) și proba
#   GG-XCODE-NORMAL-Proba PASS 6/0 (Xcode-Normal-Proba-20261215-194841.txt): serviciul de build al lui Xcode construiește singur (110 s, fără avertismente),
#   Xcode-ul real pornește direct prin felia lui x86_64. Retrage ocolirile GG-TOOLCHAIN-DATA (lansator, proiecție, agentul serviciului Intel) și
#   GG-XCODE-REAL-LOCATION (Xcode-ul real mutat). NIMIC NU SE ȘTERGE: totul se mută într-o arhivă pe același volum, cu jurnal de anulare.
# Ce face pe MacBook (fără sudo, doar în contul tău; macOS, OCLP, PSP, EFI, HAO neatinse):
#   1 verifică: identitatea r5k, lansatorul și Xcode-ul real la locul lor, felia x86_64, nimic din Xcode nu rulează, același volum
#   2 arhiva ~/Library/Application Support/GoldenGate/Arhiva-ocoliri-Xcode-<ora>/: agentul de login, lansatorul (Xcode-lansator.app.arhiva),
#     proiecția Xcode-Locations (pachetele .app din ea redenumite .app.arhiva, ca macOS să nu le mai vadă ca aplicații), jurnalul vechi Xcode-Real
#   3 Xcode-ul real → /Applications/Xcode.app (redenumire; i se scoate steagul „ascuns”), cele 594 de legături spre el reîndreptate
#   4 LaunchServices: înregistrează /Applications/Xcode.app; scoate din evidență pachetele vechi (lansatorul, proiecția, copiile de rezervă LS-SLICE)
#   5 verificare: Xcode din /Applications construiește un pachet mic cu serviciul lui și pornește direct; dacă ceva cade, ANULARE AUTOMATĂ completă
# Serviciul Intel rămâne pe disc (în ~/Developer/GoldenGateToolchain), doar nu mai e impus. xcode-select rămâne pe Command Line Tools.
# ANULARE: bash …/GG-XCODE-NORMAL-Aplicare.command --anulare   (pune totul înapoi exact, din jurnal; apoi o repornire readuce agentul)
# Linia finală: GG_XCODE_NORMAL=PASS|FAIL|STOP (sau GG_XCODE_NORMAL_ANULARE=…). Raport: ~/Desktop/Golden/GG-ETAPA2/rapoarte/Xcode-Normal-<mod>-<ora>.txt
# Credit: lythka / HAO; KGP / HAO-X299.
set -u
MODE=aplica; T=""; for a in "$@"; do case "$a" in --anulare) MODE=anulare;; -*) echo "argument necunoscut: $a"; exit 2;; *) T="$a";; esac; done
G="$HOME/Desktop/Golden"; R="$G/GG-ETAPA2"; mkdir -p "$R/rapoarte"
S=$(date +%Y%m%d-%H%M%S); OUT="$R/rapoarte/Xcode-Normal-$MODE-$S.txt"; D="$R/rapoarte/Xcode-Normal-$MODE-$S"; mkdir -p "$D"
DP=$(pgrep -f 'GG-S1[0-9]-[A-Za-z]+\.command|GG-SPM-R[0-9]\.command|GG-CFID-[A-Za-z0-9-]+\.command|GG-K1[a-z]-[A-Za-z]+\.command|GG-L1[0-9]-[A-Za-z0-9]+\.command|GG-Xcode-Mutare|GG-XCODE-NORMAL-Proba' | tr '\n' ' ')
[ -z "${DP// /}" ] || { echo "STOP: altă probă rulează încă pe iMac (pid $DP); las-o să termine, apoi pornește din nou"; exit 1; }
. "$G/GG-RETEA/gg-macbook.sh" || { echo "STOP: lipsește ~/Desktop/Golden/GG-RETEA/gg-macbook.sh"; exit 1; }; GG_MB_ORA=0
CP="/tmp/gg-xnorm-%C"; VREZ=""
r(){ perl -e 'alarm shift; exec @ARGV' "$1" "${SSH[@]}" "export PATH=/usr/bin:/bin:/usr/sbin:/sbin; $2" 2>/dev/null; }
LINIE=GG_XCODE_NORMAL; [ "$MODE" = anulare ] && LINIE=GG_XCODE_NORMAL_ANULARE
fin(){ echo "${LINIE}=${VREZ:-FAIL (fără rezultat de pe MacBook; vezi $D/macbook.txt)}"
  echo "Raport: $OUT"; echo "GG_XNORM_END $(date '+%F %T')"; echo "Spune-mi „gata normalizare”."; ssh -O exit -o ControlPath="$CP" "$T" >/dev/null 2>&1
  exec >/dev/null 2>&1; i=0
  if [ -n "${OP:-}" ]; then while kill -0 "$OP" 2>/dev/null && [ $i -lt 150 ]; do sleep 0.1; i=$((i+1)); done; else sleep 3; fi; }
exec > >(while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done | tee "$OUT") 2>&1
OP=$!
echo "GG-XCODE-NORMAL-Aplicare r1b mod=$MODE start $(date '+%F %T') (≈5–10 min; Xcode închis)"
gg_mb_gaseste "$T" || { echo "${LINIE}=STOP (MacBook negăsit)"; exit 1; }; T=$GG_MB_TINTA
SSH=(ssh -o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=20 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=60m "${GG_MB_SSHID[@]}" "$T")
echo "-- parola MacBook (o singură dată)"
r 300 'echo GG_SSH_OK' < /dev/null | grep -q GG_SSH_OK || { VREZ="STOP (SSH la MacBook nu a mers)"; fin; exit 1; }

read -r -d '' JOB <<'EOF'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
MODE=$1; W="$HOME/Developer/GG-XNORM"
echo "VIATA_XNORM $(date '+%F %T') pid $$ mod $MODE"
exec > >(while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done) 2>&1
t(){ perl -e 'my $s=shift; my $p=fork; if(!$p){setpgrp(0,0); exec @ARGV or exit 127} $SIG{ALRM}=sub{kill "KILL",-$p; exit 124}; alarm $s; waitpid $p,0; my $r=$?; exit(($r & 127) ? 128+($r & 127) : $r>>8)' "$@"; }
GGD="$HOME/Library/Application Support/GoldenGate"; LAU=/Applications/Xcode.app; REAL="$GGD/Xcode-Real/Xcode-27.2.app"; LOC="$GGD/Xcode-Locations"
LBL=ro.goldengate.xcode-swbservice; LA="$HOME/Library/LaunchAgents/$LBL.plist"; TC="$HOME/Developer/GoldenGateToolchain"; U=$(id -u)
LSR=/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister
DR="$HOME/Library/Logs/DiagnosticReports"; R5K=08257ea8
PASS=0; FAIL=0; J=""
ok(){ PASS=$((PASS+1)); echo "  PASS  $*"; }; ko(){ FAIL=$((FAIL+1)); echo "  FAIL  $*"; }
bid(){ /usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$1/Contents/Info.plist" 2>/dev/null; }
lu(){ sed "s|$HOME|~|g"; }
busy(){ ps -axo pid=,command= | grep -E 'Xcode-27\.2\.app/|Xcode-Real/|Xcode-Locations/|GoldenGateStart|SWBBuildService|/xcodebuild|/Applications/Xcode\.app/|Arhiva-ocoliri-Xcode' | grep -v -E 'grep|bash ' | cut -c1-170 | lu; }
fin(){ cd "$HOME"; rm -rf "$W"; echo "REZULTAT: PASS=$PASS FAIL=$FAIL"; echo "GG_XNORM_REZ=$1"; echo GG_XNORM_REMOTE_END; exit 0; }
mvj(){ mkdir -p "$(dirname "$2")" && mv "$1" "$2" && printf 'M\t%s\t%s\n' "$1" "$2" >> "$J"; }
# anulează jurnalul $1 de la coadă spre cap
anuleaza(){ local j=$1 n=0 bad=0 k a b
  while IFS=$'\t' read -r k a b; do
    case $k in
      M) if [ -e "$b" ] && [ ! -e "$a" ]; then case "$b" in *.app) "$LSR" -u "$b" >/dev/null 2>&1;; esac
           mkdir -p "$(dirname "$a")"; if mv "$b" "$a"; then n=$((n+1)); else echo "    nu pot muta înapoi: $b → $a" | lu; bad=$((bad+1)); fi
         else echo "    stare neașteptată, sar: $b → $a" | lu; bad=$((bad+1)); fi;;
      L) if ln -sfh "$b" "$a"; then n=$((n+1)); else bad=$((bad+1)); fi;;
      H) [ "$b" = hidden ] && chflags hidden "$a"; n=$((n+1));;
      U) "$LSR" -f "$a" >/dev/null 2>&1; n=$((n+1));;
      B) if launchctl bootstrap "gui/$U" "$b" >/dev/null 2>&1; then echo "    agentul pornit din nou în sesiunea grafică"; else echo "    agentul pornește la următorul login (repornire)"; fi; n=$((n+1));;
    esac
  done < <(perl -e 'print reverse <>' "$j")
  [ -d "$LAU" ] && "$LSR" -f "$LAU" >/dev/null 2>&1; [ -d "$REAL" ] && "$LSR" -f "$REAL" >/dev/null 2>&1
  echo "    $n operații puse înapoi, $bad probleme"; return $bad; }
stare_veche(){ local e=0
  [ "$(bid "$LAU")" = ro.goldengate.xcode-single ] && ok "lansatorul e înapoi în /Applications/Xcode.app" || { ko "lansatorul nu e în /Applications/Xcode.app ($(bid "$LAU"))"; e=1; }
  [ "$(bid "$REAL")" = com.apple.dt.Xcode ] && ok "Xcode-ul real e înapoi în Xcode-Real" || { ko "Xcode-ul real nu e în Xcode-Real"; e=1; }
  b=$(find "$LOC" -type l ! -exec test -e {} \; -print 2>/dev/null | grep -c .); [ "$b" = 0 ] && ok "legăturile proiecției se rezolvă" || { ko "$b legături rupte în proiecție"; e=1; }
  [ -f "$LA" ] && ok "agentul serviciului Intel e înapoi" || { ko "agentul lipsește"; e=1; }
  return $e; }

if [ "$MODE" = anulare ]; then
  echo "=== ANULARE"
  A=$(ls -td "$GGD"/Arhiva-ocoliri-Xcode-*/ 2>/dev/null | head -1); A=${A%/}; J="$A/jurnal.tsv"
  [ -n "$A" ] && [ -f "$J" ] || fin "STOP (niciun jurnal de normalizare neanulat în $GGD)"
  bz=$(busy); [ -z "$bz" ] || { echo "$bz" | sed 's/^/    rulează: /'; fin "STOP (închide Xcode cu ⌘Q și rulează din nou)"; }
  echo "  jurnal: $(echo "$J" | lu) ($(grep -c . "$J") operații)"
  anuleaza "$J"; mv "$J" "$J.anulat"
  stare_veche && fin "PASS (totul e ca înainte de normalizare; agentul serviciului Intel lucrează din nou după o repornire)" || fin "FAIL (vezi liniile de mai sus)"
fi

echo "=== 1: verificare"
[ "$(sysctl -n hw.model)" = MacBookPro9,1 ] || fin "STOP (altă mașină)"
[ "$(shasum -a 256 /usr/lib/hao/libhao_identity.dylib | cut -c1-8)" = "$R5K" ] && ok "identitatea HAO = r5k $R5K" || fin "STOP (identitatea HAO nu e r5k: normalizarea depinde de ea)"
bz=$(busy); [ -z "$bz" ] || { echo "$bz" | sed 's/^/    rulează: /'; fin "STOP (închide Xcode cu ⌘Q și rulează din nou)"; }
[ "$(bid "$LAU")" = ro.goldengate.xcode-single ] && ok "/Applications/Xcode.app = lansatorul GoldenGate" || fin "STOP (/Applications/Xcode.app nu e lansatorul: $(bid "$LAU"); deja normalizat?)"
[ "$(bid "$REAL")" = com.apple.dt.Xcode ] && ok "Xcode-ul real în Xcode-Real: com.apple.dt.Xcode $(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$REAL/Contents/Info.plist" 2>/dev/null)" || fin "STOP (Xcode-ul real lipsește din Xcode-Real)"
case "$(file -b "$REAL/Contents/MacOS/Xcode")" in *x86_64*) ok "executabilul real are felia x86_64 (pornește direct)";; *) fin "STOP (executabilul real nu are felia x86_64)";; esac
[ "$(stat -f %d "$GGD")" = "$(stat -f %d /Applications)" ] && ok "același volum: mutările sunt redenumiri" || fin "STOP (volume diferite: mutările ar copia gigaocteți)"
A="$GGD/Arhiva-ocoliri-Xcode-$(date +%Y%m%d-%H%M%S)"; [ ! -e "$A" ] || fin "STOP ($A există deja)"
mkdir -p "$A" && J="$A/jurnal.tsv" && : > "$J" || fin "FAIL (nu pot crea arhiva)"
echo "  arhiva: $(echo "$A" | lu)"
esec(){ ko "$1"; echo "=== ANULARE AUTOMATĂ"; anuleaza "$J"; mv "$J" "$J.anulat"; stare_veche; fin "FAIL ($1; totul pus înapoi automat)"; }

echo "=== 2: arhiva ocolirilor"
n=0; while IFS= read -r p; do [ -n "$p" ] || continue; "$LSR" -u "$p" >/dev/null 2>&1 && printf 'U\t%s\t-\n' "$p" >> "$J" && n=$((n+1)); done < <(perl -e 'alarm 120; exec @ARGV' "$LSR" -dump 2>/dev/null | sed -n 's/^path: *//p' | sed 's/ (0x[0-9a-f]*)$//' | grep -E "^$HOME/Developer/GG-LSSLICE/.*/Xcode[^/]*\.app$" | sort -u)
ok "$n copii de rezervă LS-SLICE scoase din evidența LaunchServices (fișierele rămân neatinse)"
if [ -f "$LA" ]; then
  launchctl bootout "gui/$U/$LBL" >/dev/null 2>&1; printf 'B\t%s\t%s\n' "$LBL" "$LA" >> "$J"
  mvj "$LA" "$A/agent/$LBL.plist" && ok "agentul de login al serviciului Intel → arhivă" || esec "nu pot muta agentul"
else ok "agentul de login nu există (nimic de mutat)"; fi
"$LSR" -u "$LAU" >/dev/null 2>&1
mvj "$LAU" "$A/Xcode-lansator.app.arhiva" && ok "lansatorul /Applications/Xcode.app → arhivă (Xcode-lansator.app.arhiva)" || esec "nu pot muta lansatorul"
if [ -d "$LOC" ]; then
  REGS=$(perl -e 'alarm 120; exec @ARGV' "$LSR" -dump 2>/dev/null | sed -n 's/^path: *//p' | sed 's/ (0x[0-9a-f]*)$//')
  while IFS= read -r p; do printf '%s\n' "$REGS" | grep -q -x -F "$p" || continue; "$LSR" -u "$p" >/dev/null 2>&1; printf 'U\t%s\t-\n' "$p" >> "$J"; done < <(find "$LOC" -maxdepth 3 -type d -name '*.app' 2>/dev/null)
  mvj "$LOC" "$A/Xcode-Locations" || esec "nu pot muta proiecția"
  n=0; while IFS= read -r p; do mvj "$p" "$p.arhiva" && n=$((n+1)) || esec "nu pot redenumi $p"; done < <(find "$A/Xcode-Locations" -maxdepth 3 -type d -name '*.app' 2>/dev/null | sort -r)
  ok "proiecția Xcode-Locations → arhivă ($n pachete redenumite .app.arhiva)"
else ok "proiecția nu există (nimic de mutat)"; fi

echo "=== 3: Xcode-ul real în /Applications"
"$LSR" -u "$REAL" >/dev/null 2>&1
mvj "$REAL" "$LAU" && ok "Xcode-ul real → /Applications/Xcode.app" || esec "nu pot muta Xcode-ul real"
fl=$(stat -f %Sf "$LAU" 2>/dev/null); case ",$fl," in *,hidden,*) h=hidden;; *) h=-;; esac
printf 'H\t%s\t%s\n' "$LAU" "$h" >> "$J"; [ "$h" = hidden ] && chflags nohidden "$LAU"
ok "steagul „ascuns”: $([ "$h" = hidden ] && echo 'era pus, scos' || echo 'nu era pus')"
if [ -z "$(find "$GGD/Xcode-Real" -maxdepth 1 -name '*.app' 2>/dev/null)" ]; then mvj "$GGD/Xcode-Real" "$A/Xcode-Real-jurnal" && ok "dosarul Xcode-Real (doar jurnalul mutării din 10.12) → arhivă" || esec "nu pot muta dosarul Xcode-Real"; fi
n=0; while IFS= read -r l; do o=$(readlink "$l"); printf 'L\t%s\t%s\n' "$l" "$o" >> "$J"; ln -sfh "$LAU${o#$REAL}" "$l" && n=$((n+1)); done < <(perl -e 'alarm 600; exec @ARGV' find "$A" "$TC" "$HOME/Library/LaunchAgents" -type l -lname "$REAL*" 2>/dev/null)
ok "$n legături reîndreptate spre /Applications/Xcode.app"
b=$(find "$TC" "$HOME/Library/LaunchAgents" -type l -lname "$LAU*" ! -exec test -e {} \; -print 2>/dev/null | grep -c .); [ "$b" = 0 ] && ok "legăturile reîndreptate se rezolvă" || esec "$b legături rupte după reîndreptare"
p=$(find "$TC" -type l -lname "$LOC*" 2>/dev/null | grep -c .); echo "  INFO legături din GoldenGateToolchain spre proiecția arhivată: $p (istorice, neactive)"

echo "=== 4: LaunchServices"
"$LSR" -f "$LAU" >/dev/null 2>&1 && ok "/Applications/Xcode.app înregistrat" || ko "lsregister pe /Applications/Xcode.app"
perl -e 'alarm 120; exec @ARGV' "$LSR" -dump 2>/dev/null | sed -n 's/^path: *//p' | sed 's/ (0x[0-9a-f]*)$//' | grep -E 'Xcode[^/]*\.app$' | sort -u | lu | sed 's/^/    înregistrat: /'
launchctl unsetenv SWBBUILDSERVICE_PATH >/dev/null 2>&1; launchctl unsetenv XCBBUILDSERVICE_PATH >/dev/null 2>&1

echo "=== 5: verificare: construire cu serviciul lui Xcode din /Applications (max 25 min)"
rm -rf "$W"; mkdir -p "$W/P/Sources/ggxn" && touch "$W/t0" || esec "nu pot crea $W"
printf '// swift-tools-version:5.9\nimport PackageDescription\nlet package = Package(name: "ggxn", platforms: [.macOS(.v13)], targets: [ .executableTarget(name: "ggxn") ])\n' > "$W/P/Package.swift"
printf 'print("GG_XN_OK")\n' > "$W/P/Sources/ggxn/main.swift"
CAND="$HOME/Library/Caches/org.swift.swiftpm $HOME/Library/org.swift.swiftpm $HOME/.swiftpm $HOME/Library/Caches/com.apple.dt.xcodebuild"
NOI=""; for c in $CAND; do [ -e "$c" ] || NOI="$NOI $c"; done
XB="$LAU/Contents/Developer/usr/bin/xcodebuild"; OWN="$LAU/Contents/SharedFrameworks/SwiftBuild.framework"
cd "$W/P"; : > "$W/ps"; s=$(date +%s)
t 1500 env -u SWBBUILDSERVICE_PATH -u XCBBUILDSERVICE_PATH -u DEVELOPER_DIR "$XB" -scheme ggxn -destination 'generic/platform=macOS' -derivedDataPath "$W/DD" ARCHS=x86_64 ONLY_ACTIVE_ARCH=NO build < /dev/null > "$W/b.out" 2>&1 &
bp=$!; i=0
while kill -0 $bp 2>/dev/null; do ps -axo pid=,command= | grep -F 'SWBBuildService' | grep -v -F 'grep' | grep -v -F "$XB" >> "$W/ps"; sleep 1; i=$((i+1)); [ $((i % 60)) = 0 ] && echo "  construirea rulează de $((i/60)) min"; done
wait $bp; rc=$?; dur=$(( $(date +%s)-s )); sort -u "$W/ps" > "$W/psu"
SP=$(awk '{print $1}' "$W/psu" | sort -u | tr '\n' ' '); i=0; while [ $i -lt 20 ]; do al=""; for p in $SP; do kill -0 "$p" 2>/dev/null && al="$al $p"; done; [ -z "$al" ] && break; sleep 1; i=$((i+1)); done
for p in $SP; do kill -0 "$p" 2>/dev/null && kill -9 "$p" 2>/dev/null; done
no=$(grep -F "$OWN" "$W/psu" | awk '{print $1}' | sort -u | grep -c .); ns=$(grep -c . "$W/psu")
po=""; [ -x "$W/DD/Build/Products/Debug/ggxn" ] && po=$(t 60 "$W/DD/Build/Products/Debug/ggxn" 2>&1 | head -1 | cut -c1-40)
ws=$(grep -a -c -i -E 'libSwiftScan|unable to find libclang' "$W/b.out")
echo "  rc=$rc ($dur s); serviciul văzut: al lui Xcode din /Applications ×$no (linii: $ns); produs: ${po:-nu există}; avertismente libSwiftScan/libclang ×$ws"
for c in $NOI; do [ -e "$c" ] && rm -rf "$c"; done
TD=$(getconf DARWIN_USER_TEMP_DIR 2>/dev/null); [ -n "$TD" ] && [ -d "$TD" ] && find "$TD" -maxdepth 1 -name 'ResultBundle_*.xcresult' -newer "$W/t0" -exec rm -rf {} + 2>/dev/null
if [ "$rc" = 0 ] && [ "$no" -ge 1 ] && [ "$po" = GG_XN_OK ]; then ok "Xcode din /Applications construiește cu serviciul lui ($dur s)"
else grep -a -E 'error:|BUILD FAILED|crashed' "$W/b.out" | sort -u | head -5 | cut -c1-240 | lu | sed 's/^/    /'; esec "construirea cu Xcode din /Applications a eșuat (rc $rc, serviciul lui Xcode ×$no, produs ${po:-lipsă})"; fi

echo "=== 5b: verificare: Xcode din /Applications pornește direct (ascuns, 25 s, apoi închis)"
touch "$W/mD"; open -g -j -a "$LAU" < /dev/null > /dev/null 2>&1
xl=""; i=0; while [ $i -lt 180 ]; do xl=$(ps -axo pid=,command= | grep -F "$LAU/Contents/MacOS/Xcode" | grep -v -F 'grep' | head -1); [ -n "$xl" ] && break; sleep 1; i=$((i+1)); done
[ -n "$xl" ] || esec "Xcode din /Applications nu a pornit în 3 min"
xp=$(echo "$xl" | awk '{print $1}'); cmd=$(echo "$xl" | sed 's/^ *[0-9]* *//')
case "$cmd" in "$LAU/Contents/MacOS/Xcode"*) ok "Xcode pornit direct din /Applications în $i s (pid $xp)";; *) kill -9 "$xp" 2>/dev/null; esec "Xcode a pornit pe altă rută: $(echo "$cmd" | cut -c1-100)";; esac
envl=$(ps -wwwE -o command= -p "$xp" 2>/dev/null); if printf '%s' "$envl" | grep -q 'HOME='; then ev=$(printf '%s' "$envl" | grep -c 'SWBBUILDSERVICE_PATH='); else ev=NV; fi
sleep 25; al=0; kill -0 "$xp" 2>/dev/null && al=1
kill -TERM "$xp" 2>/dev/null; j=0; while kill -0 "$xp" 2>/dev/null && [ $j -lt 15 ]; do sleep 1; j=$((j+1)); done; kill -0 "$xp" 2>/dev/null && kill -9 "$xp" 2>/dev/null
[ $al = 1 ] || esec "Xcode din /Applications s-a oprit în 25 s"
ok "Xcode a rulat 25 s și a fost închis"
RST=0; if [ "$ev" = 0 ]; then ok "sesiunea grafică nu mai impune serviciul Intel"
elif [ "$ev" = NV ]; then RST=1; echo "  INFO nu pot citi mediul lui Xcode: după o repornire sigur nu mai e impus serviciul Intel"
else RST=1; echo "  INFO sesiunea grafică mai are SWBBUILDSERVICE_PATH de la login: până la o repornire Xcode folosește încă serviciul Intel"; fi
nc=$(find "$DR" -maxdepth 1 -name '*.ips' -newer "$W/t0" 2>/dev/null | grep -c .); echo "  rapoarte de cădere noi în timpul verificării: $nc"
echo "  jurnal pentru anulare: $(echo "$J" | lu)"
[ $FAIL = 0 ] || esec "$FAIL verificări au căzut"
[ $RST = 1 ] && fin "PASS (Xcode e normal în /Applications; repornește MacBook-ul când îți convine, ca agentul vechi să nu mai lucreze)" || fin "PASS (Xcode e normal în /Applications, cu serviciul lui de build)"
EOF
SPO="$D/macbook.txt"; : > "$SPO"; SPV=0
SPST=$(printf '%s' "$JOB" | "${SSH[@]}" "cat > /tmp/gg-xnorm.sh && { nohup bash /tmp/gg-xnorm.sh $MODE > /tmp/gg-xnorm.txt 2>&1 < /dev/null & echo \"@@PID \$!\"; }" 2>&1)
SPP=$(printf '%s\n' "$SPST" | sed -n 's/^@@PID \([0-9][0-9]*\)$/\1/p' | tail -1)
if [ -z "$SPP" ]; then VREZ="STOP (pornirea pe MacBook a eșuat: $SPST)"
else
  echo "INFO  pornit pe MacBook (pid $SPP); aștept prima linie (maximum 30 s)"
  for i in 1 2 3 4 5 6; do sleep 5; r 20 'grep -q "^VIATA_XNORM" /tmp/gg-xnorm.txt' < /dev/null && { SPV=1; break; }; done
  if [ $SPV = 0 ]; then
    VREZ="FAIL (testul de viață a eșuat; nimic nu a fost schimbat înainte de prima linie)"
    r 30 "ps -o pid,etime,stat,command -p $SPP 2>&1 | cut -c1-200; head -c 600 /tmp/gg-xnorm.txt" < /dev/null | sed 's/^/    /'
  else
    n=0; SPD=0; t0=$(date +%s); last=$t0; lp=$t0
    while [ $(( $(date +%s)-t0 )) -lt 3000 ]; do
      sleep 5
      chunk=$(r 30 "f=/tmp/gg-xnorm.txt; c=\$(wc -l < \$f 2>/dev/null | tr -d ' '); c=\${c:-0}; [ \$c -gt $n ] && sed -n \"$((n+1)),\${c}p\" \$f; echo \"@@C \$c\"; kill -0 $SPP 2>/dev/null && echo '@@VIU 1' || echo '@@VIU 0'" < /dev/null) || continue
      c=$(printf '%s\n' "$chunk" | sed -n 's/^@@C \([0-9][0-9]*\)$/\1/p' | tail -1); [ -n "$c" ] || continue
      new=$(printf '%s\n' "$chunk" | grep -v '^@@' | grep -v '^$'); [ -n "$new" ] && printf '%s\n' "$new" | sed 's/^/  /' | tee -a "$SPO"
      [ "$c" -gt "$n" ] && { n=$c; last=$(date +%s); lp=$last; }
      printf '%s\n' "$chunk" | grep -q GG_XNORM_REMOTE_END && { SPD=1; break; }
      if printf '%s\n' "$chunk" | grep -q '^@@VIU 0'; then
        sleep 2; rest=$(r 30 "sed -n '$((n+1)),\$p' /tmp/gg-xnorm.txt" < /dev/null); [ -n "$rest" ] && printf '%s\n' "$rest" | sed 's/^/  /' | tee -a "$SPO"
        printf '%s\n' "$rest" | grep -q GG_XNORM_REMOTE_END && { SPD=1; break; }
        echo "FAIL  procesul de pe MacBook (pid $SPP) nu mai există și n-a ajuns la final; jurnalul de anulare e în arhivă"; break
      fi
      now=$(date +%s); [ $((now-last)) -ge 60 ] && [ $((now-lp)) -ge 60 ] && { lp=$now; echo "  (puls) $(( now-last ))s fără linii noi, rulează de $(( (now-t0)/60 )) min"; }
    done
    if [ $SPD = 1 ]; then r 30 'rm -f /tmp/gg-xnorm.txt /tmp/gg-xnorm.sh' < /dev/null
    else echo "FAIL  nu s-a terminat în 50 min; ieșirea rămâne pe MacBook în /tmp/gg-xnorm.txt"; fi
    VREZ=$(grep -a 'GG_XNORM_REZ=' "$SPO" | tail -1 | sed 's/.*GG_XNORM_REZ=//')
  fi
fi
fin

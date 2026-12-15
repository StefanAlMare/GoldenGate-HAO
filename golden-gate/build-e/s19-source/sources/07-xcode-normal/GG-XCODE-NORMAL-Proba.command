#!/bin/bash
# GG-XCODE-NORMAL-Proba r1 (15.12.2026 19:23) — după reparația numelui (identitatea HAO r5k, S19): mai sunt necesare cele trei ocoliri Xcode?
#   GG-TOOLCHAIN-DATA (lansatorul Xcode + proiecția + serviciul Swift Build Intel cu agentul de login) și GG-XCODE-REAL-LOCATION (Xcode-ul real mutat).
#   Ipoteza (studiul din 15.12): serviciul de build Apple (SWBBuildService, arm64) își încarcă modulele din Bundle.main.builtInPlugInsURL; cu identitatea
#   veche rula sub numele „hao” și cădea cu SIGILL la fiecare ⌘B (rapoartele din 08.12). Cu r5k ar trebui să meargă singur.
# NU SCHIMBĂ NIMIC pe MacBook: fără sudo, fără mutări; lucrează doar în ~/Developer/GG-XN (șters la final) și șterge doar cache-urile create acum.
#   pas 0  inventar: identitatea pe disc = r5k, lansatorul, Xcode-ul real (felia x86_64), proiecția, agentul, serviciul Intel, xcode-select, Dock, LaunchServices
#   N  xcodebuild build pe un pachet mic, FĂRĂ serviciul Intel: Xcode folosește serviciul lui (comutatorul dovedit: procesul SWBBuildService văzut = al lui Xcode)
#   K  martorul: aceeași construire CU serviciul Intel (cum merge ⌘B azi; comutatorul dovedit: procesul văzut = cel Intel)
#   D  Xcode-ul real pornit direct (fără lansator, prin felia lui x86_64), ascuns; trebuie să trăiască 25 s, apoi e închis
# Martorul defectului (regula I): rapoartele de cădere din 08.12 (SWBBuildService rulat ca /usr/libexec/hao, SIGILL) și S18 SPM-R4/R5 (numele „hao” cu r5j).
# Linia finală: GG_XCODE_NORMAL_PROBA=PASS (normalizarea poate merge) | FAIL. Raport: ~/Desktop/Golden/GG-ETAPA2/rapoarte/Xcode-Normal-Proba-<ora>.txt
# Credit: lythka / HAO; KGP / HAO-X299.
set -u
G="$HOME/Desktop/Golden"; R="$G/GG-ETAPA2"; mkdir -p "$R/rapoarte"; T="${1:-}"
S=$(date +%Y%m%d-%H%M%S); OUT="$R/rapoarte/Xcode-Normal-Proba-$S.txt"; D="$R/rapoarte/Xcode-Normal-Proba-$S"; mkdir -p "$D"
R5K=08257ea8
DP=$(pgrep -f 'GG-S1[0-9]-[A-Za-z]+\.command|GG-SPM-R[0-9]\.command|GG-CFID-[A-Za-z0-9-]+\.command|GG-K1[a-z]-[A-Za-z]+\.command|GG-L1[0-9]-[A-Za-z0-9]+\.command|GG-Xcode-Mutare|GG-XCODE-NORMAL-Aplicare' | tr '\n' ' ')
[ -z "${DP// /}" ] || { echo "STOP: altă probă rulează încă pe iMac (pid $DP); las-o să termine, apoi pornește din nou"; exit 1; }
. "$G/GG-RETEA/gg-macbook.sh" || { echo "STOP: lipsește ~/Desktop/Golden/GG-RETEA/gg-macbook.sh"; exit 1; }; GG_MB_ORA=0
CP="/tmp/gg-xn-%C"; PASS=0; FAIL=0; NV=0; VINV="?"; VN="?"; VK="?"; VD="?"
ok(){ PASS=$((PASS+1)); echo "PASS  $*"; }; ko(){ FAIL=$((FAIL+1)); echo "FAIL  $*"; }; nv(){ NV=$((NV+1)); echo "NOT_VERIFIED  $*"; }; inf(){ echo "INFO  $*"; }
r(){ perl -e 'alarm shift; exec @ARGV' "$1" "${SSH[@]}" "export PATH=/usr/bin:/bin:/usr/sbin:/sbin; $2" 2>/dev/null; }
rb(){ perl -e 'alarm shift; exec @ARGV' "$1" "${SSH[@]}" "export PATH=/usr/bin:/bin:/usr/sbin:/sbin; /bin/bash -s" 2>/dev/null <<< "$2"; }
fin(){ echo "=== rezumat Xcode-Normal-Proba: PASS $PASS / FAIL $FAIL / NOT_VERIFIED $NV"
  echo "GG_XN_INVENTAR=${VINV}"; echo "GG_XN_SERVICIU_APPLE=${VN}"; echo "GG_XN_MARTOR_INTEL=${VK}"; echo "GG_XN_XCODE_DIRECT=${VD}"
  if [ "$FAIL" = 0 ] && [ "${VN%% *}" = PASS ] && [ "${VD%% *}" = PASS ]; then echo "GG_XCODE_NORMAL_PROBA=PASS (normalizarea poate merge: Xcode-ul real pornește direct și construiește cu serviciul lui)"
  else echo "GG_XCODE_NORMAL_PROBA=FAIL (ocolirile rămân deocamdată)"; fi
  echo "Raport: $OUT"; echo "GG_XN_END $(date '+%F %T')"; echo "Spune-mi „gata proba Xcode”."; ssh -O exit -o ControlPath="$CP" "$T" >/dev/null 2>&1
  exec >/dev/null 2>&1; i=0
  if [ -n "${OP:-}" ]; then while kill -0 "$OP" 2>/dev/null && [ $i -lt 150 ]; do sleep 0.1; i=$((i+1)); done; else sleep 3; fi; }
stop(){ ko "$*"; fin; exit 1; }
exec > >(while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done | tee "$OUT") 2>&1
OP=$!
echo "GG-XCODE-NORMAL-Proba r1 start $(date '+%F %T') (≈15–25 min; MacBook pornit, Xcode închis)"
gg_mb_gaseste "$T" || { echo "GG_XN_END (MacBook negăsit)"; exit 1; }; T=$GG_MB_TINTA
SSH=(ssh -o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=20 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=60m "${GG_MB_SSHID[@]}" "$T")
echo "-- parola MacBook (o singură dată)"
r 60 'echo GG_SSH_OK' < /dev/null | grep -q GG_SSH_OK || stop "SSH la MacBook nu a mers"

echo "=== pas 0: inventar (doar citire)"
read -r -d '' INV <<'EOF'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
GGD="$HOME/Library/Application Support/GoldenGate"; REAL="$GGD/Xcode-Real/Xcode-27.2.app"; LAU=/Applications/Xcode.app
LA="$HOME/Library/LaunchAgents/ro.goldengate.xcode-swbservice.plist"
LSR=/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister
bid(){ /usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$1/Contents/Info.plist" 2>/dev/null; }
ver(){ /usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$1/Contents/Info.plist" 2>/dev/null; }
echo "@@MODEL $(sysctl -n hw.model) $(sw_vers -buildVersion)"
echo "@@ID $(shasum -a 256 /usr/lib/hao/libhao_identity.dylib 2>/dev/null | cut -c1-8)"
busy=$(ps -axo pid=,command= | grep -E 'Xcode-27\.2\.app/|Xcode-Real/|Xcode-Locations/.*/MacOS/|GoldenGateStart|SWBBuildService|/xcodebuild|/Applications/Xcode\.app/' | grep -v -E 'grep|bash -s' | cut -c1-170)
[ -n "$busy" ] && echo "$busy" | sed 's/^/@@BUSY /'
echo "@@LAU $(bid "$LAU") $(ver "$LAU")"
echo "@@REAL $(bid "$REAL") $(ver "$REAL")"
echo "@@REALARCH $(file -b "$REAL/Contents/MacOS/Xcode" 2>&1 | tr '\n' ' ' | cut -c1-200)"
V=$(ls -d "$GGD/Xcode-Locations"/v1-*/Xcode.app 2>/dev/null | head -1); echo "@@PROI $([ -n "$V" ] && echo 1 || echo 0) $(bid "$V")"
echo "@@AGENT $([ -f "$LA" ] && echo 1 || echo 0)"
NAT=$(plutil -extract ProgramArguments.3 raw "$LA" 2>/dev/null); echo "@@NAT $NAT"
[ -n "$NAT" ] && echo "@@NATARCH $(file -b "$NAT" 2>&1 | head -1 | cut -c1-80)"
echo "@@XSEL $(xcode-select -p 2>&1)"
echo "@@ENVSSH $(env | grep -c 'BUILDSERVICE_PATH')"
defaults read com.apple.dock persistent-apps 2>/dev/null | grep -E '"bundle-identifier"|"_CFURLString"' | grep -i xcode | sed 's/^ */@@DOCK /'
perl -e 'alarm 120; exec @ARGV' "$LSR" -dump 2>/dev/null | sed -n 's/^path: *//p' | sed 's/ (0x[0-9a-f]*)$//' | grep -E 'Xcode[^/]*\.app$' | sort -u | head -12 | sed 's/^/@@LS /'
n=$(perl -e 'alarm 300; exec @ARGV' find "$LAU" "$GGD/Xcode-Locations" "$HOME/Developer/GoldenGateToolchain" "$HOME/Library/LaunchAgents" -type l -lname "$REAL*" 2>/dev/null | wc -l | tr -d ' ')
echo "@@LINKS $n"
echo "@@VOL $(stat -f %d "$GGD" 2>/dev/null) $(stat -f %d /Applications 2>/dev/null)"
echo "@@INV_END"
EOF
rb 600 "$INV" < /dev/null > "$D/inventar.txt"
v(){ sed -n "s/^@@$1 //p" "$D/inventar.txt" | head -1; }
grep -q '^@@INV_END' "$D/inventar.txt" || stop "inventarul nu s-a terminat (vezi $D/inventar.txt)"
case "$(v MODEL)" in "MacBookPro9,1 "*) inf "MacBook: $(v MODEL)";; *) stop "altă mașină: $(v MODEL)";; esac
[ "$(v ID)" = "$R5K" ] && ok "identitatea HAO pe disc = r5k ${R5K} (reparația numelui e cea instalată)" || stop "identitatea pe disc este $(v ID), nu r5k: proba nu are sens"
if grep -q '^@@BUSY ' "$D/inventar.txt"; then sed -n 's/^@@BUSY /    rulează: /p' "$D/inventar.txt"; stop "Xcode, lansatorul sau o construire rulează: închide Xcode cu ⌘Q și pornește din nou"; fi
inf "lansatorul /Applications/Xcode.app: $(v LAU)"
inf "Xcode-ul real (Application Support/GoldenGate/Xcode-Real): $(v REAL)"
inf "executabilul Xcode-ului real: $(v REALARCH)"
inf "proiecția Xcode-Locations: $(v PROI)"
inf "agentul ro.goldengate.xcode-swbservice: $(v AGENT); serviciul Intel: $(v NAT) ($(v NATARCH))"
inf "xcode-select -p: $(v XSEL); variabile BUILDSERVICE în sesiunea SSH: $(v ENVSSH)"
sed -n 's/^@@DOCK /INFO  Dock: /p' "$D/inventar.txt"; sed -n 's/^@@LS /INFO  LaunchServices: /p' "$D/inventar.txt"
inf "legături simbolice spre Xcode-Real (lansator, proiecție, GoldenGateToolchain, agenți): $(v LINKS)"
vol=$(v VOL); [ -n "${vol% *}" ] && [ "${vol% *}" = "${vol#* }" ] && inf "Xcode-Real și /Applications pe același volum (o mutare ulterioară = redenumire)" || inf "volume: $vol"
REALOK=0; case "$(v REAL)" in "com.apple.dt.Xcode "*) REALOK=1;; esac
NATOK=0; case "$(v NATARCH)" in *x86_64*) NATOK=1;; esac
ARCHOK=0; case "$(v REALARCH)" in *x86_64*arm64*|*arm64*x86_64*) ARCHOK=1;; esac
[ $REALOK = 1 ] || stop "Xcode-ul real nu e în Xcode-Real ($(v REAL))"
[ $ARCHOK = 1 ] && ok "executabilul Xcode-ului real are felia x86_64 HAO și felia arm64 Apple (poate porni direct)" || ko "executabilul Xcode-ului real nu are ambele felii: $(v REALARCH)"
VINV="PASS r5k, Xcode real $(v REAL | awk '{print $2}'), felii $([ $ARCHOK = 1 ] && echo x86_64+arm64 || echo LIPSĂ), agent $(v AGENT), serviciu Intel $([ $NATOK = 1 ] && echo x86_64 || echo lipsă)"

echo "=== pași N, K, D pe MacBook (în fundal; urmăresc ieșirea)"
read -r -d '' JOB <<'EOF'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
W="$HOME/Developer/GG-XN"
echo "VIATA_XN $(date '+%F %T') pid $$"
cd "$W" || { echo "STOP: nu pot intra în $W"; echo GG_XN_REMOTE_END; exit 1; }
exec > >(while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done) 2>&1
touch "$W/t0"
t(){ perl -e 'my $s=shift; my $p=fork; if(!$p){setpgrp(0,0); exec @ARGV or exit 127} $SIG{ALRM}=sub{kill "KILL",-$p; exit 124}; alarm $s; waitpid $p,0; my $r=$?; exit(($r & 127) ? 128+($r & 127) : $r>>8)' "$@"; }
GGD="$HOME/Library/Application Support/GoldenGate"; XAPP="$GGD/Xcode-Real/Xcode-27.2.app"
[ -x "$XAPP/Contents/Developer/usr/bin/xcodebuild" ] || { for k in N K D; do echo "REZ $k FAIL Xcode-ul real lipsește din Xcode-Real"; done; echo GG_XN_REMOTE_END; exit 0; }
XB="$XAPP/Contents/Developer/usr/bin/xcodebuild"; OWN="$XAPP/Contents/SharedFrameworks/SwiftBuild.framework"
NAT=$(plutil -extract ProgramArguments.3 raw "$HOME/Library/LaunchAgents/ro.goldengate.xcode-swbservice.plist" 2>/dev/null)
DR="$HOME/Library/Logs/DiagnosticReports"
unset DEVELOPER_DIR SDKROOT SWBBUILDSERVICE_PATH XCBBUILDSERVICE_PATH
lu(){ sed "s|$W|<lucru>|g; s|$XAPP|<Xcode>|g; s|$HOME|~|g"; }
CAND="$HOME/Library/Caches/org.swift.swiftpm $HOME/Library/org.swift.swiftpm $HOME/.swiftpm $HOME/Library/Caches/com.apple.dt.xcodebuild"
NOI=""; for c in $CAND; do [ -e "$c" ] || NOI="$NOI $c"; done
PIDS=""
fin_r(){ cd "$W"
  for p in $PIDS; do kill -0 "$p" 2>/dev/null && { kill -9 "$p" 2>/dev/null; echo "  oprit procesul rămas al probei: $p"; }; done
  for c in $NOI; do [ -e "$c" ] && { rm -rf "$c"; echo "  șters (creat acum): ${c#$HOME/}"; }; done
  TD=$(getconf DARWIN_USER_TEMP_DIR 2>/dev/null); [ -n "$TD" ] && [ -d "$TD" ] && find "$TD" -maxdepth 1 -name 'ResultBundle_*.xcresult' -newer "$W/t0" -print 2>/dev/null | while read -r d; do rm -rf "$d"; echo "  șters (creat acum): ${d##*/}"; done
  cd "$HOME"; rm -rf "$W"; echo GG_XN_REMOTE_END; exit 0; }
caderi(){ find "$DR" -maxdepth 1 -name '*.ips' -newer "$1" 2>/dev/null | while read -r f; do
    printf '    %s: %s, părinte %s, responsabil %s, %s\n' "${f##*/}" "$(grep -a -o -m1 '"procPath" : "[^"]*"' "$f" | sed 's/.*: "//; s/"$//; s|\\/|/|g')" \
      "$(grep -a -o -m1 '"parentProc" : "[^"]*"' "$f" | sed 's/.*: "//; s/"$//')" "$(grep -a -o -m1 '"responsibleProc" : "[^"]*"' "$f" | sed 's/.*: "//; s/"$//')" \
      "$(grep -a -o -m1 '"signal":"[^"]*"' "$f" | sed 's/.*:"//; s/"$//')"; done; }
mkpkg(){ mkdir -p "$W/P$1/Sources/ggxn"
  printf '// swift-tools-version:5.9\nimport PackageDescription\nlet package = Package(name: "ggxn", platforms: [.macOS(.v13)], targets: [ .executableTarget(name: "ggxn") ])\n' > "$W/P$1/Package.swift"
  printf 'print("GG_XN_OK")\n' > "$W/P$1/Sources/ggxn/main.swift"; }
# construire: $1 = N|K, $2 = secunde, restul = prefixul env (comutatorul serviciului)
build(){ local k=$1 lim=$2; shift 2; mkpkg "$k"; cd "$W/P$k"; : > "$W/$k.ps"; touch "$W/m$k"; local s=$(date +%s)
  t "$lim" env "$@" "$XB" -scheme ggxn -destination 'generic/platform=macOS' -derivedDataPath "$W/DD$k" ARCHS=x86_64 ONLY_ACTIVE_ARCH=NO build < /dev/null > "$W/$k.out" 2>&1 &
  local bp=$! i=0
  while kill -0 $bp 2>/dev/null; do ps -axo pid=,command= | grep -F 'SWBBuildService' | grep -v -F 'grep' | grep -v -F "$XB" >> "$W/$k.ps"; sleep 1; i=$((i+1))
    [ $((i % 60)) = 0 ] && echo "  ($k) construirea rulează de $((i/60)) min"; done
  wait $bp; RC=$?; DUR=$(( $(date +%s)-s ))
  sort -u "$W/$k.ps" > "$W/$k.psu"; SP=$(awk '{print $1}' "$W/$k.psu" | sort -u | tr '\n' ' '); PIDS="$PIDS $SP"
  NOWN=$(grep -F "$OWN" "$W/$k.psu" | awk '{print $1}' | sort -u | grep -c .); NNAT=0
  [ -n "$NAT" ] && NNAT=$(grep -F "$NAT" "$W/$k.psu" | awk '{print $1}' | sort -u | grep -c .)
  i=0; while [ $i -lt 20 ]; do al=""; for p in $SP; do kill -0 "$p" 2>/dev/null && al="$al $p"; done; [ -z "$al" ] && break; sleep 1; i=$((i+1)); done
  BS=0; grep -a -q '\*\* BUILD SUCCEEDED \*\*' "$W/$k.out" && BS=1
  PR="$W/DD$k/Build/Products/Debug/ggxn"; PO=""; PA=""
  [ -x "$PR" ] && { PO=$(t 60 "$PR" 2>&1 | head -1 | cut -c1-60); PA=$(file -b "$PR" | cut -c1-60); }
  WS=$(grep -a -c -i 'libSwiftScan' "$W/$k.out"); WC=$(grep -a -c -i 'unable to find libclang' "$W/$k.out")
  echo "  rc=$RC ($DUR s$([ $RC = 124 ] && echo ', TIMEOUT')); BUILD SUCCEEDED: $([ $BS = 1 ] && echo da || echo nu); produs: ${PO:-nu există} ${PA:+($PA)}"
  echo "  procese SWBBuildService văzute: $(echo $SP | wc -w | tr -d ' ') (al lui Xcode: $NOWN, Intel: $NNAT)"; head -3 "$W/$k.psu" | cut -c1-230 | lu | sed 's/^/    /'
  echo "  avertismente: libSwiftScan ×$WS, „unable to find libclang” ×$WC"
  [ $BS = 1 ] || grep -a -E 'error:|BUILD FAILED|crashed|Abort|Fatal' "$W/$k.out" | sort -u | head -6 | cut -c1-260 | lu | sed 's/^/    /'
  NC=$(find "$DR" -maxdepth 1 -name '*.ips' -newer "$W/m$k" 2>/dev/null | grep -c .); echo "  rapoarte de cădere noi în timpul construirii: $NC"; [ "$NC" = 0 ] || caderi "$W/m$k"; }

echo "== N xcodebuild build FĂRĂ serviciul Intel: Xcode își folosește serviciul propriu (08.12: SIGILL la fiecare ⌘B; max 25 min)"
echo "  în mediul construirii: SWBBUILDSERVICE_PATH=${SWBBUILDSERVICE_PATH:-<nesetat>}, XCBBUILDSERVICE_PATH=${XCBBUILDSERVICE_PATH:-<nesetat>}"
build N 1500 -u SWBBUILDSERVICE_PATH -u XCBBUILDSERVICE_PATH
if [ "$NOWN" -ge 1 ] && [ "$NNAT" = 0 ]; then
  if [ "$RC" = 0 ] && [ $BS = 1 ] && [ "$PO" = GG_XN_OK ]; then echo "REZ N PASS serviciul de build al lui Xcode (arm64, prin HAO) a construit pachetul și produsul rulează ($DUR s; avertismente libSwiftScan ×$WS, libclang ×$WC)"
  else echo "REZ N FAIL serviciul lui Xcode a pornit, dar construirea a eșuat (rc $RC, BUILD SUCCEEDED $BS, produs ${PO:-lipsă})"; fi
elif [ "$NNAT" -ge 1 ]; then echo "REZ N NV comutatorul nu a fost onorat: a pornit serviciul Intel, deși variabilele erau scoase"
else echo "REZ N NV nu s-a văzut niciun proces SWBBuildService al lui Xcode (rc $RC): nu știu ce serviciu a construit"; fi
NW=$WS; NCW=$WC

echo "== K martorul: aceeași construire CU serviciul Intel (cum merge ⌘B azi; max 15 min)"
if [ -n "$NAT" ] && [ -x "$NAT" ]; then
  build K 900 SWBBUILDSERVICE_PATH="$NAT" XCBBUILDSERVICE_PATH="$NAT"
  if [ "$NNAT" -ge 1 ] && [ "$NOWN" = 0 ]; then
    if [ "$RC" = 0 ] && [ $BS = 1 ] && [ "$PO" = GG_XN_OK ]; then echo "REZ K PASS martorul: serviciul Intel construiește același pachet ($DUR s; avertismente libSwiftScan ×$WS, libclang ×$WC)"
    else echo "REZ K FAIL martorul: serviciul Intel nu a construit pachetul (rc $RC)"; fi
  else echo "REZ K NV comutatorul nu a fost onorat (serviciul văzut: al lui Xcode $NOWN, Intel $NNAT)"; fi
  echo "REZ W INFO avertismente la construire: cu serviciul lui Xcode libSwiftScan ×$NW, libclang ×$NCW; cu serviciul Intel libSwiftScan ×$WS, libclang ×$WC"
else echo "REZ K NV agentul sau serviciul Intel lipsește ($NAT)"; fi

echo "== D Xcode-ul real pornit direct (fără lansator, prin felia lui x86_64), ascuns, 25 s, apoi închis (max 4 min)"
touch "$W/mD"; open -g -j -a "$XAPP" < /dev/null > "$W/D.out" 2>&1; orc=$?
xl=""; i=0; while [ $i -lt 180 ]; do xl=$(ps -axo pid=,command= | grep -F "$XAPP/Contents/MacOS/Xcode" | grep -v -F 'grep' | head -1); [ -n "$xl" ] && break; sleep 1; i=$((i+1)); done
if [ -z "$xl" ]; then echo "  open rc=$orc: $(head -c 200 "$W/D.out" | tr '\n' ' ')"; echo "REZ D FAIL Xcode-ul real nu a pornit direct în 3 min"
else
  xp=$(echo "$xl" | awk '{print $1}'); PIDS="$PIDS $xp"; cmd=$(echo "$xl" | sed 's/^ *[0-9]* *//')
  case "$cmd" in /usr/libexec/hao*) rt="prin lansatorul CLI /usr/libexec/hao";; "$XAPP/Contents/MacOS/Xcode"*) rt="direct, prin felia x86_64 (drumul procesului = Xcode)";; *) rt="altă rută: $(echo "$cmd" | lu | cut -c1-120)";; esac
  echo "  Xcode pornit în $i s, pid $xp, $rt"; sleep 25
  if kill -0 "$xp" 2>/dev/null; then al=1; else al=0; fi
  NC=$(find "$DR" -maxdepth 1 -name '*.ips' -newer "$W/mD" 2>/dev/null | grep -c .); echo "  rapoarte de cădere noi: $NC"; [ "$NC" = 0 ] || caderi "$W/mD"
  kill -TERM "$xp" 2>/dev/null; j=0; while kill -0 "$xp" 2>/dev/null && [ $j -lt 15 ]; do sleep 1; j=$((j+1)); done; kill -0 "$xp" 2>/dev/null && kill -9 "$xp" 2>/dev/null
  [ $al = 1 ] && echo "  Xcode închis ($([ $j -lt 15 ] && echo normal || echo forțat))" || echo "  Xcode se oprise singur înainte de 25 s"
  case "$rt" in direct*) [ $al = 1 ] && echo "REZ D PASS Xcode-ul real pornește direct, fără lansator, și trăiește (25 s)" || echo "REZ D FAIL Xcode-ul real a pornit direct, dar s-a oprit în 25 s";;
    *) echo "REZ D FAIL Xcode-ul real nu a pornit direct ($rt)";; esac
fi
echo "== curățare"
fin_r
EOF
SPO="$D/macbook.txt"; : > "$SPO"; SPV=0
SPST=$(printf '%s' "$JOB" | "${SSH[@]}" 'rm -rf "$HOME/Developer/GG-XN"; mkdir -p -m 700 "$HOME/Developer/GG-XN" && cat > "$HOME/Developer/GG-XN/p.sh" && { nohup bash "$HOME/Developer/GG-XN/p.sh" > /tmp/gg-xn.txt 2>&1 < /dev/null & echo "@@PID $!"; }' 2>&1)
SPP=$(printf '%s\n' "$SPST" | sed -n 's/^@@PID \([0-9][0-9]*\)$/\1/p' | tail -1)
if [ -z "$SPP" ]; then ko "pornirea pe MacBook a eșuat: $SPST"; r 30 'rm -rf "$HOME/Developer/GG-XN"' < /dev/null
else
  inf "proba pornită pe MacBook (pid $SPP); aștept prima linie (maximum 30 s)"
  for i in 1 2 3 4 5 6; do sleep 5; r 20 'grep -q "^VIATA_XN" /tmp/gg-xn.txt' < /dev/null && { SPV=1; break; }; done
  if [ $SPV = 0 ]; then
    ko "testul de viață a eșuat (fără prima linie în 30 s). Stare:"
    r 30 "ps -o pid,etime,stat,command -p $SPP 2>&1 | cut -c1-200; head -c 600 /tmp/gg-xn.txt; kill -9 $SPP 2>/dev/null; rm -rf \$HOME/Developer/GG-XN /tmp/gg-xn.txt" < /dev/null | sed 's/^/    /'
  else
    n=0; SPD=0; t0=$(date +%s); last=$t0; lp=$t0
    while [ $(( $(date +%s)-t0 )) -lt 3000 ]; do
      sleep 5
      chunk=$(r 30 "f=/tmp/gg-xn.txt; c=\$(wc -l < \$f 2>/dev/null | tr -d ' '); c=\${c:-0}; [ \$c -gt $n ] && sed -n \"$((n+1)),\${c}p\" \$f; echo \"@@C \$c\"; kill -0 $SPP 2>/dev/null && echo '@@VIU 1' || echo '@@VIU 0'" < /dev/null) || continue
      c=$(printf '%s\n' "$chunk" | sed -n 's/^@@C \([0-9][0-9]*\)$/\1/p' | tail -1); [ -n "$c" ] || continue
      new=$(printf '%s\n' "$chunk" | grep -v '^@@' | grep -v '^$'); [ -n "$new" ] && printf '%s\n' "$new" | sed 's/^/  /' | tee -a "$SPO"
      [ "$c" -gt "$n" ] && { n=$c; last=$(date +%s); lp=$last; }
      printf '%s\n' "$chunk" | grep -q GG_XN_REMOTE_END && { SPD=1; break; }
      if printf '%s\n' "$chunk" | grep -q '^@@VIU 0'; then
        sleep 2; rest=$(r 30 "sed -n '$((n+1)),\$p' /tmp/gg-xn.txt" < /dev/null); [ -n "$rest" ] && printf '%s\n' "$rest" | sed 's/^/  /' | tee -a "$SPO"
        printf '%s\n' "$rest" | grep -q GG_XN_REMOTE_END && { SPD=1; break; }
        ko "procesul de pe MacBook (pid $SPP) nu mai există și n-a ajuns la final"; break
      fi
      now=$(date +%s); [ $((now-last)) -ge 60 ] && [ $((now-lp)) -ge 60 ] && { lp=$now; echo "  (puls) $(( now-last ))s fără linii noi, proba rulează de $(( (now-t0)/60 )) min"; }
    done
    if [ $SPD = 1 ]; then
      SPC=$(r 30 'rm -f /tmp/gg-xn.txt; ls -d "$HOME/Developer/GG-XN" /tmp/gg-xn.txt 2>/dev/null || echo "ZERO LEFTOVERS"' < /dev/null)
      [ "$SPC" = "ZERO LEFTOVERS" ] && ok "proba de pe MacBook s-a terminat, curățare ZERO LEFTOVERS" || ko "au rămas pe MacBook: $SPC"
    else ko "proba n-a terminat în 50 min; ieșirea rămâne pe MacBook în /tmp/gg-xn.txt"; fi
  fi
fi
rz(){ grep -a "REZ $1 " "$SPO" | tail -1 | sed "s/.*REZ $1 //"; }
for k in N K D; do x=$(rz $k)
  case "$x" in PASS*) ok "$k: ${x#PASS }";; NV*) nv "$k: ${x#NV }";; FAIL*) ko "$k: ${x#FAIL }";; *) ko "$k: fără rezultat (vezi $SPO)";; esac; done
x=$(rz W); [ -n "$x" ] && inf "${x#INFO }"
VN=$(rz N | cut -c1-140); VK=$(rz K | cut -c1-140); VD=$(rz D | cut -c1-140)
VN=${VN:-FAIL fără rezultat}; VK=${VK:-FAIL fără rezultat}; VD=${VD:-FAIL fără rezultat}
fin

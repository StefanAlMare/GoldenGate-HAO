#!/bin/bash
# GG-XCODE-SWBENV-R1 — reparația lansatorului Xcode pentru ⌘B (GG-ISS-020, GG-TOOLCHAIN-DATA r2), aleasă de Alex 08.12 00:19:
#   „Lansator acum, studiu HAO după R4”. Rulează pe iMac, lucrează pe MacBook prin SSH, în contul gg, fără parolă de administrator, doar pe Data.
# Cauza (GG-XCODE-CmdB-Diag 08.12 00:15): Xcode deschis din Applications nu primește SWBBUILDSERVICE_PATH, deci folosește serviciul propriu
#   SWBBuildService (arm64, prin HAO), care cade la ⌘B („try!” → swift_unexpectedError). ⌘B a trecut pe 06.12 02:35 doar cu serviciul nativ Intel,
#   dat prin `open --env`; lansatorul /Applications/Xcode.app transmite mai departe lui Xcode mediul primit.
# Ce face:
#   1 agentul de login ~/Library/LaunchAgents/ro.goldengate.xcode-swbservice.plist: la fiecare login pune în sesiunea grafică
#     SWBBUILDSERVICE_PATH și XCBBUILDSERVICE_PATH = serviciul nativ Intel; îl încarcă acum, fără repornire
#   2 proba: închizi Xcode (⌘Q), îl redeschizi din Applications, deschizi proiectul de test; verific că Xcode are serviciul nativ în mediu
#   3 ⌘B: urmăresc procesul serviciului nativ și crash-urile; rulez produsul
# NU atinge: macOS, /usr/lib/hao, snapshoturile, Xcode-27.2.app, bundle-ul lansatorului (semnătura rămâne), proiecția Xcode-Locations.
# Rollback:  bash …/GG-XCODE-SWBENV-R1.command --rollback   (scoate agentul în ~/Developer/GoldenGateToolchain-Backups; variabilele dispar la următorul login)
# Raport: ~/Desktop/Golden/GG-R4/rapoarte/Xcode-SWBENV-R1-<mod>-<dată>.txt
set -u
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
MOD=aplicare; TARGET=<user>@<lan-ip>
for a in "$@"; do case "$a" in --rollback) MOD=rollback;; *@*) TARGET=$a;; *) echo "argument necunoscut: $a"; exit 2;; esac; done
G="$HOME/Desktop/Golden"; D="$G/GG-R4"; mkdir -p "$D/rapoarte"
STAMP=$(date +%Y%m%d-%H%M%S); OUT="$D/rapoarte/Xcode-SWBENV-R1-$MOD-$STAMP.txt"
CP="/tmp/gg-swbenv-%C"
SSH=(ssh -o ConnectTimeout=30 -o ServerAliveInterval=30 -o ServerAliveCountMax=20 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=30m "$TARGET")
say(){ echo "[$(date +%T)] $*"; }
rr(){ printf '%s' "$1" | perl -e 'alarm shift; exec @ARGV' "${2:-120}" "${SSH[@]}" 'bash -s' 2>&1; }

read -r -d '' COMMON <<'EOF'
set -u; export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
LBL=ro.goldengate.xcode-swbservice; LA="$HOME/Library/LaunchAgents"; PL="$LA/$LBL.plist"; UIDN=$(id -u)
BK="$HOME/Developer/GoldenGateToolchain-Backups/Xcode-SWBENV-$(date +%Y%m%d-%H%M%S)"
S=$(ls -d "$HOME"/Developer/GoldenGateToolchain/Proba-SwiftBuild-Intel-*/Din-surse/SwiftBuild-Surse-*/Proba-2/ServiceBuild/x86_64-apple-macosx/debug/SWBBuildServiceBundle 2>/dev/null)
xpid(){ ps -axo pid=,command= | grep -E 'Xcode-Locations/[^ ]*/Xcode\.app/Contents/MacOS/Xcode( |$)' | grep -v grep | awk '{print $1}' | head -1; }
EOF

read -r -d '' R_INSTALL <<'EOF'
[ "$(sw_vers -buildVersion)" = 26B131 ] && [ "$(sysctl -n hw.model)" = MacBookPro9,1 ] || { echo "STOP: altă mașină sau alt build"; exit 1; }
echo "snapshot de pornire: $(diskutil info / 2>/dev/null | awk -F': *' '/Snapshot UUID/{print $2; exit}')"
[ "$(printf '%s\n' "$S" | grep -c .)" = 1 ] && [ -x "$S" ] || { echo "STOP: serviciul nativ nu e găsit o singură dată: ${S:-nimic}"; exit 1; }
case "$S" in *' '*) echo "STOP: calea serviciului conține spații"; exit 1;; esac
file -b "$S" | grep -q 'x86_64' || { echo "STOP: serviciul nu e x86_64: $(file -b "$S")"; exit 1; }
echo "serviciul nativ Intel: $S"
echo "  $(file -b "$S" | cut -c1-60), $(stat -f %z "$S") B, sha256 $(shasum -a 256 "$S" | cut -c1-16)"
[ "$(stat -f %Su /dev/console)" = "$(id -un)" ] || { echo "STOP: sesiunea grafică nu e a lui $(id -un)"; exit 1; }
mkdir -p "$LA"; T=$(mktemp /tmp/gg-swbenv-pl.XXXXXX)
cat > "$T" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>Label</key>
	<string>$LBL</string>
	<key>ProgramArguments</key>
	<array>
		<string>/bin/sh</string>
		<string>-c</string>
		<string>/bin/launchctl setenv SWBBUILDSERVICE_PATH "\$0" &amp;&amp; /bin/launchctl setenv XCBBUILDSERVICE_PATH "\$0"</string>
		<string>$S</string>
	</array>
	<key>RunAtLoad</key>
	<true/>
</dict>
</plist>
PLIST
plutil -lint "$T" >/dev/null || { echo "STOP: plist invalid"; rm -f "$T"; exit 1; }
if [ -f "$PL" ] && ! cmp -s "$T" "$PL"; then mkdir -p "$BK" && cp -p "$PL" "$BK/" && echo "agentul vechi, diferit, copiat în $BK"; fi
cp "$T" "$PL" && chmod 644 "$PL" && rm -f "$T" || { echo "STOP: nu pot scrie $PL"; exit 1; }
echo "agent scris: $PL ($(shasum -a 256 "$PL" | cut -c1-16))"
launchctl bootout "gui/$UIDN/$LBL" >/dev/null 2>&1
b=$(launchctl bootstrap "gui/$UIDN" "$PL" 2>&1); [ -n "$b" ] && echo "  bootstrap: $b" | head -3
sleep 2
if launchctl print "gui/$UIDN/$LBL" >/dev/null 2>&1; then
  launchctl print "gui/$UIDN/$LBL" 2>/dev/null | grep -E '^\s*(state|runs|last exit code) =' | sed 's/^\s*/  /'
  le=$(launchctl print "gui/$UIDN/$LBL" 2>/dev/null | awk -F'= ' '/last exit code =/{print $2; exit}')
  [ "$le" = 0 ] && echo "GG_SWBENV_AGENT=PASS (a rulat în sesiunea grafică, cod 0)" || echo "GG_SWBENV_AGENT=FAIL (cod de ieșire: ${le:-necunoscut})"
else echo "GG_SWBENV_AGENT=AMANAT (agentul e scris, dar nu se poate încărca din SSH în sesiunea grafică; pornește singur la următorul login)"; fi
EOF

read -r -d '' R_ENV <<'EOF'
p=$(xpid); [ -n "$p" ] || { echo "GG_SWBENV_MEDIU=FAIL Xcode nu rulează (nu găsesc procesul din proiecția Xcode-Locations)"; exit 0; }
e=$(ps -wwwE -o command= -p "$p" 2>/dev/null | perl -ne 'while(/(?:^| )((?:SWBBUILDSERVICE_PATH|XCBBUILDSERVICE_PATH)=\S*)/g){print "$1\n"}' | sort -u)
echo "Xcode pid $p, pornit acum $(ps -o etime= -p "$p" | tr -d ' ')"; printf '%s\n' "$e" | sed 's/^/  /'
if printf '%s\n' "$e" | grep -qx "SWBBUILDSERVICE_PATH=$S" && printf '%s\n' "$e" | grep -qx "XCBBUILDSERVICE_PATH=$S"; then echo "GG_SWBENV_MEDIU=PASS"; else echo "GG_SWBENV_MEDIU=FAIL"; fi
rm -f /tmp/gg-swbenv-watch.txt; touch /tmp/gg-swbenv-t0
nohup bash -c 'end=$(( $(date +%s)+420 )); while [ $(date +%s) -lt $end ]; do ps -axo pid=,command= | grep -E "SWBBuildService" | grep -v grep | while read -r q c; do echo "$(date +%T) $q $c"; done; sleep 0.5; done' > /tmp/gg-swbenv-watch.txt 2>&1 </dev/null &
echo "urmăresc serviciul de build (pid $!)"; echo "$!" > /tmp/gg-swbenv-watch.pid
EOF

read -r -d '' R_CHECK <<'EOF'
kill "$(cat /tmp/gg-swbenv-watch.pid 2>/dev/null)" 2>/dev/null; sleep 1
echo "procese ale serviciului de build văzute în timpul ⌘B:"
awk '{ $1=""; print }' /tmp/gg-swbenv-watch.txt | sort | uniq -c | sort -rn | head -6 | cut -c1-240 | sed 's/^/  /'
if grep -qF "$S" /tmp/gg-swbenv-watch.txt; then echo "GG_SWBENV_SERVICIU=PASS (serviciul nativ Intel a rulat la ⌘B)"; else echo "GG_SWBENV_SERVICIU=FAIL (serviciul nativ nu a fost văzut)"; fi
grep -v -F "$S" /tmp/gg-swbenv-watch.txt | grep -q 'Xcode-27.2.app.*SWBBuildService' && echo "  ATENȚIE: a rulat și serviciul propriu din Xcode-27.2 (arm64 prin HAO)"
nc=0; for f in $(find "$HOME/Library/Logs/DiagnosticReports" -maxdepth 1 -name '*.ips' -newer /tmp/gg-swbenv-t0 2>/dev/null); do
  if grep -a -q '"coalitionName" : "ro.goldengate.xcode-single"' "$f"; then nc=$((nc+1)); echo "  crash în coaliția Xcode: $(basename "$f"): $(grep -a -m3 -o '"symbol" *: *"[^"]*"' "$f" | sed 's/"symbol" *: *//' | tr '\n' ' ' | cut -c1-200)"; fi; done
[ "$nc" = 0 ] && echo "GG_SWBENV_CRASH=PASS (0 crash-uri în coaliția Xcode de la redeschidere)" || echo "GG_SWBENV_CRASH=FAIL ($nc crash-uri)"
P=$(ls -t "$HOME"/Library/Developer/Xcode/DerivedData/*/Build/Products/Debug/* 2>/dev/null | head -1)
if [ -n "$P" ] && [ -f "$P" ] && [ "$P" -nt /tmp/gg-swbenv-t0 ]; then
  echo "produs nou: $P ($(file -b "$P" | cut -c1-70))"; o=$(perl -e 'alarm 30; exec @ARGV' "$P" 2>&1 | head -3); echo "  rulat: $o"
  [ -n "$o" ] && echo "GG_SWBENV_PRODUS=PASS" || echo "GG_SWBENV_PRODUS=FAIL (nu a scris nimic)"
else echo "GG_SWBENV_PRODUS=FAIL (niciun produs Debug nou de la redeschidere)"; fi
rm -f /tmp/gg-swbenv-watch.txt /tmp/gg-swbenv-watch.pid /tmp/gg-swbenv-t0
EOF

read -r -d '' R_ROLLBACK <<'EOF'
launchctl bootout "gui/$UIDN/$LBL" >/dev/null 2>&1 && echo "agentul oprit din sesiunea grafică" || echo "agentul nu era încărcat"
if [ -f "$PL" ]; then mkdir -p "$BK" && mv "$PL" "$BK/" && echo "agentul mutat în $BK"; else echo "agentul nu există în $LA"; fi
echo "GG_SWBENV_ROLLBACK=PASS (variabilele rămân în sesiunea grafică curentă până la logout sau repornire; după aceea Xcode revine la serviciul propriu)"
EOF

{
echo "GG_XCODE_SWBENV_R1 $MOD start $(date '+%F %T')"
"${SSH[@]}" true 2>/dev/null || { echo "STOP: MacBook-ul nu răspunde prin SSH"; exit 1; }
if [ "$MOD" = rollback ]; then
  rr "$COMMON
$R_ROLLBACK"
else
  say "1 agentul de login (doar pe Data, contul gg)"
  o=$(rr "$COMMON
$R_INSTALL"); printf '%s\n' "$o"
  if printf '%s\n' "$o" | grep -q 'GG_SWBENV_AGENT=AMANAT'; then
    echo "GG_SWBENV=AMANAT: agentul e instalat și pornește la următoarea pornire a MacBook-ului (după R4); ⌘B se verifică atunci, cu același script."
    ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1; exit 0
  fi
  printf '%s\n' "$o" | grep -q 'GG_SWBENV_AGENT=PASS' || { echo "GG_SWBENV=FAIL la instalarea agentului; nimic altceva schimbat. Rollback: --rollback"; exit 1; }
  echo
  say "2 Pe MacBook: salvează și închide Xcode cu ⌘Q (dacă e deschis)."
  say "  Apoi deschide Xcode din Applications (sau din Dock) și deschide proiectul de test (Untitled Project, schema MyTool, My Mac)."
  say "  NU apăsa încă ⌘B."
  read -r -p ">>> Când proiectul e deschis, apasă Enter aici: " _ </dev/tty
  o=$(rr "$COMMON
$R_ENV"); printf '%s\n' "$o"
  if ! printf '%s\n' "$o" | grep -q 'GG_SWBENV_MEDIU=PASS'; then
    echo "GG_SWBENV=FAIL Xcode redeschis nu are serviciul nativ în mediu (lansatorul nu l-a transmis sau Xcode nu a fost închis complet)."
    echo "Agentul rămâne instalat (inofensiv). Rollback: bash ~/Desktop/Golden/GG-R4/GG-XCODE-SWBENV-R1.command --rollback"
    rr "$COMMON
$R_CHECK" >/dev/null; exit 1
  fi
  echo
  say "3 Acum apasă ⌘B în Xcode și așteaptă rezultatul (prima dată poate dura câteva minute)."
  read -r -p ">>> Rezultatul? o = Build Succeeded, x = eroare (scrie după x primul rând al erorii), apoi Enter: " ANS </dev/tty
  echo "răspuns Alex: ${ANS:-gol}"
  o=$(rr "$COMMON
$R_CHECK"); printf '%s\n' "$o"
  n=$(printf '%s\n' "$o" | grep -c '^GG_SWBENV_[A-Z]*=PASS')
  case "$ANS" in o*|O*) a=1;; *) a=0;; esac
  echo
  if [ "$a" = 1 ] && [ "$n" -ge 3 ]; then echo "GG_SWBENV=PASS (⌘B din Xcode deschis normal: Build Succeeded, serviciul nativ Intel, 0 crash-uri, produsul rulează)"
  else echo "GG_SWBENV=FAIL (Alex: ${ANS:-gol}; verificări PASS: $n din 3). Agentul rămâne; rollback: --rollback"; fi
fi
ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1
echo "GG_XCODE_SWBENV_R1_END $(date '+%F %T')"
} 2>&1 | tee "$OUT"
echo; echo "Raport: $OUT"; echo "Spune-mi „Gata”."

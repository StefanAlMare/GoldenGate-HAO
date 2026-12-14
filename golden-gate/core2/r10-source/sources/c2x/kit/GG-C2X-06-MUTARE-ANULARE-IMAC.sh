#!/bin/bash
# GG-C2X-06 (= GG-C2-82, portat pe C2N-B: known_hosts C2N-B, rapoarte C2X) · CORE2 · GG-Xcode-Mutare r1 portat (lecția L-C2-XC-1, sursa MBP91 a3b2eb80, 10.12.2026) — GG-XCODE-REAL-LOCATION r1: Xcode-ul real iese din Aplicații, ca lista „Aplicații” din Dock
# să arate un singur Xcode (lansatorul GoldenGate). Regulă generală pentru orice Mac Golden Gate cu lansatorul Xcode:
#   Xcode-ul real (com.apple.dt.Xcode, doar-arm64 + felia LS) stă în ~/Library/Application Support/GoldenGate/Xcode-Real/,
#   lângă proiecția Xcode-Locations (care, deși e tot un pachet com.apple.dt.Xcode, nu apare în lista Aplicații).
# Ce face pe P5Q în GOLDEN (rulat de pe iMac, o parolă SSH) (fără sudo, totul în contul tău, nimic din macOS/OCLP/PSP/EFI):
#   1 verifică: Xcode și serviciul de build nu rulează; caută TOATE trimiterile la /Applications/Xcode-27.2.app în lansator,
#     în proiecția Xcode-Locations, în ~/Developer/GoldenGateToolchain și în agenții de login. Se oprește dacă o trimitere
#     ACTIVĂ e într-un binar (nu se poate actualiza fără resemnare).
#   2 mută /Applications/Xcode-27.2.app → ~/Library/Application Support/GoldenGate/Xcode-Real/Xcode-27.2.app (același volum:
#     redenumire instantanee, nimic copiat, nimic șters);
#   3 reîndreaptă legăturile simbolice (proiecția are 18) spre noul loc și actualizează fișierele text active (cu copie .gg-bak);
#   4 LaunchServices: scoate vechiul loc, înregistrează noul loc;
#   5 verifică: toate legăturile se rezolvă, xcodebuild -version = Xcode 27.2 prin proiecție.
# Jurnal pentru anulare: ~/Library/Application Support/GoldenGate/Xcode-Real/mutare-<ora>.tsv.
# ANULARE: GG-C2-82-XCODE-MUTARE-ANULARE-IMAC.sh (pune totul înapoi exact, din jurnal).
# După: deschide Xcode din Dock și fă ⌘B pe proiectul Command Line Tool.
# Linia finală: GG_XCODE_MUTARE=PASS|FAIL|STOP (mod aplica) sau GG_XCODE_ANULARE=… (mod anuleaza).
set -u
MODE=aplica
case "$(basename "$0")" in *Anulare*|*ANULARE*) MODE=anuleaza;; esac
G="$HOME/Desktop/Golden"; R="$G/GG-CORE2/C2X"; S=$(date +%Y%m%d-%H%M%S); D="$R/rapoarte/Xcode-Mutare-$MODE-$S"; mkdir -p "$D" || exit 1
T=gg-user@192.0.2.10
exec > >(tee "$D/raport.txt") 2>&1
echo "GG-C2-82 Xcode-Mutare r1 (CORE2, P5Q) mod=$MODE start $(date '+%F %T')"
CPX=$(mktemp -u /tmp/gg-c2-82.XXXXXX); trap 'ssh -o ControlPath="$CPX" -O exit $T >/dev/null 2>&1' EXIT
SSH=(ssh -o ControlMaster=auto -o ControlPath="$CPX" -o ControlPersist=30m -o ConnectTimeout=30 -o ServerAliveInterval=15 -o UpdateHostKeys=no -o UserKnownHostsFile=$HOME/.ssh/known_hosts_gg_c2nb_p5q -o StrictHostKeyChecking=accept-new "$T")
[ "$("${SSH[@]}" 'sw_vers -buildVersion' 2>/dev/null)" = 26B131 ] || { echo "GG_XCODE_MUTARE=STOP (P5Q nu e în Golden)"; exit 1; }
perl -e 'alarm 1200; exec @ARGV' "${SSH[@]}" "bash -s $MODE" <<'REMOTE'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
MODE=$1
OLD=/Applications/Xcode-27.2.app
GGD="$HOME/Library/Application Support/GoldenGate"; NEWD="$GGD/Xcode-Real"; NEW="$NEWD/Xcode-27.2.app"
LAU=/Applications/Xcode.app; TC="$HOME/Developer/GoldenGateToolchain"; LA="$HOME/Library/LaunchAgents"
LSR=/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister
PASS=0; FAIL=0
ok(){ PASS=$((PASS+1)); echo "  PASS  $*"; }; ko(){ FAIL=$((FAIL+1)); echo "  FAIL  $*"; }
fin(){ echo "REZULTAT: PASS=$PASS FAIL=$FAIL"; echo "$1"; exit 0; }
busy=$(ps -axo pid,command | grep -E 'Xcode-27\.2\.app/|Xcode-Real/|Xcode-Locations/.*/MacOS/|GoldenGateStart|SWBBuildService|xcodebuild' | grep -v -E 'grep|bash -s' | cut -c1-140)
[ -z "$busy" ] || { echo "$busy" | sed 's/^/    rulează: /'; fin "GG_XCODE_MUTARE=STOP (închide Xcode cu ⌘Q și rulează din nou)"; }
# serviciul de build activ: directorul binarului din agentul de login
ACT=$(plutil -extract ProgramArguments.3 raw "$LA/ro.goldengate.xcode-swbservice.plist" 2>/dev/null); ACTD=$(dirname "${ACT:-/nonexistent}")
verifica_legaturi(){ local bad=0; while IFS= read -r l; do [ -e "$l" ] || { echo "    ruptă: $l -> $(readlink "$l")"; bad=$((bad+1)); }; done < <(find "$GGD/Xcode-Locations"/v1-* -type l 2>/dev/null); echo $bad; }

if [ "$MODE" = anuleaza ]; then
  echo "=== ANULARE"
  J=$(ls -t "$NEWD"/mutare-*.tsv 2>/dev/null | head -1); [ -n "$J" ] || fin "GG_XCODE_ANULARE=STOP (niciun jurnal de mutare în $NEWD)"
  [ -d "$NEW" ] && [ ! -e "$OLD" ] || fin "GG_XCODE_ANULARE=STOP (starea nu e cea de după mutare: $NEW lipsește sau $OLD există)"
  "$LSR" -u "$NEW" >/dev/null 2>&1
  mv "$NEW" "$OLD" && ok "Xcode-ul real înapoi în $OLD" || fin "GG_XCODE_ANULARE=FAIL (mutarea înapoi)"
  chflags hidden "$OLD"
  n=0; while IFS=$'\t' read -r kind path old; do
    case $kind in L) ln -sfh "$old" "$path" && n=$((n+1));; F) [ -f "$path.gg-bak" ] && mv -f "$path.gg-bak" "$path" && n=$((n+1));; esac
  done < "$J"
  ok "$n legături/fișiere puse înapoi din $(basename "$J")"
  "$LSR" -f "$OLD" >/dev/null 2>&1
  b=$(verifica_legaturi); [ "$b" = 0 ] && ok "toate legăturile proiecției se rezolvă" || ko "$b legături rupte"
  mv "$J" "$J.anulat"
  fin "GG_XCODE_ANULARE=$([ $FAIL = 0 ] && echo PASS || echo FAIL)"
fi

echo "=== 1: verificare"
[ -d "$OLD/Contents/MacOS" ] || fin "GG_XCODE_MUTARE=STOP ($OLD nu există — deja mutat? vezi $NEWD)"
[ ! -e "$NEW" ] || fin "GG_XCODE_MUTARE=STOP ($NEW există deja)"
[ "$(defaults read "$OLD/Contents/Info" CFBundleIdentifier 2>/dev/null)" = com.apple.dt.Xcode ] && ok "$OLD = com.apple.dt.Xcode $(defaults read "$OLD/Contents/Info" CFBundleShortVersionString 2>/dev/null)" || fin "GG_XCODE_MUTARE=STOP ($OLD nu e Xcode-ul real)"
[ "$(stat -f %d "$OLD")" = "$(stat -f %d "$GGD")" ] && ok "același volum: mutarea e o redenumire" || fin "GG_XCODE_MUTARE=STOP (volume diferite: mutarea ar copia 2,7 GB)"
ROOTS=("$LAU" "$GGD/Xcode-Locations" "$TC" "$LA")
find "${ROOTS[@]}" -type l -lname "$OLD*" 2>/dev/null > /tmp/gg-xm-l.txt
echo "  legături simbolice spre $OLD: $(wc -l < /tmp/gg-xm-l.txt | tr -d ' ')"
: > /tmp/gg-xm-f.txt; stopbin=0
while IFS= read -r f; do
  case "$f" in *.log|*.txt|*.pcm|*/Sessions/*|*/Tests/*|*Compilare.json|*.gg-bak) continue;; esac
  act=0; case "$f" in "$LAU"/*|"$GGD/Xcode-Locations"/v1-*|"$ACTD"/*|"$LA"/*) act=1;; esac
  if file -b "$f" | grep -q -E 'Mach-O|data'; then
    if [ $act = 1 ]; then echo "    BINAR ACTIV cu calea veche: $f"; stopbin=1; else echo "    INFO binar istoric (neactiv, lăsat): $f"; fi
  elif [ $act = 1 ]; then echo "$f" >> /tmp/gg-xm-f.txt; echo "    text activ de actualizat: $f"
  else echo "    INFO text istoric (neactiv, lăsat): $f"; fi
done < <(grep -r -l -a -F "$OLD" "${ROOTS[@]}" 2>/dev/null)
[ $stopbin = 0 ] || fin "GG_XCODE_MUTARE=STOP (un binar activ conține calea veche; nimic nu a fost mutat)"
ok "nicio trimitere activă în binare; $(wc -l < /tmp/gg-xm-f.txt | tr -d ' ') fișiere text active de actualizat"

echo "=== 2: mutare"
mkdir -p "$NEWD" && J="$NEWD/mutare-$(date +%Y%m%d-%H%M%S).tsv" && : > "$J" || fin "GG_XCODE_MUTARE=FAIL (dosarul $NEWD)"
"$LSR" -u "$OLD" >/dev/null 2>&1
mv "$OLD" "$NEW" && ok "mutat: $OLD → $NEW" || fin "GG_XCODE_MUTARE=FAIL (mutarea; nimic altceva schimbat)"

echo "=== 3: legături și fișiere"
n=0; while IFS= read -r l; do t=$(readlink "$l"); nt="$NEW${t#$OLD}"
  printf 'L\t%s\t%s\n' "$l" "$t" >> "$J"; ln -sfh "$nt" "$l" && n=$((n+1)); done < /tmp/gg-xm-l.txt
ok "$n legături reîndreptate spre $NEW"
n=0; while IFS= read -r f; do cp -p "$f" "$f.gg-bak" && printf 'F\t%s\t-\n' "$f" >> "$J" && \
  perl -0777 -pi -e 'BEGIN{($o,$n)=splice(@ARGV,0,2)} s/\Q$o\E/$n/g' "$OLD" "$NEW" "$f" && n=$((n+1))
done < /tmp/gg-xm-f.txt
ok "$n fișiere text actualizate (copii .gg-bak)"

echo "=== 4: LaunchServices"
"$LSR" -f "$NEW" >/dev/null 2>&1 && ok "noul loc înregistrat" || ko "lsregister pe noul loc"
"$LSR" -dump 2>/dev/null | grep -q "path: *$OLD " && ko "LaunchServices mai are vechiul loc" || ok "vechiul loc scos din LaunchServices"

echo "=== 5: verificare după"
b=$(verifica_legaturi); [ "$b" = 0 ] && ok "toate legăturile proiecției se rezolvă" || ko "$b legături rupte"
V=$(ls -d "$GGD/Xcode-Locations"/v1-*/Xcode.app 2>/dev/null | head -1)
xv=$(perl -e 'alarm 300; exec @ARGV' env DEVELOPER_DIR="$V/Contents/Developer" "$V/Contents/Developer/usr/bin/xcodebuild" -version 2>&1 | head -1)
case "$xv" in "Xcode 27.2"*) ok "xcodebuild -version prin proiecție: $xv";; *) ko "xcodebuild -version prin proiecție: ${xv:-nimic}";; esac
[ -e "$OLD" ] && ko "$OLD încă există" || ok "/Applications are acum un singur Xcode (lansatorul)"
echo "  jurnal pentru anulare: $J"
fin "GG_XCODE_MUTARE=$([ $FAIL = 0 ] && echo PASS || echo FAIL)"
REMOTE
echo "dosar: $D"

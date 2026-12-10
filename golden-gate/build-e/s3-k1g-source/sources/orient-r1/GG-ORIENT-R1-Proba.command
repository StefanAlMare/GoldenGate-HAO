#!/bin/bash
# GG-ORIENT-R1-Proba — orientarea icoanelor din bară și a sliderelor: ce se schimbă când bara de meniu e repornită.
# Rulează pe iMac, citește pe MacBook prin SSH. DOAR CITIRE: nu instalează, nu închide nimic, nu scrie preferințe, fără sudo.
# Repornirea barei o faci TU, pe MacBook, cum faci de obicei (scriptul doar observă înainte și după).
#   etapa A (≤3 min)   starea acum (inversat): procese bară (pid, ora pornirii, unități HAO încărcate, mediu HAO_*),
#                      preferințe de direcție/limbă, poziții preferate ale icoanelor, jurnalul primelor 120 s ale ControlCenter
#   tu                 repornești bara pe MacBook, spui ce s-a corectat
#   etapa B (≤3 min)   aceeași citire după repornire
#   comparație         ce proces s-a schimbat, ce unități/preferințe/poziții diferă între A și B; ZERO LEFTOVERS pe MacBook
set -u
TARGET="${1:-<user>@<lan-ip>}"
D="$HOME/Desktop/Golden/GG-ORIENT-R1/rapoarte"; mkdir -p "$D"
STAMP=$(date +%Y%m%d-%H%M%S); OUT="$D/Orient-R1-$STAMP.txt"; EVD="$D/Dovezi-Orient-R1-$STAMP"; mkdir -p "$EVD"
CP="/tmp/gg-orient1-%C"
SSH=(ssh -o ConnectTimeout=30 -o ServerAliveInterval=30 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=30m "$TARGET")

read -r -d '' REMOTE <<'EOF'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
E="$1"; W="/tmp/gg-orient1-$E"; rm -rf "$W"; mkdir -p "$W"; cd "$W" || exit 1
t(){ perl -e 'my $s=shift; my $p=fork; if(!$p){setpgrp(0,0); exec @ARGV or exit 127} $SIG{ALRM}=sub{kill "KILL",-$p; exit 124}; alarm $s; waitpid $p,0; my $r=$?; exit(($r & 127) ? 128+($r & 127) : $r>>8)' "$@"; }
S="$W/rezumat.txt"; exec > >(tee "$S") 2>&1
echo "VIATA_ORIENT1 etapa $E $(date '+%F %T') pe $(hostname -s), macOS $(sw_vers -productVersion) $(sw_vers -buildVersion)"
echo "boot: $(sysctl -n kern.boottime | sed 's/.*} *//'); uptime: $(uptime | sed 's/.*up/up/;s/, *[0-9]* user.*//')"
echo "snapshot: $(t 20 diskutil info / 2>/dev/null | awk -F': *' '/Snapshot UUID/{print $2; exit}')"
echo
echo "== procesele barei"
for P in ControlCenter SystemUIServer MenuBarAgent TextInputMenuAgent WeatherMenu Dock WindowServer loginwindow; do
  ps_=$(pgrep -x "$P"); [ -z "$ps_" ] && { echo "PROC $P: nu rulează"; continue; }
  for p in $ps_; do
    echo "PROC $P pid=$p pornit=$(ps -o lstart= -p $p | tr -s ' ') durată=$(ps -o etime= -p $p | tr -d ' ')"
    [ "$P" = WindowServer ] || [ "$P" = loginwindow ] && continue
    t 30 lsof -p "$p" 2>/dev/null > "lsof-$P.txt"
    echo "  HAO: libexec/hao=$(grep -c '/usr/libexec/hao' lsof-$P.txt) lib/hao=$(grep -c '/usr/lib/hao/' lsof-$P.txt) | if/: $(grep -o '/usr/lib/hao/if/[^ ]*' lsof-$P.txt | sed 's#.*/##' | sort -u | tr '\n' ' ')"
    grep -o '/usr/lib/hao/if/[^ ]*' "lsof-$P.txt" | sed 's#.*/##' | sort -u > "if-$P.txt"
    ps eww -o command= -p "$p" 2>/dev/null | tr ' ' '\n' | grep -E '^(HAO_|DYLD_|LANG=|LC_|__CF|AppleLanguages)' | sort > "env-$P.txt"
    echo "  mediu: $(tr '\n' ' ' < env-$P.txt | cut -c1-300)"
  done
done
echo
echo "== preferințe de direcție și limbă"
for k in AppleLanguages AppleLocale AppleTextDirection NSForceRightToLeftWritingDirection NSForceLeftToRightWritingDirection AppleInterfaceStyle; do
  echo "  -g $k = $(defaults read -g $k 2>&1 | tr -s ' \n' ' ' | cut -c1-120)"
done
for d in com.apple.controlcenter com.apple.systemuiserver com.apple.MenuBarAgent com.apple.Spotlight com.apple.TextInputMenuAgent; do
  defaults read "$d" > "def-$d.txt" 2>&1; defaults -currentHost read "$d" > "defhost-$d.txt" 2>&1
  echo "  $d: chei RTL/direcție=$(cat def-$d.txt defhost-$d.txt | grep -ciE 'RightToLeft|TextDirection|LayoutDirection')"
  cat "def-$d.txt" "defhost-$d.txt" | grep -E 'NSStatusItem (Preferred Position|Visible)' | sed 's/^ */    /'
done
echo
echo "== pozițiile icoanelor văzute de Accesibilitate (poate fi refuzat prin SSH)"
for P in ControlCenter SystemUIServer; do
  r=$(t 20 osascript -e "tell application \"System Events\" to tell process \"$P\" to get {description, position} of every menu bar item of menu bar 1" 2>&1 | cut -c1-600)
  echo "  $P: ${r:-gol}"
done
echo
echo "== jurnalul primelor 120 s ale ControlCenter și MenuBarAgent"
for P in ControlCenter MenuBarAgent; do
  p=$(pgrep -x $P | head -1); [ -z "$p" ] && continue
  ls_=$(ps -o lstart= -p $p | tr -s ' '); st=$(date -j -f "%a %b %d %T %Y" "$ls_" "+%Y-%m-%d %H:%M:%S" 2>/dev/null)
  en=$(date -j -v+120S -f "%a %b %d %T %Y" "$ls_" "+%Y-%m-%d %H:%M:%S" 2>/dev/null)
  [ -z "$st" ] && { echo "  $P: nu pot citi ora pornirii"; continue; }
  t 90 log show --style compact --start "$st" --end "$en" --predicate "processID == $p" > "log-$P.txt" 2>&1
  echo "  $P ($st → +120 s): $(wc -l < log-$P.txt | tr -d ' ') linii; direcție/RTL: $(grep -ciE 'direction|righttoleft|RTL|mirror' log-$P.txt); HAO refuz/eroare: $(grep -ciE 'hao.*(refus|reject|not loaded|error)' log-$P.txt)"
  grep -iE 'direction|righttoleft|RTL|mirror|hao.*(refus|reject|not loaded)' "log-$P.txt" | head -12 | cut -c1-220 | sed 's/^/    /'
done
echo
echo "== crash-uri ultimele 24 h (bară)"
find "$HOME/Library/Logs/DiagnosticReports" -maxdepth 1 -mtime -1 \( -name '*ControlCenter*' -o -name '*MenuBarAgent*' -o -name '*SystemUIServer*' -o -name '*WeatherMenu*' \) -exec ls -lT {} \; 2>/dev/null | awk '{print "  "$6" "$7" "$8" "$NF}' | sed 's#.*/##;s/^/  /' | head -20
echo "GG_ORIENT1_ETAPA_SFARSIT $E"
exec >&- 2>&-; sleep 1
cd /tmp && tar czf "/tmp/gg-orient1-$E.tgz" "gg-orient1-$E" 2>/dev/null
EOF

ask(){ printf '\a\n>>> %s\n>>> răspuns (apoi Enter): ' "$1"; afplay /System/Library/Sounds/Glass.aiff >/dev/null 2>&1 & A=""; read -r A </dev/tty; echo "[$(date +%T)] răspuns Alex: ${A:-gol}"; }
etapa(){ echo; echo "[$(date +%T)] === etapa $1 (citire pe MacBook, ≤3 min)"
  "${SSH[@]}" "/bin/bash -c $(printf %q "$REMOTE") gg-orient1 $1" </dev/null 2>&1 | while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done
  scp -q -o ControlPath="$CP" "$TARGET:/tmp/gg-orient1-$1.tgz" "$EVD/" 2>/dev/null && tar xzf "$EVD/gg-orient1-$1.tgz" -C "$EVD" 2>/dev/null \
    && echo "[$(date +%T)] dovezi etapa $1 copiate" || echo "[$(date +%T)] ATENȚIE: dovezile etapei $1 nu au putut fi copiate"
  "${SSH[@]}" "rm -rf /tmp/gg-orient1-$1 /tmp/gg-orient1-$1.tgz" </dev/null 2>/dev/null; }

{
echo "[$(date +%T)] GG-ORIENT-R1-Proba → $TARGET (doar citire)"
"${SSH[@]}" 'echo VIATA_SSH' </dev/null 2>&1 | grep -q VIATA_SSH || { echo "[$(date +%T)] STOP: MacBook-ul nu răspunde prin SSH ($TARGET)"; exit 1; }
echo "[$(date +%T)] test de viață trecut"
etapa A
ask "Pe MacBook, ACUM (înainte de repornire): icoane bară, slidere Control Center, bara FN (luminozitate/volum). Scrie c=corect sau i=inversat pentru fiecare, în ordine (ex: i i i)"
ask "Pe MacBook, repornește bara de meniu EXACT cum faci de obicei. Așteaptă 20 s. Scrie ce ai închis și cum (ex: Monitor activitate, ControlCenter)"
etapa B
ask "Pe MacBook, DUPĂ repornire: icoane bară, slidere Control Center, bara FN. c sau i pentru fiecare, în ordine (ex: c c i)"
echo; echo "[$(date +%T)] === comparație A → B"
for P in ControlCenter SystemUIServer MenuBarAgent TextInputMenuAgent WeatherMenu Dock; do
  a=$(grep "^PROC $P " "$EVD/gg-orient1-A/rezumat.txt" 2>/dev/null | sed 's/ durată=.*//'); b=$(grep "^PROC $P " "$EVD/gg-orient1-B/rezumat.txt" 2>/dev/null | sed 's/ durată=.*//')
  [ "$a" = "$b" ] && echo "  $P: același proces" || echo "  $P: SCHIMBAT  A: ${a#PROC $P } | B: ${b#PROC $P }"
  for f in if env; do
    diff -q "$EVD/gg-orient1-A/$f-$P.txt" "$EVD/gg-orient1-B/$f-$P.txt" >/dev/null 2>&1 || { [ -f "$EVD/gg-orient1-A/$f-$P.txt" ] && echo "    $f diferă:"; diff "$EVD/gg-orient1-A/$f-$P.txt" "$EVD/gg-orient1-B/$f-$P.txt" 2>/dev/null | grep '^[<>]' | head -20 | sed 's/^/      /'; }
  done
done
for f in "$EVD"/gg-orient1-A/def*.txt; do b="$EVD/gg-orient1-B/$(basename "$f")"
  diff -q "$f" "$b" >/dev/null 2>&1 || { echo "  preferințe diferite: $(basename "$f")"; diff "$f" "$b" | grep '^[<>]' | head -20 | sed 's/^/      /'; }
done
echo "  (fără linii „diferă”/„diferite” = preferințele, unitățile și mediul sunt identice între A și B)"
echo; echo "[$(date +%T)] curățare MacBook: $("${SSH[@]}" 'ls -d /tmp/gg-orient1* 2>/dev/null || echo ZERO LEFTOVERS' </dev/null 2>&1)"
ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1
echo "GG_ORIENT1_END $(date '+%F %T')"
} 2>&1 | tee "$OUT"
echo; echo "Raport: $OUT"; echo "Dovezi: $EVD"; echo "Spune-mi „Gata”."

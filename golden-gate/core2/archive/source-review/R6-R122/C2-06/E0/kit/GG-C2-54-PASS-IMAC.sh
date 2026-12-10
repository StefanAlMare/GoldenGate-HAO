#!/bin/bash
# GG-C2-54-PASS-IMAC · CORE2 · ISS-054 · criteriile PASS din GG-C2-METAL-PRECOMPILE-R1 §7, automat (Alex nu e lângă P5Q). Fără sudo, ~4 min.
# Safari: Google + Wikipedia + Apple (titlul paginii = pagina s-a încărcat), închidere, redeschidere; Setări deschise și închise; desktop.
# Măsoară: GPU unresponsive, compilări cerute de procesul GPU, rapoarte noi de cădere/blocaj, capturi de ecran (aduse pe iMac).
set -u; T=OWNER@HOST; K=$(cd "$(dirname "$0")" && pwd); R=$(cd "$K/.." && pwd)/rapoarte; st=$(date +%Y%m%d-%H%M%S); W=$R/pass54-$st; mkdir -p "$W"
CP=$(mktemp -u /tmp/gg-c2-ssh.XXXXXX); O=(-o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=20m -o ServerAliveInterval=30 -o UserKnownHostsFile=$HOME/.ssh/known_hosts_gg_golden_p5q)
fin(){ ssh "${O[@]}" -O exit $T >/dev/null 2>&1; rm -f "$CP"; }; trap fin EXIT
{
ssh "${O[@]}" $T 'bash -s' <<'G' 2>&1 | grep -v -E '^dyld'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin; D=~/GG-E0/c2-54; mkdir -p "$D"; S=$(date '+%Y-%m-%d %H:%M:%S'); M=$(mktemp); touch "$M"
NS="$(getconf DARWIN_USER_CACHE_DIR)com.apple.WebKit.GPU+com.apple.Safari/com.apple.WebKit.GPU/com.apple.metal"
echo "cache GPU Safari: $(find "$NS" -type f | xargs stat -f %z | awk '{s+=$1;n++} END{printf "%d fișiere %d KB", n, s/1024}')"
to(){ perl -e 'alarm shift; exec @ARGV' "$@"; }   # fără blocaj dacă macOS cere permisiunea Automation/înregistrare ecran
tit(){ to 10 osascript -e 'tell application "Safari" to get name of current tab of front window' 2>&1 | head -1; }
pg(){ open -a Safari "$1"; sleep $2; echo "  $1 → titlu: $(tit)"; }
for runda in 1 2; do echo "== Safari runda $runda ($( [ $runda = 1 ] && echo deschidere || echo redeschidere))"; pkill -x Safari; sleep 3
  open -a Safari https://www.google.com; sleep 20; to 5 osascript -e 'tell application "Safari" to activate' >/dev/null 2>&1; echo "  https://www.google.com → titlu: $(tit)"
  pg https://en.wikipedia.org/wiki/Main_Page 15; pg https://www.apple.com 15
  to 10 screencapture -x "$D/safari-$runda.png" 2>/dev/null; done
pkill -x Safari; sleep 2
echo "== Setări"; open -a "System Settings"; sleep 12; pgrep -x "System Settings" >/dev/null && echo "  Setări rulează" || echo "  Setări NU rulează"; to 10 screencapture -x "$D/setari.png" 2>/dev/null; pkill -x "System Settings"; sleep 2
to 10 screencapture -x "$D/desktop.png" 2>/dev/null
echo "== jurnal din interval"
echo "  GPU unresponsive: $(log show --start "$S" --style compact --predicate 'process == "Safari" AND eventMessage CONTAINS "unresponsive"' 2>/dev/null | grep -c unresponsive)"
echo "  compilări cerute de procesul GPU: $(log show --start "$S" --style compact --info --predicate 'process == "MTLCompilerService" AND eventMessage CONTAINS "WebKit_GPU" AND eventMessage CONTAINS "BEGIN"' 2>/dev/null | grep -c BEGIN)"
log show --start "$S" --style compact --info --predicate 'subsystem == "ro.goldengate.pipeline"' 2>/dev/null | grep -E 'GG_PCAP [0-9]+ (BEGIN|END)' > "$D/p.txt"
echo "  pipeline-uri GPU: BEGIN $(grep -c BEGIN "$D/p.txt") END $(grep -c ' END ' "$D/p.txt"); cel mai lent: $(grep -o 'END ok=[01] ms=[0-9]*' "$D/p.txt" | sort -t= -k3 -n | tail -1)"
echo "  rapoarte noi de cădere/blocaj: $(find ~/Library/Logs/DiagnosticReports /Library/Logs/DiagnosticReports -newer "$M" -type f 2>/dev/null | sed 's|.*/||' | tr '\n' ' ')"
rm -f "$M" "$D/p.txt"; ls "$D"
G
scp -q "${O[@]}" "$T:GG-E0/c2-54/*.png" "$W/" 2>/dev/null; ssh "${O[@]}" $T 'rm -rf "$HOME/GG-E0/c2-54"'; echo "capturi aduse: $(ls "$W"/*.png 2>/dev/null | wc -l)"
} 2>&1 | tee "$W/raport.txt"
echo "raport: $W/raport.txt"; echo GG_C2_54_IMAC=GATA

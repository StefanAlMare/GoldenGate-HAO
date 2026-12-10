#!/bin/bash
# GG-FACETIME-R9b — DOAR CITIRE. Rulează pe iMac; pe MacBook doar lldb static și citirea rapoartelor de crash (fără root, fără atașare).
# pas 1  copiază (fără să le ruleze) GoldenGate-E-Cache-GPU.command, GoldenGate-E-CacheGPU-20261204-0132.json și
#        GoldenGate-E-Scheduler-HAO.command în Golden/GG-FACETIME-R1/provenienta-ingress/ (R9 a căutat numele fără cratimă).
# pas 2  Photo Booth: rapoartele WindowServer, cmio, PhotoBooth și ReportCrash din ultimele 24 h de pe MacBook: listă cu semnătura
#        (prepare_one_filter / VTableDisplay) și copie în rapoarte/PB-<timp>/ ca să le citesc eu.
set -u
G="$HOME/Desktop/Golden"; D="$G/GG-FACETIME-R1/rapoarte"; P="$G/GG-FACETIME-R1/provenienta-ingress"; mkdir -p "$D" "$P"; S=$(date +%Y%m%d-%H%M%S)
TARGET="${1:-<user>@<lan-ip>}"; OUT="$D/WindowServer-R9b-$S.txt"; 
SRC="$HOME/Documents/ChatGPT/Golden Gate"
SSHO=(-o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=8)
lim(){ perl -e 'alarm shift; exec @ARGV' "$@"; }
ts(){ while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done; }
WS=/System/Library/PrivateFrameworks/SkyLight.framework/Versions/A/Resources/WindowServer
flt(){ grep -v -E 'Python|python|sys\.|PYTHON|Traceback|NameError|File "<string>"|isolated|environment|user site|import site|program name|^ +./Applications|^ +\]|Consider setting|Could not find'; }
{
echo "GG_FACETIME_R9b start $(date '+%F %T') țintă $TARGET"
echo "=== pas 1: scripturile care au instalat ingress-ul"
for n in GoldenGate-E-Cache-GPU.command GoldenGate-E-CacheGPU-20261204-0132.json GoldenGate-E-Scheduler-HAO.command; do
  if [ -f "$SRC/$n" ]; then cp -p "$SRC/$n" "$P/$n" && echo "  $n $(stat -f %z "$P/$n") B $(shasum -a 256 "$P/$n" | cut -c1-16)"
  else echo "  LIPSĂ: $SRC/$n"; fi
done
echo "=== pas 2: rapoartele de azi (Photo Booth, cmio, WindowServer)"; PB="$D/PB-$S"; mkdir -p "$PB"
lim 120 ssh "${SSHO[@]}" "$TARGET" '/bin/bash -c '"'"'for f in $(find /Library/Logs/DiagnosticReports "$HOME/Library/Logs/DiagnosticReports" -maxdepth 2 -name "WindowServer*" -mtime -1 2>/dev/null | sort); do s=$(grep -c -E "prepare_one_filter|VTableDisplay" "$f"); c=$(grep -c -i -E "Photo Booth|cmio|registerassistant" "$f"); echo "  $(basename "$f") $(wc -c <"$f")B prepare_one_filter=$s cmio/PhotoBooth=$c"; done; for f in $(find /Library/Logs/DiagnosticReports "$HOME/Library/Logs/DiagnosticReports" -maxdepth 2 -iname "*cmio*" -mtime -1 2>/dev/null | sort | tail -5); do echo "  $(basename "$f") $(wc -c <"$f")B"; done'"'"'' 2>&1
lim 150 ssh "${SSHO[@]}" "$TARGET" '/bin/bash -c '"'"'cd / && find Library/Logs/DiagnosticReports "${HOME#/}/Library/Logs/DiagnosticReports" -maxdepth 2 -mtime -1 \( -name "WindowServer*" -o -iname "*cmio*" -o -iname "*Photo*Booth*" -o -iname "*ReportCrash*" -o -iname "*registerassistant*" \) -size -8m 2>/dev/null | tar czf - -T - 2>/dev/null'"'"'' 2>/dev/null | tar xzf - -C "$PB" 2>/dev/null
echo "  copiate în $PB: $(find "$PB" -type f | wc -l | tr -d ' ') fișiere"
find "$PB" -type f | sed "s#$PB/#  #" | head -40
echo "GG_FACETIME_R9b gata $(date '+%F %T')"
} 2>&1 | ts | tee "$OUT"
echo; echo "Raport: $OUT"

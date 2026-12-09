#!/bin/bash
# GG-AIRDROP-R4b — DOAR CITIRE, ~20 s. Aduce pe iMac rapoartele de crash sharingd din ultimele 12 ore (R4 nu le-a adus:
# arhiva lui avea un nume de director greșit, 29 B). Nimic schimbat pe MacBook.
set -u
G="$HOME/Desktop/Golden"; D="$G/GG-AIRDROP-R1/rapoarte"; mkdir -p "$D"; S=$(date +%Y%m%d-%H%M%S); TGZ="$D/AIRDROP-R4b-$S-ips.tgz"
. "$G/GG-RETEA/gg-macbook.sh" || { echo "STOP: lipsește GG-RETEA/gg-macbook.sh"; exit 1; }
gg_mb_gaseste "${1:-}" || { echo "STOP: MacBook-ul nu a fost găsit în rețea"; exit 1; }
ssh -o ConnectTimeout=30 "${GG_MB_SSHID[@]}" "$GG_MB_TINTA" '/bin/bash -s' > "$TGZ" <<'REMOTE'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
cd /tmp && rm -rf gg-ad4b && mkdir gg-ad4b || exit 1
find /Library/Logs/DiagnosticReports "$HOME/Library/Logs/DiagnosticReports" -maxdepth 2 -name '*.ips' -newermt "$(date -v-12H '+%Y-%m-%d %H:%M')" 2>/dev/null \
  | grep -i -E 'sharingd|rapportd|AirDrop|ShareSheet|wifip2p' | while read -r f; do cp "$f" gg-ad4b/ 2>/dev/null; done
tar -czf - gg-ad4b; rm -rf /tmp/gg-ad4b
REMOTE
n=$(tar -tzf "$TGZ" 2>/dev/null | grep -c '\.ips$'); echo "rapoarte aduse: $n"; tar -tzf "$TGZ" 2>/dev/null | grep '\.ips$' | sed 's/^/  /'
echo; echo "Raport: $TGZ"

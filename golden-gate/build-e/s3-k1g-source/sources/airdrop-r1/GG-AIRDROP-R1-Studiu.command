#!/bin/bash
# GG-AIRDROP-R1 — DOAR CITIRE (fără sudo, nimic instalat, nimic oprit). GG-ISS-039 (nouă).
# Alex 07.12 ~19:20: Partajează → AirDrop → a ales un calculator → „Eșuat”, icoana clipește, dialogul nu se mai închide după OK.
# Aduce pe iMac: jurnalul BRUT (AirDrop/sharingd/AWDL/Bluetooth/UI de partajare) din fereastra încercării, rapoartele .ips
# de azi ale proceselor de partajare (cu ISS-036 = sharingd objc_retain(0x2)), procesele de partajare cu arhitectura lor
# (nativ x86_64 sau ARM prin HAO) și starea AWDL. O parolă SSH, ~3-5 minute.
set -u
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
G="$HOME/Desktop/Golden"; F="$G/GG-AIRDROP-R1"; D="$F/rapoarte"; mkdir -p "$D"; S=$(date +%Y%m%d-%H%M%S)
OUT="$D/AIRDROP-R1-$S.txt"; GZ="$D/AIRDROP-R1-$S-jurnal.txt.gz"; TGZ="$D/AIRDROP-R1-$S-dovezi.tgz"
TARGET="${1:-<user>@<lan-ip>}"; T0="${2:-2026-12-07 18:55:00}"
CP="/tmp/gg-ad1-$$"; SSHO=(-o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=20 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=1800)
ts(){ while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done; }
{
echo "GG_AIRDROP_R1 start $(date '+%F %T'); țintă $TARGET; jurnal de la $T0"

echo "##### 1. Starea proceselor de partajare și AWDL (MacBook)"
ssh "${SSHO[@]}" "$TARGET" '/bin/bash -s' <<'REMOTE'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
sw_vers | tr '\n' ' '; echo; uname -m
echo "=== procese de partajare / AirDrop / Continuity (pid, pornit la, cale):"
ps -axww -o pid=,lstart=,comm= | grep -i -E 'shar|airdrop|rapportd|nearbyd|wifip2pd|bluetoothd|sharingd|ShareSheet|QuickLook|Finder$' | grep -v grep | sed 's/^/  /'
echo "=== arhitectura executabilelor (x86_64 = nativ; doar arm64e = rulează prin HAO):"
ps -axww -o comm= | grep -i -E 'shar|airdrop|rapportd|nearbyd|wifip2pd|ShareSheet' | grep '^/' | sort -u | while read -r p; do
  printf '  %-40s %s\n' "$(basename "$p")" "$(lipo -archs "$p" 2>/dev/null || echo ?)"; done
for p in /usr/libexec/sharingd /usr/libexec/rapportd /usr/libexec/nearbyd; do printf '  %-40s %s\n' "$p" "$(lipo -archs "$p" 2>/dev/null)"; done
echo "=== interfețe AirDrop/BT:"
ifconfig awdl0 2>/dev/null | grep -E 'flags|status|ether' | sed 's/^/  /'
ifconfig llw0 2>/dev/null | grep -E 'flags|status' | sed 's/^/  llw0 /'
echo "  DiscoverableMode=$(defaults read com.apple.sharingd DiscoverableMode 2>/dev/null)"
echo "=== rapoarte .ips de azi ale proceselor de partajare (cele mai noi întâi):"
find /Library/Logs/DiagnosticReports "$HOME/Library/Logs/DiagnosticReports" -maxdepth 2 -name '*.ips' -newermt '2026-12-07 00:00' 2>/dev/null \
  | grep -i -E 'shar|airdrop|rapport|nearby|Finder|ShareSheet|QuickLook|bluetooth|wifip2p' | xargs ls -t 2>/dev/null | head -30 | while read -r f; do
  ex=$(grep -o -m1 '"type" *: *"EXC_[A-Z_]*"' "$f" | sed 's/.*"\(EXC_[A-Z_]*\)"/\1/'); sig=$(grep -o -m1 '"signal" *: *"[A-Z]*"' "$f" | sed 's/.*"\([A-Z]*\)"$/\1/')
  sy=$(grep -o -E '"symbol" *: *"[^"]+"' "$f" | head -6 | sed 's/.*: *"//; s/"$//' | tr '\n' '<' | cut -c1-200)
  echo "  $(stat -f '%Sm' -t '%H:%M:%S' "$f") $(basename "$f") $ex $sig | $sy"; done
mkdir -p /tmp/gg-ad1/ips
find /Library/Logs/DiagnosticReports "$HOME/Library/Logs/DiagnosticReports" -maxdepth 2 -name '*.ips' -newermt '2026-12-07 15:00' 2>/dev/null \
  | grep -i -E 'shar|airdrop|rapport|nearby|Finder|ShareSheet|QuickLook|wifip2p' | while read -r f; do cp "$f" /tmp/gg-ad1/ips/ 2>/dev/null; done
echo "  copiate pentru analiză: $(ls /tmp/gg-ad1/ips | wc -l | tr -d ' ') rapoarte"
REMOTE

echo "##### 2. Jurnalul brut al ferestrei (comprimat, pentru analiză completă)"
ssh "${SSHO[@]}" "$TARGET" "T0='$T0' /bin/bash -s" > "$GZ" <<'REMOTE'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
perl -e 'alarm shift; exec @ARGV' 280 /usr/bin/log show --start "$T0" --info --debug --style compact --predicate 'process IN {"sharingd","rapportd","nearbyd","wifip2pd","airportd","bluetoothd","Finder","ShareSheetUI","SharingUIService","AirDrop","AirDropUIAgent","QuickLookUIService","launchd","ReportCrash","osanalyticshelper","UserNotificationCenter"} OR subsystem BEGINSWITH "com.apple.sharing" OR composedMessage CONTAINS[c] "airdrop" OR composedMessage CONTAINS[c] "sharesheet"' 2>/dev/null | grep -v '^Timestamp' | gzip -c
REMOTE
echo "jurnal brut: $GZ ($(wc -c < "$GZ" | tr -d ' ') B, $(gzip -dc "$GZ" 2>/dev/null | wc -l | tr -d ' ') linii)"

echo "##### 3. Rapoartele .ips aduse pe iMac"
ssh "${SSHO[@]}" "$TARGET" 'tar -czf /tmp/gg-ad1.tgz -C /tmp gg-ad1 2>/dev/null; echo ok'
scp -o ControlPath="$CP" "$TARGET:/tmp/gg-ad1.tgz" "$TGZ" && echo "dovezi: $TGZ ($(wc -c < "$TGZ" | tr -d ' ') B)"
ssh "${SSHO[@]}" "$TARGET" 'rm -rf /tmp/gg-ad1 /tmp/gg-ad1.tgz'
ssh -o ControlPath="$CP" -O exit "$TARGET" 2>/dev/null
echo "GG_AIRDROP_R1 gata $(date '+%F %T')"
} 2>&1 | ts | tee "$OUT"
echo; echo "Raport: $OUT"

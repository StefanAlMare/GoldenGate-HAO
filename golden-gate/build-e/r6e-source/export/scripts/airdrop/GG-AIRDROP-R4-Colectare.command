#!/bin/bash
# GG-AIRDROP-R4 — DOAR CITIRE (fără sudo, nimic instalat, nimic oprit). GG-ISS-039 REDESCHIS.
# Alex 09.12 ~01:35, MacBook pe R6E (libhao GENRES-BARE r1 17cf46cb instalat în R6C): AirDrop → „Eșuat”, a doua încercare
# lasă fereastra AirDrop blocată (nici OK nu o închide). Aceeași colectare ca R1, plus: libhao activ, porniri sharingd, liniile hao:.
# Aduce pe iMac: jurnalul BRUT (AirDrop/sharingd/AWDL/Bluetooth/UI de partajare) din fereastra încercării, rapoartele .ips
# de azi ale proceselor de partajare (cu ISS-036 = sharingd objc_retain(0x2)), procesele de partajare cu arhitectura lor
# (nativ x86_64 sau ARM prin HAO) și starea AWDL. O parolă SSH, ~3-5 minute.
set -u
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
G="$HOME/Desktop/Golden"; F="$G/GG-AIRDROP-R1"; D="$F/rapoarte"; mkdir -p "$D"; S=$(date +%Y%m%d-%H%M%S)
OUT="$D/AIRDROP-R4-$S.txt"; GZ="$D/AIRDROP-R4-$S-jurnal.txt.gz"; TGZ="$D/AIRDROP-R4-$S-dovezi.tgz"
T0="$(date -v-90M '+%Y-%m-%d %H:%M:%S')"
. "$G/GG-RETEA/gg-macbook.sh" || { echo "STOP: lipsește GG-RETEA/gg-macbook.sh"; exit 1; }
gg_mb_gaseste "${1:-}" || { echo "STOP: MacBook-ul nu a fost găsit în rețea"; exit 1; }; TARGET="$GG_MB_TINTA"
CP="/tmp/gg-ad4-$$"; SSHO=(-o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=20 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=1800 "${GG_MB_SSHID[@]}")
ts(){ while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done; }
{
echo "GG_AIRDROP_R4 start $(date '+%F %T'); țintă $TARGET; jurnal de la $T0"

echo "##### 1. Starea proceselor de partajare și AWDL (MacBook)"
ssh "${SSHO[@]}" "$TARGET" '/bin/bash -s' <<'REMOTE'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
sw_vers | tr '\n' ' '; echo; uname -m
echo "snapshot: $(diskutil info / 2>/dev/null | awk -F': *' '/Snapshot UUID/{print $2; exit}'); pornit: $(sysctl -n kern.boottime | sed 's/.*} //')"
echo "libhao activ: $(shasum -a 256 /usr/lib/hao/libhao.dylib | cut -c1-16) (GENRES-BARE r1 = 17cf46cbffaea065); identitate $(shasum -a 256 /usr/lib/hao/libhao_identity.dylib | cut -c1-8)"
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
find /Library/Logs/DiagnosticReports "$HOME/Library/Logs/DiagnosticReports" -maxdepth 2 -name '*.ips' -newermt "$(date -v-12H '+%Y-%m-%d %H:%M')" 2>/dev/null \
  | grep -i -E 'shar|airdrop|rapport|nearby|Finder|ShareSheet|QuickLook|bluetooth|wifip2p' | xargs ls -t 2>/dev/null | head -30 | while read -r f; do
  ex=$(grep -o -m1 '"type" *: *"EXC_[A-Z_]*"' "$f" | sed 's/.*"\(EXC_[A-Z_]*\)"/\1/'); sig=$(grep -o -m1 '"signal" *: *"[A-Z]*"' "$f" | sed 's/.*"\([A-Z]*\)"$/\1/')
  sy=$(grep -o -E '"symbol" *: *"[^"]+"' "$f" | head -6 | sed 's/.*: *"//; s/"$//' | tr '\n' '<' | cut -c1-200)
  echo "  $(stat -f '%Sm' -t '%H:%M:%S' "$f") $(basename "$f") $ex $sig | $sy"; done
mkdir -p /tmp/gg-ad4/ips
find /Library/Logs/DiagnosticReports "$HOME/Library/Logs/DiagnosticReports" -maxdepth 2 -name '*.ips' -newermt "$(date -v-12H '+%Y-%m-%d %H:%M')" 2>/dev/null \
  | grep -i -E 'shar|airdrop|rapport|nearby|Finder|ShareSheet|QuickLook|wifip2p' | while read -r f; do cp "$f" /tmp/gg-ad4/ips/ 2>/dev/null; done
echo "  copiate pentru analiză: $(ls /tmp/gg-ad4/ips | wc -l | tr -d ' ') rapoarte"
echo "=== liniile hao: și pornirile sharingd din ultimele 90 min:"
perl -e 'alarm shift; exec @ARGV' 120 /usr/bin/log show --last 90m --style compact --predicate '(process == "sharingd" AND (composedMessage CONTAINS "hao" OR messageType == fault)) OR (process == "launchd" AND composedMessage CONTAINS "com.apple.sharingd")' 2>/dev/null | grep -v '^Timestamp' | tail -25 | cut -c1-260 | sed 's/^/  /' 
REMOTE

echo "##### 2. Jurnalul brut al ferestrei (comprimat, pentru analiză completă)"
ssh "${SSHO[@]}" "$TARGET" "T0='$T0' /bin/bash -s" > "$GZ" <<'REMOTE'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
perl -e 'alarm shift; exec @ARGV' 280 /usr/bin/log show --start "$T0" --info --debug --style compact --predicate 'process IN {"sharingd","rapportd","nearbyd","wifip2pd","airportd","bluetoothd","Finder","ShareSheetUI","SharingUIService","AirDrop","AirDropUIAgent","QuickLookUIService","launchd","ReportCrash","osanalyticshelper","UserNotificationCenter"} OR subsystem BEGINSWITH "com.apple.sharing" OR composedMessage CONTAINS[c] "airdrop" OR composedMessage CONTAINS[c] "sharesheet"' 2>/dev/null | grep -v '^Timestamp' | gzip -c
REMOTE
echo "jurnal brut: $GZ ($(wc -c < "$GZ" | tr -d ' ') B, $(gzip -dc "$GZ" 2>/dev/null | wc -l | tr -d ' ') linii)"

echo "##### 3. Rapoartele .ips aduse pe iMac"
ssh "${SSHO[@]}" "$TARGET" 'tar -czf /tmp/gg-ad4.tgz -C /tmp gg-ad4 2>/dev/null; echo ok'
scp -o ControlPath="$CP" "${GG_MB_SSHID[@]}" "$TARGET:/tmp/gg-ad4.tgz" "$TGZ" && echo "dovezi: $TGZ ($(wc -c < "$TGZ" | tr -d ' ') B)"
ssh "${SSHO[@]}" "$TARGET" 'rm -rf /tmp/gg-ad4 /tmp/gg-ad4.tgz'
ssh -o ControlPath="$CP" "${GG_MB_SSHID[@]}" -O exit "$TARGET" 2>/dev/null
echo "GG_AIRDROP_R4 gata $(date '+%F %T')"
} 2>&1 | ts | tee "$OUT"
echo; echo "Raport: $OUT"

#!/bin/bash
# GG-AIRDROP-R2 — DOAR CITIRE (fără sudo, nimic instalat, nimic oprit, niciun proces atașat). GG-ISS-039 / GG-ISS-036.
# R1 a dovedit: sharingd cade (objc_retain(0x2) ← swift_errorRetain ← HAO) imediat după „Received ASK response”.
# R2 aduce pe iMac felia arm64e a sharingd (pentru dezasamblare completă în afara MacBook-ului) și caută prin lldb static
# în ce imagine (sharingd sau framework-ul Sharing din cache) stă codul care tratează răspunsul ASK. O parolă SSH, ~2-4 minute.
set -u
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
G="$HOME/Desktop/Golden"; F="$G/GG-AIRDROP-R1"; D="$F/rapoarte"; mkdir -p "$D"; S=$(date +%Y%m%d-%H%M%S)
OUT="$D/AIRDROP-R2-$S.txt"; BIN="$D/AIRDROP-R2-$S-sharingd-arm64e"
TARGET="${1:-<user>@<lan-ip>}"
CP="/tmp/gg-ad2-$$"; SSHO=(-o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=20 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=1800)
ts(){ while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done; }
{
echo "GG_AIRDROP_R2 start $(date '+%F %T'); țintă $TARGET"
ssh "${SSHO[@]}" "$TARGET" '/bin/bash -s' <<'REMOTE'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
L(){ perl -e 'alarm shift; exec @ARGV' "$@"; }
B=/usr/libexec/sharingd
echo "=== sharingd: $(stat -f '%z B' $B) arhitecturi: $(lipo -archs $B) sha256 $(shasum -a 256 $B | cut -c1-16)"
rm -f /tmp/gg-ad2-sharingd; lipo -thin arm64e $B -output /tmp/gg-ad2-sharingd && echo "felie arm64e: $(stat -f %z /tmp/gg-ad2-sharingd) B, UUID $(dwarfdump --uuid /tmp/gg-ad2-sharingd 2>/dev/null | awk '{print $2}')"
echo "=== șirurile din jurul răspunsului ASK în sharingd însuși (offset hex):"
for s in 'Cannot set Internet fallback endpoint' 'Received ASK response' 'extracted IDS session ID' 'Sending ASK request'; do
  n=$(strings -a -t x /tmp/gg-ad2-sharingd | grep -F "$s" | head -2 | tr '\n' ';'); echo "  [$s] → ${n:-ABSENT în sharingd}"; done
echo "=== biblioteci legate (arm64e):"
otool -arch arm64e -L $B | sed 1d | awk '{print "  "$1}' | grep -v -E '^  /usr/lib/(libSystem|libobjc|libc\+\+)' | head -80
echo "=== lldb static (fără proces): simboluri legate de răspunsul ASK / fallback în toate imaginile arm64e"
L 240 lldb --batch -o "target create --arch arm64e $B" \
  -o 'image lookup -r -s "[Ff]allback[Ee]ndpoint"' \
  -o 'image lookup -r -s "[Aa]sk[Rr]esponse"' \
  -o 'image lookup -r -s "handleAsk|AskResponse|processAsk"' \
  -o 'image list -b -u' 2>&1 | grep -v -E '^\(lldb\)|^$' | cut -c1-300 | head -260 | sed 's/^/  /'
REMOTE
scp -o ControlPath="$CP" "$TARGET:/tmp/gg-ad2-sharingd" "$BIN" && echo "binar adus: $BIN ($(wc -c < "$BIN" | tr -d ' ') B)"
ssh -o ControlPath="$CP" "$TARGET" 'rm -f /tmp/gg-ad2-sharingd'
ssh -o ControlPath="$CP" -O exit "$TARGET" 2>/dev/null
echo "GG_AIRDROP_R2 gata $(date '+%F %T')"
} 2>&1 | ts | tee "$OUT"
echo; echo "Raport: $OUT"

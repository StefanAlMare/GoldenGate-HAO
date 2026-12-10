#!/bin/bash
# GG-AIRDROP-R3a — DOAR CITIRE. Înainte de jurnalul HAO temporar (hao_crash=1, decizia lui Alex 07.12 21:41):
# boot-args actuale (NVRAM și cele cu care a pornit nucleul), OpenCore/OCLP, și dacă HAO are unde scrie jurnalul pentru utilizatorul 501.
set -u
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
G="$HOME/Desktop/Golden"; D="$G/GG-AIRDROP-R1/rapoarte"; mkdir -p "$D"; S=$(date +%Y%m%d-%H%M%S); OUT="$D/AIRDROP-R3a-$S.txt"
TARGET="${1:-<user>@<lan-ip>}"
ts(){ while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done; }
{
echo "GG_AIRDROP_R3a start $(date '+%F %T')"
ssh -o ConnectTimeout=30 "$TARGET" '/bin/bash -s' <<'REMOTE'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
echo "kern.bootargs (pornirea curentă): [$(sysctl -n kern.bootargs)]"
echo "NVRAM boot-args: [$(nvram boot-args 2>&1 | cut -f2-)]"
echo "OpenCore: $(nvram 4D1FDA02-38C7-4A6A-9CC6-4BCCA8B30102:opencore-version 2>/dev/null | cut -f2-)"
echo "OCLP: $(ls -d /Applications/OpenCore-Patcher.app 2>/dev/null) $(defaults read /Applications/OpenCore-Patcher.app/Contents/Info.plist CFBundleShortVersionString 2>/dev/null)"
echo "OCLP setări boot-args: $(defaults read com.dortania.opencore-legacy-patcher 2>/dev/null | grep -i -E 'boot|arg' | tr -s ' ' | tr '\n' ' ' | cut -c1-300)"
echo "=== directoarele jurnalului HAO:"
ls -ld /private/var/log/hao /private/var/log/hao/user /private/var/log/hao/user/501 2>&1 | sed 's/^/  /'
ls -la /private/var/log/hao 2>/dev/null | head -20 | sed 's/^/  /'
echo "=== sharingd: pid $(pgrep -x sharingd) pornit la $(ps -o lstart= -p $(pgrep -x sharingd | head -1) 2>/dev/null)"
REMOTE
echo "GG_AIRDROP_R3a gata $(date '+%F %T')"
} 2>&1 | ts | tee "$OUT"
echo; echo "Raport: $OUT"

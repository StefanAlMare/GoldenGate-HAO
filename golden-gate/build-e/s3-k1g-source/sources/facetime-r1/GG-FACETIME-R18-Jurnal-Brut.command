#!/bin/bash
# GG-FACETIME-R18 — DOAR CITIRE (fără sudo, nimic instalat, fără apel nou). GG-ISS-034.
# R17 a arătat începutul apelului (18:53–18:54:02) dar rapoartele afișate sunt tăiate la 60-70 de linii. Aduc pe iMac jurnalul BRUT comprimat
# al ferestrei apelului (18:52:50–18:56:00), ca să-l analizez complet fără alte rulări. O parolă SSH, ~2 minute.
set -u
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
G="$HOME/Desktop/Golden"; F="$G/GG-FACETIME-R1"; D="$F/rapoarte"; mkdir -p "$D"; S=$(date +%Y%m%d-%H%M%S); OUT="$D/R18-$S.txt"; GZ="$D/R18-$S-jurnal-apel.txt.gz"
TARGET="${1:-<user>@<lan-ip>}"; T0="${2:-2026-12-07 18:52:50}"; T1="${3:-2026-12-07 18:56:00}"
SSHO=(-o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=20)
ts(){ while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done; }
{
echo "GG_FACETIME_R18 start $(date '+%F %T'); fereastră $T0 – $T1"
ssh "${SSHO[@]}" "$TARGET" "T0='$T0' T1='$T1' /bin/bash -s" > "$GZ" <<'REMOTE'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
perl -e 'alarm shift; exec @ARGV' 170 /usr/bin/log show --start "$T0" --end "$T1" --info --debug --style compact --predicate 'process IN {"FaceTime","avconferenced","callservicesd","identityservicesd","imagent","rapportd","nearbyd","AirPlayXPCHelper","mediaremoted","apsd","sharingd","bluetoothd","wifip2pd","airportd","com.apple.cmio.registerassistantservice","UserNotificationCenter","networkd","symptomsd"}' 2>/dev/null | grep -v '^Timestamp' | gzip -c
REMOTE
echo "jurnal brut: $GZ ($(wc -c < "$GZ" | tr -d ' ') B, $(gzip -dc "$GZ" 2>/dev/null | wc -l | tr -d ' ') linii)"
echo "GG_FACETIME_R18 gata $(date '+%F %T')"
} 2>&1 | ts | tee "$OUT"
echo; echo "Raport: $OUT"

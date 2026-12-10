#!/bin/bash
# GG-FACETIME-R16 — DOAR CITIRE (fără sudo, nimic instalat). GG-ISS-034: apel FaceTime Mac↔iPhone.
# Marchez ora pe MacBook, Alex face apelul (video, ~30 s), apoi adun jurnalele FaceTime/IDS/avconferenced/callservicesd/rapportd din fereastră.
# O singură parolă SSH (conexiune partajată).
set -u
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
G="$HOME/Desktop/Golden"; F="$G/GG-FACETIME-R1"; D="$F/rapoarte"; mkdir -p "$D"; S=$(date +%Y%m%d-%H%M%S); OUT="$D/R16-$S.txt"
TARGET="${1:-<user>@<lan-ip>}"
CP="/tmp/gg-r16-$$.sock"
SSHO=(-o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=20 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=20m)
ts(){ while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done; }
trap 'ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1' EXIT
{
echo "GG_FACETIME_R16 start $(date '+%F %T')"
T0=$(ssh "${SSHO[@]}" "$TARGET" 'date "+%Y-%m-%d %H:%M:%S"') || { echo "STOP: SSH"; exit 1; }
echo "  ora de start pe MacBook: $T0"
echo
echo ">>> ACUM, pe MacBook: deschide FaceTime, sună iPhone-ul (VIDEO), răspunde pe telefon, ține apelul ~30 s, închide."
echo ">>> Notează ce se întâmplă (nu sună / sună dar nu se conectează / se conectează fără imagine sau sunet / cade)."
echo ">>> Când ai terminat, apasă Enter aici."
read -r _ < /dev/tty
echo "=== jurnal din fereastra apelului"
ssh "${SSHO[@]}" "$TARGET" "/bin/bash -s" "$T0" <<'REMOTE'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
T0="$1"
l1(){ perl -e 'alarm shift; exec @ARGV' "$@"; }
dd_(){ cut -c1-240 | awk '{k=$0; sub(/^[^ ]+ [^ ]+ /,"",k); gsub(/\[[0-9]+:[0-9a-f]+\]/,"",k); gsub(/0x[0-9a-f]+/,"0x",k); gsub(/[0-9]+\.[0-9]+/,"N",k); if(!(k in s)){s[k]=1; print}}'; }
echo "--- B1: erori/fault ale daemonilor apelului (deduplicate)"
l1 150 /usr/bin/log show --start "$T0" --style compact --predicate 'process IN {"FaceTime","avconferenced","callservicesd","identityservicesd","imagent","rapportd","sharingd","nearbyd","AirPlayXPCHelper","mediaremoted","bluetoothd","wifip2pd","airportd","apsd"} AND (messageType == error OR messageType == fault)' 2>/dev/null | grep -v '^Timestamp' | dd_ | head -70
echo "--- B2: FaceTime / avconferenced / callservicesd / identityservicesd (info), doar linii cu semnal"
l1 150 /usr/bin/log show --start "$T0" --info --style compact --predicate 'process IN {"FaceTime","avconferenced","callservicesd","identityservicesd"}' 2>/dev/null | grep -i -E 'fail|error|timeout|reject|declin|disconnect|unreach|invit|state|reason|ended|connect|relay|AWDL|ICE' | dd_ | tail -70
echo "--- B3: rapportd — peers / iPhone"
l1 120 /usr/bin/log show --start "$T0" --info --style compact --predicate 'process == "rapportd"' 2>/dev/null | grep -i -E 'present|became|device|iPhone|peer|link|discover' | dd_ | tail -25
echo "--- B4: căderi noi"
find /Library/Logs/DiagnosticReports "$HOME/Library/Logs/DiagnosticReports" -maxdepth 2 -name '*.ips' -newermt "$T0" 2>/dev/null | sed 's#.*/#  #'
REMOTE
echo "GG_FACETIME_R16 gata $(date '+%F %T')"
} 2>&1 | ts | tee "$OUT"
echo; echo "Raport: $OUT"

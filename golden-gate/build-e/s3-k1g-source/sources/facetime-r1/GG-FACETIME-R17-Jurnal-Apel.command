#!/bin/bash
# GG-FACETIME-R17 — DOAR CITIRE (fără sudo, nimic instalat, FĂRĂ apel nou). GG-ISS-034.
# R16 a interogat jurnalul de la miezul nopții (greșeala mea: ssh a tăiat argumentul cu spațiu, ora a rămas „2026-12-07").
# Reinterog jurnalul arhivat doar pentru fereastra apelului de azi: 18:52:50 – 18:56:00 (ora MacBook-ului). O parolă SSH.
set -u
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
G="$HOME/Desktop/Golden"; F="$G/GG-FACETIME-R1"; D="$F/rapoarte"; mkdir -p "$D"; S=$(date +%Y%m%d-%H%M%S); OUT="$D/R17-$S.txt"
TARGET="${1:-<user>@<lan-ip>}"; T0="${2:-2026-12-07 18:52:50}"; T1="${3:-2026-12-07 18:56:00}"
SSHO=(-o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=20)
ts(){ while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done; }
{
echo "GG_FACETIME_R17 start $(date '+%F %T'); fereastră $T0 – $T1"
ssh "${SSHO[@]}" "$TARGET" "T0='$T0' T1='$T1' /bin/bash -s" <<'REMOTE'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
l1(){ perl -e 'alarm shift; exec @ARGV' "$@"; }
dd_(){ cut -c1-260 | awk '{k=$0; sub(/^[^ ]+ [^ ]+ /,"",k); gsub(/\[[0-9]+:[0-9a-f]+\]/,"",k); gsub(/0x[0-9a-f]+/,"0x",k); gsub(/[0-9]+\.[0-9]+/,"N",k); if(!(k in s)){s[k]=1; print}}'; }
echo "ceas MacBook acum: $(date '+%F %T')  fereastra: $T0 .. $T1"
W=$(mktemp -d /tmp/gg-r17.XXXX); trap 'rm -rf "$W"' EXIT
l1 170 /usr/bin/log show --start "$T0" --end "$T1" --info --debug --style compact --predicate 'process IN {"FaceTime","avconferenced","callservicesd","identityservicesd","imagent","rapportd","nearbyd","AirPlayXPCHelper","mediaremoted","apsd","sharingd","bluetoothd","wifip2pd","airportd","UserNotificationCenter"}' 2>/dev/null | grep -v '^Timestamp' > "$W/all.txt"
echo "linii în fereastră: $(wc -l < "$W/all.txt" | tr -d ' ')  prima: $(head -1 "$W/all.txt" | cut -c1-23)  ultima: $(tail -1 "$W/all.txt" | cut -c1-23)"
echo "--- pe proces (linii):"
awk '{p=$5; sub(/\[.*/,"",p); c[p]++} END{for(k in c) print "  " c[k], k}' "$W/all.txt" | sort -rn
echo "--- FaceTime (aplicația), tot ce nu e zgomot"
grep -E ' FaceTime\[' "$W/all.txt" | dd_ | head -60
echo "--- avconferenced: stare apel / conferință / rețea"
grep -E ' avconferenced\[' "$W/all.txt" | grep -i -E 'fail|error|timeout|reject|declin|disconnect|unreach|invit|state|reason|ended|connect|relay|ICE|stun|answer|accept|join|conference|media|stream' | dd_ | head -70
echo "--- callservicesd: stare apel"
grep -E ' callservicesd\[' "$W/all.txt" | grep -i -E 'status|state|answer|connect|disconnect|dial|ring|conference|reason|fail|error' | dd_ | head -60
echo "--- identityservicesd: mesaje de apel (facetime)"
grep -E ' identityservicesd\[' "$W/all.txt" | grep -i -E 'facetime|invite|answer|accept|session|fail|error|timeout' | dd_ | head -40
echo "--- erori/fault în fereastră (orice proces din listă)"
grep -E '^[0-9-]+ [0-9:.]+ (E|F) ' "$W/all.txt" | dd_ | head -60
echo "--- căderi noi în fereastră"
find /Library/Logs/DiagnosticReports "$HOME/Library/Logs/DiagnosticReports" -maxdepth 2 -name '*.ips' -newermt "$T0" ! -newermt "$T1" 2>/dev/null | sed 's#.*/#  #'
REMOTE
echo "GG_FACETIME_R17 gata $(date '+%F %T')"
} 2>&1 | ts | tee "$OUT"
echo; echo "Raport: $OUT"

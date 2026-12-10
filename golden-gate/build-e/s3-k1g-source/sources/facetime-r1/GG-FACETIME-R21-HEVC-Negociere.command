#!/bin/bash
# GG-FACETIME-R21 — probă DOAR CITIRE (lldb pe fișiere, fără atașare la procese; fără sudo; nimic instalat; macOS, OCLP, PSP, EFI, HAO neatinse; o singură parolă SSH).
# GG-ISS-034: negocierea FaceTime eșuează la grupul `cam2` (HEVC-only) al iPhone-ului, deși ambele părți au H264 (came/camw).
#   Întrebare: ce condiție decide „HEVC codec not supported” în VCMediaNegotiatorV2 și există vreo cheie/preferință care o schimbă?
#   MacBook: dezasamblare negotiateStreamGroupConfig:remoteInviteBlob:, simboluri HEVC/VCHardwareSettings, preferințe; la final se șterge ~/Developer/GG-HEVC-R21
set -u
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
G="$HOME/Desktop/Golden"; F="$G/GG-FACETIME-R1"; R="$F/GG-HEVC-R21"
TARGET="${1:-<user>@<lan-ip>}"; S=$(date +%Y%m%d-%H%M%S); W="$R/work-$S"; OUT="$F/rapoarte/R21-$S.txt"; RP="$F/rapoarte/R21-$S"
mkdir -p "$F/rapoarte" "$W/pkg" "$RP"
SSHO=(-o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=40)
lim(){ perl -e 'alarm shift; exec @ARGV' "$@"; }
ts(){ while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done; }
{
echo "GG_FACETIME_R21 start $(date '+%F %T')"
cp "$R/source/remote.sh" "$W/pkg/"
tar czf "$W/pkg.tgz" -C "$W/pkg" . || { echo "STOP: pachet"; exit 1; }
echo "=== MacBook (o singură parolă; ~5 minute, apar mesaje de progres)"
RCMD='D="$HOME/Developer/GG-HEVC-R21"; rm -rf "$D"; mkdir -p "$D"; tar xzf - -C "$D" && /bin/bash "$D/remote.sh"'
lim 780 ssh "${SSHO[@]}" "$TARGET" "$RCMD" < "$W/pkg.tgz" | tar xzf - -C "$RP"
P="$RP/rap"
[ -d "$P" ] || { echo "STOP: nu au venit rapoarte"; exit 1; }
echo "=== rezumat (fișierele complete sunt în $P)"
for n in info mod dis1 sym1 sym2 defaults; do echo "--- $n: $(wc -l < "$P/$n.txt" | tr -d ' ') linii"; done
cat "$P/info.txt"; head -5 "$P/mod.txt" | cut -c1-200
echo "--- preferințe"; cut -c1-200 "$P/defaults.txt"
rm -rf "$W"
echo "GG_FACETIME_R21 gata $(date '+%F %T')"
} 2>&1 | ts | tee "$OUT"
echo; echo "Raport: $OUT"

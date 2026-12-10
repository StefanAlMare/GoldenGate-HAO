#!/bin/bash
# GG-FACETIME-R22 — probă DOAR CITIRE (lldb pe fișiere, fără atașare la procese; fără sudo; nimic instalat; macOS, OCLP, PSP, EFI, HAO neatinse; o singură parolă SSH).
# GG-ISS-034: negocierea FaceTime eșuează la grupul `cam2` (HEVC-only) al iPhone-ului, deși ambele părți au H264 (came/camw).
#   Întrebare: există cheie de configurare (VCDefaults) sau condiție configurabilă în canDoHEVC / supportsHEVCDecoding?
#   MacBook: simboluri VCDefaults, dezasamblare canDoHEVC / supportsHEVCDecoding / VCHardwareSettingsMac init; la final se șterge ~/Developer/GG-HEVC-R22
set -u
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
G="$HOME/Desktop/Golden"; F="$G/GG-FACETIME-R1"; R="$F/GG-HEVC-R22"
TARGET="${1:-<user>@<lan-ip>}"; S=$(date +%Y%m%d-%H%M%S); W="$R/work-$S"; OUT="$F/rapoarte/R22-$S.txt"; RP="$F/rapoarte/R22-$S"
mkdir -p "$F/rapoarte" "$W/pkg" "$RP"
SSHO=(-o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=40)
lim(){ perl -e 'alarm shift; exec @ARGV' "$@"; }
ts(){ while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done; }
{
echo "GG_FACETIME_R22 start $(date '+%F %T')"
cp "$R/source/remote.sh" "$W/pkg/"
tar czf "$W/pkg.tgz" -C "$W/pkg" . || { echo "STOP: pachet"; exit 1; }
echo "=== MacBook (o singură parolă; lucrarea rulează detașat pe MacBook, deci o cădere SSH nu o oprește; ~5 minute)"
CP="/tmp/gg-r22-$$.sock"
SSHM=(ssh "${SSHO[@]}" -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=900 "$TARGET")
RDIR='$HOME/Developer/GG-HEVC-R22'
if ! lim 120 "${SSHM[@]}" "D=\"$RDIR\"; rm -rf \"\$D\"; mkdir -p \"\$D/rap\"; tar xzf - -C \"\$D\" && (nohup /bin/bash \"\$D/remote.sh\" >/dev/null 2>&1 </dev/null &); echo lansat" < "$W/pkg.tgz"; then echo "  nu am putut lansa pe MacBook (SSH)"; fi
ok=0
for i in $(seq 1 60); do
  sleep 10
  r=$(lim 40 "${SSHM[@]}" "test -f \"$RDIR/rap/GATA\" && echo GATA; tail -1 \"$RDIR/rap/progres.txt\" 2>/dev/null" 2>/dev/null)
  [ -n "$r" ] && echo "  [$i] $(echo "$r" | tr '\n' ' ')"
  case "$r" in *GATA*) ok=1; break;; esac
done
[ "$ok" = 1 ] || echo "  încă nu e gata după 10 minute; încerc să aduc ce există"
lim 120 "${SSHM[@]}" "tar czf - -C \"$RDIR\" rap" 2>/dev/null | tar xzf - -C "$RP"
[ "$ok" = 1 ] && lim 40 "${SSHM[@]}" "rm -rf \"$RDIR\"" 2>/dev/null
ssh -o ControlPath="$CP" -O exit "$TARGET" 2>/dev/null
P="$RP/rap"
[ -d "$P" ] || { echo "STOP: nu au venit rapoarte"; exit 1; }
echo "=== rezumat (fișierele complete sunt în $P)"
for n in info sym3 dis2 dis3; do echo "--- $n: $(wc -l < "$P/$n.txt" | tr -d ' ') linii"; done
cat "$P/info.txt"
rm -rf "$W"
echo "GG_FACETIME_R22 gata $(date '+%F %T')"
} 2>&1 | ts | tee "$OUT"
echo; echo "Raport: $OUT"

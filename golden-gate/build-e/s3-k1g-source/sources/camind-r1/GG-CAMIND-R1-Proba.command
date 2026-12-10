#!/bin/bash
# GG-CAMIND-R1 — probă DOAR CITIRE (fără sudo, fără atașare la procese; nu oprește și nu pornește nimic; nimic instalat; macOS, OCLP, PSP, EFI, HAO neatinse; o singură parolă SSH).
# Pictograma cameră rămasă în bara de meniu după Photo Booth → FaceTime (legătură probabilă cu GG-ISS-028, căderea cmio.registerassistantservice).
#   MacBook: procese, camera „în uz” (AVCaptureDevice prin JXA), clienții IOKit ai camerei, rapoarte de cădere 12 h, jurnal 3 h, launchd. La final se șterge ~/Developer/GG-CAMIND-R1
set -u
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
G="$HOME/Desktop/Golden"; F="$G/GG-CAMIND-R1"; R="$F"
TARGET="${1:-<user>@<lan-ip>}"; S=$(date +%Y%m%d-%H%M%S); W="$R/work-$S"; OUT="$F/rapoarte/CAMIND-R1-$S.txt"; RP="$F/rapoarte/CAMIND-R1-$S"
mkdir -p "$F/rapoarte" "$W/pkg" "$RP"
SSHO=(-o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=40)
lim(){ perl -e 'alarm shift; exec @ARGV' "$@"; }
ts(){ while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done; }
{
echo "GG_CAMIND_R1 start $(date '+%F %T')"
cp "$R/source/remote.sh" "$W/pkg/"
tar czf "$W/pkg.tgz" -C "$W/pkg" . || { echo "STOP: pachet"; exit 1; }
echo "=== MacBook (o singură parolă; lucrarea rulează detașat pe MacBook, deci o cădere SSH nu o oprește; ~3 minute)"
CP="/tmp/gg-camind-$$.sock"
SSHM=(ssh "${SSHO[@]}" -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=900 "$TARGET")
RDIR='$HOME/Developer/GG-CAMIND-R1'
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
for n in a_procese b_inuse c_ioreg d_crash e_numar f_cc; do echo "=== $n"; head -120 "$P/$n.txt"; done
echo "=== e_log_filtrat (ultimele 60 linii; complet în $P)"; tail -60 "$P/e_log_filtrat.txt"
rm -rf "$W"
echo "GG_CAMIND_R1 gata $(date '+%F %T')"
} 2>&1 | ts | tee "$OUT"
echo; echo "Raport: $OUT"

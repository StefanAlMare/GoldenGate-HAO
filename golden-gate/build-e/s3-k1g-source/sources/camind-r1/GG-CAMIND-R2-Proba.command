#!/bin/bash
# GG-CAMIND-R2 — probă DOAR CITIRE (fără sudo, fără atașare la procese; nu oprește și nu pornește nimic; nimic instalat; macOS, OCLP, PSP, EFI, HAO neatinse; o singură parolă SSH).
# Pictograma cameră rămasă în bara de meniu după Photo Booth → FaceTime (legătură probabilă cu GG-ISS-028, căderea cmio.registerassistantservice).
#   R2: R1 a tăiat jurnalul la 00:16 (limita 150 s). Aici: jurnalul de la pornire filtrat pe indicator + cameră, camera „în uz” prin JXA reparat. La final se șterge ~/Developer/GG-CAMIND-R2
set -u
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
G="$HOME/Desktop/Golden"; F="$G/GG-CAMIND-R1"; R="$F"
TARGET="${1:-<user>@<lan-ip>}"; S=$(date +%Y%m%d-%H%M%S); W="$R/work-$S"; OUT="$F/rapoarte/CAMIND-R2-$S.txt"; RP="$F/rapoarte/CAMIND-R2-$S"
mkdir -p "$F/rapoarte" "$W/pkg" "$RP"
SSHO=(-o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=40)
lim(){ perl -e 'alarm shift; exec @ARGV' "$@"; }
ts(){ while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done; }
{
echo "GG_CAMIND_R2 start $(date '+%F %T')"
cp "$R/source/remote2.sh" "$W/pkg/remote.sh"
tar czf "$W/pkg.tgz" -C "$W/pkg" . || { echo "STOP: pachet"; exit 1; }
echo "=== MacBook (o singură parolă; lucrarea rulează detașat pe MacBook, deci o cădere SSH nu o oprește; ~5–9 minute)"
CP="/tmp/gg-camind2-$$.sock"
SSHM=(ssh "${SSHO[@]}" -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=900 "$TARGET")
RDIR='$HOME/Developer/GG-CAMIND-R2'
if ! lim 120 "${SSHM[@]}" "D=\"$RDIR\"; rm -rf \"\$D\"; mkdir -p \"\$D/rap\"; tar xzf - -C \"\$D\" && (nohup /bin/bash \"\$D/remote.sh\" >/dev/null 2>&1 </dev/null &); echo lansat" < "$W/pkg.tgz"; then echo "  nu am putut lansa pe MacBook (SSH)"; fi
ok=0
for i in $(seq 1 72); do
  sleep 10
  r=$(lim 40 "${SSHM[@]}" "test -f \"$RDIR/rap/GATA\" && echo GATA; tail -1 \"$RDIR/rap/progres.txt\" 2>/dev/null" 2>/dev/null)
  [ -n "$r" ] && echo "  [$i] $(echo "$r" | tr '\n' ' ')"
  case "$r" in *GATA*) ok=1; break;; esac
done
[ "$ok" = 1 ] || echo "  încă nu e gata după 12 minute; încerc să aduc ce există"
lim 120 "${SSHM[@]}" "tar czf - -C \"$RDIR\" rap" 2>/dev/null | tar xzf - -C "$RP"
[ "$ok" = 1 ] && lim 40 "${SSHM[@]}" "rm -rf \"$RDIR\"" 2>/dev/null
ssh -o ControlPath="$CP" -O exit "$TARGET" 2>/dev/null
P="$RP/rap"
[ -d "$P" ] || { echo "STOP: nu au venit rapoarte"; exit 1; }
echo "=== rezumat (fișierele complete sunt în $P)"
for n in a_stare b_inuse c_numar; do echo "=== $n"; cat "$P/$n.txt"; done
echo "=== c_indicator (ultimele 40 linii; complet în $P)"; tail -40 "$P/c_indicator.txt"
rm -rf "$W"
echo "GG_CAMIND_R2 gata $(date '+%F %T')"
} 2>&1 | ts | tee "$OUT"
echo; echo "Raport: $OUT"

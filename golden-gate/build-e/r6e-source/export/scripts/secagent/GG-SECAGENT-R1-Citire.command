#!/bin/bash
# GG-SECAGENT-R1 — citire DOAR (GG-ISS-023): de ce SecurityAgent are erori de compilare Metal.
#   Pe MacBook: citește jurnalul ultimelor 12 ore (doar SecurityAgent, compilatorul Metal și armarea Kepler) și binarul SecurityAgent.
#   Fără sudo, fără instalare, fără să pornească vreo aplicație. Nu atinge macOS, OCLP, PSP, EFI, Cryptex sau HAO. ~2–5 minute.
#   Lucrează pe MacBook doar în ~/Developer/GG-SECAGENT-R1, pe care îl șterge la final.
set -u
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
G="$HOME/Desktop/Golden"; F="$G/GG-SECAGENT-R1"
. "$G/GG-RETEA/gg-macbook.sh" || { echo "STOP: lipsește ~/Desktop/Golden/GG-RETEA/gg-macbook.sh"; exit 1; }
S=$(date +%Y%m%d-%H%M%S); OUT="$F/rapoarte/SECAGENT-R1-$S.txt"; RP="$F/rapoarte/SECAGENT-R1-$S"
mkdir -p "$RP"
lim(){ perl -e 'alarm shift; exec @ARGV' "$@"; }
ts(){ while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done; }
{
echo "GG_SECAGENT_R1 start $(date '+%F %T')"
GG_MB_ORA=0; gg_mb_gaseste "${1:-}" || { echo "STOP: MacBook negăsit"; exit 1; }; TARGET=$GG_MB_TINTA
[ -f "$F/source/remote.sh" ] || { echo "STOP: lipsește source/remote.sh"; exit 1; }
CP="/tmp/gg-secagent-$$.sock"
SSHM=(ssh -o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=40 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=900 "${GG_MB_SSHID[@]}" "$TARGET")
RDIR='$HOME/Developer/GG-SECAGENT-R1'
echo "=== MacBook $TARGET (o singură parolă; ~2–5 minute)"
lim 600 "${SSHM[@]}" "D=\"$RDIR\"; rm -rf \"\$D\"; mkdir -p \"\$D\"; cat > \"\$D/remote.sh\" && /bin/bash \"\$D/remote.sh\"" < "$F/source/remote.sh"
lim 180 "${SSHM[@]}" "tar czf - -C \"$RDIR\" rap" 2>/dev/null | tar xzf - -C "$RP"
[ -f "$RP/rap/GATA" ] && lim 40 "${SSHM[@]}" "rm -rf \"$RDIR\"" 2>/dev/null
ssh -o ControlPath="$CP" -O exit "$TARGET" 2>/dev/null
P="$RP/rap"; [ -d "$P" ] || { echo "STOP: nu au venit rapoarte"; exit 1; }
for n in a_context d_rezumat f_control g_crash numar; do echo "=== $n"; head -80 "$P/$n.txt" 2>/dev/null | cut -c1-260; done
tar czf "$F/rapoarte/SECAGENT-R1-$S-dovezi.tgz" -C "$RP" rap 2>/dev/null && echo "Arhivă dovezi: $F/rapoarte/SECAGENT-R1-$S-dovezi.tgz"
echo "GG_SECAGENT_R1 gata $(date '+%F %T')"
} 2>&1 | ts | tee "$OUT"
echo; echo "Raport: $OUT"

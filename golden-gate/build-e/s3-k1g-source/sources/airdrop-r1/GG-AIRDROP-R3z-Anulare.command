#!/bin/bash
# GG-AIRDROP-R3z — ANULARE după proba cu jurnalul HAO: boot-args înapoi la valoarea salvată de R3b, private_data:off.
set -u
G="$HOME/Desktop/Golden"; D="$G/GG-AIRDROP-R1/rapoarte"; mkdir -p "$D"; S=$(date +%Y%m%d-%H%M%S); OUT="$D/AIRDROP-R3z-$S.txt"
TARGET="${1:-<user>@<lan-ip>}"
P=$(mktemp /tmp/gg-ad3z.XXXX)
cat > "$P" <<'PAYLOAD'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
F=/Users/gg/gg-airdrop-r3-bootargs-inainte.txt
[ -s $F ] || { echo "LIPSEȘTE $F: nu schimb boot-args"; exit 1; }
OLD=$(cat $F); echo "boot-args acum: [$(nvram boot-args | cut -f2-)]"
nvram boot-args="$OLD" && echo "boot-args restaurate: [$(nvram boot-args | cut -f2-)]"
log config --mode "private_data:off" 2>&1; echo "jurnal: $(log config --status 2>&1 | tr '\n' ' ')"
PAYLOAD
ts(){ while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done; }
{
echo "GG_AIRDROP_R3z start $(date '+%F %T')"
echo ">>> După parolele SSH, scrie parola de SUDO a MacBook-ului (nu se vede la tastare) și apasă Enter"
scp -q "$P" "$TARGET:/tmp/gg-ad3z.sh" && ssh -t "$TARGET" 'sudo -p "" /bin/bash /tmp/gg-ad3z.sh; rm -f /tmp/gg-ad3z.sh'
rm -f "$P"
echo "GG_AIRDROP_R3z gata $(date '+%F %T') — repornește MacBook-ul ca să intre în vigoare"
} 2>&1 | ts | tee "$OUT"
echo; echo "Raport: $OUT"

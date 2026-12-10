#!/bin/bash
# GG-AIRDROP-R3b — PREGĂTIRE JURNAL HAO TEMPORAR (decizia lui Alex 07.12 21:41, card „Jurnal HAO temporar (hao_crash=1)”).
# Schimbări REVERSIBILE pe MacBook, toate anulate de GG-AIRDROP-R3z-Anulare după probă:
#   (a) boot-args += hao_crash=1 (vechile boot-args se salvează în ~/gg-airdrop-r3-bootargs-inainte.txt pe MacBook);
#   (b) jurnalul unificat arată datele private (log config private_data:on), fiindcă sharingd (sandbox, uid 501) nu poate
#       scrie în /private/var/log/hao (744 root), deci HAO îi trimite rândurile în jurnalul unificat ca <private>.
# Nimic din HAO, EFI sau fișierele Apple nu se modifică. Cere parola de sudo a MacBook-ului o dată.
set -u
G="$HOME/Desktop/Golden"; D="$G/GG-AIRDROP-R1/rapoarte"; mkdir -p "$D"; S=$(date +%Y%m%d-%H%M%S); OUT="$D/AIRDROP-R3b-$S.txt"
TARGET="${1:-<user>@<lan-ip>}"
P=$(mktemp /tmp/gg-ad3b.XXXX)
cat > "$P" <<'PAYLOAD'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
U=/Users/gg
OLD=$(nvram boot-args 2>/dev/null | cut -f2-)
echo "boot-args înainte: [$OLD]"
[ -e $U/gg-airdrop-r3-bootargs-inainte.txt ] || { printf '%s\n' "$OLD" > $U/gg-airdrop-r3-bootargs-inainte.txt; chown gg $U/gg-airdrop-r3-bootargs-inainte.txt; }
echo "salvate în $U/gg-airdrop-r3-bootargs-inainte.txt: [$(cat $U/gg-airdrop-r3-bootargs-inainte.txt)]"
echo "SIP: $(csrutil status 2>&1 | head -1)"
echo "=== (b) date private în jurnalul unificat"
log config --mode "private_data:on" 2>&1 | sed 's/^/  /'
echo "  stare: $(log config --status 2>&1 | tr '\n' ' ')"
echo "=== (a) hao_crash=1"
case " $OLD " in *" hao_crash=1 "*) echo "  deja prezent";; *) nvram boot-args="$OLD hao_crash=1" && echo "  adăugat";; esac
echo "  boot-args acum: [$(nvram boot-args | cut -f2-)]"
PAYLOAD
ts(){ while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done; }
{
echo "GG_AIRDROP_R3b start $(date '+%F %T')"
scp -q "$P" "$TARGET:/tmp/gg-ad3b.sh" && ssh -t "$TARGET" 'sudo /bin/bash /tmp/gg-ad3b.sh; rm -f /tmp/gg-ad3b.sh'
rm -f "$P"
echo "GG_AIRDROP_R3b gata $(date '+%F %T')"
} 2>&1 | ts | tee "$OUT"
echo; echo "Raport: $OUT"

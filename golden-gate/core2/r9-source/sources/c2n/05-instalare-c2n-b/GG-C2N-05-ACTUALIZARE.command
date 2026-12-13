#!/bin/bash
# GG-C2N-05-ACTUALIZARE R1 · CORE2 · pe iMac (sudo bash): pune în kit scripturile R296 și repară drepturile kitului.
#   R296: instalarea cu derogarea lui proprietar (13.12.2026), fără copie R271: instalare TOKEN DEROGARE-FARA-COPIE.
#   Drepturi: GG-C2N-04 a scris kitul ca root, iar scripturile au rămas root 600, necitibile pentru gg,
#   deci „transfer” (rulat ca gg) nu le putea citi. Acum: gg:staff 644.
# Nu atinge imaginea GG-C2N-B.dmg (doar mărimea și citirea ca gg), conf, manifestele, P5Q, EFI.
# Scripturile R295 înlocuite se păstrează în rapoarte/kit-R295-inlocuit-DATA (nimic șters).
set -u -o pipefail
export LC_ALL=C PATH=/usr/bin:/bin:/usr/sbin:/sbin
[[ $EUID == 0 ]] || { echo 'Rulează cu: sudo bash GG-C2N-05-ACTUALIZARE.command'; exit 1; }
N=/Users/gg/Desktop/Golden/GG-CORE2/C2N; K=$N/kit; S=$N/kit-src; st=$(date +%Y%m%d-%H%M%S)
die() { echo "[$(date +%T)] OPRIT: $*"; echo 'GG_C2N_05_ACTUALIZARE=FAIL'; exit 1; }
log() { echo "[$(date +%T)] $*"; }
SC='GG-C2N-05-P5Q.sh GG-C2N-05-P5Q-IMAC.sh GG-C2N-05-CONTRACT.md'
LISTA="$SC GG-C2N-B.conf GG-C2N-B.system-files.sha256 GG-C2N-B.installed-meta.txt GG-C2N-B.dmg.sha256"
OLD='c8f28c47d3aab6602a0b8ff954150efc754331093b5c9fd44caab3afe801d6da  GG-C2N-05-P5Q.sh
4b2780ac6c091a22f5bd4834cad15aef36804dcdd2dddfa0c8dbc7dcbd398de0  GG-C2N-05-P5Q-IMAC.sh
8c041e46d3fd2e082f0b212bb0c025178ed9f9db8227089cfbde19ede1dae953  GG-C2N-05-CONTRACT.md'
NEW='72d032e6670ec6672f9846ccb5cdd2a5021088d5f313253f65f79d4e27d91c06  GG-C2N-05-P5Q.sh
7ee14fa2d7f84fc248666e91b888a331ff77443bc8d23253a1fa5fcdbe41d96e  GG-C2N-05-P5Q-IMAC.sh
daf0551da00ff825e13979fab6f57e4d5b7720391c93f2af81b9005ceac4dc00  GG-C2N-05-CONTRACT.md'
cd "$K" || die "nu găsesc $K."
# 1. kitul actual = kitul calificat R295 (toate cele 7 intrări), imaginea are mărimea fixată
shasum -a 256 -c KIT.sha256 > /dev/null 2>&1 || die 'kitul actual nu corespunde cu KIT.sha256.'
[[ $(grep -c . KIT.sha256) == 7 ]] || die 'KIT.sha256 nu are 7 intrări.'
CUR=$(grep -E ' (GG-C2N-05-P5Q\.sh|GG-C2N-05-P5Q-IMAC\.sh|GG-C2N-05-CONTRACT\.md)$' KIT.sha256)
if [[ $CUR == "$NEW" ]]; then GATA=1; elif [[ $CUR == "$OLD" ]]; then GATA=0; else die 'scripturile din kit nu sunt nici R295 calificate, nici R296.'; fi
[[ $(stat -f %z GG-C2N-B.dmg) == 22515529682 ]] || die 'GG-C2N-B.dmg nu are mărimea fixată.'
log "kitul actual: cele 7 fișiere = KIT.sha256 ($([[ $GATA == 1 ]] && echo 'deja R296' || echo R295)) ✓ · imaginea 22515529682 B ✓"
B=$N/rapoarte/kit-R295-inlocuit-$st; mkdir -p "$B" || die "nu pot crea $B."
if [[ $GATA == 0 ]]; then
# 2. sursele R296 din kit-src au SHA-urile fixate aici
NS=$(mktemp /tmp/gg-c2n-r296.XXXXXX) && printf '%s\n' "$NEW" > "$NS" || die 'fișier temporar.'
( cd "$S" && shasum -a 256 -c "$NS" ) > /dev/null 2>&1 || { rm -f "$NS"; die 'scripturile R296 din kit-src nu au SHA-urile fixate.'; }
rm -f "$NS"
log 'scripturile R296 din kit-src: SHA-256 = cele fixate ✓'
# 3. păstrez scripturile R295 înlocuite
cp -p $SC KIT.sha256 "$B/" || die "nu pot păstra R295 în $B."
log "R295 păstrat: $B"
# 4. instalez R296, refac KIT.sha256 (aceleași 7 intrări), drepturi gg:staff 644
for f in $SC; do cp "$S/$f" "$K/$f.new" && mv "$K/$f.new" "$K/$f" || die "copierea $f."; done
shasum -a 256 $LISTA > KIT.sha256.new && mv KIT.sha256.new KIT.sha256 || die 'KIT.sha256.'
fi
chown gg:staff $LISTA KIT.sha256 GG-C2N-B-KIT-BON.txt GG-C2N-B.dmg && chmod 644 $LISTA KIT.sha256 GG-C2N-B-KIT-BON.txt || die 'drepturile kitului.'
[[ $(grep -E ' (GG-C2N-05-P5Q\.sh|GG-C2N-05-P5Q-IMAC\.sh|GG-C2N-05-CONTRACT\.md)$' KIT.sha256) == "$NEW" ]] || die 'KIT.sha256 nou nu are SHA-urile R296.'
# 5. verificarea ca gg (cum rulează transfer)
sudo -u gg /bin/bash -c "cd '$K' && shasum -a 256 -c KIT.sha256" > "$B/verificare-ca-gg.txt" 2>&1 || { cat "$B/verificare-ca-gg.txt"; die 'ca gg, kitul nu se verifică.'; }
sudo -u gg test -r "$K/GG-C2N-B.dmg" || die 'ca gg, imaginea nu se poate citi.'
sudo -u gg /bin/bash -n "$K/GG-C2N-05-P5Q-IMAC.sh" || die 'scriptul iMac nu trece verificarea de sintaxă.'
log "kit R296: $(grep -c ': OK$' "$B/verificare-ca-gg.txt") fișiere verificate ca gg ✓ · imaginea citibilă ca gg ✓"
log 'GG_C2N_05_ACTUALIZARE=PASS'

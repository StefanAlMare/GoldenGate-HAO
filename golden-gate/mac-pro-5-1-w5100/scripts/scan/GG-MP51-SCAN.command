#!/bin/bash
# GG-MP51-SCAN: scanare numai citire a sistemului Golden pornit pe Mac Pro 5,1. Se ruleaza de pe alt Mac; parola o pune proprietarul.
# Al doilea argument: numele contului de pe Mac Pro.
R="$(cd "$(dirname "$0")" && pwd)"; H=${1:-}; WHO=${2:-$USER}
[ -n "$H" ] || { echo "Lipseste adresa Mac Pro-ului, la sfarsitul comenzii."; exit 1; }
cd "$R" || exit 1
if ! nc -z -G 5 "$H" 22 >/dev/null 2>&1; then
  echo "Mac Pro-ul nu raspunde la SSH ($H). Nu s-a citit nimic. SSH este inchis."; exit 1; fi
O="$R/rapoarte/scan-$(date +%Y%m%d-%H%M%S)"; mkdir -p "$O" || exit 1
echo "Pune parola utilizatorului din Golden. Dupa parola dureaza 2-4 minute."
ssh -o StrictHostKeyChecking=accept-new -o UserKnownHostsFile=known_hosts-golden -o ControlPath=none "$WHO@$H" /bin/bash <"$R/scanare.sh" >"$O/tot.tar.gz"
tar -xzf "$O/tot.tar.gz" -C "$O" 2>/dev/null
if ! grep -q '^GG_SCANARE=GATA' "$O/stare.txt" 2>/dev/null; then echo "INCOMPLET. Raport: $O"; exit 1; fi
/bin/bash "$R/verdict.sh" "$O" 2>&1 | tee "$O/VERDICT.txt"
echo; echo "GATA. Raport: $O"

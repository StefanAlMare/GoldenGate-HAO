#!/bin/bash
# GG-S3-Refacere r1 (10.12.2026, GG-ISS-052/028) — refacerea S3 după reparația sistemică GG-LIVE-LIBSYSTEM r1, într-o singură comandă.
# Rulează pe rând și se oprește la primul pas care nu e PASS:
#   1  GG-S3-Adaptor r2      adaptorul S3 r1b (garda compilatorului r1b + GG-LIVE-LIBSYSTEM r1) și identitatea r5g pentru el (~15 min;
#                            parola MacBook-ului o dată)
#   2  GG-S3-Construire r2   cache-ul S3 cu adaptorul nou + os.dmg sigilat (~55 min; parola iMac-ului o dată, doar pentru os.dmg)
#   3  GG-S3-Calificare r2d  pe MacBook, cache privat, fără instalare (~25 min; parola MacBook-ului o dată)
# Nimic nu se instalează. Linia finală: GG_S3_REFACERE=PASS|FAIL. Jurnalele: rapoarte/S3-Refacere-<ora>/.
set -u
R="$HOME/Desktop/Golden/GG-ETAPA2"; S=$(date +%Y%m%d-%H%M%S); L="$R/rapoarte/S3-Refacere-$S"
mkdir -p "$L" || { echo "STOP: nu pot crea $L"; exit 1; }
[[ $EUID == 0 ]] && { echo 'Pornește comanda din contul obișnuit (fără sudo).'; exit 2; }
pas() { local n=$1 f=$2 v=$3
  echo; echo "=== GG_S3_REFACERE pas $n: $(basename "$f") — $(date '+%F %T')"
  [ -f "$f" ] || { echo "STOP: lipsește $f"; return 1; }
  /bin/bash "$f" 2>&1 | tee "$L/$n.txt"
  grep -a -q -E "$v" "$L/$n.txt"; }
fin() { echo; echo "GG_S3_REFACERE=$1"; echo "Jurnale: $L"; echo "GG_S3_REFACERE_END $(date '+%F %T')"; [[ $1 == PASS* ]] && exit 0; exit 1; }
echo "GG_S3_REFACERE r1 start $(date '+%F %T')"
pas 1-adaptor "$R/GG-S3-Adaptor.command" '^GG_S3_ADAPTOR_VERDICT=PASS ' || fin "FAIL la pasul 1 (Adaptor): $(grep -a -m1 '^GG_S3_ADAPTOR_VERDICT=' "$L/1-adaptor.txt" | cut -c1-200)"
pas 2-construire "$R/GG-S3-Construire-r2.command" 'GG_S3_CONSTRUIRE=PASS' || fin "FAIL la pasul 2 (Construire): $(grep -a -m1 -o 'GG_S3_CONSTRUIRE=.*' "$L/2-construire.txt" | cut -c1-200)"
pas 3-calificare "$R/GG-S3-Calificare-r2.command" '^GG_S3_CALIFICARE=PASS ' || fin "FAIL la pasul 3 (Calificare): $(grep -a -m1 '^GG_S3_CALIFICARE=' "$L/3-calificare.txt" | cut -c1-200)"
fin "PASS $(grep -a -m1 '^GG_S3_ADAPTOR_VERDICT=' "$L/1-adaptor.txt" | grep -o 'adaptor_uuid=[^ ]*') $(grep -a -m1 '^GG_S3_CALIFICARE=' "$L/3-calificare.txt" | cut -d' ' -f2-3)"

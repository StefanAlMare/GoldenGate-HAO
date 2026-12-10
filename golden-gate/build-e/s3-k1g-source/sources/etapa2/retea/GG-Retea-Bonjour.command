#!/bin/bash
# GG-Retea-Bonjour r1 (09.12, GG-ISS-054) — DOAR CITIRE. O singură parolă (MacBook), fără sudo, ~2–4 min.
# Finder r1 (20:21): HAO NU refuză nimic în Finder și sharingd (0/0); „failed to load” = zgomot (liste fără fișier, confirmat);
# Finder prin HAO are erori pe care Finder nativ (iMac) nu le are: com.apple.network 2, DesktopServices:FPProvider 191,
# coreui 132 — textul lor nu se poate citi (compose failure, cadrele din cache-ul arm64e). dns-sd nativ vede 4 calculatoare SMB.
# Ipoteza de verificat: căutarea Bonjour a lui Finder (tradus prin HAO) e refuzată sau nu primește rezultate de la mDNSResponder
# (de ex. confidențialitatea „Rețea locală” atribuie procesul greșit, ca în GG-ISS-010), deci Locații nu primește nimic de afișat.
# mDNSResponder și nehelper sunt NATIVE (x86_64), deci jurnalul lor se citește integral. Comanda citește:
#   1  MacBook: cererile Bonjour ale lui Finder și sharingd către mDNSResponder (START/STOP, rezultate ADD/RMV, erori), de la pornirea lor
#   2  MacBook: deciziile „Rețea locală” / politică (nehelper, networkd, mDNSResponder: denied, NoAuth, PolicyDenied) pentru Finder
#   3  iMac: aceleași cereri Bonjour ale lui Finder nativ (referința)
# Linia finală: GG_RETEA_BONJOUR_END. Rezultatele: GG-ETAPA2/retea/bonjour-<ora>/raport.txt.
set -u
G="$HOME/Desktop/Golden"; R="$G/GG-ETAPA2/retea"; S=$(date +%Y%m%d-%H%M%S); OUT="$R/bonjour-$S"; CP="/tmp/gg-retbj-%C"
mkdir -p "$OUT" || { echo "STOP: nu pot crea $OUT"; exit 1; }
BJ=$(cat <<'SET'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
for p in Finder sharingd; do
  pid=$(pgrep -x $p | head -1); [ -n "$pid" ] || { echo "  $p: nu rulează"; continue; }
  st=$(ps -o lstart= -p "$pid" 2>/dev/null | sed 's/^ *//'); a=$(date -j -f '%a %b %d %T %Y' "$st" '+%Y-%m-%d %H:%M:%S' 2>/dev/null)
  echo "  --- $p pid $pid pornit $a"
  log show --start "$a" --style compact --info --predicate "process == \"mDNSResponder\" AND eventMessage CONTAINS \"PID[$pid]\"" 2>/dev/null \
    | grep -v -E '^(Timestamp|Filtering)' > /tmp/gg-bj.$$
  echo "  cereri mDNSResponder ale $p: $(grep -c . /tmp/gg-bj.$$) linii; Browse: $(grep -c -i 'Browse' /tmp/gg-bj.$$); Resolve: $(grep -c -i 'Resolve' /tmp/gg-bj.$$); erori/refuzuri: $(grep -c -i -E 'denied|noauth|policy|error|fail' /tmp/gg-bj.$$)"
  echo "  tipurile de servicii căutate (Browse):"
  grep -i 'Browse' /tmp/gg-bj.$$ | grep -o -E '_[a-z0-9-]+\._(tcp|udp)' | sort | uniq -c | sort -rn | head -12 | sed 's/^/    /'
  echo "  primele 6 și ultimele 6 linii (fără nume private):"
  { head -6 /tmp/gg-bj.$$; echo '    …'; tail -6 /tmp/gg-bj.$$; } | cut -c1-240 | sed 's/^/    /'
  echo "  linii cu denied/NoAuth/policy/error:"
  grep -i -E 'denied|noauth|policy|error|fail' /tmp/gg-bj.$$ | tail -8 | cut -c1-240 | sed 's/^/    /'
  # rezultatele: id-urile cererilor Browse ale procesului și evenimentele ADD/RMV pentru ele
  ids=$(grep -i 'Browse' /tmp/gg-bj.$$ | grep -o -E '\[R[0-9]+\]' | sort -u | head -20 | tr '\n' ' ')
  echo "  id-uri Browse: ${ids:-niciunul}"
  if [ -n "$ids" ]; then
    pat=$(printf '%s' "$ids" | sed -E 's/\[R([0-9]+)\]/R\1->|/g; s/ //g; s/\|$//')
    log show --start "$a" --style compact --info --predicate 'process == "mDNSResponder" AND (eventMessage CONTAINS "ADD" OR eventMessage CONTAINS "RMV")' 2>/dev/null \
      | grep -E "$pat" > /tmp/gg-bja.$$
    echo "  rezultate livrate pentru aceste cereri: ADD $(grep -c 'ADD' /tmp/gg-bja.$$), RMV $(grep -c 'RMV' /tmp/gg-bja.$$)"
    tail -4 /tmp/gg-bja.$$ | cut -c1-240 | sed 's/^/    /'
  fi
  rm -f /tmp/gg-bj.$$ /tmp/gg-bja.$$
done
SET
)
POL=$(cat <<'SET'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
fp=$(pgrep -x Finder | head -1); st=$(ps -o lstart= -p "$fp" 2>/dev/null | sed 's/^ *//'); a=$(date -j -f '%a %b %d %T %Y' "$st" '+%Y-%m-%d %H:%M:%S' 2>/dev/null)
log show --start "$a" --style compact --info --predicate '(process == "nehelper" OR process == "networkd" OR process == "mDNSResponder" OR process == "tccd" OR subsystem == "com.apple.networkextension") AND (eventMessage CONTAINS[c] "local network" OR eventMessage CONTAINS[c] "localnetwork" OR eventMessage CONTAINS[c] "PolicyDenied" OR eventMessage CONTAINS[c] "NoAuth" OR eventMessage CONTAINS[c] "multicast")' 2>/dev/null \
  | grep -v -E '^(Timestamp|Filtering)' > /tmp/gg-pol.$$
echo "  linii despre „Rețea locală”/politică de la pornirea Finder ($a): $(grep -c . /tmp/gg-pol.$$); cu Finder/hao: $(grep -c -i -E 'finder|hao' /tmp/gg-pol.$$)"
grep -i -E 'finder|hao|denied|noauth' /tmp/gg-pol.$$ | sed -E 's/0x[0-9a-f]+/0x…/g' | tail -12 | cut -c1-240 | sed 's/^/    /'
rm -f /tmp/gg-pol.$$
SET
)
{
echo "GG_RETEA_BONJOUR start $(date '+%F %T')"
echo "=== 3: iMac: cererile Bonjour ale lui Finder nativ (referința)"
bash -c "$BJ"
. "$G/GG-RETEA/gg-macbook.sh" || { echo "STOP: lipsește GG-RETEA/gg-macbook.sh"; exit 1; }
gg_mb_gaseste "${1:-}" || { echo "STOP: MacBook-ul nu a fost găsit în rețea"; exit 1; }; TARGET="$GG_MB_TINTA"
ssh -o ControlMaster=yes -o ControlPath="$CP" -o ControlPersist=5m -o ConnectTimeout=30 "${GG_MB_SSHID[@]}" -fN "$TARGET" || { echo "STOP: SSH"; exit 1; }
echo "=== 1: MacBook: cererile Bonjour ale lui Finder și sharingd (prin HAO)"
perl -e 'alarm 400; exec @ARGV' ssh -o ControlPath="$CP" "${GG_MB_SSHID[@]}" "$TARGET" 'bash -s' <<<"$BJ"
echo "=== 2: MacBook: „Rețea locală” și politica de rețea pentru Finder"
perl -e 'alarm 300; exec @ARGV' ssh -o ControlPath="$CP" "${GG_MB_SSHID[@]}" "$TARGET" 'bash -s' <<<"$POL"
ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1
echo "Raport: $OUT/raport.txt"
echo "GG_RETEA_BONJOUR_END $(date '+%F %T')"
} 2>&1 | tee "$OUT/raport.txt"

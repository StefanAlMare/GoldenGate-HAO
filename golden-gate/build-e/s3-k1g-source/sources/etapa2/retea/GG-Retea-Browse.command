#!/bin/bash
# GG-Retea-Browse r1 (09.12, GG-ISS-054) — DOAR CITIRE. O singură parolă (MacBook), fără sudo, ~2–4 min.
# Bonjour r1 (20:36): Finder NU caută singur rețeaua nici pe iMac (Finder nativ: 0 cereri către mDNSResponder de la 00:15),
# deci „Rețea” din Finder primește calculatoarele de la ALT proces. Comanda află care e acel proces pe iMac (referința) și ce face
# el pe MacBook. mDNSResponder e nativ pe ambele Mac-uri, deci jurnalul lui se citește integral. Comanda citește:
#   1  iMac: de la pornire, cererile DNSServiceBrowse către mDNSResponder: tipul de serviciu → procesele care îl caută
#      (_smb._tcp, _afpovertcp._tcp, _nfs._tcp, _device-info._tcp, _adisk._tcp, _rfb._tcp) și câte rezultate ADD au primit
#   2  MacBook: același tabel
#   3  MacBook: procesele care pe iMac caută _smb._tcp/_afpovertcp._tcp: rulează? de când? rapoarte de cădere (24 h),
#      starea lor în launchd, refuzuri HAO și erorile lor din jurnal (12 h), numărate pe subsistem
# Linia finală: GG_RETEA_BROWSE_END. Rezultatele: GG-ETAPA2/retea/browse-<ora>/raport.txt.
set -u
G="$HOME/Desktop/Golden"; R="$G/GG-ETAPA2/retea"; S=$(date +%Y%m%d-%H%M%S); OUT="$R/browse-$S"; CP="/tmp/gg-retbr-%C"
mkdir -p "$OUT" || { echo "STOP: nu pot crea $OUT"; exit 1; }
TAB=$(cat <<'SET'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
b=$(sysctl -n kern.boottime | sed -E 's/.*sec = ([0-9]+).*/\1/'); a=$(date -r "$b" '+%Y-%m-%d %H:%M:%S')
echo "  pornire: $a"
log show --start "$a" --style compact --info --predicate 'process == "mDNSResponder" AND eventMessage CONTAINS "DNSServiceBrowse"' 2>/dev/null \
  | grep -v -E '^(Timestamp|Filtering)' > /tmp/gg-br.$$
echo "  linii DNSServiceBrowse: $(grep -c . /tmp/gg-br.$$)"
echo "  tip de serviciu → proces (număr de cereri START):"
grep -i 'START' /tmp/gg-br.$$ | while IFS= read -r l; do
  t=$(printf '%s' "$l" | grep -o -E '_[a-z0-9-]+\._(tcp|udp)' | head -1); p=$(printf '%s' "$l" | grep -o -E 'PID\[[0-9]+\]\([^)]*\)' | head -1 | sed -E 's/PID\[[0-9]+\]//')
  echo "${t:-(fără tip)} ${p:-(fără proces)}"; done | sort | uniq -c | sort -k2,2 -k1,1rn | grep -E ' _(smb|afpovertcp|nfs|device-info|adisk|rfb|airport|webdav|ftp)\._tcp |fără tip' | head -40 | sed 's/^/    /'
for ty in _smb._tcp _afpovertcp._tcp _device-info._tcp; do
  ids=$(grep -i 'START' /tmp/gg-br.$$ | grep -F "$ty" | grep -o -E '\[R[0-9]+\]' | sort -u | head -30 | tr -d '[]' | tr '\n' ' ')
  if [ -n "$ids" ]; then pat=$(printf '%s' "$ids" | sed -E 's/ +$//; s/ /->|/g; s/$/->/')
    n=$(log show --start "$a" --style compact --info --predicate 'process == "mDNSResponder" AND eventMessage CONTAINS "ADD"' 2>/dev/null | grep -c -E "$pat")
    echo "  rezultate ADD livrate cererilor $ty: $n"; else echo "  rezultate ADD livrate cererilor $ty: (nicio cerere)"; fi
done
grep -i 'START' /tmp/gg-br.$$ | grep -E '_smb\._tcp|_afpovertcp\._tcp' | grep -o -E 'PID\[[0-9]+\]\([^)]*\)' | sed -E 's/PID\[[0-9]+\]\((.*)\)/\1/' | sort -u > /tmp/gg-brp.txt
echo "  procese care caută _smb/_afpovertcp: $(tr '\n' ' ' < /tmp/gg-brp.txt)"
rm -f /tmp/gg-br.$$
SET
)
PROC=$(cat <<'SET'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
for p in $LISTA; do
  pid=$(pgrep -x "$p" | head -1)
  if [ -z "$pid" ]; then echo "  --- $p: NU rulează"; else
    st=$(ps -o lstart= -p "$pid" 2>/dev/null | sed 's/^ *//'); a=$(date -j -f '%a %b %d %T %Y' "$st" '+%Y-%m-%d %H:%M:%S' 2>/dev/null)
    echo "  --- $p pid $pid pornit $a | $(ps -o comm= -p "$pid" 2>/dev/null)"
    log show --start "$a" --style compact --predicate "processID == $pid AND (messageType == 16 OR messageType == 17 OR eventMessage CONTAINS \"hao\")" 2>/dev/null \
      | grep -v -E '^(Timestamp|Filtering)' > /tmp/gg-pe.$$
    echo "    erori/defecte/HAO de la pornire: $(grep -c . /tmp/gg-pe.$$); refuzuri HAO: $(grep -c -i 'hao-refusal\|refus' /tmp/gg-pe.$$); pe subsistem:categorie:"
    grep -o -E '\[[a-zA-Z][^]]*:[^]]*\]' /tmp/gg-pe.$$ | sort | uniq -c | sort -rn | head -8 | sed 's/^/      /'
    grep -i -E 'refus|denied|browse|bonjour|smb|network' /tmp/gg-pe.$$ | grep -v 'compose failure' | sed -E 's/0x[0-9a-f]+/0x…/g' | tail -6 | cut -c1-220 | sed 's/^/      /'
    rm -f /tmp/gg-pe.$$
  fi
  lb=$(launchctl print "gui/$(id -u)" 2>/dev/null | grep -i -E "[[:space:]]com\.apple\.[^ ]*$p[^ ]*$" | awk '{print $NF}' | head -2 | tr '\n' ' ')
  echo "    launchd (gui): ${lb:-nicio etichetă cu acest nume}"
  for l in $lb; do launchctl print "gui/$(id -u)/$l" 2>/dev/null | grep -E '^\s*(state|last exit code|runs|pid|program) =' | head -5 | sed 's/^ */      /'; done
  c=$(find "$HOME/Library/Logs/DiagnosticReports" /Library/Logs/DiagnosticReports -maxdepth 1 -name "$p*" -mtime -1 2>/dev/null)
  echo "    rapoarte de cădere (24 h): $(printf '%s' "$c" | grep -c .)"; printf '%s\n' "$c" | grep . | tail -3 | sed 's#.*/#      #'
done
SET
)
{
echo "GG_RETEA_BROWSE start $(date '+%F %T')"
echo "=== 1: iMac (nativ, referința): cine caută calculatoarele din rețea"
bash -c "$TAB"
LISTA=$(tr '\n' ' ' < /tmp/gg-brp.txt 2>/dev/null | tr -cd 'A-Za-z0-9._ -'); rm -f /tmp/gg-brp.txt
. "$G/GG-RETEA/gg-macbook.sh" || { echo "STOP: lipsește GG-RETEA/gg-macbook.sh"; exit 1; }
gg_mb_gaseste "${1:-}" || { echo "STOP: MacBook-ul nu a fost găsit în rețea"; exit 1; }; TARGET="$GG_MB_TINTA"
ssh -o ControlMaster=yes -o ControlPath="$CP" -o ControlPersist=5m -o ConnectTimeout=30 "${GG_MB_SSHID[@]}" -fN "$TARGET" || { echo "STOP: SSH"; exit 1; }
echo "=== 2: MacBook (prin HAO): același tabel"
perl -e 'alarm 400; exec @ARGV' ssh -o ControlPath="$CP" "${GG_MB_SSHID[@]}" "$TARGET" 'bash -s' <<<"$TAB"
echo "=== 3: MacBook: procesele care pe iMac caută _smb/_afpovertcp: ${LISTA:-(niciunul găsit pe iMac)}"
[ -n "${LISTA// /}" ] && perl -e 'alarm 400; exec @ARGV' ssh -o ControlPath="$CP" "${GG_MB_SSHID[@]}" "$TARGET" "LISTA='$LISTA' bash -s" <<<"$PROC"
ssh -o ControlPath="$CP" "${GG_MB_SSHID[@]}" "$TARGET" 'rm -f /tmp/gg-brp.txt' >/dev/null 2>&1
ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1
echo "Raport: $OUT/raport.txt"
echo "GG_RETEA_BROWSE_END $(date '+%F %T')"
} 2>&1 | tee "$OUT/raport.txt"

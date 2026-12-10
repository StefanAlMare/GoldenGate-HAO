#!/bin/bash
# GG-Retea-Lant r1 (09.12, GG-ISS-054) — DOAR CITIRE. O singură parolă (MacBook), fără sudo, ~3 min, un gest pe fiecare Mac.
# Clienți 21:21–21:25: pe MacBook fereastra Rețea e goală și, cât a stat deschisă, NIMENI n-a cerut rețelei vreo căutare
# (0 cereri DNSServiceBrowse). sharingd (cod oaspete prin HAO) a căutat cele 4 tipuri de servicii doar de 2 ori de la
# pornire (iMac: de 18 ori), iar vechiul sharingd a căzut la 01:35 (objc_retain(0x2) cerut de cod oaspete). Întrebarea de
# acum: unde se rupe lanțul Finder → sharingd → mDNSResponder. Aceeași fereastră ⇧⌘K pe ambele Mac-uri, același filtru:
#   1  iMac (nativ, referința): cine vorbește când se deschide Rețea (procese, subsisteme, erori, cereri de căutare)
#   2  MacBook: același lucru
#   3  MacBook: rapoartele de cădere din 7 zile pentru sharingd, SharingXPCHelper, NetAuthAgent, Finder (oră, excepție, cadre)
# Nimic nu se instalează sau se modifică. Rezultate: retea/lant-<ora>/ (raport, jurnalele ferestrelor, rapoartele .ips).
set -u
G="$HOME/Desktop/Golden"; R="$G/GG-ETAPA2/retea"; S=$(date +%Y%m%d-%H%M%S); OUT="$R/lant-$S"; CP="/tmp/gg-retln-%C"
mkdir -p "$OUT/ips" || { echo "STOP: nu pot crea $OUT"; exit 1; }
ST=$(cat <<'SET'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
ps -axo pid=,lstart=,comm= | awk '{n=$NF; sub(/.*\//, "", n)} n=="Finder"||n=="sharingd"||n=="SharingXPCHelper"||n=="NetAuthAgent" {printf "    %-17s pid %s pornit %s %s %s\n", n, $1, $4, $3, $5}'
launchctl list 2>/dev/null | grep -i -E 'sharing|netauth' | awk '{printf "    launchctl %s: pid %s, ultima ieșire %s\n", $3, $1, $2}'
SET
)
AN=$(cat <<'SET'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
F=/tmp/gg-ln.$$
log show --start "$W0" --end "$W1" --style compact --info --predicate 'process == "Finder" OR process == "sharingd" OR process == "SharingXPCHelper" OR process == "NetAuthAgent" OR process == "NetFSUtil" OR (process == "mDNSResponder" AND eventMessage CONTAINS "DNSServiceBrowse") OR ((process == "launchd" OR process == "xpcproxy" OR process == "runningboardd") AND (eventMessage CONTAINS[c] "sharing" OR eventMessage CONTAINS[c] "netauth"))' 2>/dev/null | grep -v -E '^(Timestamp|Filtering)' > "$F"
echo "  jurnalul ferestrei $W0 – $W1: $(grep -c . "$F") linii"
awk '{p=$4; sub(/\[.*/, "", p); c[p]++; if ($3=="E"||$3=="F") e[p]++; if ($5 ~ /^\[/) s[p " " $5]++}
END { for (p in c) printf "    %-18s %5d linii, erori/defecte %d\n", p, c[p], e[p] | "sort -k2,2nr"; close("sort -k2,2nr")
      print "  subsisteme:categorii (primele 20):"
      for (k in s) printf "    %5d  %s\n", s[k], k | "sort -k1,1nr | head -20" }' "$F"
echo "  cereri de căutare în rețea (mDNSResponder) în fereastră:"
grep -E 'DNSServiceBrowse (START|STOP)' "$F" | sed -n -E 's/.*DNSServiceBrowse (START|STOP).*client pid: [0-9]+ \(([^)]*)\).*/\1 \2/p' | sort | uniq -c | sed 's/^/    /'
grep -c -E 'DNSServiceBrowse (START|STOP)' "$F" | sed 's/^/    linii START\/STOP: /'
echo "  erori și defecte (primele 10):"
awk '$3=="E"||$3=="F"' "$F" | cut -c1-230 | head -10 | sed 's/^/    /'
echo "  sharingd (primele 14 mesaje):"
awk '{p=$4; sub(/\[.*/, "", p)} p=="sharingd"' "$F" | cut -c1-230 | head -14 | sed 's/^/    /'
echo "  Finder despre rețea/browser (primele 12):"
awk '{p=$4; sub(/\[.*/, "", p)} p=="Finder"' "$F" | grep -i -E 'brows|node|network|netw|smb|afp|server|share|sharing|sidebar|domain|bonjour' | cut -c1-230 | head -12 | sed 's/^/    /'
echo "  SharingXPCHelper / NetAuthAgent / lansări (primele 8):"
awk '{p=$4; sub(/\[.*/, "", p)} p=="SharingXPCHelper"||p=="NetAuthAgent"||p=="NetFSUtil"||p=="launchd"||p=="xpcproxy"||p=="runningboardd"' "$F" | cut -c1-230 | head -8 | sed 's/^/    /'
cat "$F" > "$F.out"; rm -f "$F"; echo "GG_LN_JURNAL=$F.out"
SET
)
IPS=$(cat <<'SET'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
cd "$HOME/Library/Logs/DiagnosticReports" 2>/dev/null || exit 0
ls -t sharingd*.ips SharingXPCHelper*.ips NetAuthAgent*.ips Finder*.ips 2>/dev/null | head -24 > /tmp/gg-ln-ips.$$
[ -s /tmp/gg-ln-ips.$$ ] && find $(cat /tmp/gg-ln-ips.$$) -mtime -7 2>/dev/null | tar -cf - -T - 2>/dev/null
rm -f /tmp/gg-ln-ips.$$
SET
)
PYIPS=$(cat <<'SET'
import json, os, sys
rows = []
for f in sorted(os.listdir(sys.argv[1])):
    t = open(os.path.join(sys.argv[1], f), encoding='utf-8', errors='replace').read().split('\n', 1)
    if len(t) < 2: continue
    try: h = json.loads(t[0]); b = json.loads(t[1])
    except Exception: continue
    e = b.get('exception', {}); imgs = b.get('usedImages', []); ft = b.get('faultingThread', 0)
    th = (b.get('threads') or [{}])[ft] if ft < len(b.get('threads') or []) else {}
    fr = []
    for x in (th.get('frames') or [])[:14]:
        im = imgs[x['imageIndex']] if 'imageIndex' in x and x['imageIndex'] < len(imgs) else {}
        fr.append('%s`%s' % ((im.get('name') or im.get('path', '?')).split('/')[-1], x.get('symbol') or '+%#x' % x.get('imageOffset', 0)))
    hao = any(s.startswith('libhao') for s in fr)
    rows.append((h.get('timestamp', '?'), b.get('procName', '?'), b.get('pid'), b.get('procLaunch', '?'), e.get('type'), e.get('subtype', ''), hao, fr))
from collections import Counter
print('  rapoarte în 7 zile: ' + (', '.join('%s %d' % kv for kv in Counter(r[1] for r in rows).items()) or 'niciunul'))
for r in sorted(rows, reverse=True)[:12]:
    print('    %s | %s pid %s (pornit %s) | %s %s | %s' % (r[0], r[1], r[2], r[3], r[4], r[5][:60], 'prin HAO' if r[6] else 'nativ'))
    nh = [s for s in r[7] if not s.startswith('libhao')]
    print('      ' + ' ← '.join(nh[:5])[:230])
SET
)
win() {  # $1 = eticheta Mac-ului; restul = comanda prin care rulează
  local et=$1; shift
  echo "  stare înainte:"; "$@" 'bash -s' <<<"$ST"
  W0=$("$@" 'date "+%Y-%m-%d %H:%M:%S"')
  echo "  ACUM, pe $et: dă clic pe Finder, apasă ⇧⌘K (Go → Network / Mergi → Rețea) și lasă fereastra deschisă 20 de secunde."
  echo "  Apoi revino aici și scrie ce vezi în fereastra Rețea:"
  echo "    1 = calculatoare (iMac, P5Q, Primul…)   2 = fereastra e goală   3 = altceva / nu se deschide"
  ANS=""; read -r -t 600 -p "  Cifra + Enter: " ANS < /dev/tty; echo
  echo "  răspuns ${et}: ${ANS:-(fără răspuns în 10 min)}"
  sleep 3
  W1=$("$@" 'date "+%Y-%m-%d %H:%M:%S"')
  echo "  stare după:"; "$@" 'bash -s' <<<"$ST"
  "$@" "W0='$W0' W1='$W1' bash -s" <<<"$AN" > "$OUT/an-$et.txt"
  grep -v '^GG_LN_JURNAL=' "$OUT/an-$et.txt"
  local j; j=$(sed -n 's/^GG_LN_JURNAL=//p' "$OUT/an-$et.txt")
  [ -n "$j" ] && "$@" "cat '$j'; rm -f '$j'" > "$OUT/fereastra-$et.log"
  rm -f "$OUT/an-$et.txt"
}
{
echo "GG_RETEA_LANT start $(date '+%F %T')"
echo "=== 1: iMac (nativ, referința): fereastra Rețea"
win iMac bash -c 'eval "$0"'
. "$G/GG-RETEA/gg-macbook.sh" || { echo "STOP: lipsește GG-RETEA/gg-macbook.sh"; exit 1; }
gg_mb_gaseste "${1:-}" || { echo "STOP: MacBook-ul nu a fost găsit în rețea"; exit 1; }; TARGET="$GG_MB_TINTA"
ssh -o ControlMaster=yes -o ControlPath="$CP" -o ControlPersist=10m -o ConnectTimeout=30 "${GG_MB_SSHID[@]}" -fN "$TARGET" || { echo "STOP: SSH"; exit 1; }
SS=(ssh -o ControlPath="$CP" "${GG_MB_SSHID[@]}" "$TARGET")
echo "=== 2: MacBook (prin HAO): fereastra Rețea"
win MacBook "${SS[@]}"
echo "=== 3: MacBook: rapoartele de cădere din 7 zile (sharingd, SharingXPCHelper, NetAuthAgent, Finder)"
"${SS[@]}" 'bash -s' <<<"$IPS" | (cd "$OUT/ips" && tar -xf - 2>/dev/null)
/usr/bin/python3 -I -c "$PYIPS" "$OUT/ips" 2>&1 | head -40
ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1
echo "Raport: $OUT/raport.txt"
echo "GG_RETEA_LANT_END $(date '+%F %T')"
} 2>&1 | tee "$OUT/raport.txt"

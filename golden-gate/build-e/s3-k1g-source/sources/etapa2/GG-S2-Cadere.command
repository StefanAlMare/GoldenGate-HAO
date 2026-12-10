#!/bin/bash
# GG-S2-Cadere r1 (09.12, GG-ISS-028/043, după GG-S2-Dupa 22:14 FAIL) — DOAR CITIRE. O singură parolă (MacBook), fără sudo, ~1 min.
# Dupa: camera a mers, dar com.apple.cmio.registerassistantservice a căzut la 22:10:12, în timpul probei, iar pastila verde a
# rămas după închiderea lui Photo Booth (urma căderii: „crash recovery” reînregistrează camera, GG-ISS-043). Jurnalul gărzii
# GG_E_GLPIN nu se poate citi (mesajele adaptorului din cache: <compose failure [shared UUID]>), deci criteriul e raportul:
#   1  rapoartele de cădere de la pornire ale familiei camerei (cmio, VDC/UVC/AppleCamera, avconferenced, Continuity, Photo
#      Booth), copiate pe iMac: excepția, firul căzut, adresa moartă (offsetul de pagină 0x72d = destructorul GeForceGLDriver
#      +0x27172d din GG-ISS-028?), imaginile din proces (adaptorul S2 17B4A9E9 încărcat? driverele GL?)
#   2  cine ține camera acum (pastila): procesele camerei și jurnalul lor din ultimele 15 min (cuvinte: camera, running, indicator)
#   3  sharingd: rulează de la pornire, fără cădere? (legătura „Rețea” ↔ GG-ISS-036)
# Nimic nu se instalează sau se modifică. Rezultate: rapoarte/S2-cadere-<ora>/.
set -u
G="$HOME/Desktop/Golden"; R="$G/GG-ETAPA2"; S=$(date +%Y%m%d-%H%M%S); OUT="$R/rapoarte/S2-cadere-$S"; CP="/tmp/gg-s2cad-%C"
mkdir -p "$OUT/ips" || { echo "STOP: nu pot crea $OUT"; exit 1; }
IPS=$(cat <<'SET'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
b=$(sysctl -n kern.boottime | sed -E 's/^\{ sec = ([0-9]+),.*/\1/'); touch -t "$(date -r "$b" +%Y%m%d%H%M.%S)" /tmp/gg-s2c-boot.$$
for d in "$HOME/Library/Logs/DiagnosticReports" /Library/Logs/DiagnosticReports; do
  [ -d "$d" ] && find "$d" -maxdepth 1 -name '*.ips' -newer /tmp/gg-s2c-boot.$$ 2>/dev/null | grep -i -E 'cmio|registerassistant|VDC|UVC|AppleCamera|avconferenced|Continuity|Photo Booth|sharingd|FaceTime'
done > /tmp/gg-s2c-list.$$
tar -cf - -T /tmp/gg-s2c-list.$$ 2>/dev/null
rm -f /tmp/gg-s2c-boot.$$ /tmp/gg-s2c-list.$$
SET
)
NOW=$(cat <<'SET'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
b=$(sysctl -n kern.boottime | sed -E 's/^\{ sec = ([0-9]+),.*/\1/'); a=$(date -r "$b" '+%Y-%m-%d %H:%M:%S')
echo "  pornire: $a"
echo "  procesele camerei și ale bării de meniu (pid | utilizator | pornit | nume):"
ps -axo pid=,user=,lstart=,comm= | awk '{n=$NF; sub(/.*\//, "", n)} n ~ /cmio|registerassistant|VDC|UVC|AppleCamera|avconferenced|Continuity|Booth|FaceTime|ControlCenter|sharingd/ {printf "    %6s | %-22s | %s %s %s | %s\n", $1, $2, $5, $4, $6, n}'
echo "  sharingd: $(pgrep -x sharingd | head -1 | xargs -I{} ps -o lstart= -p {}) (pornirea sistemului: $a)"
log show --last 20m --style compact --info --predicate 'process CONTAINS[c] "cmio" OR process CONTAINS[c] "registerassistant" OR process CONTAINS "VDC" OR process CONTAINS "UVC" OR process CONTAINS "AppleCamera" OR process == "avconferenced" OR process CONTAINS "Continuity" OR process == "Photo Booth" OR process == "ControlCenter" OR subsystem BEGINSWITH "com.apple.cmio"' 2>/dev/null | grep -v -E '^(Timestamp|Filtering)' > /tmp/gg-s2c-log.$$
echo "  jurnalul camerei, ultimele 20 min: $(grep -c . /tmp/gg-s2c-log.$$) linii; pe proces:"
awk '{p=$4; sub(/\[.*/, "", p); if (p ~ /^[A-Za-z]/) c[p]++} END {for (p in c) printf "    %6d %s\n", c[p], p}' /tmp/gg-s2c-log.$$ | sort -rn | head -12
echo "  ilizibile (<compose failure>): $(grep -c 'compose failure' /tmp/gg-s2c-log.$$)"
echo "  ultimele 18 linii despre cameră/indicator/rulare/eroare:"
grep -i -E 'camera|indicator|sensor|running|isrunning|inuse|in use|attribution|recovery|crash|error|fault' /tmp/gg-s2c-log.$$ | grep -v 'compose failure' | tail -18 | cut -c1-230 | sed 's/^/    /'
echo "GG_S2C_LOG_BEGIN"; cat /tmp/gg-s2c-log.$$; echo "GG_S2C_LOG_END"
rm -f /tmp/gg-s2c-log.$$
SET
)
PYIPS=$(cat <<'SET'
import json, os, sys
d = sys.argv[1]; fs = sorted(f for f in os.listdir(d) if f.endswith('.ips'))
print('  rapoarte copiate: %d' % len(fs))
for f in fs:
    t = open(os.path.join(d, f), encoding='utf-8', errors='replace').read().split('\n', 1)
    try: h = json.loads(t[0]); b = json.loads(t[1])
    except Exception as e: print('  %s: ilizibil (%s)' % (f, e)); continue
    e = b.get('exception', {}); imgs = b.get('usedImages', []); ths = b.get('threads') or []; ft = b.get('faultingThread', 0)
    th = ths[ft] if ft < len(ths) else {}
    rip = (th.get('threadState', {}).get('rip') or {}).get('value')
    print('  --- %s' % f)
    print('    %s | %s pid %s (pornit %s) | %s %s | %s' % (h.get('timestamp'), b.get('procName'), b.get('pid'), b.get('procLaunch'), e.get('type'), e.get('subtype', ''), (b.get('termination') or {}).get('indicator', '')))
    if isinstance(rip, int):
        print('    rip %#x | offset de pagină %#x %s | rip - 0x27172d = %#x (%s)' % (rip, rip & 0xfff, '(= 0x72d, semnătura GeForceGLDriver din GG-ISS-028)' if rip & 0xfff == 0x72d else '', rip - 0x27172d, 'aliniat la pagină' if (rip - 0x27172d) & 0xfff == 0 else 'nealiniat'))
    print('    firul căzut %s (%s):' % (ft, th.get('queue', th.get('name', ''))))
    for x in (th.get('frames') or [])[:10]:
        im = imgs[x['imageIndex']] if 'imageIndex' in x and x['imageIndex'] < len(imgs) else {}
        print('      %-34s %-56s +%#x' % ((im.get('name') or str(im.get('path', '?'))).split('/')[-1][:34], (x.get('symbol') or '?')[:56], x.get('imageOffset', 0)))
    names = [(im.get('name') or str(im.get('path', ''))).split('/')[-1] for im in imgs]
    uu = [str(im.get('uuid', '')).upper() for im in imgs]
    print('    imagini: %d | adaptorul S2 17B4A9E9: %s | libGGMetalABI (după nume): %s | GL: %s' % (len(imgs),
          'DA' if any(u.startswith('17B4A9E9') for u in uu) else 'nu', 'DA' if any('GGMetalABI' in n for n in names) else 'nu',
          ', '.join(sorted(set(n for n in names if 'GL' in n or 'libclh' in n or 'MTLDriver' in n)))[:200] or 'niciunul'))
    vr = b.get('vmRegionInfo')
    if vr: print('    vmRegionInfo: ' + ' / '.join(l.strip() for l in str(vr).split('\n') if l.strip())[:300])
SET
)
{
echo "GG_S2_CADERE start $(date '+%F %T')"
. "$G/GG-RETEA/gg-macbook.sh" || { echo "STOP: lipsește GG-RETEA/gg-macbook.sh"; exit 1; }
gg_mb_gaseste "${1:-}" || { echo "STOP: MacBook-ul nu a fost găsit în rețea"; exit 1; }; TARGET="$GG_MB_TINTA"
ssh -o ControlMaster=yes -o ControlPath="$CP" -o ControlPersist=10m -o ConnectTimeout=30 "${GG_MB_SSHID[@]}" -fN "$TARGET" || { echo "STOP: SSH"; exit 1; }
SS=(ssh -o ControlPath="$CP" "${GG_MB_SSHID[@]}" "$TARGET")
echo "=== 1: rapoartele de cădere de la pornire (familia camerei, sharingd)"
"${SS[@]}" 'bash -s' <<<"$IPS" | (cd "$OUT/ips" && tar -xf - 2>/dev/null)
find "$OUT/ips" -name '*.ips' -type f -exec mv {} "$OUT/ips/" \; 2>/dev/null
/usr/bin/python3 -I -c "$PYIPS" "$OUT/ips" 2>&1 | head -120
echo "=== 2: cine ține camera acum (pastila) și 3: sharingd"
perl -e 'alarm 240; exec @ARGV' "${SS[@]}" 'bash -s' <<<"$NOW" > "$OUT/now.txt"
sed '/^GG_S2C_LOG_BEGIN$/,/^GG_S2C_LOG_END$/d' "$OUT/now.txt"
sed -n '/^GG_S2C_LOG_BEGIN$/,/^GG_S2C_LOG_END$/p' "$OUT/now.txt" | sed '1d;$d' > "$OUT/jurnal-camera.txt"; rm -f "$OUT/now.txt"
ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1
echo "Raport: $OUT/raport.txt"
echo "GG_S2_CADERE_END $(date '+%F %T')"
} 2>&1 | tee "$OUT/raport.txt"

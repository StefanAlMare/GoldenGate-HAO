#!/bin/bash
# GG-R6E-Diag — diagnostic DOAR CITIRE (09.12 02:30) după acceptarea R6E (Acceptare-20261209-021413): citește crash-urile reale rămase
# de la pornirea pe R6E: com.apple.cmio.registerassistantservice (2, unul în proba camerei; GG-ISS-028), WallpaperAgent (01:26),
# MTLCompilerService (10, 01:37–01:38), findmylocateagent; plus orice .panic. Copiate pe iMac și citite: primele cadre ale firului
# căzut, excepția, motivul terminării. sharingd (AirDrop) e urmărit în firul lui și nu se citește aici.
# Nimic scris pe MacBook în afara /tmp/ggd3-*. Parola MacBook-ului o dată. ~1 min.
set -u
G="$HOME/Desktop/Golden"; R="$G/GG-R6C"; TS=$(date +%Y%m%d-%H%M%S)
OUT="$R/rapoarte/Diag-R6E-$TS.txt"; D="$R/rapoarte/Diag-R6E-$TS"; mkdir -p "$D" || exit 1
. "$G/GG-RETEA/gg-macbook.sh" || { echo "STOP: lipsește ~/Desktop/Golden/GG-RETEA/gg-macbook.sh"; exit 1; }; GG_MB_ORA=0
CP="/tmp/gg-lsslice-%C"
gg_mb_gaseste "${1:-}" || { echo "STOP: MacBook-ul nu a fost găsit"; exit 1; }; T=$GG_MB_TINTA
SSH=(ssh -o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=20 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=40m "${GG_MB_SSHID[@]}" "$T")
read -r -d '' REM <<'EOF'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
B=$(sysctl -n kern.boottime | sed -n 's/^{ sec = \([0-9]*\),.*/\1/p'); BS=$(date -r "$B" '+%Y-%m-%d %H:%M:%S'); echo "pornit: $BS"
for d in "$HOME/Library/Logs/DiagnosticReports" /Library/Logs/DiagnosticReports /Library/Logs/DiagnosticReports/Retired; do find "$d" -maxdepth 1 -type f -newermt "$BS" 2>/dev/null; done | sort > /tmp/ggd3-all.txt
echo "rapoarte în fereastră: $(wc -l < /tmp/ggd3-all.txt | tr -d ' ')"
: > /tmp/ggd3-copy.txt
grep -i -E 'panic|/Kernel' /tmp/ggd3-all.txt >> /tmp/ggd3-copy.txt
for p in com.apple.cmio.registerassistantservice WallpaperAgent MTLCompilerService findmylocateagent VDCAssistant avconferenced; do
  grep "/$p[-_.]" /tmp/ggd3-all.txt | head -2 >> /tmp/ggd3-copy.txt
  grep "/$p[-_.]" /tmp/ggd3-all.txt | tail -1 >> /tmp/ggd3-copy.txt
done
sort -u /tmp/ggd3-copy.txt -o /tmp/ggd3-copy.txt
echo "copiate: $(wc -l < /tmp/ggd3-copy.txt | tr -d ' ')"; sed 's/^/  /' /tmp/ggd3-copy.txt
echo "--- ultimele porniri și opriri"
last reboot shutdown 2>/dev/null | head -6 | sed 's/^/  /'
echo GGD3_REMOTE_END
EOF
{
echo "GG_R6E_DIAG start $(date '+%F %T') · țintă $T"
"${SSH[@]}" true || { echo "STOP: MacBook-ul nu răspunde prin SSH"; exit 1; }
printf '%s\n' "$REM" | "${SSH[@]}" 'bash -s' 2>&1
"${SSH[@]}" 'test -s /tmp/ggd3-copy.txt && tr "\n" "\0" < /tmp/ggd3-copy.txt | xargs -0 tar czf - 2>/dev/null' | tar xzf - -C "$D" 2>/dev/null
"${SSH[@]}" 'rm -f /tmp/ggd3-all.txt /tmp/ggd3-copy.txt' 2>/dev/null
echo "copiat pe iMac: $(find "$D" -type f | wc -l | tr -d ' ') fișiere în $D"
find "$D" -type f \( -name '*.ips' -o -name '*.panic' \) -print0 | sort -z | while IFS= read -r -d '' f; do /opt/local/bin/python3.14 -I - "$f" <<'PYX' 2>&1
import json, re, sys
p = sys.argv[1]; name = p.split('/')[-1]
raw = open(p, errors='replace').read()
head, _, body = raw.partition('\n')
try: j = json.loads(body)
except Exception: j = None
if j is None:
    m = re.search(r'"panicString"\s*:\s*"((?:[^"\\]|\\.){0,1600})', raw)
    print('  ' + name + ' (text)'); print('      ' + (m.group(1).replace('\\n', '\n      ') if m else raw[:800].replace('\n', '\n      '))); sys.exit()
if 'panicString' in j:
    print('  ' + name + ' PANIC'); print('      ' + j['panicString'][:1800].replace('\n', '\n      '))
    for k in ('panickedThread', 'macOSPanicString'):
        if k in j: print('      %s: %s' % (k, str(j[k])[:300]))
    sys.exit()
imgs = j.get('usedImages', []); ft = j.get('faultingThread', 0); ths = j.get('threads') or []
th = ths[ft] if ft < len(ths) else {}
ex = j.get('exception', {}); term = j.get('termination', {})
print('  ' + name, j.get('procName'), ex.get('type'), ex.get('signal'), ex.get('subtype', ''), '| term:', term.get('indicator', ''), str(term.get('reasons', ''))[:200])
asi = j.get('asi')
if asi: print('      asi:', json.dumps(asi)[:400])
for fr in th.get('frames', [])[:14]:
    ii = fr.get('imageIndex'); im = imgs[ii] if ii is not None and ii < len(imgs) else {}
    print('      ', im.get('name') or im.get('uuid', '?'), fr.get('symbol', '?'), hex(fr.get('imageOffset', 0)))
PYX
done
echo "GG_R6E_DIAG_END $(date '+%F %T')"
} 2>&1 | tee "$OUT"
echo "Raport: $OUT"; echo "Spune-mi „Gata”."

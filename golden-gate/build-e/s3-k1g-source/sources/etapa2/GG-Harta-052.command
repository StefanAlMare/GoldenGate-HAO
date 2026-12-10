#!/bin/bash
# GG-Harta-052 r1 (09.12 23:35, GG-ISS-052) — DOAR CITIRE. O singură parolă (MacBook), fără sudo, ~1 min.
# Alex a deschis Vremea pe MacBook (meniul principal, mini-harta activă) pe S2. Pe R6E, Vremea doborâse MTLCompilerService
# de 10 ori (llvm::parseBitcodeFile din libLLVM 3802, prin învelișul PSP GeForceAIRPlugin). Proba citește, fără să atingă nimic:
#   1  procesele Vremii și ale MTLCompilerService (pid, de când rulează, de câte ori a repornit serviciul);
#   2  rapoartele de cădere de la pornire (MTLCompilerService, Weather, orice proces din coaliția com.apple.weather), copiate pe iMac;
#   3  jurnalul Vremii și al MTLCompilerService din ultimele 20 min (doar liniile de eroare; cele din cache pot fi ilizibile, ISS-057).
# Rezultate: GG-ETAPA2/rapoarte/Harta-052-<ora>/. Ultima linie: GG_HARTA_052=<verdict>.
set -u
G="$HOME/Desktop/Golden"; R="$G/GG-ETAPA2"; S=$(date +%Y%m%d-%H%M%S); OUT="$R/rapoarte/Harta-052-$S"; CP="/tmp/gg-h052-%C"
mkdir -p "$OUT/ips" || { echo "STOP: nu pot crea $OUT"; exit 1; }
REM=$(cat <<'SET'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
b=$(sysctl -n kern.boottime | sed -E 's/^\{ sec = ([0-9]+),.*/\1/'); BA=$(date -r "$b" '+%Y-%m-%d %H:%M:%S')
echo "=== 0: sistemul"
echo "  pornire: $BA | acum $(date '+%F %T') | macOS $(sw_vers -productVersion) $(sw_vers -buildVersion) | snapshot: $(diskutil info / 2>/dev/null | awk -F': *' '/Snapshot UUID/{print $2; exit}')"
echo "=== 1: procesele"
ps -axo pid=,etime=,%cpu=,rss=,command= | grep -E '/(Weather|MTLCompilerService)( |$)|Weather\.app/' | grep -v grep | cut -c1-200 | sed 's/^/  /'
[ -n "$(pgrep -x Weather)" ] && echo "  Vremea: RULEAZĂ (pid $(pgrep -x Weather | tr '\n' ' '))" || echo "  Vremea: NU rulează"
echo "  MTLCompilerService în viață: $(pgrep -x MTLCompilerService | wc -l | tr -d ' ')"
echo "=== 2: rapoartele de cădere de la pornire"
touch -t "$(date -r "$b" +%Y%m%d%H%M.%S)" /tmp/gg-h052-boot.$$
U="$HOME/Library/Logs/DiagnosticReports"; L=/Library/Logs/DiagnosticReports
for d in "$U" "$L"; do [ -d "$d" ] && find "$d" -maxdepth 1 -name '*.ips' -newer /tmp/gg-h052-boot.$$ 2>/dev/null; done | sed -E 's#.*/##; s/-20[0-9]{2}-.*//' | sort | uniq -c | sort -rn | head -20 | sed 's/^/  /'
n=$(for d in "$U" "$L"; do [ -d "$d" ] && find "$d" -maxdepth 1 -name '*.ips' -newer /tmp/gg-h052-boot.$$ 2>/dev/null; done | grep -c -E '/MTLCompilerService-')
echo "GG_H052_MTLCS_CRASHES=$n"
rm -f /tmp/gg-h052-boot.$$
echo "=== 3: jurnalul din ultimele 20 min (Vremea, MTLCompilerService), doar erori"
log show --last 20m --style compact --info --predicate 'process == "Weather" OR process == "MTLCompilerService" OR (process == "ReportCrash" AND eventMessage CONTAINS[c] "MTLCompilerService")' 2>/dev/null > /tmp/gg-h052-l.$$
echo "  linii: $(grep -c . /tmp/gg-h052-l.$$), ilizibile (șiruri din cache): $(grep -c 'compose failure' /tmp/gg-h052-l.$$)"
grep -v 'compose failure' /tmp/gg-h052-l.$$ | grep -i -E 'error|fault|fail|crash|interrupt|invalid|compil|XPC' | tail -16 | cut -c1-230 | sed 's/^/    /'
rm -f /tmp/gg-h052-l.$$
SET
)
IPS=$(cat <<'SET'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
b=$(sysctl -n kern.boottime | sed -E 's/^\{ sec = ([0-9]+),.*/\1/'); touch -t "$(date -r "$b" +%Y%m%d%H%M.%S)" /tmp/gg-h052-boot.$$
U="$HOME/Library/Logs/DiagnosticReports"; L=/Library/Logs/DiagnosticReports
for d in "$U" "$L"; do [ -d "$d" ] && find "$d" -maxdepth 1 -name '*.ips' -newer /tmp/gg-h052-boot.$$ 2>/dev/null; done > /tmp/gg-h052-all.$$
{ grep -E '/(MTLCompilerService|Weather)-' /tmp/gg-h052-all.$$; while IFS= read -r f; do grep -l -m1 'com.apple.weather' "$f" 2>/dev/null; done < /tmp/gg-h052-all.$$; } | sort -u > /tmp/gg-h052-list.$$
tar -cf - -T /tmp/gg-h052-list.$$ 2>/dev/null
rm -f /tmp/gg-h052-boot.$$ /tmp/gg-h052-all.$$ /tmp/gg-h052-list.$$
SET
)
PYIPS=$(cat <<'SET'
import json, os, sys
d = sys.argv[1]; fs = sorted(f for f in os.listdir(d) if f.endswith('.ips'))
by = {}
for f in fs: by.setdefault(f.split('-20')[0], []).append(f)
print('  rapoarte copiate: %d (%s)' % (len(fs), ', '.join('%s %d' % (k, len(v)) for k, v in sorted(by.items()))))
for k, v in sorted(by.items()):
    for f in (v[:1] + v[-1:] if len(v) > 1 else v):
        t = open(os.path.join(d, f), encoding='utf-8', errors='replace').read().split('\n', 1)
        try: h = json.loads(t[0]); b = json.loads(t[1])
        except Exception as e: print('  %s: ilizibil (%s)' % (f, e)); continue
        e = b.get('exception', {}); imgs = b.get('usedImages', []); ths = b.get('threads') or []; ft = b.get('faultingThread', 0)
        th = ths[ft] if ft < len(ths) else {}
        print('  --- %s | %s pid %s | %s %s | resp %s | coaliție %s' % (f, b.get('procName'), b.get('pid'), e.get('type'), e.get('subtype', ''), b.get('responsibleProc'), b.get('coalitionName')))
        st = th.get('threadState', {})
        print('    rip %s rax %s rdi %s rsi %s rdx %s' % tuple(hex((st.get(r) or {}).get('value', 0)) for r in ('rip', 'rax', 'rdi', 'rsi', 'rdx')))
        for x in (th.get('frames') or [])[:12]:
            im = imgs[x['imageIndex']] if 'imageIndex' in x and x['imageIndex'] < len(imgs) else {}
            print('      %-30s %-60s +%#x' % ((im.get('name') or str(im.get('path', '?'))).split('/')[-1][:30], (x.get('symbol') or '?')[:60], x.get('imageOffset', 0)))
SET
)
{
echo "GG_HARTA_052 start $(date '+%F %T')"
. "$G/GG-RETEA/gg-macbook.sh" || { echo "STOP: lipsește GG-RETEA/gg-macbook.sh"; exit 1; }
gg_mb_gaseste "${1:-}" || { echo "STOP: MacBook-ul nu a fost găsit în rețea"; exit 1; }; TARGET="$GG_MB_TINTA"
ssh -o ControlMaster=yes -o ControlPath="$CP" -o ControlPersist=5m -o ConnectTimeout=30 "${GG_MB_SSHID[@]}" -fN "$TARGET" || { echo "STOP: SSH"; exit 1; }
SS=(ssh -o ControlPath="$CP" "${GG_MB_SSHID[@]}" "$TARGET")
perl -e 'alarm 240; exec @ARGV' "${SS[@]}" 'bash -s' <<<"$REM"
echo "=== 2b: rapoartele Vremii și ale MTLCompilerService de la pornire, copiate pe iMac"
"${SS[@]}" 'bash -s' <<<"$IPS" | (cd "$OUT/ips" && tar -xf - 2>/dev/null)
find "$OUT/ips" -name '*.ips' -type f -exec mv {} "$OUT/ips/" \; 2>/dev/null
/usr/bin/python3 -I -c "$PYIPS" "$OUT/ips" 2>&1 | head -80
ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1
echo "GG_HARTA_052_END $(date '+%F %T')"
} 2>&1 | tee "$OUT/raport.txt"
echo; echo "Raport: $OUT/raport.txt"
n=$(grep -m1 -o 'GG_H052_MTLCS_CRASHES=[0-9]*' "$OUT/raport.txt" | cut -d= -f2)
if [ -z "$n" ]; then v="NEDETERMINAT (vezi raportul)"; elif [ "$n" = 0 ]; then v="MTLCompilerService NU a căzut de la pornire"; else v="MTLCompilerService a căzut de $n ori de la pornire"; fi
echo "GG_HARTA_052=$v" | tee -a "$OUT/raport.txt"

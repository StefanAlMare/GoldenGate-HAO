#!/bin/bash
# GG-ISS076-Sonda3 r1 — comanda 30: pe ce își consumă procesorul aplicațiile Telefon și FaceTime pe MacBook (GG-ISS-076).
# Comanda 29 a arătat: cache-ul AOT nu schimbă nimic (încărcarea lui durează 3–11 ms); doar executabilul principal e cod arm64 (oaspete HAO),
# restul e nativ; totuși Telefon consumă ~20 s de procesor în primele 32 s, FaceTime ~10 s. Proba aceasta află:
#   1. dacă consumul continuă după pornire (buclă) sau se oprește (CPU la fiecare 10 s, 130 s), și pe ce fir (ps -M la 30 s și 120 s);
#   2. ce funcții sunt pe procesor (sample 5 s, la 20 s și la 110 s; cu sudo, doar citire);
#   3. câte treceri nativ→oaspete prin excepție NX și câte apeluri oaspete→nativ face HAO (HAO_NX_STATS=1, HAO_BRIDGE_STATS=1, doar pentru
#      aceste lansări, prin open --env; nimic nu rămâne în sistem);
#   4. comparația cu aplicația Telefon nativă de pe iMac (macOS 26), doar dacă nu e deja deschisă acolo.
# Nu instalează nimic, fără apeluri. Ferestrele Telefon și FaceTime apar pe MacBook și se închid singure (~6 min; nu atinge MacBook-ul).
# Raport: ~/Desktop/Golden/GG-ETAPA2/rapoarte/ISS076-Sonda3-<ora>.txt (+ dosar). Linia finală: GG_ISS076_SONDA3=PASS|FAIL.
set -u
G="$HOME/Desktop/Golden"; R="$G/GG-ETAPA2"; mkdir -p "$R/rapoarte"; T="${1:-}"
S=$(date +%Y%m%d-%H%M%S); OUT="$R/rapoarte/ISS076-Sonda3-$S.txt"; D="$R/rapoarte/ISS076-Sonda3-$S"; mkdir -p "$D"
PY=/opt/local/bin/python3.14; [ -x "$PY" ] || PY=/usr/bin/python3
S14=60BE1E0E-F680-436B-AFED-B491EA9ACEEF
. "$G/GG-RETEA/gg-macbook.sh" || { echo "STOP: lipsește ~/Desktop/Golden/GG-RETEA/gg-macbook.sh"; exit 1; }; GG_MB_ORA=0
CP="/tmp/gg-iss076c-%C"; PASS=0; FAIL=0; NV=0; PW=""; VT="?"; VF="?"; VI="?"; VC="?"
ok(){ PASS=$((PASS+1)); echo "PASS  $*"; }; ko(){ FAIL=$((FAIL+1)); echo "FAIL  $*"; }; nv(){ NV=$((NV+1)); echo "NOT_VERIFIED  $*"; }; inf(){ echo "INFO  $*"; }
r(){ perl -e 'alarm shift; exec @ARGV' "$1" "${SSH[@]}" "export PATH=/usr/bin:/bin:/usr/sbin:/sbin; $2" 2>/dev/null; }
rb(){ perl -e 'alarm shift; exec @ARGV' "$1" "${SSH[@]}" "export PATH=/usr/bin:/bin:/usr/sbin:/sbin; /bin/bash -s" 2>/dev/null <<< "$2"; }
curata(){ [ -n "${SSH+x}" ] && r 30 'pkill -x Phone 2>/dev/null; pkill -x FaceTime 2>/dev/null; rm -rf /tmp/gg-s3; true' < /dev/null >/dev/null
  [ -n "$PW" ] && [ -n "${SSH+x}" ] && printf '%s\n' "$PW" | perl -e 'alarm 30; exec @ARGV' "${SSH[@]}" "sudo -S -p '' -k true" > /dev/null 2>&1; PW=""; }
fin(){ curata; echo "=== rezumat Sonda3: PASS $PASS / FAIL $FAIL / NOT_VERIFIED $NV"
  echo "GG_S3_TELEFON=${VT}"; echo "GG_S3_FACETIME=${VF}"; echo "GG_S3_IMAC=${VI}"; echo "GG_S3_CONCLUZIE=${VC}"
  [ "$FAIL" = 0 ] && echo "GG_ISS076_SONDA3=PASS" || echo "GG_ISS076_SONDA3=FAIL"
  echo "Raport: $OUT"; echo "GG_ISS076_END $(date '+%F %T')"; echo "Spune-mi „Gata”."; ssh -O exit -o ControlPath="$CP" "$T" >/dev/null 2>&1
  exec >/dev/null 2>&1; i=0
  if [ -n "${OP:-}" ]; then while kill -0 "$OP" 2>/dev/null && [ $i -lt 150 ]; do sleep 0.1; i=$((i+1)); done; else sleep 3; fi; }
stop(){ ko "$*"; fin; exit 1; }
exec > >(while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done | tee "$OUT") 2>&1
OP=$!
exec 7>&1
echo "GG_ISS076_SONDA3 r1 start $(date '+%F %T')"
spune(){ local n i=0 m; n=$(( $(cat "$D/.nq" 2>/dev/null || echo 0) + 1 )); echo "$n" > "$D/.nq"; m=">>> [$n] $*"; printf '%s\n' "$m" >&7
  while [ $i -lt 80 ]; do grep -qF -- "$m" "$OUT" 2>/dev/null && break; sleep 0.1; i=$((i + 1)); done; sleep 0.2; }

echo "=== pas 0: intrări"
[ -x "$PY" ] || stop "lipsește python ($PY)"
DP=$(pgrep -f 'GG-S1[1-4]-(Dupa|Restart|Instalare|Pregatire)\.command|GG-S12-GardaAVC-Calificare\.command|GG-ISS0(68|76)-Sonda[12]\.command' | tr '\n' ' ')
[ -z "${DP// /}" ] || stop "altă probă rulează încă pe iMac (pid $DP); las-o să termine, apoi pornește din nou"
gg_mb_gaseste "$T" || { echo "GG_ISS076_END (MacBook negăsit)"; exit 1; }; T=$GG_MB_TINTA
SSH=(ssh -o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=20 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=30m "${GG_MB_SSHID[@]}" "$T")
SCP=(scp -q -o ControlPath="$CP" "${GG_MB_SSHID[@]}")
spune "Parola MacBook-ului pentru SSH (o singură dată):"
"${SSH[@]}" true || { echo "STOP: conectarea SSH la $T nu a reușit; pe MacBook nu s-a pornit nimic"; exit 1; }
gg_mb_noteaza "$(r 20 'scutil --get LocalHostName' < /dev/null)"
busy=$(r 20 'pgrep -f "Developer/GG-[A-Z0-9]+[-/]|gg_userservice_relay|/tmp/gg-(a28|dif|s8|s9|s16|avcq|s2|s3)" | tr "\n" " "' < /dev/null)
[ -z "${busy// /}" ] || stop "pe MacBook rulează altă probă (pid $busy); n-o întrerup"
SNAP=$(r 20 'diskutil info / | awk -F": *" "/Snapshot UUID/{print \$2; exit}"' < /dev/null)
[ "$SNAP" = "$S14" ] && ok "MacBook pornit din S14 (${S14:0:8})" || stop "MacBook-ul nu e pornit din S14 (snapshot ${SNAP:-?})"
for n in 1 2 3; do printf '\a\n  Parola MacBook-ului pentru sudo (doar pentru sample; nu se afișează și nu se salvează): ' > /dev/tty; IFS= read -r -s PW < /dev/tty; echo > /dev/tty
  printf '%s\n' "$PW" | perl -e 'alarm 60; exec @ARGV' "${SSH[@]}" "sudo -S -p '' -k -v" > /dev/null 2>&1 && break; echo "  sudo a refuzat parola (încercarea $n din 3)"; PW=""; done
[ -n "$PW" ] && ok "sudo acceptat (doar pentru sample)" || nv "fără sudo: sample nu va rula, restul probei da"
LD=$(r 20 'sysctl -n vm.loadavg' < /dev/null); inf "încărcarea MacBook-ului acum: ${LD:-?}"

echo "=== pas 1: lansările pe MacBook (2 × ~2 min 20 s)"
rb 20 'mkdir -p /tmp/gg-s3 && cat > /tmp/gg-s3/run3.sh <<"EOS"
#!/bin/bash
# $1 bundle id, $2 proces, $3 eticheta; parola pe stdin (doar pentru sample)
b=$1; p=$2; t=$3; D=/tmp/gg-s3; IFS= read -r PW
pkill -x "$p" 2>/dev/null; i=0; while pgrep -x "$p" >/dev/null && [ $i -lt 50 ]; do sleep 0.2; i=$((i+1)); done
sleep 4
e0=$(perl -MTime::HiRes=time -e "printf q(%.3f), time")
el(){ perl -MTime::HiRes=time -e "printf q(%.1f), time - \$ARGV[0]" "$e0"; }
echo "T0 $(date "+%Y-%m-%d %H:%M:%S") $e0 LOAD $(sysctl -n vm.loadavg)"
open -b "$b" --env HAO_NX_STATS=1 --env HAO_BRIDGE_STATS=1 --stderr "$D/$t.err"; echo "ORC $?"
pid=""; for k in 1 2 3 4 5 6 7 8 9 10; do sleep 0.5; pid=$(pgrep -x "$p" | head -1); [ -n "$pid" ] && break; done
echo "PID $pid"
if [ -n "$pid" ]; then
  for k in 1 2 3 4 5 6 7 8 9 10 11 12 13; do
    w=$(perl -e "printf q(%.2f), \$ARGV[0] * 10 - \$ARGV[1]" "$k" "$(el)"); perl -e "select(undef, undef, undef, \$ARGV[0]) if \$ARGV[0] > 0" "$w"
    echo "CPU $(el) $(ps -o time=,rss= -p "$pid" 2>/dev/null | tr -s " ")"
    if [ "$k" = 2 ] || [ "$k" = 11 ]; then
      if [ -n "$PW" ]; then printf "%s\n" "$PW" | sudo -S -p "" /usr/bin/sample "$pid" 5 -mayDie -file "$D/$t-s$((k * 10)).txt" > "$D/$t-s$((k * 10)).log" 2>&1; echo "SAMPLE $((k * 10)) rc=$? la $(el) s"; fi
    fi
    if [ "$k" = 3 ] || [ "$k" = 12 ]; then ps -M -p "$pid" 2>/dev/null | sed "s/^/THR$((k * 10)) /"; fi
  done
fi
pkill -x "$p" 2>/dev/null; sleep 1
[ -n "$PW" ] && printf "%s\n" "$PW" | sudo -S -p "" /bin/chmod 644 "$D"/*.txt > /dev/null 2>&1
PW=""
echo SFARSIT
EOS
chmod 755 /tmp/gg-s3/run3.sh && echo GATA' < /dev/null | grep -q GATA || stop "scriptul de lansare nu a putut fi pus în /tmp/gg-s3 pe MacBook"
lansare(){ # $1 bundle, $2 proces, $3 eticheta
  printf '%s\n' "$PW" | perl -e 'alarm 400; exec @ARGV' "${SSH[@]}" "export PATH=/usr/bin:/bin:/usr/sbin:/sbin; /bin/bash /tmp/gg-s3/run3.sh $1 $2 $3" > "$D/run-$3.txt" 2>/dev/null
  echo "  $2: $(grep -a -c '^CPU ' "$D/run-$3.txt") măsurători CPU, $(grep -a -c '^SAMPLE ' "$D/run-$3.txt") sample, $(grep -a -c '^THR' "$D/run-$3.txt") linii de fire"
  for f in "$3.err" "$3-s20.txt" "$3-s110.txt" "$3-s20.log" "$3-s110.log"; do "${SCP[@]}" "$T:/tmp/gg-s3/$f" "$D/" 2>/dev/null; done
}
lansare com.apple.mobilephone Phone Telefon
lansare com.apple.FaceTime FaceTime FaceTime

echo "=== pas 2: Telefon nativ pe iMac (macOS 26), pentru comparație"
if [ "$(uname -m)" != x86_64 ]; then inf "iMac-ul nu e Intel ($(uname -m)): comparația nu e relevantă, o sar"; VI="sărit (iMac $(uname -m))"
elif pgrep -x Phone > /dev/null; then inf "Telefon e deja deschis pe iMac: nu-l închid, sar comparația"; VI="sărit (Telefon deschis pe iMac)"
else
  e0=$(perl -MTime::HiRes=time -e 'printf q(%.3f), time'); open -b com.apple.mobilephone; sleep 32
  ip=$(pgrep -x Phone | head -1); IC=$(ps -o time=,rss= -p "${ip:-0}" 2>/dev/null | tr -s ' '); [ -n "$ip" ] && kill "$ip" 2>/dev/null
  echo "IMAC $IC" > "$D/imac.txt"; VI="Telefon nativ pe iMac ($(sysctl -n machdep.cpu.brand_string 2>/dev/null)): după 32 s CPU/RSS ${IC:-?}"; inf "${VI}"
fi

echo "=== pas 3: analiza"
"$PY" -I - "$D" > "$D/analiza.txt" 2>&1 <<'PYEOF'
import os, re, sys, collections
D = sys.argv[1]
def cpu(s):
    v = 0.0
    for x in s.replace(',', '.').split(':'): v = v * 60 + float(x)
    return v
out = {}
for app in ('Telefon', 'FaceTime'):
    p = os.path.join(D, 'run-%s.txt' % app)
    if not os.path.exists(p): print('APP %s lipsește' % app); continue
    L = open(p, errors='replace').read().split('\n')
    pts = []
    for l in L:
        m = re.match(r'CPU ([\d.]+) +(\d+:[\d:.,]+) +(\d+)', l)
        if m: pts.append((float(m.group(1)), cpu(m.group(2)), int(m.group(3)) / 1024))
    seg = lambda a, b: [x for x in pts if a <= x[0] <= b]
    def rate(a, b):
        s = seg(a, b)
        return (s[-1][1] - s[0][1]) / (s[-1][0] - s[0][0]) if len(s) >= 2 and s[-1][0] > s[0][0] else None
    r1, r2 = rate(0, 32), rate(60, 135)
    tl = ' '.join('%.0fs:%.1f' % (t, c) for t, c, _ in pts)
    print('CPU %s %s' % (app, tl))
    thr = {}
    for l in L:
        m = re.match(r'THR(\d+) (.*)$', l)
        if not m or 'USER' in m.group(2): continue
        tk = m.group(2).split()
        tm = [x for x in tk if re.fullmatch(r'\d+:\d+[.,]\d+', x)]
        fl = [x for x in tk if re.fullmatch(r'\d+[.,]\d+', x)]
        if len(tm) >= 2 and fl: thr.setdefault(m.group(1), []).append((cpu(tm[0]) + cpu(tm[1]), float(fl[0].replace(',', '.'))))
    for k in sorted(thr, key=int):
        v = sorted(thr[k], reverse=True)
        print('THR %s la %s s: %d fire; cele mai ocupate (timp CPU s / %%CPU acum): %s' % (app, k, len(v), ', '.join('%.1f/%.0f%%' % x for x in v[:5])))
    nx = br = None; sites = []; bl = []
    e = os.path.join(D, '%s.err' % app)
    if os.path.exists(e):
        for l in open(e, errors='replace'):
            l = re.sub(r'^@[\d.]+ ', '', l.rstrip())
            m = re.search(r'nx faults: (\d+) native->guest, (\d+) native->trap', l)
            if m: nx = (int(m.group(1)), int(m.group(2)))
            if re.match(r'\s+\d+\s+\S+`', l) and len(sites) < 12: sites.append(l.strip()[:200])
            if 'hao: bridge ' in l and '[' in l: br = l[:400]
            if l.startswith('hao: bridge: ') and len(bl) < 12: bl.append(l[:200])
    print('NX %s %s' % (app, ('%d nativ→oaspete, %d nativ→capcană (la ~120 s)' % nx) if nx else 'raport lipsă'))
    for s in sites: print('NXS %s   %s' % (app, s))
    print('BR %s %s' % (app, br or 'raport lipsă'))
    for s in bl: print('BRS %s   %s' % (app, s))
    for when in ('s20', 's110'):
        f = os.path.join(D, '%s-%s.txt' % (app, when))
        if not os.path.exists(f) or not os.path.getsize(f):
            lg = os.path.join(D, '%s-%s.log' % (app, when))
            print('SMP %s %s lipsă: %s' % (app, when, open(lg, errors='replace').read().strip()[:200] if os.path.exists(lg) else 'fără jurnal')); continue
        txt = open(f, errors='replace').read()
        i = txt.find('Sort by top of stack')
        lib = collections.Counter(); tops = []
        if i >= 0:
            for l in txt[i:].split('\n')[1:]:
                m = re.match(r'\s+(.+?)\s+\(in (.+?)\)\s+(\d+)\s*$', l) or re.match(r'\s+(\?\?\?.*?)\s+(\d+)\s*$', l)
                if not m:
                    if l.strip() == '' and tops: break
                    continue
                if len(m.groups()) == 3: sym, lb, n = m.group(1), m.group(2), int(m.group(3))
                else: sym, lb, n = m.group(1), '??? (cod tradus HAO sau fără simbol)', int(m.group(2))
                lib[lb] += n; tops.append((n, sym[:70], lb))
        tot = sum(lib.values()) or 1
        print('SMP %s %s: %d eșantioane; pe bibliotecă: %s' % (app, when, tot, ', '.join('%s %.0f%%' % (k, 100.0 * v / tot) for k, v in lib.most_common(8))))
        for n, sym, lb in sorted(tops, reverse=True)[:12]: print('SMPT %s %s   %5d  %s (%s)' % (app, when, n, sym, lb))
    out[app] = (r1, r2, pts[-1][1] if pts else None, nx)
    print('APP %s CPU în primele 32 s: %s nuclee; între 60 și 130 s: %s nuclee; total la final %s s' % (
        app, '-' if r1 is None else '%.2f' % r1, '-' if r2 is None else '%.2f' % r2, '-' if not pts else '%.1f' % pts[-1][1]))
c = []
for app, (r1, r2, tot, nx) in out.items():
    if r2 is None: c.append('%s: neverificat' % app); continue
    c.append('%s: %s' % (app, 'CONSUMĂ ÎN CONTINUARE după pornire (%.2f nuclee la 60–130 s, buclă)' % r2 if r2 > 0.25 else 'se liniștește după pornire (%.2f nuclee la 60–130 s)' % r2))
print('CONCLUZIE ' + '; '.join(c))
PYEOF
grep -a -E '^(CPU|THR|NX|NXS|BR|BRS|SMP|SMPT|APP|CONCLUZIE) ' "$D/analiza.txt" | sed 's/^/  /'
grep -a -q '^CONCLUZIE ' "$D/analiza.txt" && ok "analiza făcută" || ko "analiza nu a mers: $(tail -3 "$D/analiza.txt" | tr '\n' ' ')"
VT=$(sed -n 's/^APP Telefon //p' "$D/analiza.txt" | head -1); VF=$(sed -n 's/^APP FaceTime //p' "$D/analiza.txt" | head -1); VC=$(sed -n 's/^CONCLUZIE //p' "$D/analiza.txt" | head -1)
for a in Telefon FaceTime; do grep -a -q "^SMP $a s20: " "$D/analiza.txt" && ok "$a: sample la 20 s citit" || nv "$a: sample la 20 s lipsește"; done
inf "dosarul: $D"
fin

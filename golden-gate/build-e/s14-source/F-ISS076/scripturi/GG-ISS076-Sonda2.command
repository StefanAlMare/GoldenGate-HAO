#!/bin/bash
# GG-ISS076-Sonda2 r1 — comanda 29: după S14 apelul apare mai TÂRZIU (FaceTime 15 s, mobil 30 s), deși cache-urile se citesc acum.
# Ipoteza de verificat: încărcarea cache-urilor AOT (citirea și verificarea întregului fișier la fiecare pornire de proces) costă mai mult
# decât câștigă la pornirea aplicațiilor Telefon și FaceTime. Fără sudo, fără apeluri, nu instalează nimic.
# Pe MacBook pornește și închide de 10 ori Telefon și FaceTime (ferestrele apar și dispar singure; nu atinge MacBook-ul ~9 min):
#   A = normal (cu cache-urile din /usr/lib/hao/aot), N = cu HAO_NO_AOT=1 (fără cache, doar JIT), ordinea A N A N pentru fiecare aplicație;
#   V = o pornire cu HAO_DIAG_TIME=1 și HAO_VERBOSE=1: cât durează încărcarea cache-ului fiecărei imagini (fază „aot”), cât citește de pe disc.
# Comutatoarele HAO se dau doar acestor lansări (open --env), nu rămân în sistem. HAO_AOT_USE=1 la toate: ce imagini au primit cache.
# Raport: ~/Desktop/Golden/GG-ETAPA2/rapoarte/ISS076-Sonda2-<ora>.txt (+ dosar). Linia finală: GG_ISS076_SONDA2=PASS|FAIL.
set -u
G="$HOME/Desktop/Golden"; R="$G/GG-ETAPA2"; mkdir -p "$R/rapoarte"; T="${1:-}"
S=$(date +%Y%m%d-%H%M%S); OUT="$R/rapoarte/ISS076-Sonda2-$S.txt"; D="$R/rapoarte/ISS076-Sonda2-$S"; mkdir -p "$D"
PY=/opt/local/bin/python3.14; [ -x "$PY" ] || PY=/usr/bin/python3
MF="$R/build/GG-S14-AOT-manifest-791127ab.txt"; MSHA=791127abc2814cab5ba2c95b4efe965ab00f2198b540eb81a7965d1777fc6a12
S14=60BE1E0E-F680-436B-AFED-B491EA9ACEEF
. "$G/GG-RETEA/gg-macbook.sh" || { echo "STOP: lipsește ~/Desktop/Golden/GG-RETEA/gg-macbook.sh"; exit 1; }; GG_MB_ORA=0
CP="/tmp/gg-iss076b-%C"; PASS=0; FAIL=0; NV=0; VP="?"; VF="?"; VVP="?"; VVF="?"; VC="?"; VS="?"
ok(){ PASS=$((PASS+1)); echo "PASS  $*"; }; ko(){ FAIL=$((FAIL+1)); echo "FAIL  $*"; }; nv(){ NV=$((NV+1)); echo "NOT_VERIFIED  $*"; }; inf(){ echo "INFO  $*"; }
r(){ perl -e 'alarm shift; exec @ARGV' "$1" "${SSH[@]}" "export PATH=/usr/bin:/bin:/usr/sbin:/sbin; $2" 2>/dev/null; }
rb(){ perl -e 'alarm shift; exec @ARGV' "$1" "${SSH[@]}" "export PATH=/usr/bin:/bin:/usr/sbin:/sbin; /bin/bash -s" 2>/dev/null <<< "$2"; }
curata(){ [ -n "${SSH+x}" ] && r 30 'pkill -x Phone 2>/dev/null; pkill -x FaceTime 2>/dev/null; rm -rf /tmp/gg-s2; true' < /dev/null >/dev/null; }
fin(){ curata; echo "=== rezumat Sonda2: PASS $PASS / FAIL $FAIL / NOT_VERIFIED $NV"
  echo "GG_S2_SISTEM=${VS}"; echo "GG_S2_TELEFON=${VP}"; echo "GG_S2_FACETIME=${VF}"; echo "GG_S2_V_TELEFON=${VVP}"; echo "GG_S2_V_FACETIME=${VVF}"
  echo "GG_S2_CONCLUZIE=${VC}"
  [ "$FAIL" = 0 ] && echo "GG_ISS076_SONDA2=PASS" || echo "GG_ISS076_SONDA2=FAIL"
  echo "Raport: $OUT"; echo "GG_ISS076_END $(date '+%F %T')"; echo "Spune-mi „Gata”."; ssh -O exit -o ControlPath="$CP" "$T" >/dev/null 2>&1
  exec >/dev/null 2>&1; i=0
  if [ -n "${OP:-}" ]; then while kill -0 "$OP" 2>/dev/null && [ $i -lt 150 ]; do sleep 0.1; i=$((i+1)); done; else sleep 3; fi; }
stop(){ ko "$*"; fin; exit 1; }
exec > >(while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done | tee "$OUT") 2>&1
OP=$!
exec 7>&1
echo "GG_ISS076_SONDA2 r1 start $(date '+%F %T')"
spune(){ local n i=0 m; n=$(( $(cat "$D/.nq" 2>/dev/null || echo 0) + 1 )); echo "$n" > "$D/.nq"; m=">>> [$n] $*"; printf '%s\n' "$m" >&7
  while [ $i -lt 80 ]; do grep -qF -- "$m" "$OUT" 2>/dev/null && break; sleep 0.1; i=$((i + 1)); done; sleep 0.2; }

echo "=== pas 0: intrări"
[ -x "$PY" ] || stop "lipsește python ($PY)"
DP=$(pgrep -f 'GG-S1[1-4]-(Dupa|Restart|Instalare|Pregatire)\.command|GG-S12-GardaAVC-Calificare\.command|GG-ISS0(68|76)-Sonda1\.command' | tr '\n' ' ')
[ -z "${DP// /}" ] || stop "altă probă rulează încă pe iMac (pid $DP); las-o să termine, apoi pornește din nou"
[ -f "$MF" ] && [ "$(shasum -a 256 "$MF" | cut -d' ' -f1)" = "$MSHA" ] || stop "manifestul fixat lipsește sau diferă: $MF"
ok "manifestul cache-urilor ${MSHA:0:8} găsit"
gg_mb_gaseste "$T" || { echo "GG_ISS076_END (MacBook negăsit)"; exit 1; }; T=$GG_MB_TINTA
SSH=(ssh -o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=20 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=30m "${GG_MB_SSHID[@]}" "$T")
SCP=(scp -q -o ControlPath="$CP" "${GG_MB_SSHID[@]}")
spune "Parola MacBook-ului pentru SSH (o singură dată):"
"${SSH[@]}" true || { echo "STOP: conectarea SSH la $T nu a reușit; pe MacBook nu s-a pornit nimic"; exit 1; }
gg_mb_noteaza "$(r 20 'scutil --get LocalHostName' < /dev/null)"
busy=$(r 20 'pgrep -f "Developer/GG-[A-Z0-9]+[-/]|gg_userservice_relay|/tmp/gg-(a28|dif|s8|s9|s16|avcq|s2)" | tr "\n" " "' < /dev/null)
[ -z "${busy// /}" ] || stop "pe MacBook rulează altă probă (pid $busy); n-o întrerup"
SNAP=$(r 20 'diskutil info / | awk -F": *" "/Snapshot UUID/{print \$2; exit}"' < /dev/null)
[ "$SNAP" = "$S14" ] && ok "MacBook pornit din S14 (${S14:0:8})" || stop "MacBook-ul nu e pornit din S14 (snapshot ${SNAP:-?})"

echo "=== pas 1: starea sistemului (memorie, încărcare, cine consumă procesor)"
rb 60 '
echo "MEM $(sysctl -n hw.memsize)"; echo "SWAP $(sysctl -n vm.swapusage)"; echo "LOAD $(sysctl -n vm.loadavg)"
echo "BOOT $(sysctl -n kern.boottime | sed -n "s/^{ sec = \([0-9][0-9]*\),.*/\1/p")"; echo "ACUM $(date +%s)"
memory_pressure -Q 2>/dev/null | sed "s/^/MP /"
top -l 2 -n 8 -o cpu -stats pid,command,cpu,mem 2>/dev/null | awk "/^PID/{n++} n==2" | sed "s/^/TOP /"
' < /dev/null > "$D/sistem.txt"
MEMG=$(awk '/^MEM /{printf "%.0f", $2/1073741824}' "$D/sistem.txt"); SW=$(sed -n 's/^SWAP //p' "$D/sistem.txt")
LD=$(sed -n 's/^LOAD //p' "$D/sistem.txt"); MP=$(sed -n 's/^MP .*percentage: *//p' "$D/sistem.txt")
UPM=$(awk '/^BOOT /{b=$2} /^ACUM /{a=$2} END{if (b && a) printf "%d", (a-b)/60}' "$D/sistem.txt")
sed -n 's/^TOP /    /p' "$D/sistem.txt" | head -9
VS="RAM ${MEMG:-?} GB; swap ${SW:-?}; memorie liberă ${MP:-?}; încărcare ${LD:-?}; pornit de ${UPM:-?} min"
inf "${VS}"

echo "=== pas 2: lansările (10 × ~50 s; ferestrele Telefon și FaceTime apar și se închid singure)"
rb 20 'mkdir -p /tmp/gg-s2 && cat > /tmp/gg-s2/run.sh <<"EOS"
#!/bin/bash
# $1 bundle id, $2 proces, $3 mod A|N|V, $4 eticheta
b=$1; p=$2; m=$3; t=$4; D=/tmp/gg-s2
pkill -x "$p" 2>/dev/null; i=0; while pgrep -x "$p" >/dev/null && [ $i -lt 50 ]; do sleep 0.2; i=$((i+1)); done
pgrep -x "$p" >/dev/null && echo "INCA_PORNIT 1"
sleep 4
e=(--env HAO_AOT_USE=1)
[ "$m" = N ] && e+=(--env HAO_NO_AOT=1)
[ "$m" = V ] && e+=(--env HAO_DIAG_TIME=1 --env HAO_VERBOSE=1)
echo "LOAD $(sysctl -n vm.loadavg)"
t0=$(date "+%Y-%m-%d %H:%M:%S"); e0=$(perl -MTime::HiRes=time -e "printf q(%.3f), time")
if [ "$m" = V ]; then open -b "$b" "${e[@]}" --stderr "$D/$t.err"; else open -b "$b" "${e[@]}"; fi; echo "ORC $?"
sleep 32
pid=$(pgrep -x "$p" | head -1); echo "PID ${pid:-}"
[ -n "$pid" ] && ps -o time=,rss= -p "$pid" | sed "s/^/PS /"
echo "T0 $t0 $e0"
/usr/bin/log show --start "$t0" --style compact --info --predicate "process == \"$p\" AND (eventMessage CONTAINS \"CHECKEDIN\" OR eventMessage CONTAINS \"NotificationServiceManager initialized\" OR eventMessage CONTAINS \"Now tracking scene\" OR (subsystem == \"com.hao\" AND category == \"use\"))" 2>/dev/null | grep -a -E "^[0-9]{4}-"
pkill -x "$p" 2>/dev/null
echo SFARSIT
EOS
chmod 755 /tmp/gg-s2/run.sh && echo GATA' < /dev/null | grep -q GATA || stop "scriptul de lansare nu a putut fi pus în /tmp/gg-s2 pe MacBook"
NR=0
lansare(){ # $1 bundle, $2 proces, $3 mod, $4 eticheta
  NR=$((NR+1)); r 120 "/bin/bash /tmp/gg-s2/run.sh $1 $2 $3 $4" < /dev/null > "$D/run-$4.txt"
  local w; w=$(grep -a -c 'Now tracking scene' "$D/run-$4.txt"); echo "  [$NR/10] $2 mod $3 ($4): $(grep -a -c . "$D/run-$4.txt") linii, $w scene, $(grep -a -c 'hao-use' "$D/run-$4.txt") înregistrări HAO"
}
for x in A1:A N1:N A2:A N2:N; do lansare com.apple.mobilephone Phone "${x#*:}" "Telefon-${x%%:*}"; done
for x in A1:A N1:N A2:A N2:N; do lansare com.apple.FaceTime FaceTime "${x#*:}" "FaceTime-${x%%:*}"; done
lansare com.apple.mobilephone Phone V Telefon-V
lansare com.apple.FaceTime FaceTime V FaceTime-V
for t in Telefon-V FaceTime-V; do "${SCP[@]}" "$T:/tmp/gg-s2/$t.err" "$D/" 2>/dev/null; done
for t in Telefon-V FaceTime-V; do [ -s "$D/$t.err" ] && inf "$t: jurnalul HAO $(wc -l < "$D/$t.err" | tr -d ' ') linii" || inf "$t: jurnalul HAO lipsește"; done

echo "=== pas 3: analiza"
"$PY" -I - "$D" "$MF" > "$D/analiza.txt" 2>&1 <<'PYEOF'
import os, re, sys, time, statistics, collections
D, MF = sys.argv[1], sys.argv[2]
size = {}
for l in open(MF):
    if l.startswith('#') or not l.strip(): continue
    h, s, n = l.split(); size[n[:-4]] = int(s)
TS = re.compile(r'^(\d{4}-\d\d-\d\d \d\d:\d\d:\d\d)(\.\d+)?\s+\S+\s+(\S+?)\[(\d+):')
USE = re.compile(r'hao-use 1 ([0-9a-f]{16}) (main|image) ([0-9a-f]{32}) (\w+) (.*)$')
def ep(a, b): return time.mktime(time.strptime(a, '%Y-%m-%d %H:%M:%S')) + float(b or 0)
def cpu(s):
    p = [float(x) for x in s.split(':')]; v = 0
    for x in p: v = v * 60 + x
    return v
runs = {}
for f in sorted(os.listdir(D)):
    m = re.match(r'run-(Telefon|FaceTime)-(A1|A2|N1|N2|V)\.txt$', f)
    if not m: continue
    L = open(os.path.join(D, f), errors='replace').read().split('\n')
    r = dict(app=m.group(1), tag=m.group(2), mode=m.group(2)[0], end='SFARSIT' in L, pid=None, e0=None, cpu=None, rss=None,
             chk=None, nsm=None, win=None, st=collections.Counter(), aotb=0, man_not_aot=0, extra='')
    for l in L:
        if l.startswith('PID '): r['pid'] = l[4:].strip() or None
        elif l.startswith('T0 '): r['e0'] = float(l.split()[-1])
        elif l.startswith('PS '):
            p = l.split()
            if len(p) >= 3: r['cpu'] = cpu(p[1]); r['rss'] = int(p[2]) / 1024
        elif l.startswith('INCA_PORNIT'): r['extra'] = 'aplicația nu s-a închis înainte'
    for l in L:
        t = TS.match(l)
        if not t or r['e0'] is None: continue
        if r['pid'] and t.group(4) != r['pid']: continue
        dt = ep(t.group(1), t.group(2)) - r['e0']
        if 'CHECKEDIN' in l and r['chk'] is None: r['chk'] = dt
        if 'NotificationServiceManager initialized' in l and r['nsm'] is None: r['nsm'] = dt
        if 'NonHostingNSWindowScene' in l and r['win'] is None: r['win'] = dt
        u = USE.search(l)
        if u:
            r['st'][u.group(4)] += 1
            if u.group(3) in size:
                if u.group(4) == 'aot': r['aotb'] += size[u.group(3)]
                else: r['man_not_aot'] += 1
    runs[(r['app'], r['tag'])] = r
f1 = lambda v: '-' if v is None else '%.1f' % v
for k in sorted(runs):
    r = runs[k]
    print('RUN %s %s pid %s: CHECKEDIN %s s, NSM %s s, fereastra %s s, CPU %s s, RSS %s MB; imagini %s; cache folosit %.0f MB; în manifest dar fără cache: %d %s' % (
        r['app'], r['tag'], r['pid'], f1(r['chk']), f1(r['nsm']), f1(r['win']), f1(r['cpu']), '-' if r['rss'] is None else '%.0f' % r['rss'],
        dict(r['st']) or '{}', r['aotb'] / 1048576, r['man_not_aot'], r['extra']))
def med(app, mode, key):
    v = [runs[k][key] for k in runs if k[0] == app and runs[k]['mode'] == mode and runs[k][key] is not None]
    return statistics.median(v) if v else None
concl = []
for app in ('Telefon', 'FaceTime'):
    A = [runs[k] for k in runs if k[0] == app and runs[k]['mode'] == 'A']; N = [runs[k] for k in runs if k[0] == app and runs[k]['mode'] == 'N']
    okA = bool(A) and all(sum(x['st'].values()) > 0 and x['st'].get('aot', 0) > 0 for x in A)
    okN = bool(N) and all(sum(x['st'].values()) > 0 and set(x['st']) == {'off'} for x in N)
    wa, wn = med(app, 'A', 'win'), med(app, 'N', 'win'); na, nn = med(app, 'A', 'nsm'), med(app, 'N', 'nsm')
    ca, cn = med(app, 'A', 'cpu'), med(app, 'N', 'cpu'); ra, rn = med(app, 'A', 'rss'), med(app, 'N', 'rss')
    aimg = statistics.median([x['st'].get('aot', 0) for x in A]) if A else 0
    amb = statistics.median([x['aotb'] for x in A]) / 1048576 if A else 0
    print('APP %s VALID %d%d | A: fereastra %s s, NSM %s s, CPU %s s, RSS %s MB | N (fără cache): fereastra %s s, NSM %s s, CPU %s s, RSS %s MB | cu cache: %d imagini, %.0f MB' % (
        app, okA, okN, f1(wa), f1(na), f1(ca), f1(ra), f1(wn), f1(nn), f1(cn), f1(rn), aimg, amb))
    if not (okA and okN): concl.append('%s: neverificat (comutatoarele HAO n-au ajuns în aplicație)' % app); continue
    a, n = (wa, wn) if wa is not None and wn is not None else (na, nn)
    if a is None or n is None: concl.append('%s: neverificat (fereastra nu a apărut)' % app)
    elif a > n * 1.15: concl.append('%s: cache-ul ÎNCETINEȘTE pornirea (%.1f s cu cache, %.1f s fără)' % (app, a, n))
    elif a < n * 0.85: concl.append('%s: cache-ul ACCELEREAZĂ pornirea (%.1f s cu cache, %.1f s fără)' % (app, a, n))
    else: concl.append('%s: fără diferență clară (%.1f s cu cache, %.1f s fără)' % (app, a, n))
print('CONCLUZIE ' + '; '.join(concl))
PH = re.compile(r'phase aot (\S+) at [\d.]+ s \(\+([\d.]+) ms\)')
PR = re.compile(r'phase registered (\S+) at [\d.]+ s \(\+([\d.]+) ms\)')
US = re.compile(r'usage aot (\S+) cpu_user_ms=([\d.]+) cpu_sys_ms=([\d.]+) pageins=(\d+) read_kb=(\d+)')
AT = re.compile(r'phase \S+.* at ([\d.]+) s')
for app in ('Telefon', 'FaceTime'):
    p = os.path.join(D, '%s-V.err' % app)
    if not os.path.exists(p) or not os.path.getsize(p): print('V %s lipsește' % app); continue
    aot = collections.Counter(); reg = 0.0; cu = cs = rk = 0.0; first = last = None; nl = nrej = nmem = 0; why = collections.Counter()
    for l in open(p, errors='replace'):
        m = PH.search(l)
        if m: aot[m.group(1)] += float(m.group(2))
        m = PR.search(l)
        if m: reg += float(m.group(2))
        m = US.search(l)
        if m: cu += float(m.group(2)); cs += float(m.group(3)); rk += int(m.group(5))
        m = AT.search(l)
        if m:
            v = float(m.group(1)); first = v if first is None else first; last = v
        if 'AOT cache' in l and ' loaded' in l: nl += 1
        if 'AOT cache' in l and 'rejected:' in l: nrej += 1; why[l.split('rejected:', 1)[1].strip()[:90]] += 1
        if "memory limit" in l: nmem += 1
    tot = sum(aot.values()) / 1000
    print('V %s: încărcarea cache-urilor %d imagini, %.1f s în total (CPU %.1f s utilizator + %.1f s sistem, citit de pe disc %.0f MB); faze „registered” %.1f s; încărcate %d, respinse %d, peste limita de memorie %d; prima-ultima fază %.1f s' % (
        app, len(aot), tot, cu / 1000, cs / 1000, rk / 1024, reg / 1000, nl, nrej, nmem, (last - first) if first is not None else 0))
    for n, ms in aot.most_common(8): print('V %s   %7.0f ms  %s' % (app, ms, n))
    for w, c in why.most_common(4): print('V %s   respins %d×: %s' % (app, c, w))
PYEOF
grep -a -E '^(RUN|APP|CONCLUZIE|V) ' "$D/analiza.txt" | sed 's/^/  /'
grep -a -q '^CONCLUZIE ' "$D/analiza.txt" && ok "analiza făcută" || ko "analiza nu a mers: $(tail -3 "$D/analiza.txt" | tr '\n' ' ')"
VP=$(sed -n 's/^APP Telefon VALID [01]* | //p' "$D/analiza.txt" | head -1); VF=$(sed -n 's/^APP FaceTime VALID [01]* | //p' "$D/analiza.txt" | head -1)
VVP=$(sed -n 's/^V Telefon: //p' "$D/analiza.txt" | head -1); VVF=$(sed -n 's/^V FaceTime: //p' "$D/analiza.txt" | head -1)
VC=$(sed -n 's/^CONCLUZIE //p' "$D/analiza.txt" | head -1)
for a in Telefon FaceTime; do
  case "$(sed -n "s/^APP $a VALID \([01]*\) .*/\1/p" "$D/analiza.txt")" in 11) ok "$a: probele A și N valide (cache folosit în A, oprit în N)";; *) nv "$a: comutatoarele HAO nu au ajuns în aplicație (vezi analiza.txt)";; esac
done
inf "dosarul: $D"
fin

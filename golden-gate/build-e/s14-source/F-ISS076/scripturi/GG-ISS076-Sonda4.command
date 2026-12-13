#!/bin/bash
# GG-ISS076-Sonda4 r1 — comanda 31: ce face procesorul în primele 12 s ale pornirii aplicațiilor Telefon și FaceTime pe MacBook (GG-ISS-076).
# Comanda 30 a arătat: Telefon consumă 18.7 s de procesor în primele 10 s (~2 nuclee), FaceTime 10.5 s, apoi se liniștesc (fără buclă);
# trecerile nativ→oaspete prin NX sunt 0, apelurile oaspete→nativ sunt puține; Telefon nativ pe iMac consumă 4.2 s în total.
# Eșantionul din comanda 30 a venit după pornire (la 20 s). Proba aceasta pornește sample-ul imediat ce apare procesul, pentru 12 s, și află:
#   1. pe ce fir și în ce bibliotecă se duce timpul (HAO, cod oaspete tradus, runtime Swift/ObjC, Metal/driver, dyld, UIKit, grafică etc.);
#   2. cât din timpul firului principal e calcul și cât e așteptare după alte procese.
# Lansare normală (fără comutatoare de diagnostic). Nu instalează nimic, fără apeluri. sample are nevoie de sudo (doar citire).
# Ferestrele Telefon și FaceTime apar pe MacBook și se închid singure (~6 min; nu atinge MacBook-ul).
# Raport: ~/Desktop/Golden/GG-ETAPA2/rapoarte/ISS076-Sonda4-<ora>.txt (+ dosar). Linia finală: GG_ISS076_SONDA4=PASS|FAIL.
set -u
G="$HOME/Desktop/Golden"; R="$G/GG-ETAPA2"; mkdir -p "$R/rapoarte"; T="${1:-}"
S=$(date +%Y%m%d-%H%M%S); OUT="$R/rapoarte/ISS076-Sonda4-$S.txt"; D="$R/rapoarte/ISS076-Sonda4-$S"; mkdir -p "$D"
PY=/opt/local/bin/python3.14; [ -x "$PY" ] || PY=/usr/bin/python3
S14=60BE1E0E-F680-436B-AFED-B491EA9ACEEF
. "$G/GG-RETEA/gg-macbook.sh" || { echo "STOP: lipsește ~/Desktop/Golden/GG-RETEA/gg-macbook.sh"; exit 1; }; GG_MB_ORA=0
CP="/tmp/gg-iss076d-%C"; PASS=0; FAIL=0; NV=0; PW=""; VT="?"; VF="?"; VC="?"
ok(){ PASS=$((PASS+1)); echo "PASS  $*"; }; ko(){ FAIL=$((FAIL+1)); echo "FAIL  $*"; }; nv(){ NV=$((NV+1)); echo "NOT_VERIFIED  $*"; }; inf(){ echo "INFO  $*"; }
r(){ perl -e 'alarm shift; exec @ARGV' "$1" "${SSH[@]}" "export PATH=/usr/bin:/bin:/usr/sbin:/sbin; $2" 2>/dev/null; }
rb(){ perl -e 'alarm shift; exec @ARGV' "$1" "${SSH[@]}" "export PATH=/usr/bin:/bin:/usr/sbin:/sbin; /bin/bash -s" 2>/dev/null <<< "$2"; }
curata(){ [ -n "${SSH+x}" ] && r 30 'pkill -x Phone 2>/dev/null; pkill -x FaceTime 2>/dev/null; rm -rf /tmp/gg-s4; true' < /dev/null >/dev/null
  [ -n "$PW" ] && [ -n "${SSH+x}" ] && printf '%s\n' "$PW" | perl -e 'alarm 30; exec @ARGV' "${SSH[@]}" "sudo -S -p '' -k true" > /dev/null 2>&1; PW=""; }
fin(){ curata; echo "=== rezumat Sonda4: PASS $PASS / FAIL $FAIL / NOT_VERIFIED $NV"
  echo "GG_S4_TELEFON=${VT}"; echo "GG_S4_FACETIME=${VF}"; echo "GG_S4_CONCLUZIE=${VC}"
  [ "$FAIL" = 0 ] && echo "GG_ISS076_SONDA4=PASS" || echo "GG_ISS076_SONDA4=FAIL"
  echo "Raport: $OUT"; echo "GG_ISS076_END $(date '+%F %T')"; echo "Spune-mi „Gata”."; ssh -O exit -o ControlPath="$CP" "$T" >/dev/null 2>&1
  exec >/dev/null 2>&1; i=0
  if [ -n "${OP:-}" ]; then while kill -0 "$OP" 2>/dev/null && [ $i -lt 150 ]; do sleep 0.1; i=$((i+1)); done; else sleep 3; fi; }
stop(){ ko "$*"; fin; exit 1; }
exec > >(while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done | tee "$OUT") 2>&1
OP=$!
exec 7>&1
echo "GG_ISS076_SONDA4 r1 start $(date '+%F %T')"
spune(){ local n i=0 m; n=$(( $(cat "$D/.nq" 2>/dev/null || echo 0) + 1 )); echo "$n" > "$D/.nq"; m=">>> [$n] $*"; printf '%s\n' "$m" >&7
  while [ $i -lt 80 ]; do grep -qF -- "$m" "$OUT" 2>/dev/null && break; sleep 0.1; i=$((i + 1)); done; sleep 0.2; }

echo "=== pas 0: intrări"
[ -x "$PY" ] || stop "lipsește python ($PY)"
DP=$(pgrep -f 'GG-S1[1-4]-(Dupa|Restart|Instalare|Pregatire)\.command|GG-S12-GardaAVC-Calificare\.command|GG-ISS0(68|76)-Sonda[123]\.command' | tr '\n' ' ')
[ -z "${DP// /}" ] || stop "altă probă rulează încă pe iMac (pid $DP); las-o să termine, apoi pornește din nou"
gg_mb_gaseste "$T" || { echo "GG_ISS076_END (MacBook negăsit)"; exit 1; }; T=$GG_MB_TINTA
SSH=(ssh -o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=20 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=30m "${GG_MB_SSHID[@]}" "$T")
SCP=(scp -q -o ControlPath="$CP" "${GG_MB_SSHID[@]}")
spune "Parola MacBook-ului pentru SSH (o singură dată):"
"${SSH[@]}" true || { echo "STOP: conectarea SSH la $T nu a reușit; pe MacBook nu s-a pornit nimic"; exit 1; }
gg_mb_noteaza "$(r 20 'scutil --get LocalHostName' < /dev/null)"
busy=$(r 20 'pgrep -f "Developer/GG-[A-Z0-9]+[-/]|gg_userservice_relay|/tmp/gg-(a28|dif|s8|s9|s16|avcq|s2|s3|s4)" | tr "\n" " "' < /dev/null)
[ -z "${busy// /}" ] || stop "pe MacBook rulează altă probă (pid $busy); n-o întrerup"
SNAP=$(r 20 'diskutil info / | awk -F": *" "/Snapshot UUID/{print \$2; exit}"' < /dev/null)
[ "$SNAP" = "$S14" ] && ok "MacBook pornit din S14 (${S14:0:8})" || stop "MacBook-ul nu e pornit din S14 (snapshot ${SNAP:-?})"
for n in 1 2 3; do printf '\a\n  Parola MacBook-ului pentru sudo (doar pentru sample; nu se afișează și nu se salvează): ' > /dev/tty; IFS= read -r -s PW < /dev/tty; echo > /dev/tty
  printf '%s\n' "$PW" | perl -e 'alarm 60; exec @ARGV' "${SSH[@]}" "sudo -S -p '' -k -v" > /dev/null 2>&1 && break; echo "  sudo a refuzat parola (încercarea $n din 3)"; PW=""; done
[ -n "$PW" ] && ok "sudo acceptat (doar pentru sample)" || stop "fără sudo proba nu are rost (sample are nevoie de el); pe MacBook nu s-a pornit nimic"
LD=$(r 20 'sysctl -n vm.loadavg' < /dev/null); inf "încărcarea MacBook-ului acum: ${LD:-?}"

echo "=== pas 1: lansările pe MacBook (2 × ~2–4 min)"
rb 20 'mkdir -p /tmp/gg-s4 && cat > /tmp/gg-s4/run4.sh <<"EOS"
#!/bin/bash
# $1 bundle id, $2 proces, $3 eticheta; parola pe stdin (doar pentru sample)
b=$1; p=$2; t=$3; D=/tmp/gg-s4; IFS= read -r PW
pkill -x "$p" 2>/dev/null; i=0; while pgrep -x "$p" >/dev/null && [ $i -lt 50 ]; do sleep 0.2; i=$((i+1)); done
sleep 4
e0=$(perl -MTime::HiRes=time -e "printf q(%.3f), time")
el(){ perl -MTime::HiRes=time -e "printf q(%.2f), time - \$ARGV[0]" "$e0"; }
echo "T0 $(date "+%Y-%m-%d %H:%M:%S") $e0 LOAD $(sysctl -n vm.loadavg)"
open -b "$b"; echo "ORC $?"
pid=""; i=0; while [ $i -lt 200 ]; do pid=$(pgrep -x "$p" | head -1); [ -n "$pid" ] && break; sleep 0.05; i=$((i+1)); done
echo "PID $pid la $(el) s"
if [ -n "$pid" ]; then
  ( printf "%s\n" "$PW" | sudo -S -p "" /usr/bin/sample "$pid" 12 1 -mayDie -file "$D/$t.txt" > "$D/$t.log" 2>&1; echo "SAMPLE rc=$? gata la $(el) s" ) &
  SP=$!; echo "SAMPLE start la $(el) s"
  for k in 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20; do
    w=$(perl -e "printf q(%.2f), \$ARGV[0] - \$ARGV[1]" "$k" "$(el)"); perl -e "select(undef, undef, undef, \$ARGV[0]) if \$ARGV[0] > 0" "$w"
    echo "CPU $(el) $(ps -o time=,rss= -p "$pid" 2>/dev/null | tr -s " ")"
  done
  i=0; while kill -0 "$SP" 2>/dev/null && [ $i -lt 300 ]; do sleep 1; i=$((i+1)); done
  kill -0 "$SP" 2>/dev/null && echo "SAMPLE încă rulează după 300 s"
fi
pkill -x "$p" 2>/dev/null; sleep 2
[ -n "$PW" ] && printf "%s\n" "$PW" | sudo -S -p "" /bin/chmod 644 "$D/$t.txt" "$D/$t.log" > /dev/null 2>&1
PW=""
echo SFARSIT
EOS
chmod 755 /tmp/gg-s4/run4.sh && echo GATA' < /dev/null | grep -q GATA || stop "scriptul de lansare nu a putut fi pus în /tmp/gg-s4 pe MacBook"
lansare(){ # $1 bundle, $2 proces, $3 eticheta
  printf '%s\n' "$PW" | perl -e 'alarm 420; exec @ARGV' "${SSH[@]}" "export PATH=/usr/bin:/bin:/usr/sbin:/sbin; /bin/bash /tmp/gg-s4/run4.sh $1 $2 $3" > "$D/run-$3.txt" 2>/dev/null
  echo "  $2: $(grep -a -c '^CPU ' "$D/run-$3.txt") măsurători CPU; $(grep -a '^PID ' "$D/run-$3.txt" | head -1); $(grep -a '^SAMPLE ' "$D/run-$3.txt" | tr '\n' ' ')"
  for f in "$3.txt" "$3.log"; do "${SCP[@]}" "$T:/tmp/gg-s4/$f" "$D/" 2>/dev/null; done
}
lansare com.apple.mobilephone Phone Telefon
lansare com.apple.FaceTime FaceTime FaceTime

echo "=== pas 2: analiza"
"$PY" -I - "$D" 12 > "$D/analiza.txt" 2>&1 <<'PYEOF'
import os, re, sys, collections
D = sys.argv[1]
DUR = float(sys.argv[2]) if len(sys.argv) > 2 else 12.0
def cpu(s):
    v = 0.0
    for x in s.replace(',', '.').split(':'): v = v * 60 + float(x)
    return v
IDLE = re.compile(r'^(mach_msg2_trap|mach_msg_trap|__semwait_signal|__psynch_cvwait|__workq_kernreturn|kevent|kevent64|kevent_id|kevent_qos|__select|__pselect|__select_nocancel|semaphore_wait_trap|semaphore_timedwait_trap|__sigsuspend|__sigsuspend_nocancel|poll|__poll_nocancel|__wait4|__wait4_nocancel|start_wqthread|thread_start)$')
LOCK = re.compile(r'^(__psynch_mutexwait|__psynch_rw_rdlock|__psynch_rw_wrlock|__ulock_wait|__ulock_wait2|_os_unfair_lock_lock_slow|semaphore_wait_signal_trap)$')
NODE = re.compile(r'^([ +!:|]*?)(\d+) (.*)$')
def parse_sym(rest):
    rest = rest.strip()
    m = re.match(r'(.*?)\s+\(in ([^)]+)\)', rest)
    if m:
        sym, lib = m.group(1).strip(), m.group(2).strip()
        if lib.startswith('<') or lib == '???': lib = 'COD-OASPETE (tradus de HAO)'
        sym = re.sub(r'\s+\+\s+\d+$', '', sym)
        if sym == '???': sym = 'cod tradus' if lib.startswith('COD-OASPETE') else '??? ' + lib
        return sym, lib
    if rest.startswith('???'): return 'cod tradus', 'COD-OASPETE (tradus de HAO)'
    return rest[:60], '?'
def cat(lib, sym):
    l = lib.lower()
    if lib.startswith('COD-OASPETE'): return 'cod oaspete (arm64 tradus)'
    if lib == 'libhao.dylib' or lib.startswith('libhao'): return 'HAO (libhao)'
    if 'mtl' in l or 'metal' in l or 'geforce' in l or 'nvidia' in l or 'gpu' in l or 'kepler' in l: return 'Metal / driver GPU'
    if lib in ('dyld',) or lib.startswith('libdyld'): return 'dyld (încărcare biblioteci)'
    if lib.startswith('libswift') or lib in ('libswiftCore.dylib',): return 'runtime Swift'
    if lib.startswith('libobjc'): return 'runtime ObjC'
    if lib.startswith('libsystem_kernel'): return 'kernel (apeluri sistem)'
    if lib.startswith('libsystem_') or lib.startswith('libdispatch') or lib.startswith('libxpc') or lib.startswith('libc++') or lib.startswith('libz') or lib.startswith('libcompression'): return 'libsystem / libdispatch / libc++'
    if lib in ('SwiftUI', 'SwiftUICore', 'AttributeGraph'): return 'SwiftUI'
    if lib in ('UIKitCore', 'UIKitMacHelper', 'AppKit', 'UIFoundation', 'HIToolbox', 'ViewBridge'): return 'UIKit / AppKit'
    if lib in ('QuartzCore', 'CoreGraphics', 'CoreText', 'ImageIO', 'CoreImage', 'CoreSVG', 'libFontParser.dylib', 'CoreUI', 'IOSurface', 'libRIP.A.dylib', 'libCGInterfaces.dylib', 'RenderBox'): return 'grafică (CA/CG/text/imagini)'
    if lib in ('CoreFoundation', 'Foundation', 'libicucore.A.dylib', 'CFNetwork'): return 'CoreFoundation / Foundation'
    if lib.startswith('Contacts') or lib.startswith('AddressBook') or lib.startswith('Communications') or lib.startswith('TelephonyUtilities') or lib.startswith('CallHistory') or lib.startswith('FaceTime') or lib.startswith('ToneLibrary') or lib.startswith('AVConference') or lib.startswith('CoreAudio') or lib.startswith('AudioToolbox') or lib.startswith('IMCore') or lib.startswith('MobileAsset'): return 'cadre telefonie/contacte/audio'
    return 'alte cadre native'
def parse_sample(f, dur):
    txt = open(f, errors='replace').read()
    i = txt.find('Call graph:'); j = txt.find('Total number in stack')
    if i < 0: return None
    body = txt[i:j if j > i else len(txt)].split('\n')[1:]
    threads = []; stack = []
    def pop_to(d):
        while stack and stack[-1][0] >= d:
            d0, n0, s0, l0, ch = stack.pop()
            self_n = n0 - ch
            if self_n > 0 and threads:
                threads[-1]['leaves'].append((self_n, [(x[2], x[3]) for x in stack] + [(s0, l0)]))
    for l in body:
        m = NODE.match(l)
        if not m: continue
        depth = len(m.group(1)); n = int(m.group(2)); rest = m.group(3)
        if depth <= 4 and rest.lstrip().startswith('Thread_'):
            pop_to(-1)
            threads.append({'name': rest.strip(), 'total': n, 'leaves': []})
            continue
        if not threads: continue
        pop_to(depth)
        if stack: stack[-1][4] += n
        sym, lib = parse_sym(rest)
        stack.append([depth, n, sym, lib, 0])
    pop_to(-1)
    hdr = {}
    for k in ('Physical footprint', 'Launch Time', 'Date/Time'):
        m = re.search(r'^%s:\s+(.*)$' % re.escape(k), txt, re.M)
        if m: hdr[k] = m.group(1).strip()
    mx = max([t['total'] for t in threads] or [1])
    hdr['ms'] = dur * 1000.0 / mx
    return threads, hdr
def stare(path):
    sym, lib = path[-1]
    if IDLE.match(sym) and lib.startswith('libsystem_kernel'):
        if any(s in ('__CFRunLoopServiceMachPort', '_dispatch_worker_thread2', '_dispatch_workloop_worker_thread', '_pthread_wqthread', 'start_wqthread') or s.endswith('_periodic') for s, _ in path):
            return 'liber'
        if sym.startswith('mach_msg') and any('xpc' in s.lower() or 'sync' in s.lower() or 'sendMessage' in s or 'SendRequest' in s for s, _ in path): return 'așteaptă alt proces (IPC sincron)'
        if sym.startswith('mach_msg'): return 'așteaptă alt proces (IPC)'
        return 'liber'
    if LOCK.match(sym): return 'așteaptă un lacăt'
    return 'CPU'
TRUNK = set(['start', 'hao_self_main', 'run_guest', 'hao_call_guest', 'hao_run', 'hao_eh_guard', 'run_loop', 'native_step', 'native_call', 'hao_native_call',
             'UIApplicationMain', 'UINSApplicationMain', '_NSApplicationMainWithInfoDictionary', 'NSApplicationMain', '-[NSApplication run]', 'thread_start', '_pthread_start',
             '_pthread_wqthread', 'start_wqthread', '_dispatch_worker_thread2', '_dispatch_root_queue_drain', '_dispatch_workloop_worker_thread'])
res = {}
for app in ('Telefon', 'FaceTime'):
    p = os.path.join(D, 'run-%s.txt' % app)
    if not os.path.exists(p): print('APP %s lipsește run' % app); continue
    L = open(p, errors='replace').read().split('\n')
    pts = []; pidt = None; st = None
    for l in L:
        m = re.match(r'CPU ([\d.]+) +(\d+:[\d:.,]+) +(\d+)', l)
        if m: pts.append((float(m.group(1)), cpu(m.group(2)), int(m.group(3)) / 1024))
        m = re.match(r'PID (\d+) la ([\d.]+) s', l)
        if m: pidt = float(m.group(2))
        m = re.match(r'SAMPLE start la ([\d.]+) s', l)
        if m: st = float(m.group(1))
    print('CPU %s %s' % (app, ' '.join('%.0fs:%.1f' % (t, c) for t, c, _ in pts)))
    busy_end = None
    for a, b in zip(pts, pts[1:]):
        if (b[1] - a[1]) / max(b[0] - a[0], 0.01) > 0.25: busy_end = b[0]
    print('PORNIRE %s procesul apare la %s s; sample pornit la %s s; ultima secundă cu consum > 0.25 nuclee: %s; CPU total la 20 s: %s s' % (
        app, '-' if pidt is None else '%.2f' % pidt, '-' if st is None else '%.2f' % st, '-' if busy_end is None else '%.0f s' % busy_end,
        '-' if not pts else '%.1f' % pts[-1][1]))
    f = os.path.join(D, '%s.txt' % app)
    if not os.path.exists(f) or not os.path.getsize(f):
        lg = os.path.join(D, '%s.log' % app)
        print('SMP %s lipsă: %s' % (app, open(lg, errors='replace').read().strip()[:200] if os.path.exists(lg) else 'fără jurnal')); continue
    r = parse_sample(f, DUR)
    if not r or not r[0]: print('SMP %s nu am putut citi graful' % app); continue
    threads, hdr = r; ms = hdr['ms']
    tot_cpu = 0; catc = collections.Counter(); symc = collections.Counter(); libc = collections.Counter()
    print('SMP %s: %d fire în eșantion, %.2f ms pe eșantion; memorie %s' % (app, len(threads), ms, hdr.get('Physical footprint', '?')))
    rows = []
    for th in threads:
        stc = collections.Counter()
        for n, path in th['leaves']: stc[stare(path)] += n
        rows.append((stc['CPU'], th, stc))
    rows.sort(key=lambda x: -x[0])
    for c, th, stc in rows[:8]:
        nm = re.sub(r'^Thread_\d+\s*', '', th['name']) or 'fir'
        print('FIR %s %-60s CPU %5.1f s | %s' % (app, nm[:60], c * ms / 1000.0, ', '.join('%s %.1f s' % (k, v * ms / 1000.0) for k, v in stc.most_common() if k != 'CPU')))
    main = None
    for c, th, stc in rows:
        if 'main-thread' in th['name']: main = (c, th, stc)
    for scope, ths in (('toate firele', [x[1] for x in rows]), ('firul principal', [main[1]] if main else [])):
        catc = collections.Counter(); symc = collections.Counter(); inc = collections.Counter(); tot = 0
        for th in ths:
            for n, path in th['leaves']:
                if stare(path) != 'CPU': continue
                tot += n; sym, lib = path[-1]; catc[cat(lib, sym)] += n; symc['%s (%s)' % (sym[:70], lib)] += n
                seen = set()
                for s, lb in path:
                    k = '%s (%s)' % (s[:70], lb)
                    if s in TRUNK or k in seen: continue
                    seen.add(k); inc[k] += n
        if not tot:
            print('CAT %s %s: fără eșantioane CPU' % (app, scope)); res.setdefault(app, {})[scope] = (0.0, [], 1); continue
        print('CAT %s %s: CPU %.1f s; %s' % (app, scope, tot * ms / 1000.0, '; '.join('%s %.0f%%' % (k, 100.0 * v / tot) for k, v in catc.most_common())))
        for k, v in symc.most_common(15): print('TOP %s %s   %5.1f%%  %s' % (app, scope, 100.0 * v / tot, k))
        for k, v in inc.most_common(40):
            if v * 1.0 / tot > 0.97: continue
            print('INC %s %s   %5.1f%%  %s' % (app, scope, 100.0 * v / tot, k))
        res.setdefault(app, {})[scope] = (tot * ms / 1000.0, catc.most_common(3), tot)
    if main:
        c, th, stc = main
        res.setdefault(app, {})['main_st'] = dict((k, v * ms / 1000.0) for k, v in stc.items())
con = []
for app in ('Telefon', 'FaceTime'):
    x = res.get(app)
    if not x or 'toate firele' not in x: con.append('%s: neverificat' % app); continue
    t, top, n = x['toate firele']
    s = '%s: %.1f s CPU în %.0f s; cel mai mult în %s' % (app, t, DUR, ', '.join('%s %.0f%%' % (k, 100.0 * v / n) for k, v in top))
    if 'main_st' in x:
        ms_ = x['main_st']; s += '; firul principal: CPU %.1f s, așteaptă alte procese %.1f s, liber %.1f s' % (
            ms_.get('CPU', 0), sum(v for k, v in ms_.items() if k.startswith('așteaptă alt')), ms_.get('liber', 0))
    con.append(s)
print('CONCLUZIE ' + ' | '.join(con))
PYEOF
grep -a -E '^(CPU|PORNIRE|SMP|FIR|CAT|TOP|INC|CONCLUZIE) ' "$D/analiza.txt" | sed 's/^/  /'
grep -a -q '^CONCLUZIE ' "$D/analiza.txt" && ok "analiza făcută" || ko "analiza nu a mers: $(tail -3 "$D/analiza.txt" | tr '\n' ' ')"
for a in Telefon FaceTime; do grep -a -q "^CAT $a toate firele: CPU " "$D/analiza.txt" && ok "$a: eșantionul pornirii citit" || ko "$a: eșantionul pornirii lipsește sau nu are calcul"; done
VT=$(grep -a "^CONCLUZIE " "$D/analiza.txt" | head -1 | sed 's/^CONCLUZIE //' | awk -F' [|] ' '{print $1}')
VF=$(grep -a "^CONCLUZIE " "$D/analiza.txt" | head -1 | sed 's/^CONCLUZIE //' | awk -F' [|] ' '{print $2}')
VC="$(grep -a "^CAT Telefon firul principal: " "$D/analiza.txt" | head -1 | sed 's/^CAT //') | $(grep -a "^CAT FaceTime firul principal: " "$D/analiza.txt" | head -1 | sed 's/^CAT //')"
inf "dosarul: $D"
fin

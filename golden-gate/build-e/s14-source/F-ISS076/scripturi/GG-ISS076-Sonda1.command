#!/bin/bash
# GG-ISS076-Sonda1 r1 — comanda 25: de ce apare apelul pe MacBook abia după 11–15 s (GG-ISS-076), legătura cu GG-ISS-073.
# DOAR CITIRE, fără sudo, fără apeluri, pe MacBook (SSH, parola o dată) și iMac. Nu pornește și nu oprește nicio aplicație.
#   A. starea cache-urilor AOT HAO (/private/var/db/hao): câte, cât, cât de noi, fișierul de generație;
#   B. refuzurile sandbox pentru *.aot în fereastra probelor comenzii 24 (05:33:20–05:37:15), pe procese;
#   C. refuzurile sandbox pentru *.aot de la pornire (ultimele 3 h), pe procese: e SISTEMIC sau doar FaceTime?
#   D. jurnalul proceselor din lanțul apelului care nu erau în comanda 24 (ajutoarele de notificare FaceTime, NotificationCenter):
#      când pornește fiecare și cât durează până e gata;
#   E. binarele lanțului: arhitecturi (file) și dreptul app-sandbox (codesign -d, doar citire).
# Raport: ~/Desktop/Golden/GG-ETAPA2/rapoarte/ISS076-Sonda1-<ora>.txt (+ dosar cu jurnalele brute). Linia finală: GG_ISS076_SONDA1=PASS|FAIL.
set -u
G="$HOME/Desktop/Golden"; R="$G/GG-ETAPA2"; mkdir -p "$R/rapoarte"; T="${1:-}"
S=$(date +%Y%m%d-%H%M%S); OUT="$R/rapoarte/ISS076-Sonda1-$S.txt"; D="$R/rapoarte/ISS076-Sonda1-$S"; mkdir -p "$D/mb"
PY=/opt/local/bin/python3.14; [ -x "$PY" ] || PY=/usr/bin/python3
B24="$G/GG-S12/garda-avc/build-20261213-053207/mb"      # jurnalele probelor comenzii 24
W0='2026-12-13 05:33:20'; W1='2026-12-13 05:37:15'      # fereastra probelor comenzii 24 (ora MacBook-ului)
. "$G/GG-RETEA/gg-macbook.sh" || { echo "STOP: lipsește ~/Desktop/Golden/GG-RETEA/gg-macbook.sh"; exit 1; }; GG_MB_ORA=0
CP="/tmp/gg-iss076-%C"; PASS=0; FAIL=0; VA="?"; VB="?"; VC="?"; VD="?"; VE="?"
ok(){ PASS=$((PASS+1)); echo "PASS  $*"; }; ko(){ FAIL=$((FAIL+1)); echo "FAIL  $*"; }; inf(){ echo "INFO  $*"; }
r(){ perl -e 'alarm shift; exec @ARGV' "$1" "${SSH[@]}" "export PATH=/usr/bin:/bin:/usr/sbin:/sbin; $2" 2>/dev/null; }
rb(){ perl -e 'alarm shift; exec @ARGV' "$1" "${SSH[@]}" "export PATH=/usr/bin:/bin:/usr/sbin:/sbin; /bin/bash -s" 2>/dev/null <<< "$2"; }
fin(){ echo "=== rezultat"; echo "REZULTAT: PASS=$PASS FAIL=$FAIL"
  echo "GG_ISS076_AOT=${VA}"; echo "GG_ISS076_REFUZ_FEREASTRA=${VB}"; echo "GG_ISS076_REFUZ_3H=${VC}"; echo "GG_ISS076_LANT=${VD}"; echo "GG_ISS076_BINARE=${VE}"
  [ "$FAIL" = 0 ] && echo "GG_ISS076_SONDA1=PASS" || echo "GG_ISS076_SONDA1=FAIL"
  echo "Raport: $OUT"; echo "GG_ISS076_END $(date '+%F %T')"; echo "Spune-mi „Gata”."; ssh -O exit -o ControlPath="$CP" "$T" >/dev/null 2>&1
  exec >/dev/null 2>&1; i=0
  if [ -n "${OP:-}" ]; then while kill -0 "$OP" 2>/dev/null && [ $i -lt 150 ]; do sleep 0.1; i=$((i+1)); done; else sleep 3; fi; }
stop(){ ko "$*"; fin; exit 1; }
exec > >(while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done | tee "$OUT") 2>&1
OP=$!
exec 7>&1
echo "GG_ISS076_SONDA1 r1 start $(date '+%F %T')"
spune(){ local n i=0 m; n=$(( $(cat "$D/.nq" 2>/dev/null || echo 0) + 1 )); echo "$n" > "$D/.nq"; m=">>> [$n] $*"; printf '%s\n' "$m" >&7
  while [ $i -lt 80 ]; do grep -qF -- "$m" "$OUT" 2>/dev/null && break; sleep 0.1; i=$((i + 1)); done; sleep 0.2; }

echo "=== pas 0: intrări (iMac)"
[ -x "$PY" ] || stop "lipsește python ($PY)"
DP=$(pgrep -f 'GG-S1[1-4]-(Dupa|Restart|Instalare)\.command|GG-S12-GardaAVC-Calificare\.command|GG-ISS068-[A-Za-z0-9]+\.command' | tr '\n' ' ')   # nu și GG-ISS076 (ar găsi chiar această comandă)
[ -z "${DP// /}" ] || stop "altă probă rulează încă pe iMac (pid $DP); las-o să termine, apoi pornește din nou"
for f in proba-FaceTime.txt proba-mobil-rece.txt proba-mobil-cald.txt; do [ -s "$B24/$f" ] || stop "lipsește jurnalul comenzii 24: $B24/$f"; done
ok "jurnalele comenzii 24 găsite (FaceTime, mobil-rece, mobil-cald)"

gg_mb_gaseste "$T" || { echo "GG_ISS076_END (MacBook negăsit)"; exit 1; }; T=$GG_MB_TINTA
SSH=(ssh -o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=20 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=30m "${GG_MB_SSHID[@]}" "$T")
spune "Parola MacBook-ului pentru SSH (o singură dată):"
"${SSH[@]}" true || { echo "STOP: conectarea SSH la $T nu a reușit; pe MacBook nu s-a pornit nimic"; exit 1; }
gg_mb_noteaza "$(r 20 'scutil --get LocalHostName' < /dev/null)"
busy=$(r 20 'pgrep -f "Developer/GG-[A-Z0-9]+[-/]|gg_userservice_relay|/tmp/gg-(a28|dif|s8|s9|s16|avcq)" | tr "\n" " "' < /dev/null)
[ -z "${busy// /}" ] || stop "pe MacBook rulează altă probă (pid $busy); n-o întrerup"
SNAP=$(r 20 'diskutil info / | awk -F": *" "/Snapshot UUID/{print \$2; exit}"' < /dev/null)
LH=$(r 20 'shasum -a 256 /usr/lib/hao/libhao.dylib 2>/dev/null | cut -c1-8' < /dev/null)
inf "MacBook: snapshot ${SNAP:-?}, libhao ${LH:-?}"

echo "=== pas A: cache-urile AOT HAO (doar citire)"
rb 60 '
H=/private/var/db/hao
ls -ld "$H" 2>&1 | sed "s/^/DIR /"
if ls "$H" >/dev/null 2>&1; then
  echo "CITIBIL da"
  echo "AOT_N $(ls "$H" | grep -c "\.aot$")"
  echo "AOT_KB $(du -sk "$H" 2>/dev/null | cut -f1)"
  ls -lt "$H" | grep "\.aot$" | head -3 | awk "{print \"AOT_NOU \" \$6\" \"\$7\" \"\$8\" \"\$9}"
  ls -ltr "$H" | grep "\.aot$" | head -1 | awk "{print \"AOT_VECHI \" \$6\" \"\$7\" \"\$8\" \"\$9}"
  ls -l "$H" | grep -v "\.aot$" | grep -v "^total" | head -20 | sed "s/^/ALT /"
else echo "CITIBIL nu"; fi
find "$H" /private/var/db -maxdepth 2 -name "*aot*.done" 2>/dev/null | head -5 | while read -r f; do echo "DONE $f: $(head -c 400 "$f" 2>/dev/null | tr "\n" " ")"; done
ls -d /usr/lib/hao/aot 2>/dev/null | sed "s/^/MAPAT /"
' < /dev/null > "$D/mb/A-aot.txt"
sed 's/^/    /' "$D/mb/A-aot.txt"
if grep -q '^CITIBIL' "$D/mb/A-aot.txt"; then
  VA="$(sed -n 's/^AOT_N //p' "$D/mb/A-aot.txt" | head -1) cache-uri, $(sed -n 's/^AOT_KB //p' "$D/mb/A-aot.txt" | head -1) KB, cel mai nou: $(sed -n 's/^AOT_NOU //p' "$D/mb/A-aot.txt" | head -1); generație: $(sed -n 's/^DONE //p' "$D/mb/A-aot.txt" | head -1 | cut -c1-160)"
  grep -q '^CITIBIL da' "$D/mb/A-aot.txt" || VA="dosarul nu se poate lista din contul obișnuit; $(sed -n 's/^DIR //p' "$D/mb/A-aot.txt" | head -1)"
  ok "starea cache-urilor AOT citită"
else ko "starea cache-urilor AOT nu s-a putut citi"; fi

echo "=== pas B: refuzurile sandbox pentru cache-urile AOT în fereastra probelor comenzii 24"
r 150 "/usr/bin/log show --start '$W0' --end '$W1' --predicate 'eventMessage CONTAINS \"/private/var/db/hao/\"' --style compact" < /dev/null > "$D/mb/B-refuz-fereastra.txt"
NB=$(grep -a -c 'deny' "$D/mb/B-refuz-fereastra.txt")
if [ -s "$D/mb/B-refuz-fereastra.txt" ]; then ok "jurnalul ferestrei citit ($(wc -l < "$D/mb/B-refuz-fereastra.txt" | tr -d ' ') linii, refuzuri ${NB})"; else ko "jurnalul ferestrei 05:33–05:37 nu s-a putut citi"; fi

echo "=== pas C: refuzurile sandbox pentru cache-urile AOT de la pornire (ultimele 3 h)"
r 170 "/usr/bin/log show --last 3h --predicate 'eventMessage CONTAINS \"file-read-data /private/var/db/hao/\"' --style compact" < /dev/null > "$D/mb/C-refuz-3h.txt"
[ -s "$D/mb/C-refuz-3h.txt" ] && ok "jurnalul de 3 h citit ($(grep -a -c 'deny' "$D/mb/C-refuz-3h.txt") refuzuri)" || inf "niciun refuz în ultimele 3 h (sau jurnalul nu s-a citit)"

echo "=== pas D: lanțul apelului, procesele care lipseau din comanda 24"
r 170 "/usr/bin/log show --start '$W0' --end '$W1' --predicate 'process BEGINSWITH \"FaceTimeNotification\" OR process == \"NotificationCenter\" OR process == \"usernoted\" OR (process == \"runningboardd\" AND (eventMessage CONTAINS[c] \"facetime\" OR eventMessage CONTAINS[c] \"mobilephone\"))' --style compact" < /dev/null > "$D/mb/D-lant.txt"
[ -s "$D/mb/D-lant.txt" ] && ok "jurnalul lanțului citit ($(wc -l < "$D/mb/D-lant.txt" | tr -d ' ') linii)" || ko "jurnalul lanțului nu s-a putut citi"

echo "=== pas E: binarele lanțului (arhitecturi, drept app-sandbox; doar citire)"
rb 90 '
for b in /System/Applications/FaceTime.app/Contents/MacOS/FaceTime /System/Applications/Phone.app/Contents/MacOS/Phone \
         /System/Applications/FaceTime.app/Contents/XPCServices/*.xpc/Contents/MacOS/* \
         /System/Library/ExtensionKit/Extensions/FaceTimeNotificationExtension.appex/Contents/MacOS/FaceTimeNotificationExtension \
         /System/Library/CoreServices/NotificationCenter.app/Contents/MacOS/NotificationCenter /usr/sbin/usernoted; do
  [ -f "$b" ] || continue
  a=$(file -b "$b" | sed "s/Mach-O universal binary with //; s/Mach-O 64-bit executable //" | tr "\n" " " | cut -c1-90)
  sb=$(codesign -d --entitlements :- "$b" 2>/dev/null | grep -c "com.apple.security.app-sandbox")
  echo "BIN $(basename "$b")|$a|sandbox=$sb|$b"
done
' < /dev/null > "$D/mb/E-binare.txt"
sed 's/^BIN /    /' "$D/mb/E-binare.txt"
[ -s "$D/mb/E-binare.txt" ] && ok "binarele lanțului citite ($(grep -c '^BIN' "$D/mb/E-binare.txt"))" || ko "binarele lanțului nu s-au putut citi"
VE=$(awk -F'|' '/^BIN /{sub(/^BIN /,"",$1); printf "%s%s[%s]", (n++?"; ":""), $1, $3}' "$D/mb/E-binare.txt")

echo "=== analiză (pe iMac)"
"$PY" -I - "$D/mb" "$B24" > "$D/analiza.txt" 2>&1 <<'PYEOF'
import re, sys, os, collections
mb, b24 = sys.argv[1], sys.argv[2]
LANT = ['FaceTime', 'Phone', 'FaceTimeNotificationService', 'FaceTimeNotificationViewBridgeService', 'FaceTimeNotificationExtension',
        'NotificationCenter', 'usernoted', 'callservicesd', 'avconferenced', 'identityservicesd']
den = re.compile(r'Sandbox: ([^(]+)\((\d+)\) deny\(\d+\) file-read-data (/private/var/db/hao/\S+)')
def refuz(fn):
    c = collections.Counter(); pids = collections.defaultdict(set); files = collections.defaultdict(set)
    for l in open(fn, errors='replace'):
        m = den.search(l)
        if m: c[m.group(1)] += 1; pids[m.group(1)].add(m.group(2)); files[m.group(1)].add(m.group(3))
    return c, pids, files
c, pids, files = refuz(os.path.join(mb, 'B-refuz-fereastra.txt'))
print('REFUZ_FEREASTRA ' + ('; '.join(f'{p}({c[p]}, pid {",".join(sorted(pids[p]))})' for p in sorted(c, key=lambda k: -c[k])) or 'niciunul'))
print('REFUZ_LANT ' + ('; '.join(f'{p}: {"REFUZAT" if c.get(p) else "fără refuz"}' for p in LANT[:7])))
c3, p3, f3 = refuz(os.path.join(mb, 'C-refuz-3h.txt'))
print(f'REFUZ_3H procese {len(c3)}, refuzuri {sum(c3.values())}: ' + '; '.join(f'{p}({c3[p]})' for p, _ in c3.most_common(25)))
# lanțul: momentul pornirii (runningboard „Now tracking process”) și prima/ultima linie a fiecărui proces, pe fiecare probă
ts = re.compile(r'^\d{4}-\d\d-\d\d (\d\d:\d\d:\d\d\.\d+) +\S+ +([A-Za-z0-9_.]+)\[(\d+)')
track = re.compile(r'Now tracking process: \[(?:app|xpcservice|extension)<([^>(\[]+)')
def secs(t): h, m, s = t.split(':'); return int(h) * 3600 + int(m) * 60 + float(s)
def hm(x): h = int(x // 3600); m = int(x % 3600 // 60); s = x - h * 3600 - m * 60; return f'{h:02d}:{m:02d}:{s:06.3f}'
def lant(fns, w0, w1, eticheta):
    first = {}; last = {}; n = collections.Counter(); spawn = []; vazut = set()
    for fn in fns:
        for l in open(fn, errors='replace'):
            if l in vazut: continue          # aceeași linie poate fi și în D, și în jurnalul comenzii 24
            vazut.add(l)
            m = ts.match(l)
            if not m: continue
            t = secs(m.group(1))
            if not (w0 <= t <= w1): continue
            p = m.group(2) + '[' + m.group(3) + ']'
            if m.group(2) in LANT:
                first.setdefault(p, t); last[p] = t; n[p] += 1
            k = track.search(l)
            if k: spawn.append((t, k.group(1)))
    print(f'LANT {eticheta}')
    for t, s in sorted(set(spawn)): print(f'  {hm(t)}  pornit de runningboard: {s}')
    for p in sorted(first, key=lambda k: first[k]):
        if p.split('[')[0] in ('callservicesd', 'identityservicesd', 'avconferenced'): continue
        print(f'  {hm(first[p])} → {hm(last[p])}  {p}: {n[p]} linii')
D = os.path.join(mb, 'D-lant.txt')
lant([D, os.path.join(b24, 'proba-FaceTime.txt')], secs('05:33:40'), secs('05:34:05'), 'FaceTime (proprietar a văzut apelul la 05:33:55)')
lant([D, os.path.join(b24, 'proba-mobil-rece.txt')], secs('05:34:55'), secs('05:35:20'), 'mobil-rece (proprietar a văzut apelul la 05:35:14)')
lant([D, os.path.join(b24, 'proba-mobil-cald.txt')], secs('05:36:20'), secs('05:37:00'), 'mobil-cald (apelul nu a apărut; anulat 05:36:54)')
PYEOF
sed 's/^/    /' "$D/analiza.txt"
VB=$(sed -n 's/^REFUZ_LANT //p' "$D/analiza.txt" | head -1)
VC=$(sed -n 's/^REFUZ_3H //p' "$D/analiza.txt" | head -1 | cut -c1-400)
VD="$(grep -c 'pornit de runningboard' "$D/analiza.txt") porniri de procese în cele 3 probe; detalii în $(basename "$D")/analiza.txt"
grep -q '^REFUZ_LANT ' "$D/analiza.txt" && ok "analiza făcută" || ko "analiza a eșuat (vezi $D/analiza.txt)"
( cd "$D" && shasum -a 256 mb/* analiza.txt > SHA256SUMS.txt )
fin

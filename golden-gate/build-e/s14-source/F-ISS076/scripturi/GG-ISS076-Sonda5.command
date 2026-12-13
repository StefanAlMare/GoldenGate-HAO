#!/bin/bash
# GG-ISS076-Sonda5 r1 — comanda 32: merge procesorul MacBook-ului la viteza lui normală? (GG-ISS-076)
# Comanda 31 a arătat că pornirea Telefon/FaceTime stă în cod nativ macOS obișnuit (fonturi, layout, Swift), nu în HAO; firul principal
# al Telefon lucrează ~12 s. Rămâne de aflat dacă procesorul e frânat (baterie, alimentator, termic, Low Power Mode) sau e doar viteza lui.
# Proba (doar citire, ~2 min, nu atinge MacBook-ul, fără apeluri):
#   1. frecvența reală și limitele SMC (powermetrics, cu sudo), în repaus și sub sarcină pe un nucleu;
#   2. viteza de calcul nativ: md5 pe 3 GB de zerouri, pe MacBook și pe iMac (calibrare);
#   3. starea alimentării: pmset (Low Power Mode, limitele termice), bateria (ioreg, system_profiler).
# Raport: ~/Desktop/Golden/GG-ETAPA2/rapoarte/ISS076-Sonda5-<ora>.txt (+ dosar). Linia finală: GG_ISS076_SONDA5=PASS|FAIL.
set -u
G="$HOME/Desktop/Golden"; R="$G/GG-ETAPA2"; mkdir -p "$R/rapoarte"; T="${1:-}"
S=$(date +%Y%m%d-%H%M%S); OUT="$R/rapoarte/ISS076-Sonda5-$S.txt"; D="$R/rapoarte/ISS076-Sonda5-$S"; mkdir -p "$D"
PY=/opt/local/bin/python3.14; [ -x "$PY" ] || PY=/usr/bin/python3
S14=60BE1E0E-F680-436B-AFED-B491EA9ACEEF
. "$G/GG-RETEA/gg-macbook.sh" || { echo "STOP: lipsește ~/Desktop/Golden/GG-RETEA/gg-macbook.sh"; exit 1; }; GG_MB_ORA=0
CP="/tmp/gg-iss076e-%C"; PASS=0; FAIL=0; NV=0; PW=""; VT="?"; VF="?"; VA="?"; VC="?"
ok(){ PASS=$((PASS+1)); echo "PASS  $*"; }; ko(){ FAIL=$((FAIL+1)); echo "FAIL  $*"; }; nv(){ NV=$((NV+1)); echo "NOT_VERIFIED  $*"; }; inf(){ echo "INFO  $*"; }
r(){ perl -e 'alarm shift; exec @ARGV' "$1" "${SSH[@]}" "export PATH=/usr/bin:/bin:/usr/sbin:/sbin; $2" 2>/dev/null; }
rb(){ perl -e 'alarm shift; exec @ARGV' "$1" "${SSH[@]}" "export PATH=/usr/bin:/bin:/usr/sbin:/sbin; /bin/bash -s" 2>/dev/null <<< "$2"; }
curata(){ [ -n "${SSH+x}" ] && r 30 'pkill -f "gg-s[5]/run5" 2>/dev/null; rm -rf /tmp/gg-s5; true' < /dev/null >/dev/null
  [ -n "$PW" ] && [ -n "${SSH+x}" ] && printf '%s\n' "$PW" | perl -e 'alarm 30; exec @ARGV' "${SSH[@]}" "sudo -S -p '' -k true" > /dev/null 2>&1; PW=""; }
fin(){ curata; echo "=== rezumat Sonda5: PASS $PASS / FAIL $FAIL / NOT_VERIFIED $NV"
  echo "GG_S5_FRECVENTA=${VT}"; echo "GG_S5_CALCUL=${VF}"; echo "GG_S5_ALIMENTARE=${VA}"; echo "GG_S5_CONCLUZIE=${VC}"
  [ "$FAIL" = 0 ] && echo "GG_ISS076_SONDA5=PASS" || echo "GG_ISS076_SONDA5=FAIL"
  echo "Raport: $OUT"; echo "GG_ISS076_END $(date '+%F %T')"; echo "Spune-mi „Gata”."; ssh -O exit -o ControlPath="$CP" "$T" >/dev/null 2>&1
  exec >/dev/null 2>&1; i=0
  if [ -n "${OP:-}" ]; then while kill -0 "$OP" 2>/dev/null && [ $i -lt 150 ]; do sleep 0.1; i=$((i+1)); done; else sleep 3; fi; }
stop(){ ko "$*"; fin; exit 1; }
exec > >(while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done | tee "$OUT") 2>&1
OP=$!
exec 7>&1
echo "GG_ISS076_SONDA5 r1 start $(date '+%F %T')"
spune(){ local n i=0 m; n=$(( $(cat "$D/.nq" 2>/dev/null || echo 0) + 1 )); echo "$n" > "$D/.nq"; m=">>> [$n] $*"; printf '%s\n' "$m" >&7
  while [ $i -lt 80 ]; do grep -qF -- "$m" "$OUT" 2>/dev/null && break; sleep 0.1; i=$((i + 1)); done; sleep 0.2; }

echo "=== pas 0: intrări"
[ -x "$PY" ] || stop "lipsește python ($PY)"
DP=$(pgrep -f 'GG-S1[1-4]-(Dupa|Restart|Instalare|Pregatire)\.command|GG-S12-GardaAVC-Calificare\.command|GG-ISS0(68|76)-Sonda[1234]\.command' | tr '\n' ' ')
[ -z "${DP// /}" ] || stop "altă probă rulează încă pe iMac (pid $DP); las-o să termine, apoi pornește din nou"
gg_mb_gaseste "$T" || { echo "GG_ISS076_END (MacBook negăsit)"; exit 1; }; T=$GG_MB_TINTA
SSH=(ssh -o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=20 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=30m "${GG_MB_SSHID[@]}" "$T")
SCP=(scp -q -o ControlPath="$CP" "${GG_MB_SSHID[@]}")
spune "Parola MacBook-ului pentru SSH (o singură dată):"
"${SSH[@]}" true || { echo "STOP: conectarea SSH la $T nu a reușit; pe MacBook nu s-a pornit nimic"; exit 1; }
gg_mb_noteaza "$(r 20 'scutil --get LocalHostName' < /dev/null)"
busy=$(r 20 'pgrep -f "Developer/GG-[A-Z0-9]+[-/]|gg_userservice_relay|/tmp/gg-(a28|dif|s8|s9|s16|avcq|s2|s3|s4|s5)" | tr "\n" " "' < /dev/null)
[ -z "${busy// /}" ] || stop "pe MacBook rulează altă probă (pid $busy); n-o întrerup"
SNAP=$(r 20 'diskutil info / | awk -F": *" "/Snapshot UUID/{print \$2; exit}"' < /dev/null)
[ "$SNAP" = "$S14" ] && ok "MacBook pornit din S14 (${S14:0:8})" || stop "MacBook-ul nu e pornit din S14 (snapshot ${SNAP:-?})"
for n in 1 2 3; do printf '\a\n  Parola MacBook-ului pentru sudo (doar pentru powermetrics; nu se afișează și nu se salvează): ' > /dev/tty; IFS= read -r -s PW < /dev/tty; echo > /dev/tty
  printf '%s\n' "$PW" | perl -e 'alarm 60; exec @ARGV' "${SSH[@]}" "sudo -S -p '' -k -v" > /dev/null 2>&1 && break; echo "  sudo a refuzat parola (încercarea $n din 3)"; PW=""; done
[ -n "$PW" ] && ok "sudo acceptat (doar pentru powermetrics)" || nv "fără sudo: powermetrics nu rulează, restul probei da"
LD=$(r 20 'sysctl -n vm.loadavg' < /dev/null); inf "încărcarea MacBook-ului acum: ${LD:-?}"

echo "=== pas 1: MacBook (~1–2 min)"
rb 20 'mkdir -p /tmp/gg-s5 && cat > /tmp/gg-s5/run5.sh <<"EOS"
#!/bin/bash
# parola pe stdin (doar pentru powermetrics)
D=/tmp/gg-s5; IFS= read -r PW
hr(){ perl -MTime::HiRes=time -e "printf q(%.3f), time"; }
echo "LOAD $(sysctl -n vm.loadavg)"
echo "CPUMODEL $(sysctl -n machdep.cpu.brand_string)"
echo "NOMINAL $(sysctl -n hw.cpufrequency 2>/dev/null) MAX $(sysctl -n hw.cpufrequency_max 2>/dev/null) NCPU $(sysctl -n hw.physicalcpu)/$(sysctl -n hw.logicalcpu)"
pmset -g 2>&1 | sed "s/^/PMSET /"
pmset -g therm 2>&1 | sed "s/^/THERM /"
pmset -g batt 2>&1 | sed "s/^/BATT /"
ioreg -rn AppleSmartBattery -w0 2>/dev/null | grep -E "\"(CycleCount|MaxCapacity|DesignCapacity|AppleRawMaxCapacity|NominalChargeCapacity|PermanentFailureStatus|BatteryInstalled|ExternalConnected|IsCharging|FullyCharged|Temperature|Voltage|InstantAmperage|AdapterDetails|BatteryHealth|ChargerData)\"" | sed "s/^ */IOBAT /" | cut -c1-300
perl -e "alarm 90; exec @ARGV" system_profiler SPPowerDataType 2>&1 | grep -E "Condition|Cycle Count|Maximum Capacity|Full Charge|Charging|Connected|Wattage|Health|Installed|Low Power" | sed "s/^ */SPPOWER /"
if [ -n "$PW" ]; then
  printf "%s\n" "$PW" | sudo -S -p "" perl -e "alarm 30; exec @ARGV" /usr/bin/powermetrics --samplers cpu_power,smc -i 1000 -n 2 > $D/pm-repaus.txt 2>&1; echo "PMREPAUS rc=$?"
fi
t0=$(hr); ( dd if=/dev/zero bs=1048576 count=3072 2>/dev/null | /sbin/md5 -q > $D/md5.out 2>&1; echo "$(hr)" > $D/md5.end ) &
MP=$!
if [ -n "$PW" ]; then
  sleep 1; printf "%s\n" "$PW" | sudo -S -p "" perl -e "alarm 30; exec @ARGV" /usr/bin/powermetrics --samplers cpu_power,smc -i 1000 -n 4 > $D/pm-sarcina.txt 2>&1; echo "PMSARCINA rc=$?"
fi
i=0; while kill -0 $MP 2>/dev/null && [ $i -lt 120 ]; do sleep 1; i=$((i+1)); done
t1=$(cat $D/md5.end 2>/dev/null); echo "MD5 $t0 ${t1:-?} $(cat $D/md5.out 2>/dev/null)"
[ -f $D/pm-repaus.txt ] && sed "s/^/PMR /" $D/pm-repaus.txt | grep -a -i -E "frequency|mhz|temperature|plimit|prochot|fan|thermal|speed|error|denied|support" | head -40
[ -f $D/pm-sarcina.txt ] && sed "s/^/PMS /" $D/pm-sarcina.txt | grep -a -i -E "frequency|mhz|temperature|plimit|prochot|fan|thermal|speed|error|denied|support" | head -60
PW=""
echo SFARSIT
EOS
chmod 755 /tmp/gg-s5/run5.sh && echo GATA' < /dev/null | grep -q GATA || stop "scriptul de probă nu a putut fi pus în /tmp/gg-s5 pe MacBook"
printf '%s\n' "$PW" | perl -e 'alarm 300; exec @ARGV' "${SSH[@]}" "export PATH=/usr/bin:/bin:/usr/sbin:/sbin; /bin/bash /tmp/gg-s5/run5.sh" > "$D/macbook.txt" 2>/dev/null
grep -a -q '^SFARSIT' "$D/macbook.txt" && ok "măsurătorile de pe MacBook au rulat" || ko "măsurătorile de pe MacBook nu s-au terminat: $(tail -2 "$D/macbook.txt" | tr '\n' ' ')"

echo "=== pas 2: iMac, aceeași măsurătoare de calcul (calibrare)"
LI=$(sysctl -n vm.loadavg); t0=$(perl -MTime::HiRes=time -e 'printf q(%.3f), time'); H=$(dd if=/dev/zero bs=1048576 count=3072 2>/dev/null | /sbin/md5 -q); t1=$(perl -MTime::HiRes=time -e 'printf q(%.3f), time')
echo "IMAC $(sysctl -n machdep.cpu.brand_string) | LOAD $LI" > "$D/imac.txt"; echo "MD5 $t0 $t1 $H" >> "$D/imac.txt"
inf "iMac: md5 pe 3 GB în $(perl -e 'printf q(%.1f), $ARGV[1] - $ARGV[0]' "$t0" "$t1") s (încărcare $LI)"

echo "=== pas 3: analiza"
"$PY" -I - "$D" > "$D/analiza.txt" 2>&1 <<'PYEOF'
import os, re, sys
D = sys.argv[1]
mb = open(os.path.join(D, 'macbook.txt'), errors='replace').read().split('\n') if os.path.exists(os.path.join(D, 'macbook.txt')) else []
im = open(os.path.join(D, 'imac.txt'), errors='replace').read().split('\n') if os.path.exists(os.path.join(D, 'imac.txt')) else []
def f(x):
    try: return float(x.replace(',', '.'))
    except Exception: return None
def md5rate(L):
    for l in L:
        m = re.match(r'MD5 ([\d.]+) ([\d.]+) ([0-9a-f]{32})', l)
        if m:
            t = f(m.group(2)) - f(m.group(1))
            return (3072.0 / t if t > 0 else None), t, m.group(3)
    return None, None, None
rm, tm, hm = md5rate(mb); ri, ti, hi = md5rate(im)
print('MD5 MacBook %s MB/s (%s s) | iMac %s MB/s (%s s) | sume %s' % (
    '-' if rm is None else '%.0f' % rm, '-' if tm is None else '%.1f' % tm, '-' if ri is None else '%.0f' % ri, '-' if ti is None else '%.1f' % ti,
    'egale' if hm and hi and hm == hi else 'diferite sau lipsă'))
def pm(prefix):
    fr = []; temp = []; plim = []; proc = []; err = []
    for l in mb:
        if not l.startswith(prefix + ' '): continue
        x = l[len(prefix) + 1:]
        for m in re.finditer(r'([\d.,]+)\s*M[Hh]z', x):
            v = f(m.group(1))
            if v and 300 < v < 6000: fr.append(v)
        m = re.search(r'die temperature:\s*([\d.,]+)', x, re.I)
        if m: temp.append(f(m.group(1)))
        m = re.search(r'CPU Plimit:\s*([\d.,]+)', x, re.I)
        if m: plim.append(f(m.group(1)))
        m = re.search(r'prochots?:\s*(\d+)', x, re.I)
        if m: proc.append(int(m.group(1)))
        if re.search(r'error|denied|not supported|unsupported', x, re.I): err.append(x.strip()[:150])
    return fr, temp, plim, proc, err
R = pm('PMR'); S = pm('PMS')
def desc(name, t):
    fr, temp, plim, proc, err = t
    if not fr and not temp and err: return '%s: powermetrics a refuzat (%s)' % (name, err[0])
    if not fr and not temp: return '%s: fără date powermetrics' % name
    return '%s: frecvență medie %s MHz (max %s), temperatură %s °C, Plimit %s, prochot %s' % (
        name, '-' if not fr else '%.0f' % (sum(fr) / len(fr)), '-' if not fr else '%.0f' % max(fr),
        '-' if not temp else '%.0f' % max(temp), '-' if not plim else '%.2f' % max(plim), '-' if not proc else max(proc))
print('FRECV ' + desc('repaus', R) + ' | ' + desc('sarcină pe 1 nucleu', S))
for l in mb:
    if l.startswith('CPUMODEL '): print('MODEL MacBook ' + l[9:].strip())
    if l.startswith('LOAD '): print('MODEL încărcare MacBook ' + l[5:].strip())
for l in im:
    if l.startswith('IMAC '): print('MODEL iMac ' + l[5:].strip())
lpm = None; lim = {}
for l in mb:
    m = re.match(r'PMSET\s+(lowpowermode|powermode)\s+(\d+)', l)
    if m: lpm = (m.group(1), int(m.group(2)))
    m = re.match(r'THERM\s+(CPU_\w+)\s*=\s*(\d+)', l)
    if m: lim[m.group(1)] = int(m.group(2))
bat = [l[6:].strip() for l in mb if l.startswith('IOBAT ')]
spp = [l[8:].strip() for l in mb if l.startswith('SPPOWER ')]
batt = [l[5:].strip() for l in mb if l.startswith('BATT ') and l[5:].strip()]
for l in spp[:12]: print('SPP ' + l)
for l in bat[:16]: print('BAT ' + l)
frana = []
if lpm and lpm[1] != 0: frana.append('%s=%d' % lpm)
if lim.get('CPU_Speed_Limit', 100) < 100: frana.append('CPU_Speed_Limit=%d' % lim['CPU_Speed_Limit'])
fr = S[0]
if S[3] and max(S[3]) > 0: frana.append('prochot=%d' % max(S[3]))
if S[2] and max(S[2]) > 0: frana.append('Plimit=%.2f' % max(S[2]))
if fr and max(fr) < 2400: frana.append('frecvența sub sarcină doar %.0f MHz' % max(fr))
ratio = (ri / rm) if (ri and rm) else None
if ratio and ratio > 2.6: frana.append('calcul nativ de %.1f× mai lent decât iMac-ul (normal ~1.3–1.9×)' % ratio)
vt = desc('sarcină pe 1 nucleu', S)
vf = 'md5 nativ: MacBook %s MB/s, iMac %s MB/s, raport %s' % ('-' if rm is None else '%.0f' % rm, '-' if ri is None else '%.0f' % ri, '-' if ratio is None else '%.1f×' % ratio)
va = 'pmset %s; %s; %s' % ('%s=%d' % lpm if lpm else 'fără lowpowermode', ', '.join('%s=%d' % kv for kv in sorted(lim.items())) or 'fără limite termice raportate', (' / '.join(batt[:2]) or 'baterie: -'))
print('ALIM ' + va)
if frana: vc = 'PROCESOR FRÂNAT: ' + '; '.join(frana)
elif (fr and max(fr) >= 3000) or (ratio and ratio <= 2.2): vc = 'procesorul merge la viteza lui normală (fără frână); încetineala vine din cantitatea de cod nativ, nu din alimentare'
else: vc = 'neconcludent (lipsesc frecvența sau calibrarea)'
print('VT ' + vt); print('VF ' + vf); print('VA ' + va); print('CONCLUZIE ' + vc)
PYEOF
grep -a -E '^(MD5|FRECV|MODEL|ALIM|SPP|BAT|CONCLUZIE) ' "$D/analiza.txt" | sed 's/^/  /'
grep -a -q '^CONCLUZIE ' "$D/analiza.txt" && ok "analiza făcută" || ko "analiza nu a mers: $(tail -3 "$D/analiza.txt" | tr '\n' ' ')"
grep -a -q '^MD5 MacBook [0-9]' "$D/analiza.txt" && ok "viteza de calcul măsurată pe MacBook" || ko "viteza de calcul nu s-a putut măsura pe MacBook"
grep -a -q 'frecvență medie [0-9]' "$D/analiza.txt" && ok "frecvența citită (powermetrics)" || nv "frecvența nu s-a putut citi (powermetrics); concluzia se bazează pe calibrare"
VT=$(sed -n 's/^VT //p' "$D/analiza.txt" | head -1); VF=$(sed -n 's/^VF //p' "$D/analiza.txt" | head -1); VA=$(sed -n 's/^VA //p' "$D/analiza.txt" | head -1); VC=$(sed -n 's/^CONCLUZIE //p' "$D/analiza.txt" | head -1)
inf "dosarul: $D"
fin

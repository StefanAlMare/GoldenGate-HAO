#!/bin/bash
# GG-C2X-02-URMARIRE R2 (R2: și pașii lansator/iconițe/mutare: procesele Xcode pe P5Q, CPU, rapoartele de cădere noi, raportul pasului curent) · CORE2 · rulat pe iMac (dublu clic sau bash). Fereastră grafică (în browser, se reîmprospătează la 5 s) pentru
# GG-C2X-02-XCODE toolchain: pe etape (1 CLT → ~/Developer/GG-C2-TC, 2 proba clang/Swift, 3 Swift Build, 4 Swift 6.4.2, 5 agentul ⌘B),
# cât s-a copiat din cât, viteza, procesele de pe P5Q și ultimele linii din raport. DOAR CITIRE: nu oprește și nu schimbă rularea.
# Parola contului din Golden o dată, în acest Terminal. Închizi Terminalul = se oprește urmărirea.
set -u
T=${1:-gg-user@192.0.2.10}
C=$(cd "$(dirname "$0")" && pwd); TCD="$HOME/Desktop/Golden/GG-CORE2/C2-07-TOOLCHAIN"
CP=/tmp/gg-c2x-urm-ssh.$$; W=/tmp/gg-c2x-urm; mkdir -p "$W"; H=$W/index.html
O=(-o ConnectTimeout=20 -o ControlPath="$CP" -o ServerAliveInterval=15 -o UserKnownHostsFile="$HOME/.ssh/known_hosts_gg_c2nb_p5q" -o StrictHostKeyChecking=accept-new)
fin(){ ssh "${O[@]}" -O exit "$T" >/dev/null 2>&1; rm -f "$CP"; }
trap 'fin; exit' EXIT INT TERM
esc(){ sed -e 's/&/\&amp;/g' -e 's/</\&lt;/g' -e 's/>/\&gt;/g'; }
pagina(){ cat > "$H.tmp" <<EOH
<!DOCTYPE html><html><head><meta charset="utf-8"><meta http-equiv="refresh" content="5">
<title>P5Q · Xcode · $1</title><style>
body{font:14px -apple-system,Helvetica;background:#111;color:#ddd;margin:18px}
.b{font-size:38px;font-weight:700;padding:16px 22px;border-radius:12px;background:$2;color:#fff}
h3{margin:18px 0 6px;color:#9cf}pre{background:#1c1c1c;padding:10px;border-radius:8px;white-space:pre-wrap;margin:0}
table{border-collapse:collapse;width:100%;max-width:980px}td{padding:7px 10px;border-bottom:1px solid #2a2a2a;vertical-align:middle}
.bar{background:#2a2a2a;border-radius:6px;height:16px;width:320px}.fill{height:16px;border-radius:6px}
.ok{color:#6d6}.run{color:#fc6}.wait{color:#777}
</style></head><body>$3<p style="color:#777">Actualizat $(date +%T) · CORE2 · GG-C2X-02 Xcode · doar citire · $T</p></body></html>
EOH
mv -f "$H.tmp" "$H"; }
conectare(){ echo "[$(date +%T)] conectare la $T (parola contului din Golden):"; until ssh "${O[@]}" -o ControlMaster=yes -o ControlPersist=yes -fN "$T"; do echo "reîncerc în 3 s"; sleep 3; done; echo "[$(date +%T)] conectat. Urmărirea e în browser; lasă fereastra asta deschisă."; }

pagina "PREGĂTIRE" "#555" '<div class="b">PREGĂTIRE…</div><p>Calculez dimensiunile așteptate pe iMac, apoi cer parola contului din Golden în Terminal.</p>'
open "$H"
# dimensiunile așteptate (KB), măsurate pe iMac o singură dată
SDKT=$(readlink /Library/Developer/CommandLineTools/SDKs/MacOSX.sdk)
E1=$(du -sk /Library/Developer/CommandLineTools/usr /Library/Developer/CommandLineTools/Library/Developer "/Library/Developer/CommandLineTools/SDKs/${SDKT:-MacOSX.sdk}" 2>/dev/null | awk '{s+=$1} END{print s+0}')
E3=$(du -sk "$TCD/swb/pachet" 2>/dev/null | awk '{print $1+0}')
E4=$(du -sk "$TCD/swift642/x/swift-6.4.2-RELEASE-osx-package.pkg/Payload" 2>/dev/null | awk '{print $1+0}')
conectare

read -r -d '' REM <<'EOR'
d(){ [ -e "$1" ] && du -sk "$1" 2>/dev/null | awk '{print $1+0}' || echo 0; }
echo "S1P $(d ~/Developer/GG-C2-TC.part)"; echo "S1 $(d ~/Developer/GG-C2-TC)"
echo "S3 $(d ~/Developer/GG-C2-SWB)"; echo "S4P $(d ~/Developer/GG-C2-SW642.part)"; echo "S4 $(d ~/Developer/GG-C2-SW642)"
echo "PR $(ls -d ~/Developer/gg-c2-72.* 2>/dev/null | wc -l | tr -d ' ')"
echo "AG $( [ -f ~/Library/LaunchAgents/ro.goldengate.c2.xcode-build.plist ] && echo 1 || echo 0)"
echo "L $(sysctl -n vm.loadavg | tr -d '{}')"
netstat -ibn 2>/dev/null | awk '$1 ~ /^en[0-9]/ && $3 ~ /Link/ {i+=$7} END{print "N", i+0}'
ps -axo pid=,etime=,pcpu=,rss=,command= 2>/dev/null | grep -E 'GoldenGateStart|prepare\.py|Xcode-Locations/.*/MacOS|Xcode-27\.2\.app/Contents/MacOS/Xcode|Xcode-Real/.*/MacOS/Xcode|SWBBuildService|hao-embed|lsregister|GG-C2X-0|GG-C2-21|gg_lsinv' | grep -v grep | cut -c1-170 | sed 's/^/X /' | head -12
find ~/Library/Logs/DiagnosticReports /Library/Logs/DiagnosticReports -maxdepth 1 -name '*.ips' -mmin -60 2>/dev/null | grep -E '/(Xcode|hao|GoldenGateStart|SWBBuildService|python3)' | while read -r f; do echo "C $(stat -f '%Sm' -t '%H:%M:%S' "$f") $(basename "$f")"; done | sort | tail -6
ps -axo pid=,etime=,pcpu=,rss=,command= 2>/dev/null | grep -E ' (tar|bsdtar|clang|clang\+\+|swiftc|swift-frontend|ld|shasum|du) |GG-C2-TC|GG-C2-SW642|GG-C2-SWB|gg-c2-72' | grep -v -e grep -e 'du -sk' | cut -c1-170 | sed 's/^/P /' | head -12
EOR

bar(){ # $1 copiat KB  $2 așteptat KB  $3 culoare
  local p=0; (( $2 > 0 )) && p=$(( $1 * 100 / $2 )); (( p > 100 )) && p=100
  echo "<div class=\"bar\"><div class=\"fill\" style=\"width:${p}%;background:$3\"></div></div> $p% · $(( $1/1024 )) / $(( $2/1024 )) MB"; }
t0=0; n0=0; c0=0; prim=1
while :; do
  out=$(ssh "${O[@]}" -o ControlMaster=no -o BatchMode=yes "$T" "bash -s" <<<"$REM" 2>/dev/null)
  if [[ $? -ne 0 || -z $out ]]; then
    pagina "CONEXIUNE PIERDUTĂ" "#a60" '<div class="b">CONEXIUNE PIERDUTĂ</div><p>Reconectez; dacă se cere, scrie parola în Terminal.</p>'
    ssh "${O[@]}" -O check "$T" >/dev/null 2>&1 || conectare; sleep 3; continue; fi
  g(){ awk -v k="$1" '$1==k{print $2; exit}' <<<"$out"; }
  S1P=$(g S1P); S1=$(g S1); S3=$(g S3); S4P=$(g S4P); S4=$(g S4); PR=$(g PR); AG=$(g AG); N=$(awk '$1=="N"{print $2}' <<<"$out")
  L=$(grep '^L ' <<<"$out" | cut -c3-); procs=$(grep '^P ' <<<"$out" | cut -c3- | esc)
  RAP=$(ls -t "$C"/rapoarte/c2x-02-toolchain-*.txt 2>/dev/null | head -1); RAPX=$(ls -t "$C"/rapoarte/c2x-02-*.txt 2>/dev/null | head -1)
  coada=$(tail -10 "$RAPX" 2>/dev/null | grep -v '^dyld' | esc); xproc=$(grep '^X ' <<<"$out" | cut -c3- | esc); crash=$(grep '^C ' <<<"$out" | cut -c3- | esc)
  loc=$(pgrep -fl 'GG-C2X-02-XCODE.command|GG-C2X-0[3-6]' 2>/dev/null | grep -v pgrep | head -3 | cut -c1-120 | esc)
  cur=$(( S1P + S4P + S3 )); t=$(date +%s); vit="–"
  if (( !prim && t > t0 )); then vit="disc P5Q: $(( (cur - c0) / (t - t0) )) KB/s · rețea P5Q ↓ $(( (N - n0) / (t - t0) / 1024 )) KB/s"; fi
  t0=$t; n0=${N:-0}; c0=$cur; prim=0
  st(){ case $1 in ok) echo '<span class="ok">✓ gata</span>';; run) echo '<span class="run">✱ în curs</span>';; *) echo '<span class="wait">○ urmează</span>';; esac; }
  # etapele, după ce există pe P5Q
  e1=wait; e2=wait; e3=wait; e4=wait; e5=wait; b1=$(bar "${S1P:-0}" "$E1" '#fc6')
  (( ${S1P:-0} > 0 )) && e1=run
  (( ${S1:-0} > 0 )) && { e1=ok; b1=$(bar "$S1" "$E1" '#6d6'); }
  (( ${PR:-0} > 0 )) && e2=run
  (( ${S3:-0} > 0 || ${S4P:-0} > 0 || ${S4:-0} > 0 )) && { [[ $e1 == ok ]] && e2=ok; }
  grep -q 'GG_C2_72=PASS' "$RAP" 2>/dev/null && e2=ok
  (( ${S3:-0} > 0 )) && e3=run; (( ${S3:-0} * 100 >= E3 * 99 && E3 > 0 )) && e3=ok
  b4=$(bar "${S4P:-0}" "$E4" '#fc6'); (( ${S4P:-0} > 0 )) && e4=run
  (( ${S4:-0} > 0 )) && { e4=ok; b4=$(bar "$S4" "$E4" '#6d6'); }
  [[ ${AG:-0} == 1 ]] && e5=ok
  pas=$(basename "${RAPX:-x}" .txt | sed -E 's/^c2x-02-([a-z-]+)-.*/\1/')
  if [[ -n $loc ]]; then stare="RULEAZĂ: $pas"; cul="#246"
  elif grep -q "GG_C2X_02_IMAC=PASS" "$RAPX" 2>/dev/null; then stare="GATA: $pas"; cul="#285"
  elif grep -q 'GG_C2X_02_IMAC=FAIL' "$RAPX" 2>/dev/null; then stare="OPRIT: $pas (vezi raportul)"; cul="#a22"
  else stare="NU RULEAZĂ NICIO COMANDĂ"; cul="#555"; fi
  [[ -n $crash ]] && cul="#a22"
  if [[ -n $xproc ]]; then xst="Xcode / lansatorul rulează pe Core 2"; else xst="Xcode nu rulează pe Core 2"; fi
  corp="<div class=\"b\">$stare</div>
<h3>Etape</h3><table>
<tr><td>1</td><td>CLT nativ (clang Penryn) → ~/Developer/GG-C2-TC</td><td>$(st $e1)</td><td>$b1</td></tr>
<tr><td>2</td><td>Proba pe Q9300: C, C++, ObjC, apoi Swift</td><td>$(st $e2)</td><td>$( (( ${PR:-0} > 0 )) && echo 'compilează acum')</td></tr>
<tr><td>3</td><td>Serviciul Swift Build 6.4.2 → ~/Developer/GG-C2-SWB</td><td>$(st $e3)</td><td>$(bar "${S3:-0}" "$E3" '#6d6')</td></tr>
<tr><td>4</td><td>Swift 6.4.2 → ~/Developer/GG-C2-SW642</td><td>$(st $e4)</td><td>$b4</td></tr>
<tr><td>5</td><td>Agentul de login pentru ⌘B</td><td>$(st $e5)</td><td></td></tr></table>
<h3>Viteză</h3><pre>$vit · încărcare P5Q: $L</pre>
<h3>Xcode pe Core 2: $xst</h3><pre>${xproc:-–}</pre>
<h3>Rapoarte de cădere noi (ultima oră: Xcode, hao, lansator, Swift Build)</h3><pre>${crash:-niciunul}</pre>
<h3>Procese pe P5Q (tar, clang, swift…)</h3><pre>${procs:-niciunul acum}</pre>
<h3>Pe iMac</h3><pre>${loc:-comanda toolchain nu (mai) rulează în Terminal}</pre>
<h3>Ultimele linii din raport</h3><pre>${coada:-–}</pre>"
  pagina "$stare" "$cul" "$corp"; sleep 5
done

#!/bin/bash
# GG-VREME-P4 — miniatura hărții din Vremea, probă PRIVATĂ (nimic instalat, nimic modificat).
# Se rulează DUPĂ snapshotul cu modulul C (unitatea WeatherKit e87ba82e); fără ea Vremea cade la prognoză înainte de miniatură
#   și proba se oprește singură la pasul 0.
# Etape: pas 0 (≤30 s) stare + unitatea WeatherKit + care reparații grafice din C (13 fișiere + libmetalold-selectors) există pe E · pas 1 (≤280 s) o instanță SEPARATĂ de Vremea, cu HAO_CRASH_TRACE și
#   RB_VERBOSE=shaders (numele shaderelor refuzate de RenderBox); te întreabă ce vezi la miniatură (h/c/x) și la fundal (a/s),
#   apoi îți cere să deschizi harta mare din miniatură și să revii (o/k/g/x), urmărește dacă procesul cade și când,
#   apoi citește jurnalul ei: MetalOld „Compiler failed to build request”, RenderBox precondition, air.render_target,
#   composeFetchFrames, texturi comprimate, Kepler/R4 · pas 2 dovezile pe iMac + ZERO LEFTOVERS.
# Istoric de nerepetat (Work3 p.166–183, Work4 p.3–13): harta de bază se desenează; 3 shadere refuzate (air.render_target),
#   rescrise Metal 1.2 = PASS izolat dar cerc în aplicație; GT 650M respinge textura comprimată de precipitații; cerc și pe Intel.
set -u
D="$HOME/Desktop/Golden/GG-VREME-R1"; TARGET="${1:-<user>@<lan-ip>}"; mkdir -p "$D"
STAMP=$(date +%Y%m%d-%H%M%S); OUT="$D/Raport-VREME-P4-$STAMP.txt"; EV="$D/Dovezi-VREME-P4-$STAMP.tgz"
CP="/tmp/gg-vp4-%C"
SSH=(ssh -o ConnectTimeout=30 -o ServerAliveInterval=30 -o ServerAliveCountMax=40 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=30m "$TARGET")
read -r -d '' REMOTE <<'EOF'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
W="$HOME/Developer/GG-VREME-P4"
echo "VIATA_VP4 $(date '+%F %T') pid $$"
cd "$W" || { echo "STOP: nu pot intra în $W"; echo GG_VP4_REMOTE_END; exit 1; }
exec > >(while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done) 2>&1
t(){ perl -e 'my $s=shift; my $p=fork; if(!$p){setpgrp(0,0); exec @ARGV or exit 127} $SIG{ALRM}=sub{kill "KILL",-$p; exit 124}; alarm $s; waitpid $p,0; my $r=$?; exit(($r & 127) ? 128+($r & 127) : $r>>8)' "$@"; }
MY=""; mkdir -p dovezi; DR="$HOME/Library/Logs/DiagnosticReports"
WM=/System/Applications/Weather.app/Contents/Library/LoginItems/WeatherMenu.app; WA=/System/Applications/Weather.app
fin(){ for p in $MY; do kill -9 $p 2>/dev/null; done
  echo "pas 2: arhivez dovezile"; t 60 tar czf /tmp/gg-vreme-p4-dovezi.tgz -C "$W" dovezi 2>/dev/null && echo "dovezi: $(du -k /tmp/gg-vreme-p4-dovezi.tgz | cut -f1) KB"
  cd "$HOME"; rm -rf "$W"; echo "instanțe ale probei rămase: $(for p in $MY; do kill -0 $p 2>/dev/null && printf '%s ' $p; done)(gol = niciuna)"
  echo GG_VP4_REMOTE_END; exit 0; }
# găsește procesul pornit de probă după fișierul stderr pe care i l-am dat; rezervă: proces nou cu variabila noastră
pidof_err(){ name=$1; errf=$2; before=$3; P=""
  for i in $(seq 1 40); do
    for p in $(lsof -t "$errf" 2>/dev/null); do [ "$(ps -o comm= -p $p 2>/dev/null | sed 's#.*/##')" = "$name" ] && P=$p; done
    [ -n "$P" ] && break
    for p in $(pgrep -x "$name"); do case " $before " in *" $p "*) ;; *) ps eww -p $p 2>/dev/null | grep -q HAO_CRASH_TRACE && P=$p;; esac; done
    [ -n "$P" ] && break; sleep 0.5; done; echo "$P"; }
ips_of(){ grep -l "\"pid\" : $2," $(find "$DR" -name "$1-*.ips" -newer "$3" 2>/dev/null) /dev/null 2>/dev/null | head -1; }

echo "=== pas 0: stare (≤30 s)"
open --help 2>&1 | grep -q -- '--env' || { echo "STOP: open nu are --env pe acest macOS"; fin; }
echo "libhao $(shasum -a 256 /usr/lib/hao/libhao.dylib | cut -c1-8); unități /usr/lib/hao/if: $(ls /usr/lib/hao/if 2>/dev/null | wc -l | tr -d ' '); load: $(uptime | sed 's/.*load averages*: *//')"
echo "WeatherMenu active acum: $(pgrep -x WeatherMenu | tr '\n' ' ')| Weather active: $(pgrep -x Weather | tr '\n' ' ')"
echo "ultimele crash-uri Vremea: $(ls -t "$DR" 2>/dev/null | grep -E '^Weather(Menu)?-' | head -5 | tr '\n' ' ')"

echo "reparațiile grafice din C (Pasul2, 25.11) pe E: o = original Apple, C = varianta C, ? = alta, - = lipsă"
while IFS='|' read -r f o c; do [ -f "/$f" ] && h=$(shasum -a 256 "/$f" | cut -c1-8) || h=-
  case $h in $o) k=o;; $c) k=C;; -) k=-;; *) k="?";; esac; echo "  $k $h ${f##*/Frameworks/}" | sed 's#/Versions/A/Resources/default.metallib# metallib#'
done <<'GGM'
System/Library/Extensions/AppleIntelHD4000GraphicsGLDriver.bundle/Contents/MacOS/iCBE.dylib|b93b6e66|f18394a2
System/Library/Extensions/AppleIntelHD4000GraphicsMTLDriver.bundle/Contents/MacOS/libargbuf.dylib|2c05ddab|d991fe8d
System/Library/Frameworks/MetalFX.framework/Versions/A/Resources/default.metallib|c9be0f77|35fb4832
System/Library/Frameworks/MetalPerformanceShaders.framework/Versions/A/Frameworks/MPSImage.framework/Versions/A/Resources/default.metallib|7dbdf580|9d14bcbf
System/Library/Frameworks/MetalPerformanceShaders.framework/Versions/A/Frameworks/MPSNeuralNetwork.framework/Versions/A/Resources/default.metallib|3c41a9a5|a8d4e940
System/Library/Frameworks/SceneKit.framework/Versions/A/Resources/default.metallib|a0b6b1f2|6d08cbe6
System/Library/PrivateFrameworks/CoreRE.framework/Versions/A/Resources/default.metallib|3f1288f0|d419e55a
System/Library/PrivateFrameworks/RenderBox.framework/Versions/A/Resources/default.metallib|ebd2ecbe|decab11d
System/Library/PrivateFrameworks/Tungsten.framework/Versions/A/Resources/default.metallib|fa11d4d1|ad92355a
System/Library/PrivateFrameworks/VFX.framework/Versions/A/Resources/default.metallib|ebf6ac90|baa9d9ed
System/Library/PrivateFrameworks/VectorKit.framework/Versions/A/Resources/default.metallib|334e8f42|ca8dbf24
System/iOSSupport/System/Library/Frameworks/SceneKit.framework/Versions/A/Resources/default.metallib|3b5a3955|a9c82a20
GGM
[ -f /usr/lib/libmetalold-selectors.dylib ] && echo "  libmetalold-selectors.dylib: $(shasum -a 256 /usr/lib/libmetalold-selectors.dylib | cut -c1-8) (fundalul ColorRamps din C era în ea)" || echo "  libmetalold-selectors.dylib: lipsă"
[ -f /usr/lib/hao/if/e87ba82e89d6375fa93b64bde904a68d ] || { echo "STOP: unitatea WeatherKit (modulul C) nu e instalată; Vremea ar cădea la prognoză înainte de miniatură. Rulează P4 după snapshotul cu modulul C."; fin; }
echo "unitatea WeatherKit instalată: $(shasum -a 256 /usr/lib/hao/if/e87ba82e89d6375fa93b64bde904a68d | cut -c1-8)"
echo; echo "=== pas 1: Weather separat: fundal, miniatură, hartă mare și înapoi (≤280 s)"
B=$(pgrep -x Weather | tr '\n' ' '); touch t3; T3=$(date '+%Y-%m-%d %H:%M:%S')
open -n --env HAO_CRASH_TRACE=1 --env RB_VERBOSE=shaders --stdout "$W/dovezi/w.out" --stderr "$W/dovezi/w.err" "$WA" || echo "open Weather a eșuat"
P=$(pidof_err Weather "$W/dovezi/w.err" "$B")
if [ -z "$P" ]; then echo "instanța Weather a probei nu a fost găsită în 20 s"
else MY="$MY $P"; echo "Weather al probei: pid $P"; sleep 20
  kill -0 $P 2>/dev/null && echo "PAS1 întrebare miniatură (INTREABA_HARTA): fereastra e deschisă de 20 s" || echo "Weather (pid $P) s-a oprit în primele 20 s"
  s=$(date +%s); while [ $(( $(date +%s)-s )) -lt 200 ]; do kill -0 $P 2>/dev/null || break; sleep 2; done
  kill -0 $P 2>/dev/null && { echo "REZULTAT pas 1: Weather a rezistat ~220 s (miniatură, hartă mare, înapoi); îl închid"; kill -9 $P; } || echo "REZULTAT pas 1: Weather (pid $P) s-a OPRIT la ~$(( $(date +%s)-s+20 )) s de la pornire"
  echo "citesc jurnalul procesului (maximum 60 s)"
  t 60 log show --start "$T3" --style compact --predicate "processID == $P" > dovezi/weather-log.txt 2>/dev/null
  echo "jurnal Weather: $(wc -l < dovezi/weather-log.txt | tr -d ' ') linii"
  K='render_target|air\.|AIR|MTLCompiler|Compiler failed|precondition|renderbox|shader|pipeline|MapKit|VectorKit|MKMapSnapshot|composeFetchFrames|compress|PixelFormat|GG_E_KEPLER|GG_E_R4_ABI|ColorRamp|texture'
  echo "  potriviri pe cuvinte-cheie: $(grep -a -c -E "$K" dovezi/weather-log.txt)"
  grep -a -E "$K" dovezi/weather-log.txt | grep -a -i -E 'error|fail|refus|invalid|unsupported|not supported|cannot' | cut -c1-260 | sort | uniq -c | sort -rn | head -15 | sed 's/^/  /'
  sleep 8; I=$(ips_of Weather $P t3); [ -n "$I" ] && { cp "$I" dovezi/; echo "raport crash Weather: $(basename "$I")"; } || echo "raport crash Weather: niciunul pentru pid $P"
  echo "stderr HAO Weather: $(wc -l < dovezi/w.err 2>/dev/null | tr -d ' ') linii; linii cheie:"
  grep -a -E 'hao: fault|hao-refusal|REFUSED|Swift value|uncertified|known-wrong|callee|CurrentA0V4date|fetchA03for|stack' dovezi/w.err 2>/dev/null | grep -v 'function-pointer slots' | tail -12 | cut -c1-240 | sed 's/^/  /'
  [ -f dovezi/w.err ] && { tail -c 30000000 dovezi/w.err > dovezi/w.err.c; mv dovezi/w.err.c dovezi/w.err; }
fi
fin
EOF
{
echo "GG_VREME_P4 start $(date '+%F %T')"
echo "[$(date +%T)] verific MacBook-ul prin SSH"
busy=$("${SSH[@]}" 'pgrep -f "Developer/GG-(R3[0-9]b?|R4[0-9]b?|VREME-P[0-9])/" | tr "\n" " "' 2>/dev/null) || { echo "STOP: MacBook-ul nu răspunde prin SSH"; exit 1; }
[ -z "${busy// /}" ] || { echo "STOP: pe MacBook rulează deja o probă (pid $busy); las-o să termine"; exit 1; }
"${SSH[@]}" 'rm -rf "$HOME/Developer/GG-VREME-P4" /tmp/gg-vreme-p4.txt /tmp/gg-vreme-p4-dovezi.tgz; mkdir -p "$HOME/Developer/GG-VREME-P4"' 2>&1
st=$(printf '%s' "$REMOTE" | "${SSH[@]}" 'cat > "$HOME/Developer/GG-VREME-P4/p4.sh"; nohup bash "$HOME/Developer/GG-VREME-P4/p4.sh" > /tmp/gg-vreme-p4.txt 2>&1 & echo "@@PID $!"' 2>&1)
RP=$(printf '%s\n' "$st" | sed -n 's/^@@PID \([0-9][0-9]*\)$/\1/p' | tail -1)
[ -n "$RP" ] || { echo "STOP: pornirea pe MacBook a eșuat: $st"; exit 1; }
echo "[$(date +%T)] pornit pe MacBook (pid $RP); aștept prima linie (maximum 30 s)"
ok=0; for i in 1 2 3 4 5 6; do sleep 5; "${SSH[@]}" 'grep -q "^VIATA_VP4" /tmp/gg-vreme-p4.txt 2>/dev/null' && { ok=1; break; }; done
if [ $ok = 0 ]; then
  echo "STOP: testul de viață a eșuat (fără prima linie în 30 s). Stare:"
  "${SSH[@]}" "ps -o pid,etime,stat,command -p $RP 2>&1 | cut -c1-200; head -c 600 /tmp/gg-vreme-p4.txt; kill -9 $RP 2>/dev/null; rm -rf \$HOME/Developer/GG-VREME-P4 /tmp/gg-vreme-p4.txt" 2>&1 | sed 's/^/    /'
  ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1; echo "GG_VREME_P4_END (eșuat la testul de viață)"; exit 1
fi
echo "[$(date +%T)] test de viață trecut"
n=0; fin=0; t0=$(date +%s); last=$t0; lp=$t0; fail=0; pas="(început)"; asked=0
PULS='ps -axo pid=,ppid=,etime=,pcpu=,comm= | awk -v r='"$RP"' '"'"'{pp[$1]=$2; l[$1]=$0} END{for(p in pp){q=p; n=0; while(q!="" && q!=r && n<50){q=pp[q]; n++} if(q==r && p!=r) print l[p]}}'"'"' | awk '"'"'$5 !~ /(bash|sh|sleep|perl|ps|awk|date|sed|grep|tr|cut|wc|cat|tee)$/ {c=$5; sub(/.*\//,"",c); printf "%s %s %s%%; ", c, $3, $4}'"'"'; echo; uptime | sed "s/.*load averages*: *//"'
for i in $(seq 1 90); do
  sleep 10
  chunk=$("${SSH[@]}" "f=/tmp/gg-vreme-p4.txt; c=\$(wc -l < \$f 2>/dev/null | tr -d ' '); c=\${c:-0}; [ \$c -gt $n ] && sed -n \"$((n+1)),\${c}p\" \$f; echo \"@@C \$c\"; kill -0 $RP 2>/dev/null && echo '@@VIU 1' || echo '@@VIU 0'" 2>/dev/null) || { fail=$((fail+1)); [ $fail -ge 6 ] && echo "[$(date +%T)] ATENȚIE: SSH nu răspunde de $((fail*10)) s"; continue; }
  fail=0
  c=$(printf '%s\n' "$chunk" | sed -n 's/^@@C \([0-9][0-9]*\)$/\1/p' | tail -1); [ -n "$c" ] || continue
  new=$(printf '%s\n' "$chunk" | grep -v '^@@' | grep -v '^$'); [ -n "$new" ] && { printf '%s\n' "$new"; pas=$(printf '%s\n' "$new" | tail -1 | sed 's/^\[[0-9:]*\] *//' | cut -c1-90); }
  [ "$c" -gt "$n" ] && { n=$c; last=$(date +%s); lp=$last; }
  if [ $asked = 0 ] && printf '%s\n' "$new" | grep -q INTREABA_HARTA; then asked=1
    printf '\n>>> Uită-te ACUM la MacBook, în fereastra Vremea. Miniatura hărții arată: h = hartă, c = cerc gol, x = altceva, Enter = nu se vede (60 s): '
    ans=""; read -t 60 -r ans </dev/tty; echo "[$(date +%T)] răspuns Alex, miniatura hărții: ${ans:-fără răspuns}"
    printf '>>> Fundalul prognozei: a = animat, s = static, Enter = nu se vede (30 s): '
    ans=""; read -t 30 -r ans </dev/tty; echo "[$(date +%T)] răspuns Alex, fundal: ${ans:-fără răspuns}"
    printf '>>> Acum dă clic pe miniatură ca să deschizi harta mare, mișc-o 10 s, apoi revino la prognoză și mai schimbă o dată orașul.\n    Când ai terminat scrie: o = totul ok, k = Vremea s-a închis, g = harta mare goală, x = altceva (90 s): '
    ans=""; read -t 90 -r ans </dev/tty; echo "[$(date +%T)] răspuns Alex, hartă mare și înapoi: ${ans:-fără răspuns}"; fi
  printf '%s\n' "$chunk" | grep -q GG_VP4_REMOTE_END && { fin=1; break; }
  if printf '%s\n' "$chunk" | grep -q '^@@VIU 0'; then
    sleep 2; rest=$("${SSH[@]}" "sed -n '$((n+1)),\$p' /tmp/gg-vreme-p4.txt" 2>/dev/null); [ -n "$rest" ] && printf '%s\n' "$rest"
    printf '%s\n' "$rest" | grep -q GG_VP4_REMOTE_END && { fin=1; break; }
    echo "[$(date +%T)] STOP: procesul de pe MacBook (pid $RP) nu mai există și n-a ajuns la final"; break
  fi
  now=$(date +%s)
  if [ $((now-last)) -ge 30 ] && [ $((now-lp)) -ge 30 ]; then lp=$now
    pl=$("${SSH[@]}" "$PULS" 2>/dev/null); act=$(printf '%s\n' "$pl" | sed -n 1p); ld=$(printf '%s\n' "$pl" | sed -n 2p)
    echo "[$(date +%T)] (puls) $(( (now-last)/60 ))m$(( (now-last)%60 ))s fără linii noi, total $(( (now-t0)/60 )) min | pas: $pas | activ: ${act:-nimic în afară de script} | load: ${ld:-?}"
  fi
done
[ $fin = 1 ] || echo "ATENȚIE: proba n-a terminat normal; ieșirea rămâne pe MacBook în /tmp/gg-vreme-p4.txt"
scp -q -o ControlPath="$CP" "$TARGET:/tmp/gg-vreme-p4-dovezi.tgz" "$EV" 2>/dev/null && echo "[$(date +%T)] dovezi copiate: $EV" || echo "[$(date +%T)] dovezi: nimic de copiat"
[ $fin = 1 ] && "${SSH[@]}" 'rm -f /tmp/gg-vreme-p4.txt /tmp/gg-vreme-p4-dovezi.tgz; ls -d "$HOME/Developer/GG-VREME-P4" /tmp/gg-vreme-p4* 2>/dev/null || echo "curățare MacBook: ZERO LEFTOVERS"' 2>&1
ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1
echo "GG_VREME_P4_END $(date '+%F %T')"
} 2>&1 | tee "$OUT"
echo; echo "Raport: $OUT"; echo "Spune-mi „Gata”."

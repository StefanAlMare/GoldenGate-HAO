#!/bin/bash
# GG-VREME-P2 — Vremea, probă PRIVATĂ pe MacBook: nimic instalat, nimic modificat în sistem.
# Etape (fiecare cu limită reală de timp):
#   pas 0 (≤30 s)  starea: libhao, unități, WeatherMenu active, ultimele crash-uri Vremea.
#   pas 1 (≤60 s)  octeții WeatherKit din jurul +0x14049b (WeatherMenu) și +0xa45c8 (Weather), pentru dezasamblare pe iMac/cloud,
#                  și numele tipului generic de la +0x175c2c (r15 în crash-ul Weather 17:35, metadata generică = 0x6b).
#   pas 2 (≤200 s) O instanță SEPARATĂ de WeatherMenu cu HAO_VERBOSE=1 HAO_CRASH_TRACE=1 (singurele diagnoze permise de HAO
#                  proceselor protejate; HAO_IF_DIR e ignorat la ele). Așteaptă crash-ul max 180 s, ia raportul .ips al acelui pid.
#   pas 3 (≤150 s) O instanță SEPARATĂ de Weather cu HAO_VERBOSE=1 HAO_CRASH_TRACE=1: te întreabă ce vezi la miniatura hărții, apoi citește
#                  jurnalul ei (render_target, shadere, pipeline Metal, MapKit/VectorKit, Kepler/R4 ABI).
#   pas 4          arhivează dovezile, le aduce pe iMac, oprește instanțele probei, șterge tot de pe MacBook (ZERO LEFTOVERS).
# Afișare: oră pe fiecare linie, test de viață (prima linie în 30 s, altfel STOP), puls la ~30 s fără linii noi (doar afișează).
set -u
D="$HOME/Desktop/Golden/GG-VREME-R1"; TARGET="${1:-<user>@<lan-ip>}"; mkdir -p "$D"
STAMP=$(date +%Y%m%d-%H%M%S); OUT="$D/Raport-VREME-P2-$STAMP.txt"; EV="$D/Dovezi-VREME-P2-$STAMP.tgz"
CP="/tmp/gg-vp2-%C"
SSH=(ssh -o ConnectTimeout=30 -o ServerAliveInterval=30 -o ServerAliveCountMax=40 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=30m "$TARGET")
read -r -d '' REMOTE <<'EOF'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
W="$HOME/Developer/GG-VREME-P2"
echo "VIATA_VP2 $(date '+%F %T') pid $$"
cd "$W" || { echo "STOP: nu pot intra în $W"; echo GG_VP2_REMOTE_END; exit 1; }
exec > >(while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done) 2>&1
t(){ perl -e 'my $s=shift; my $p=fork; if(!$p){setpgrp(0,0); exec @ARGV or exit 127} $SIG{ALRM}=sub{kill "KILL",-$p; exit 124}; alarm $s; waitpid $p,0; my $r=$?; exit(($r & 127) ? 128+($r & 127) : $r>>8)' "$@"; }
MY=""; mkdir -p dovezi; DR="$HOME/Library/Logs/DiagnosticReports"
WM=/System/Applications/Weather.app/Contents/Library/LoginItems/WeatherMenu.app; WA=/System/Applications/Weather.app
fin(){ for p in $MY; do kill -9 $p 2>/dev/null; done
  echo "pas 4: arhivez dovezile"; t 60 tar czf /tmp/gg-vreme-p2-dovezi.tgz -C "$W" dovezi 2>/dev/null && echo "dovezi: $(du -k /tmp/gg-vreme-p2-dovezi.tgz | cut -f1) KB"
  cd "$HOME"; rm -rf "$W"; echo "instanțe ale probei rămase: $(for p in $MY; do kill -0 $p 2>/dev/null && printf '%s ' $p; done)(gol = niciuna)"
  echo GG_VP2_REMOTE_END; exit 0; }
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

echo; echo "=== pas 1: octeții WeatherKit (≤60 s)"
SDK=$(ls -d /Library/Developer/CommandLineTools/SDKs/MacOSX27*.sdk 2>/dev/null | tail -1)
cat > wkhex.c <<'X'
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>
#include <dlfcn.h>
#include <mach-o/dyld.h>
int main(int c,char**v){ const char*p="/System/Library/Frameworks/WeatherKit.framework/Versions/A/WeatherKit"; const unsigned char*h=0; uint32_t i; int k;
 if(!dlopen(p,RTLD_LAZY)){ printf("HEXERR dlopen: %s\n",dlerror()); return 1; }
 for(i=0;i<_dyld_image_count();i++){ const char*n=_dyld_get_image_name(i); if(n&&!strcmp(n,p)){ h=(const unsigned char*)_dyld_get_image_header(i); break; } }
 if(!h){ puts("HEXERR imaginea nu e încărcată"); return 1; }
 for(k=1;k<c;k++){ if(v[k][0]=='d'){ unsigned long off=strtoul(v[k]+2,0,16); const unsigned char*q=h+off; int32_t r; uint32_t fl; memcpy(&fl,q,4);
   printf("DESC %s flags=0x%x",v[k],fl); for(int f=1;f<=2;f++){ memcpy(&r,q+4*f,4); const unsigned char*t=q+4*f+r; long o=(long)(t-h);
     if(f==2 && o>0 && o<0x4000000){ printf(" nume@0x%lx=",o); for(int z=0;z<80&&t[z]>=32&&t[z]<127;z++) putchar(t[z]); }
     if(f==1) printf(" parinte@0x%lx",o&~1L); } printf("\n"); continue; }
  unsigned long off=strtoul(v[k],0,16), st=off-0x600, j;
  printf("HEXBEGIN %s start=0x%lx len=0x640\n",v[k],st);
  for(j=0;j<0x640;j++){ if(j%32==0) printf("%08lx:",st+j); printf(" %02x",h[st+j]); if(j%32==31) printf("\n"); }
  printf("HEXEND %s\n",v[k]); }
 return 0; }
X
if t 45 /usr/bin/clang -arch x86_64 ${SDK:+-isysroot "$SDK"} wkhex.c -o wkhex > dovezi/wkhex-comp.log 2>&1; then
  t 10 ./wkhex 14049b a45c8 d:175c2c > dovezi/wkhex.txt 2>&1; echo "octeți salvați: $(grep -c '^HEXBEGIN' dovezi/wkhex.txt)/2 zone; $(grep -E 'HEXERR|^DESC' dovezi/wkhex.txt | head -2 | tr '\n' ' ' | cut -c1-200)"
else echo "wkhex: compilare eșuată sau peste 45 s (continui): $(head -2 dovezi/wkhex-comp.log | tr '\n' ' ' | cut -c1-200)"; fi

echo; echo "=== pas 2: WeatherMenu separat, cu diagnoză HAO (≤200 s)"
B=$(pgrep -x WeatherMenu | tr '\n' ' '); touch t2
open -n -g -j --env HAO_VERBOSE=1 --env HAO_CRASH_TRACE=1 --stdout "$W/dovezi/wm.out" --stderr "$W/dovezi/wm.err" "$WM" || echo "open WeatherMenu a eșuat"
P=$(pidof_err WeatherMenu "$W/dovezi/wm.err" "$B")
if [ -z "$P" ]; then echo "instanța WeatherMenu a probei nu a fost găsită în 20 s (stderr: $(wc -l < dovezi/wm.err 2>/dev/null) linii)"
else MY="$MY $P"; echo "WeatherMenu al probei: pid $P; aștept crash-ul (maximum 180 s; puls în iMac)"
  s=$(date +%s); alive=1; while [ $(( $(date +%s)-s )) -lt 180 ]; do kill -0 $P 2>/dev/null || { alive=0; break; }; sleep 2; done
  [ $alive = 1 ] && { echo "REZULTAT pas 2: pid $P trăiește după 180 s (fără crash); îl opresc"; kill -9 $P; } || echo "REZULTAT pas 2: pid $P s-a oprit după $(( $(date +%s)-s )) s"
  sleep 10; I=$(ips_of WeatherMenu $P t2); [ -n "$I" ] && { cp "$I" dovezi/; echo "raport crash: $(basename "$I")"; grep -o '"symbol":"[^"]*"' "$I" | head -3 | tr '\n' ' '; echo; } || echo "raport crash: niciunul pentru pid $P"
fi
echo "stderr HAO WeatherMenu: $(wc -l < dovezi/wm.err 2>/dev/null | tr -d ' ') linii; linii cheie:"
grep -a -E 'hao: fault|hao-refusal|REFUSED|Swift value|uncertified|known-wrong|task_create|callee|WeatherKit|guest (pc|stack)|backtrace' dovezi/wm.err 2>/dev/null | grep -v 'function-pointer slots' | tail -25 | cut -c1-260 | sed 's/^/  /'
[ -f dovezi/wm.err ] && { tail -c 30000000 dovezi/wm.err > dovezi/wm.err.c; mv dovezi/wm.err.c dovezi/wm.err; }

echo; echo "=== pas 3: Weather separat + miniatura hărții (≤150 s)"
B=$(pgrep -x Weather | tr '\n' ' '); touch t3; T3=$(date '+%Y-%m-%d %H:%M:%S')
open -n --env HAO_VERBOSE=1 --env HAO_CRASH_TRACE=1 --stdout "$W/dovezi/w.out" --stderr "$W/dovezi/w.err" "$WA" || echo "open Weather a eșuat"
P=$(pidof_err Weather "$W/dovezi/w.err" "$B")
if [ -z "$P" ]; then echo "instanța Weather a probei nu a fost găsită în 20 s"
else MY="$MY $P"; echo "Weather al probei: pid $P"; sleep 20
  kill -0 $P 2>/dev/null && echo "PAS3 întrebare miniatură (INTREABA_HARTA): fereastra e deschisă de 20 s" || echo "Weather (pid $P) s-a oprit în primele 20 s"
  s=$(date +%s); while [ $(( $(date +%s)-s )) -lt 75 ]; do kill -0 $P 2>/dev/null || break; sleep 2; done
  kill -0 $P 2>/dev/null && { echo "REZULTAT pas 3: Weather trăiește după ~95 s; îl închid"; kill -9 $P; } || echo "REZULTAT pas 3: Weather (pid $P) s-a oprit singur"
  echo "citesc jurnalul procesului (maximum 60 s)"
  t 60 log show --start "$T3" --style compact --predicate "processID == $P" > dovezi/weather-log.txt 2>/dev/null
  echo "jurnal Weather: $(wc -l < dovezi/weather-log.txt | tr -d ' ') linii"
  K='render_target|air\.|AIR|MTLCompiler|compil|shader|pipeline|RenderPipeline|MapKit|VectorKit|MKMapSnapshot|snapshot|GG_E_KEPLER|GG_E_R4_ABI|ColorRamp|texture'
  echo "  potriviri pe cuvinte-cheie: $(grep -a -c -E "$K" dovezi/weather-log.txt)"
  grep -a -E "$K" dovezi/weather-log.txt | grep -a -i -E 'error|fail|refus|invalid|unsupported|not supported|cannot' | cut -c1-260 | sort | uniq -c | sort -rn | head -15 | sed 's/^/  /'
  sleep 8; I=$(ips_of Weather $P t3); [ -n "$I" ] && { cp "$I" dovezi/; echo "raport crash Weather: $(basename "$I")"; } || echo "raport crash Weather: niciunul pentru pid $P"
  echo "stderr HAO Weather: $(wc -l < dovezi/w.err 2>/dev/null | tr -d ' ') linii; linii cheie:"
  grep -a -E 'hao: fault|hao-refusal|REFUSED|Swift value|uncertified|known-wrong|callee|WeatherKit' dovezi/w.err 2>/dev/null | grep -v 'function-pointer slots' | tail -12 | cut -c1-240 | sed 's/^/  /'
  [ -f dovezi/w.err ] && { tail -c 30000000 dovezi/w.err > dovezi/w.err.c; mv dovezi/w.err.c dovezi/w.err; }
fi
fin
EOF
{
echo "GG_VREME_P2 start $(date '+%F %T')"
echo "[$(date +%T)] verific MacBook-ul prin SSH"
busy=$("${SSH[@]}" 'pgrep -f "Developer/GG-(R3[0-9]b?|R4[0-9]b?|VREME-P[0-9])/" | tr "\n" " "' 2>/dev/null) || { echo "STOP: MacBook-ul nu răspunde prin SSH"; exit 1; }
[ -z "${busy// /}" ] || { echo "STOP: pe MacBook rulează deja o probă (pid $busy); las-o să termine"; exit 1; }
"${SSH[@]}" 'rm -rf "$HOME/Developer/GG-VREME-P2" /tmp/gg-vreme-p2.txt /tmp/gg-vreme-p2-dovezi.tgz; mkdir -p "$HOME/Developer/GG-VREME-P2"' 2>&1
st=$(printf '%s' "$REMOTE" | "${SSH[@]}" 'cat > "$HOME/Developer/GG-VREME-P2/p2.sh"; nohup bash "$HOME/Developer/GG-VREME-P2/p2.sh" > /tmp/gg-vreme-p2.txt 2>&1 & echo "@@PID $!"' 2>&1)
RP=$(printf '%s\n' "$st" | sed -n 's/^@@PID \([0-9][0-9]*\)$/\1/p' | tail -1)
[ -n "$RP" ] || { echo "STOP: pornirea pe MacBook a eșuat: $st"; exit 1; }
echo "[$(date +%T)] pornit pe MacBook (pid $RP); aștept prima linie (maximum 30 s)"
ok=0; for i in 1 2 3 4 5 6; do sleep 5; "${SSH[@]}" 'grep -q "^VIATA_VP2" /tmp/gg-vreme-p2.txt 2>/dev/null' && { ok=1; break; }; done
if [ $ok = 0 ]; then
  echo "STOP: testul de viață a eșuat (fără prima linie în 30 s). Stare:"
  "${SSH[@]}" "ps -o pid,etime,stat,command -p $RP 2>&1 | cut -c1-200; head -c 600 /tmp/gg-vreme-p2.txt; kill -9 $RP 2>/dev/null; rm -rf \$HOME/Developer/GG-VREME-P2 /tmp/gg-vreme-p2.txt" 2>&1 | sed 's/^/    /'
  ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1; echo "GG_VREME_P2_END (eșuat la testul de viață)"; exit 1
fi
echo "[$(date +%T)] test de viață trecut"
n=0; fin=0; t0=$(date +%s); last=$t0; lp=$t0; fail=0; pas="(început)"; asked=0
PULS='ps -axo pid=,ppid=,etime=,pcpu=,comm= | awk -v r='"$RP"' '"'"'{pp[$1]=$2; l[$1]=$0} END{for(p in pp){q=p; n=0; while(q!="" && q!=r && n<50){q=pp[q]; n++} if(q==r && p!=r) print l[p]}}'"'"' | awk '"'"'$5 !~ /(bash|sh|sleep|perl|ps|awk|date|sed|grep|tr|cut|wc|cat|tee)$/ {c=$5; sub(/.*\//,"",c); printf "%s %s %s%%; ", c, $3, $4}'"'"'; echo; uptime | sed "s/.*load averages*: *//"'
for i in $(seq 1 90); do
  sleep 10
  chunk=$("${SSH[@]}" "f=/tmp/gg-vreme-p2.txt; c=\$(wc -l < \$f 2>/dev/null | tr -d ' '); c=\${c:-0}; [ \$c -gt $n ] && sed -n \"$((n+1)),\${c}p\" \$f; echo \"@@C \$c\"; kill -0 $RP 2>/dev/null && echo '@@VIU 1' || echo '@@VIU 0'" 2>/dev/null) || { fail=$((fail+1)); [ $fail -ge 6 ] && echo "[$(date +%T)] ATENȚIE: SSH nu răspunde de $((fail*10)) s"; continue; }
  fail=0
  c=$(printf '%s\n' "$chunk" | sed -n 's/^@@C \([0-9][0-9]*\)$/\1/p' | tail -1); [ -n "$c" ] || continue
  new=$(printf '%s\n' "$chunk" | grep -v '^@@' | grep -v '^$'); [ -n "$new" ] && { printf '%s\n' "$new"; pas=$(printf '%s\n' "$new" | tail -1 | sed 's/^\[[0-9:]*\] *//' | cut -c1-90); }
  [ "$c" -gt "$n" ] && { n=$c; last=$(date +%s); lp=$last; }
  if [ $asked = 0 ] && printf '%s\n' "$new" | grep -q INTREABA_HARTA; then asked=1
    printf '\n>>> Uită-te ACUM la MacBook, în fereastra Vremea. Miniatura hărții arată: h = hartă, c = cerc gol, x = altceva, Enter = nu se vede (60 s): '
    ans=""; read -t 60 -r ans </dev/tty; echo "[$(date +%T)] răspuns Alex, miniatura hărții: ${ans:-fără răspuns}"; fi
  printf '%s\n' "$chunk" | grep -q GG_VP2_REMOTE_END && { fin=1; break; }
  if printf '%s\n' "$chunk" | grep -q '^@@VIU 0'; then
    sleep 2; rest=$("${SSH[@]}" "sed -n '$((n+1)),\$p' /tmp/gg-vreme-p2.txt" 2>/dev/null); [ -n "$rest" ] && printf '%s\n' "$rest"
    printf '%s\n' "$rest" | grep -q GG_VP2_REMOTE_END && { fin=1; break; }
    echo "[$(date +%T)] STOP: procesul de pe MacBook (pid $RP) nu mai există și n-a ajuns la final"; break
  fi
  now=$(date +%s)
  if [ $((now-last)) -ge 30 ] && [ $((now-lp)) -ge 30 ]; then lp=$now
    pl=$("${SSH[@]}" "$PULS" 2>/dev/null); act=$(printf '%s\n' "$pl" | sed -n 1p); ld=$(printf '%s\n' "$pl" | sed -n 2p)
    echo "[$(date +%T)] (puls) $(( (now-last)/60 ))m$(( (now-last)%60 ))s fără linii noi, total $(( (now-t0)/60 )) min | pas: $pas | activ: ${act:-nimic în afară de script} | load: ${ld:-?}"
  fi
done
[ $fin = 1 ] || echo "ATENȚIE: proba n-a terminat normal; ieșirea rămâne pe MacBook în /tmp/gg-vreme-p2.txt"
scp -q -o ControlPath="$CP" "$TARGET:/tmp/gg-vreme-p2-dovezi.tgz" "$EV" 2>/dev/null && echo "[$(date +%T)] dovezi copiate: $EV" || echo "[$(date +%T)] dovezi: nimic de copiat"
[ $fin = 1 ] && "${SSH[@]}" 'rm -f /tmp/gg-vreme-p2.txt /tmp/gg-vreme-p2-dovezi.tgz; ls -d "$HOME/Developer/GG-VREME-P2" /tmp/gg-vreme-p2* 2>/dev/null || echo "curățare MacBook: ZERO LEFTOVERS"' 2>&1
ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1
echo "GG_VREME_P2_END $(date '+%F %T')"
} 2>&1 | tee "$OUT"
echo; echo "Raport: $OUT"; echo "Spune-mi „Gata”."

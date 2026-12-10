#!/bin/bash
# GG-VREME-P9 — Vremea, miniatura hărții: ce descriptor de textură refuză Metal (crash-ul de la 21:44:25). Doar citire + o lansare a Vremii.
# Dovedit din .ips: SIGABRT pe firul overlay_manager_overlay_container; WeatherMaps (x86_64) → -[MTLIGAccelDevice newTextureWithDescriptor:]
#   (Intel HD4000) → -[MTLTextureDescriptorInternal validateWithDevice:] → aserție. Mesajul aserției (ce câmp e invalid) nu e în .ips.
#   pas 0 (≤30 s) verificări · pas 1 (≤120 s) jurnalul unificat în jurul crash-urilor de la 21:43 și 21:44
#   pas 2 (≤2 min, doar dacă pasul 1 n-a găsit mesajul) Vremea fără fundal animat, cu stderr salvat: TU derulezi la miniatura hărții
#   (instrucțiunea apare aici); mesajul aserției se citește din stderr. Vremea pornită de probă se închide la final.
# Afișare: oră pe linii, test de viață 30 s, puls la ~30 s (doar afișează). ZERO LEFTOVERS pe MacBook.
set -u
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
D="$HOME/Desktop/Golden/GG-VREME-R1"; TARGET="${1:-<user>@<lan-ip>}"; mkdir -p "$D"
STAMP=$(date +%Y%m%d-%H%M%S); OUT="$D/Raport-VREME-P9-$STAMP.txt"; EV="$D/Dovezi-VREME-P9-$STAMP.tgz"
CP="/tmp/gg-vp9-%C"
SSH=(ssh -o ConnectTimeout=30 -o ServerAliveInterval=30 -o ServerAliveCountMax=40 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=30m "$TARGET")
read -r -d '' REMOTE <<'EOF'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
W="$HOME/Developer/GG-VREME-P9"
echo "VIATA_VP9 $(date '+%F %T') pid $$"
cd "$W" || { echo "STOP: nu pot intra în $W"; echo GG_VP9_REMOTE_END; exit 1; }
exec > >(while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done) 2>&1
t(){ perl -e 'my $s=shift; my $p=fork; if(!$p){setpgrp(0,0); exec @ARGV or exit 127} $SIG{ALRM}=sub{kill "KILL",-$p; exit 124}; alarm $s; waitpid $p,0; my $r=$?; exit(($r & 127) ? 128+($r & 127) : $r>>8)' "$@"; }
sig(){ case $1 in 124) echo "TIMEOUT";; 13[0-9]|14[0-9]) echo "semnal $(( $1-128 ))";; *) echo "rc=$1";; esac; }
fin(){ mkdir -p dovezi; cp -f jurnal.txt weather.err weather.out dovezi/ 2>/dev/null; t 60 tar czf /tmp/gg-vreme-p9-dovezi.tgz -C "$W" dovezi 2>/dev/null && echo "dovezi: $(du -k /tmp/gg-vreme-p9-dovezi.tgz | cut -f1) KB"
  cd "$HOME"; rm -rf "$W"; echo GG_VP9_REMOTE_END; exit 0; }
echo "=== pas 1: jurnalul unificat în jurul crash-urilor (≤120 s)"
P='process == "Weather" AND (eventMessage CONTAINS[c] "assert" OR eventMessage CONTAINS[c] "Validation" OR eventMessage CONTAINS[c] "Descriptor" OR eventMessage CONTAINS[c] "ASTC" OR eventMessage CONTAINS[c] "pixelFormat" OR eventMessage CONTAINS[c] "texture")'
t 120 log show --style compact --start "2026-12-06 21:42:40" --end "2026-12-06 21:44:30" --predicate "$P" > jurnal.txt 2>&1; echo "log show: $(sig $?), $(wc -l < jurnal.txt | tr -d ' ') linii"
grep -a -i -E 'assert|Validation|MTLTextureDescriptor|ASTC|pixelFormat' jurnal.txt | cut -c1-300 | head -20 | sed 's/^/  /'
if grep -a -q -i -E 'failed assertion|Descriptor Validation' jurnal.txt; then echo "GĂSIT în jurnal: pasul 2 nu mai e necesar"; fin; fi
echo "=== pas 2: Vremea fără fundal animat, cu stderr salvat (≤2 min)"
pgrep -x Weather >/dev/null && echo "  Vremea e deschisă deja; pornesc o instanță separată (-n)"
before=$(pgrep -x Weather | tr '\n' ' ')
open -n --stderr "$W/weather.err" --stdout "$W/weather.out" -a Weather --args -weather_vfx_animatedBackgrounds_enabled NO
sleep 6; wp=""; for p in $(pgrep -x Weather); do case " $before " in *" $p "*) ;; *) wp=$p;; esac; done
[ -n "$wp" ] || wp=$(lsof -t "$W/weather.err" 2>/dev/null | head -1)
[ -n "$wp" ] || { echo "  STOP: nu găsesc Vremea pornită de probă"; fin; }
echo "  Vremea de probă: pid $wp"
echo ">>> ACUM, pe MacBook: în fereastra Vremii derulează până la miniatura hărții (ai 90 s). Nu e nevoie să scrii nimic aici."
i=0; while [ $i -lt 90 ] && kill -0 "$wp" 2>/dev/null; do sleep 3; i=$((i+3)); done
kill -0 "$wp" 2>/dev/null && { echo "  Vremea n-a căzut în 90 s; o închid"; kill "$wp" 2>/dev/null; sleep 2; kill -9 "$wp" 2>/dev/null; } || echo "  Vremea de probă s-a închis după ~$i s"
echo "--- stderr al Vremii (aserția Metal):"
grep -a -i -E -A6 'failed assertion|Validation' weather.err | cut -c1-300 | head -30 | sed 's/^/  /'
grep -a -q -i -E 'failed assertion|Validation' weather.err || { echo "  (niciun mesaj de aserție; ultimele linii:)"; tail -8 weather.err | cut -c1-240 | sed 's/^/  /'; }
fin
EOF
{
echo "GG_VREME_P9 start $(date '+%F %T')"
echo "=== pas 0: verificări (≤30 s)"
echo "[$(date +%T)] verific MacBook-ul prin SSH"
busy=$("${SSH[@]}" 'pgrep -f "Developer/GG-(R3[0-9]b?|R4[0-9]b?|VREME-P[0-9])/" | tr "\n" " "' 2>/dev/null) || { echo "STOP: MacBook-ul nu răspunde prin SSH"; exit 1; }
[ -z "${busy// /}" ] || { echo "STOP: pe MacBook rulează deja o probă (pid $busy); las-o să termine"; exit 1; }
"${SSH[@]}" 'rm -rf "$HOME/Developer/GG-VREME-P9" /tmp/gg-vreme-p9.txt /tmp/gg-vreme-p9-dovezi.tgz; mkdir -p "$HOME/Developer/GG-VREME-P9"' 2>&1
st=$(printf '%s' "$REMOTE" | "${SSH[@]}" 'cat > "$HOME/Developer/GG-VREME-P9/p9.sh"; nohup bash "$HOME/Developer/GG-VREME-P9/p9.sh" > /tmp/gg-vreme-p9.txt 2>&1 & echo "@@PID $!"' 2>&1)
RP=$(printf '%s\n' "$st" | sed -n 's/^@@PID \([0-9][0-9]*\)$/\1/p' | tail -1)
[ -n "$RP" ] || { echo "STOP: pornirea pe MacBook a eșuat: $st"; exit 1; }
echo "[$(date +%T)] pornit pe MacBook (pid $RP); aștept prima linie (maximum 30 s)"
ok=0; for i in 1 2 3 4 5 6; do sleep 5; "${SSH[@]}" 'grep -q "^VIATA_VP9" /tmp/gg-vreme-p9.txt 2>/dev/null' && { ok=1; break; }; done
if [ $ok = 0 ]; then
  echo "STOP: testul de viață a eșuat (fără prima linie în 30 s). Stare:"
  "${SSH[@]}" "ps -o pid,etime,stat,command -p $RP 2>&1 | cut -c1-200; head -c 600 /tmp/gg-vreme-p9.txt; kill -9 $RP 2>/dev/null; rm -rf \$HOME/Developer/GG-VREME-P9 /tmp/gg-vreme-p9.txt" 2>&1 | sed 's/^/    /'
  ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1; echo "GG_VREME_P9_END (eșuat la testul de viață)"; exit 1
fi
echo "[$(date +%T)] test de viață trecut"
n=0; fin=0; t0=$(date +%s); last=$t0; lp=$t0; fail=0; pas="(început)"
PULS='ps -axo pid=,ppid=,etime=,pcpu=,comm= | awk -v r='"$RP"' '"'"'{pp[$1]=$2; l[$1]=$0} END{for(p in pp){q=p; n=0; while(q!="" && q!=r && n<50){q=pp[q]; n++} if(q==r && p!=r) print l[p]}}'"'"' | awk '"'"'$5 !~ /(bash|sh|sleep|perl|ps|awk|date|sed|grep|tr|cut|wc|cat|tee)$/ {c=$5; sub(/.*\//,"",c); printf "%s %s %s%%; ", c, $3, $4}'"'"'; echo; uptime | sed "s/.*load averages*: *//"'
for i in $(seq 1 90); do
  sleep 5
  chunk=$("${SSH[@]}" "f=/tmp/gg-vreme-p9.txt; c=\$(wc -l < \$f 2>/dev/null | tr -d ' '); c=\${c:-0}; [ \$c -gt $n ] && sed -n \"$((n+1)),\${c}p\" \$f; echo \"@@C \$c\"; kill -0 $RP 2>/dev/null && echo '@@VIU 1' || echo '@@VIU 0'" 2>/dev/null) || { fail=$((fail+1)); [ $fail -ge 6 ] && echo "[$(date +%T)] ATENȚIE: SSH nu răspunde de $((fail*5)) s"; continue; }
  fail=0
  c=$(printf '%s\n' "$chunk" | sed -n 's/^@@C \([0-9][0-9]*\)$/\1/p' | tail -1); [ -n "$c" ] || continue
  new=$(printf '%s\n' "$chunk" | grep -v '^@@' | grep -v '^$'); [ -n "$new" ] && { printf '%s\n' "$new"; pas=$(printf '%s\n' "$new" | tail -1 | sed 's/^\[[0-9:]*\] *//' | cut -c1-90); }
  [ "$c" -gt "$n" ] && { n=$c; last=$(date +%s); lp=$last; }
  printf '%s\n' "$chunk" | grep -q GG_VP9_REMOTE_END && { fin=1; break; }
  if printf '%s\n' "$chunk" | grep -q '^@@VIU 0'; then
    sleep 2; rest=$("${SSH[@]}" "sed -n '$((n+1)),\$p' /tmp/gg-vreme-p9.txt" 2>/dev/null); [ -n "$rest" ] && printf '%s\n' "$rest"
    printf '%s\n' "$rest" | grep -q GG_VP9_REMOTE_END && { fin=1; break; }
    echo "[$(date +%T)] STOP: procesul de pe MacBook (pid $RP) nu mai există și n-a ajuns la final"; break
  fi
  now=$(date +%s)
  if [ $((now-last)) -ge 30 ] && [ $((now-lp)) -ge 30 ]; then lp=$now
    pl=$("${SSH[@]}" "$PULS" 2>/dev/null); act=$(printf '%s\n' "$pl" | sed -n 1p); ld=$(printf '%s\n' "$pl" | sed -n 2p)
    echo "[$(date +%T)] (puls) $(( (now-last)/60 ))m$(( (now-last)%60 ))s fără linii noi, total $(( (now-t0)/60 )) min | pas: $pas | activ: ${act:-nimic în afară de script} | load: ${ld:-?}"
  fi
done
[ $fin = 1 ] || echo "ATENȚIE: proba n-a terminat normal; ieșirea rămâne pe MacBook în /tmp/gg-vreme-p9.txt"
scp -q -o ControlPath="$CP" "$TARGET:/tmp/gg-vreme-p9-dovezi.tgz" "$EV" 2>/dev/null && echo "[$(date +%T)] dovezi copiate: $EV" || echo "[$(date +%T)] dovezi: nimic de copiat"
[ $fin = 1 ] && "${SSH[@]}" 'rm -f /tmp/gg-vreme-p9.txt /tmp/gg-vreme-p9-dovezi.tgz; ls -d "$HOME/Developer/GG-VREME-P9" /tmp/gg-vreme-p9.txt /tmp/gg-vreme-p9-dovezi.tgz 2>/dev/null || echo "curățare MacBook: ZERO LEFTOVERS"' 2>&1
ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1
echo "GG_VREME_P9_END $(date '+%F %T')"
} 2>&1 | tee "$OUT"
echo; echo "Raport: $OUT"; echo "Spune-mi „Gata”."

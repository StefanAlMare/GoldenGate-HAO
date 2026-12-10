#!/bin/bash
# GG-VREME-P1 — Vremea, probă PRIVATĂ pe MacBook, nimic instalat, nimic modificat.
# Pornește O instanță separată de WeatherMenu cu diagnoza HAO permisă proceselor protejate
# (HAO_VERBOSE, HAO_CRASH_TRACE; HAO_IF_DIR e ignorat de HAO pentru ele) și află ce funcție
# nativă WeatherKit cheamă codul ARM când cade în __swift_memcpy16_8 (WeatherKit+0x14049b).
# Scrie doar în ~/Developer/GG-VREME-P1 și /tmp/gg-vreme-p1*, șterse la final. Durată: ~4 min.
set -u
D="$HOME/Desktop/Golden/GG-VREME-R1"; TARGET="${1:-<user>@<lan-ip>}"; mkdir -p "$D"
STAMP=$(date +%Y%m%d-%H%M%S); OUT="$D/Raport-VREME-P1-$STAMP.txt"; EV="$D/Dovezi-VREME-P1-$STAMP.tgz"
CP="/tmp/gg-vreme-p1-%C"
SSH=(ssh -o ConnectTimeout=60 -o ServerAliveInterval=30 -o ServerAliveCountMax=40 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=30m "$TARGET")
read -r -d '' REMOTE <<'EOF'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
W="$HOME/Developer/GG-VREME-P1"; cd "$W" || exit 1
APP=/System/Applications/Weather.app/Contents/Library/LoginItems/WeatherMenu.app
DR="$HOME/Library/Logs/DiagnosticReports"; P=""
fin(){ [ -n "$P" ] && kill -9 "$P" 2>/dev/null; echo "GG_VREME_P1_REMOTE_END"; exit 0; }
open --help 2>&1 | grep -q -- '--env' || { echo "STOP: open nu are --env pe acest macOS"; fin; }
[ -d "$APP" ] || { echo "STOP: lipsește $APP"; fin; }
echo "start $(date +%T); libhao $(shasum -a 256 /usr/lib/hao/libhao.dylib | cut -c1-8); unități /usr/lib/hao/if: $(ls /usr/lib/hao/if 2>/dev/null | wc -l | tr -d ' ')"
B=" $(pgrep -x WeatherMenu | tr '\n' ' ')"; echo "WeatherMenu deja pornite (login item):$B"
touch t0
open -n -g -j --env HAO_VERBOSE=1 --env HAO_CRASH_TRACE=1 --stdout "$W/out" --stderr "$W/err" "$APP" || { echo "STOP: open a eșuat"; fin; }
for i in $(seq 1 40); do
  for p in $(lsof -t "$W/err" 2>/dev/null); do [ "$(ps -o comm= -p $p 2>/dev/null | sed 's#.*/##')" = WeatherMenu ] && P=$p; done
  [ -n "$P" ] && break; sleep 0.5
done
if [ -z "$P" ]; then for p in $(pgrep -x WeatherMenu); do case "$B " in *" $p "*) ;; *) ps eww -p $p 2>/dev/null | grep -q HAO_CRASH_TRACE && P=$p;; esac; done; fi
[ -n "$P" ] || { echo "STOP: instanța pornită de probă nu a fost găsită (stderr: $(wc -l < err 2>/dev/null) linii)"; fin; }
echo "instanța probei: pid $P (pornită $(date +%T))"
s=$(date +%s); alive=1
while [ $(( $(date +%s)-s )) -lt 180 ]; do kill -0 "$P" 2>/dev/null || { alive=0; break; }; sleep 2; done
dur=$(( $(date +%s)-s ))
if [ $alive = 1 ]; then echo "REZULTAT: pid $P trăiește după $dur s (fără crash în fereastră); îl opresc"; kill -9 "$P"; else echo "REZULTAT: pid $P s-a oprit după $dur s"; fi
sleep 12
IPS=$(grep -l "\"pid\" : $P," $(find "$DR" -name 'WeatherMenu-*.ips' -newer t0 2>/dev/null) /dev/null 2>/dev/null | head -1)
echo "raport crash al probei: ${IPS:-niciunul}"
echo "stderr HAO: $(wc -l < err | tr -d ' ') linii; unități încărcate: $(grep -c 'interface unit ' err)"
echo "--- linii cheie (fault / refuz / valori Swift / async):"
grep -a -E 'hao: fault|hao-refusal|REFUSED|refus|Swift value|uncertified|known-wrong|async|task_create|callee|WeatherKit' err | grep -v 'function-pointer slots' | tail -40 | cut -c1-300
echo "--- ultimele 40 de linii stderr:"; tail -40 err | cut -c1-300
[ -n "$IPS" ] && cp "$IPS" "$W/" ; P=""
head -c 60000000 err > err.cap; rm -f err; mv err.cap err
tar czf /tmp/gg-vreme-p1-dovezi.tgz -C "$W" . 2>/dev/null && echo "dovezi: /tmp/gg-vreme-p1-dovezi.tgz ($(du -k /tmp/gg-vreme-p1-dovezi.tgz | cut -f1) KB)"
cd "$HOME"; rm -rf "$W"
echo "GG_VREME_P1_REMOTE_END"
EOF
{
echo "GG_VREME_P1 start $(date '+%F %T')"
"${SSH[@]}" 'rm -rf "$HOME/Developer/GG-VREME-P1" /tmp/gg-vreme-p1.txt /tmp/gg-vreme-p1-dovezi.tgz; mkdir -p "$HOME/Developer/GG-VREME-P1"' 2>&1 || { echo "STOP: MacBook inaccesibil"; exit 1; }
printf '%s' "$REMOTE" | "${SSH[@]}" 'cat > "$HOME/Developer/GG-VREME-P1/p1.sh"; nohup bash "$HOME/Developer/GG-VREME-P1/p1.sh" > /tmp/gg-vreme-p1.txt 2>&1 & echo "pornit pe MacBook (pid $!); progresul apare mai jos"' 2>&1
n=0; fin=0
for i in $(seq 1 40); do
  sleep 10
  chunk=$("${SSH[@]}" "f=/tmp/gg-vreme-p1.txt; c=\$(wc -l < \$f 2>/dev/null | tr -d ' '); c=\${c:-0}; [ \$c -gt $n ] && sed -n \"$((n+1)),\${c}p\" \$f; echo \"@@C \$c\"" 2>/dev/null) || continue
  c=$(printf '%s\n' "$chunk" | sed -n 's/^@@C \([0-9][0-9]*\)$/\1/p' | tail -1); [ -n "$c" ] || continue
  printf '%s\n' "$chunk" | grep -v '^@@C ' | grep -v '^$'; [ "$c" -gt "$n" ] && n=$c
  printf '%s\n' "$chunk" | grep -q GG_VREME_P1_REMOTE_END && { fin=1; break; }
done
if [ $fin = 1 ]; then
  scp -q -o ControlPath="$CP" "$TARGET:/tmp/gg-vreme-p1-dovezi.tgz" "$EV" 2>/dev/null && echo "dovezi copiate: $EV" || echo "dovezi: nimic de copiat"
  "${SSH[@]}" 'rm -f /tmp/gg-vreme-p1.txt /tmp/gg-vreme-p1-dovezi.tgz; rm -rf "$HOME/Developer/GG-VREME-P1"; ls -d "$HOME/Developer/GG-VREME-P1" /tmp/gg-vreme-p1* 2>/dev/null || echo "curățare: ZERO LEFTOVERS"' 2>&1
else
  echo "ATENȚIE: P1 n-a terminat în ~7 minute; rulează încă pe MacBook (/tmp/gg-vreme-p1.txt)"
fi
ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1
echo "GG_VREME_P1_END"
} 2>&1 | tee "$OUT"
echo; echo "Raport: $OUT"; echo "Spune-mi „Gata”."

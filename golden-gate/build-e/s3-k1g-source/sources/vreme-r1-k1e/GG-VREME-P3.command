#!/bin/bash
# GG-VREME-P3 — Vremea, test PRIVAT al reparației Swift (nimic instalat, nimic modificat în sistem).
# P2 a dovedit: WeatherMenu cade în CurrentWeather.init (WeatherKit+0x140140; HAO: „not packed: word copy”, 21 sloturi, unul de 1 octet),
#   Weather cade în fetchWeather cu 12 interogări (WeatherKit+0xa4552, 22 sloturi). Ambele = argumente ARM64 împachetate pe stivă,
#   citite de HAO ca sloturi de 8 octeți. Reparația = unitatea de interfață WeatherKit e87ba82e (rânduri stackpack).
# Testul: aceeași unitate, două variante (D 2.800 B, folosită pe D; publică 25.026 B, lythka 497f126), încărcate de libhao 680bbd02
#   într-un program ARM WeatherKit propriu (wk-arm din R37b) prin stub privat + HAO_IF_DIR privat:
#   pas 0 (≤30 s) verificări · pas 1 (≤120 s) încorporare privată · pas 2 (≤90 s/caz) fără unitate / D / publică
#   PASS = unitatea e acceptată, înregistrările ei se leagă la adresele din WeatherKit-ul de pe E, programul iese la fel ca fără ea.
#   Crash-urile WeatherMenu/Weather nu se pot testa privat (HAO ignoră HAO_IF_DIR la procesele Apple): acelea se verifică în snapshot.
# Afișare: oră pe linii, test de viață 30 s, puls la ~30 s (doar afișează). ZERO LEFTOVERS pe MacBook.
set -u
D="$HOME/Desktop/Golden/GG-VREME-R1"; TARGET="${1:-<user>@<lan-ip>}"; mkdir -p "$D"; rm -f "$D/.t-vp3.py"
STAMP=$(date +%Y%m%d-%H%M%S); OUT="$D/Raport-VREME-P3-$STAMP.txt"; EV="$D/Dovezi-VREME-P3-$STAMP.tgz"
CP="/tmp/gg-vp3-%C"
SSH=(ssh -o ConnectTimeout=30 -o ServerAliveInterval=30 -o ServerAliveCountMax=40 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=30m "$TARGET")
WKARM="$HOME/Desktop/Golden/GG-SWIFT-CC-R5/GG-R37/wk-arm"; UPUB="$HOME/Desktop/Golden/Istoric-C-D/e87ba82e89d6375fa93b64bde904a68d"; DPY="$HOME/Downloads/GoldenGate-D-WeatherKit.py"
UD=$(mktemp /tmp/gg-vp3-ud.XXXXXX); trap 'rm -f "$UD"' EXIT
read -r -d '' REMOTE <<'EOF'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
W="$HOME/Developer/GG-VREME-P3"
echo "VIATA_VP3 $(date '+%F %T') pid $$"
cd "$W" || { echo "STOP: nu pot intra în $W"; echo GG_VP3_REMOTE_END; exit 1; }
exec > >(while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done) 2>&1
t(){ perl -e 'my $s=shift; my $p=fork; if(!$p){setpgrp(0,0); exec @ARGV or exit 127} $SIG{ALRM}=sub{kill "KILL",-$p; exit 124}; alarm $s; waitpid $p,0; my $r=$?; exit(($r & 127) ? 128+($r & 127) : $r>>8)' "$@"; }
sig(){ case $1 in 124) echo "TIMEOUT";; 13[0-9]|14[0-9]) echo "semnal $(( $1-128 ))";; *) echo "rc=$1";; esac; }
fin(){ mkdir -p dovezi; cp -f *.err *.out emb-*.log dovezi/ 2>/dev/null; t 60 tar czf /tmp/gg-vreme-p3-dovezi.tgz -C "$W" dovezi 2>/dev/null && echo "dovezi: $(du -k /tmp/gg-vreme-p3-dovezi.tgz | cut -f1) KB"
  cd "$HOME"; rm -rf "$W"; echo GG_VP3_REMOTE_END; exit 0; }
U=e87ba82e89d6375fa93b64bde904a68d
echo "=== pas 0: verificări (≤30 s)"
R="$HOME/Developer/GG-RECON-R1"; S="$R/source"; P="$R/private"; CACHE=/System/Volumes/Preboot/Cryptexes/OS/System/Library/dyld
PY=""; for p in /opt/local/bin/python3.14 /opt/local/bin/python3; do [ -x "$p" ] && { PY=$p; break; }; done
for f in "$S/tools/hao-embed" "$P/hao-stub" "$P/libhao.dylib" wk-arm.in ud.bin upub.bin; do [ -e "$f" ] || { echo "STOP: lipsește $f"; fin; }; done
[ -n "$PY" ] || { echo "STOP: lipsește python3 MacPorts (pentru hao-embed)"; fin; }
echo "libhao instalat $(shasum -a 256 /usr/lib/hao/libhao.dylib | cut -c1-8), privat $(shasum -a 256 $P/libhao.dylib | cut -c1-8)"
echo "unitatea D: $(wc -c < ud.bin | tr -d ' ') B $(shasum -a 256 ud.bin | cut -c1-8); publică: $(wc -c < upub.bin | tr -d ' ') B $(shasum -a 256 upub.bin | cut -c1-8)"
mkdir -p d-fara d-D d-pub prog; cp ud.bin d-D/$U; cp upub.bin d-pub/$U; cp wk-arm.in wk-arm; chmod +x wk-arm
echo; echo "=== pas 1: încorporare privată a programului WeatherKit (≤120 s)"
( cd "$S" && t 120 $PY tools/hao-embed --stub "$P/hao-stub" --host-test --translate --x86-cache "$CACHE" -o "$W/prog/wk" "$W/wk-arm" ) > emb-wk.log 2>&1
[ -x prog/wk ] && echo "încorporat: prog/wk" || { echo "STOP: hao-embed a eșuat:"; tail -3 emb-wk.log | cut -c1-200; fin; }
echo; echo "=== pas 2: trei rulări (≤90 s fiecare)"
for c in fara D pub; do
  echo "--- rulez: $c"; s=$(date +%s); t 90 env HAO_VERBOSE=1 HAO_IF_DIR=$W/d-$c prog/wk > $c.out 2> $c.err; r=$?
  echo "    $(sig $r) în $(( $(date +%s)-s )) s; ultimul: $(grep '^WK_' $c.out | tail -1 | cut -c1-90)"
  grep -a -i "interface unit .*$U" $c.err | sed 's#.*interface unit [^ ]*#    unitate:#' | head -2 | cut -c1-200
  grep -a -i -E "$U.*(reject|refus|invalid|differs|mismatch|version)|(reject|refus|invalid).*$U" $c.err | head -3 | cut -c1-200 | sed 's/^/    RESPINS: /'
  echo "    linii stackpack/packed: $(grep -a -c -E 'stackpack|packed' $c.err)"
done
echo; echo "REZULTAT P3: compară liniile „unitate:” (înregistrări / la adresele lor) pentru D și publică"
fin
EOF
{
echo "GG_VREME_P3 start $(date '+%F %T')"
echo "[$(date +%T)] verific MacBook-ul prin SSH"
busy=$("${SSH[@]}" 'pgrep -f "Developer/GG-(R3[0-9]b?|R4[0-9]b?|VREME-P[0-9])/" | tr "\n" " "' 2>/dev/null) || { echo "STOP: MacBook-ul nu răspunde prin SSH"; exit 1; }
[ -z "${busy// /}" ] || { echo "STOP: pe MacBook rulează deja o probă (pid $busy); las-o să termine"; exit 1; }
"${SSH[@]}" 'rm -rf "$HOME/Developer/GG-VREME-P3" /tmp/gg-vreme-p3.txt /tmp/gg-vreme-p3-dovezi.tgz; mkdir -p "$HOME/Developer/GG-VREME-P3"' 2>&1
[ -x "$WKARM" ] && [ -f "$UPUB" ] && [ -f "$DPY" ] || { echo "STOP: lipsește wk-arm, unitatea publică sau GoldenGate-D-WeatherKit.py pe iMac"; rm -f "$UD"; exit 1; }
/usr/bin/python3 -I - "$DPY" "$UD" <<'PY' || { echo "STOP: nu pot extrage unitatea D (2.800 B)"; rm -f "$UD"; exit 1; }
import re,sys,base64,hashlib
s=open(sys.argv[1]).read()
m=re.search(r"PACKED\s*=\s*\(?\s*((?:'[^']*'\s*)+)",s,re.S)
b=base64.b64decode(''.join(re.findall(r"'([^']*)'",m.group(1))))
assert len(b)==2800 and hashlib.sha256(b).hexdigest().startswith('c1d7ccf9')
open(sys.argv[2],'wb').write(b)
PY
[ "$(shasum -a 256 "$UPUB" | cut -c1-8)" = fb1b37b5 ] || { echo "STOP: unitatea publică nu are hash-ul așteptat"; rm -f "$UD"; exit 1; }
echo "[$(date +%T)] copiez pe MacBook: wk-arm, unitatea D, unitatea publică"
scp -q -o ControlPath="$CP" "$WKARM" "$TARGET:Developer/GG-VREME-P3/wk-arm.in" && scp -q -o ControlPath="$CP" "$UD" "$TARGET:Developer/GG-VREME-P3/ud.bin" && scp -q -o ControlPath="$CP" "$UPUB" "$TARGET:Developer/GG-VREME-P3/upub.bin" || { echo "STOP: copierea a eșuat"; rm -f "$UD"; exit 1; }
rm -f "$UD"
st=$(printf '%s' "$REMOTE" | "${SSH[@]}" 'cat > "$HOME/Developer/GG-VREME-P3/p3.sh"; nohup bash "$HOME/Developer/GG-VREME-P3/p3.sh" > /tmp/gg-vreme-p3.txt 2>&1 & echo "@@PID $!"' 2>&1)
RP=$(printf '%s\n' "$st" | sed -n 's/^@@PID \([0-9][0-9]*\)$/\1/p' | tail -1)
[ -n "$RP" ] || { echo "STOP: pornirea pe MacBook a eșuat: $st"; exit 1; }
echo "[$(date +%T)] pornit pe MacBook (pid $RP); aștept prima linie (maximum 30 s)"
ok=0; for i in 1 2 3 4 5 6; do sleep 5; "${SSH[@]}" 'grep -q "^VIATA_VP3" /tmp/gg-vreme-p3.txt 2>/dev/null' && { ok=1; break; }; done
if [ $ok = 0 ]; then
  echo "STOP: testul de viață a eșuat (fără prima linie în 30 s). Stare:"
  "${SSH[@]}" "ps -o pid,etime,stat,command -p $RP 2>&1 | cut -c1-200; head -c 600 /tmp/gg-vreme-p3.txt; kill -9 $RP 2>/dev/null; rm -rf \$HOME/Developer/GG-VREME-P3 /tmp/gg-vreme-p3.txt" 2>&1 | sed 's/^/    /'
  ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1; echo "GG_VREME_P3_END (eșuat la testul de viață)"; exit 1
fi
echo "[$(date +%T)] test de viață trecut"
n=0; fin=0; t0=$(date +%s); last=$t0; lp=$t0; fail=0; pas="(început)"; asked=0
PULS='ps -axo pid=,ppid=,etime=,pcpu=,comm= | awk -v r='"$RP"' '"'"'{pp[$1]=$2; l[$1]=$0} END{for(p in pp){q=p; n=0; while(q!="" && q!=r && n<50){q=pp[q]; n++} if(q==r && p!=r) print l[p]}}'"'"' | awk '"'"'$5 !~ /(bash|sh|sleep|perl|ps|awk|date|sed|grep|tr|cut|wc|cat|tee)$/ {c=$5; sub(/.*\//,"",c); printf "%s %s %s%%; ", c, $3, $4}'"'"'; echo; uptime | sed "s/.*load averages*: *//"'
for i in $(seq 1 90); do
  sleep 10
  chunk=$("${SSH[@]}" "f=/tmp/gg-vreme-p3.txt; c=\$(wc -l < \$f 2>/dev/null | tr -d ' '); c=\${c:-0}; [ \$c -gt $n ] && sed -n \"$((n+1)),\${c}p\" \$f; echo \"@@C \$c\"; kill -0 $RP 2>/dev/null && echo '@@VIU 1' || echo '@@VIU 0'" 2>/dev/null) || { fail=$((fail+1)); [ $fail -ge 6 ] && echo "[$(date +%T)] ATENȚIE: SSH nu răspunde de $((fail*10)) s"; continue; }
  fail=0
  c=$(printf '%s\n' "$chunk" | sed -n 's/^@@C \([0-9][0-9]*\)$/\1/p' | tail -1); [ -n "$c" ] || continue
  new=$(printf '%s\n' "$chunk" | grep -v '^@@' | grep -v '^$'); [ -n "$new" ] && { printf '%s\n' "$new"; pas=$(printf '%s\n' "$new" | tail -1 | sed 's/^\[[0-9:]*\] *//' | cut -c1-90); }
  [ "$c" -gt "$n" ] && { n=$c; last=$(date +%s); lp=$last; }
  printf '%s\n' "$chunk" | grep -q GG_VP3_REMOTE_END && { fin=1; break; }
  if printf '%s\n' "$chunk" | grep -q '^@@VIU 0'; then
    sleep 2; rest=$("${SSH[@]}" "sed -n '$((n+1)),\$p' /tmp/gg-vreme-p3.txt" 2>/dev/null); [ -n "$rest" ] && printf '%s\n' "$rest"
    printf '%s\n' "$rest" | grep -q GG_VP3_REMOTE_END && { fin=1; break; }
    echo "[$(date +%T)] STOP: procesul de pe MacBook (pid $RP) nu mai există și n-a ajuns la final"; break
  fi
  now=$(date +%s)
  if [ $((now-last)) -ge 30 ] && [ $((now-lp)) -ge 30 ]; then lp=$now
    pl=$("${SSH[@]}" "$PULS" 2>/dev/null); act=$(printf '%s\n' "$pl" | sed -n 1p); ld=$(printf '%s\n' "$pl" | sed -n 2p)
    echo "[$(date +%T)] (puls) $(( (now-last)/60 ))m$(( (now-last)%60 ))s fără linii noi, total $(( (now-t0)/60 )) min | pas: $pas | activ: ${act:-nimic în afară de script} | load: ${ld:-?}"
  fi
done
[ $fin = 1 ] || echo "ATENȚIE: proba n-a terminat normal; ieșirea rămâne pe MacBook în /tmp/gg-vreme-p3.txt"
scp -q -o ControlPath="$CP" "$TARGET:/tmp/gg-vreme-p3-dovezi.tgz" "$EV" 2>/dev/null && echo "[$(date +%T)] dovezi copiate: $EV" || echo "[$(date +%T)] dovezi: nimic de copiat"
[ $fin = 1 ] && "${SSH[@]}" 'rm -f /tmp/gg-vreme-p3.txt /tmp/gg-vreme-p3-dovezi.tgz; ls -d "$HOME/Developer/GG-VREME-P3" /tmp/gg-vreme-p3* 2>/dev/null || echo "curățare MacBook: ZERO LEFTOVERS"' 2>&1
ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1
echo "GG_VREME_P3_END $(date '+%F %T')"
} 2>&1 | tee "$OUT"
echo; echo "Raport: $OUT"; echo "Spune-mi „Gata”."

#!/bin/bash
# GG-R36 — test PRIVAT pe MacBook, nimic instalat: cele 7 unități găsite în R35 au nevoie de bibliotecile .thunks din același director?
# (R35: 7 unități singure -> semnal 6; setul complet -> 37/37.) Încearcă 7 unități fără .thunks (cu motivul opririi), cu toate 3 .thunks și cu fiecare .thunks separat.
# Folosește body-arm din R34 și stub-ul privat din R30. Scrie doar în ~/Developer/GG-R36 (șters la final).
set -u
D="$HOME/Desktop/Golden/GG-SWIFT-CC-R5"; TARGET="${1:-gg-user@192.0.2.10}"
OUT="$D/Raport-R36-$(date +%Y%m%d-%H%M%S).txt"
IFT="$D/GG-R32/hao-if-497f126.tar.gz"; IFT_SHA=756160d6b10155d1621ce385b17f64137fed11e5bee9b6484384abff8df61fe0
ABI="$HOME/Desktop/Golden/GoldenGate-Swift-ABI-R4-20261201-183737-9823.tar.gz"
CP="/tmp/gg-r36-%C"
SSH=(ssh -o ConnectTimeout=60 -o ServerAliveInterval=30 -o ServerAliveCountMax=40 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=60m "$TARGET")
read -r -d '' REMOTE <<'EOF'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
W="$HOME/Developer/GG-R36"; cd "$W" || exit 1
stop(){ echo "STOP: $1"; cd "$HOME"; rm -rf "$W"; echo GG_R36_REMOTE_END; exit 0; }
o=$(lsof -a -u "$(id -un)" -d cwd -Fpn 2>/dev/null | awk '/^p/{p=substr($0,2)} /^n/ && (index($0,"/Developer/GG-Build-Regresie") || index($0,"/Developer/GG-R32") || index($0,"/Developer/GG-R33") || index($0,"/Developer/GG-R34") || index($0,"/Developer/GG-R35")){print p}' | sort -u | tr '\n' ' ')
[ -n "$o" ] && kill -9 $o 2>/dev/null; echo "curățare la start: procese rămase oprite: ${o:-niciunul}"
t(){ perl -e 'my $s=shift; my $p=fork; if(!$p){setpgrp(0,0); exec @ARGV or exit 127} $SIG{ALRM}=sub{kill "KILL",-$p; exit 124}; alarm $s; waitpid $p,0; my $r=$?; exit(($r & 127) ? 128+($r & 127) : $r>>8)' "$@"; }
R="$HOME/Developer/GG-RECON-R1"; S="$R/source"; P="$R/private"
SDK=$(ls -d /Library/Developer/CommandLineTools/SDKs/MacOSX27*.sdk 2>/dev/null | tail -1)
PY=""; for p in /opt/local/bin/python3.14 /opt/local/bin/python3; do [ -x "$p" ] && { PY=$p; break; }; done
CACHE=/System/Volumes/Preboot/Cryptexes/OS/System/Library/dyld
for f in "$S/tools/hao-embed" "$P/hao-stub" "$P/libhao.dylib" "$P/libhao_identity.dylib" "$P/front/stub.o" "$SDK"; do [ -e "$f" ] || stop "lipsește $f"; done
[ -n "$PY" ] || stop "lipsește python3 MacPorts (necesar pentru hao-embed)"
echo "start $(date +%T); libhao instalat $(shasum -a 256 /usr/lib/hao/libhao.dylib | cut -c1-8), privat $(shasum -a 256 $P/libhao.dylib | cut -c1-8); load: $(uptime | sed 's/.*load/load/')"
mkdir -p if-full if-async prog && tar xzf hao-if.tar.gz -C if-full && mv if-full/async-contract.json if-full/libhao_async_contract.dylib if-async/ && mv if-full/if if-units && rmdir if-full
echo "unități: $(ls if-units | wc -l | tr -d ' ')"
emb(){ ( cd "$S" && $PY tools/hao-embed --stub "$P/hao-stub" --host-test --translate --x86-cache "$CACHE" -o "$W/prog/$1" "$2" ) > "$W/emb-$1.log" 2>&1; [ -x "$W/prog/$1" ] && echo "  încorporat privat: $1" || { echo "  hao-embed $1 a eșuat:"; tail -4 "$W/emb-$1.log" | cut -c1-200 | sed 's/^/    /'; false; }; }
sig(){ case $1 in 124) echo "TIMEOUT";; 13[0-9]|14[0-9]) echo "semnal $(( $1-128 ))";; *) echo "rc=$1";; esac; }

echo; echo "=== 1. cele 7 unități, cu și fără .thunks"
cp body-arm.in body-arm && chmod +x body-arm && emb body "$W/body-arm" || stop "body-arm nu s-a putut încorpora"
U7="0ce597f8a4db3f90a7248147a168bd48 3825ddec72013b968fe9ab77c58742cf 49108603ba403392aba48e7815296603 54f671eeb22d3f02930c2cc027116e14 710e7a8a45ae3a1ead5fbaac223c3dee a56d71461c963bb99fe47fa8b6a66c69 e6ffda98360b399e801cfb42cba208d6"
echo ".thunks în setul complet: $(ls if-units | grep '\.thunks$' | tr '\n' ' ')"
mk(){ d=$1; shift; mkdir -p $d; for u in $U7; do cp if-units/$u $d/ || stop "lipsește unitatea $u"; done; for x in "$@"; do cp "if-units/$x" $d/ || stop "lipsește $x"; done; }
run(){ n=$1; shift; s=$(date +%s); t 120 env "$@" > $n.out 2> $n.err; r=$?
  echo "--- $n: $(sig $r) în $(( $(date +%s)-s )) s; pași $(grep -c GG_BODY_STEP $n.out)/37; complet: $(grep -c GG_BODY_COMPLETE $n.out); unități: $(grep -c -i 'interface unit ' $n.err); thunks: $(grep -c -i 'thunk' $n.err)"
  [ $r = 0 ] || grep -h -i -E 'abort|fatal|refus|missing|thunk|not found|host fault|cannot' $n.err | grep -v 'function-pointer slots' | tail -4 | cut -c1-230 | sed 's/^/    /'; }
mk d7;               run 7-fara-thunks      HAO_VERBOSE=1 HAO_IF_DIR=$W/d7 prog/body
mk d7t optional-data-nil.thunks swift.thunks thunks.thunks; run 7-cu-toate-thunks HAO_VERBOSE=1 HAO_IF_DIR=$W/d7t prog/body
mk d7o optional-data-nil.thunks; run 7-optional-data-nil HAO_VERBOSE=1 HAO_IF_DIR=$W/d7o prog/body
mk d7s swift.thunks;             run 7-swift            HAO_VERBOSE=1 HAO_IF_DIR=$W/d7s prog/body
mk d7k thunks.thunks;            run 7-thunks           HAO_VERBOSE=1 HAO_IF_DIR=$W/d7k prog/body
echo "sha .thunks: $(cd if-units && shasum -a 256 *.thunks | awk '{print substr($1,1,16)" "$2}' | tr '\n' ' ')"

echo; echo "REZULTAT R36 (sfârșit $(date +%T))"
cd "$HOME"; rm -rf "$W"; echo GG_R36_REMOTE_END
EOF
{
echo "GG_R36 start $(date '+%F %T')"
[ "$(shasum -a 256 "$IFT" | cut -c1-64)" = "$IFT_SHA" ] || { echo "STOP: arhiva unităților nu are hash-ul așteptat"; exit 1; }
BA="$D/GG-R34/body-arm"; [ -x "$BA" ] || { echo "STOP: lipsește $BA (din R34)"; exit 1; }
"${SSH[@]}" 'rm -rf "$HOME/Developer/GG-R36" /tmp/gg-r36.txt /tmp/gg-r36-body-arm; mkdir -p "$HOME/Developer/GG-R36"' 2>&1
scp -q -o ControlPath="$CP" "$IFT" "$TARGET:Developer/GG-R36/hao-if.tar.gz" && scp -q -o ControlPath="$CP" "$BA" "$TARGET:Developer/GG-R36/body-arm.in" || { echo "STOP: copierea pe MacBook a eșuat"; exit 1; }
printf '%s' "$REMOTE" | "${SSH[@]}" 'cat > "$HOME/Developer/GG-R36/r36.sh"; nohup bash "$HOME/Developer/GG-R36/r36.sh" > /tmp/gg-r36.txt 2>&1 & echo "pornit pe MacBook (pid $!); progresul apare mai jos"' 2>&1
n=0; fin=0
for i in $(seq 1 90); do
  sleep 10
  chunk=$("${SSH[@]}" "f=/tmp/gg-r36.txt; c=\$(wc -l < \$f 2>/dev/null | tr -d ' '); c=\${c:-0}; [ \$c -gt $n ] && sed -n \"$((n+1)),\${c}p\" \$f; echo \"@@C \$c\"" 2>/dev/null) || continue
  c=$(printf '%s\n' "$chunk" | sed -n 's/^@@C \([0-9][0-9]*\)$/\1/p' | tail -1); [ -n "$c" ] || continue
  printf '%s\n' "$chunk" | grep -v '^@@C ' | grep -v '^$' ; [ "$c" -gt "$n" ] && n=$c
  printf '%s\n' "$chunk" | grep -q GG_R36_REMOTE_END && { fin=1; break; }
done
[ $fin = 1 ] || echo "ATENȚIE: R36 n-a terminat în 15 minute; rulează încă pe MacBook (/tmp/gg-r36.txt)"
true
[ $fin = 1 ] && "${SSH[@]}" 'rm -f /tmp/gg-r36.txt' 2>&1
ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1
echo "GG_R36_END"
} 2>&1 | tee "$OUT"
echo; echo "Raport: $OUT"; echo "Spune-mi „Gata”."

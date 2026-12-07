#!/bin/bash
# GG-R34 — continuarea R33 (părțile 3 și 4; 1 și 2 au trecut în R33). Test PRIVAT pe MacBook, nimic instalat, /usr/lib/hao și /usr/libexec/hao neatinse:
# (1) de ce /usr/libexec/hao e „guarded” (semnătură, flaguri, entitlements, __RESTRICT);
# (2) un program care se re-lansează ca ld (setenv DYLD_LIBRARY_PATH + execv): nativ Intel, prin HAO instalat, prin stub HAO privat;
# (3) proba Control Center (body.swift) prin HAO instalat și prin stub-ul privat din R30: fără unități, cu unitățile Lythka, cu unități + async;
# (4) programul C prin stub privat cu unitățile private.
# Scrie doar în ~/Developer/GG-R34 pe MacBook (șters la final); folosește fără să modifice ~/Developer/GG-RECON-R1 (stub-ul privat din R30).
set -u
D="$HOME/Desktop/Golden/GG-SWIFT-CC-R5"; TARGET="${1:-gg-user@192.0.2.10}"
OUT="$D/Raport-R34-$(date +%Y%m%d-%H%M%S).txt"
IFT="$D/GG-R32/hao-if-497f126.tar.gz"; IFT_SHA=756160d6b10155d1621ce385b17f64137fed11e5bee9b6484384abff8df61fe0
ABI="$HOME/Desktop/Golden/GoldenGate-Swift-ABI-R4-20261201-183737-9823.tar.gz"
CP="/tmp/gg-r34-%C"
SSH=(ssh -o ConnectTimeout=60 -o ServerAliveInterval=30 -o ServerAliveCountMax=40 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=60m "$TARGET")
read -r -d '' REMOTE <<'EOF'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
W="$HOME/Developer/GG-R34"; cd "$W" || exit 1
stop(){ echo "STOP: $1"; cd "$HOME"; rm -rf "$W"; echo GG_R34_REMOTE_END; exit 0; }
o=$(lsof -a -u "$(id -un)" -d cwd -Fpn 2>/dev/null | awk '/^p/{p=substr($0,2)} /^n/ && (index($0,"/Developer/GG-Build-Regresie") || index($0,"/Developer/GG-R32") || index($0,"/Developer/GG-R33")){print p}' | sort -u | tr '\n' ' ')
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

echo; echo "=== 3. proba Control Center (body.swift)"
s=$(date +%s); t 1800 /usr/bin/swiftc -target arm64-apple-macos27.0 -sdk "$SDK" -parse-as-library -Onone body.swift -o body-arm > cb.log 2>&1 & k=$!
while kill -0 $k 2>/dev/null; do sleep 60; kill -0 $k 2>/dev/null && echo "  compilare în curs: $(( ($(date +%s)-s)/60 )) min (maximum 30)"; done; wait $k; r=$?
echo "compilare arm64: $(sig $r) în $(( $(date +%s)-s )) s"; [ -x body-arm ] || { tail -3 cb.log | cut -c1-200; stop "body-arm nu s-a compilat"; }
cp body-arm /tmp/gg-r34-body-arm
emb body "$W/body-arm"
run(){ n=$1; shift; s=$(date +%s); t 120 env "$@" > $n.out 2> $n.err; r=$?
  echo "--- $n: $(sig $r) în $(( $(date +%s)-s )) s; pași $(grep -c GG_BODY_STEP $n.out)/37; complet: $(grep -c GG_BODY_COMPLETE $n.out); ultimul: $(grep GG_BODY_ $n.out | tail -1 | cut -c1-50)"
  echo "    unități încărcate: $(grep -c -i 'interface unit' $n.err); ignorate: $(grep -c 'ignored' $n.err); linii async: $(grep -c -i 'async' $n.err)"
  grep -h -i -E 'ignored|refus|fatal|abort|crash|signal|fault' $n.err | sort | uniq -c | sort -rn | head -6 | cut -c1-200 | sed 's/^/    /'; }
run instalat ./body-arm
if [ -x prog/body ]; then
  run privat-fara-unitati HAO_VERBOSE=1 prog/body
  run privat-unitati HAO_VERBOSE=1 HAO_IF_DIR=$W/if-units prog/body
  run privat-unitati-async HAO_VERBOSE=1 HAO_IF_DIR=$W/if-units HAO_ASYNC_CONTRACT_LIBRARY=$W/if-async/libhao_async_contract.dylib prog/body
fi

echo; echo "=== 4. program C prin stub privat cu unitățile private (fără async)"
printf '#include <stdio.h>\nint main(void){puts("GG-C-OK");return 0;}\n' > c.c; /usr/bin/clang -arch arm64 -isysroot "$SDK" c.c -o c-arm && emb c "$W/c-arm"
[ -x prog/c ] && { o=$(t 60 env HAO_VERBOSE=1 HAO_IF_DIR=$W/if-units prog/c 2> c.err); r=$?; echo "$(sig $r); ieșire: $o; unități încărcate: $(grep -c -i 'interface unit' c.err); ignorate: $(grep -c ignored c.err)"; }

echo; echo "REZULTAT R34 (sfârșit $(date +%T))"
cd "$HOME"; rm -rf "$W"; echo GG_R34_REMOTE_END
EOF
{
echo "GG_R34 start $(date '+%F %T')"
[ "$(shasum -a 256 "$IFT" | cut -c1-64)" = "$IFT_SHA" ] || { echo "STOP: arhiva unităților nu are hash-ul așteptat"; exit 1; }
TMPB=$(mktemp -d /tmp/gg-r34b.XXXXXX); tar xzf "$ABI" -C "$TMPB" macbook/body/body.swift || { echo "STOP: nu găsesc body.swift"; exit 1; }
"${SSH[@]}" 'rm -rf "$HOME/Developer/GG-R34" /tmp/gg-r34.txt /tmp/gg-r34-body-arm; mkdir -p "$HOME/Developer/GG-R34"' 2>&1
scp -q -o ControlPath="$CP" "$IFT" "$TARGET:Developer/GG-R34/hao-if.tar.gz" && scp -q -o ControlPath="$CP" "$TMPB/macbook/body/body.swift" "$TARGET:Developer/GG-R34/body.swift" || { echo "STOP: copierea pe MacBook a eșuat"; exit 1; }
rm -rf "$TMPB"
printf '%s' "$REMOTE" | "${SSH[@]}" 'cat > "$HOME/Developer/GG-R34/r34.sh"; nohup bash "$HOME/Developer/GG-R34/r34.sh" > /tmp/gg-r34.txt 2>&1 & echo "pornit pe MacBook (pid $!); progresul apare mai jos"' 2>&1
n=0; fin=0
for i in $(seq 1 330); do
  sleep 10
  chunk=$("${SSH[@]}" "f=/tmp/gg-r34.txt; c=\$(wc -l < \$f 2>/dev/null | tr -d ' '); c=\${c:-0}; [ \$c -gt $n ] && sed -n \"$((n+1)),\${c}p\" \$f; echo \"@@C \$c\"" 2>/dev/null) || continue
  c=$(printf '%s\n' "$chunk" | sed -n 's/^@@C \([0-9][0-9]*\)$/\1/p' | tail -1); [ -n "$c" ] || continue
  printf '%s\n' "$chunk" | grep -v '^@@C ' | grep -v '^$' ; [ "$c" -gt "$n" ] && n=$c
  printf '%s\n' "$chunk" | grep -q GG_R34_REMOTE_END && { fin=1; break; }
done
[ $fin = 1 ] || echo "ATENȚIE: R34 n-a terminat în 55 de minute; rulează încă pe MacBook (/tmp/gg-r34.txt)"
mkdir -p "$D/GG-R34" && scp -q -o ControlPath="$CP" "$TARGET:/tmp/gg-r34-body-arm" "$D/GG-R34/body-arm" 2>/dev/null && echo "body-arm salvat pe iMac în GG-R34 (pentru probe viitoare, fără recompilare)"
[ $fin = 1 ] && "${SSH[@]}" 'rm -f /tmp/gg-r34.txt /tmp/gg-r34-body-arm' 2>&1
ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1
echo "GG_R34_END"
} 2>&1 | tee "$OUT"
echo; echo "Raport: $OUT"; echo "Spune-mi „Gata”."

#!/bin/bash
# GG-R35 — test PRIVAT pe MacBook, nimic instalat: care sunt unitățile de interfață care fac proba Control Center să treacă (37/37 în R34),
# și dacă DOAR ele ajung (director privat minim). Folosește body-arm compilat în R34 (fără recompilare) și stub-ul privat din R30.
# Scrie doar în ~/Developer/GG-R35 pe MacBook (șters la final); pe iMac: raportul și GG-R35/if-min.tar.gz (unitățile găsite).
set -u
D="$HOME/Desktop/Golden/GG-SWIFT-CC-R5"; TARGET="${1:-gg-user@192.0.2.10}"
OUT="$D/Raport-R35-$(date +%Y%m%d-%H%M%S).txt"
IFT="$D/GG-R32/hao-if-497f126.tar.gz"; IFT_SHA=756160d6b10155d1621ce385b17f64137fed11e5bee9b6484384abff8df61fe0
ABI="$HOME/Desktop/Golden/GoldenGate-Swift-ABI-R4-20261201-183737-9823.tar.gz"
CP="/tmp/gg-r35-%C"
SSH=(ssh -o ConnectTimeout=60 -o ServerAliveInterval=30 -o ServerAliveCountMax=40 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=60m "$TARGET")
read -r -d '' REMOTE <<'EOF'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
W="$HOME/Developer/GG-R35"; cd "$W" || exit 1
stop(){ echo "STOP: $1"; cd "$HOME"; rm -rf "$W"; echo GG_R35_REMOTE_END; exit 0; }
o=$(lsof -a -u "$(id -un)" -d cwd -Fpn 2>/dev/null | awk '/^p/{p=substr($0,2)} /^n/ && (index($0,"/Developer/GG-Build-Regresie") || index($0,"/Developer/GG-R32") || index($0,"/Developer/GG-R33") || index($0,"/Developer/GG-R34")){print p}' | sort -u | tr '\n' ' ')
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

echo; echo "=== 1. unitățile încărcate de proba Control Center"
cp body-arm.in body-arm && chmod +x body-arm && emb body "$W/body-arm" || stop "body-arm nu s-a putut încorpora"
run(){ n=$1; shift; s=$(date +%s); t 120 env "$@" > $n.out 2> $n.err; r=$?
  echo "--- $n: $(sig $r) în $(( $(date +%s)-s )) s; pași $(grep -c GG_BODY_STEP $n.out)/37; complet: $(grep -c GG_BODY_COMPLETE $n.out); unități încărcate: $(grep -c -i 'interface unit' $n.err)"; }
run toate HAO_VERBOSE=1 HAO_IF_DIR=$W/if-units prog/body
grep -i 'interface unit' toate.err | sed 's/^hao\[[^]]*\]: //' | sort -u | cut -c1-230 | sed 's/^/  /'
grep -i 'interface unit ' toate.err | grep -o 'if-units/[0-9a-fA-F-]\{32,36\}' | sed 's#if-units/##' | sort -u > uuids.txt
echo "UUID-uri distincte: $(wc -l < uuids.txt | tr -d ' ')"
mkdir -p if-min; while read -r u; do k=$(printf '%s' "$u" | tr -d '-' | tr 'A-F' 'a-f'); f=$(ls if-units | awk -v u="$k" '{x=tolower($0); gsub("-","",x); if (index(x,u)==1) {print; exit}}'); [ -n "$f" ] && cp "if-units/$f" if-min/ && echo "  $f  $(shasum -a 256 "if-units/$f" | cut -c1-16)  $(stat -f %z "if-units/$f") B"; done < uuids.txt
echo "în directorul minim: $(ls if-min | wc -l | tr -d ' ') fișiere"

echo; echo "=== 2. doar unitățile găsite (director minim)"
[ "$(ls if-min | wc -l)" -gt 0 ] && run minim HAO_VERBOSE=1 HAO_IF_DIR=$W/if-min prog/body
echo "--- fără unități (control)"; run fara HAO_VERBOSE=1 prog/body
grep -h -E 'host fault' fara.err | head -1 | cut -c1-200 | sed 's/^/  /'
tar czf /tmp/gg-r35-ifmin.tgz -C "$W" if-min uuids.txt 2>/dev/null && echo "arhivă unități minime: $(shasum -a 256 /tmp/gg-r35-ifmin.tgz | cut -c1-16)"

echo; echo "REZULTAT R35 (sfârșit $(date +%T))"
cd "$HOME"; rm -rf "$W"; echo GG_R35_REMOTE_END
EOF
{
echo "GG_R35 start $(date '+%F %T')"
[ "$(shasum -a 256 "$IFT" | cut -c1-64)" = "$IFT_SHA" ] || { echo "STOP: arhiva unităților nu are hash-ul așteptat"; exit 1; }
BA="$D/GG-R34/body-arm"; [ -x "$BA" ] || { echo "STOP: lipsește $BA (din R34)"; exit 1; }
"${SSH[@]}" 'rm -rf "$HOME/Developer/GG-R35" /tmp/gg-r35.txt /tmp/gg-r35-body-arm; mkdir -p "$HOME/Developer/GG-R35"' 2>&1
scp -q -o ControlPath="$CP" "$IFT" "$TARGET:Developer/GG-R35/hao-if.tar.gz" && scp -q -o ControlPath="$CP" "$BA" "$TARGET:Developer/GG-R35/body-arm.in" || { echo "STOP: copierea pe MacBook a eșuat"; exit 1; }
printf '%s' "$REMOTE" | "${SSH[@]}" 'cat > "$HOME/Developer/GG-R35/r35.sh"; nohup bash "$HOME/Developer/GG-R35/r35.sh" > /tmp/gg-r35.txt 2>&1 & echo "pornit pe MacBook (pid $!); progresul apare mai jos"' 2>&1
n=0; fin=0
for i in $(seq 1 90); do
  sleep 10
  chunk=$("${SSH[@]}" "f=/tmp/gg-r35.txt; c=\$(wc -l < \$f 2>/dev/null | tr -d ' '); c=\${c:-0}; [ \$c -gt $n ] && sed -n \"$((n+1)),\${c}p\" \$f; echo \"@@C \$c\"" 2>/dev/null) || continue
  c=$(printf '%s\n' "$chunk" | sed -n 's/^@@C \([0-9][0-9]*\)$/\1/p' | tail -1); [ -n "$c" ] || continue
  printf '%s\n' "$chunk" | grep -v '^@@C ' | grep -v '^$' ; [ "$c" -gt "$n" ] && n=$c
  printf '%s\n' "$chunk" | grep -q GG_R35_REMOTE_END && { fin=1; break; }
done
[ $fin = 1 ] || echo "ATENȚIE: R35 n-a terminat în 15 minute; rulează încă pe MacBook (/tmp/gg-r35.txt)"
mkdir -p "$D/GG-R35" && scp -q -o ControlPath="$CP" "$TARGET:/tmp/gg-r35-ifmin.tgz" "$D/GG-R35/if-min.tar.gz" 2>/dev/null && echo "unitățile găsite salvate pe iMac: GG-R35/if-min.tar.gz"
[ $fin = 1 ] && "${SSH[@]}" 'rm -f /tmp/gg-r35.txt /tmp/gg-r35-ifmin.tgz' 2>&1
ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1
echo "GG_R35_END"
} 2>&1 | tee "$OUT"
echo; echo "Raport: $OUT"; echo "Spune-mi „Gata”."

#!/bin/bash
# GG-R32 — test PRIVAT pe MacBook, nimic instalat, nimic în /usr/lib/hao:
# (1) ld + -lto_library: ce verifică ld la repornire (șiruri din ld + argumente/mediu ale procesului în buclă);
# (2) fixture Control Center (body.swift, Text.environment(\.isEnabled) în VStack cu Optional imbricat): nativ x86_64,
#     ARM prin HAO instalat fără unități, cu unitățile publice Lythka (HAO_IF_DIR privat), cu unități + componenta async;
# (3) un program C ARM cu unitățile private (dacă unitățile singure opresc un proces HAO).
# Scrie doar în ~/Developer/GG-R32 pe MacBook (șters la final) și raportul pe iMac.
set -u
D="$HOME/Desktop/Golden/GG-SWIFT-CC-R5"; TARGET="${1:-gg-user@192.0.2.10}"
OUT="$D/Raport-R32-$(date +%Y%m%d-%H%M%S).txt"
IFT="$D/GG-R32/hao-if-497f126.tar.gz"; IFT_SHA=756160d6b10155d1621ce385b17f64137fed11e5bee9b6484384abff8df61fe0
ABI="$HOME/Desktop/Golden/GoldenGate-Swift-ABI-R4-20261201-183737-9823.tar.gz"
CP="/tmp/gg-r32-%C"
SSH=(ssh -o ConnectTimeout=60 -o ServerAliveInterval=30 -o ServerAliveCountMax=40 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=60m "$TARGET")
read -r -d '' REMOTE <<'EOF'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
W="$HOME/Developer/GG-R32"; cd "$W" || exit 1
o=$(lsof -a -u "$(id -un)" -d cwd -Fpn 2>/dev/null | awk '/^p/{p=substr($0,2)} /^n/ && index($0,"/Developer/GG-Build-Regresie"){print p}' | sort -u | tr '\n' ' '); pkill -9 -f ggregresie1.sh 2>/dev/null; [ -n "$o" ] && kill -9 $o 2>/dev/null; sleep 1
echo "curatare la start: procese oprite din regresie: ${o:-niciunul}"; rm -rf "$HOME"/Developer/GG-Build-Regresie/R1-* 2>/dev/null
t(){ perl -e 'my $s=shift; my $p=fork; if(!$p){setpgrp(0,0); exec @ARGV or exit 127} $SIG{ALRM}=sub{kill "KILL",-$p; exit 124}; alarm $s; waitpid $p,0; exit($?>>8)' "$@"; }
DEV=/Applications/Xcode-27.2.app/Contents/Developer; TC=$DEV/Toolchains/XcodeDefault.xctoolchain/usr; XS=$DEV/Platforms/MacOSX.platform/Developer/SDKs/MacOSX27.2.sdk
SDK=$(ls -d /Library/Developer/CommandLineTools/SDKs/MacOSX27*.sdk 2>/dev/null | tail -1)
echo "start $(date +%T); libhao $(shasum -a 256 /usr/lib/hao/libhao.dylib | cut -c1-8); load: $(uptime | sed 's/.*load/load/')"
mkdir -p if-full if-async && tar xzf hao-if.tar.gz -C if-full && mv if-full/async-contract.json if-full/libhao_async_contract.dylib if-async/ && mv if-full/if if-units && rmdir if-full
echo "unități: $(ls if-units | wc -l | tr -d ' '); SwiftUI/WeatherKit prezente: $(ls if-units | grep -c -E '^(54f671ee|3825ddec|49108603|e87ba82e)')"

echo; echo "=== 1. ld + -lto_library: condiția de repornire"
strings -a $TC/bin/ld | grep -i -E 'DYLD_|re-?exec|lto_library|LD_[A-Z_]{3,}|libLTO|_NSGetExecutablePath|execv' | sort -u | head -40 | cut -c1-160
printf 'int main(void){return 0;}\n' > a.c && DEVELOPER_DIR=$DEV $TC/bin/clang -arch arm64 -isysroot $XS -c a.c -o a.o
$TC/bin/ld -arch arm64 -platform_version macos 14.0 14.0 -syslibroot $XS a.o -lSystem -lto_library $TC/lib/libLTO.dylib -o a.out >/dev/null 2>&1 & p=$!
for s in 2 4 7; do sleep $s; echo "--- la +${s}s: argv+mediu (filtrat)"; ps -wwE -o command= -p $p 2>/dev/null | tr ' ' '\n' | grep -E '^(-|DYLD_|LD_|LTO|HAO_|XPC_|__)' | grep -v -E '^-(arch|platform_version|syslibroot|lSystem|o)$' | sort -u | head -20; done
kill -9 $p 2>/dev/null; wait $p 2>/dev/null

echo; echo "=== 2. fixture Control Center (body.swift)"
B="$W/body"; mkdir -p $B; cp body.swift $B/; cd $B
t 900 /usr/bin/swiftc -target x86_64-apple-macos27.0 -sdk "$SDK" -parse-as-library -Onone body.swift -o body-x86 > cx.log 2>&1; echo "compilare x86_64 rc=$? $(tail -1 cx.log | cut -c1-120)"
t 900 /usr/bin/swiftc -target arm64-apple-macos27.0 -sdk "$SDK" -parse-as-library -Onone body.swift -o body-arm > ca.log 2>&1; echo "compilare arm64 rc=$? $(tail -1 ca.log | cut -c1-120)"
run(){ n=$1; shift; s=$(date +%s); t 300 env "$@" > $n.out 2> $n.err; rc=$?
  echo "--- $n: rc=$rc în $(( $(date +%s)-s )) s; pași $(grep -c GG_BODY_STEP $n.out)/37; complet: $(grep -c GG_BODY_COMPLETE $n.out); ultimul: $(grep GG_BODY_ $n.out | tail -1 | cut -c1-60)"
  grep -h -i -E 'interface unit|if dir|HAO_IF_DIR|async|refus|boundary|witness|ignored|fatal|abort' $n.err | sort | uniq -c | sort -rn | head -12 | cut -c1-230; }
[ -x body-x86 ] && run nativ ./body-x86
if [ -x body-arm ]; then
  run arm-fara-unitati ./body-arm
  run arm-unitati HAO_VERBOSE=1 HAO_IF_DIR=$W/if-units ./body-arm
  run arm-unitati-async HAO_VERBOSE=1 HAO_IF_DIR=$W/if-units HAO_ASYNC_CONTRACT_LIBRARY=$W/if-async/libhao_async_contract.dylib ./body-arm
fi
cd "$W"

echo; echo "=== 3. program C ARM cu unitățile private (fără componenta async)"
printf '#include <stdio.h>\nint main(void){puts("GG-C-OK");return 0;}\n' > c.c; /usr/bin/clang -arch arm64 -isysroot "$SDK" c.c -o c-arm
o=$(t 120 env HAO_VERBOSE=1 HAO_IF_DIR=$W/if-units ./c-arm 2> c.err); echo "rc=$? ieșire: $o"; grep -i -E 'interface|async|refus|fatal|abort|ignored' c.err | sort | uniq -c | head -8 | cut -c1-200

echo; echo "REZULTAT R32 (sfârșit $(date +%T))"
cd "$HOME"; rm -rf "$W"; echo GG_R32_REMOTE_END
EOF
{
echo "GG_R32 start $(date '+%F %T')"
[ "$(shasum -a 256 "$IFT" | cut -c1-64)" = "$IFT_SHA" ] || { echo "STOP: arhiva unităților nu are hash-ul așteptat"; exit 1; }
TMPB=$(mktemp -d /tmp/gg-r32b.XXXXXX); tar xzf "$ABI" -C "$TMPB" macbook/body/body.swift || { echo "STOP: nu găsesc body.swift"; exit 1; }
"${SSH[@]}" 'rm -rf "$HOME/Developer/GG-R32"; mkdir -p "$HOME/Developer/GG-R32"' 2>&1
scp -q -o ControlPath="$CP" "$IFT" "$TARGET:Developer/GG-R32/hao-if.tar.gz" && scp -q -o ControlPath="$CP" "$TMPB/macbook/body/body.swift" "$TARGET:Developer/GG-R32/body.swift" || { echo "STOP: copierea pe MacBook a eșuat"; exit 1; }
rm -rf "$TMPB"
printf '%s' "$REMOTE" | "${SSH[@]}" 'cat > "$HOME/Developer/GG-R32/r32.sh"; nohup bash "$HOME/Developer/GG-R32/r32.sh" > /tmp/gg-r32.txt 2>&1 & echo "pornit (pid $!)"' 2>&1
echo "Rulează pe MacBook (cca. 10-20 min). Poți lăsa fereastra deschisă..."
for i in $(seq 1 180); do sleep 20; "${SSH[@]}" 'grep -q GG_R32_REMOTE_END /tmp/gg-r32.txt 2>/dev/null' 2>/dev/null && break; printf '.'; done; echo
"${SSH[@]}" 'cat /tmp/gg-r32.txt; rm -f /tmp/gg-r32.txt' 2>&1
ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1
echo "GG_R32_END"
} 2>&1 | tee "$OUT"
echo; echo "Raport: $OUT"; echo "Spune-mi „Gata”."

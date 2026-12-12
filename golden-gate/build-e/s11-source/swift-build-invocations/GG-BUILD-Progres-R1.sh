#!/bin/bash
# GG-BUILD-PROGRES-R1 — DOAR CITIRE: progres grafic pentru joburile de build din fundal pe MacBook.
#   bash GG-BUILD-Progres-R1.sh release   (GG-BUILD-Release-E-R1, implicit)
#   bash GG-BUILD-Progres-R1.sh matrice   (GG-BUILD-Matrice-E-R1)
# Reîmprospătare la 5 s; Ctrl+C iese fara sa atinga jobul. Bara e fata de durata masurata in matricea 15/15 (estimare, nu progres real).
JOB=${1:-release}
case "$JOB" in release) KEY=release; DIR=GG-Build-Release; PAIRS="c-uni:C:53 swift-uni:Swift/Foundation:412 appkit-uni:AppKit:163";;
  matrice) KEY=matrice; DIR=GG-Build-Matrice; PAIRS="c-intel:C:40 c-arm64:C:38 c-uni:C:53 cpp-intel:C++17:61 cpp-arm64:C++17:59 cpp-uni:C++17:85 objc-intel:ObjC:74 objc-arm64:ObjC:69 objc-uni:ObjC:117 swift-intel:Swift:252 swift-arm64:Swift:226 swift-uni:Swift:412 appkit-intel:AppKit:91 appkit-arm64:AppKit:91 appkit-uni:AppKit:163";;
  *) echo "folosire: $0 [release|matrice]"; exit 1;; esac
MB="${GG_MBP91_SSH_TARGET:?Set GG_MBP91_SSH_TARGET to user@host}"
CM="-o ControlMaster=auto -o ControlPath=/tmp/ggcm-prog-%r@%h -o ControlPersist=2h -o ConnectTimeout=10 -o ServerAliveInterval=30"
trap 'echo; echo "Oprit monitorul. Jobul continua pe MacBook."; exit 0' INT
S(){ ssh $CM -T $MB "$@"; }
echo "-- parola MacBook (o data)"; S 'echo ok' >/dev/null || { echo "ssh indisponibil"; exit 1; }
while :; do
  OUT=$(S "KEY=$KEY DIR=$DIR PAIRS='$PAIRS' bash -s" 2>&1 <<'R'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
B=$(ls -dt $HOME/Developer/$DIR/*/ 2>/dev/null | head -1); B=${B%/}; LOGF=/tmp/gg$KEY.log
[ -z "$B" ] && { echo "Nu exista inca un job $KEY pe MacBook."; exit 0; }
now=$(date +%s); st=$(stat -f %B "$B"); echo "JOB $KEY $(basename $B)   timp total: $(( (now-st)/60 )) min $(( (now-st)%60 )) s"
cur=""; i=0; n=0; done_n=0
for p in $PAIRS; do n=$((n+1)); f=${p%%:*}; rest=${p#*:}; name=${rest%%:*}; est=${rest##*:}; arch=${f##*-}
  line=$(awk -v n="$name" -v a="[$arch]" '($1=="PASS"||$1=="FAIL") && index($0," " n)==length($1)+1 && index($0,a)' $LOGF 2>/dev/null | head -1)
  if [ -n "$line" ]; then done_n=$((done_n+1)); echo "  [x] $(echo "$line" | cut -c1-90)"
  elif [ -z "$cur" ] && [ -d "$B/$f" ]; then cur=$f; curest=$est; echo "  [>] $name [$arch]  (in lucru)"
  else echo "  [ ] $name [$arch]"; fi
done
echo; echo "Gata: $done_n din $n"
grep -q GG_.*_DONE $LOGF 2>/dev/null && { grep -E "^PASS=|^FAIL=" $LOGF; echo "TERMINAT"; exit 0; }
if [ -n "$cur" ]; then el=$(( now - $(stat -f %B "$B/$cur") )); pct=$((el*100/curest)); [ $pct -gt 100 ] && pct=100; fill=$((pct/4))
  bar=$(printf '%*s' $fill '' | tr ' ' '#')$(printf '%*s' $((25-fill)) '' | tr ' ' '.')
  echo; echo "Pas curent: $cur   scurs $((el/60)) min $((el%60)) s   (in matrice a durat ~$((curest/60)) min $((curest%60)) s)"
  echo "[$bar] ${pct}% fata de durata din matrice (estimare)"
  L="$B/$cur/Build.log"; [ -f "$L" ] && { echo "Etape xcodebuild: $(grep -c -E '^(CompileC|SwiftCompile|SwiftDriver|Ld |CodeSign|ProcessInfoPlistFile)' "$L") | ultima: $(grep -E '^(CompileC|SwiftCompile|SwiftDriver|Ld |CodeSign|ProcessInfoPlistFile|\*\*)' "$L" | tail -1 | cut -c1-90)"; }
fi
echo; echo "Procese (CPU%, timp):"; ps -axo pcpu=,etime=,comm= | sort -rn | grep -i -E "swift|xcodebuild|clang|/ld$|SWBBuildService" | head -5 | sed 's#/Applications/Xcode-27.2.app/Contents/Developer/Toolchains/XcodeDefault.xctoolchain/usr/bin/#Xcode:#; s#/Users/gg-user/Developer/GoldenGateToolchain/.*/#serviciu-Intel:#' | cut -c1-100
echo; uptime | sed 's/.*load/load/'
R
)
  clear; echo "=== Progres $JOB pe MacBook (la 5 s, Ctrl+C = iesire) $(date +%H:%M:%S) ==="; echo "$OUT"
  echo "$OUT" | grep -q '^TERMINAT' && break
  sleep 5
done

#!/bin/bash
# GG-BUILD-REGRESIE-HAO-R1 — dupa instalarea runtime-ului reconciliat: (A) ld Xcode + libLTO, (B) SwiftPM FARA ocolis (describe, build Intel, release universal,
# tinta macOS 15), (C) xcodebuild pe pachet. Doar ~/Developer/GG-Build-Regresie pe MacBook; autocuratare dupa fiecare pas (cwd + cale). Max ~55 min, de obicei mult mai putin.
set -u
MB="${GG_MBP91_SSH_TARGET:?Set GG_MBP91_SSH_TARGET to user@host}"; R="$HOME/Desktop/GG-Rapoarte-Toolchain"; mkdir -p "$R"
LOG="$R/Build-Regresie-HAO-R1-$(date +%Y%m%d-%H%M%S).txt"; exec > >(tee -a "$LOG") 2>&1
echo "-- parola MacBook (o data)"
ssh -o ConnectTimeout=10 -o ServerAliveInterval=30 -T $MB 'cat > /tmp/ggregresie1.sh; bash /tmp/ggregresie1.sh </dev/null; rm -f /tmp/ggregresie1.sh' <<'REMOTE'
export PATH=/opt/local/bin:/opt/local/sbin:/usr/bin:/bin:/usr/sbin:/sbin
W="$HOME/Developer/GG-Build-Regresie/R1-$(date +%Y%m%d-%H%M%S)"; mkdir -p "$W/Pkg/Sources/ggpkg"; cd "$W" || exit 1
DEV=/Applications/Xcode-27.2.app/Contents/Developer; TC=$DEV/Toolchains/XcodeDefault.xctoolchain/usr/bin; CLT=/Library/Developer/CommandLineTools/usr/bin/ld
SDK=$DEV/Platforms/MacOSX.platform/Developer/SDKs/MacOSX27.2.sdk; LTO=$DEV/Toolchains/XcodeDefault.xctoolchain/usr/lib/libLTO.dylib
export DEVELOPER_DIR=$DEV
t(){ perl -e 'my $s=shift; my $p=fork; if(!$p){setpgrp(0,0); exec @ARGV or exit 127} $SIG{ALRM}=sub{kill "KILL",-$p; exit 124}; alarm $s; waitpid $p,0; exit($?>>8)' "$@"; }
mine(){ for p in $(pgrep -f 'XcodeDefault.xctoolchain' 2>/dev/null); do d=$(lsof -a -p $p -d cwd -Fn 2>/dev/null | sed -n 's/^n//p'); case "$d" in "$W"|"$W"/*) echo $p;; esac; done; }
clean(){ pkill -9 -f "$W" 2>/dev/null; for p in $(mine); do kill -9 $p 2>/dev/null; done; sleep 1; r=$(mine | tr '\n' ' '); [ -z "$r" ] && echo "  curat" || echo "  ATENTIE ramas: $r"; }
step(){ n="$1"; to="$2"; shift 2; s=$(date +%s); t "$to" "$@" >"$W/$n.out" 2>&1; rc=$?; echo "[$n] rc=$rc ($(( $(date +%s)-s ))s)$([ $rc = 124 ] && echo ' TIMEOUT')"; grep -v -E '^(hao-swift-audit|GG_E_R1_ABI|GG_KEPLER|hao: unresolved import|hao\[.*Swift value survey)' "$W/$n.out" | tail -8 | cut -c1-260; clean; }
echo "== Regresie HAO R1 $(date) load: $(uptime | sed 's/.*load/load/') dir=$W"
echo "libhao: $(shasum -a 256 /usr/lib/hao/libhao.dylib | cut -c1-16)   radacina: $(mount | grep ' on / ' | cut -d' ' -f1)"
unset CCC_OVERRIDE_OPTIONS
SDK=$DEV/Platforms/MacOSX.platform/Developer/SDKs/MacOSX27.2.sdk; LTO=$DEV/Toolchains/XcodeDefault.xctoolchain/usr/lib/libLTO.dylib
printf '#include <stdio.h>\nint main(void){puts("GG_LD_OK");return 0;}\n' > a.c
step 0-obiect-arm64 120 $TC/clang -arch arm64 -isysroot $SDK -c a.c -o a64.o
echo "-- A poarta: ld Xcode cu -lto_library (pe runtime-ul vechi se bloca), max 60 s"
step A-ld-xcode-lto 60 $TC/ld -arch arm64 -platform_version macos 14.0 14.0 -syslibroot $SDK a64.o -lSystem -lto_library $LTO -o a_lto
[ -x a_lto ] || { echo; echo 'GG_REGRESIE=BLOCAT: ld Xcode + libLTO tot se blocheaza pe runtime-ul nou. Opresc aici: SwiftPM fara ocolis ar pica sigur.'; clean; exit 0; }
echo '  DEBLOCAT: ld Xcode + libLTO linkeaza pe runtime-ul nou. Continui cu SwiftPM fara ocolis.'
printf '// swift-tools-version:6.0\nimport PackageDescription\nlet package = Package(name: "ggpkg", platforms: [.macOS(.v15)], targets: [ .executableTarget(name: "ggpkg") ])\n' > Pkg/Package.swift
printf 'print("GG_PKG_OK")\n' > Pkg/Sources/ggpkg/main.swift
cd Pkg
echo "-- B1 swift package describe FARA ocolis, max 600 s"; step B1-describe 600 swift package describe
echo "-- B2 swift build --arch x86_64 FARA ocolis, max 900 s"; step B2-build-intel 900 swift build --arch x86_64
P=.build/out/Products/Debug/ggpkg; [ -x $P ] && echo "  produs: $(lipo -archs $P) -> $($P 2>&1 | head -1)"
echo "-- B3 swift build -c release universal FARA ocolis, max 1200 s"; step B3-build-uni 1200 swift build -c release --arch x86_64 --arch arm64
P=.build/out/Products/Release/ggpkg; [ -x $P ] && echo "  produs: $(lipo -archs $P) -> $($P 2>&1 | head -1)"
echo "-- C xcodebuild -resolvePackageDependencies, max 180 s"; step C-resolve 180 xcodebuild -resolvePackageDependencies -scheme ggpkg
unset CCC_OVERRIDE_OPTIONS; cd "$W"
echo "== SFARSIT"; clean; echo "(procesele din toolchain care mai exista acum, ale oricui:)"; ps -axo pid,etime,pcpu,comm | grep XcodeDefault.xctoolchain | grep -v grep || echo "niciunul"
echo "iesiri complete in $W"
REMOTE
echo "Raport: $LOG"

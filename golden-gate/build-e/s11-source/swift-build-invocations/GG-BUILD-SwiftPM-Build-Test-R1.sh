#!/bin/bash
# GG-BUILD-SWIFTPM-BUILD-TEST-R1 — SwiftPM cu platforms macOS 15 (libswiftCompatibility56 nu are felie x86_64) + ld CLT prin mediu; swift build Intel, universal release, resolve cu PATH toolchain;
# doar prin variabila de mediu CCC_OVERRIDE_OPTIONS (nu se modifica Xcode, nu se instaleaza nimic). Max ~25 min, de obicei mult mai putin.
# Autocurățare: dupa fiecare pas se opresc toate procesele din toolchain-ul Xcode al caror director curent e in directorul de lucru (verifica `lsof cwd`), si se raporteaza ce a ramas.
set -u
MB="${GG_MBP91_SSH_TARGET:?Set GG_MBP91_SSH_TARGET to user@host}"; R="$HOME/Desktop/GG-Rapoarte-Toolchain"; mkdir -p "$R"
LOG="$R/Build-SwiftPM-Build-Test-R1-$(date +%Y%m%d-%H%M%S).txt"; exec > >(tee -a "$LOG") 2>&1
echo "-- parola MacBook (o data)"
ssh -o ConnectTimeout=10 -o ServerAliveInterval=30 -T $MB 'cat > /tmp/ggbuildtest1.sh; bash /tmp/ggbuildtest1.sh </dev/null; rm -f /tmp/ggbuildtest1.sh' <<'REMOTE'
export PATH=/opt/local/bin:/opt/local/sbin:/usr/bin:/bin:/usr/sbin:/sbin
W="$HOME/Developer/GG-Build-SwiftPM/BT1-$(date +%Y%m%d-%H%M%S)"; mkdir -p "$W/Pkg/Sources/ggpkg"; cd "$W" || exit 1
DEV=/Applications/Xcode-27.2.app/Contents/Developer; TC=$DEV/Toolchains/XcodeDefault.xctoolchain/usr/bin; CLT=/Library/Developer/CommandLineTools/usr/bin/ld
SDK=$DEV/Platforms/MacOSX.platform/Developer/SDKs/MacOSX27.2.sdk; LTO=$DEV/Toolchains/XcodeDefault.xctoolchain/usr/lib/libLTO.dylib
export DEVELOPER_DIR=$DEV
t(){ perl -e 'my $s=shift; my $p=fork; if(!$p){setpgrp(0,0); exec @ARGV or exit 127} $SIG{ALRM}=sub{kill "KILL",-$p; exit 124}; alarm $s; waitpid $p,0; exit($?>>8)' "$@"; }
mine(){ for p in $(pgrep -f 'XcodeDefault.xctoolchain' 2>/dev/null); do d=$(lsof -a -p $p -d cwd -Fn 2>/dev/null | sed -n 's/^n//p'); case "$d" in "$W"|"$W"/*) echo $p;; esac; done; }
clean(){ pkill -9 -f "$W" 2>/dev/null; for p in $(mine); do kill -9 $p 2>/dev/null; done; sleep 1; r=$(mine | tr '\n' ' '); [ -z "$r" ] && echo "  curat" || echo "  ATENTIE ramas: $r"; }
step(){ n="$1"; to="$2"; shift 2; s=$(date +%s); t "$to" "$@" >"$W/$n.out" 2>&1; rc=$?; echo "[$n] rc=$rc ($(( $(date +%s)-s ))s)$([ $rc = 124 ] && echo ' TIMEOUT')"; grep -v -E '^(hao-swift-audit|GG_E_R1_ABI|GG_KEPLER|hao: unresolved import|hao\[.*Swift value survey)' "$W/$n.out" | tail -8 | cut -c1-260; clean; }
echo "== LD test R1 $(date) load: $(uptime | sed 's/.*load/load/') dir=$W"
printf '// swift-tools-version:5.9\nimport PackageDescription\nlet package = Package(name: "ggpkg", platforms: [.macOS(.v15)], targets: [ .executableTarget(name: "ggpkg") ])\n' > Pkg/Package.swift
printf 'print("GG_PKG_OK")\n' > Pkg/Sources/ggpkg/main.swift
cd Pkg
export CCC_OVERRIDE_OPTIONS="+--ld-path=$CLT"
echo "-- C1 swift build --arch x86_64, platforms macOS 15, ld CLT prin mediu, max 900 s"; step C1-build-intel 900 swift build --arch x86_64
if [ -x .build/x86_64-apple-macosx/debug/ggpkg ]; then echo "  produs: $(lipo -archs .build/x86_64-apple-macosx/debug/ggpkg) -> $(.build/x86_64-apple-macosx/debug/ggpkg 2>&1 | head -1)"; fi
echo "-- C2 swift build -c release universal (x86_64 + arm64), max 1200 s"; step C2-build-uni 1200 swift build -c release --arch x86_64 --arch arm64
P=$(ls .build/apple/Products/Release/ggpkg 2>/dev/null); [ -n "$P" ] && echo "  produs universal: $(lipo -archs $P) -> $($P 2>&1 | head -1)"
echo "-- C3 xcodebuild -resolvePackageDependencies cu PATH=toolchain in fata, max 180 s"; PATH="$TC:$PATH" step C3-resolve-path 180 xcodebuild -resolvePackageDependencies -scheme ggpkg
unset CCC_OVERRIDE_OPTIONS; cd "$W"
echo "== SFARSIT"; clean; echo "(procesele din toolchain care mai exista acum, ale oricui:)"; ps -axo pid,etime,pcpu,comm | grep XcodeDefault.xctoolchain | grep -v grep || echo "niciunul"
echo "iesiri complete in $W"
REMOTE
echo "Raport: $LOG"

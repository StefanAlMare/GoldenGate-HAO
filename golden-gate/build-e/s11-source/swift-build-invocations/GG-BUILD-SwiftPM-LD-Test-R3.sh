#!/bin/bash
# GG-BUILD-SWIFTPM-LD-TEST-R3 — (A) e vinovat -lto_library pentru blocajul ld-ului Xcode? (B) se deblocheaza SwiftPM daca clang foloseste ld-ul CLT,
# doar prin variabila de mediu CCC_OVERRIDE_OPTIONS (nu se modifica Xcode, nu se instaleaza nimic). Max ~25 min, de obicei mult mai putin.
# Autocurățare: dupa fiecare pas se opresc toate procesele din toolchain-ul Xcode al caror director curent e in directorul de lucru (verifica `lsof cwd`), si se raporteaza ce a ramas.
set -u
MB="${GG_MBP91_SSH_TARGET:?Set GG_MBP91_SSH_TARGET to user@host}"; R="$HOME/Desktop/GG-Rapoarte-Toolchain"; mkdir -p "$R"
LOG="$R/Build-SwiftPM-LD-Test-R3-$(date +%Y%m%d-%H%M%S).txt"; exec > >(tee -a "$LOG") 2>&1
echo "-- parola MacBook (o data)"
ssh -o ConnectTimeout=10 -o ServerAliveInterval=30 -T $MB 'cat > /tmp/ggldtest3.sh; bash /tmp/ggldtest3.sh </dev/null; rm -f /tmp/ggldtest3.sh' <<'REMOTE'
export PATH=/opt/local/bin:/opt/local/sbin:/usr/bin:/bin:/usr/sbin:/sbin
W="$HOME/Developer/GG-Build-SwiftPM/LD3-$(date +%Y%m%d-%H%M%S)"; mkdir -p "$W/Pkg/Sources/ggpkg"; cd "$W" || exit 1
DEV=/Applications/Xcode-27.2.app/Contents/Developer; TC=$DEV/Toolchains/XcodeDefault.xctoolchain/usr/bin; CLT=/Library/Developer/CommandLineTools/usr/bin/ld
SDK=$DEV/Platforms/MacOSX.platform/Developer/SDKs/MacOSX27.2.sdk; LTO=$DEV/Toolchains/XcodeDefault.xctoolchain/usr/lib/libLTO.dylib
export DEVELOPER_DIR=$DEV
t(){ perl -e 'my $s=shift; my $p=fork; if(!$p){setpgrp(0,0); exec @ARGV or exit 127} $SIG{ALRM}=sub{kill "KILL",-$p; exit 124}; alarm $s; waitpid $p,0; exit($?>>8)' "$@"; }
mine(){ for p in $(pgrep -f 'XcodeDefault.xctoolchain' 2>/dev/null); do d=$(lsof -a -p $p -d cwd -Fn 2>/dev/null | sed -n 's/^n//p'); case "$d" in "$W"|"$W"/*) echo $p;; esac; done; }
clean(){ pkill -9 -f "$W" 2>/dev/null; for p in $(mine); do kill -9 $p 2>/dev/null; done; sleep 1; r=$(mine | tr '\n' ' '); [ -z "$r" ] && echo "  curat" || echo "  ATENTIE ramas: $r"; }
step(){ n="$1"; to="$2"; shift 2; s=$(date +%s); t "$to" "$@" >"$W/$n.out" 2>&1; rc=$?; echo "[$n] rc=$rc ($(( $(date +%s)-s ))s)$([ $rc = 124 ] && echo ' TIMEOUT')"; grep -v -E '^(hao-swift-audit|GG_E_R4_ABI|GG_KEPLER|hao: unresolved import|hao\[.*Swift value survey)' "$W/$n.out" | tail -3 | cut -c1-220; clean; }
echo "== LD test R3 $(date) load: $(uptime | sed 's/.*load/load/') dir=$W"
printf '#include <stdio.h>\nint main(void){puts("GG_LD_OK");return 0;}\n' > a.c
step 0-obiect-arm64 120 $TC/clang -arch arm64 -isysroot $SDK -c a.c -o a64.o
L="-arch arm64 -platform_version macos 14.0 14.0 -syslibroot $SDK a64.o -lSystem"
echo "-- A1 ld Xcode (arm64, prin HAO), fara -lto_library, max 90 s";            step A1-fara-lto 90 $TC/ld $L -o a_a1
echo "-- A2 ld Xcode cu -lto_library (libLTO din Xcode), max 90 s";               step A2-lto 90 $TC/ld $L -lto_library $LTO -o a_a2
echo "-- A3 ld Xcode cu -lto_library si -mllvm (ca in SwiftPM), max 90 s";        step A3-lto-mllvm 90 $TC/ld $L -lto_library $LTO -mllvm -enable-linkonceodr-outlining -o a_a3
printf '// swift-tools-version:5.9\nimport PackageDescription\nlet package = Package(name: "ggpkg", targets: [ .executableTarget(name: "ggpkg") ])\n' > Pkg/Package.swift
printf 'print("GG_PKG_OK")\n' > Pkg/Sources/ggpkg/main.swift
cd Pkg
export CCC_OVERRIDE_OPTIONS="+--ld-path=$CLT"
echo "-- B1 swift package describe cu CCC_OVERRIDE_OPTIONS=+--ld-path=CLT, max 300 s"; step B1-describe 300 swift package describe
if grep -q '^Name:' "$W/B1-describe.out" 2>/dev/null; then
  echo "-- B2 swift build (x86_64) cu acelasi mediu, max 900 s"; step B2-build 900 swift build --arch x86_64
fi
echo "-- B3 xcodebuild -resolvePackageDependencies cu acelasi mediu, max 180 s"; step B3-resolve 180 xcodebuild -resolvePackageDependencies -scheme ggpkg
unset CCC_OVERRIDE_OPTIONS; cd "$W"
echo "== SFARSIT"; clean; echo "(procesele din toolchain care mai exista acum, ale oricui:)"; ps -axo pid,etime,pcpu,comm | grep XcodeDefault.xctoolchain | grep -v grep || echo "niciunul"
echo "iesiri complete in $W"
REMOTE
echo "Raport: $LOG"

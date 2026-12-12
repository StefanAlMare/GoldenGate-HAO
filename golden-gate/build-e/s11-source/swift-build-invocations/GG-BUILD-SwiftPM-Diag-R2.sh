#!/bin/bash
# GG-BUILD-SWIFTPM-DIAG-R2 — mai putin de 10 minute, doar citire: ce procese ruleaza cand `swift package describe` pare blocat, cum gaseste xcrun `swift`,
# si resolve prin lansare directa (/usr/libexec/hao -- xcodebuild, ca in Build C). Scrie doar in ~/Developer/GG-Build-SwiftPM pe MacBook.
set -u
MB="${GG_MBP91_SSH_TARGET:?Set GG_MBP91_SSH_TARGET to user@host}"; R="$HOME/Desktop/GG-Rapoarte-Toolchain"; mkdir -p "$R"
LOG="$R/Build-SwiftPM-Diag-R2-$(date +%Y%m%d-%H%M%S).txt"; exec > >(tee -a "$LOG") 2>&1
echo "-- parola MacBook (o data)"
ssh -o ConnectTimeout=10 -o ServerAliveInterval=30 -T $MB 'cat > /tmp/ggspm2.sh; bash /tmp/ggspm2.sh </dev/null; rm -f /tmp/ggspm2.sh' <<'REMOTE'
export PATH=/opt/local/bin:/opt/local/sbin:/usr/bin:/bin:/usr/sbin:/sbin
t(){ perl -e 'my $s=shift; my $p=fork; if(!$p){setpgrp(0,0); exec @ARGV or exit 127} $SIG{ALRM}=sub{kill "KILL",-$p; exit 124}; alarm $s; waitpid $p,0; exit($?>>8)' "$@"; }
flt(){ grep -v -E '^(hao-swift-audit|GG_E_R4_ABI|GG_KEPLER|hao: unresolved import|hao\[.*Swift value survey)' | cut -c1-300; }
W="$HOME/Developer/GG-Build-SwiftPM/R2-$(date +%Y%m%d-%H%M%S)"; mkdir -p "$W/Pkg/Sources/ggpkg"; cd "$W/Pkg" || exit 1
printf '// swift-tools-version:5.9\nimport PackageDescription\nlet package = Package(name: "ggpkg", targets: [ .executableTarget(name: "ggpkg") ])\n' > Package.swift
printf 'print("GG_PKG_OK")\n' > Sources/ggpkg/main.swift
DEV=/Applications/Xcode-27.2.app/Contents/Developer; TC=$DEV/Toolchains/XcodeDefault.xctoolchain/usr/bin; export DEVELOPER_DIR=$DEV
echo "== SwiftPM diag R2 $(date) dir=$W"
echo "-- 1 cum gaseste xcrun uneltele"
for x in swift swiftc swift-package swift-build; do echo "xcrun -f $x -> $(t 120 xcrun -f $x 2>&1 | flt | tail -2 | tr '\n' ' ')"; done
echo "-- 2 uneltele in toolchain (tip si legaturi)"
ls -l $TC/swift $TC/swiftc $TC/swift-package $TC/swift-build $TC/swift-driver $TC/swift-frontend 2>&1 | cut -c1-150
echo "-- 3 resolve prin lansare directa (ca in Build C: hao -- xcodebuild), max 5 min"
t 300 /usr/libexec/hao -- $DEV/usr/bin/xcodebuild -resolvePackageDependencies -scheme ggpkg > "$W/3.out" 2>&1; echo "rc=$?"; flt < "$W/3.out" | tail -12
echo "-- 4 resolve prin shim-ul /usr/bin/xcodebuild (ca in R1), max 5 min"
t 300 xcodebuild -resolvePackageDependencies -scheme ggpkg > "$W/4.out" 2>&1; echo "rc=$?"; flt < "$W/4.out" | tail -6
echo "-- 5 swift package describe: instantanee ale proceselor la 45 s si 120 s, apoi se opreste (max 150 s)"
( t 150 swift package describe > "$W/5.out" 2>&1; echo "describe rc=$?" > "$W/5.rc" ) &
for s in 45 75; do sleep $s; echo "  [la ${s}s+] procese swift/hao:"; ps -axo pid=,ppid=,etime=,pcpu=,comm= | grep -i -E 'swift|hao|clang|ld$' | grep -v grep | cut -c1-150 | head -12; done
wait; cat "$W/5.rc"; flt < "$W/5.out" | tail -5
echo "-- 6 resturi dupa probe: procese swift/hao ramase"
pgrep -fl 'swift-package|swift-frontend|swift-build' || echo "niciunul"
echo "== SFARSIT; iesiri complete in $W"
REMOTE
echo "Raport: $LOG"

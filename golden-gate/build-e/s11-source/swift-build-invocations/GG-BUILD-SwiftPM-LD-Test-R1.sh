#!/bin/bash
# GG-BUILD-SWIFTPM-LD-TEST-R1 — testeaza ipoteza: ld-ul din Xcode-27.2 (prin HAO) se invarte, iar ld-ul CLT linkeaza. Doar compilari mici in ~/Developer/GG-Build-SwiftPM pe MacBook.
# Autocurățare: dupa fiecare pas si la final se opresc TOATE procesele care mentioneaza directorul de lucru (inclusiv swift-driver/clang/ld orfane) si se verifica CURAT.
set -u
MB="${GG_MBP91_SSH_TARGET:?Set GG_MBP91_SSH_TARGET to user@host}"; R="$HOME/Desktop/GG-Rapoarte-Toolchain"; mkdir -p "$R"
LOG="$R/Build-SwiftPM-LD-Test-R1-$(date +%Y%m%d-%H%M%S).txt"; exec > >(tee -a "$LOG") 2>&1
echo "-- parola MacBook (o data)"
ssh -o ConnectTimeout=10 -o ServerAliveInterval=30 -T $MB 'cat > /tmp/ggldtest.sh; bash /tmp/ggldtest.sh </dev/null; rm -f /tmp/ggldtest.sh' <<'REMOTE'
export PATH=/opt/local/bin:/opt/local/sbin:/usr/bin:/bin:/usr/sbin:/sbin
W="$HOME/Developer/GG-Build-SwiftPM/LD-$(date +%Y%m%d-%H%M%S)"; mkdir -p "$W"; cd "$W" || exit 1
DEV=/Applications/Xcode-27.2.app/Contents/Developer; TC=$DEV/Toolchains/XcodeDefault.xctoolchain/usr/bin; CLT=/Library/Developer/CommandLineTools/usr/bin/ld
export DEVELOPER_DIR=$DEV
t(){ perl -e 'my $s=shift; my $p=fork; if(!$p){setpgrp(0,0); exec @ARGV or exit 127} $SIG{ALRM}=sub{kill "KILL",-$p; exit 124}; alarm $s; waitpid $p,0; exit($?>>8)' "$@"; }
clean(){ pkill -9 -f "$W" 2>/dev/null; sleep 1; pgrep -fl "$W" >/dev/null 2>&1 && { echo "  ATENTIE: raman procese:"; pgrep -fl "$W"; } || echo "  curat"; }
step(){ n="$1"; to="$2"; shift 2; s=$(date +%s); t "$to" "$@" >"$W/$n.out" 2>&1; rc=$?; echo "[$n] rc=$rc ($(( $(date +%s)-s ))s)$([ $rc = 124 ] && echo ' TIMEOUT')"; grep -v -E '^(hao-swift-audit|GG_E_R4_ABI|GG_KEPLER|hao: unresolved import|hao\[.*Swift value survey)' "$W/$n.out" | tail -3 | cut -c1-220; clean; }
echo "== LD test $(date) load: $(uptime | sed 's/.*load/load/') dir=$W"
echo "-- 1 cele doua ld-uri"
for l in $TC/ld $CLT; do echo "$l"; echo "  sha256: $(shasum -a 256 "$l" | cut -c1-16)  $(file -b "$l" | cut -c1-60)"; done
echo "  ld Xcode -v: $(t 60 $TC/ld -v 2>&1 | head -1)"; echo "  ld CLT   -v: $(t 60 $CLT -v 2>&1 | head -1)"; clean
printf '#include <stdio.h>\nint main(void){puts("GG_LD_OK");return 0;}\n' > a.c
echo "-- 2 C trivial, x86_64, ld implicit (Xcode) max 120 s"; step 2-c-xcode-ld 120 $TC/clang -arch x86_64 a.c -o a_x
echo "-- 3 C trivial, x86_64, ld CLT, max 120 s";            step 3-c-clt-ld 120 $TC/clang -arch x86_64 --ld-path=$CLT a.c -o a_c
printf '// swift-tools-version:5.9\nimport PackageDescription\nlet package = Package(name: "m")\n' > Package.swift
MAPI=$(ls -d $DEV/Toolchains/XcodeDefault.xctoolchain/usr/lib/swift/pm/ManifestAPI 2>/dev/null)
echo "-- 4 manifest ca la SwiftPM (arm64, libPackageDescription), ld implicit (Xcode), max 240 s  [ManifestAPI=${MAPI:-LIPSA}]"
step 4-manifest-xcode-ld 240 $TC/swiftc -swift-version 5 -target arm64-apple-macosx14.0 -I "$MAPI" -L "$MAPI" -lPackageDescription Package.swift -o m_x
echo "-- 5 acelasi manifest cu ld CLT, max 240 s"
step 5-manifest-clt-ld 240 $TC/swiftc -swift-version 5 -target arm64-apple-macosx14.0 -I "$MAPI" -L "$MAPI" -lPackageDescription -ld-path=$CLT Package.swift -o m_c
echo "== SFARSIT"; clean; pgrep -fl "XcodeDefault.xctoolchain" | grep -E "swift-driver|/ld$|clang" || echo "nimic din toolchain-ul Xcode ramas"
echo "iesiri complete in $W"
REMOTE
echo "Raport: $LOG"

#!/bin/bash
# GG-BUILD-DIAG-SERVICIU-R1 — DOAR CITIRE pe MacBook (Build E): serviciul Swift Build Intel nativ, unealta "swift" din Xcode, resturi din Build C/D.
set -u
MB="${GG_MBP91_SSH_TARGET:?Set GG_MBP91_SSH_TARGET to user@host}"; R="$HOME/Desktop/GG-Rapoarte-Toolchain"; mkdir -p "$R"
LOG="$R/Build-Diag-Serviciu-R1-$(date +%Y%m%d-%H%M%S).txt"; exec > >(tee -a "$LOG") 2>&1
echo "-- parola MacBook (o data)"
ssh -o ConnectTimeout=10 -T $MB 'cat > /tmp/ggdiag-srv.sh; bash /tmp/ggdiag-srv.sh </dev/null; rm -f /tmp/ggdiag-srv.sh' <<'REMOTE'
export PATH=/opt/local/bin:/usr/bin:/bin:/usr/sbin:/sbin
t(){ perl -e 'alarm shift; exec @ARGV' "$@"; }
DEV=/Applications/Xcode-27.2.app/Contents/Developer; TC=$DEV/Toolchains/XcodeDefault.xctoolchain/usr/bin
echo "== Diag serviciu $(date) build=$(sw_vers -buildVersion)"
echo "-- 1 ~/Developer (ce a ajuns pe E)"; ls -la ~/Developer 2>&1 | head -20
echo "-- 2 GoldenGateToolchain si serviciul Intel nativ"
ls -ld ~/Developer/GoldenGateToolchain 2>&1; find ~/Developer/GoldenGateToolchain -maxdepth 7 -name SWBBuildServiceBundle 2>/dev/null | head -5 || true
ls -d ~/Desktop/GoldenGate-Xcode-SwiftBuild-Intel-* ~/Desktop/xcode 2>&1 | head -5
echo "-- 3 unealta swift in Xcode-27.2"
for f in swift swift-build swift-package swiftc swift-frontend swift-driver; do p=$TC/$f; if [ -e "$p" ]; then echo "EXISTA $f: $(file -b "$p" | cut -c1-90)"; else echo "LIPSA  $f"; fi; done
ls -l $DEV/usr/bin 2>/dev/null | grep -i swift | head
echo "-- 4 cum il gaseste xcrun"
echo "xcrun -f swift: $(DEVELOPER_DIR=$DEV t 60 xcrun -f swift 2>&1 | head -2 | tr '\n' ' ')"
echo "xcrun -f swift-package: $(DEVELOPER_DIR=$DEV t 60 xcrun -f swift-package 2>&1 | head -2 | tr '\n' ' ')"
echo "which swift: $(which swift) -> $(ls -l $(which swift) 2>&1 | cut -c1-140)"
echo "-- 5 SwiftPM CLT"
ls -l /Library/Developer/CommandLineTools/usr/bin/swift* 2>&1 | head -8
echo "-- 6 variabile de mediu relevante in login shell"
env | grep -E '^(DEVELOPER_DIR|SWB|XCB|TOOLCHAINS|SDKROOT)' || echo "(niciuna)"
echo "== SFARSIT"
REMOTE
echo "Raport: $LOG"

#!/bin/bash
# GG-BUILD-VALIDARE-E-R2 — ruleaza pe iMac; porneste pe MacBook (Build E) un job in fundal (nohup) si urmareste logul.
# Doar compilari in ~/Developer/GG-Build-Validare2/<ts> pe MacBook. Fara sudo, fara instalari, fara modificari de sistem.
# Daca inchizi Terminalul, jobul continua; rulat din nou, se ataseaza la jobul existent / la ultimul raport.
set -u
MB="${GG_MBP91_SSH_TARGET:?Set GG_MBP91_SSH_TARGET to user@host}"; R="$HOME/Desktop/GG-Rapoarte-Toolchain"; mkdir -p "$R"
LOG="$R/Build-Validare-E-R2-$(date +%Y%m%d-%H%M%S).txt"
CM="-o ControlMaster=auto -o ControlPath=/tmp/ggcm-build2-%r@%h -o ControlPersist=4h -o ConnectTimeout=10"
S(){ ssh $CM -T $MB "$@"; }
echo "-- parola MacBook (o data)"
S 'echo ok' >/dev/null || { echo "GG_BUILD_VALIDARE=FAIL ssh"; exit 1; }
if S 'pgrep -f "[g]gbuild2-job.sh" >/dev/null'; then echo "job deja pornit pe MacBook, ma atasez"; else
S 'cat > /tmp/ggbuild2-job.sh' <<'REMOTE'
#!/bin/bash
set -u
export PATH=/opt/local/bin:/opt/local/sbin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin
W="$HOME/Developer/GG-Build-Validare2/$(date +%Y%m%d-%H%M%S)"; mkdir -p "$W"; cd "$W" || exit 1
RES="$W/rezultate.txt"; : > "$RES"
# timeout care omoara tot grupul de procese (swift-frontend ramas orfan)
t(){ perl -e 'my $s=shift; my $p=fork; if(!$p){setpgrp(0,0); exec @ARGV or exit 127} $SIG{ALRM}=sub{kill "KILL",-$p; exit 124}; alarm $s; waitpid $p,0; exit($?>>8)' "$@"; }
P(){ echo "PASS $*"; echo "PASS $*" >> "$RES"; }; F(){ echo "FAIL $*"; echo "FAIL $*" >> "$RES"; }
I(){ echo "INFO $*"; echo "INFO $*" >> "$RES"; }
# chk nume timeout comanda...
chk(){ local n="$1" to="$2"; shift 2; local s=$(date +%s); t "$to" "$@" >"$W/out" 2>&1; local rc=$?; local d=$(( $(date +%s)-s ))
  if [ $rc -eq 0 ]; then P "$n (${d}s)"; else F "$n rc=$rc (${d}s) :: $(head -c 400 "$W/out" | tr '\n' ' ')"; fi; return $rc; }
echo "== Build-Validare E R2 $(date) host=$(sysctl -n hw.model) $(sw_vers -productVersion) $(sw_vers -buildVersion) dir=$W"
echo "xcode-select: $(xcode-select -p 2>&1)"
echo "swiftc: $(t 600 swiftc --version 2>&1 | tr '\n' ' ')"

# ---------- surse de test ----------
cat > a.c <<'E'
#include <stdio.h>
int main(void){ puts("GG_C_OK"); return 0; }
E
cat > b.cpp <<'E'
#include <iostream>
#include <optional>
int main(){ std::optional<int> v=17; std::cout<<"GG_CPP17_OK "<<*v<<"\n"; }
E
cat > c.m <<'E'
#import <Foundation/Foundation.h>
int main(void){ @autoreleasepool { NSLog(@"GG_OBJC_OK %@", [NSProcessInfo processInfo].processName); } return 0; }
E
cat > d.swift <<'E'
import Foundation
print("GG_SWIFT_FOUNDATION_OK", ProcessInfo.processInfo.processName, Date().timeIntervalSince1970 > 0)
E
cat > e.swift <<'E'
import AppKit
final class D: NSObject, NSApplicationDelegate { func applicationDidFinishLaunching(_ n: Notification) { NSApp.terminate(nil) } }
let app = NSApplication.shared
let d = D(); app.delegate = d
print("GG_APPKIT_COMPILED")
if CommandLine.arguments.contains("--run") { app.run() }
E
cat > f.swift <<'E'
import Foundation
actor Counter { var n = 0; func inc() { n += 1 } ; func get() -> Int { n } }
@main struct M { static func main() async {
  let c = Counter()
  await withTaskGroup(of: Void.self) { g in for _ in 0..<50 { g.addTask { await c.inc() } } }
  print("GG_CONCURRENCY_OK", await c.get()) } }
E
mkdir -p Pkg/Sources/ggpkg
cat > Pkg/Package.swift <<'E'
// swift-tools-version:5.9
import PackageDescription
let package = Package(name: "ggpkg", targets: [ .executableTarget(name: "ggpkg") ])
E
cat > Pkg/Sources/ggpkg/main.swift <<'E'
import Foundation
print("GG_PKG_OK")
E

export DEVELOPER_DIR=/Applications/Xcode-27.2.app/Contents/Developer
[ -d "$DEVELOPER_DIR" ] || export DEVELOPER_DIR="$HOME/Library/Application Support/GoldenGate/Xcode-Locations/v1-d82da1eaba5f8a885a4a/Xcode.app/Contents/Developer"
echo "DEVELOPER_DIR=$DEVELOPER_DIR"
echo "xcodebuild: $(t 600 xcodebuild -version 2>&1 | tr '\n' ' ')"
t 300 xcodebuild -checkFirstLaunchStatus >/dev/null 2>&1; echo "checkFirstLaunchStatus rc=$? (0=OK)"
# ---------- 4. xcodebuild ----------
echo "-- xcodebuild (pachet Swift, destinatie My Mac cu arhitecturi explicite)"
( cd Pkg
  chk "xcodebuild -list" 900 xcodebuild -list
  chk "xcodebuild [intel]" 3600 xcodebuild -scheme ggpkg -destination 'platform=macOS,arch=x86_64' -derivedDataPath DD-intel build
  chk "xcodebuild [arm64]" 3600 xcodebuild -scheme ggpkg -destination 'platform=macOS,arch=arm64' -derivedDataPath DD-arm64 build
  chk "xcodebuild [universal ARCHS explicit]" 3600 xcodebuild -scheme ggpkg -destination 'platform=macOS' -derivedDataPath DD-uni ARCHS="x86_64 arm64" ONLY_ACTIVE_ARCH=NO build
  chk "xcodebuild generic/platform=macOS (referinta: cod 70 in Build C)" 3600 xcodebuild -scheme ggpkg -destination 'generic/platform=macOS' -derivedDataPath DD-gen build
)
echo; echo "===== REZUMAT ====="; cat "$RES"
echo "FAIL=$(grep -c '^FAIL' "$RES") PASS=$(grep -c '^PASS' "$RES")"
echo "Director lucru pe MacBook: $W"
echo "GG_BUILD_DONE"
REMOTE
S 'nohup bash /tmp/ggbuild2-job.sh >/tmp/ggbuild2.log 2>&1 </dev/null & echo "job pornit in fundal pe MacBook (log /tmp/ggbuild2.log)"'
fi
exec > >(tee -a "$LOG") 2>&1
N=1
while :; do
  OUT=$(S "tail -n +$N /tmp/ggbuild2.log 2>/dev/null; echo @@LINES:\$(wc -l < /tmp/ggbuild2.log 2>/dev/null)") || { echo "(ssh intrerupt; reruleaza comanda ca sa te ataseze)"; sleep 20; continue; }
  CNT=$(printf '%s\n' "$OUT" | sed -n 's/^@@LINES://p' | tail -1)
  printf '%s\n' "$OUT" | grep -v '^@@LINES:'
  [ -n "$CNT" ] && N=$((CNT+1))
  printf '%s\n' "$OUT" | grep -q '^GG_BUILD_DONE' && break
  sleep 20
done
echo "Raport: $LOG"

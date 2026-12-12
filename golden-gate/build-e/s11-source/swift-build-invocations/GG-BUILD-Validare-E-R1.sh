#!/bin/bash
# GG-BUILD-VALIDARE-E-R1 — ruleaza pe iMac; porneste pe MacBook (Build E) un job in fundal (nohup) si urmareste logul.
# Doar compilari in ~/Developer/GG-Build-Validare/<ts> pe MacBook. Fara sudo, fara instalari, fara modificari de sistem.
# Daca inchizi Terminalul, jobul continua; rulat din nou, se ataseaza la jobul existent / la ultimul raport.
set -u
MB="${GG_MBP91_SSH_TARGET:?Set GG_MBP91_SSH_TARGET to user@host}"; R="$HOME/Desktop/GG-Rapoarte-Toolchain"; mkdir -p "$R"
LOG="$R/Build-Validare-E-R1-$(date +%Y%m%d-%H%M%S).txt"
CM="-o ControlMaster=auto -o ControlPath=/tmp/ggcm-build-%r@%h -o ControlPersist=4h -o ConnectTimeout=10"
S(){ ssh $CM -T $MB "$@"; }
echo "-- parola MacBook (o data)"
S 'echo ok' >/dev/null || { echo "GG_BUILD_VALIDARE=FAIL ssh"; exit 1; }
if S 'pgrep -f "[g]gbuild-job.sh" >/dev/null'; then echo "job deja pornit pe MacBook, ma atasez"; else
S 'cat > /tmp/ggbuild-job.sh' <<'REMOTE'
#!/bin/bash
set -u
export PATH=/opt/local/bin:/opt/local/sbin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin
W="$HOME/Developer/GG-Build-Validare/$(date +%Y%m%d-%H%M%S)"; mkdir -p "$W"; cd "$W" || exit 1
RES="$W/rezultate.txt"; : > "$RES"
# timeout care omoara tot grupul de procese (swift-frontend ramas orfan)
t(){ perl -e 'my $s=shift; my $p=fork; if(!$p){setpgrp(0,0); exec @ARGV or exit 127} $SIG{ALRM}=sub{kill "KILL",-$p; exit 124}; alarm $s; waitpid $p,0; exit($?>>8)' "$@"; }
P(){ echo "PASS $*"; echo "PASS $*" >> "$RES"; }; F(){ echo "FAIL $*"; echo "FAIL $*" >> "$RES"; }
I(){ echo "INFO $*"; echo "INFO $*" >> "$RES"; }
# chk nume timeout comanda...
chk(){ local n="$1" to="$2"; shift 2; local s=$(date +%s); t "$to" "$@" >"$W/out" 2>&1; local rc=$?; local d=$(( $(date +%s)-s ))
  if [ $rc -eq 0 ]; then P "$n (${d}s)"; else F "$n rc=$rc (${d}s) :: $(head -c 400 "$W/out" | tr '\n' ' ')"; fi; return $rc; }
echo "== Build-Validare E R1 $(date) host=$(sysctl -n hw.model) $(sw_vers -productVersion) $(sw_vers -buildVersion) dir=$W"
echo "xcode-select: $(xcode-select -p 2>&1)"
echo "swiftc: $(t 600 swiftc --version 2>&1 | tr '\n' ' ')"
echo "xcodebuild: $(t 600 xcodebuild -version 2>&1 | tr '\n' ' ')"
t 300 xcodebuild -checkFirstLaunchStatus >/dev/null 2>&1; echo "checkFirstLaunchStatus rc=$? (0=OK)"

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

# ---------- 1. Matricea 5 familii x 3 arhitecturi (cele rapide intai, Swift la urma) ----------
archflags(){ case "$1" in intel) echo "-arch x86_64";; arm64) echo "-arch arm64";; uni) echo "-arch x86_64 -arch arm64";; esac; }
swtarget(){ case "$1" in intel) echo "x86_64-apple-macosx14.0";; arm64) echo "arm64-apple-macosx14.0";; esac; }
run_ok(){ # numele binarului, arhitectura: Intel/universal se executa; arm64 se incearca (informativ)
  local n="$1" a="$2"; shift 2; local arch; arch=$(lipo -archs "$n" 2>&1 | head -1)
  if [ "$a" = arm64 ]; then if t 120 "./$n" >"$W/out" 2>&1; then I "exec $n arm64 (prin HAO) OK"; else I "exec $n arm64 nu ruleaza (rc=$?): $(head -c 120 "$W/out" | tr '\n' ' ')"; fi
  else chk "exec $n [$a]" 120 "./$n"; fi
  echo "   arhitecturi $n: $arch"; }
for a in intel arm64 uni; do
  chk "C [$a]" 600 clang $(archflags $a) a.c -o c_$a && { lipo -archs c_$a; run_ok c_$a $a; }
  chk "C++17 [$a]" 900 clang++ -std=c++17 $(archflags $a) b.cpp -o cpp_$a && { lipo -archs cpp_$a; run_ok cpp_$a $a; }
  chk "ObjC/Foundation [$a]" 900 clang $(archflags $a) -fobjc-arc c.m -framework Foundation -o objc_$a && { lipo -archs objc_$a; run_ok objc_$a $a; }
done

# ---------- 2. Swift compiler (separat; prima rulare = cache AOT rece, a doua = cald) ----------
echo "-- Swift compiler"
for a in intel; do
  chk "swiftc Foundation [$a] rulare 1 (cache rece)" 3000 swiftc -target $(swtarget $a) d.swift -o sw_$a && { run_ok sw_$a $a; }
  chk "swiftc Foundation [$a] rulare 2 (cache cald)" 1800 swiftc -target $(swtarget $a) d.swift -o sw2_$a
done
chk "swiftc Foundation [arm64]" 3000 swiftc -target $(swtarget arm64) d.swift -o sw_arm64 && { lipo -archs sw_arm64; run_ok sw_arm64 arm64; }
chk "swiftc Foundation [uni]" 3000 sh -c 'swiftc -target x86_64-apple-macosx14.0 d.swift -o sw_u1 && swiftc -target arm64-apple-macosx14.0 d.swift -o sw_u2 && lipo -create sw_u1 sw_u2 -output sw_uni' && { lipo -archs sw_uni; run_ok sw_uni uni; }

echo "-- Swift Concurrency / ABI HAO"
chk "swiftc Concurrency [intel]" 3000 swiftc -parse-as-library -target x86_64-apple-macosx14.0 f.swift -o conc_intel && chk "exec Concurrency [intel]" 120 ./conc_intel
cat "$W/out" 2>/dev/null | head -3

echo "-- AppKit app (compilare; fara lansare)"
for a in intel arm64; do
  chk "AppKit Swift [$a]" 3000 swiftc -target $(swtarget $a) e.swift -o appkit_$a -framework AppKit && lipo -archs appkit_$a
done
chk "AppKit Swift [uni]" 3000 sh -c 'lipo -create appkit_intel appkit_arm64 -output appkit_uni' && lipo -archs appkit_uni
# bundle .app + semnatura
mkdir -p GG.app/Contents/MacOS; cp appkit_uni GG.app/Contents/MacOS/GG
printf '<?xml version="1.0" encoding="UTF-8"?><plist version="1.0"><dict><key>CFBundleExecutable</key><string>GG</string><key>CFBundleIdentifier</key><string>ro.goldengate.test.appkit</string><key>CFBundlePackageType</key><string>APPL</string></dict></plist>\n' > GG.app/Contents/Info.plist
chk "codesign AppKit .app" 120 codesign --force --sign - GG.app

# ---------- 3. Swift Build / SwiftPM ----------
echo "-- Swift Build (SwiftPM)"
echo "swift build --version: $(t 600 swift build --version 2>&1 | head -2 | tr '\n' ' ')"
( cd Pkg
  chk "swift build [intel]" 3000 swift build --arch x86_64 && chk "exec pkg [intel]" 60 "$(swift build --arch x86_64 --show-bin-path 2>/dev/null)/ggpkg"
  chk "swift build -c release [uni x86_64+arm64]" 3600 swift build -c release --arch x86_64 --arch arm64
  chk "swift build --build-system swiftbuild [intel]" 3000 swift build --build-system swiftbuild --arch x86_64
)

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
S 'nohup bash /tmp/ggbuild-job.sh >/tmp/ggbuild.log 2>&1 </dev/null & echo "job pornit in fundal pe MacBook (log /tmp/ggbuild.log)"'
fi
exec > >(tee -a "$LOG") 2>&1
N=1
while :; do
  OUT=$(S "tail -n +$N /tmp/ggbuild.log 2>/dev/null; echo @@LINES:\$(wc -l < /tmp/ggbuild.log 2>/dev/null)") || { echo "(ssh intrerupt; reruleaza comanda ca sa te ataseze)"; sleep 20; continue; }
  CNT=$(printf '%s\n' "$OUT" | sed -n 's/^@@LINES://p' | tail -1)
  printf '%s\n' "$OUT" | grep -v '^@@LINES:'
  [ -n "$CNT" ] && N=$((CNT+1))
  printf '%s\n' "$OUT" | grep -q '^GG_BUILD_DONE' && break
  sleep 20
done
echo "Raport: $LOG"

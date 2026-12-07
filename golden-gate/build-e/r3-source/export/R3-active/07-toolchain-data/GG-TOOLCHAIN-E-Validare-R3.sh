#!/bin/bash
# GG-TOOLCHAIN-E-VALIDARE-R3 — ruleaza pe iMac; validarea se executa pe MacBook (pornit pe snapshotul 5B8CB9B7). Fara sudo, fara instalari,
# fara scriere in System/Data in afara de /tmp. Matricea: PATH, MacPorts, Python, xcrun, Clang, SDK, LTO, Swift, Xcode CLI, shim-uri, make/patch/rsync.
set -u
MB=gg-user@192.0.2.10; R="$HOME/Desktop/GG-Rapoarte-Toolchain"; mkdir -p "$R"
LOG="$R/Validare-E-R3-$(date +%Y%m%d-%H%M%S).txt"; exec > >(tee -a "$LOG") 2>&1
echo "-- parola MacBook (o data)"
ssh -o ConnectTimeout=10 -T $MB 'cat > /tmp/ggval-r3.sh; bash /tmp/ggval-r3.sh </dev/null; rm -f /tmp/ggval-r3.sh' <<'REMOTE'
set -u
W=$(mktemp -d /tmp/gg-val.XXXXXX); cd "$W" || exit 1
t(){ perl -e 'alarm shift; exec @ARGV' "$@"; }
P(){ echo "PASS $*"; }; F(){ echo "FAIL $*"; }
chk(){ local n="$1"; shift; if "$@" >"$W/out" 2>&1; then P "$n"; else F "$n :: $(head -c 300 "$W/out" | tr '\n' ' ')"; fi; }
{
echo "== Validare E R1 $(date)"; sw_vers | tr '\n' ' '; echo; echo "model=$(sysctl -n hw.model) build=$(sysctl -n kern.osversion) mount=$(mount | grep ' / ')"
echo "-- 1 PATH shell de login (make/patch/rsync/port/python3)"
/bin/zsh -lic 'echo PATH=$PATH; for c in make gmake patch rsync port python3 clang swiftc xcrun; do printf "%-8s %s\n" $c "$(command -v $c || echo LIPSA)"; done' 2>&1 | tail -14
echo "-- 1 MacPorts"
chk "port version" t 60 /opt/local/bin/port version; cat "$W/out" | head -2
echo "active ports: $(t 120 /opt/local/bin/port -q installed active 2>/dev/null | wc -l | tr -d ' ') (asteptat 173)"
echo "port dep/bibl: $(t 120 /opt/local/bin/port -q installed inactive 2>/dev/null | wc -l | tr -d ' ') inactive"
chk "python3.14" t 30 /opt/local/bin/python3.14 -c 'import ssl,sqlite3,ctypes,zlib,json,sys;print(sys.version.split()[0],ssl.OPENSSL_VERSION)'; head -1 "$W/out"
echo "macports user: $(dscl . -read /Users/macports UniqueID 2>&1 | head -1)"
echo "-- 2 xcode-select / xcrun / SDK"
echo "xcode-select -p: $(xcode-select -p 2>&1)"
chk "xcrun clang" t 120 xcrun --find clang; head -1 "$W/out"
chk "SDK" t 120 xcrun --show-sdk-version; head -1 "$W/out"; echo "sdk path: $(t 60 xcrun --show-sdk-path 2>&1)"
echo "clang: $(t 60 clang --version 2>&1 | head -2 | tr '\n' ' ')"
echo "ld: $(t 60 xcrun ld -v 2>&1 | head -1)"
echo "target: $(t 60 clang -dumpmachine 2>&1)"
echo "-- 3 C/C++ Intel / arm64 / universal"
printf '#include <stdio.h>\nint main(){puts("GG_C_OK");return 0;}\n' > a.c
printf '#include <iostream>\n#include <optional>\nint main(){std::optional<int>o=1;std::cout<<"GG_CPP_OK\\n";}\n' > b.cpp
chk "C x86_64" t 180 clang -arch x86_64 a.c -o a64; lipo -archs a64 2>&1 | head -1; chk "exec x86_64" ./a64
chk "C arm64" t 180 clang -arch arm64 a.c -o aarm; lipo -archs aarm 2>&1 | head -1
chk "C universal" t 180 clang -arch x86_64 -arch arm64 a.c -o au; lipo -archs au 2>&1 | head -1; chk "exec universal" ./au
chk "C++17" t 240 clang++ -std=c++17 b.cpp -o b; chk "exec C++17" ./b
echo "-- 4 LTO"
chk "LTO build" t 240 clang -O2 -flto -arch x86_64 a.c -o alto; chk "exec LTO" ./alto; (t 60 clang -O2 -flto -c a.c -o a.o && file a.o | head -1) 2>&1
echo "-- 5 Swift"
printf 'print("GG_SWIFT_OK")\n' > s.swift
echo "swiftc: $(t 60 swiftc --version 2>&1 | head -1)"
chk "swiftc x86_64" t 300 swiftc -target x86_64-apple-macosx14.0 s.swift -o s; chk "exec swift" ./s
echo "-- 6 Xcode CLI / First Launch"
echo "xcodebuild -version: $(t 120 xcodebuild -version 2>&1 | head -3 | tr '\n' ' ')"
t 120 xcodebuild -checkFirstLaunchStatus >/dev/null 2>&1; echo "checkFirstLaunchStatus rc=$? (0=OK, 69=lipsesc pachete)"
for p in CoreTypes MobileDevice MobileDeviceDevelopment XcodeSystemResources; do echo "pkg $p: $(pkgutil --pkgs 2>/dev/null | grep -i "$p" | head -2 | tr '\n' ' ')"; done
echo "CoreSimulator: $(pkgutil --pkgs 2>/dev/null | grep -i CoreSim | head -2 | tr '\n' ' ')"
echo "-- 7 HAO si xcrun pe Intel (arhitecturi, traducere toolchain)"
file /usr/bin/xcrun /usr/bin/clang /usr/bin/make 2>&1 | head -4
lipo -archs /Library/Developer/CommandLineTools/usr/lib/libxcrun.dylib 2>&1 | head -1
lipo -archs /Library/Developer/CommandLineTools/usr/bin/clang 2>&1 | head -1
ls -la /usr/lib/hao/toolchain-translation.json /usr/lib/hao/*.json 2>&1 | head -5
echo "xcrun direct: $(t 60 /usr/bin/xcrun --find clang 2>&1 | head -c 300)"
echo "hao xcrun:    $(t 120 /usr/libexec/hao -- /usr/bin/xcrun --find clang 2>&1 | head -c 300)"
echo "hao CLT clang: $(t 120 /usr/libexec/hao -- /Library/Developer/CommandLineTools/usr/bin/clang --version 2>&1 | head -2 | tr '\n' ' ')"
echo "GoldenGateStart (cai incorporate):"; /usr/bin/grep -a -oE '[A-Za-z0-9_./ -]*(v1-[0-9a-f]{20}|Xcode-Locations|libexec/hao|prepare\.py|DEVELOPER_DIR)[A-Za-z0-9_./ -]*' /Applications/Xcode.app/Contents/MacOS/GoldenGateStart | sort -u | head -15
echo "-- LaunchDaemons noi"; for l in org.macports.rsyncd org.macports.smartd org.freedesktop.dbus-system; do echo "$l: $(launchctl print system/$l 2>&1 | head -1)"; done
echo "== SFARSIT"

echo "-- 8 HAO instalat si snapshotul de pornire"
echo "libhao: $(shasum -a 256 /usr/lib/hao/libhao.dylib | cut -c1-16) (asteptat b480a2081e35...)"
echo "bless/snapshot: $(mount | grep ' / ' | head -1)"; diskutil apfs listSnapshots / 2>/dev/null | grep -B1 -A3 'Sealed\|Current' | head -0
echo "-- 9 shim-uri xcrun prin HAO (ar/actool/xcrun, pe E)"
printf 'int f(void){return 1;}\n' > f.c; clang -arch x86_64 -c f.c -o f.o 2>/dev/null
chk "ar rcs+t" bash -c 'cd "$0" && /usr/bin/ar rcs t.a f.o && /usr/bin/ar t t.a | grep -q f.o' "$W"
chk "ranlib" t 60 /usr/bin/ranlib "$W/t.a"
chk "lipo -info" t 60 /usr/bin/lipo -info "$W/t.a"
chk "nm" t 60 /usr/bin/nm "$W/f.o"
chk "strip" t 60 /usr/bin/strip -S -o "$W/f.s.o" "$W/f.o"
chk "actool --version" t 60 /usr/bin/actool --version; head -2 "$W/out" | tr '\n' ' '; echo
chk "xcrun --find ar" t 60 /usr/bin/xcrun --find ar; head -1 "$W/out"
echo "-- 10 python3 CLT (UNPROVEN: regula de securitate HAO la posix_spawn, neschimbata)"
t 60 /usr/bin/python3 --version 2>&1 | head -2; echo "rc python3 CLT=$?"
echo "-- 11 make / patch / rsync / SDK 27.x (necesare pentru menu-bar-compile)"
for c in make patch rsync; do chk "$c" t 60 "$c" --version; head -1 "$W/out"; done
echo "SDK version: $(t 60 xcrun --show-sdk-version 2>&1)  (asteptat 27.x)"
echo "== SFARSIT"
} 2>&1
rm -rf "$W"
REMOTE
echo "rc=$?  jurnal: $LOG"; echo "GG_VALIDARE_R3_TERMINAT"

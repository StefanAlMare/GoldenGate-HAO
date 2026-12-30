#!/bin/bash
# Golden Gate, MBP91 INSTALLER: ce poate compila un Mac cu Golden. C, C++, Objective-C, Swift, SwiftUI, Metal, ARM, pachete Swift, proiect Xcode, kext, MacPorts.
#   bash GG-COMPILARE-PROBA.command IP utilizator
# Fara sudo. Lucreaza numai intr-un folder temporar din /private/tmp al calculatorului probat si il sterge la sfarsit. Nu instaleaza nimic.
set -u; export PATH=/usr/bin:/bin:/usr/sbin:/sbin
IP="${1:-}"; WHO="${2:-}"
case "$IP" in ''|-*|*[!0-9A-Za-z.:_-]*) echo "OPRIT: IP-ul nu este bun."; exit 1 ;; esac
case "$WHO" in ''|-*|*[!0-9A-Za-z._-]*) echo "OPRIT: numele nu este bun."; exit 1 ;; esac
P="$(cd "$(dirname "$0")" && pwd)"; mkdir -p "$P/rapoarte"; R="$P/rapoarte/compilare-$(date +%Y%m%d-%H%M%S).txt"
IFS= read -r -d '' CIT <<'CIT_END'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
TO() { perl -e '$t=shift; $p=fork; if(!$p){setpgrp(0,0); exec @ARGV; exit 127} $SIG{ALRM}=sub{kill -9,$p; exit 124}; alarm $t; waitpid $p,0; exit(($?&127)?128+($?&127):$?>>8)' "$@"; }
gg() {
T=$(mktemp -d /private/tmp/gg-pc.XXXXXX) || exit 1; trap 'cd /; rm -r "$T"' EXIT; cd "$T" || exit 1; touch .v; F=0; N=0
p() { echo "[$(date +%H:%M:%S)] $*"; }
t() { local n=$1 l=$2 s e; shift 2; N=$((N+1)); s=$(date +%s); TO "$l" "$@" >"$T/o" 2>&1; e=$?
  if [ $e = 0 ]; then p "BUN   $n ($(($(date +%s)-s)) s)"; else p "PICAT $n (cod $e, $(($(date +%s)-s)) s)"; F=$((F+1)); { grep -vE '^$|hao-swift-audit' "$T/o" | grep -iE 'error|fatal|unable|cannot|missing' | head -12; echo ...; grep -vE '^$|hao-swift-audit' "$T/o" | tail -8; } | cut -c1-400 | sed 's/^/        /'; return 1; fi; }
rasp() { local n=$1 w=$2; shift 2; t "$n" 90 "$@" || return 1; grep -q "$w" "$T/o" || { p "PICAT $n: raspuns gresit: $(grep -v hao "$T/o" | head -2 | cut -c1-200)"; F=$((F+1)); return 1; }; }
sw_vers -buildVersion; sysctl -n hw.model; xcodebuild -version 2>/dev/null; xcrun --show-sdk-version 2>/dev/null; shasum -a 256 /usr/lib/hao/libhao.dylib 2>/dev/null | cut -c1-16
SDK=$(xcrun --sdk macosx --show-sdk-path 2>/dev/null); M=x86_64-apple-macos13
cat > a.c <<'E'
#include <stdio.h>
int main(void){puts("C_OK");return 0;}
E
cat > a.cpp <<'E'
#include <iostream>
#include <vector>
#include <map>
#include <thread>
#include <stdexcept>
#include <algorithm>
int main(){std::vector<int> v{3,1,2};std::sort(v.begin(),v.end());std::map<int,int> m;for(int x:v)m[x]=x*x;int s=0;std::thread h([&]{for(auto&[k,x]:m)s+=x;});h.join();try{throw std::runtime_error("e");}catch(const std::exception&){if(s==14)std::cout<<"CPP_OK\n";}}
E
cat > a.m <<'E'
#import <Foundation/Foundation.h>
#import <AppKit/AppKit.h>
int main(void){@autoreleasepool{NSArray*a=@[@2,@1];a=[a sortedArrayUsingSelector:@selector(compare:)];__block int s=0;[a enumerateObjectsUsingBlock:^(NSNumber*n,NSUInteger i,BOOL*st){s=s*10+n.intValue;}];if(s==12&&[NSColor redColor])puts("OBJC_OK");}return 0;}
E
cat > main.swift <<'E'
import Foundation
struct P: Codable, Equatable { var a: Int; var b: [String] }
actor Suma { var s = 0; func plus(_ x: Int) { s += x }; func cat() -> Int { s } }
let q = P(a: 7, b: ["x", "y"])
let d = try JSONDecoder().decode(P.self, from: try JSONEncoder().encode(q))
let s = Suma()
await withTaskGroup(of: Void.self) { g in for i in 1...10 { g.addTask { await s.plus(i) } } }
let r = await s.cat()
print(d == q && r == 55 ? "SWIFT_OK" : "SWIFT_GRESIT")
E
cat > ui.swift <<'E'
import SwiftUI
struct V: View { @State var n = 0; var body: some View { VStack { Text("Golden \(n)"); Button("+") { n += 1 } }.padding() } }
@main struct A { @MainActor static func main() { let r = ImageRenderer(content: V()); print(r.nsImage != nil ? "SWIFTUI_OK" : "SWIFTUI_GRESIT") } }
E
cat > k.metal <<'E'
#include <metal_stdlib>
using namespace metal;
kernel void dublu(device float *a [[buffer(0)]], uint i [[thread_position_in_grid]]) { a[i] = a[i] * 2.0f; }
E
cat > mt.swift <<'E'
import Metal
import Foundation
guard let d = MTLCreateSystemDefaultDevice(), let q = d.makeCommandQueue() else { print("FARA_METAL"); exit(1) }
let src = try String(contentsOfFile: "k.metal", encoding: .utf8)
let lib = CommandLine.arguments.count > 1 ? try d.makeLibrary(URL: URL(fileURLWithPath: CommandLine.arguments[1])) : try d.makeLibrary(source: src, options: nil)
let ps = try d.makeComputePipelineState(function: lib.makeFunction(name: "dublu")!)
let b = d.makeBuffer(bytes: [Float](repeating: 3, count: 64), length: 256, options: .storageModeShared)!
let c = q.makeCommandBuffer()!; let e = c.makeComputeCommandEncoder()!
e.setComputePipelineState(ps); e.setBuffer(b, offset: 0, index: 0)
e.dispatchThreads(MTLSize(width: 64, height: 1, depth: 1), threadsPerThreadgroup: MTLSize(width: 16, height: 1, depth: 1)); e.endEncoding(); c.commit(); c.waitUntilCompleted()
let f = b.contents().bindMemory(to: Float.self, capacity: 64)
print((0..<64).allSatisfy { f[$0] == 6 } ? "METAL_OK \(d.name)" : "METAL_GRESIT")
E
p "== compilatoare"
t "C" 600 clang a.c -o c1 && rasp "  programul C" C_OK ./c1
t "C optimizat, x86_64 si arm64 in acelasi fisier" 600 clang -O3 -flto -arch x86_64 -arch arm64 a.c -o c2 && rasp "  felia arm64 exista" arm64 lipo -info c2 && rasp "  programul" C_OK ./c2
t "C++ cu biblioteca standard" 900 clang++ -std=c++20 -O2 a.cpp -o p1 && rasp "  programul C++" CPP_OK ./p1
t "Objective-C cu AppKit" 900 clang -fobjc-arc -fmodules a.m -framework AppKit -o m1 && rasp "  programul Objective-C" OBJC_OK ./m1
t "Swift, concurenta si Codable" 1500 swiftc -swift-version 5 -target $M main.swift -o s1 && rasp "  programul Swift" SWIFT_OK ./s1
t "Swift optimizat" 1500 swiftc -O -swift-version 5 -target $M main.swift -o s2 && rasp "  programul optimizat" SWIFT_OK ./s2
t "Swift pentru arm64" 1500 swiftc -swift-version 5 -target arm64-apple-macos13 main.swift -o s3
t "SwiftUI" 1500 swiftc -parse-as-library -target $M ui.swift -o u1 && rasp "  programul SwiftUI" SWIFTUI_OK ./u1
p "== Metal"
t "programul Metal" 1500 swiftc -target $M mt.swift -o g1 && rasp "  shader compilat la rulare" METAL_OK ./g1
if TO 200 xcrun metal --version >"$T/o" 2>&1; then t "shader compilat cu Xcode" 600 xcrun metal -target air64-apple-macos13 k.metal -o k.metallib && rasp "  shaderul din Xcode ruleaza" METAL_OK ./g1 "$T/k.metallib"
else p "NEPROBAT shader compilat cu Xcode: componenta Metal Toolchain nu este instalata: $(grep -i -m1 metal "$T/o" | cut -c1-200)"; fi
p "== pachete Swift"
mkdir -p pk/Sources/ggp pk/Sources/CC/include pk/Sources/OO/include pk/Tests/ggpTests
echo 'int cc(int);' > pk/Sources/CC/include/cc.h; printf '#include "cc.h"\n#include <vector>\nextern "C" int cc_v(int n){std::vector<int> v(n,1);int s=0;for(int x:v)s+=x;return s;}\n' > pk/Sources/CC/v.cpp; printf '#include "cc.h"\nint cc_v(int);\nint cc(int n){return cc_v(n);}\n' > pk/Sources/CC/c.c
printf '#import <Foundation/Foundation.h>\n@interface OO : NSObject\n+ (NSString *)nume;\n@end\n' > pk/Sources/OO/include/OO.h; printf '#import "OO.h"\n@implementation OO\n+ (NSString *)nume { return @"oo"; }\n@end\n' > pk/Sources/OO/OO.m
printf 'import CC\nimport OO\nprint(cc(5) == 5 && OO.nume() == "oo" ? "PACHET_OK" : "PACHET_GRESIT")\n' > pk/Sources/ggp/main.swift
printf 'import XCTest\nimport CC\nfinal class T: XCTestCase { func testCC() { XCTAssertEqual(cc(3), 3) } }\n' > pk/Tests/ggpTests/T.swift
printf '// swift-tools-version:5.5\nimport PackageDescription\nlet package = Package(name: "ggp", targets: [.target(name: "CC"), .target(name: "OO"), .executableTarget(name: "ggp", dependencies: ["CC", "OO"]), .testTarget(name: "ggpTests", dependencies: ["CC"])])\n' > pk/Package.swift
cd pk
t "swift build (C, C++, Objective-C, Swift)" 1800 swift build && rasp "  programul din pachet" PACHET_OK .build/debug/ggp
t "swift test" 1800 swift test
t "xcodebuild pe acelasi pachet" 1800 xcodebuild -scheme ggp -configuration Debug -destination 'platform=macOS,arch=x86_64' -derivedDataPath "$T/dd" build && rasp "  programul din xcodebuild" PACHET_OK "$T/dd/Build/Products/Debug/ggp"
cd "$T"
p "== proiect Xcode"
mkdir -p ap/G.xcodeproj ap/G/Assets.xcassets/AccentColor.colorset
echo '{"info":{"author":"xcode","version":1}}' > ap/G/Assets.xcassets/Contents.json; echo '{"colors":[{"idiom":"universal"}],"info":{"author":"xcode","version":1}}' > ap/G/Assets.xcassets/AccentColor.colorset/Contents.json
printf 'import SwiftUI\n@main struct G: App { init() { if CommandLine.arguments.contains("--proba") { print("APLICATIE_OK"); exit(0) } }; var body: some Scene { WindowGroup { Text("Golden") } } }\n' > ap/G/G.swift
cat > ap/G.xcodeproj/project.pbxproj <<'E'
// !$*UTF8*$!
{ archiveVersion = 1; classes = {}; objectVersion = 77; objects = {
A00000000000000000000001 = {isa = PBXProject; attributes = {}; buildConfigurationList = A00000000000000000000002; compatibilityVersion = "Xcode 16.0"; developmentRegion = en; hasScannedForEncodings = 0; knownRegions = (en, Base); mainGroup = A00000000000000000000005; productRefGroup = A00000000000000000000006; projectDirPath = ""; projectRoot = ""; targets = (A00000000000000000000009); };
A00000000000000000000002 = {isa = XCConfigurationList; buildConfigurations = (A00000000000000000000003); defaultConfigurationIsVisible = 0; defaultConfigurationName = Release; };
A00000000000000000000003 = {isa = XCBuildConfiguration; buildSettings = {SDKROOT = macosx; MACOSX_DEPLOYMENT_TARGET = 13.0; SWIFT_VERSION = 5.0; }; name = Release; };
A00000000000000000000005 = {isa = PBXGroup; children = (A00000000000000000000007, A00000000000000000000006); sourceTree = "<group>"; };
A00000000000000000000006 = {isa = PBXGroup; children = (A00000000000000000000008); name = Products; sourceTree = "<group>"; };
A00000000000000000000007 = {isa = PBXFileSystemSynchronizedRootGroup; path = G; sourceTree = "<group>"; };
A00000000000000000000008 = {isa = PBXFileReference; explicitFileType = wrapper.application; includeInIndex = 0; path = G.app; sourceTree = BUILT_PRODUCTS_DIR; };
A00000000000000000000009 = {isa = PBXNativeTarget; buildConfigurationList = A0000000000000000000000A; buildPhases = (A0000000000000000000000C, A0000000000000000000000D, A0000000000000000000000E); buildRules = (); dependencies = (); fileSystemSynchronizedGroups = (A00000000000000000000007); name = G; productName = G; productReference = A00000000000000000000008; productType = "com.apple.product-type.application"; };
A0000000000000000000000A = {isa = XCConfigurationList; buildConfigurations = (A0000000000000000000000B); defaultConfigurationIsVisible = 0; defaultConfigurationName = Release; };
A0000000000000000000000B = {isa = XCBuildConfiguration; buildSettings = {CODE_SIGN_IDENTITY = "-"; CODE_SIGN_STYLE = Manual; GENERATE_INFOPLIST_FILE = YES; PRODUCT_BUNDLE_IDENTIFIER = proba.G; PRODUCT_NAME = G; ONLY_ACTIVE_ARCH = NO; ARCHS = "x86_64 arm64"; ASSETCATALOG_COMPILER_GLOBAL_ACCENT_COLOR_NAME = AccentColor; }; name = Release; };
A0000000000000000000000C = {isa = PBXSourcesBuildPhase; buildActionMask = 2147483647; files = (); runOnlyForDeploymentPostprocessing = 0; };
A0000000000000000000000D = {isa = PBXFrameworksBuildPhase; buildActionMask = 2147483647; files = (); runOnlyForDeploymentPostprocessing = 0; };
A0000000000000000000000E = {isa = PBXResourcesBuildPhase; buildActionMask = 2147483647; files = (); runOnlyForDeploymentPostprocessing = 0; };
}; rootObject = A00000000000000000000001; }
E
t "aplicatie SwiftUI, x86_64 si arm64, cu imagini si semnatura" 1800 xcodebuild -project ap/G.xcodeproj -target G -configuration Release SYMROOT="$T/apb" OBJROOT="$T/apo" build && { A="$T/apb/Release/G.app"; t "  semnatura aplicatiei" 60 codesign --verify --deep --strict "$A"; rasp "  aplicatia porneste" APLICATIE_OK "$A/Contents/MacOS/G" --proba; }
p "== extensie de nucleu"
printf '#include <mach/mach_types.h>\nkern_return_t a(kmod_info_t *k, void *d){return KERN_SUCCESS;}\n' > k.c
t "cod de kext x86_64" 600 clang -arch x86_64 -mkernel -nostdinc -isystem "$SDK/System/Library/Frameworks/Kernel.framework/Headers" -c k.c -o k.o && t "  legat ca bundle de kext" 300 clang -arch x86_64 -nostdlib -Xlinker -kext -Xlinker -export_dynamic -L"$SDK/usr/lib/system" k.o -lkmod -lcc_kext -o k.kmod
p "== MacPorts"
if [ -x /opt/local/bin/port ]; then rasp "MacPorts" Version /opt/local/bin/port version
  /opt/local/bin/port -q installed active 2>/dev/null | awk '{print "      " $1, $2}' > "$T/porturi"; p "porturi active: $(grep -c . "$T/porturi")"
  t "legaturile programelor MacPorts" 300 bash -c 'n=0; r=0; for f in /opt/local/bin/* /opt/local/lib/*.dylib; do [ -f "$f" ] || continue; for l in $(otool -L "$f" 2>/dev/null | sed -n "s|^	\(/opt/local/[^ ]*\) .*|\1|p"); do [ -e "$l" ] || { echo "error: $f cere $l"; r=1; }; done; done; exit $r'
  for q in /opt/local/bin/cmake /opt/local/bin/ninja /opt/local/bin/python3.14 /opt/local/bin/git /opt/local/bin/clang-mp-* /opt/local/bin/gcc-mp-*; do [ -x "$q" ] && t "  ${q##*/}" 120 "$q" --version; done
  for q in /opt/local/bin/gcc-mp-* /opt/local/bin/clang-mp-*; do [ -x "$q" ] && { t "C cu ${q##*/}" 300 "$q" -isysroot "$SDK" a.c -o mp && rasp "  programul" C_OK ./mp; }; done
  [ -x /opt/local/bin/cmake ] && { mkdir cm; cp a.cpp cm/; printf 'cmake_minimum_required(VERSION 3.20)\nproject(g CXX)\nset(CMAKE_CXX_STANDARD 20)\nadd_executable(g a.cpp)\n' > cm/CMakeLists.txt; t "proiect cmake" 900 bash -c '/opt/local/bin/cmake -S cm -B cmb && /opt/local/bin/cmake --build cmb' && rasp "  programul cmake" CPP_OK cmb/g; }
else p "NEPROBAT MacPorts: nu este instalat"; fi
sleep 3; q=$(find "$HOME/Library/Logs/DiagnosticReports" /Library/Logs/DiagnosticReports -maxdepth 1 -name '*.ips' -newer .v 2>/dev/null | sed 's|.*/||' | sort)
[ -z "$q" ] && p "caderi noi: niciuna" || { p "caderi noi:"; echo "$q" | head -15; }
echo "GG_COMPILARE=$([ $F = 0 ] && echo PASS || echo FAIL) (probe $N, picate $F)"
}
gg </dev/null 2>&1
CIT_END
echo "Parola pentru $WHO@$IP (dureaza de obicei 10-25 de minute, se vede fiecare rand):"
printf '%s' "$CIT" | ssh -o ConnectTimeout=20 -o ServerAliveInterval=15 -o ServerAliveCountMax=20 -o ControlPath=none "$WHO@$IP" /bin/bash -s 2>&1 | tee "$R"
grep -q '^GG_COMPILARE=' "$R" || echo "GG_COMPILARE=INCOMPLET"
echo "Raport: $R"

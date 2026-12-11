"""Fresh Xcode projects and product checks for macOS development on Intel."""
import hashlib
import json
from pathlib import Path
import plistlib
import secrets
import struct
import subprocess
from xml.etree import ElementTree


CASE_IDS = ("cpp", "objc", "swift", "appkit")

CPP = """#include <algorithm>
#include <iostream>
#include <string>
#include <vector>

int main(int argc, char **argv) {
    if (argc != 4) return 2;
    std::vector<int> values;
    for (int i = 1; i < argc; ++i) values.push_back(std::stoi(argv[i]));
    std::sort(values.begin(), values.end());
    int weighted = 0;
    for (std::size_t i = 0; i < values.size(); ++i) weighted += (int(i) + 1) * values[i];
    std::cout << "cpp " << weighted << '\\n';
}
"""

OBJC = """#import <Foundation/Foundation.h>
#include <stdio.h>

int main(int argc, char **argv) {
    @autoreleasepool {
        if (argc != 2) return 2;
        NSString *input = [NSString stringWithUTF8String:argv[1]];
        NSArray *values = [NSJSONSerialization JSONObjectWithData:[input dataUsingEncoding:NSUTF8StringEncoding]
                                                         options:0 error:NULL];
        if (![values isKindOfClass:[NSArray class]] || values.count != 3) return 3;
        NSArray *sorted = [values sortedArrayUsingSelector:@selector(compare:)];
        NSInteger weighted = 0;
        for (NSUInteger i = 0; i < sorted.count; ++i) weighted += (NSInteger)(i + 1) * [sorted[i] integerValue];
        printf("objc %ld\\n", (long)weighted);
    }
    return 0;
}
"""

SWIFT = """import Darwin
import Foundation

let arguments = CommandLine.arguments
guard arguments.count == 2 else { exit(2) }
let values = try JSONDecoder().decode([Int].self, from: Data(arguments[1].utf8))
guard values.count == 3 else { exit(3) }
let weighted = values.sorted().enumerated().reduce(0) { sum, item in
    sum + (item.offset + 1) * item.element
}
print("swift \\(weighted)")
"""

APPKIT = """#import <AppKit/AppKit.h>

@interface ProbeDelegate : NSObject <NSApplicationDelegate>
@property(strong) NSWindow *window;
@end

@implementation ProbeDelegate
- (void)applicationDidFinishLaunching:(NSNotification *)note {
    self.window = [[NSWindow alloc] initWithContentRect:NSMakeRect(0, 0, 360, 160)
                                              styleMask:NSWindowStyleMaskTitled | NSWindowStyleMaskClosable
                                                backing:NSBackingStoreBuffered defer:NO];
    self.window.title = @"Golden Gate";
    [self.window center];
    [self.window makeKeyAndOrderFront:nil];
}
- (BOOL)applicationShouldTerminateAfterLastWindowClosed:(NSApplication *)sender { return YES; }
@end

int main(void) {
    @autoreleasepool {
        NSApplication *app = [NSApplication sharedApplication];
        ProbeDelegate *delegate __attribute__((objc_precise_lifetime)) = [[ProbeDelegate alloc] init];
        app.delegate = delegate;
        [app setActivationPolicy:NSApplicationActivationPolicyRegular];
        [app run];
    }
    return 0;
}
"""

DEFINITIONS = {
    "cpp": ("ProbaCpp", "main.cpp", "sourcecode.cpp.cpp", "clang++", CPP),
    "objc": ("ProbaObjC", "main.m", "sourcecode.c.objc", "clang", OBJC),
    "swift": ("ProbaSwift", "main.swift", "sourcecode.swift", "swiftc", SWIFT),
    "appkit": ("ProbaAppKit", "main.m", "sourcecode.c.objc", "clang", APPKIT),
}


def prepare(folder, case_id, proof_api, developer):
    """Create only inside an empty project directory; paths returned are JSON-friendly."""
    target, source, filetype, tool, content = DEFINITIONS[case_id]
    folder = Path(folder).resolve()
    folder.mkdir(parents=True, exist_ok=True)
    if any(folder.iterdir()):
        raise ValueError(f"Proiectul de probă cere un director gol: {folder}")
    project = proof_api["prepare"](folder)
    renamed = folder / (target + ".xcodeproj")
    project.rename(renamed)
    project = renamed
    (folder / "main.c").rename(folder / source)
    (folder / source).write_text(content, encoding="utf-8")
    bin_dir = Path(developer) / "Toolchains/XcodeDefault.xctoolchain/usr/bin"
    compiler = str(bin_dir / tool)
    settings = []
    package = target
    binary = target
    if case_id == "cpp":
        settings = ["CXX = " + json.dumps(compiler), 'CLANG_CXX_LANGUAGE_STANDARD = "c++17"',
                    'CLANG_CXX_LIBRARY = "libc++"', 'OTHER_LDFLAGS = ("$(inherited)", "-lc++")']
    elif case_id == "objc":
        settings = ["CLANG_ENABLE_OBJC_ARC = YES", 'OTHER_LDFLAGS = ("$(inherited)", "-framework", Foundation)']
    elif case_id == "swift":
        settings = ["SWIFT_EXEC = " + json.dumps(compiler), "SWIFT_VERSION = 6.0"]
    else:
        package = target + ".app"
        binary = package + "/Contents/MacOS/" + target
        settings = ["CLANG_ENABLE_OBJC_ARC = YES",
                    'OTHER_LDFLAGS = ("$(inherited)", "-framework", AppKit, "-framework", Foundation)',
                    "PRODUCT_BUNDLE_IDENTIFIER = ro.goldengate.matrix.appkit", "INFOPLIST_FILE = Info.plist",
                    "GENERATE_INFOPLIST_FILE = NO", "ENABLE_DEBUG_DYLIB = NO"]
        with (folder / "Info.plist").open("xb") as info:
            plistlib.dump({"CFBundleExecutable": "$(EXECUTABLE_NAME)", "CFBundleIdentifier": "$(PRODUCT_BUNDLE_IDENTIFIER)",
                           "CFBundleName": "$(PRODUCT_NAME)", "CFBundlePackageType": "APPL",
                           "CFBundleInfoDictionaryVersion": "6.0", "CFBundleShortVersionString": "1.0",
                           "CFBundleVersion": "1", "LSMinimumSystemVersion": "$(MACOSX_DEPLOYMENT_TARGET)",
                           "NSPrincipalClass": "NSApplication"}, info)
    pbx_path = project / "project.pbxproj"
    pbx = pbx_path.read_text().replace("ProbaIntel", target)
    def replace_once(old, new):
        nonlocal pbx
        if pbx.count(old) != 1:
            raise ValueError("Modelul proiectului Xcode a fost schimbat.")
        pbx = pbx.replace(old, new)
    replace_once("lastKnownFileType = sourcecode.c.c; path = main.c;", f"lastKnownFileType = {filetype}; path = {source};")
    replace_once("CODE_SIGNING_ALLOWED = NO;", "CODE_SIGNING_ALLOWED = NO; " + "; ".join(settings) + ";")
    if case_id != "cpp":
        replace_once("CLANG_ENABLE_MODULES = NO;", "CLANG_ENABLE_MODULES = YES;")
    if case_id == "appkit":
        replace_once('"com.apple.product-type.tool"', '"com.apple.product-type.application"')
        replace_once('"compiled.mach-o.executable"', "wrapper.application")
        replace_once(f"path = {target}; sourceTree = BUILT_PRODUCTS_DIR;", f"path = {package}; sourceTree = BUILT_PRODUCTS_DIR;")
    pbx_path.write_text(pbx, encoding="utf-8")
    scheme_file = project / "xcshareddata/xcschemes/ProbaIntel.xcscheme"
    scheme = ElementTree.parse(scheme_file)
    for ref in scheme.iter("BuildableReference"):
        ref.attrib.update(BuildableName=package, BlueprintName=target, ReferencedContainer="container:" + project.name)
    scheme_file = scheme_file.rename(scheme_file.with_name(target + ".xcscheme"))
    scheme.write(scheme_file, encoding="utf-8", xml_declaration=True)
    values = [secrets.randbelow(900) + 10 for _ in range(3)]
    weighted = sum(i * v for i, v in enumerate(sorted(values), 1))
    arguments = [str(v) for v in values] if case_id == "cpp" else [json.dumps(values)]
    return {"id": case_id, "project": str(project), "scheme": target, "target": target, "input": source,
            "package": package, "binary": binary, "kind": "app" if case_id == "appkit" else "command",
            "compiler": compiler, "run_args": [] if case_id == "appkit" else arguments,
            "expected_stdout": None if case_id == "appkit" else f"{case_id} {weighted}"}


def intel_dependencies(executable):
    """Read load commands directly without running a tool or launching the executable."""
    with executable.open("rb") as handle:
        header = handle.read(32)
        if len(header) != 32:
            raise ValueError("Antet Mach-O incomplet.")
        magic, cpu, _, kind, count, size, _, _ = struct.unpack("<8I", header)
        if (magic, cpu, kind) != (0xfeedfacf, 0x01000007, 2):
            raise ValueError("Produsul nu este un executabil Mach-O x86_64.")
        if not 0 < count <= 65535 or not 8 * count <= size <= 16 * 1024**2:
            raise ValueError("Tabela comenzilor Mach-O are o dimensiune incorectă.")
        data = handle.read(size)
    dependencies = []
    offset = 0
    for _ in range(count):
        if offset + 8 > len(data):
            raise ValueError("Comandă Mach-O incompletă.")
        cmd, length = struct.unpack_from("<II", data, offset)
        if length < 8 or offset + length > len(data):
            raise ValueError("Comandă Mach-O în afara antetului.")
        if cmd in (0xc, 0x80000018, 0x8000001f, 0x20, 0x80000023):
            start, = struct.unpack_from("<I", data, offset + 8)
            if not 24 <= start < length:
                raise ValueError("Cale de dependență Mach-O incorectă.")
            dependencies.append(data[offset + start:offset + length].split(b"\0", 1)[0].decode("utf-8"))
        offset += length
    if offset != size or len(data) != size:
        raise ValueError("Tabela Mach-O nu corespunde dimensiunii declarate.")
    return dependencies


def verify_product(case, products):
    """Execute only console products; verify the application bundle and its linkage by reading it."""
    product = Path(products) / case["binary"]
    deps = intel_dependencies(product)
    with product.open("rb") as f:
        sha = hashlib.file_digest(f, "sha256").hexdigest()
    result = {"binary": str(product), "sha256": sha, "arch": "x86_64", "dependencies": deps, "executed": False}
    if case["kind"] == "app":
        bundle = Path(products) / case["package"]
        with (bundle / "Contents/Info.plist").open("rb") as f:
            info = plistlib.load(f)
        if (info.get("CFBundlePackageType"), info.get("CFBundleExecutable"), info.get("CFBundleIdentifier")) != (
                "APPL", product.name, "ro.goldengate.matrix.appkit") or not any("/AppKit.framework/" in d for d in deps):
            raise ValueError("Pachetul .app nu confirmă tipul APPL, executabilul și dependența AppKit.")
        result["bundle"] = str(bundle)
        return result
    completed = subprocess.run([str(product), *case["run_args"]], capture_output=True, timeout=30, check=False,
                               text=True, errors="replace")
    output = completed.stdout.strip()
    if completed.returncode or output != case["expected_stdout"]:
        raise RuntimeError(f"Programul a ieșit cu {completed.returncode}. Ieşire: {output[:500]} {completed.stderr[:400]}")
    return {**result, "executed": True, "stdout": output, "run_args": case["run_args"], "exit": completed.returncode}

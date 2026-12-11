import datetime
import hashlib
import os
from pathlib import Path
import plistlib
import re
import secrets
import shlex
import struct
import subprocess
import sys
import tempfile

DEVELOPER = Path("/Applications/Xcode-27.2.app/Contents/Developer")
# Reuse the exact source from the failed test. Leave all of its reports intact.
DESTINATION = "platform=macOS,id=D3D69EC2-0000-0000-0000-000000000000"
PREVIOUS_REPORT = "83d5e0f50d60afdc0ed92938ea6b55f14a2cd69ac6bbecc16b46540d98fac78e"
PROJECT_FILES = {
    "ProbaIntel.xcodeproj/project.pbxproj": "a5444bf197f5676a6463611284f915c5d4c73c2c43b946a1b4a064d5f2e235b7",
    "ProbaIntel.xcodeproj/xcshareddata/xcschemes/ProbaIntel.xcscheme": "8bce8a3477228aa757a3d395aaa25581cc78df4a1058729b6884ebd43a1014e9",
    "main.c": "7e05ecea2d2f2aa44e6834a832b993dec03db6aec36d66d87a9d52a19c981d08",
}


def digest(path):
    if path.stat().st_size > 65536:
        return None
    return hashlib.sha256(path.read_bytes()).hexdigest()


SOURCE = r'''#include <errno.h>
#include <stdio.h>
#include <stdlib.h>
#include <sys/sysctl.h>
#include <sys/utsname.h>

int main(int argc, char **argv) {
    char model[128] = {0};
    size_t length = sizeof model;
    struct utsname platform;
    long count = 1000;
    if (argc > 1) {
        char *end;
        errno = 0;
        count = strtol(argv[1], &end, 10);
        if (errno || end == argv[1] || *end || count < 1 || count > 10000) return 2;
    }
    if (sysctlbyname("hw.model", model, &length, NULL, 0) || uname(&platform)) return 3;
    long sum = 0;
    for (long i = 1; i <= count; ++i) sum += i;
    printf("model=%s arch=%s n=%ld sum=%ld\n", model, platform.machine, count, sum);
    printf("compilator=%s\n", __clang_version__);
    return 0;
}
'''

PROJECT = '''// !$*UTF8*$!
{
    archiveVersion = 1;
    classes = {};
    objectVersion = 56;
    objects = {
        AA0000000000000000000001 = {
            isa = PBXProject;
            buildConfigurationList = AA0000000000000000000009;
            compatibilityVersion = "Xcode 14.0";
            developmentRegion = en;
            hasScannedForEncodings = 0;
            knownRegions = (en, Base);
            mainGroup = AA0000000000000000000002;
            productRefGroup = AA0000000000000000000003;
            projectDirPath = "";
            projectRoot = "";
            targets = (AA0000000000000000000004);
        };
        AA0000000000000000000002 = {isa = PBXGroup; children = (AA0000000000000000000006, AA0000000000000000000003); sourceTree = "<group>";};
        AA0000000000000000000003 = {isa = PBXGroup; children = (AA0000000000000000000005); name = Products; sourceTree = "<group>";};
        AA0000000000000000000004 = {
            isa = PBXNativeTarget;
            buildConfigurationList = AA000000000000000000000A;
            buildPhases = (AA0000000000000000000007);
            buildRules = ();
            dependencies = ();
            name = ProbaIntel;
            productName = ProbaIntel;
            productReference = AA0000000000000000000005;
            productType = "com.apple.product-type.tool";
        };
        AA0000000000000000000005 = {isa = PBXFileReference; explicitFileType = "compiled.mach-o.executable"; includeInIndex = 0; path = ProbaIntel; sourceTree = BUILT_PRODUCTS_DIR;};
        AA0000000000000000000006 = {isa = PBXFileReference; lastKnownFileType = sourcecode.c.c; path = main.c; sourceTree = "<group>";};
        AA0000000000000000000007 = {isa = PBXSourcesBuildPhase; buildActionMask = 2147483647; files = (AA0000000000000000000008); runOnlyForDeploymentPostprocessing = 0;};
        AA0000000000000000000008 = {isa = PBXBuildFile; fileRef = AA0000000000000000000006;};
        AA0000000000000000000009 = {isa = XCConfigurationList; buildConfigurations = (AA000000000000000000000B); defaultConfigurationIsVisible = 0; defaultConfigurationName = Debug;};
        AA000000000000000000000A = {isa = XCConfigurationList; buildConfigurations = (AA000000000000000000000C); defaultConfigurationIsVisible = 0; defaultConfigurationName = Debug;};
        AA000000000000000000000B = {
            isa = XCBuildConfiguration;
            name = Debug;
            buildSettings = { ARCHS = x86_64; ONLY_ACTIVE_ARCH = NO; SDKROOT = macosx; MACOSX_DEPLOYMENT_TARGET = 15.0; CLANG_ENABLE_MODULES = NO; ALWAYS_SEARCH_USER_PATHS = NO; };
        };
        AA000000000000000000000C = {isa = XCBuildConfiguration; name = Debug; buildSettings = { PRODUCT_NAME = ProbaIntel; CODE_SIGNING_ALLOWED = NO; };};
    };
    rootObject = AA0000000000000000000001;
}
'''


def prepare(folder):
    project = folder / "ProbaIntel.xcodeproj"
    project.mkdir()
    (project / "project.pbxproj").write_text(PROJECT, encoding="utf-8")
    reference = ('<BuildableReference BuildableIdentifier="primary" BlueprintIdentifier="AA0000000000000000000004" '
                 'BuildableName="ProbaIntel" BlueprintName="ProbaIntel" ReferencedContainer="container:ProbaIntel.xcodeproj"/>')
    schemes = project / "xcshareddata/xcschemes"
    schemes.mkdir(parents=True)
    (schemes / "ProbaIntel.xcscheme").write_text(f'''<?xml version="1.0" encoding="UTF-8"?>
<Scheme LastUpgradeVersion="1600" version="1.7">
  <BuildAction parallelizeBuildables="NO" buildImplicitDependencies="YES">
    <BuildActionEntries><BuildActionEntry buildForTesting="YES" buildForRunning="YES"
      buildForProfiling="YES" buildForArchiving="YES" buildForAnalyzing="YES">{reference}</BuildActionEntry></BuildActionEntries>
  </BuildAction>
  <LaunchAction buildConfiguration="Debug" launchStyle="0" useCustomWorkingDirectory="NO">
    <BuildableProductRunnable runnableDebuggingMode="0">{reference}</BuildableProductRunnable>
  </LaunchAction>
</Scheme>
''', encoding="utf-8")
    (folder / "main.c").write_text(SOURCE, encoding="utf-8")
    return project


def previous_project(folder=None):
    desktop = Path.home() / "Desktop"
    foldername = "GoldenGate-Proba-Xcode-wnrspcnj"
    for candidate in [desktop / "xcode" / foldername, desktop / foldername,
                      *sorted(desktop.glob("GoldenGate-Proba-Xcode-*"))]:
        try:
            if all(digest(candidate / name) == expected for name, expected in PROJECT_FILES.items()):
                return candidate / "ProbaIntel.xcodeproj"
        except OSError:
            continue
    if folder is None:
        raise RuntimeError("Nu a fost găsit proiectul original. Este necesar un director nou pentru proba izolată.")
    return prepare(folder)


def build(folder, project, prefix, developer, sdk, env):
    compiler = developer / "Toolchains/XcodeDefault.xctoolchain/usr/bin/clang"
    products = folder / "Produse"
    args = [*prefix, "-project", str(project), "-scheme", "ProbaIntel", "-configuration", "Debug",
            "-derivedDataPath", str(folder / "DerivedData"), "-destination", DESTINATION,
            "-sdk", str(sdk), "-jobs", "1", "ARCHS=x86_64", "EXCLUDED_ARCHS=", "ONLY_ACTIVE_ARCH=NO",
            "COMPILER_INDEX_STORE_ENABLE=NO", "CC=" + str(compiler),
            "CONFIGURATION_BUILD_DIR=" + str(products), "OBJROOT=" + str(folder / "Obiecte"), "build"]
    with (folder / "Build.log").open("x", encoding="utf-8") as log:
        log.write(shlex.join(args) + "\n")
        log.flush()
        result = subprocess.run(args, env=env, cwd=folder, stdout=log, stderr=subprocess.STDOUT, timeout=1200)
    if result.returncode:
        raise RuntimeError(f"xcodebuild a ieșit cu codul {result.returncode}. Detaliile sunt în Build.log.")
    return products / "ProbaIntel"


def proof(folder, note, before_build=None):
    machine = subprocess.check_output(["/usr/sbin/sysctl", "-n", "hw.model"], text=True, timeout=10).strip()
    note("Model: " + machine + " / " + os.uname().machine)
    note("macOS: " + subprocess.check_output(["/usr/bin/sw_vers", "-productVersion"], text=True, timeout=10).strip()
         + " (" + subprocess.check_output(["/usr/bin/sw_vers", "-buildVersion"], text=True, timeout=10).strip() + ")")
    with (DEVELOPER.parent / "version.plist").open("rb") as versions:
        if plistlib.load(versions).get("ProductBuildVersion") != "27B52":
            raise RuntimeError("Pachetul Xcode instalat nu corespunde buildului 27B52.")
    env = {**os.environ, "DEVELOPER_DIR": str(DEVELOPER), "XCODE_DEVELOPER_DIR_PATH": str(DEVELOPER)}
    for key in ("HAO_EXEC", "SDKROOT", "TOOLCHAINS", "XCODE_XCCONFIG_FILE", "ARCHFLAGS", "CC", "LD"):
        env.pop(key, None)
    prefix = ["/usr/bin/nice", "-n", "10", "/usr/libexec/hao", "--", str(DEVELOPER / "usr/bin/xcodebuild")]
    version = subprocess.run([*prefix, "-version"], env=env, stdout=subprocess.PIPE,
                             stderr=subprocess.STDOUT, text=True, errors="replace", timeout=240)
    (folder / "Versiune.log").write_text(version.stdout, encoding="utf-8")
    if (version.returncode or not re.search(r"(?m)^Xcode 27\.2\s*$", version.stdout)
            or not re.search(r"(?m)^Build version 27B52\s*$", version.stdout)):
        raise RuntimeError("xcodebuild n-a confirmat Xcode 27.2 (27B52). Vezi Versiune.log.")
    note("xcodebuild: Xcode 27.2 (27B52) / " + str(DEVELOPER / "usr/bin/xcodebuild"))
    project = previous_project(folder)
    note("Proiect: " + str(project))
    note("Destinație: My Mac / " + DESTINATION)
    sdk = DEVELOPER / "Platforms/MacOSX.platform/Developer/SDKs/MacOSX.sdk"
    note("SDK: " + str(sdk.resolve(strict=True)))
    note("Compilez și leg proiectul ProbaIntel.xcodeproj cu un singur job.")
    if before_build is not None:
        before_build()
    binary = build(folder, project, prefix, DEVELOPER, sdk, env)
    with binary.open("rb") as executable:
        header = executable.read(16)
    if len(header) != 16:
        raise RuntimeError("Executabilul nu conține un antet Mach-O complet.")
    magic, cpu, _, filetype = struct.unpack("<4I", header)
    if (magic, cpu, filetype) != (0xfeedfacf, 0x01000007, 2):
        raise RuntimeError("Produsul nou nu este un executabil Mach-O Intel x86_64.")
    note("Produs: Mach-O x86_64 / " + str(binary))
    n = secrets.randbelow(9000) + 100
    run = subprocess.check_output([str(binary), str(n)], cwd=folder, text=True, timeout=30)
    note(run.rstrip())
    if f"model={machine} arch=x86_64 n={n} sum={n*(n+1)//2}" not in run.splitlines() or machine != "MacBookPro9,1":
        raise RuntimeError("Programul nu a returnat modelul, arhitectura și răspunsul așteptat.")
    note("REUȘIT: Xcode 27.2 (27B52) a compilat și legat proiectul. Programul Intel a rulat pe MacBookPro9,1.")



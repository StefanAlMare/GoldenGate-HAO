"""Read-only inventory of native Swift Build services available to the target MacBook."""
import os
from pathlib import Path
import plistlib
import re
import struct
import subprocess
import uuid


NAMES = {"SWBBuildService", "SWBBuildServiceBundle", "XCBBuildService", "XCBuildService",
         "swift-build-service", "swift-build-service-bundle"}
EXPECTED = "25400.0.25"
FAT = {b"\xca\xfe\xba\xbe": (">", 20), b"\xbe\xba\xfe\xca": ("<", 20),
       b"\xca\xfe\xba\xbf": (">", 32), b"\xbf\xba\xfe\xca": ("<", 32)}
LOAD = {0xc, 0x80000018, 0x8000001f, 0x80000023, 0x20}
DISK = ("/System/Library/", "/usr/lib/", "/System/iOSSupport/")
SERVICE_BUNDLES = {n + s for n in NAMES for s in (".bundle", ".xpc")}
MACH_ERRORS = (OSError, ValueError, struct.error, UnicodeDecodeError)


def _version(v):
    return (v >> 16, v >> 8 & 255, v & 255)


def _version_key(value):
    return tuple(int(x) for x in re.findall(r"\d+", str(value))) or (0,)


def _read(stream, offset, size):
    stream.seek(offset)
    data = stream.read(size)
    if len(data) != size:
        raise ValueError("Mach-O trunchiat")
    return data


def _slice(stream, start, length):
    if length < 32:
        raise ValueError("Mach-O incomplet")
    h = _read(stream, start, 32)
    if h[:4] != b"\xcf\xfa\xed\xfe":
        return None
    cpu, subtype, kind, count, size = struct.unpack_from("<5I", h, 4)
    if size > min(length - 32, 4 * 1024 * 1024) or count > size // 8:
        raise ValueError("Antet Mach-O nevalid")
    buf = _read(stream, start + 32, size)
    subtype &= 0xffffff
    arch = {0x01000007: "x86_64h" if subtype == 8 else "x86_64",
            0x0100000c: "arm64e" if subtype == 2 else "arm64"}.get(cpu, hex(cpu))
    out = {"arch": arch, "subtype": subtype, "kind": kind, "platform": None,
           "minos": None, "uuid": None, "libs": [], "weak": [], "rpaths": [], "hao": False}
    i = 0
    for _ in range(count):
        cmd, n = struct.unpack_from("<II", buf, i)
        if n < 8 or i + n > size:
            raise ValueError("Comandă Mach-O nevalidă")
        row = buf[i:i + n]
        if cmd in LOAD or cmd == 0x8000001c:
            at = struct.unpack_from("<I", row, 8)[0]
            if at >= n:
                raise ValueError("Nume de dependență Mach-O nevalid")
            name = row[at:].split(b"\0", 1)[0].decode()
            out["rpaths" if cmd == 0x8000001c else "weak" if cmd == 0x80000018 else "libs"].append(name)
            if Path(name).name in {"libhao.dylib", "libhao_identity.dylib"}:
                out["hao"] = True
        elif cmd == 0x1b:
            out["uuid"] = str(uuid.UUID(bytes=row[8:24])).upper()
        elif cmd == 0x32:
            out["platform"], minimum = struct.unpack_from("<II", row, 8)
            out["minos"] = _version(minimum)
        elif cmd in (0x24, 0x25, 0x2f, 0x30):
            out["platform"] = {0x24: 1, 0x25: 2, 0x2f: 3, 0x30: 4}[cmd]
            out["minos"] = _version(struct.unpack_from("<I", row, 8)[0])
        elif cmd == 0x19 and b"__hao_" in row:
            out["hao"] = True
        i += n
    if i != size:
        raise ValueError("Lungimea comenzilor Mach-O diferă")
    return out


def macho(path):
    # Read load commands only. In a universal binary examine the real CPU
    # subtype and dependencies of each slice, not just the outer fat table.
    with Path(path).open("rb") as file:
        size = os.fstat(file.fileno()).st_size
        header = _read(file, 0, 8)
        if header[:4] in FAT:
            endian, stride = FAT[header[:4]]
            n, = struct.unpack_from(endian + "I", header, 4)
            if not 1 <= n <= 64:
                raise ValueError("Număr de arhitecturi nevalid")
            table = _read(file, 8, stride * n)
            areas = [struct.unpack_from(endian + ("QQ" if stride == 32 else "II"), table, i * stride + 8)
                     for i in range(n)]
        else:
            areas = [(0, size)]
        rows = []
        for start, length in areas:
            if start + length > size:
                raise ValueError("Segment Mach-O în afara fișierului")
            row = _slice(file, start, length)
            if row:
                rows.append(row)
    return rows


def _plist(path):
    try:
        with path.open("rb") as file:
            data = plistlib.load(file)
            return data if isinstance(data, dict) else {}
    except (OSError, ValueError, plistlib.InvalidFileException):
        return {}


def _x86(rows):
    return next((r for r in rows if r["arch"] == "x86_64" and r["subtype"] in (0, 3)), None)


def _token(path, loader, executable):
    for prefix, directory in (("@loader_path", loader), ("@executable_path", executable)):
        if path == prefix or path.startswith(prefix + "/"):
            return directory / path[len(prefix):].lstrip("/")
    return Path(path) if path.startswith("/") else None


def _dependencies(executable, row):
    found, gaps, systems = {}, {}, []
    dirs = [_token(s, executable.parent, executable.parent) for s in row["rpaths"]]
    for lib in row["libs"]:
        if lib.startswith(DISK):
            systems.append(lib)
            continue
        if lib.startswith("@rpath/"):
            rel = lib[len("@rpath/"):]
            options = [d / rel for d in dirs if d is not None]
        else:
            option = _token(lib, executable.parent, executable.parent)
            options = [option] if option is not None else []
        actual = next((p for p in options if p.is_file()), None)
        if actual is None:
            if lib.startswith("@rpath/libswift") and any(str(p).startswith("/usr/lib/swift/") for p in options):
                systems.append(lib)
                continue
            gaps[lib] = "absent"
            continue
        try:
            archs = macho(actual)
            x86 = _x86(archs)
            found[lib] = {"path": str(actual.resolve()), "architectures": [s["arch"] for s in archs]}
            if not x86 or x86["hao"]:
                gaps[lib] = "fără implementare Intel nativă"
        except MACH_ERRORS as error:
            gaps[lib] = str(error)
    return {"resolved": found, "incompatible": gaps, "system": systems}


def inspect_service(path, host_version="27.2.1"):
    p = Path(path).resolve(strict=True)
    rows = macho(p)
    intel = _x86(rows)
    bundle = next((x for x in p.parents if x.name in SERVICE_BUNDLES), None)
    app = next((x for x in p.parents if x.suffix.lower() == ".app"), None)
    toolchain = next((x for x in p.parents if x.suffix == ".xctoolchain"), None)
    info = _plist(bundle / "Contents/Info.plist") if bundle else {}
    appinfo = _plist(app / "Contents/version.plist") if app else {}
    toolinfo = _plist(toolchain / "Info.plist") if toolchain else {}
    origin = str(app or toolchain or bundle or p.parent)
    result = {"path": str(p), "bundle": str(bundle) if bundle else None, "origin": origin,
              "architectures": [r["arch"] for r in rows], "xcode_build": appinfo.get("ProductBuildVersion"),
              "xcode_version": appinfo.get("CFBundleShortVersionString"), "service_build": info.get("CFBundleVersion"),
              "service_version": info.get("CFBundleShortVersionString"), "service_id": info.get("CFBundleIdentifier"),
              "toolchain_id": toolinfo.get("Identifier") or toolinfo.get("CFBundleIdentifier"),
              "toolchain_version": toolinfo.get("CFBundleShortVersionString") or toolinfo.get("CFBundleVersion"),
              "toolchain_name": toolinfo.get("DisplayName"), "exact_service_build": False,
              "eligible": False, "sidecars": {}, "resources": {}, "native_uuid": None, "reason": None}
    if bundle:
        contents = bundle / "Contents"
        result["resources"] = {"frameworks": (contents / "Frameworks").is_dir(),
                               "plugins": sorted(x.name for x in (contents / "PlugIns").glob("*.bundle")),
                               "resources": (contents / "Resources").is_dir()}
    result["exact_service_build"] = (result["service_id"] == "com.apple.dt.SWBBuildService" and
                                     result["service_build"] == EXPECTED)
    if intel is None:
        result["reason"] = "Executabilul nu are segment Intel pentru Ivy Bridge."
    elif intel["kind"] != 2 or intel["hao"]:
        result["reason"] = "Segmentul Intel este un lansator HAO sau nu este un executabil nativ."
    elif intel["platform"] not in (None, 1) or (intel["minos"] or ()) > (_version_key(host_version) + (0, 0))[:3]:
        result["reason"] = "Platforma sau versiunea minimă depășește această gazdă."
    elif not os.access(p, os.X_OK):
        result["reason"] = "Fișierul nu are permisiune de execuție."
    else:
        result["native_uuid"] = intel["uuid"]
        result["minos"] = intel["minos"]
        result["sidecars"] = _dependencies(p, intel)
        if result["sidecars"]["incompatible"]:
            result["reason"] = "Lipsesc dependențe directe compatibile cu Intel."
        else:
            result["eligible"] = True
    if not intel and rows:
        result["slice_uuids"] = {s["arch"]: s["uuid"] for s in rows}
    return result


def _bundle_exe(bundle):
    for base in (bundle / "Contents/MacOS", bundle):
        for name in sorted(NAMES):
            exe = base / name
            if exe.is_file():
                yield exe


def _services(root):
    if root.is_file():
        if root.name in NAMES:
            yield root
        return
    if not root.is_dir():
        return
    if root.name in SERVICE_BUNDLES:
        yield from _bundle_exe(root)
        return
    if root.suffix == ".app":
        # Only Xcode's build-system framework trees and the toolchains.
        for bucket in ("SharedFrameworks", "Frameworks", "Developer/Library/Frameworks",
                       "Developer/Library/PrivateFrameworks"):
            for name in ("SwiftBuild", "XCBuild"):
                yield from _services(root / "Contents" / bucket / (name + ".framework"))
        for tool in (root / "Contents/Developer/Toolchains").glob("*.xctoolchain"):
            yield from _services(tool)
        return
    if root.suffix == ".xctoolchain" or root.name == "CommandLineTools":
        for sub in ("usr/bin", "usr/libexec", "usr/lib/swift/pm", "usr/lib/swift/host",
                    "usr/lib/swift/SwiftBuild", "usr/lib", "Library/Frameworks", "Library/PrivateFrameworks"):
            part = root / sub
            if not part.is_dir():
                continue
            if sub == "usr/lib":
                for pattern in ("*Build*", "*build*"):
                    for child in part.glob(pattern):
                        yield from _services(child)
            else:
                yield from _services(part)
        return
    # SwiftPM puts the open-source SWBBuildServiceBundle target here.
    swift_build = root / ".build"
    if swift_build.is_dir():
        for config in ("debug", "release"):
            for dirpath in (swift_build / config, swift_build / "x86_64-apple-macosx" / config):
                for name in NAMES:
                    exe = dirpath / name
                    if exe.is_file():
                        yield exe
    # Explicit project/donor directories only. Prune SDKs and checkout caches
    # and do not traverse arbitrary application bundles, symlinks or user data.
    for base, dirs, files in os.walk(root, followlinks=False):
        folder = Path(base)
        kept = []
        for name in sorted(dirs):
            child = folder / name
            if name in SERVICE_BUNDLES:
                yield from _bundle_exe(child)
            elif name.lower().endswith(".app") and "xcode" in name.lower():
                yield from _services(child)
            elif name.endswith(".xctoolchain"):
                yield from _services(child)
            elif (len(child.relative_to(root).parts) <= 11 and not name.startswith(".") and
                  name not in {"SDKs", "DerivedData", "SourcePackages", "ModuleCache.noindex", "Index.noindex",
                               "checkouts", "include", "share", "Platforms", "Toolchains"} and
                  not name.endswith((".sdk", ".app", ".platform"))):
                kept.append(name)
        dirs[:] = kept
        for name in sorted(NAMES.intersection(files)):
            yield folder / name


def _known():
    home = Path.home()
    apps = [Path("/Applications"), home / "Applications"]
    developer = [Path("/Library/Developer"), home / "Library/Developer"]
    tool_roots = [d / "Toolchains" for d in developer] + [
        home / "Library/Application Support/org.swift.swiftly/toolchains",
        home / ".local/share/swiftly/toolchains", home / ".swiftly/toolchains"]
    roots = [d / "CommandLineTools" for d in developer]
    for parent in apps:
        roots += [p for p in parent.glob("*.app") if "xcode" in p.name.lower()]
    for parent in tool_roots:
        roots += list(parent.glob("*.xctoolchain"))
        roots += list(parent.glob("*/*.xctoolchain"))
    roots += [home / "Developer/GoldenGateToolchain" / n for n in ("donors", "Donors")]
    return roots


def discover(extra_roots=()):
    if os.uname().sysname != "Darwin" or os.uname().machine != "x86_64":
        raise RuntimeError("Inventarul automat este destinat MacBook-ului Intel.")
    def field(cmd):
        return subprocess.check_output(cmd, text=True, timeout=10).strip()
    if (field(["/usr/sbin/sysctl", "-n", "hw.model"]), field(["/usr/bin/sw_vers", "-buildVersion"])) != ("MacBookPro9,1", "26B131"):
        raise RuntimeError("Inventarul automat este destinat numai MacBookPro9,1 cu build 26B131.")
    host = field(["/usr/bin/sw_vers", "-productVersion"])
    local = [p for p in _known() if not p.resolve().is_relative_to("/Volumes")]
    roots = local + list(map(Path, extra_roots))
    existing = [p for p in roots if p.exists()]
    entries, errors, archives, seen = [], [], [], set()
    for root in existing:
        for exe in _services(root):
            try:
                canonical = exe.resolve(strict=True)
                if canonical in seen:
                    continue
                seen.add(canonical)
                entries.append(inspect_service(canonical, host))
            except MACH_ERRORS as exc:
                errors.append({"path": str(exe), "error": str(exc)})
    dirs = [Path.home() / "Downloads", Path.home() / "Developer/GoldenGateToolchain"]
    # Shared NAS names can change on remount. Identify only Xcode archives at
    # the volume root; apps on another computer are never inventoried here.
    dirs += [p for p in Path("/Volumes").glob("*") if p.is_dir() and not p.is_symlink()]
    dirs += [p for p in map(Path, extra_roots) if p.is_dir()]
    archives.extend(str(p) for p in map(Path, extra_roots) if p.suffix.lower() == ".xip" and p.is_file())
    for place in dirs:
        try:
            for p in place.glob("Xcode*.xip"):
                if p.is_file():
                    archives.append(str(p))
        except OSError as exc:
            errors.append({"path": str(place), "error": str(exc)})
    entries.sort(key=lambda r: (r["eligible"], r["exact_service_build"], r["xcode_build"] == "27B52",
                                _version_key(r["service_version"] or r["xcode_version"])), reverse=True)
    return {"host": host, "roots": [str(p) for p in existing], "candidates": entries,
            "archives": sorted(set(archives)), "errors": errors}

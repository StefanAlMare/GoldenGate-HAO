"""Isolated compile, link and execution of the original ProbaIntel C source."""

import hashlib
import json
import os
from pathlib import Path
import plistlib
import re
import runpy
import secrets
import shlex
import signal
import struct
import subprocess
import tempfile


DEVELOPER = Path("/Applications/Xcode-27.2.app/Contents/Developer")
SOURCE_SHA = "7e05ecea2d2f2aa44e6834a832b993dec03db6aec36d66d87a9d52a19c981d08"
INTEL = 0x01000007
ARM = 0x0100000C


def tool_command(tool):
    """Execute an Intel slice natively, or the bundled ARM slice through HAO."""
    with tool.open("rb") as stream:
        header = stream.read(8)
        magic = header[:4]
        if magic == b"\xcf\xfa\xed\xfe":
            cpus = {struct.unpack("<I", header[4:8])[0]}
        else:
            formats = {b"\xca\xfe\xba\xbe": (">", 20), b"\xbe\xba\xfe\xca": ("<", 20),
                       b"\xca\xfe\xba\xbf": (">", 32), b"\xbf\xba\xfe\xca": ("<", 32)}
            if magic not in formats:
                raise ValueError(f"{tool} nu este un executabil Mach-O recunoscut.")
            endian, size = formats[magic]
            count = struct.unpack(endian + "I", header[4:8])[0]
            if not 1 <= count <= 64:
                raise ValueError(f"{tool} are un antet universal nevalid.")
            cpus = {struct.unpack(endian + "I", stream.read(size)[:4])[0] for _ in range(count)}
    if INTEL in cpus:
        return [str(tool)]
    if ARM in cpus:
        return ["/usr/libexec/hao", "--", str(tool)]
    raise ValueError(f"{tool} nu conține cod x86_64 sau arm64.")


def check_product(path, expected_type):
    with path.open("rb") as stream:
        magic, cpu, _, filetype = struct.unpack("<4I", stream.read(16))
    if (magic, cpu, filetype) != (0xFEEDFACF, INTEL, expected_type):
        raise ValueError(f"{path.name} are un antet Mach-O diferit de cel așteptat pentru x86_64.")


def run_logged(args, folder, env, log, timeout):
    log.write(("$ " + shlex.join(args) + "\n").encode())
    start = log.tell()
    with subprocess.Popen(args, cwd=folder, env=env, stdout=log, stderr=subprocess.STDOUT,
                          start_new_session=True) as process:
        try:
            code = process.wait(timeout)
        except subprocess.TimeoutExpired:
            try:
                os.killpg(process.pid, signal.SIGKILL)
            except ProcessLookupError:
                pass
            process.wait()
            raise
    end = log.tell()
    log.write(f"\n[exit={code}]\n".encode())
    if code:
        raise RuntimeError(f"Cod de ieșire {code}. Vezi Toolchain.log.")
    # Only the short, controlled output of ProbaIntel is consumed by the caller.
    with Path(log.name).open("rb") as reader:
        reader.seek(start)
        return reader.read(min(end - start, 4096)).decode("utf-8", "replace")


def probe(folder: Path) -> dict:
    result = {"ok": False, "stage": "target", "log": None}
    try:
        if os.uname().sysname != "Darwin" or os.uname().machine != "x86_64" or os.geteuid() == 0:
            raise RuntimeError("Proba se rulează pe MacBook Pro Intel, din contul utilizatorului.")
        model = subprocess.check_output(["/usr/sbin/sysctl", "-n", "hw.model"], text=True, timeout=10).strip()
        build = subprocess.check_output(["/usr/bin/sw_vers", "-buildVersion"], text=True, timeout=10).strip()
        if (model, build) != ("MacBookPro9,1", "26B131"):
            raise RuntimeError(f"Ținta {model} ({build}) diferă de MacBookPro9,1 (26B131).")
        result.update(model=model, macos_build=build, stage="setup")
        run = Path(tempfile.mkdtemp(prefix="Toolchain-", dir=folder)).resolve()
        logpath = run / "Toolchain.log"
        result["log"] = str(logpath)
        with logpath.open("xb", buffering=0) as log:
            version = plistlib.loads((DEVELOPER.parent / "version.plist").read_bytes())
            if (version.get("CFBundleShortVersionString"), version.get("ProductBuildVersion")) != ("27.2", "27B52"):
                raise ValueError("Pachetul Xcode diferă de versiunea 27.2 (27B52).")
            tools = DEVELOPER / "Toolchains/XcodeDefault.xctoolchain/usr/bin"
            sdk = (DEVELOPER / "Platforms/MacOSX.platform/Developer/SDKs/MacOSX.sdk").resolve(strict=True)
            clang, ld = tools / "clang", tools / "ld"
            for item in (clang, ld, sdk):
                item.resolve(strict=True).relative_to(DEVELOPER.resolve(strict=True))
            settings = sdk / "SDKSettings.plist"
            if settings.is_file():
                metadata = plistlib.loads(settings.read_bytes())
            else:
                metadata = json.loads((sdk / "SDKSettings.json").read_text(encoding="utf-8"))
            sdk_version = str(metadata["Version"])
            if not re.fullmatch(r"[0-9]+(?:\.[0-9]+){0,2}", sdk_version):
                raise ValueError("Versiunea SDK din SDKSettings nu este numerică.")
            source = run / "main.c"
            data = runpy.run_path(str(Path(__file__).with_name("proof_api.py")))["SOURCE"].encode("utf-8")
            if hashlib.sha256(data).hexdigest() != SOURCE_SHA:
                raise ValueError("Sursa probei diferă de main.c din proiectul original.")
            source.write_bytes(data)
            result.update(sdk=str(sdk), sdk_version=sdk_version, source_sha256=SOURCE_SHA,
                          clang=str(clang.resolve()), ld=str(ld.resolve()))
            log.write((f"Mac: {model} ({build})\nXcode: 27.2 (27B52)\nmain.c SHA256: {SOURCE_SHA}\n"
                       f"SDK {sdk_version}: {sdk}\nclang: {clang.resolve()}\nld: {ld.resolve()}\n").encode())
            env = {key: os.environ[key] for key in ("HOME", "USER", "LOGNAME") if key in os.environ}
            env.update(PATH="/usr/bin:/bin:/usr/sbin:/sbin", LC_ALL="C", TMPDIR=str(run),
                       DEVELOPER_DIR=str(DEVELOPER), SDKROOT=str(sdk))
            obj, product = run / "main.o", run / "ProbaIntel"
            result["stage"] = "compile"
            run_logged([*tool_command(clang), "-v", "-target", "x86_64-apple-macos15.0",
                        "-isysroot", str(sdk), "-fno-modules", "-c", str(source), "-o", str(obj)],
                       run, env, log, 300)
            check_product(obj, 1)
            result["object_x86_64"] = True
            result["stage"] = "link"
            run_logged([*tool_command(ld), "-v", "-t", "-arch", "x86_64", "-platform_version",
                        "macos", "15.0", sdk_version, "-syslibroot", str(sdk), "-L" + str(sdk / "usr/lib"),
                        "-o", str(product), str(obj), "-lSystem"], run, env, log, 300)
            check_product(product, 2)
            result.update(executable_x86_64=True, product=str(product))
            result["stage"] = "run"
            n = secrets.randbelow(9000) + 100
            output = run_logged([str(product), str(n)], run, env, log, 30).splitlines()
            expected = f"model={model} arch=x86_64 n={n} sum={n*(n+1)//2}"
            if expected not in output or not any(s.startswith("compilator=") and len(s) > 11 for s in output):
                raise ValueError("Programul nu a confirmat compilatorul, modelul, arhitectura și suma.")
            result.update(ok=True, stage="complete", detail="\n".join(output))
    except (OSError, KeyError, ValueError, RuntimeError, struct.error, plistlib.InvalidFileException,
            subprocess.SubprocessError) as exc:
        result["detail"] = str(exc)
    return result

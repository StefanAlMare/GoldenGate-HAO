"""Replay the exact failed LLD invocation with the postboot-tested Golden Gate Apple linker."""
import hashlib
import json
import os
from pathlib import Path
import runpy
import secrets
import signal
import struct
import subprocess

HERE = Path(__file__).resolve().parent
CLT = Path("/Library/Developer/CommandLineTools")
XCODE = Path("/Applications/Xcode-27.2.app/Contents/Developer")
SDK = XCODE / "Platforms/MacOSX.platform/Developer/SDKs/MacOSX27.2.sdk"
LD = CLT / "usr/bin/ld"
MARKER = Path("/usr/lib/hao/toolchain-translation.json")
RUNTIME = Path("/usr/lib/hao/libhao.dylib")
LD_SHA = "07d3d026b2241a7758cd5735d5c65b99a2868a5950a713e27f040b82d97d684e"
RUNTIME_SHA = "59e5fdf95a166a5b30dbc6250eb3842400c3d24818d858fe69a16878c9021fcc"
RUNTIME_UUID = "C1882145-308C-39D5-9396-0ACE4AF7CE3B"
CLT_LTO_SHA = "153d65d2954c9b4275f8973f9bf056a9ac47f2cbe84ef99d9913b72e3ec7ed1f"
REPORT = "GoldenGate-Xcode-SwiftBuild-Intel-hl2ipnwl"
BUILD = Path("Proba-01/Build-cu-LLD")
OBJECT_DIR = Path("Obiecte/ProbaIntel.build/Debug/ProbaIntel.build/Objects-normal/x86_64")
ARGS_SHA = "41e9da060d3bbddde7ddf2f44c11dc85b7f2e6e4d2c7cabfc30299a38896f647"
OBJECT_SHA = "f3a0bcbf8b00c6498e9b187cfec4101e4b78d1e83012db16abd7469b91d74422"


def need(condition, msg):
    if not condition:
        raise RuntimeError(msg)


def sha(path):
    with path.open("rb") as f:
        return hashlib.file_digest(f, "sha256").hexdigest()


def load_original(desktop, target):
    # Both the captured arguments and the object are pinned to the failed physical run.
    for parent in (desktop, desktop / "xcode"):
        report = parent / REPORT
        build = report / BUILD
        raw_file = build / "Unelte/Linker.jsonl"
        if not raw_file.is_file():
            continue
        with raw_file.open() as stream:
            entry = json.loads(stream.readline(65536))
        raw = entry["original_args"]
        digest = hashlib.sha256(json.dumps(raw, ensure_ascii=False, separators=(",", ":")).encode()).hexdigest()
        need(entry["event"] == "start" and digest == ARGS_SHA,
             "Argumentele salvate diferă de cele citite în arhiva probei cu LLD.")
        state = json.loads((report / "Rezultate.json").read_bytes())
        need(state["uuid"] == "FD7D76B4-5E17-3D96-97F9-80BD8A3C9D95"
             and Path(state["serviciu"]).samefile(target), "Raportul anterior indică alt serviciu.")
        original = Path(raw[raw.index("-o") + 1]).parent.parent
        object_file = build / OBJECT_DIR / "main.o"
        listed = (build / OBJECT_DIR / "ProbaIntel.LinkFileList").read_text().splitlines()
        need(listed == [str(original / OBJECT_DIR / "main.o")] and sha(object_file) == OBJECT_SHA,
             "Obiectul Intel salvat diferă de cel produs în proiectul Xcode anterior.")
        return raw, original, build, object_file
    raise RuntimeError("Raportul cu obiectul original nu este disponibil pe Desktop sau în Desktop/xcode: " + REPORT)


def replay_args(raw, original, build, object_file, folder, use_clt_lto):
    args = list(raw)
    filelist = folder / "ProbaIntel.LinkFileList"
    filelist.write_text(str(object_file) + "\n")
    for opt, name in (("-o", "ProbaIntel"), ("-object_path_lto", "ProbaIntel_lto.o"),
                      ("-dependency_info", "ProbaIntel_dependency_info.dat"), ("-filelist", filelist.name)):
        args[args.index(opt) + 1] = str(folder / name)
    for i, arg in enumerate(args):
        if arg.startswith(("-L", "-F")) and Path(arg[2:]).is_relative_to(original):
            args[i] = arg[:2] + str(build / Path(arg[2:]).relative_to(original))
    if use_clt_lto:
        args[args.index("-lto_library") + 1] = str(CLT / "usr/lib/libLTO.dylib")
    return args


def run_link(args, folder, env):
    log = folder / "Link.log"
    with log.open("xb") as out:
        proc = subprocess.Popen([str(LD), *args], cwd=folder, env=env, stdin=subprocess.DEVNULL,
                                stdout=out, stderr=subprocess.STDOUT, start_new_session=True)
        try:
            return proc.wait(timeout=120)
        except (subprocess.TimeoutExpired, KeyboardInterrupt) as interrupted:
            try:
                os.killpg(proc.pid, signal.SIGKILL)
            except ProcessLookupError:
                pass
            proc.wait(timeout=10)
            if isinstance(interrupted, KeyboardInterrupt):
                raise
            return 124


def preflight(target, case, note):
    runpy.run_path(str(HERE / "service_view.py"))["_check_device"]()
    marker = json.loads(MARKER.read_bytes())["ld"]
    need(marker.get("kind") == "goldengate-clt-ld-production" and marker.get("path") == str(LD).lstrip("/")
         and marker.get("sha256") == LD_SHA and marker.get("runtime_uuid") == RUNTIME_UUID
         and marker.get("runtime_sha256") == RUNTIME_SHA and sha(LD) == LD_SHA and sha(RUNTIME) == RUNTIME_SHA,
         "Linkerul Apple CLT sau runtime-ul HAO instalat diferă de versiunea validată după restart.")
    raw, original, build, obj = load_original(Path.home() / "Desktop", target)
    folder = Path(case) / "Preflight-Apple"
    folder.mkdir(mode=0o700)
    plan = {"path": str(LD), "sha256": LD_SHA, "source": "Apple CLT 27.2 / Golden Gate postboot",
            "preflight": str(folder), "verified_object": str(obj), "sdk": str(SDK), "attempts": []}
    env = {**os.environ, "DEVELOPER_DIR": str(XCODE), "XCODE_DEVELOPER_DIR_PATH": str(XCODE),
           "SDKROOT": str(SDK)}
    lto = Path(raw[raw.index("-lto_library") + 1])
    clt_lto = CLT / "usr/lib/libLTO.dylib"
    for use_clt_lto in (False, True):
        if use_clt_lto and (not clt_lto.is_file() or lto.samefile(clt_lto)):
            break
        if use_clt_lto:
            candidate_sha = sha(clt_lto)
            if candidate_sha != CLT_LTO_SHA or sha(lto) == candidate_sha:
                break
        attempt = folder / ("LTO-CLT" if use_clt_lto else "LTO-Xcode")
        attempt.mkdir(mode=0o700)
        args = replay_args(raw, original, build, obj, attempt, use_clt_lto)
        note("Verific linkerul Apple CLT cu obiectul Xcode anterior | " + attempt.name)
        code = run_link(args, attempt, env)
        entry = {"argv": [str(LD), *args], "exit": code, "log": str(attempt / "Link.log")}
        plan["attempts"].append(entry)
        (folder / "Preflight.json").write_text(json.dumps(plan, indent=2) + "\n")
        if code:
            continue
        product = attempt / "ProbaIntel"
        with product.open("rb") as binary:
            magic, cpu, _, kind = struct.unpack("<IIII", binary.read(16))
        need((magic, cpu, kind) == (0xfeedfacf, 0x01000007, 2), "Linkerul CLT nu a produs un executabil Intel.")
        n = 100 + secrets.randbelow(9000)
        output = subprocess.check_output([str(product), str(n)], cwd=attempt, timeout=30, text=True)
        expected = f"model=MacBookPro9,1 arch=x86_64 n={n} sum={n*(n+1)//2}"
        need(expected in output.splitlines(), "Executabilul de preflight nu a confirmat suma pe MacBook.")
        entry.update(product=str(product), output=output.strip(), product_sha256=sha(product))
        if use_clt_lto:
            plan.update(liblto_from=str(lto), liblto_to=str(clt_lto))
        (folder / "Preflight.json").write_text(json.dumps(plan, indent=2) + "\n")
        note("Obiectul original a fost legat și programul a rulat | " + expected)
        return plan
    last = plan["attempts"][-1]
    with Path(last["log"]).open("rb") as log:
        log.seek(max(0, log.seek(0, os.SEEK_END) - 1600))
        tail = log.read().decode(errors="replace").strip()
    raise RuntimeError(f"Linkerul CLT nu a trecut proba obiectului original (cod {last['exit']}). "
                       + (tail[-720:] or str(folder / "Preflight.json")))

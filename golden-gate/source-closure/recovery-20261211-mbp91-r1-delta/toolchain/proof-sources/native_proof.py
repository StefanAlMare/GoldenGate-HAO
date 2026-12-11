"""Prove a fresh Xcode build using an actual Intel build-service process."""
import ctypes as C
import hashlib
import json
import os
from pathlib import Path
import plistlib
import re
import runpy
import shlex
import signal
import struct
import subprocess
import sys
import time
import uuid


HERE = Path(__file__).resolve().parent
INTEL = 0x01000007
TIMEOUT = 1130
NATIVE_LINK_TIMEOUT = 420
PRIOR_BATCH = "20261123T111618Z-dv1284f27d-ee87ff89"
PRIOR_UUID = "FD7D76B4-5E17-3D96-97F9-80BD8A3C9D95"
TIMEOUT_MESSAGE = "Buildul a depășit timpul de execuție al probei."
TOOLS = Path("/Applications/Xcode-27.2.app/Contents/Developer/Toolchains/XcodeDefault.xctoolchain/usr/bin")
SWITCHES = ("SWBBUILDSERVICE_PATH", "XCBBUILDSERVICE_PATH", "SWBBUILDSERVICE_BUNDLE_PATH",
            "XCBBUILDSERVICE_BUNDLE_PATH", "XCBUILD_LAUNCH_IN_PROCESS", "SWIFTBUILD_LAUNCH_IN_PROCESS")


def _need(condition, message):
    if not condition:
        raise ValueError(message)


def _service(path):
    path = Path(path).absolute()
    if path.is_dir():
        choices = ((path / "Contents/Info.plist", path / "Contents/MacOS"), (path / "Info.plist", path))
        for info, binaries in choices:
            if info.is_file():
                name = plistlib.loads(info.read_bytes()).get("CFBundleExecutable")
                _need(isinstance(name, str) and name not in ("", ".", "..") and Path(name).name == name,
                      "CFBundleExecutable invalid.")
                path = binaries / name
                break
    _need(path.is_file() and os.access(path, os.X_OK), "Serviciul ales nu are un executabil accesibil.")
    return path


def _intel_slices(path):
    """Inspect only Intel Mach-O load commands, including every Intel slice in a fat file."""
    length = path.stat().st_size
    result = []
    fat = {b"\xca\xfe\xba\xbe": (">", "5I"), b"\xbe\xba\xfe\xca": ("<", "5I"),
           b"\xca\xfe\xba\xbf": (">", "IIQQII"), b"\xbf\xba\xfe\xca": ("<", "IIQQII")}
    with path.open("rb") as stream:
        header = stream.read(8)
        if header[:4] in fat:
            order, fmt = fat[header[:4]]
            count = struct.unpack(order + "I", header[4:])[0]
            _need(0 < count <= 64, "Antet Mach-O universal invalid.")
            entry = struct.Struct(order + fmt)
            regions = []
            for _ in range(count):
                cpu, _, start, size, *_ = entry.unpack(stream.read(entry.size))
                if cpu == INTEL:
                    regions.append((start, size))
        else:
            regions = [(0, length)]
        for start, size in regions:
            _need(size >= 32 and start + size <= length, "Dimensiune Mach-O invalidă.")
            stream.seek(start)
            magic, cpu, subtype, kind, count, command_size, _, _ = struct.unpack("<8I", stream.read(32))
            _need((magic, cpu, kind) == (0xFEEDFACF, INTEL, 2), "Serviciul nu este un executabil Intel nativ.")
            _need(0 < count <= 65536 and 8*count <= command_size <= min(size-32, 16*1024**2),
                  "Tabela comenzilor Mach-O este invalidă.")
            commands = stream.read(command_size)
            pos = 0
            deps = []
            ident = None
            for _ in range(count):
                command, extent = struct.unpack_from("<II", commands, pos)
                _need(8 <= extent <= len(commands)-pos, "Comandă Mach-O invalidă.")
                if command == 0x1b and extent == 24:
                    ident = str(uuid.UUID(bytes=commands[pos+8:pos+24])).upper()
                if command in (0xc, 0x80000018, 0x8000001f, 0x20, 0x80000023):
                    offset = struct.unpack_from("<I", commands, pos+8)[0]
                    _need(24 <= offset < extent, "Nume de bibliotecă Mach-O invalid.")
                    deps.append(os.fsdecode(commands[pos+offset:pos+extent].split(b"\0", 1)[0]))
                pos += extent
            _need(pos == command_size and deps, "Tabela de dependențe a serviciului este incompletă.")
            _need(not any(Path(dep).name.lower().startswith("libhao") for dep in deps),
                  "Segmentul Intel încarcă HAO. Este un lansator pentru cod guest.")
            result.append({"cpu_subtype": subtype, "dependencies": deps, "uuid": ident})
    _need(result, "Serviciul FAT nu are segment x86_64.")
    return result


class ProcessTree:
    """Read child PIDs, post-exec path and CPU directly from libproc."""
    def __init__(self):
        lib = C.CDLL("/usr/lib/libproc.dylib")
        self.listpids = lib.proc_listpids
        self.listpids.argtypes = (C.c_uint32, C.c_uint32, C.c_void_p, C.c_int)
        self.listpids.restype = C.c_int
        self.pidpath = lib.proc_pidpath
        self.pidpath.argtypes = (C.c_int, C.c_void_p, C.c_uint32)
        self.pidpath.restype = C.c_int
        self.pidinfo = lib.proc_pidinfo
        self.pidinfo.argtypes = (C.c_int, C.c_int, C.c_uint64, C.c_void_p, C.c_int)
        self.pidinfo.restype = C.c_int

    def children(self, pid):
        storage = (C.c_int * 1024)()
        byte_count = self.listpids(6, pid, storage, C.sizeof(storage))  # PROC_PPID_ONLY
        return [p for p in storage[:max(0, byte_count)//C.sizeof(C.c_int)] if p > 0]

    def inspect(self, pid):
        path = C.create_string_buffer(4096)
        arch = (C.c_int * 2)()
        if (self.pidpath(pid, path, len(path)) <= 0 or
                self.pidinfo(pid, 19, 0, arch, C.sizeof(arch)) != C.sizeof(arch)):  # PROC_PIDARCHINFO
            return None
        return (Path(os.fsdecode(path.value)), *arch)


def _matching_process(kernel, client, target):
    queue = [(client, [client])]
    seen = {client}
    while queue and len(seen) < 2048:
        parent, chain = queue.pop()
        for pid in kernel.children(parent):
            if pid in seen:
                continue
            seen.add(pid)
            path = chain + [pid]
            info = kernel.inspect(pid)
            if info is not None and info[1] == INTEL:
                try:
                    if info[0].samefile(target):
                        return {"pid": pid, "path": str(info[0]), "cpu": "x86_64", "cpu_subtype": info[2],
                                "client_to_service_pids": path}
                except (FileNotFoundError, PermissionError):
                    pass
            queue.append((pid, path))
    return None


def _observe(service, report, args, timeout=TIMEOUT):
    kernel = ProcessTree()
    start = time.monotonic()
    match = None
    timed_out = False
    cleanup = []
    client = subprocess.Popen(args, start_new_session=True)
    try:
        while client.poll() is None:
            if not match:
                match = _matching_process(kernel, client.pid, service)
            if time.monotonic() - start >= timeout:
                timed_out = True
                raise TimeoutError(TIMEOUT_MESSAGE)
            time.sleep(0.2 if match else 0.05)
    finally:
        if client.poll() is None:
            # Only the process group created for this xcodebuild invocation.
            # After terminating the client, check the group for leftover workers.
            try:
                os.killpg(client.pid, signal.SIGTERM)
                deadline = time.monotonic() + 4
                while time.monotonic() < deadline:
                    client.poll()
                    try:
                        os.killpg(client.pid, 0)
                    except ProcessLookupError:
                        break
                    time.sleep(0.1)
                else:
                    os.killpg(client.pid, signal.SIGKILL)
            except ProcessLookupError:
                pass
            except OSError as error:
                cleanup.append(str(error))
            try:
                client.wait(timeout=5)
            except subprocess.TimeoutExpired:
                cleanup.append("Procesul client nu a confirmat oprirea.")
        report.write_text(json.dumps({"expected_path": str(service), "client_pid": client.pid,
                                      "build_exit": client.returncode, "native_process": match,
                                      "timed_out": timed_out, "timeout_seconds": timeout,
                                      "cleanup": cleanup}, ensure_ascii=False, indent=2) + "\n")
    return client.returncode if client.returncode >= 0 else 128-client.returncode


def _build_actions(build):
    compiled = linked = succeeded = False
    with (build / "Build.log").open(encoding="utf-8", errors="replace") as stream:
        for line in stream:
            text = line.strip()
            compiled |= text.startswith("CompileC ") and "main.c" in text
            linked |= text.startswith("Ld ") and "ProbaIntel" in text
            succeeded |= text == "** BUILD SUCCEEDED **"
    return {"compiled_main_c": compiled, "linked_ProbaIntel": linked, "build_succeeded": succeeded}


def _spawn_failure(build_log, tools):
    errors = r"(?:bad CPU type(?: in executable)?|exec format error)"
    start = (r"(?:unable to|failed to|cannot|could not|couldn.t)\s+(?:spawn|execute|launch|run)"
             r"""(?:\s+(?:the|a))?(?:\s+(?:process|command|executable|tool))?\s*[:=]?\s*[('"‘]?""")
    patterns = []
    for tool in (tools / "clang", tools / "ld"):
        for candidate in {str(tool), str(tool.resolve())}:
            literal = re.escape(candidate)
            patterns.append((tool.name, re.compile(
                rf"""(?:{start}{literal}['"’)]?(?=[\s:,(])[^/\n]{{0,128}}{errors}|"""
                rf"""{literal}['"’)]?\s*:\s*{errors}|posix_spawnp?\(['"]?{literal}['"]?\)"""
                rf"[^/\n]{{0,96}}{errors})", re.I)))
    found = None
    with build_log.open(encoding="utf-8", errors="replace") as log:
        for line in log:
            if re.search(r"unexpected service error|build system has crashed|connection (?:was )?invalidated",
                         line, re.I):
                return None
            if found is None:
                for name, pattern in patterns:
                    if pattern.search(line):
                        found = {"tool": name, "diagnostic": line.strip()[:1500]}
                        break
    return found


def _native_linker(target):
    target = Path(target).resolve(strict=True)
    root = next((d for d in target.parents if d.name.startswith("SwiftBuild-Surse-") and
                 d.parent.name == "Din-surse"), None)
    _need(root is not None, "Serviciul nu provine din compilarea Swift.org verificată.")
    run = root.parent.parent
    _need(run.parent == Path.home() / "Developer/GoldenGateToolchain" and run.name.startswith("Proba-SwiftBuild-Intel-"),
          "Directorul serviciului diferă de experimentul privat.")
    record = json.loads((root / "Compilare.json").read_bytes())
    directory = run / "Swift-org/Swift-6.4.2.xctoolchain/usr/bin"
    _need(record.get("tag") == "swift-6.4.2-RELEASE" and record.get("commit") == "2d847030c63961cb1cf8cbb6ad2bc7245fdfeb09"
          and Path(record["executable"]).samefile(target) and any(
              v.get("stage") == "complete" and v.get("hello_x86_64") is True
              and v.get("compiler") == str(directory) and Path(v["executable"]).samefile(target)
              for v in record.get("attempts", [])) and any(v.get("bin") == str(directory) and
              v.get("native_host") is True and v.get("version") == [6, 4, 2] for v in record.get("compilers", [])),
          "Compilare.json nu leagă acest serviciu de toolchain-ul Intel Swift.org 6.4.2.")
    linker = directory / "ld64.lld"
    _need(linker.resolve(strict=True) == directory / "lld" and os.access(linker, os.X_OK),
          "ld64.lld nu identifică executabilul privat lld.")
    _need(any((s["cpu_subtype"] & 0xffffff) in (0, 3) for s in _intel_slices(linker)),
          "Linkerul Mach-O LLD nu oferă segmentul Intel potrivit.")
    if not any(s["uuid"] == PRIOR_UUID for s in _intel_slices(target)):
        raise ValueError("Serviciul Intel diferă de cel observat în arhiva probei.")
    subprocess.run(["/usr/bin/codesign", "--verify", "--strict", str(linker.resolve(strict=True))],
                   check=True, timeout=90, capture_output=True)
    version = subprocess.check_output(["/usr/bin/arch", "-x86_64", str(linker), "--version"],
                                      stderr=subprocess.STDOUT, text=True, timeout=20).strip()
    _need(re.search(r"\bLLD\s+\d", version, re.I), "Linkerul Intel nu a confirmat versiunea LLD.")
    with linker.open("rb") as stream:
        return {"path": str(linker), "sha256": hashlib.file_digest(stream, "sha256").hexdigest(),
                "version": version, "source": "Swift.org 6.4.2", "service": str(target)}


def _forward_ld(directory, args):
    """Record the linker selected by this build and preserve the Apple driver's arguments."""
    plan = json.loads((directory / "Plan.json").read_bytes())["trigger"]
    apple = plan["mode"] == "validated-apple-linker"
    linker = plan["apple_linker" if apple else "native_linker"]
    command = [linker["path"]] if apple else ["/usr/bin/arch", "-x86_64", linker["path"]]
    forwarded = list(args)
    if apple:
        original, substitute = linker.get("liblto_from"), linker.get("liblto_to")
        if substitute and "-lto_library" in args:
            index = args.index("-lto_library") + 1
            _need(args.count("-lto_library") == 1 and index < len(args) and args[index] == original,
                  "Argumentul libLTO din proiect diferă de cel care a trecut proba.")
            forwarded[index] = substitute
    else:
        # Mach-O LLD accepts a numeric -O level and Apple's driver supplies -Os.
        forwarded = [arg for arg in args if arg != "-Os"]
    output = args[args.index("-o") + 1] if "-o" in args else None
    log = directory / "Linker.jsonl"
    with log.open("a", encoding="utf-8") as out:
        print(json.dumps({"event": "start", "linker": linker["path"], "command": command,
                          "original_args": args, "forwarded_args": forwarded}, ensure_ascii=False), file=out)
    proc = subprocess.run(command + forwarded)
    result = {"event": "finish", "exit": proc.returncode, "output": output}
    if apple and proc.returncode == 0 and output is not None and "-dependency_info" in args:
        dep = Path(args[args.index("-dependency_info") + 1])
        result.update(dependency_info=str(dep), dependency_info_bytes=dep.stat().st_size if dep.is_file() else 0)
    with log.open("a", encoding="utf-8") as out:
        print(json.dumps(result), file=out)
    if proc.returncode == 0 and output:
        with (directory / "Invocari.log").open("a") as out:
            print("apple-ld" if apple else "ld64.lld", os.getpid(), sep="\t", file=out)
    return proc.returncode if proc.returncode >= 0 else 128 - proc.returncode



def _wrappers(build, reason):
    directory = build / "Unelte"
    directory.mkdir(mode=0o700)
    command = runpy.run_path(str(HERE / "toolchain.py"))["tool_command"]
    originals = {name: command(TOOLS / name) for name in ("clang", "ld")}
    native_link = reason.get("mode") == "native-linker"
    apple_link = reason.get("mode") == "validated-apple-linker"
    link_only = native_link or apple_link or reason.get("mode") == "link-only"
    if not link_only:
        _need(originals[reason["tool"]][:2] == ["/usr/libexec/hao", "--"],
              "Executabilul semnalat are deja segment Intel. Reîncercarea prin HAO nu este justificată.")
    trace = directory / "Invocari.log"
    trace.touch(mode=0o600, exist_ok=False)
    if native_link or apple_link:
        path = directory / ("ld64.lld" if native_link else "ld")
        dispatch = [sys.executable, "-I", "-B", "-S", str(Path(__file__).resolve()), "--forward-ld", str(directory)]
        path.write_text("#!/bin/sh\nexec " + shlex.join(dispatch) + ' "$@"\n')
        path.chmod(0o700)
    selected = directory / ("ld64.lld" if native_link else "ld")
    for name, args, flag in (("cc", originals["clang"], "-c"),
                             ("link-driver", [*originals["clang"], "--ld-path=" + str(selected)], "-o"),
                             ("ld", originals["ld"], "-o")):
        if (link_only and name == "cc") or ((native_link or apple_link) and name == "ld"):
            continue
        script = ("#!/bin/sh\n" + f"for arg do if [ \"$arg\" = {shlex.quote(flag)} ]; then\n"
                  + f"  printf '%s\\t%s\\n' {shlex.quote(name)} \"$$\" >> {shlex.quote(str(trace))} || exit 125\n"
                  + "  break\nfi\ndone\nexec " + shlex.join(args) + ' "$@"\n')
        path = directory / name
        path.write_text(script, encoding="utf-8")
        path.chmod(0o700)
    (directory / "Plan.json").write_text(json.dumps({"trigger": reason, "original_commands": originals},
                                                    ensure_ascii=False, indent=2) + "\n")
    return directory


def _wrap_args(args, directory):
    args = list(args)
    apple_cc = "CC=" + str(TOOLS / "clang")
    _need(args.count(apple_cc) == 1 and args[-1] == "build", "Comanda probei nu identifică compilatorul original.")
    plan = json.loads((directory / "Plan.json").read_bytes())
    if plan["trigger"].get("mode") not in ("link-only", "native-linker", "validated-apple-linker"):
        args[args.index(apple_cc)] = "CC=" + str(directory / "cc")
    # Apple's Ld build step passes driver arguments. The selected Apple clang
    # interprets them and calls the linker selected for this proof.
    args.insert(-1, "LD=" + str(directory / "link-driver"))
    return args


def _attempt(service, case, note, retry=None):
    report = None
    try:
        runpy.run_path(str(HERE / "service_view.py"))["_check_device"]()
        case = Path(case).resolve(strict=True)
        _need(case.is_dir() and case.stat().st_uid == os.getuid(), "Este necesar dosarul privat al probei.")
        target = _service(service)
        slices = _intel_slices(target)
        native_link = bool(retry and retry.get("mode") == "native-linker")
        apple_link = bool(retry and retry.get("mode") == "validated-apple-linker")
        name = {"native-linker": "Build-cu-LLD", "validated-apple-linker": "Build-cu-LD-Apple"}.get(
            retry.get("mode"), "Build-cu-HAO") if retry else "Build"
        build = case / name
        build.mkdir(mode=0o700)
        report = build / "Proces.json"
        wrappers = _wrappers(build, retry) if retry else None
        api = runpy.run_path(str(HERE / "proof_api.py"))
        original_build = api["build"]
        def use_service(folder, project, prefix, developer, sdk, env):
            cleaned = {k: v for k, v in env.items() if k not in SWITCHES}
            cleaned.update(SWBBUILDSERVICE_PATH=str(target), XCBBUILDSERVICE_PATH=str(target))
            observe = [sys.executable, "-I", "-B", "-S", str(Path(__file__).resolve()),
                       "--observe-wrapped" if wrappers else "--observe", str(target), str(report), *prefix]
            return original_build(folder, project, observe, developer, sdk, cleaned)
        # This function's globals belong only to our fresh run_path namespace.
        api["proof"].__globals__["build"] = use_service
        with (build / "Verificare.txt").open("x", encoding="utf-8", buffering=1) as log:
            def emit(line):
                print(line, file=log)
                if not line.startswith("REUȘIT:"):
                    note(line)
            api["proof"](build, emit)
        process = json.loads(report.read_bytes())["native_process"]
        actions = _build_actions(build)
        product = build / "Produse/ProbaIntel"
        with product.open("rb") as stream:
            product_sha = hashlib.file_digest(stream, "sha256").hexdigest()
        evidence = {"service": str(target), "intel_slices": slices, "active_service": process, **actions,
                    "product": str(product), "product_sha256": product_sha, "physical_run_verified": True}
        if wrappers:
            used = {line.split("\t")[0] for line in (wrappers / "Invocari.log").read_text().splitlines()}
            evidence["wrapper_actions"] = sorted(used)
        _need(process, "Serviciul Intel ales nu a fost observat în descendenții procesului acestui build.")
        _need(all(actions.values()), "Jurnalul nu confirmă toate etapele CompileC, Ld și BUILD SUCCEEDED.")
        if wrappers:
            expected = {"ld64.lld", "link-driver"} if native_link else {"ld", "link-driver"}
            if apple_link:
                expected = {"apple-ld", "link-driver"}
            if retry.get("mode") not in ("native-linker", "link-only", "validated-apple-linker"):
                expected.add("cc")
            _need(expected <= used, "Jurnalul nu confirmă toate uneltele la reîncercare.")
            if native_link or apple_link:
                records = [json.loads(s) for s in (wrappers / "Linker.jsonl").read_text().splitlines()]
                _need(any(r.get("event") == "finish" and r.get("exit") == 0 and r.get("output") == str(product)
                          for r in records), "Linkerul nu a confirmat producerea executabilului proiectului.")
                evidence["linker"] = retry["apple_linker" if apple_link else "native_linker"]
                if apple_link:
                    # Verify the real linker saw Xcode's newly compiled object and
                    # produced dependency tracking for this build, independently of preflight.
                    starts = [r for r in records if r.get("event") == "start" and "-o" in r.get("forwarded_args", [])
                              and r["forwarded_args"][r["forwarded_args"].index("-o") + 1] == str(product)]
                    _need(starts, "Nu am găsit argumentele linkării produsului final.")
                    actual = starts[-1]["forwarded_args"]
                    objroot = (build / "Obiecte").resolve(strict=True)
                    filelist = Path(actual[actual.index("-filelist") + 1]).resolve(strict=True)
                    _need(filelist.is_relative_to(objroot), "Lista de obiecte nu aparține proiectului nou.")
                    objects = [Path(row).resolve(strict=True) for row in filelist.read_text().splitlines()]
                    _need(len(objects) == 1 and objects[0].name == "main.o" and objects[0].is_relative_to(objroot),
                          "Lista de linkare nu identifică noul obiect main.o.")
                    runpy.run_path(str(HERE / "toolchain.py"))["check_product"](objects[0], 1)
                    if "-dependency_info" in actual:
                        dep = Path(actual[actual.index("-dependency_info") + 1])
                        _need(dep.resolve().is_relative_to(objroot) and any(
                            r.get("output") == str(product) and r.get("exit") == 0
                            and r.get("dependency_info") == str(dep) and r.get("dependency_info_bytes", 0) > 0
                            for r in records), "Linkerul nu a produs fișierul de dependențe cerut de Xcode.")
                        evidence["dependency_info"] = str(dep)
                    evidence["main_object"] = str(objects[0])
                note("Legare confirmată cu " + evidence["linker"]["path"])
        (build / "Proba-nativa.json").write_text(json.dumps(evidence, ensure_ascii=False, indent=2) + "\n")
        note(f"CONFIRMAT | {process['path']} (PID {process['pid']}, x86_64). ProbaIntel a fost compilat, legat și rulat.")
        return 0, None
    except (OSError, RuntimeError, ValueError, struct.error, KeyError, subprocess.SubprocessError,
            plistlib.InvalidFileException) as error:
        reason = None
        if report is not None and report.is_file():
            try:
                details = json.loads(report.read_bytes())
                observed = details.get("native_process")
                if observed:
                    note(f"Proces Intel observat | PID {observed['pid']} | {observed['path']}")
                    if not retry and observed.get("cpu") == "x86_64" and (details.get("build_exit") or 0) > 0:
                        reason = _spawn_failure(report.parent / "Build.log", TOOLS)
                        if reason:
                            reason["first_service_pid"] = observed["pid"]
            except (OSError, ValueError, KeyError):
                pass
        if report and retry and retry.get("mode") in ("native-linker", "validated-apple-linker"):
            log = report.parent / "Build.log"
            if log.is_file():
                with log.open(errors="replace") as stream:
                    for line in stream:
                        if re.search(r"(?i)(?:ld64\.lld|lld|ld|clang): (?:error:|unknown|library|framework|symbol|file |fatal|ignoring)|^TimeoutError:", line.strip()):
                            note("Diagnostic de linkare | " + line.strip()[:600])
                            break
        note("Proba nativă s-a oprit | " + str(error))
        return 1, reason


def test(service: Path, case: Path, note, *, confirmed_native_link=False, confirmed_apple_link=False):
    """Return success only with live native service, fresh build and verified Intel program."""
    if confirmed_apple_link:
        target = _service(service)
        linker = runpy.run_path(str(HERE / "apple_replay.py"))["preflight"](target, case, note)
        reason = {"mode": "validated-apple-linker", "tool": "ld", "service": str(target),
                  "prior_batch": "20261123T115032Z-dv1284f27d-786508cd", "apple_linker": linker}
        note("Construiesc proiectul cu Xcode 27.2 și linkerul Apple verificat | " + linker["path"])
        code, _ = _attempt(target, case, note, retry=reason)
        return code
    if confirmed_native_link:
        target = _service(service)
        linker = _native_linker(target)
        reason = {"mode": "native-linker", "tool": "ld", "service": str(target),
                  "service_uuid": PRIOR_UUID, "prior_batch": PRIOR_BATCH, "native_linker": linker}
        note("Compilez proiectul cu Apple clang din Xcode 27.2 și leg cu " + linker["version"] + " (x86_64).")
        code, _ = _attempt(target, case, note, retry=reason)
        return code
    code, reason = _attempt(service, case, note)
    if reason:
        note("Buildul inițial a raportat: " + reason["diagnostic"])
        note("Încerc o singură dată același proiect cu uneltele Apple selectate prin lansatoare private.")
        code, _ = _attempt(service, case, note, retry=reason)
    return code


if __name__ == "__main__":
    if sys.argv[1:2] in (["--native-ld"], ["--forward-ld"]) and len(sys.argv) >= 3:
        sys.exit(_forward_ld(Path(sys.argv[2]), sys.argv[3:]))
    if len(sys.argv) < 6 or sys.argv[1] not in ("--observe", "--observe-wrapped"):
        sys.exit("Invocare internă a observatorului așteptată.")
    runpy.run_path(str(HERE / "service_view.py"))["_check_device"]()
    report = Path(sys.argv[3])
    args = sys.argv[4:]
    timeout = TIMEOUT
    if sys.argv[1] == "--observe-wrapped":
        plan = json.loads((report.parent / "Unelte/Plan.json").read_bytes())
        if plan["trigger"].get("mode") in ("native-linker", "validated-apple-linker"):
            timeout = NATIVE_LINK_TIMEOUT
        args = _wrap_args(args, report.parent / "Unelte")
        print("xcodebuild | " + shlex.join(args), flush=True)
    sys.exit(_observe(Path(sys.argv[2]), report, args, timeout))

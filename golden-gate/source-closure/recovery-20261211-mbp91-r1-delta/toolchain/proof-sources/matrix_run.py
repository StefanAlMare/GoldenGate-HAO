"""Build independent language and framework projects in the verified MacBook Xcode session."""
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
import tempfile
import time

HERE = Path(__file__).resolve().parent
LIMIT = 360
PROBLEMS = (OSError, RuntimeError, ValueError, KeyError, IndexError, TypeError,
            struct.error, plistlib.InvalidFileException, subprocess.SubprocessError)


def module(name):
    return runpy.run_path(str(HERE / (name + ".py")))


def need(condition, message):
    if not condition:
        raise RuntimeError(message)


def save(path, value):
    temp = path.with_suffix(".tmp")
    temp.write_text(json.dumps(value, indent=2, ensure_ascii=False) + "\n")
    temp.replace(path)


def baseline(native, desktop, replay):
    service, plan, proof = module("gui_proof")["choose"]([], desktop, native, module("discovery"))
    need(plan and plan.get("mode") == "validated-apple-linker", "Lipsește proba reușită cu linkerul Apple CLT.")
    ld = plan["apple_linker"]
    need(ld["path"] == str(replay["LD"]) and ld["sha256"] == replay["LD_SHA"] and
         replay["sha"](replay["LD"]) == ld["sha256"] and
         replay["sha"](replay["RUNTIME"]) == replay["RUNTIME_SHA"],
         "Linkerul sau runtime-ul actual diferă de cel validat.")
    if ld.get("liblto_to"):
        need(replay["sha"](Path(ld["liblto_to"])) == replay["CLT_LTO_SHA"],
             "Biblioteca LTO selectată de proba anterioară s-a schimbat.")
    return service, plan, proof


def arguments(folder, case, case_id, wrappers, api):
    dev = api["DEVELOPER"]
    tools = dev / "Toolchains/XcodeDefault.xctoolchain/usr/bin"
    args = ["/usr/bin/nice", "-n", "10", "/usr/libexec/hao", "--", str(dev / "usr/bin/xcodebuild"),
            "-project", case["project"], "-scheme", case["scheme"], "-configuration", "Debug",
            "-derivedDataPath", str(folder / "DerivedData"), "-destination", api["DESTINATION"],
            "-sdk", str(dev / "Platforms/MacOSX.platform/Developer/SDKs/MacOSX27.2.sdk"), "-jobs", "1",
            "ARCHS=x86_64", "EXCLUDED_ARCHS=", "ONLY_ACTIVE_ARCH=NO", "CODE_SIGNING_ALLOWED=NO",
            "COMPILER_INDEX_STORE_ENABLE=NO", "ENABLE_DEBUG_DYLIB=NO",
            "CONFIGURATION_BUILD_DIR=" + str(folder / "Produse"),
            "OBJROOT=" + str(folder / "Obiecte"), "CC=" + str(tools / "clang"),
            "CPLUSPLUS=" + str(tools / "clang++"), "CXX=" + str(tools / "clang++"),
            "LD=" + str(wrappers / "link-driver"), "LDPLUSPLUS=" + str(wrappers / "link-driver")]
    if case_id == "swift":
        args.extend(["SWIFT_EXEC=" + str(tools / "swiftc"),
                     "OTHER_SWIFT_FLAGS=$(inherited) -ld-path=" + str(wrappers / "ld")])
    return args + ["build"]


def compile_evidence(folder, case, case_id, api):
    swift = case_id == "swift"
    tools = api["DEVELOPER"] / "Toolchains/XcodeDefault.xctoolchain/usr/bin"
    accepted = {str(tools / "swiftc")} if swift else {str(tools / "clang"), str(tools / "clang++")}
    compiler = None
    compile_step = linked = success = False
    diagnostics = []
    with (folder / "Build.log").open(errors="replace") as stream:
        for line in stream:
            s = line.strip()
            if not s:
                continue
            if swift:
                compile_step |= s.startswith(("SwiftCompile ", "CompileSwift ", "SwiftDriver Compilation ")) and (
                    case["input"] in s or "normal x86_64" in s)
            else:
                compile_step |= s.startswith("CompileC ") and case["input"] in s and "x86_64" in s
            linked |= s.startswith("Ld ") and case["target"] in s
            success |= s == "** BUILD SUCCEEDED **"
            if not compiler and line[:1].isspace() and any(tool in line for tool in accepted):
                try:
                    args = shlex.split(s)
                except ValueError:
                    continue
                if (swift and ("-module-name" in args or "-frontend" in args)) or (not swift and "-c" in args):
                    compiler = next((tool for tool in args if tool in accepted), None)
            if len(diagnostics) < 6 and (re.search(r'(?i)(?:fatal |^|: )error:',s) or
                                         "unexpected service error" in s.lower()):
                text = s[:600]
                if text not in diagnostics:
                    diagnostics.append(text)
    return {"compiler": compiler, "compile_step": compile_step, "link_step": linked,
            "build_succeeded": success, "diagnostics": diagnostics}


def check_link(folder, case, plan):
    product = folder / "Produse" / case["binary"]
    path = folder / "Unelte/Linker.jsonl"
    need(path.is_file(), "Nu a fost observat linkerul proiectului.")
    rows = [json.loads(line) for line in path.read_text().splitlines() if line]
    matched = [r for r in rows if r.get("event") == "start" and
               r.get("linker") == plan["apple_linker"]["path"] and "-o" in r.get("forwarded_args", []) and
               r["forwarded_args"][r["forwarded_args"].index("-o") + 1] == str(product)]
    need(matched and any(r.get("event") == "finish" and r.get("output") == str(product)
                         and r.get("exit") == 0 for r in rows), "Nu este confirmată linkarea produsului final.")
    args = matched[-1]["forwarded_args"]
    root = (folder / "Obiecte").resolve(strict=True)
    if "-filelist" in args:
        listing = Path(args[args.index("-filelist") + 1]).resolve(strict=True)
        need(listing.is_relative_to(root), "Lista de obiecte nu aparține buildului curent.")
        objs = [Path(row) for row in listing.read_text().splitlines() if row]
    else:
        objs = [Path(a) for a in args if a.endswith(".o") and Path(a).is_absolute()]
    need(objs and all(o.resolve(strict=True).is_relative_to(root) for o in objs),
         "Lipsesc obiectele compilate în directorul actual.")
    check = module("toolchain")["check_product"]
    for obj in objs:
        check(obj, 1)
    return {"linker": matched[-1]["linker"], "objects": [o.name for o in objs]}


def run_case(folder, case_id, api, cases, service, plan, env):
    case = cases["prepare"](folder, case_id, api, api["DEVELOPER"])
    native = module("native_proof")
    wrappers = native["_wrappers"](folder, plan)
    args = arguments(folder, case, case_id, wrappers, api)
    cmd = [sys.executable, "-I", "-B", "-S", str(Path(__file__).resolve()), "--observe",
           str(service), str(folder / "Proces.json"), *args]
    with (folder / "Build.log").open("x") as stream:
        stream.write("$ " + shlex.join(args) + "\n")
        stream.flush()
        # _observe manages the sole private xcodebuild process group and writes
        # its status. Forward Ctrl+C to that helper so it can clean up its group.
        proc = subprocess.Popen(cmd, env=env, stdout=stream, stderr=subprocess.STDOUT, cwd=folder,
                                start_new_session=True)
        try:
            proc.wait(timeout=LIMIT + 40)
        except (KeyboardInterrupt, subprocess.TimeoutExpired):
            if proc.poll() is None:
                proc.send_signal(signal.SIGINT)
                try:
                    proc.wait(timeout=15)
                except subprocess.TimeoutExpired:
                    proc.kill()
                    proc.wait(timeout=5)
            raise
    evidence = compile_evidence(folder, case, case_id, api)
    evidence["build_exit"] = proc.returncode
    if (folder / "Proces.json").is_file():
        evidence["process"] = json.loads((folder / "Proces.json").read_text())
    save(folder / "Dovezi.json", evidence)
    need(not evidence.get("process", {}).get("timed_out"), f"Buildul a depășit {LIMIT} s. Vezi Build.log.")
    need(proc.returncode == 0, "xcodebuild a ieșit cu " + str(proc.returncode) + ". "
         + " | ".join(evidence["diagnostics"][:3]))
    need(evidence["process"].get("native_process") and evidence["compiler"] and
         all(evidence[k] for k in ("compile_step", "link_step", "build_succeeded")),
         "Jurnalul nu confirmă procesul și toate etapele de compilare.")
    evidence.update(check_link(folder, case, plan))
    evidence["product"] = cases["verify_product"](case, folder / "Produse")
    save(folder / "Dovezi.json", evidence)
    return evidence


def main():
    module("service_view")["_check_device"]()
    if sys.argv[1:2] == ["--observe"]:
        return module("native_proof")["_observe"](Path(sys.argv[2]), Path(sys.argv[3]), sys.argv[4:], LIMIT)
    need(len(sys.argv) == 1, "Proba nu necesită argumente locale.")
    os.umask(0o077)
    desktop = Path.home() / "Desktop"
    root = Path(tempfile.mkdtemp(prefix="GoldenGate-Xcode-Matrice-", dir=desktop))
    results = {"model": "MacBookPro9,1", "system_build": "26B131", "cases": {}}
    env = os.environ.copy()
    with (root / "Rezultat.txt").open("x", buffering=1) as report:
        def note(s):
            print(s, flush=True)
            print(s, file=report)
        note("Raport " + str(root))
        try:
            native, api, cases = module("native_proof"), module("proof_api"), module("matrix_cases")
            dev = api["DEVELOPER"]
            version = plistlib.loads((dev.parent / "version.plist").read_bytes())
            need(version.get("ProductBuildVersion") == "27B52", "Versiunea Xcode diferă de 27B52.")
            service, plan, proof = baseline(native, desktop, module("apple_replay"))
            results.update(xcode_build="27B52", prior_proof=proof, service=str(service), linker=plan["apple_linker"]["path"])
            for key in (*native["SWITCHES"], "TOOLCHAINS", "XCODE_XCCONFIG_FILE", "ARCHFLAGS",
                        "SDKROOT", "CC", "LD", "SWIFT_EXEC", "LDPLUSPLUS", "HAO_EXEC"):
                env.pop(key, None)
            env.update(DEVELOPER_DIR=str(dev), XCODE_DEVELOPER_DIR_PATH=str(dev),
                       SWBBUILDSERVICE_PATH=str(service), XCBBUILDSERVICE_PATH=str(service))
            for case_id in cases["CASE_IDS"]:
                folder = root / case_id
                folder.mkdir(mode=0o700)
                status = {"status": "running"}
                results["cases"][case_id] = status
                save(root / "Rezultate.json", results)
                note("Compilez " + case_id + " | " + str(folder / "Build.log"))
                start = time.monotonic()
                try:
                    evidence = run_case(folder, case_id, api, cases, service, plan, env)
                    status.update(status="passed", verified_product=evidence["product"])
                    note("Confirmat " + case_id + " | " + str(evidence["product"]))
                except PROBLEMS as exc:
                    status.update(status="failed", reason=str(exc))
                    note("Oprit " + case_id + " | " + str(exc))
                status["seconds"] = round(time.monotonic() - start, 1)
                save(root / "Rezultate.json", results)
            code = int(any(case["status"] != "passed" for case in results["cases"].values()))
        except KeyboardInterrupt:
            code = 130
            results["cancelled"] = True
        except PROBLEMS as exc:
            code = 1
            results["error"] = str(exc)
            note("Oprit | " + str(exc))
        results["exit"] = code
        save(root / "Rezultate.json", results)
        note("TERMINAT | cod=" + str(code))
        return code


if __name__ == "__main__":
    try:
        sys.exit(main())
    except (KeyboardInterrupt, TimeoutError) as error:
        sys.exit(str(error) or "Oprit de utilizator.")

"""Optional interactive GUI proof on the MacBook following a confirmed CLI proof."""
import hashlib
import json
import os
from pathlib import Path
import plistlib
import runpy
import secrets
import struct
import subprocess
import sys
import tempfile
import threading
import time


APP = Path("/Applications/Xcode.app")
BAD_REPORT = (OSError, RuntimeError, KeyError, ValueError, TypeError, AttributeError, struct.error)


def module(name):
    return runpy.run_path(str(Path(__file__).resolve().with_name(name + ".py")))


def need(test, text):
    if not test:
        raise RuntimeError(text)


def load(path):
    return json.loads(path.read_bytes())


def required_tools(retry):
    if retry.get("mode") == "validated-apple-linker":
        return {"link-driver", "apple-ld"}
    if retry.get("mode") == "native-linker":
        return {"link-driver", "ld64.lld"}
    return {"ld", "link-driver"} if retry.get("mode") == "link-only" else {"cc", "ld", "link-driver"}


def newest_first(files):
    ordered = []
    for file in files:
        try:
            ordered.append((file.stat().st_mtime_ns, file))
        except OSError:
            continue
    return [file for _, file in sorted(ordered, reverse=True)]


def successful(report, native, discovery):
    run = load(report / "Rezultate.json")
    need(run.get("cod") == 0 and run.get("stadiu") == "terminat" and
         (run.get("client"), run.get("sursa")) == ("Xcode 27.2 (27B52)", "swift-6.4.2-RELEASE"),
         "Lipsește un build CLI confirmat pentru Xcode 27.2 și serviciul Swift Build 6.4.2.")
    target = Path(run["serviciu"]).resolve(strict=True)
    info = discovery["inspect_service"](target)
    need(info["eligible"] and info["native_uuid"] and info["native_uuid"] == run["uuid"],
         "Serviciul de acum diferă de cel testat.")
    native["_intel_slices"](target)
    for record in newest_first(report.glob("Proba-*/Build*/Proba-nativa.json")):
        try:
            origin = load(record.parents[1] / "Origine.json")
            if not origin["eligible"] or origin["native_uuid"] != run["uuid"] or not Path(origin["path"]).samefile(target):
                continue
            result = load(record)
            if not all(result.get(k) is True for k in ("compiled_main_c", "linked_ProbaIntel", "build_succeeded", "physical_run_verified")):
                continue
            process = result["active_service"]
            chain = process["client_to_service_pids"]
            if (process["cpu"] != "x86_64" or len(chain) < 2 or chain[-1] != process["pid"] or
                    not Path(result["service"]).samefile(target) or not Path(process["path"]).samefile(target)):
                continue
            retry = None
            plan = record.parent / "Unelte/Plan.json"
            if plan.is_file() or "wrapper_actions" in result:
                retry = load(plan)["trigger"]
                if not required_tools(retry) <= set(result["wrapper_actions"]):
                    continue
            if origin.get("sha256"):
                with target.open("rb") as stream:
                    if hashlib.file_digest(stream, "sha256").hexdigest() != origin["sha256"]:
                        continue
            return target, retry, str(record)
        except BAD_REPORT:
            continue
    raise RuntimeError("Nu există dovada serviciului Intel și a rulării produsului în acest raport.")


def choose(argv, desktop, native, discovery):
    need(len(argv) <= 1, "Opțional, indică un singur director de raport CLI.")
    if argv:
        return successful(Path(argv[0]).expanduser().resolve(strict=True), native, discovery)
    files = (file for root in (desktop, desktop / "xcode") for file in
             root.glob("GoldenGate-Xcode-SwiftBuild-Intel-*/Rezultate.json"))
    for file in newest_first(files):
        try:
            return successful(file.parent, native, discovery)
        except BAD_REPORT:
            continue
    raise RuntimeError("Pe Desktop și în Desktop/xcode lipsește un raport complet pentru serviciul Intel actual.")


def applications(single, pid):
    return json.loads(single["output"]("/usr/bin/osascript", "-l", "JavaScript", "-e", single["APPS"], str(pid)))


def xcode_open(single):
    names = subprocess.check_output(["/bin/ps", "-U", str(os.getuid()), "-o", "comm="], text=True, timeout=10)
    if any(Path(line.strip()).name in ("GoldenGateStart", "Xcode") for line in names.splitlines()):
        return True
    for name in ("current_single.json", "current.json"):
        file = single["SESSIONS"] / name
        if file.exists():
            state = load(file)
            if state.get("stamp") and single["stamp"](state["pid"]) == state["stamp"]:
                return True
    return bool(applications(single, 0))


def single_gui(single, desk, state):
    pid = state["pid"]
    rows = applications(single, pid)
    return (len(rows) == 1 and rows[0]["pid"] == pid and rows[0]["path"] in (str(APP), str(single["GUEST_BUNDLE"]))
            and single["stamp"](pid) == state["stamp"] and desk.exec_confirmed(pid))


def project(folder, api, native, retry):
    file = api["prepare"](folder)
    nonce = secrets.token_hex(16)
    code = folder / "main.c"
    text = code.read_text()
    need(text.count("    return 0;") == 1, "Șablonul probei C a fost schimbat.")
    code.write_text(text.replace("    return 0;", f'    puts("GUI-{nonce}");\n    return 0;'))
    settings = {"CONFIGURATION_BUILD_DIR": str(folder / "Produse"), "OBJROOT": str(folder / "Obiecte"),
                "COMPILER_INDEX_STORE_ENABLE": "NO", "CC": str(native["TOOLS"] / "clang")}
    wrapper_dir = None
    if retry is not None:
        wrapper_dir = native["_wrappers"](folder, retry)
        settings["LD"] = str(wrapper_dir / "link-driver")
        if "cc" in required_tools(retry):
            settings["CC"] = str(wrapper_dir / "cc")
    pbx = file / "project.pbxproj"
    text = pbx.read_text()
    anchor = "PRODUCT_NAME = ProbaIntel;"
    need(text.count(anchor) == 1, "Șablonul proiectului a fost schimbat.")
    lines = " ".join(key + " = " + json.dumps(value, ensure_ascii=False) + ";" for key, value in settings.items())
    pbx.write_text(text.replace(anchor, anchor + " " + lines))
    return file, nonce, wrapper_dir


def check_product(folder, nonce, wrappers):
    product = folder / "Produse/ProbaIntel"
    objs = list((folder / "Obiecte").rglob("main.o"))
    need(product.is_file() and any(p.is_file() for p in objs), "Lipsește produsul sau obiectul main.o din proba nouă.")
    with product.open("rb") as handle:
        header = handle.read(16)
    need(len(header) == 16, "Antetul Mach-O al produsului este incomplet.")
    magic, cpu, _, file_type = struct.unpack("<4I", header)
    need((magic, cpu, file_type) == (0xfeedfacf, 0x01000007, 2), "Produsul nu este Mach-O x86_64.")
    n = secrets.randbelow(9000) + 100
    output = subprocess.check_output([str(product), str(n)], cwd=folder, timeout=30, text=True)
    need(f"GUI-{nonce}" in output.splitlines() and
         f"model=MacBookPro9,1 arch=x86_64 n={n} sum={n*(n+1)//2}" in output.splitlines(),
         "Executabilul nu confirmă proiectul GUI și calculul pe MacBook.")
    if wrappers:
        used = {line.split("\t")[0] for line in (wrappers / "Invocari.log").read_text().splitlines()}
        expected = required_tools(load(wrappers / "Plan.json")["trigger"])
        need(expected <= used and ("cc" in expected or "cc" not in used),
             "Uneltele observate nu corespund probei CLI reușite.")
    return {"product": str(product), "objects": list(map(str, objs)), "output": output.strip()}


def main(argv):
    module("service_view")["_check_device"]()
    need(sys.stdin.isatty(), "Proba GUI necesită Terminalul interactiv al MacBook-ului.")
    info = plistlib.loads((APP / "Contents/Info.plist").read_bytes())
    need((info.get("CFBundleIdentifier"), info.get("CFBundleExecutable"), info.get("GoldenGateSingleEntry")) ==
         ("ro.goldengate.xcode-single", "GoldenGateStart", 2) and info.get("LSMultipleInstancesProhibited") is True,
         "Aplicația din Applications nu este lansatorul Golden Gate cu o singură instanță.")
    native, api, single = module("native_proof"), module("proof_api"), module("single_verify")
    target, retry, evidence = choose(argv, Path.home() / "Desktop", native, module("discovery"))
    print("Raportul CLI verificat este " + evidence, flush=True)
    while xcode_open(single):
        input("Salvează documentele și închide Xcode cu ⌘Q pe MacBook. Apoi apasă Return aici. ")
    current = single["SESSIONS"] / "current_single.json"
    previous = load(current)["session"] if current.is_file() else ""
    folder = Path(tempfile.mkdtemp(prefix="GoldenGate-Proba-GUI-", dir=Path.home() / "Desktop"))
    file, nonce, wrappers = project(folder, api, native, retry)
    linker = "implicit al Xcode"
    if retry:
        linker = "Swift.org 6.4.2 ld64.lld x86_64" if retry.get("mode") == "native-linker" else "Apple ld"
    record = {"project": str(file), "service": str(target), "cli_proof": evidence, "linker": linker, "confirmed": False}
    try:
        # The installed entry execs Xcode/HAO in the same Finder-registered PID.
        env = {k: v for k, v in os.environ.items() if k not in native["SWITCHES"]}
        env.update(SWBBUILDSERVICE_PATH=str(target), XCBBUILDSERVICE_PATH=str(target))
        subprocess.run(["/usr/bin/open", "--env", "SWBBUILDSERVICE_PATH=" + str(target),
                        "--env", "XCBBUILDSERVICE_PATH=" + str(target), str(APP)],
                       env=env, timeout=30, check=True)
        until = time.monotonic() + 300
        state, _ = single["wait_state"](previous, until)
        pid, desk = state["pid"], single["Desktop"]()
        while not single_gui(single, desk, state):
            need(time.monotonic() < until and single["stamp"](pid) == state["stamp"],
                 "Lansatorul nu a confirmat o singură instanță Xcode cu identitatea sesiunii noi.")
            time.sleep(1)
        record.update(gui_pid=pid, gui_stamp=state["stamp"], gui_session=state["session"])
        print("În Xcode pe MacBook, apasă ⌘O, apoi ⌘⇧G și deschide proiectul de mai jos.\n" + str(file), flush=True)
        input("Selectează schema ProbaIntel și My Mac. Înainte de a compila, apasă Return aici. ")
        need(not (folder / "Produse/ProbaIntel").exists(), "Proiectul a fost deja compilat înainte de observare.")
        stop, errors, observations = threading.Event(), [], {}
        def watch():
            try:
                kernel = native["ProcessTree"]()
                while not stop.is_set():
                    found = native["_matching_process"](kernel, pid, target)
                    if found:
                        observations.setdefault("first", found)
                        if (folder / "Produse/ProbaIntel").is_file():
                            observations["with_new_product"] = found
                            return
                    stop.wait(0.2)
            except Exception as exc:
                errors.append(str(exc))
        t = threading.Thread(target=watch, daemon=True)
        t.start()
        try:
            answer = input("În fereastra proiectului apasă ⌘B. Când Xcode afișează Build Succeeded, tastează DA aici.\n"
                           "Dacă afișează o eroare, copiază mesajul aici. ").strip()
        finally:
            stop.set()
            t.join(timeout=5)
        record.update(user_result=answer, observed_services=observations)
        need(answer.upper() == "DA", "Xcode nu a confirmat reușita pentru această probă.")
        need(single_gui(single, desk, state), "Xcode nu mai are o singură instanță cu identitatea inițială.")
        need(observations.get("with_new_product"),
             "Serviciul nativ nu a fost observat în aceeași sesiune Xcode la apariția produsului nou. "
             + " ".join(errors))
        record.update(check_product(folder, nonce, wrappers), confirmed=True)
        print(f"Proba ⌘B a reușit cu serviciul Intel și linkerul {linker}. Produsul a rulat pe MacBook.", flush=True)
    except (OSError, RuntimeError, ValueError, KeyError, subprocess.SubprocessError, KeyboardInterrupt, EOFError) as exc:
        record["error"] = str(exc) or type(exc).__name__
        raise
    finally:
        (folder / "Proba-GUI.json").write_text(json.dumps(record, indent=2, ensure_ascii=False) + "\n")
        print("Raport GUI " + str(folder / "Proba-GUI.json"), flush=True)


if __name__ == "__main__":
    try:
        main(sys.argv[1:])
    except (*BAD_REPORT, subprocess.SubprocessError, KeyboardInterrupt, EOFError) as exc:
        sys.exit("Proba GUI s-a oprit. " + str(exc))

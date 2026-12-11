#!/usr/bin/env python3
"""Verify and optionally rebuild the historical MBP9,1 Step 3 hardware artifact.
No installation, disk modification, mounting, signing, or EFI operations.
Run with user-supplied, lawfully obtained, unmodified historical inputs.
"""
import argparse
import hashlib
import json
import os
from pathlib import Path
import stat
import subprocess
import sys

HERE = Path(__file__).resolve().parent
M = json.loads((HERE / "STEP3-BUILD-CONTRACT.json").read_text())

def require(condition, message):
    if not condition:
        raise SystemExit("HOLD: " + message)

def digest(path):
    h = hashlib.sha256()
    with Path(path).open("rb") as f:
        for chunk in iter(lambda: f.read(1024 * 1024), b""):
            h.update(chunk)
    return h.hexdigest()

def verify_sources(root):
    tool = root / "tools/oclp-hardware"
    for rel, expected in M["source_files"].items():
        p = tool / rel
        require(p.is_file() and not p.is_symlink() and digest(p) == expected,
                "source mismatch: " + rel)
    print("PASS: 10 exact source digests")

def inventory(root):
    found = {}
    for folder, dirs, names in os.walk(root, followlinks=False):
        for name in sorted(dirs + names):
            p = Path(folder) / name
            rel = p.relative_to(root).as_posix()
            if rel == "build.json":
                continue
            st = p.lstat()
            mode = stat.S_IMODE(st.st_mode)
            if stat.S_ISLNK(st.st_mode):
                found[rel] = dict(type="symlink", target=os.readlink(p), mode=mode)
            elif stat.S_ISREG(st.st_mode):
                found[rel] = dict(type="file", sha256=digest(p), mode=mode)
            elif not stat.S_ISDIR(st.st_mode):
                raise SystemExit("HOLD: unexpected file type: " + rel)
    return found

def verify_artifact(out):
    require(out.is_dir() and not out.is_symlink(), "artifact directory missing")
    expected = M["files"]
    actual = inventory(out)
    missing = sorted(expected.keys() - actual.keys())
    extra = sorted(actual.keys() - expected.keys())
    different = sorted(k for k in expected.keys() & actual.keys()
                       if expected[k] != actual[k])
    print(json.dumps({"expected": len(expected), "actual": len(actual),
                      "missing": missing, "extra": extra, "different": different},
                     indent=2))
    require(not (missing or extra or different), "artifact content/type/mode mismatch")
    record = json.loads((out / "build.json").read_text())
    require(record["oclp_source_commit"] == M["oclp_source_commit"], "OCLP source mismatch")
    require(record["donor_policy"] == M["donor_policy"], "donor policy mismatch")
    for key in ("psp_archive", "rsr_repair"):
        require(record["inputs"][key]["sha256"] == M["inputs"][key]["sha256"],
                "recorded input mismatch: " + key)
    print("PASS: 400 regular-file SHA-256/modes + 4 symlink targets/modes.")
    print("Build-only comparison. Generated receipt metadata and mtime excluded; no boot claim.")

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--out", type=Path, required=True)
    parser.add_argument("--verify-only", action="store_true")
    parser.add_argument("--worktree", type=Path)
    parser.add_argument("--psp-root", type=Path)
    parser.add_argument("--psp-archive", type=Path)
    parser.add_argument("--rsr-repair", type=Path)
    a = parser.parse_args()
    out = a.out.expanduser().absolute()
    require(not out.is_symlink(), "output is a symlink")
    if a.verify_only:
        verify_artifact(out)
        return
    require(sys.platform == "darwin" and sys.version_info[:2] == (3, 14),
            "build requires macOS and Python 3.14")
    require(os.geteuid() != 0, "run without sudo")
    require(all((a.worktree, a.psp_root, a.psp_archive, a.rsr_repair)),
            "provide worktree, PSP root/archive and RSRRepair")
    root, psp, dmg, rsr = (p.expanduser().resolve() for p in
                            (a.worktree, a.psp_root, a.psp_archive, a.rsr_repair))
    out = out.resolve()
    require(not out.exists(), "output must not exist")
    require(not out.is_relative_to(root) and not out.is_relative_to(psp),
            "use a separate scratch output outside worktree and PSP")
    require(not any(out.is_relative_to(Path(p)) for p in
                    ("/System", "/Library", "/private", "/Volumes", "/Applications")),
            "use a scratch directory under your home directory")
    actual_commit = subprocess.check_output(
        ["git", "-C", str(root), "rev-parse", "HEAD"], text=True).strip()
    require(actual_commit == M["source_commit"], "historical worktree commit mismatch")
    verify_sources(root)
    require(psp.is_dir(), "expanded PSP root missing")
    for name, path in (("psp_archive", dmg), ("rsr_repair", rsr)):
        require(path.is_file() and digest(path) == M["inputs"][name]["sha256"],
                "input digest mismatch: " + name)
    profile = root / "tools/oclp-hardware/profiles/mbp91.json"
    data = json.loads(profile.read_text())
    for entry in data["entries"]:
        relative = Path(entry["support_package_relative_path"])
        require(not relative.is_absolute() and ".." not in relative.parts,
                "unsafe support package relative path")
        require((psp / relative).exists(), "missing PSP entry: " + str(relative))
    print("PASS: exact source and historical input digests")
    subprocess.run([sys.executable, "-I", "-B", str(root / "tools/oclp-hardware/make"),
                    "build", "--profile", str(profile), "--psp-root", str(psp),
                    "--psp-archive", str(dmg), "--rsr-repair", str(rsr),
                    "--out", str(out)], cwd=root, check=True)
    verify_artifact(out)

if __name__ == "__main__":
    main()

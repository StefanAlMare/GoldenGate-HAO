#!/usr/bin/env python3
"""Reconstruct received historical RT4 text only, in a new directory. Never execute it."""
import argparse, hashlib, json, shutil, subprocess
from pathlib import Path
HERE = Path(__file__).resolve().parent
def sha(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()
def check(p, digest):
    if sha(p) != digest:
        raise SystemExit("SHA-256 mismatch: " + str(p))
def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    output = args.output.resolve()
    repo = HERE.parents[3]
    if output.exists() or output.is_relative_to(repo) or repo.is_relative_to(output):
        raise SystemExit("Use a new directory outside the repository.")
    patch = shutil.which("gpatch") or shutil.which("patch")
    if not patch or "GNU patch" not in subprocess.check_output([patch, "--version"], text=True):
        raise SystemExit("GNU patch required (gpatch on macOS).")
    m = json.loads((HERE / "REPLAY.json").read_text())
    output.mkdir(parents=True, mode=0o700)
    previous = None
    for v in m["variants"]:
        material = HERE / v["representation"]
        check(material, v["representation_sha256"])
        target = output / (v["version"] + ".command.txt")
        if previous is None:
            shutil.copyfile(material, target)
        else:
            shutil.copyfile(previous, target)
            subprocess.run([patch, "--batch", "--forward", "--fuzz=0",
                            "--no-backup-if-mismatch", str(target), str(material)], check=True)
        check(target, v["sha256"])
        if target.stat().st_size != v["bytes"]:
            raise SystemExit("Size mismatch: " + str(target))
        target.chmod(0o600)
        print("PASS", v["version"], v["sha256"])
        previous = target
    print("Source-only reconstruction complete; do not execute historical wrappers.")
if __name__ == "__main__":
    main()

#!/usr/bin/env python3
"""Verify project files and prepared upstream trees for the R3 export."""
import hashlib
import json
from pathlib import Path
import subprocess
import sys

ROOT = Path(__file__).resolve().parent
EXPORT = ROOT / "export"
BLOCK = 1024 * 1024

def checked_path(relative):
    p = Path(relative)
    if p.is_absolute() or ".." in p.parts or not p.parts:
        raise ValueError(f"Unsafe manifest path: {relative}")
    q = EXPORT / p
    if not q.resolve().is_relative_to(EXPORT.resolve()):
        raise ValueError(f"Path outside export: {relative}")
    if any((EXPORT / Path(*p.parts[:i])).is_symlink()
           for i in range(1, len(p.parts) + 1)):
        raise ValueError(f"Symlink refused: {relative}")
    return q

def digest(paths, total, sink=None):
    sha256 = hashlib.sha256()
    sha1 = hashlib.sha1(f"blob {total}".encode("ascii") + bytes([0]))
    n = 0
    for p in paths:
        if not p.is_file():
            raise ValueError(f"Missing regular file: {p}")
        with p.open("rb") as f:
            while True:
                block = f.read(BLOCK)
                if not block:
                    break
                n += len(block)
                sha256.update(block)
                sha1.update(block)
                if sink is not None:
                    sink.write(block)
    if n != total:
        raise ValueError(f"Size mismatch: {paths[0]} ({n} != {total})")
    return sha256.hexdigest(), sha1.hexdigest()

def verify_record(record, paths):
    a, b = digest(paths, record["size"])
    if a != record["sha256"] or b != record["git_sha"]:
        raise ValueError(f"Digest mismatch: {record['path']}")

def main():
    manifest = json.loads((ROOT / "PUBLICATION-INTEGRITY.json").read_text())
    for item in manifest["individual"]:
        verify_record(item, [checked_path(item["path"])])
    print(f"Individual files: {len(manifest['individual'])} PASS")
    prepare = ROOT.parents[2] / "tools/upstream/prepare.py"
    subprocess.run([sys.executable, str(prepare), "--check",
                    "hao-runtime-e0422273", "hao-runtime-f3abab48"], check=True)
    print("Original split archive byte identities remain in PUBLICATION-INTEGRITY.json and Git history.")
    print("This verifies source data, not a macOS build or hardware qualification.")

if __name__ == "__main__":
    main()

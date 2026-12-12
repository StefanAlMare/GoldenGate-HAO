#!/usr/bin/env python3
"""Replay a pinned HAO source tree in a NEW empty directory. Never install."""
import argparse
import hashlib
import json
import os
import sys
from pathlib import Path, PurePosixPath
import shutil
import subprocess
import tempfile

HERE = Path(__file__).resolve().parent
REPO = HERE.parents[2]
def sha(p):
    with p.open("rb") as f:
        h = hashlib.sha256()
        for block in iter(lambda: f.read(1024 * 1024), b""):
            h.update(block)
    return h.hexdigest()
def repo_path(name):
    rel = PurePosixPath(name)
    if rel.is_absolute() or ".." in rel.parts:
        raise ValueError("Unsafe repo path: " + name)
    p = REPO.joinpath(*rel.parts)
    if not p.resolve().is_relative_to(REPO) or not p.is_file():
        raise ValueError("Missing or escaping repo path: " + name)
    return p
def verify(p, expected):
    if sha(p) != expected:
        raise ValueError("SHA-256 mismatch: " + str(p))
def tree_hash(root):
    paths = sorted((p for p in root.rglob("*")
                    if p.is_file() and not p.is_symlink()
                    and p.relative_to(root).parts[0] != "build"),
                   key=lambda p: os.fsencode(p.relative_to(root).as_posix()))
    h = hashlib.sha256()
    for p in paths:
        h.update(sha(p).encode("ascii") + b"  ./" +
                 os.fsencode(p.relative_to(root).as_posix()) + b"\n")
    return h.hexdigest()
def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("variant", choices=("R3", "L1", "L2"))
    parser.add_argument("output", type=Path, help="New directory, outside the checkout")
    args = parser.parse_args()
    output = args.output.resolve()
    if output.exists() or output.is_relative_to(REPO) or REPO.is_relative_to(output):
        raise SystemExit("Use a new directory outside the checkout.")
    m = json.loads((HERE / "RUNTIME-REPLAY.json").read_text())
    target = m["checkpoints"][args.variant]
    entries = m["patches"][:target["through"]]
    for e in entries:
        verify(repo_path(e["path"]), e["sha256"])
    dependency = m["upstream_source"]["prepared_dependency"]
    subprocess.run([sys.executable, str(REPO / "tools/upstream/prepare.py"), "--check", dependency], check=True)
    output.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(prefix="gg-source-", dir=output.parent) as tmp:
        src = Path(tmp) / "src"
        shutil.copytree(REPO / ".upstream-cache" / dependency, src)
        checkpoints = {v["through"]: v for v in m["checkpoints"].values()}
        checkpoints.update({v["through"]: v for v in m["intermediate"]})
        for e in entries:
            changes = repo_path(e["path"])
            subprocess.run(["git", "apply", "--check", "-p1", str(changes)], cwd=src, check=True)
            subprocess.run(["git", "apply", "-p1", str(changes)], cwd=src, check=True)
            if e["order"] in checkpoints:
                cp = checkpoints[e["order"]]
                got = tree_hash(src)
                expected = cp.get("tree_sha256") or cp["tree_sha256_prefix"]
                if not got.startswith(expected):
                    raise ValueError("Tree digest mismatch at step %d: %s" % (e["order"], got))
                print("Verified source checkpoint", e["order"], got)
        os.rename(src, output)
    print("Source replay completed:", output)
    print("No compile, signing, installation, EFI write or physical acceptance performed.")
if __name__ == "__main__":
    main()

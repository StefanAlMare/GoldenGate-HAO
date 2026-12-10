#!/usr/bin/env python3
"""Replay a pinned HAO source tree in a NEW empty directory. Never install."""
import argparse
import hashlib
import json
import os
from pathlib import Path, PurePosixPath
import shutil
import subprocess
import tarfile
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
def unpack(archive, dest):
    with tarfile.open(archive, "r:gz") as t:
        for member in t.getmembers():
            p = PurePosixPath(member.name)
            if p.is_absolute() or ".." in p.parts:
                raise ValueError("Unsafe archive path")
            if not (member.isdir() or member.isfile()):
                raise ValueError("Archive link or special file refused: " + member.name)
        t.extractall(dest, filter="data")
def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("variant", choices=("R3", "L1", "L2"))
    parser.add_argument("output", type=Path, help="New directory, outside the checkout")
    args = parser.parse_args()
    output = args.output.resolve()
    if output.exists() or output.is_relative_to(REPO) or REPO.is_relative_to(output):
        raise SystemExit("Use a new directory outside the checkout.")
    patch = shutil.which("gpatch") or shutil.which("patch")
    if not patch or "GNU patch" not in subprocess.check_output([patch, "--version"], text=True):
        raise SystemExit("GNU patch required (gpatch on macOS).")
    m = json.loads((HERE / "RUNTIME-REPLAY.json").read_text())
    target = m["checkpoints"][args.variant]
    entries = m["patches"][:target["through"]]
    for e in entries:
        verify(repo_path(e["path"]), e["sha256"])
    output.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(prefix="gg-source-", dir=output.parent) as tmp:
        work = Path(tmp)
        archive = work / "source.tar.gz"
        with archive.open("wb") as out:
            for part in m["upstream_archive"]["parts"]:
                p = repo_path(part["path"])
                if p.stat().st_size != part["size"]:
                    raise ValueError("Part size mismatch")
                with p.open("rb") as src:
                    shutil.copyfileobj(src, out)
        verify(archive, m["upstream_archive"]["sha256"])
        src = work / "src"
        src.mkdir()
        unpack(archive, src)
        if not (src / "Makefile").exists():
            children = list(src.iterdir())
            if len(children) != 1 or not (children[0] / "Makefile").is_file():
                raise ValueError("Unexpected upstream source root")
            src = children[0]
        checkpoints = {v["through"]: v for v in m["checkpoints"].values()}
        checkpoints.update({v["through"]: v for v in m["intermediate"]})
        for e in entries:
            subprocess.run([patch, "-p1", "--batch", "--forward", "--fuzz=0",
                            "--no-backup-if-mismatch", "-i", str(repo_path(e["path"]))],
                           cwd=src, check=True, env={**os.environ, "LC_ALL": "C"})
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

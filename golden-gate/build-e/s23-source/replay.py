#!/usr/bin/env python3
"""Verify the S24 register, optionally materialize isolated source trees. No device I/O."""
import argparse
import hashlib
import json
from pathlib import Path
import shutil
import subprocess
import sys

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "reproduction"))
from replay_runtime import REPO, repo_path, sha, tree_hash, verify


def check(ok, message):
    if not ok:
        raise ValueError(message)


def read(name):
    return json.loads((HERE / name).read_text(encoding="utf-8"))


def references():
    for name, row in read("SOURCES.json")["inputs"].items():
        verify(repo_path(str(HERE.relative_to(REPO) / name)), row["sha256"])
    registry = read("REGISTRY.json")
    rows = registry["active_records"]
    for field, count in (("id", 68), ("reference", 68), ("index", 69)):
        check(len(rows) == 69 and len({r[field] for r in rows}) == count, field)
    check(not registry["deployable"] and not registry["automatic_activation"], "scope")
    for row in rows:
        path = repo_path(row["reference"])
        verify(path, row["reference_sha256"])
        data = path.read_bytes()
        oid = hashlib.sha1(b"blob %d\0" % len(data) + data).hexdigest()
        check(oid == row["git_blob"], row["reference"])
        for group in row["families"]:
            for name in registry["families"][group]:
                repo_path(name)
    labels = {r["index"]: (r["revision"], r["classification_label"].split()[-1]) for r in rows}
    for i, pair in {12: ("G5-adapter-r1", "G5"), 94: ("G6-K1o-r1", "G6"),
                    29: ("r1", "r2"), 30: ("r0", "r1"), 38: ("r1", "r3"), 62: ("r2", "r3")}.items():
        check(labels[i] == pair, str(i))
    print("S24: 69 references verified (SHA-256 and Git blob), 68 IDs, 68 paths")


def apply(path, cwd, reverse=False):
    args = ["git", "apply", "--whitespace=nowarn", "-p1"]
    if reverse:
        args.append("--reverse")
    subprocess.run(args + ["--check", str(path)], cwd=cwd, check=True)
    subprocess.run(args + [str(path)], cwd=cwd, check=True)


def identity(base, out, spec):
    target = out / "identity"
    src = target / "src"
    src.mkdir(parents=True)
    for name in ("main.c", "process_identity.c", "oslog.c"):
        shutil.copyfile(base / "src" / name, src / name)
    for entry in spec["identity"]:
        apply(repo_path(entry["path"]), target)
        verify(src / "process_identity.c", entry["expected_c"])
    for name, path in spec["identity_headers"].items():
        verify(repo_path(path), spec["header_sha256"][name])
        shutil.copyfile(repo_path(path), src / name)
    s19 = HERE.parent / "s19-source/sources/04-identitate-r5k-CF-IDENTITY-r3/src"
    original = HERE.parent / "s9-source/src/native_bundle_identity-r5i.gg.c"
    verify(original, spec["identity_outputs"]["r5i"])
    for rev, delta in [("r5j", HERE / "sources/identity/r5i-r5j.patch"),
                       ("r5k", s19 / "r5j-la-r5k.diff")]:
        result = target / (rev + ".c")
        subprocess.run(["patch", "-s", "-f", "-o", str(result), str(original)],
                       stdin=delta.open("rb"), cwd=target, check=True)
        verify(result, spec["identity_outputs"][rev])
        original = result
    check(original.read_bytes() == (s19 / "native_bundle_identity-r5k.gg.c").read_bytes(), "r5k")
    shutil.copyfile(original, src / "native_bundle_identity.gg.c")
    print("Identity: MODA + CF r3 and r5i -> r5j -> r5k verified")


def materialize(base, out, spec):
    check(not out.exists() and not out.is_relative_to(REPO) and not out.is_relative_to(base),
          "Choose a new directory outside the checkout and input")
    check(not any(p.is_symlink() for p in base.rglob("*")), "Use a pristine source export")
    check(tree_hash(base) == spec["input_sha256"], "Unexpected upstream source export")
    out.mkdir(parents=True)
    src = out / "L17"
    shutil.copytree(base, src, ignore=shutil.ignore_patterns("build", ".git"))
    steps = spec["patches"]
    for step in steps:
        key = step["number"]
        apply(repo_path(step["path"]), src)
        if key in spec["after_patch"]:
            got = tree_hash(src)
            check(got == spec["after_patch"][key], "Tree after " + key + ": " + got)
            print(key, got, flush=True)
    verify(src / "src/jit.c", spec["jit_sha256"])
    back = out / "reverse"
    shutil.copytree(src, back)
    apply(repo_path(steps[-1]["path"]), back, True)
    check(tree_hash(back) == spec["after_patch"]["38"], "Reverse 30")
    apply(repo_path(steps[-2]["path"]), back, True)
    # Check every residual. Build a separate view, leaving the reverse tree untouched.
    residual = set(spec["reverse_empty"])
    for name in residual:
        check((back / name).is_file() and (back / name).stat().st_size == 0, name)
    view = out / "L13"
    for path in back.rglob("*"):
        rel = path.relative_to(back)
        if path.is_file() and rel.as_posix() not in residual:
            (view / rel).parent.mkdir(exist_ok=True, parents=True)
            shutil.copyfile(path, view / rel)
    check(tree_hash(view) == spec["after_patch"]["37"], "Reverse 38")
    print("Reverse: L16 exact, L13 exact after excluding four verified empty test files")
    identity(base, out, spec)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--source", type=Path, help="Pristine hao-runtime export")
    parser.add_argument("--out", type=Path, help="New directory for source replay")
    args = parser.parse_args()
    if bool(args.out) != bool(args.source):
        parser.error("--source and --out are paired")
    references()
    spec = read("REPLAY.json")
    order = [*range(1, 22), 26, 27, 28, 29, *range(31, 39), 30]
    check([s["number"] for s in spec["patches"]] == [f"{i:02}" for i in order], "Patch order")
    for entry in spec["patches"] + spec["identity"]:
        verify(repo_path(entry["path"]), entry["sha256"])
    if args.source:
        materialize(args.source.resolve(), args.out.resolve(), spec)


if __name__ == "__main__":
    main()

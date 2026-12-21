#!/usr/bin/env python3
"""Read-only S26 audit. With --source, replay in memory. --out creates a NEW tree only."""
import argparse
import ast
from collections import Counter
import hashlib
import json
from pathlib import Path, PurePosixPath
import re

HERE = Path(__file__).resolve().parent
REPO = HERE.parents[2]


def require(test, label):
    if not test:
        raise ValueError(label)


def sha(data):
    return hashlib.sha256(data).hexdigest()


def read(name):
    return json.loads((HERE / name).read_bytes())


def checked_path(root, name):
    rel = PurePosixPath(name)
    require(not rel.is_absolute() and ".." not in rel.parts, name)
    p = root / rel
    require(p.resolve() == p and p.is_file(), name)
    return p


def tree_hash(files):
    return sha(b"".join((sha(data) + "  ./" + name + "\n").encode()
                        for name, data in sorted(files.items())))


def apply_delta(files, delta):
    """Apply a unified diff with complete context, no fuzz and no subprocess."""
    parts = delta.splitlines(keepends=True)
    pos = 0
    count = 0
    while pos < len(parts):
        if not parts[pos].startswith(b"--- "):
            pos += 1
            continue
        before = parts[pos][4:].split()[0]
        if not parts[pos+1].startswith(b"+++ "):
            raise ValueError("Invalid patch header")
        path = parts[pos+1][4:].split()[0].decode().split("/", 1)[1]
        if before != b"/dev/null" and before.decode().split("/", 1)[1] not in (path, "b/" + path):
            raise ValueError("Unexpected rename")
        if not path or path.startswith("/") or ".." in path.split("/"):
            raise ValueError(path)
        pos += 2
        lines = files.get(path, b"").splitlines(keepends=True)
        result = []
        cursor = 0
        while pos < len(parts) and parts[pos].startswith(b"@@ "):
            match = re.match(rb"@@ -(\d+)(?:,(\d+))? \+(\d+)(?:,(\d+))? @@", parts[pos])
            start, n, new_start, m = [int(x) if x is not None else 1 for x in match.groups()]
            pos += 1
            old, new = [], []
            while len(old) < n or len(new) < m:
                line = parts[pos]
                if line[:1] not in (b" ", b"-", b"+"):
                    raise ValueError((path, pos))
                if line[:1] != b"+":
                    old.append(line[1:])
                if line[:1] != b"-":
                    new.append(line[1:])
                pos += 1
            index = start - int(n != 0)
            if lines[index:index+n] != old:
                offsets = [i for i in range(cursor, len(lines)-n+1)
                           if lines[i:i+n] == old]
                if len(offsets) != 1:
                    raise ValueError((path, start, offsets[:5]))
                index = offsets[0]
            if index < cursor or index > len(lines) or len(new) != m:
                raise ValueError((path, index))
            result.extend(lines[cursor:index])
            result.extend(new)
            cursor = index+n
            count += 1
        files[path] = b"".join(result + lines[cursor:])
    if not count:
        raise ValueError("No changes")
    return count


def check_aot(data):
    items = {}
    for line in data.decode().splitlines():
        if line.startswith("#"):
            continue
        digest, size, name = line.split()
        require(re.fullmatch(r"[a-f0-9]{64}", digest) and name not in items and
                "/" not in name and int(size) > 0, name)
        items[name] = (int(size), digest)
    names = {k[:-4] for k in items if k.endswith(".aot")}
    require(len(names) and len(items) == 3 * len(names), "AOT triplet count")
    for stem in names:
        key = stem + ".aot9"
        require(items[key + ".sha256"] == (32, sha(bytes.fromhex(items[key][1]))), key)
    print("AOT manifest only:", len(names), "triplets,", sum(s for s, d in items.values()), "bytes")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--source", type=Path, help="Pristine export of the pinned runtime")
    parser.add_argument("--out", type=Path, help="New isolated output directory")
    parser.add_argument("--aot-manifest", type=Path, help="Optional local manifest, not the caches")
    args = parser.parse_args()
    require(not args.out or args.source, "--out requires --source")
    manifest = read("SOURCES.json")
    for name, info in manifest["files"].items():
        data = checked_path(HERE, name).read_bytes()
        require(len(data) == info["bytes"] and sha(data) == info["sha256"], name)
        if name.endswith(".py"):
            ast.parse(data, filename=name)
    refs = manifest["references"]
    for name, info in refs.items():
        data = checked_path(REPO, name).read_bytes()
        oid = hashlib.sha1(b"blob %d\0" % len(data) + data).hexdigest()
        require(sha(data) == info["sha256"] and oid == info["git_blob"], name)
    registry = read("REGISTRY.json")
    rows = registry["active_records"]
    require(not registry["deployable"] and not registry["automatic_activation"], "scope")
    require([r["position"] for r in rows] == list(range(1, 70)), "positions")
    require(len({r["id"] for r in rows}) == 68 and
            len({(r["id"], r["revision"]) for r in rows}) == 69, "IDs and revisions")
    require(Counter(r["layer"] for r in rows) == {"HAO": 55, "Cryptex": 11, "Data": 3}, "layers")
    for r in rows:
        require(all(p in refs for p in [r["reference"], *r["related"]]), r["id"])
        require(all(all(r[lang].get(k) for k in ("name", "location", "effect"))
                    for lang in ("en", "ro")), r["id"])
    s5 = read("evidence/S5.json")
    require(len(s5["range_sizes"]) == 10 and sum(s5["range_sizes"]) == 113, "S5 ranges")
    prefix = "dyld_shared_cache_x86_64"
    binaries = [prefix] + [f"{prefix}.{n:02}" for n in range(1, 10)]
    require(sorted(s5["readback"]["checks"]["1_semnaturi"]) == binaries,
            "S5 signed cache files")
    require(s5["pack"]["family_files"] == binaries + [prefix + ".atlas", prefix + ".map"],
            "S5 cache family and supporting files")
    require(s5["readback"]["verdict"] == s5["pack"]["verdict"] == "PASS" and
            s5["pack"]["compared"] == 8171 and s5["pack"]["differences"] == 0,
            "reported S5 receipts")
    spec = read("REPLAY.json")
    order = [*range(1, 22), *range(26, 30), *range(31, 39), 30, 40, 41, 42]
    require([int(p["number"]) for p in spec["patches"]] == order, "runtime order")
    require(all(refs[p["path"]]["sha256"] == p["sha256"] for p in spec["patches"]), "runtime hashes")
    print("S26: 69 records, 68 IDs, 55 HAO / 11 Cryptex / 3 Data")
    print(len(refs), "file references verified. S5 receipt checked. No hardware tested.")
    if args.aot_manifest:
        check_aot(args.aot_manifest.read_bytes())
    if not args.source:
        return
    root = args.source.resolve(strict=True)
    require(root.is_dir(), "expected source directory")
    files, modes = {}, {}
    for p in root.rglob("*"):
        rel = p.relative_to(root)
        if rel.parts[0] in ("build", ".git"):
            continue
        require(not p.is_symlink(), str(p))
        if p.is_file():
            files[rel.as_posix()] = p.read_bytes()
            modes[rel.as_posix()] = p.stat().st_mode & 0o111
    require(tree_hash(files) == spec["input_sha256"], "base tree")
    count = 0
    for step in spec["patches"]:
        delta = checked_path(REPO, step["path"]).read_bytes()
        require(sha(delta) == step["sha256"], step["path"])
        count += apply_delta(files, delta)
        got = tree_hash(files)
        require(got == step["output_tree_sha256"], "tree after " + step["number"])
        print(step["number"], got)
    print("L18:", len(files), "files,", count, "hunks. No compilation or installation.")
    if args.out:
        out = args.out.resolve()
        require(not any(out.is_relative_to(p) or p.is_relative_to(out)
                        for p in (root, REPO)), "choose a separate new directory")
        out.mkdir(mode=0o700, exist_ok=False)
        for name, data in files.items():
            dest = out / name
            dest.parent.mkdir(parents=True, exist_ok=True)
            with dest.open("xb") as stream:
                stream.write(data)
            dest.chmod(0o755 if modes.get(name) else 0o644)
        require(tree_hash({k: (out / k).read_bytes() for k in files}) == got, "write verification")


if __name__ == "__main__":
    main()

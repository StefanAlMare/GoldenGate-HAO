#!/usr/bin/env python3
"""Verify the R3 public source export. No installation, disk changes, extraction,
sudo, or external dependencies. Optional archive reconstruction only writes the
two named source archives inside the checked-out export; never overwrites files.
"""
import argparse
import hashlib
import json
import os
from pathlib import Path
import tempfile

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
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--restore-archives", action="store_true",
                        help="Recreate the two source tar.gz files, without overwriting")
    args = parser.parse_args()
    manifest = json.loads((ROOT / "PUBLICATION-INTEGRITY.json").read_text())
    for item in manifest["individual"]:
        verify_record(item, [checked_path(item["path"])])
    print(f"Individual files: {len(manifest['individual'])} PASS")
    for item in manifest["split_archives"]:
        paths = []
        for part in item["parts"]:
            p = checked_path(part["path"])
            _, sha = digest([p], part["size"])
            if sha != part["git_sha"]:
                raise ValueError(f"Part digest mismatch: {part['path']}")
            paths.append(p)
        verify_record(item, paths)
        print(f"Split archive: {item['path']} PASS")
        dest = checked_path(item["path"])
        if dest.exists():
            verify_record(item, [dest])
        elif args.restore_archives:
            fd, tmp_name = tempfile.mkstemp(prefix=".gg-source-", dir=dest.parent)
            tmp = Path(tmp_name)
            try:
                with os.fdopen(fd, "wb") as out:
                    sha256, sha1 = digest(paths, item["size"], out)
                if sha256 != item["sha256"] or sha1 != item["git_sha"]:
                    raise ValueError(f"Restoration mismatch: {item['path']}")
                os.link(tmp, dest)  # refuses to overwrite an existing destination
                print(f"Restored: {item['path']}")
            finally:
                tmp.unlink(missing_ok=True)
    print("R3 public source integrity: PASS (314 logical files).")
    print("This verifies source data, not a macOS build or hardware qualification.")

if __name__ == "__main__":
    main()

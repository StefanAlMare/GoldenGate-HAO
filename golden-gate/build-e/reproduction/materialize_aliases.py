#!/usr/bin/env python3
"""Copy verified R2 aliases to a NEW review tree; never execute or install."""
import argparse
import hashlib
import json
from pathlib import Path, PurePosixPath
import shutil

HERE = Path(__file__).resolve().parent
REPO = HERE.parents[2]
def rel(s):
    p = PurePosixPath(s)
    if p.is_absolute() or ".." in p.parts:
        raise ValueError("unsafe path")
    return Path(*p.parts)
def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    out = args.output.resolve()
    if out.exists() or out.is_relative_to(REPO) or REPO.is_relative_to(out):
        raise SystemExit("Choose a new directory outside the checkout")
    manifest = json.loads((HERE / "R2-ALIASES.json").read_text())
    rows = []
    for item in manifest["aliases"]:
        src = REPO / rel(item["target"])
        if not src.resolve().is_relative_to(REPO) or not src.is_file():
            raise ValueError("missing source")
        data = src.read_bytes()
        if hashlib.sha256(data).hexdigest() != item["sha256"]:
            raise ValueError("hash mismatch: " + item["target"])
        rows.append((rel(item["path"]), data))
    out.mkdir(parents=True)
    for name, data in rows:
        dst = out / name
        dst.parent.mkdir(parents=True, exist_ok=True)
        dst.write_bytes(data)
    print("Verified aliases copied:", len(rows))
    print("Only aliases were copied; no deployment or execution.")
if __name__ == "__main__":
    main()

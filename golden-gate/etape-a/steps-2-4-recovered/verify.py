#!/usr/bin/env python3
"""Verify recovered historical sources without executing a builder or modifying the checkout."""
import ast
import hashlib
import json
from pathlib import Path
import subprocess

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
M = json.loads((HERE / "INTAKE.json").read_text(encoding="utf-8"))

def blob(data):
    return hashlib.sha1(b"blob " + str(len(data)).encode() + b"\0" + data).hexdigest()

def main():
    count = 0
    for item in M["historical_source_set"]:
        data = subprocess.check_output(["git", "show", M["historical_commit"] + ":" + item["path"]], cwd=ROOT)
        if blob(data) != item["git_blob"]:
            raise SystemExit("HOLD historical source mismatch: " + item["path"])
        count += 1
    for item in M["records"]:
        if item["disposition"] != "EXACT_NEW_SOURCE":
            continue
        path = ROOT / item["public_path"]
        data = path.read_bytes()
        if hashlib.sha256(data).hexdigest() != item["sha256"] or blob(data) != item["git_blob"]:
            raise SystemExit("HOLD recovered source mismatch: " + str(path))
        if path.suffix == ".json":
            json.loads(data)
        elif path.suffix == ".py":
            ast.parse(data.decode("utf-8"))
        count += 1
    print("PASS", count, "source identities; no build or installation")

if __name__ == "__main__":
    main()

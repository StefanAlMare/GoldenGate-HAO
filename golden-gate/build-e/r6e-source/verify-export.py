#!/usr/bin/env python3
"""Verify the public text export, never execute its contents or install anything."""
import hashlib
import json
from pathlib import Path
root = Path(__file__).resolve().parent
base = root / "export"
inv = json.loads((root / "PUBLICATION-INTEGRITY.json").read_text(encoding="utf-8"))
expected = set()
for row in inv["files"]:
    rel = Path(row["path"])
    if rel.is_absolute() or ".." in rel.parts or str(rel) in expected:
        raise SystemExit("Invalid inventory path: " + str(rel))
    p = base / rel
    if not p.is_file() or p.is_symlink() or base.resolve() not in p.resolve().parents:
        raise SystemExit("Missing or unsafe file: " + str(rel))
    data = p.read_bytes()
    git = hashlib.sha1(b"blob " + str(len(data)).encode() + b"\0" + data).hexdigest()
    if len(data) != row["size"] or hashlib.sha256(data).hexdigest() != row["sha256"] or git != row["git_sha"]:
        raise SystemExit("Integrity mismatch: " + str(rel))
    expected.add(str(rel))
actual = {str(p.relative_to(base)) for p in base.rglob("*") if p.is_file() or p.is_symlink()}
if actual != expected:
    raise SystemExit("Unexpected or missing paths: " + repr(sorted(actual ^ expected)))
print(f"PASS: {len(expected)} public export files; no code executed.")

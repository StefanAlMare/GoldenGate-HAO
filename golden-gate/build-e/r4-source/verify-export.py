#!/usr/bin/env python3
"""Verify the reviewed R4 public export, not hardware acceptance."""
import hashlib, json
from pathlib import Path
root = Path(__file__).resolve().parent
manifest = json.loads((root / "SOURCE-INVENTORY.json").read_text(encoding="utf-8"))
seen = set()
for item in manifest["files"]:
    rel = Path(item["path"])
    if rel.is_absolute() or ".." in rel.parts or rel in seen:
        raise SystemExit(f"Unsafe or duplicate path: {rel}")
    seen.add(rel)
    p = root / rel
    if not p.is_file() or p.is_symlink() or not p.resolve().is_relative_to(root):
        raise SystemExit(f"Missing or unsafe file: {rel}")
    data = p.read_bytes()
    if len(data) != item["size"] or hashlib.sha256(data).hexdigest() != item["sha256"]:
        raise SystemExit(f"Digest mismatch: {rel}")
print(f"{len(seen)}/{len(seen)} reviewed source and evidence files: PASS")
print("Source integrity only; no installation or physical test performed.")

#!/usr/bin/env python3
"""Read-only SHA-256 check of published R1 bytes and R2 aliases."""
import csv
import hashlib
import json
from pathlib import Path

HERE = Path(__file__).resolve().parent
REPO = HERE.parents[2]
def verify(rel, expected):
    p = (REPO / rel).resolve()
    if not p.is_relative_to(REPO) or not p.is_file():
        raise ValueError(f"Missing or unsafe source: {rel}")
    got = hashlib.sha256(p.read_bytes()).hexdigest()
    if got != expected:
        raise ValueError(f"SHA-256 mismatch: {rel}: {got}")

def main():
    count = 0
    with (HERE.parent / "s3-k1g-source/R1-ARCHIVE-RECONCILIATION.tsv").open(encoding="utf-8", newline="") as f:
        for row in csv.DictReader(f, delimiter="\t"):
            if row["status"] in {"EXACT_PATH", "EXACT_ALIAS", "NEW_EXACT"}:
                verify(row["canonical_repo_path"], row["sha256"])
                count += 1
    print("R1 published archive members verified:", count)
    aliases = json.loads((HERE / "R2-ALIASES.json").read_text(encoding="utf-8"))["aliases"]
    for row in aliases:
        verify(row["target"], row["sha256"])
    print("R2 alias targets verified:", len(aliases))
    print("Read-only verification; no build, install or hardware acceptance.")
if __name__ == "__main__":
    main()

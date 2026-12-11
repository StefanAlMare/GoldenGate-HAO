#!/usr/bin/env python3
"""Read-only exact historical delta replay; never execute or install Ruby."""
import argparse
import hashlib
import json
from pathlib import Path
import re
import subprocess

HERE = Path(__file__).resolve().parent
AUDIT = json.loads((HERE / "AUDIT.json").read_text(encoding="utf-8"))
HEADER = re.compile(rb"^@@ -(\d+)(?:,(\d+))? \+(\d+)(?:,(\d+))? @@")

def digest(data):
    return hashlib.sha256(data).hexdigest()

def check_patch(name):
    patch = (HERE / name).read_bytes()
    record = next(x for x in AUDIT["files"] if x["member"].endswith("/" + name))
    if len(patch) != record["bytes"] or digest(patch) != record["sha256"]:
        raise ValueError("delta digest or size mismatch: " + name)
    return patch

def exact_replay(base, patch):
    source = base.splitlines(keepends=True)
    lines = patch.splitlines(keepends=True)
    if len(lines) < 3 or not lines[0].startswith(b"--- ") or not lines[1].startswith(b"+++ "):
        raise ValueError("invalid diff headers")
    output, cursor, index = [], 0, 2
    while index < len(lines):
        match = HEADER.match(lines[index])
        if not match:
            raise ValueError("invalid hunk header")
        old_start, old_count, new_start, new_count = match.groups()
        old_count, new_count = int(old_count or 1), int(new_count or 1)
        pos = int(old_start) - 1
        if pos < cursor or pos > len(source):
            raise ValueError("hunk position mismatch")
        output.extend(source[cursor:pos])
        if len(output) != int(new_start) - 1:
            raise ValueError("new hunk position mismatch")
        consumed, produced = 0, 0
        index += 1
        while index < len(lines) and not lines[index].startswith(b"@@ "):
            line = lines[index]
            marker, data = line[:1], line[1:]
            if marker in (b" ", b"-"):
                if pos + consumed >= len(source) or source[pos + consumed] != data:
                    raise ValueError("historical preimage mismatch at line " + str(pos + consumed + 1))
                consumed += 1
            if marker in (b" ", b"+"):
                output.append(data)
                produced += 1
            if marker not in (b" ", b"-", b"+"):
                raise ValueError("unsupported diff record")
            index += 1
        if (consumed, produced) != (old_count, new_count):
            raise ValueError("hunk line counts mismatch")
        cursor = pos + consumed
    output.extend(source[cursor:])
    return b"".join(output)

def verify(base, patch_name, expected):
    result = exact_replay(base, check_patch(patch_name))
    actual = digest(result)
    if actual != expected:
        raise ValueError("final SHA-256 mismatch: " + actual)
    print("PASS", patch_name, actual)
    return result

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--transaction-base", type=Path)
    args = parser.parse_args()
    ref = AUDIT["independent_replay"]["composer"]
    base = subprocess.check_output(["git", "show", AUDIT["base_commit"] + ":" + ref["base_path"]], cwd=HERE)
    output = verify(base, "compose-runtime.rb.diff", ref["sha256"])
    if output != (HERE / "reference/compose-runtime.rb").read_bytes():
        raise ValueError("published reference differs from reproduced bytes")
    if args.transaction_base:
        verify(args.transaction_base.read_bytes(), "transaction.rb.diff",
               AUDIT["reported_final_icon_hashes"]["transaction.rb"])
    else:
        print("HOLD transaction.rb: exact historical preimage not supplied; composer-only PASS")

if __name__ == "__main__":
    main()

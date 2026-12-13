#!/usr/bin/env python3
"""Materialize the verified R9 public source references in a new directory."""
import argparse
import hashlib
import json
from pathlib import Path


INTAKE = Path(__file__).resolve().with_name("INTAKE.json")
REPOSITORY = INTAKE.parents[3]
SOURCE_EXTENSIONS = {".c", ".m", ".mm", ".cpp", ".h", ".s", ".sh", ".py", ".command"}
SOURCE_DISPOSITIONS = {"SOURCE_EXACT", "SOURCE_REDACTED", "REUSE_SANITIZED_BLOB", "EXISTING_IDENTICAL_BLOB"}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("destination", type=Path)
    args = parser.parse_args()
    members = json.loads(INTAKE.read_text())["members"]
    verified = {}
    for member in members:
        relative = Path(member["member"])
        if (
            not member.get("prepare_public_source", False)
            or relative.parts[0] != "c2n"
            or member["disposition"] not in SOURCE_DISPOSITIONS
            or (relative.suffix not in SOURCE_EXTENSIONS and relative.name != "exports.txt")
        ):
            continue
        if ".." in relative.parts or relative in verified:
            raise SystemExit(f"Invalid source path: {relative}")
        source = (REPOSITORY / member["public_path"]).resolve()
        if not source.is_relative_to(REPOSITORY):
            raise SystemExit(f"Invalid repository path: {source}")
        data = source.read_bytes()
        if hashlib.sha256(data).hexdigest() != member["public_sha256"]:
            raise SystemExit(f"SHA-256 mismatch: {source}")
        verified[relative] = data
    args.destination.mkdir()
    for path, data in verified.items():
        target = args.destination / path
        target.parent.mkdir(parents=True, exist_ok=True)
        target.write_bytes(data)
        if path.suffix in {".command", ".sh", ".py"}:
            target.chmod(0o755)
    print(f"Prepared {len(verified)} verified source files in {args.destination}")


if __name__ == "__main__":
    main()

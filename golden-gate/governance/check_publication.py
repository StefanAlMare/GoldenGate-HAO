#!/usr/bin/env python3
"""Read-only pre-publication gate. Run the trusted copy, not candidate code."""
import argparse
import json
import subprocess
import sys
from pathlib import Path

LOCK = "golden-gate/governance/DESIGN-LOCK.json"


def git(*args):
    return subprocess.check_output(["git", *args])


def commit(ref):
    return git("rev-parse", "--verify", "--end-of-options", ref + "^{commit}").decode().strip()


def tree(ref):
    result = {}
    for row in git("ls-tree", "-r", "-z", ref).split(b"\0"):
        if row:
            meta, path = row.split(b"\t", 1)
            mode, kind, oid = meta.decode("ascii").split()
            result[path.decode("utf-8", "surrogateescape")] = (mode, kind, oid)
    return result


def read(ref, path):
    return git("show", f"{ref}:{path}")


def fail(message):
    raise ValueError(message)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--base", required=True, help="Current trusted default-branch commit")
    parser.add_argument("--candidate", required=True, help="Exact proposed commit")
    parser.add_argument("--grant", type=Path, help="Externally trusted architect/owner-approved visual delta JSON")
    args = parser.parse_args()
    base, candidate = commit(args.base), commit(args.candidate)
    policy = json.loads(read(base, LOCK))
    if subprocess.run(["git", "merge-base", "--is-ancestor", base, candidate]).returncode:
        fail("candidate must descend from the current trusted base; reconcile intervening changes")
    before, after = tree(base), tree(candidate)
    changed = {p for p in before.keys() | after.keys() if before.get(p) != after.get(p)}
    frozen = set(policy["governance_protected_paths"])
    for path in sorted(changed & frozen):
        fail(f"protected governance changed: {path}; separate owner-approved governance transaction required")
    for path, oid in policy["immutable_heroes"].items():
        if after.get(path) != ("100644", "blob", oid):
            fail(f"immutable hero changed or missing: {path}")
    for path, first_image_line in policy["homepage_hero_lines"].items():
        lines = read(candidate, path).decode("utf-8").splitlines()
        first = next((line for line in lines if "<img " in line or "![" in line), "")
        if first != first_image_line:
            fail(f"homepage first hero reference changed: {path}")
    protected = {p for p in changed if p in policy["visual_protected_paths"] or any(p.startswith(prefix) for prefix in policy["visual_protected_prefixes"])}
    if protected:
        if args.grant is None:
            fail("visual/editorial changes without trusted grant: " + ", ".join(sorted(protected)))
        grant = json.loads(args.grant.read_text(encoding="utf-8"))
        if grant.get("base_commit") != base or not grant.get("approval_reference") or grant.get("issued_by") != "CHIEF_ARCHITECT" or grant.get("owner_approved") is not True:
            fail("grant is incomplete or bound to a different base")
        items = grant.get("paths", [])
        expected = {item["path"]: item for item in items}
        if len(expected) != len(items) or set(expected) != protected:
            fail("grant must cover exactly the protected changed paths")
        for path, item in expected.items():
            old = list(before[path]) if path in before else None
            new = list(after[path]) if path in after else None
            if item.get("before") != old or item.get("after") != new:
                fail(f"visual delta identity mismatch: {path}")
        for pair in policy["bilingual_homepage_pairs"]:
            hit = protected.intersection(pair)
            if hit and hit != set(pair):
                fail("homepage change requires both language versions")
    elif args.grant is not None:
        fail("unused visual grant")
    print(f"PASS: {len(changed)} changed paths; {len(protected)} authorized visual paths; immutable heroes intact")
    print("NOTE: exact-identity gate only; approval authenticity, rendered layout, links, claims, licensing and tests require independent review.")


if __name__ == "__main__":
    try:
        main()
    except (ValueError, KeyError, TypeError, OSError, subprocess.SubprocessError) as error:
        print(f"STOP: {error}", file=sys.stderr)
        sys.exit(1)

#!/usr/bin/env python3
"""Read-only inventory of a Git tree and its public Markdown/checksum references."""

import argparse
from collections import Counter
import hashlib
import json
from pathlib import PurePosixPath
import posixpath
import re
import subprocess
from urllib.parse import unquote, urlsplit

MARKDOWN_LINK = re.compile(r"!?\[[^\]\n]+\]\(\s*(<[^>\n]+>|(?:[^\s()]+|\([^()]*\))+)")
HTML_LINK = re.compile(r'\b(?:src|href)=(["\'])([^"\']+)\1', re.I)
REFERENCE = re.compile(r"^\s*\[[^\]\n]+\]:\s*(<[^>\n]+>|\S+)", re.M)
HEADING = re.compile(r"^\s{0,3}#{1,6}\s+(.+?)\s*#*\s*$", re.M)
CHECKSUM_LINE = re.compile(r"^([a-fA-F0-9]{64})[ \t]+\*?(.+?)\s*$")
CHECKSUM_NAME = re.compile(r"(?:sha256sums.*\.txt|.*\.sha256|sha256sums)$", re.I)


def git(*args):
    return subprocess.check_output(["git", *args])


def tracked_tree(ref):
    blobs = {}
    for row in git("ls-tree", "-r", "-z", ref).split(b"\0"):
        if row:
            entry, path = row.split(b"\t", 1)
            _, kind, oid = entry.decode().split()
            if kind == "blob":
                blobs[path.decode()] = oid
    return blobs


def load_blobs(ids):
    request = ("\n".join(sorted(set(ids))) + "\n").encode()
    output = subprocess.run(["git", "cat-file", "--batch"], input=request, check=True,
                            stdout=subprocess.PIPE).stdout
    offset = 0
    while offset < len(output):
        end = output.index(b"\n", offset)
        oid, _, length = output[offset:end].decode().split()
        offset = end + 1
        length = int(length)
        yield oid, output[offset:offset + length]
        offset += length + 1


def resolve(source, target):
    return posixpath.normpath(posixpath.join(posixpath.dirname(source), unquote(target)))


def links(text):
    text = re.sub(r"```.*?```|~~~.*?~~~|<!--.*?-->", "", text, flags=re.S)
    yield from (match[1].strip("<>") for match in MARKDOWN_LINK.finditer(text))
    yield from (match[2] for match in HTML_LINK.finditer(text))
    yield from (match[1].strip("<>") for match in REFERENCE.finditer(text))


def anchors(text):
    used = Counter()
    seen = {match[2] for match in re.finditer(r'\b(?:id|name)=(["\'])([^"\']+)\1', text)}
    for match in HEADING.finditer(text):
        heading = re.sub(r"<[^>]+>", "", match[1]).lower()
        slug = re.sub(r"[^\w -]", "", heading).replace(" ", "-")
        seen.add(slug if used[slug] == 0 else f"{slug}-{used[slug]}")
        used[slug] += 1
    return seen


REGISTRIES = (
    ("golden-gate/governance/ISSUES.json", "issues", "MBP9,1"),
    ("golden-gate/patch-registry/PATCHES.json", "patches", "shared/MBP9,1"),
    ("golden-gate/build-e/s10-source/REGISTRY.json", "issues", "MBP9,1"),
    ("golden-gate/build-e/s10-source/REGISTRY.json", "recipes", "MBP9,1"),
    ("golden-gate/core2/CURRENT-STATUS.json", "issues", "Core 2"),
    ("golden-gate/core2/CURRENT-STATUS.json", "recipe_states", "Core 2"),
    ("golden-gate/core2/archive/source-review/R3/GG-C2-PATCH-REGISTRY.json", "probleme", "Core 2"),
    ("golden-gate/core2/archive/source-review/R3/GG-C2-PATCH-REGISTRY.json", "retete", "Core 2"),
    ("golden-gate/hardware-profiles/CATALOG.json", "components", "shared"),
)

STEPS = {
    "problem": ("symptom_label", "symptom", "simptom", "titlu", "title", "title_en", "title_ro"),
    "demonstrated_cause": ("demonstrated_cause", "cauza_dovedita"),
    "solution": ("solution", "solutie", "remedy"),
    "source": ("source_reference", "sursa", "source"),
    "patch": ("patch", "patches", "patch_file", "patchuri"),
    "dependencies": ("dependencies", "dependente"),
    "build": ("build", "build_receipt", "compilare"),
    "artifact": ("artifact", "artifact_sha256", "artefact", "sha256"),
    "integration": ("installation", "integration", "instalare", "installed"),
    "functional_evidence_reference": ("evidence_links", "evidence", "evidence_note", "dovada", "probe", "test"),
    "rollback": ("rollback", "recovery", "revenire"),
}


def claims_index(tree, text, audit):
    rows = []
    for path, key, platform in REGISTRIES:
        register = json.loads(text[tree[path]])[key]
        if isinstance(register, dict):
            register = [{"id": f"GG-C2-PATCH-{identifier}", "status": status}
                        for identifier, status in register.items()]
        for item in register:
            identifier = item.get("id")
            if not isinstance(identifier, str):
                raise ValueError(f"Unidentified record in {path}#{key}")
            keys = {step: [name for name in names if item.get(name)] for step, names in STEPS.items()}
            paths = [item["source_reference"]] if isinstance(item.get("source_reference"), str) else []
            paths += item.get("evidence_links", [])
            local = []
            for value in paths:
                if isinstance(value, str) and not urlsplit(value).scheme:
                    destination = resolve(path, value.split("#", 1)[0])
                    exists = destination in tree or any(p.startswith(destination + "/") for p in tree)
                    local.append({"reference": value, "tracked_destination": exists})
            rows.append({"id": identifier, "platform": platform, "registry": path, "section": key,
                         "declared_status": item.get("status", item.get("stare")),
                         "recorded_fields_by_step": keys, "checked_local_references": local,
                         "linked_material_ids": audit.get("claim_material_links", {}).get(identifier, [])})
    return rows


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("ref", nargs="?", default="HEAD")
    parser.add_argument("--details", action="store_true", help="include unresolved link/digest rows")
    parser.add_argument("--claims", action="store_true", help="include registered per-ID chains with known field and reference coverage")
    args = parser.parse_args()
    ref = git("rev-parse", "--verify", args.ref + "^{commit}").decode().strip()
    tree = tracked_tree(ref)
    docs = [p for p in tree if p.lower().endswith(".md")]
    json_paths = [p for p in tree if p.lower().endswith(".json")]
    manifests = [p for p in tree if CHECKSUM_NAME.fullmatch(PurePosixPath(p).name)]
    text = dict(load_blobs(tree[p] for p in docs + manifests + json_paths))
    dirs = {str(parent) for p in tree for parent in PurePosixPath(p).parents}
    heading_map = {path: anchors(text[tree[path]].decode("utf-8", "replace")) for path in docs}
    counts = Counter(files=len(tree), markdown_files=len(docs), json_files=len(json_paths),
                     checksum_files=len(manifests))
    findings = []
    for path in json_paths:
        try:
            json.loads(text[tree[path]])
        except (ValueError, UnicodeError):
            counts["json_invalid"] += 1
            findings.append(["json_invalid", path, ""])
    for path in docs:
        for target in links(text[tree[path]].decode("utf-8", "replace")):
            try:
                parts = urlsplit(target)
            except ValueError:
                counts["external_or_nonlocal_links"] += 1
                continue
            if parts.scheme or parts.netloc or target.startswith("/"):
                counts["external_or_nonlocal_links"] += 1
                continue
            counts["relative_link_occurrences"] += 1
            resolved = resolve(path, parts.path) if parts.path else path
            if resolved not in tree and resolved not in dirs:
                counts["unresolved_relative_links"] += 1
                findings.append(["relative_link", path, target])
            elif parts.fragment and resolved in heading_map and unquote(parts.fragment) not in heading_map[resolved]:
                counts["unresolved_markdown_fragments"] += 1
                findings.append(["fragment", path, target])

    requests = []
    references_only = []
    for path in manifests:
        for line in text[tree[path]].decode("utf-8", "replace").splitlines():
            match = CHECKSUM_LINE.fullmatch(line)
            if not match:
                continue
            counts["checksum_rows"] += 1
            expected, rel = match.groups()
            resolved = resolve(path, rel)
            if rel.startswith("/") or resolved not in tree:
                counts["checksum_rows_without_adjacent_path"] += 1
                references_only.append((path, expected.lower()))
                continue
            requests.append((path, resolved, expected.lower()))
    sha_by_oid = {oid: hashlib.sha256(data).hexdigest() for oid, data in load_blobs(tree.values())}
    tracked_digests = set(sha_by_oid.values())
    for _, expected in references_only:
        if expected in tracked_digests:
            counts["checksum_rows_with_tracked_content_alias"] += 1
        else:
            counts["checksum_rows_without_tracked_content"] += 1
    for path, target, expected in requests:
        if sha_by_oid[tree[target]] == expected:
            counts["checksum_rows_matching"] += 1
        else:
            counts["checksum_mismatches"] += 1
            findings.append(["sha256", path, target])
    result = {"commit": ref, "counts": dict(counts)}
    if args.details:
        result["findings"] = sorted(set(tuple(row) for row in findings))
    if args.claims:
        source_closure = json.loads(text[tree["golden-gate/source-closure/SOURCE-CLOSURE.json"]])
        audit = source_closure.get("global_audit_r1", {})
        result["claim_scope"] = (
            "Declared fields and repository links are indexed. Empty fields identify missing evidence in that row. "
            "Presence is not a technical pass, validation of a cause or proof of end-to-end equivalence. "
            "Historical entries remain namespaced by originating registry."
        )
        result["historical_traces"] = audit.get("historical_traces", [])
        result["claims"] = claims_index(tree, text, audit)
    print(json.dumps(result, indent=2, ensure_ascii=False))


if __name__ == "__main__":
    main()

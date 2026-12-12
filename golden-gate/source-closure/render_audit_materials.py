#!/usr/bin/env python3
"""Render the two public recovery views from SOURCE-CLOSURE.json."""
import argparse
import json
from pathlib import Path

HERE = Path(__file__).resolve().parent
MARKER = "<!-- SOURCE-CLOSURE-MATERIALS -->"


def safe_cell(value):
    return value.replace("|", "\\|").replace("\n", " ")


def render(doc, materials, language):
    start, mark, _ = doc.partition(MARKER)
    if not mark:
        raise ValueError(f"{MARKER} missing")
    if language == "ro":
        header = "| ID · prioritate · stare | Platformă și funcție | Material · identitate · proveniență | Motiv și impact | Recuperare · responsabil |"
        localized = {"missing": "lipsă", "restricted": "restricționat", "recovered": "recuperat", "partial": "parțial", "shared": "comun",
                     "Chief Architect": "Proiectant șef", "Owner": "Proprietar"}
    else:
        header = "| ID · priority · state | Platform and function | Material · identity · provenance | Reason and impact | Recovery · owner |"
        localized = {}
    rows = [header, "| --- | --- | --- | --- | --- |"]
    for row in sorted(materials, key=lambda x: (x["priority"], x["platform"], x["id"])):
        cells = [
            " · ".join((row["id"], row["priority"], localized.get(row["state"], row["state"]))),
            f'{localized.get(row["platform"], row["platform"])} · {row["functionality"][language]}',
            " · ".join(row[key] for key in ("required_file", "identity", "provenance")),
            f'{row["reason"][language]}. {row["impact"][language]}.',
            f'{row["recovery"][language]}. {localized.get(row["owner"], row["owner"])}.',
        ]
        rows.append("| " + " | ".join(map(safe_cell, cells)) + " |")
    return start + mark + "\n\n" + "\n".join(rows) + "\n"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    audit = json.loads((HERE / "SOURCE-CLOSURE.json").read_text())["global_audit_r1"]
    for language, extension in (("en", ".md"), ("ro", ".ro.md")):
        path = HERE / ("GLOBAL-AUDIT" + extension)
        old = path.read_text()
        new = render(old, audit["materials"], language)
        if args.check and old != new:
            raise SystemExit(f"Out of date: {path.name}")
        if not args.check and old != new:
            path.write_text(new)


if __name__ == "__main__":
    main()

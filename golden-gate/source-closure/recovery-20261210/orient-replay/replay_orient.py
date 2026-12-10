#!/usr/bin/env python3
"""Replay published ORIENT candidate data only; never install or run the wrapper."""
import base64
import hashlib
import json
from pathlib import Path
import subprocess
import sys
import tempfile

ROOT = Path(__file__).resolve().parents[4]
HERE = Path(__file__).resolve().parent
AUDIT = json.loads((HERE / "REPLAY-AUDIT.json").read_text())
sha = lambda b: hashlib.sha256(b).hexdigest()
blob = lambda b: hashlib.sha1(b"blob " + str(len(b)).encode() + b"\0" + b).hexdigest()

def verify(condition, message):
    if not condition:
        raise SystemExit("FAIL: " + message)

def main():
    source = AUDIT["inputs"]
    gen = ROOT / source["generator"]["path"]
    pred = (ROOT / source["predecessor"]["path"]).read_bytes()
    verify(blob(gen.read_bytes()) == source["generator"]["git_blob"], "generator blob")
    verify(blob(pred) == source["predecessor"]["git_blob"], "predecessor blob")
    verify(sha(pred) == source["predecessor"]["sha256"], "predecessor digest")
    header, digest, body = pred.split(b"\n", 2)
    verify(header == b"hao-defs 1 build=26B131 version=3", "predecessor header")
    verify(digest == b"sha256 " + sha(body).encode(), "predecessor body digest")
    lines = [line for line in body.splitlines() if line.startswith(b"ifunit 21acabfab6cc3ec9a3cf6d4d6b637f5a ")]
    verify(len(lines) == 1, "unique target ifunit")
    old64 = lines[0].split()[2]
    base = base64.b64decode(old64, validate=True)
    verify(sha(base) == source["baseline_unit_sha256"], "baseline unit digest")
    with tempfile.TemporaryDirectory(prefix="gg-orient-replay-") as directory:
        work = Path(directory)
        (work / "base.unit").write_bytes(base)
        for expected in AUDIT["verification"]["results"]:
            name = expected["name"]
            adds = HERE / expected["additions_file"]
            verify(sha(adds.read_bytes()) == expected["additions_sha256"], name + " additions")
            out = work / (name + ".unit")
            subprocess.run([sys.executable, "-B", str(gen), str(work / "base.unit"),
                            str(adds), str(out)], check=True)
            unit = out.read_bytes()
            verify(sha(unit) == expected["unit_sha256"], name + " unit digest")
            verify(len(unit) == expected["unit_bytes"], name + " unit size")
            newbody = body.replace(old64, base64.b64encode(unit))
            newlines = newbody.splitlines()
            oldlines = body.splitlines()
            verify(len(oldlines) == len(newlines) and
                   sum(a != b for a, b in zip(oldlines, newlines)) == 1, name + " body delta")
            result = b"hao-defs 1 build=26B131 version=4\nsha256 " + sha(newbody).encode() + b"\n" + newbody
            verify(sha(result) == expected["definition_sha256"], name + " definition digest")
            verify(blob(result) == expected["definition_git_blob"], name + " definition blob")
            verify(len(result) == expected["definition_bytes"], name + " definition size")
            if name == "fam":
                published = ROOT / "golden-gate/build-e/r4-source/source/definitions/26B131-4.haodefs"
                verify(published.read_bytes() == result, "published family definition")
            print("PASS", name, sha(unit), sha(result))
    print("Source replay only; no physical qualification, no system writes.")

if __name__ == "__main__":
    main()

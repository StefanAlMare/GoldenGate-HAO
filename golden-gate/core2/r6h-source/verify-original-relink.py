#!/usr/bin/env python3
"""Verify C2-L6 by relinking the original objects in a temporary directory."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import subprocess
import tempfile


def sha256(path):
    with path.open("rb") as stream:
        return hashlib.file_digest(stream, "sha256").hexdigest()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("objects", type=Path, help="Authorized original build-c2l6 directory")
    args = parser.parse_args()
    evidence = (
        Path(__file__).resolve().parents[2]
        / "source-closure/recovery-20261212/EVIDENCE.json"
    )
    pins = json.loads(evidence.read_text())["core2_r8"]["c2_l6"]

    # ld records paths relative to -oso_prefix. Use the physical scratch path on macOS.
    with tempfile.TemporaryDirectory(prefix="gg-c2-l6-link-") as directory:
        work = Path(directory).resolve()
        source = work / "src-c2l6"
        source.mkdir()
        for pin in pins["link_inputs"]:
            original = args.objects / pin["name"]
            staged = work / "build-c2l6" / pin["name"]
            staged.parent.mkdir(parents=True, exist_ok=True)
            staged.write_bytes(original.read_bytes())
            if sha256(staged) != pin["sha256"]:
                raise SystemExit(f"SHA-256 mismatch: {pin['name']}")

        command = [
            arg.replace("<original-source-root>", str(source))
            for arg in pins["link_argv"]
        ]
        subprocess.run(
            ["/usr/bin/xcrun", *command],
            cwd=source,
            env=dict(os.environ, ZERO_AR_DATE="1"),
            check=True,
        )
        output = work / "build-c2l6/libhao.dylib"
        subprocess.run(["/usr/bin/codesign", "-s", "-", "-f", output], check=True)
        subprocess.run(["/usr/bin/codesign", "--verify", "--strict", output], check=True)
        digest = sha256(output)
        if digest != pins["original_sha256"]:
            raise SystemExit(f"C2-L6 original SHA-256 mismatch: {digest}")
        print(f"C2-L6 exact original-object relink: {digest}")


if __name__ == "__main__":
    main()

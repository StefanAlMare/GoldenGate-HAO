#!/usr/bin/env python3
"""Synthetic verification-only regression; no real Apple inputs or macOS build."""
import hashlib
import json
from pathlib import Path
import stat
import subprocess
import sys
import tempfile

HELPER = Path(__file__).with_name("rebuild_step3.py")
with tempfile.TemporaryDirectory() as td:
    root = Path(td)
    script = root / HELPER.name
    script.write_bytes(HELPER.read_bytes())
    out = root / "artifact"
    out.mkdir()
    files = {}
    for i in range(400):
        name = f"file-{i}"
        data = f"fixture {i}".encode()
        p = out / name
        p.write_bytes(data)
        p.chmod(0o644)
        files[name] = dict(type="file", sha256=hashlib.sha256(data).hexdigest(),
                           mode=0o644)
    for i in range(4):
        p = out / f"link-{i}"
        p.symlink_to(f"file-{i}")
        files[p.name] = dict(type="symlink", target=f"file-{i}",
                             mode=stat.S_IMODE(p.lstat().st_mode))
    rec = dict(oclp_source_commit="synthetic", donor_policy={},
               inputs=dict(psp_archive=dict(sha256="a"*64),
                           rsr_repair=dict(sha256="b"*64)))
    (root / "STEP3-BUILD-CONTRACT.json").write_text(json.dumps({**rec, "files": files}))
    (out / "build.json").write_text(json.dumps(rec))

    def run(expect, name, args=None):
        p = subprocess.run([sys.executable, str(script), "--out", str(out),
                            *(args if args is not None else ["--verify-only"])],
                           capture_output=True, text=True)
        assert (p.returncode == 0) == expect, (name, p.stdout, p.stderr)
        print(name, "PASS")

    run(True, "exact 404-item fixture")
    p = out / "file-1"
    p.write_bytes(b"changed")
    run(False, "content mismatch rejected")
    p.write_bytes(b"fixture 1")
    p.chmod(0o600)
    run(False, "mode mismatch rejected")
    p.chmod(0o644)
    p.unlink()
    run(False, "missing file rejected")
    p.write_bytes(b"fixture 1")
    p.chmod(0o644)
    (out / "extra").write_text("extra")
    run(False, "extra file rejected")
    (out / "extra").unlink()
    link = out / "link-1"
    link.unlink()
    link.symlink_to("file-2")
    run(False, "symlink target mismatch rejected")
    link.unlink()
    link.symlink_to("file-1")
    rec["inputs"]["psp_archive"]["sha256"] = "c"*64
    (out / "build.json").write_text(json.dumps(rec))
    run(False, "receipt input mismatch rejected")
    if sys.platform != "darwin":
        run(False, "non-macOS builder rejected", [])
    else:
        print("non-macOS builder rejection: SKIP on macOS")

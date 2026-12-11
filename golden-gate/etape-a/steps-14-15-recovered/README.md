# Historical MBP9,1 Steps 14–15 — first-boot diagnosis

[Română](README.ro.md) · [Intake and digests](INTAKE.json) · [Stage A](../INDEX.en.md)

The original Step 14 collector and Step 14/15 reports were read from the Tahoe archive. The collector is preserved as historical text, with four machine-specific APFS/partition UUIDs replaced by synthetic placeholders. It is not a current deployment recipe and must not be executed against a disk. It used the Python standard library, Tahoe's native utilities and read-only mounts of missing external Golden volumes. The raw report contains private target identifiers and logs, so only scoped results and original file digests are published.

Step 14 collected 630 recorded files and 20 command records; zero errors and two missing items in the report. 587 unified log files were copied; five tracev3 files were recovered. Decode returned 65; the root cause was not determined. Step 15 reported successful observer installation, but collection captured zero bytes and zero observation starts/finishes. Its two installation manifests match exactly; the recorded observer script and launchd template are not present in the inspected archive members. The 14 native Apple tools are not redistributed. The later [Step 16 observer](../probe-16-19/step16-recovered/README.md) is a distinct source and not a substitute for Step 15.

## Verify the archived Python source (no execution or disk access)

From repository root, with Python 3 installed:

```sh
python3 - <<'PY'
import ast, hashlib, json
from pathlib import Path
p = Path("golden-gate/etape-a/steps-14-15-recovered")
audit = json.loads((p / "INTAKE.json").read_text())
data = (p / "collector.py.txt").read_bytes()
assert hashlib.sha256(data).hexdigest() == audit["collector"]["public_sha256"]
ast.parse(data.decode("utf-8"))
print("PASS: archive digest and Python syntax only")
PY
```

This checks integrity and syntax only. The original source includes historical fixed target selection and a sudo worker, and the redacted version deliberately cannot identify the original target. Do not replace placeholder UUIDs and run it as an installer. A new diagnostic implementation must follow dynamic target discovery and explicit authorization in GG-ARCH-2.3. No new physical test or root-cause claim.

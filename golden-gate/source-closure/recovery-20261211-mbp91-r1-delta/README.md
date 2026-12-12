# MBP9,1 — R1 expanded archive review

[Română](README.ro.md) · [Intake](INTAKE.json) · [Central register](../SOURCE-CLOSURE.json)

142/142 checksums and 140/140 material rows verified; 120 prior members unchanged and 20 additional members reviewed. Original archives stay private.

| Material | Verdict |
|---|---|
| Five lowerer sources | Exact match to the recovered historical installer's embedded source ZIP (5/5). Two existing blobs reused, three added. |
| Lowerer build.sh and exports | Reconstructed by Claude, not original receipts. Reported bit-identical 326752-byte output; no raw successful compile or nm receipt. |
| Toolchain | Seven historical wrappers recovered; common embedded proof/LD sources represented once. The 21 November LD correction receipt is not the final 22 November verify receipt. |
| Swift Build helper | Redundant reconstruction. Comments listing dependency pins are not a lockfile. |
| Cryptex | Derived partial contract; no new successful transaction or rollback. |
| IF extraction helper | Rejected as written; replaced with a read-only exact-set verifier. Original generator not recovered. |

## Source-only next actions

[Lowerer audit](lowerer/AUDIT.json) records the source comparison and toolchain constraints. [Rebuild helper](lowerer/rebuild_lowerer.py) builds in new scratch space on authorized macOS, enforces historical compiler/SDK, source hashes and output digest/size/export match, and records the result. See the independent replay below. Do not execute the historical installer projection or original build script as a deployment recipe. The embedded donor fixtures are withheld pending rights review.

[LD receipt projection](toolchain/LD-20261121-RECEIPT-PROJECTION.json) and [existing native service receipt](../../build-e/r4-source/evidence/Xcode-SWBENV-Offline-R1-aplicare-20261208-002639.txt): 78bee2709c159cd0 is the executable SHA-256 prefix, not a Git revision. Historical upstream is 2d847030. Exact local lock/build inputs and full output receipt remain open.

[Partial Cryptex contract](cryptex/CONTRACT-CRYPTEX-as-received.md) and [IF verifier](if/verify_official_if.py) are historical documentation and a derived verification tool respectively. The official release bytes were not independently checked with this helper. No original Apple/OCLP/PSP modifications, EFI writes, or installation are authorized by this intake.

## Exact macOS replay

[macOS receipt](lowerer/MACOS-REPLAY.json). The independent build reproduced the 326,752-byte library exactly, with matching exports and a strictly verified signature. The original historical execution receipt remains open. Use the pinned CLT and a fresh directory.

```bash
export DEVELOPER_DIR=/Library/Developer/CommandLineTools
export SDKROOT="$(xcrun --sdk macosx --show-sdk-path)"
output="$(mktemp -d)/lowerer"
python3 golden-gate/source-closure/recovery-20261211-mbp91-r1-delta/lowerer/rebuild_lowerer.py "$output"
```

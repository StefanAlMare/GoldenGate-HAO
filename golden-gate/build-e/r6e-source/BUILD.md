# Rebuild and verification — source research, not deployment

[Română](BUILD.ro.md) · [Source index](README.md)

1. Verify [publication inventory](PUBLICATION-INTEGRITY.json). From `export/`, `shasum -a 256 -c SHA256SUMS` verifies the published files. The original received checksum list is historical after additional privacy redaction.
2. Prepare the author's MIT source with `python3 tools/upstream/prepare.py hao-runtime-e0422273`. The verified offline base is at `.upstream-cache/hao-runtime-e0422273`.
3. Apply only the five patches in [SERIES](export/libhao/serie-R3/SERIES), in recorded order. Apply with zero fuzz; do not allow GNU patch to leave `.orig` files when a hunk has an offset (`--no-backup-if-mismatch` on GNU patch). The original R3 tree is `c8fca352a21aae9354fcf1e467a64e8424784d891e626fc353e5ce88752c4a6f`. Apply [06](export/libhao/instalat/06-GENRES-BARE-r1.patch) for the R6E runtime source; computed tree digest `e7f3a65daacbde940a77f00c272e3d38cbdbc02563b6ba81402b07c2b386d19e`. [Independent receipt](SOURCE-PATCH-VERIFICATION.txt) and [source tree manifest](R6E-RUNTIME-SOURCE.manifest).
4. The executor reports compiling for `x86_64-apple-macos13.0` with clang and SDK 14.5. Reconcile the actual compiler, target, private Apple inputs, build flags, signature and output identity before compiling. Source-patch verification does not reproduce the installed runtime binary `17cf46cb`.
5. Candidate 07 is not installed. From a separate R3+06+07 tree, apply either the AirDrop 08 or USDZ 08–14, never both based on numbering alone. The verified source digests are recorded in the receipt. The r7 diagnostic stack patch is test-only. No candidate deployment is authorized.

Graphics and Cryptex: the [adapter source](export/adapter/R6C-instalat/), [construction tools](export/tools/r6/), [readback](export/tools/r6/gg_r6e_readback.py) and [receipts](export/reports/r6/) document the transaction. The original R7R4 producer and exact inputs remain required; do not redistribute Apple binaries or substitute a modern upstream version. Complete source gaps are explicitly recorded in the index. The earlier [R4 graphics guide](../r4-source/BUILD.md) remains historical, not the current K1f-ds4 build contract.

All install scripts are historical. Reconcile the actual target and independent recovery, verify protected originals and obtain specific owner authorization before a write. EFI is owner-controlled. This guide is not an executable installation instruction.

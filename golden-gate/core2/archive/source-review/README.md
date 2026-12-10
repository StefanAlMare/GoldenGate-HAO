# Source review staging — DO NOT EXECUTE OR BULK PUBLISH

[Step-by-step build](../../BUILD.md) — sources, requirements, commands, outputs and limits.


This tree is a privacy-filtered transfer of R3 source, scripts, fragments, historical documents and registry/profile for Installer MBP9,1. It is not a public release or a working installer. See SOURCE-PROVENANCE.tsv for original and exported hashes, and EXCLUDED.tsv for withheld material.

Review priority:
1. HAO Penryn diffs in C2-02, C2-03, C2-05, test source/templates and ISA results. Preserve authorship; verify actual patch chain (overlapping cumulative snapshots).
2. WindowServer scheduler source and derived delta. Document carrier provenance separately: R3 describes dss_shim modified with a load command; do not distribute its binary.
3. USB low-DMA fragment `C2-06/E0/kit/GG-C2-12-USB-LOWDMA.fragment.plist` (r2, Darwin 27.2.0). Publish only after provenance/license review, no automatic activation.
4. Initial E0 assembly manifest, E0 install/recovery and other scripts. Scripts may contain target-specific selectors, destructive commands, fixed historical UUIDs and placeholders after redaction; treat as review material, not commands for users. Genericize and qualify separately before release.
5. Reconcile R32/R3 historical states using github-ready/golden-gate/core2/PROFILE.json. Keep originals immutable. R3 includes source material for prepared but not applied filesystem and app-slice fixes: do not label them installed. Correct current donor and state from E0 checkpoint, not stale top-level fields.

The raw inventory, full probe logs, raw signing inventory, exact target snapshot, disk images, actual Apple binaries and owner EFI are not in the publication transfer. Review licensing and source closure before copying candidate sources into the public repository. Do not claim exact independent rebuild. No credentials were found in the selected text with the performed pattern scan; this is not an exhaustive rights/security audit.

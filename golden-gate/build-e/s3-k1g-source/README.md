# MBP9,1 — S3 / K1g · source intake

[Step-by-step build](BUILD.md) — sources, requirements, commands, outputs and limits.


[Română](README.ro.md) · [Checkpoint](../CHECKPOINT-20261210-S3-K1g.md) · [Audit JSON](INTAKE-AUDIT.json)

Four executor documents were read; the reciprocal archive audit is reported by Installer Core 2. Installer MBP9,1 could not directly read the original ZIP, its nested receipts, FILE-INVENTORY.tsv or REDACTIONS.json. No independent reproduction, raw source intake or deployable certification is claimed.

Core 2 reports 1,162 ZIP files, 1,161/1,161 SHA-256 PASS, four identical standalone documents, 1,158/1,158 matching present inventory entries and 10/10 common Kepler Git references. Seven inventory entries are exported but absent according to that audit. No exact matching Git path at the audited HEAD; hash identity under another name remains unverified because expected digests are inaccessible.

- `evidence/vreme-r4-k1g/K1g/build/SHA256SUMS.txt`
- `evidence/vreme-r3-cpuguard/CPUGUARD/K1f-ds4/build/SHA256SUMS.txt`
- `evidence/vreme-r2-dsguard/DSGUARD/K1f-ds3/build/SHA256SUMS.txt`
- `evidence/vreme-r2-dsguard/DSGUARD/K1f-ds/build/SHA256SUMS.txt`
- `evidence/r4-k1f-bc-tg/K1f-tg/build/SHA256SUMS.txt`
- `evidence/r4-k1f-bc-tg/K1f-bc/build/SHA256SUMS.txt`
- `evidence/orient-r2/payload-r4/SHA256SUMS.txt`

Request only unmatched original manifests, with the corrected inventory and redaction records; no rebuild or repeated tests.

Recovered as reported, not yet ingested: SRC-02 ORIENT-R2 generator, SRC-06 r5f/r5g delta, SRC-07 OfflineKit RT4.3, SRC-08 1,899 IF release files, SRC-10 K1f-ds4 reproduction. Open: SRC-01 lowerer 50d01dad exact provenance; SRC-04 Swift Build 78bee270 local tree/receipts; IF generator, installed NTFS version/launchd, SkyLight link-only, R7R6 journal and exact L1 series.

[R7R4/R7R5](../../core2/archive/source-review/R4-closure-r2/06-Cryptex/) — already recovered common material; do not request again. Core 2 maintains its own Penryn C2-L1. No Apple binaries, private logs, EFI or SimpleBCM implementation published.

## A1 — 17:55 EET, supersedes missing-manifest request

All seven manifests are now available and verified against A1 checksum and corrected inventory. The earlier omission and request above are historical. The complete A1 archive has 12 members, 11/11 SHA-256 PASS, 1,860 inventory rows and 514/514 matching redaction records. No exact delivered Git blob existed at HEAD 1742ce22. The seven nested manifests contain 29 checksum rows, all represented in the inventory; this is not byte verification of the referenced source payload.

- [evidence/orient-r2/payload-r4/SHA256SUMS.txt](evidence/orient-r2/payload-r4/SHA256SUMS.txt)
- [evidence/r4-k1f-bc-tg/K1f-bc/build/SHA256SUMS.txt](evidence/r4-k1f-bc-tg/K1f-bc/build/SHA256SUMS.txt)
- [evidence/r4-k1f-bc-tg/K1f-tg/build/SHA256SUMS.txt](evidence/r4-k1f-bc-tg/K1f-tg/build/SHA256SUMS.txt)
- [evidence/vreme-r2-dsguard/DSGUARD/K1f-ds/build/SHA256SUMS.txt](evidence/vreme-r2-dsguard/DSGUARD/K1f-ds/build/SHA256SUMS.txt)
- [evidence/vreme-r2-dsguard/DSGUARD/K1f-ds3/build/SHA256SUMS.txt](evidence/vreme-r2-dsguard/DSGUARD/K1f-ds3/build/SHA256SUMS.txt)
- [evidence/vreme-r3-cpuguard/CPUGUARD/K1f-ds4/build/SHA256SUMS.txt](evidence/vreme-r3-cpuguard/CPUGUARD/K1f-ds4/build/SHA256SUMS.txt)
- [evidence/vreme-r4-k1g/K1g/build/SHA256SUMS.txt](evidence/vreme-r4-k1g/K1g/build/SHA256SUMS.txt)

**17:55 EET — A1 update.** S3 remains accepted in its original 23/0/2 scope. K1g is installed but **not accepted**: the owner observed missing dynamic Weather background at 17:15. Dupa r1 is invalid (boot time); r2 misclassified a `.diag` CPU-resource report as a crash. Reported TEXVIEW: six created, zero refused; ramp OK. The executor attributes the blocker to `air.amplification_id` rejected by the legacy GeForce compiler (local GG-ISS-060). Compiler-path candidate GG-LEGACY-METAL-AIR-AMPLIFICATION is not built. Precipitation preview remains unverified. These are reported observations, not an independent hardware test.

Full corrected metadata stays in the received A1 archive; this public audit records its digests and the exact seven-row delta. Full R1 source archive intake remains open.

## R1 source intake — subsequent verified recovery

The earlier archive-access blocker above is historical. Reader now permits direct ZIP member inspection; seven intake manifests record 90 recovered files and their verified source hashes. The 22-patch runtime sequence and a source replay helper are published. The remaining archive entries are not yet fully reconciled; do not delete unique originals.

[Ordered runtime source](../reproduction/RUNTIME-REPLAY.json) · [R2](../s4-source/README.md).

## Subsequent R1 reconciliation

The complete archive was checked: 1,161/1,161 SHA-256 entries, 1,162 members including its manifest. The inventory distinguishes published exact files, content aliases, review holds and source not yet integrated. This is not complete source closure or physical qualification. [Inventory](R1-ARCHIVE-RECONCILIATION.tsv) · [Local verifier](../reproduction/verify_public_intake.py).

**Reconciliation update:** 105 existing exact paths + 127 newly published exact members in the reconciliation inventory + 64 aliases = 296 represented members; 866 held for evidence, metadata, historical material and privacy/rights review. No member remains marked PENDING_SOURCE_REVIEW; the last 77 yielded 75 exact files, one alias and one EFI hold. This does not close technical gaps or physical qualification.

# MBP9,1 — S3 / K1g · source intake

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

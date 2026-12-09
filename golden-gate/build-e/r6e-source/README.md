# R6E — source archive and verification

[Română](README.ro.md) · [Physical checkpoint](../CHECKPOINT-20261209-R6E.md) · [Claims and evidence](EVIDENCE.md) · [Research](RESEARCH.md) · [Rebuild guide](BUILD.md)

**MacBookPro9,1 · 26B131 · checkpoint 9 December 2026, 16:52 EET.** The complete supplied text-source handover, `GG-HANDOVER-MBP91-R1-github.zip`, has been preserved as individual browsable files. This is a research/source archive, **not an installer or ready-to-deploy package**.

## Integrity and provenance

- Received ZIP SHA-256: `7d5d3eacbb1c797f24319f34d475cb191abd4a559bdbe0ef67eabfb97a680871`; 1,581,951 bytes; 333 files. All 332 manifest entries and 237 provenance rows were verified independently.
- All 333 received files are represented in [export](export/). The original checksum list is retained as [SHA256SUMS.received](export/SHA256SUMS.received). Thirty-five files received additional narrow private-host-label redactions; [SHA256SUMS](export/SHA256SUMS) covers the resulting 333 files. The [publication inventory](PUBLICATION-INTEGRITY.json) records received and published hashes, sizes and Git object identities for all 334 export files, including the new checksum list.
- All 56 shell scripts and 29 Python files passed syntax checks. No historical operational script was executed. The original source reports and historical README language are retained as evidence, including superseded statements.
- [Independent offline source-patch verification](SOURCE-PATCH-VERIFICATION.txt): original HAO archive and R3 tree verified; R3+06 source applied cleanly; candidate 07 and the independent AirDrop branch reproduce the supplied per-file manifests; USDZ and r7 source tree digests match the reported prefixes. No macOS compilation or hardware retest is claimed.

## Material available for inspection

| Area | Source and records |
|---|---|
| Current reported installed state | [Reconciled inventory](INSTALLED-STATE.json), [original handover](export/docs/GG-MBP91-Handover-ChatGPT-20261209-R1.md) |
| Original HAO foundation | [R3 upstream and original source export](../r3-source/README.md), [series](export/libhao/serie-R3/SERIES) |
| Installed runtime delta | [06-GENRES-BARE](export/libhao/instalat/06-GENRES-BARE-r1.patch), [reconstructed source manifest](R6E-RUNTIME-SOURCE.manifest) |
| Graphics and provider | [Installed adapter](export/adapter/R6C-instalat/), [R6E cache tools](export/tools/r6/), [build and installation records](export/reports/r6/) |
| Spotlight | [Source](export/adapter/objc-gap/gg_x86_objc_gap.c), [study](export/docs/studii/GG-HAO-X86-OBJC-GAP-Predare-R5.md), [scripts](export/scripts/spotlight/) |
| Xcode and NTFS | [Xcode tools](export/tools/xcode/), [Xcode receipts](export/reports/xcode/), [NTFS source and guard](export/data/ntfs-guard-r3/) |
| Camera candidate | [S2 source](export/adapter/S2-calificat/), [qualification](export/reports/etapa2/) |
| Uninstalled research | [AirDrop](export/libhao/ramura-airdrop/), [USDZ 08–14](export/libhao/ramura-usdz/), [USDZ receipts](export/reports/usdz/), [retired variants](export/libhao/retrase/) |
| Engineering history | [Studies](export/docs/studii/), [tests and fixtures](export/tests/), [historical scripts](export/scripts/), [original executor registry/profile](export/registry/) |

## Reuse and remaining gaps

Use the source verification and [build guide](BUILD.md) from an isolated checkout. The incoming `registry/GG-MANIFEST-MBP91-R1.json` still identifies the older R1 snapshot; it is retained unmodified except applicable privacy masking and is **not the current installed manifest**. Use the reconciled inventory and receipts for the current checkpoint. The local 55-issue/24-intervention counts are not the public logical-family totals.

The full active K1f-ds4 framebuffer source (DSGUARD/CPUGUARD), exact lowerer build provenance, r5f identity delta, original R7R4 producer/build inputs, interface-definition generator, Swift Build tree and remaining [source-closure entries](../../source-closure/README.md) are not all supplied. Earlier source exports and exact upstream sources remain available. No complete byte-for-byte reconstruction of every installed binary is claimed. Stage S2, USDZ and ERRBOX are not installed repairs.

Original Apple software, donor images, private EFI, large private logs and proprietary binaries are excluded; no personal credentials are distributed. Source rights and notices remain component-specific. Historical scripts contain transaction identities and local placeholders: never execute them unchanged against a real disk. [Licensing and sharing](../../LEGAL.md).

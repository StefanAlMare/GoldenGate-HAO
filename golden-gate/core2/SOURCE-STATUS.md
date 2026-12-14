# Source and publication status

**R348 / R6.28 installed.** C2N-B + R2 with UPSTREAM-R1 and applied C2X, snapshot `C57D92A6`. [R10 technical status](r10-source/STATUS.md).

**R9 installed reference — C2N-B + R2.** Snapshot `5F1B9AA3`, Cryptex `415cc752`. R318 / R6.13 records scoped physical results. Full R2 acceptance remains open. [R9 status, evidence and build](r9-source/STATUS.md).

[Step-by-step build](BUILD.md) — sources, requirements, commands, outputs and limits.


Source transfer R3 contains the local HAO Penryn patch series, test source and templates, WindowServer scheduler reference/modified source, installer and diagnostic recipes and build-scoped EFI fragments. The upstream base is `lythka/hao-runtime@e0422273b6c78d35b065c903c2342cb3205b5286`; final local commit is `951851083a0c52d66b7d6a276ff25f599c45caaa`. Local commits are provenance, not publicly resolvable URLs until actually published.

Source review must retain upstream MIT notices and confirm rights for the project additions and other dependencies. P1/P2/P3/P5 diffs are development checkpoints that may overlap; inspect their base/indexes and reconstruct the intended chain before claiming a complete reproducible source release. Do not apply every cumulative diff blindly.

The R3 transfer lacks source clones, actual tested binaries, proprietary Apple components, disk image, EFI kexts, and private live diagnostics. The exact rebuild is not independently demonstrated. The inherited lowerer and other MBP9,1 source gaps remain to be reconciled. The installed WindowServer carrier uses a `dss_shim` with a load command; distinguish HAO code from the native carrier and audit the GG-ARCH-2.3 exception/provenance before claiming original macOS untouched. Boot arguments were owner-selected; do not describe the security policy as stock or recovery as fully qualified.

Only publish original project-owned source or legally redistributable upstream/third-party material. Do not redistribute Apple binaries, disk images, full EFI configurations, machine identities or private logs. Source-review files with privacy substitutions are historical review copies, not the exact executed artifacts. No automatic activation or general deployment is authorized.

## Independent source verification

Transfer integrity: 134/134 SHA-256 entries and 115/115 source-provenance rows verified. All 135 received files are represented in the [research archive](archive/), including the intake manifest and historical versions. The two inventory collectors have their embedded compiled Mach-O probe payload omitted and execution disabled in the public copies. Probe CPU source is retained. No Apple binaries, disk images, personal EFI or private raw evidence are distributed.

[Public inventory and hashes](PUBLICATION-INTEGRITY.json) · [Public checksum list](archive/PUBLIC-SHA256SUMS.txt) · [Original HAO MIT license](HAO-UPSTREAM-LICENSE).

### Verified Penryn runtime source chain

The already verified upstream e0422273 runtime archive from the R3 export was extracted into an isolated directory and these four deltas were applied in order:

1. [Cumulative Penryn P5 profile](archive/source-review/R3/C2-03/patches/GG-C2-HAO-PROFILE-PENRYN-P5.diff).
2. [VARSNIFF VEX](archive/source-review/R3/C2-03/patches/GG-C2-HAO-VARSNIFF-VEX.diff).
3. [Runtime revision 2](archive/source-review/R3/C2-03/patches/GG-C2-HAO-RUNTIME-REV2.diff).
4. [Golden Penryn series](archive/source-review/R3/C2-05/GG-C2-HAO-GOLDEN-SERIES-PENRYN.diff).

All 36 changed-file preimages and postimages match the Git blob prefixes in the patches. P1–P3 are historical cumulative checkpoints, not additional patches to apply over P5. The [independent receipt](SOURCE-PATCH-VERIFICATION.txt) and [reconstructed source manifest](CORE2-PENRYN-SOURCE.manifest) permit source inspection. The original local Git object graph and authoritative full-tree manifest were not supplied; exact local commit or binary reproduction is not claimed.

[WindowServer scheduler sources](archive/source-review/R3/C2-06/E0/ws-scheduler/) and [verified delta](archive/source-review/CORE2-WINDOWSERVER-SCHEDULER-DELTA.diff) are for study. The The startup-layer fragment (withheld) is Darwin 27.2.0-specific, not the owner's EFI and not an automatic activation recipe. The carrier integration involves a load-command adaptation; no Apple carrier binary is redistributed and the specific owner approval is not generalized. Original MIT notices and third-party rights are preserved.

Historical scripts are research records: some contain local selectors, privacy placeholders and disk-writing operations. Do not execute unchanged. General installer qualification and full E0 reproducibility remain open.

## R4 intake — 10 December 2026

80/80 internal SHA-256 entries verified, 75 text files archived, five compiled artifacts excluded. [R4 archive](archive/source-review/R4/README.md) · [Integrity inventory](archive/source-review/R4/PUBLICATION-INTEGRITY.json) · [Claim/evidence and exact recovery matrix](R4-CLAIM-EVIDENCE.json) · [R4 dossier](CHECKPOINT-20261210-R4.md). Reuse published common sources; recover exact inputs and receipts instead of duplicating them. No automatic activation.

## Incremental recovery — 10 December 2026

[Original seven-patch Penryn series and XCRUN manifests](archive/source-review/R4-closure/README.md) · [Intake and remaining requests](archive/source-review/R4-closure/INTAKE.json). SHA-256 verified for ten selected recovered files. Penryn incremental chain agrees with the previously verified cumulative series at the Git identity level for 27 files; use only one series. Three XCRUN helpers match upstream 52774882 exactly. This is not an independent rebuild, new physical acceptance or complete source closure; private receipts, producers and rights remain to be recovered. No recipe is admitted to automatic activation.

## R2 recovery — registry R85, 10 December 2026

[Source and receipt dossier](archive/source-review/R4-closure-r2/README.md) · [Per-file disposition inventory](archive/source-review/R4-closure-r2/R2-INVENTORY.json) · [Active-manifest reconciliation](archive/source-review/R4-closure-r2/09-Registru/R85-STATE-RECONCILIATION.json). SimpleBCM/XCRUN/LS-SLICE generators, R7R4 producer and selected receipts recovered. LS-SLICE 7+2 adaptations, four SIP-protected apps untouched; NTFS RW post-restart receipt. Registry has 54 issues and 22 historical recipes, not 22 active patches. Safari navigation remains open; capture r1 is a probe, not a repair. No complete reproduction or automatic activation claim.

## R122 — R6/R6.1 recovery

[Sources, evidence and remaining inputs](archive/source-review/R6-R122/README.md) · [Matrix](archive/source-review/R6-R122/CLAIM-EVIDENCE.json) · [Integrity](archive/source-review/R6-R122/PUBLICATION-INTEGRITY.json). 95/95 + 7/7 entries checked. R6 reported results are not a full reproduction. EFI configurations and SimpleBCM implementation are withheld from the current public distribution at the owner's instruction. Historical references are subject to this policy.

## R6.2 / R7 recovery, later R163 register

[Recovered evidence and build contracts](archive/source-review/R6.2-R7-recovery/README.md) · [R163 scoped state](archive/source-review/R6.2-R7-recovery/R163-PUBLIC-STATE.json). R6.2 receipts and C2-L1 build/ISA contract are recovered. GG-C2-69: 18/0/1; R6G installed and 14/0 verification reported in R7. [R4 recovery](archive/source-review/R4-recovery-20261211/README.md) now provides exact PCQ/Xgc linking flags, original GG-C2-70/71 receipts, ordered C2-L1 patch/build evidence and Swift Build lock/build/matrix. Independent rebuild and physical rollback remain open. No new physical test was run. Historical scripts are not deployment admission.

**SRC-04, 11 December:** the recovered Swift Build Git tree is exactly reproducible from [official upstream 2d847030](https://github.com/swiftlang/swift-build/commit/2d847030c63961cb1cf8cbb6ad2bc7245fdfeb09); 1,310/1,310 tracked entries match. [Verification](../source-closure/recovery-20261210/SWIFTBUILD-CORE2-UPSTREAM-AUDIT.json). The actual local toolchain/build/link inputs, receipts and physical qualification remain separate open items.

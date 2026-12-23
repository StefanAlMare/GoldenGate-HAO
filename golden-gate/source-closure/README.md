# Source closure — code, provenance and reproducibility

[Installer E3 · 26C62 in a VM](../installer/e3-source/STATUS.md) · [Source replay](../installer/e3-source/BUILD.md) · [Evidence](../installer/e3-source/EVIDENCE.json)

Run-15 required diagnostic interventions and a manual restart. Clean release and physical installation remain unqualified.

[Installer E2 · Virtual USB to desktop](../installer/e2-source/STATUS.md) · [Build, test and recover](../installer/e2-source/BUILD.md) · [Timeline](../installer/CHRONOLOGY.md) · [Evidence](../installer/e2-source/EVIDENCE.json)

VM only. Separate OpenCore and a restart were required. Device cleanup failed two simulated safety checks.

[MacBookPro9,1 · S26 · investigation complete](../build-e/s26-source/README.md) · [Full history](../build-e/s26-source/HISTORY.md) · [69 patches](../build-e/s26-source/PATCHES.md) · [Build and verify](../build-e/s26-source/BUILD.md) · [Evidence](../build-e/s26-source/EVIDENCE.json)

The 37 patches reconstruct the exact L18 source tree. Binary reproduction on another Mac and a complete S5 image build depend on the inputs listed in the guide.

**History through S24**

[MBP9,1 S24 · internal SATA](../build-e/s23-source/README.md) · [Build, integration, verification and recovery](../build-e/s23-source/BUILD.md)

S24 · L17 source replay succeeded. The x86_64 Wi-Fi helper matches byte for byte. SDK 26.5 cannot build all of L17 and the local r5k binary differs from the reported one.

[Global A–E and Core 2 audit](GLOBAL-AUDIT.md) · [Consolidated SOURCE-CLOSURE register](SOURCE-CLOSURE.json).

[Step-by-step build](../BUILD-GUIDE.md) — sources, requirements, commands, outputs and limits.

[MBP9,1 S8 source and artifacts](../build-e/s8-source/STATUS.md). The seven recorded S8 binaries and independent L6 source-tree replay are available. Cryptex producer inputs, independent macOS binary rebuilds and recovery qualification remain open.


[Română](README.ro.md) · [R4 source export](../build-e/r4-source/README.md) · [Technical index](../TECHNICAL-INDEX.md)

**Objective:** every project-owned repair has its exact source, build contract and evidence. Third-party source is preserved or pinned to an immutable upstream revision, with the original license and attribution. An installed binary, a candidate source tree and a reproducible build are different evidence levels.

The [machine-readable source-closure register](SOURCE-CLOSURE.json) is a recovery and dependency inventory, not a deployable recipe. The R3 and R4 verified source exports remain intact.

## Project-owned and mixed-lineage work still to collect

| ID | Material | Current scope |
|---|---|---|
| SRC-01 | Exact Metal framebuffer lowerer | Five historical source literals verified. The independent macOS build reproduced 50d01dad exactly. The historical execution receipt remains open. |
| SRC-02 | Orientation definitions | Independent historical min/fam regeneration bit-identical: 2/2 unit and 2/2 definition digests, family matches published R4. ABI selection and physical receipts separate. |
| SRC-03 | NTFS daemon and integration | R3 source and extracted compile/launchd template published. [Historical R3 deployment readback](recovery-20261211-mbp91-r1/SRC-03-ntfs/R3-DEPLOYMENT-READBACK.json) records four installed digest prefixes. Full digests, the original compiler receipt and exact MBP dependency identities remain open. |
| SRC-04 | Native Intel Swift Build | Upstream 2d847030; 78bee270 is native service binary SHA-256 prefix. Historical C/D/E migrations and C-LD sources recovered; exact build/lock and specified raw receipts open. |
| SRC-05 | Metal ABI and Cryptex | Common producer, Login ABI/SkyLight link-only and historical partial contract recovered. R7R6 HOLD unchanged. Complete common inputs and coherent rollback open. |
| SRC-06 | Retained HAO identity | r5e–r5h ordered sources published; executor-reported r5g bit-identical. Independent build replay open. |
| SRC-07 | Common update engine / OfflineKit | RT4–RT4.4 source-only replay verified 5/5 from one base and four deltas; Snapshot embedded privacy hold and separate OfflineKit contract, installer/update qualifications open. |
| SRC-08 | IF data set and generator | 1,899 local unit digests verified; exact-set official release verifier published, not yet run on official bytes. Original upstream generator open. |
| SRC-09 | R3/L1/L2 runtime source replay | 22 ordered patches and 10 upstream archive parts published. Independent R3, L1 and L2 source replay passed. Exact binary builds remain separate. |
| SRC-10 | K1f-ds4 / K1g framebuffer | Main sources, build contract and seven A1 manifests published. Historical inputs and independent replay open; K1g not accepted. |
| SRC-11 | Core 2 Penryn and platform build | R4: apply/verification receipts, C2-L1 ordered series/build log, PCQ/Xgc link flags, original Swift lock/matrix recovered. GoldenGateStart original unavailable; exact replay and physical rollback open. |

### Recovered provenance

The lowerer candidate's 21 published files were compared to [lythka's initial framebuffer recipe](https://github.com/lythka/hao/tree/1e2ab1462c2b1f1c2a39ce2d92c88bb7d6cdcc2d/patches/golden-gate-metal-framebuffer): **16 identical Git blobs**, 5 different or local. This does not establish that the candidate produced installed SHA-256 `50d01dadc4be156fc109619c913acb5031f0d39a5e42cb4b90a488e0ddf34c7b`. The historical recipe includes an Apple-driver edit; its activation is not authorized in Build E.

[Metal ABI adapter source](../build-e/r3-source/export/R3-active/01-libhao_identity/archive-guard-r3/reference/adapter.m) and [archive guard](../build-e/r3-source/export/R3-active/01-libhao_identity/archive-guard-r3/source/archive_guard.h) already match the reported G5 source digests. The exact combined provider build and cache integration are not established by those two source matches alone. [Retained identity source](../build-e/r3-source/export/R3-active/01-libhao_identity/base/identity/native_bundle_identity.gg.c) matches the base used in the [R5ID test receipt](../build-e/r4-source/evidence/research/Proba-R5ID-20261208-021643.txt), which reports reproducing the R3/R4 installed identity. No independent macOS recompilation is claimed.

## Upstream and third-party dependencies

| Dependency | Source and status |
|---|---|
| HAO runtime | [Prepared upstream source and exact local series](../build-e/r3-source/BUILD.md). |
| FAT/exFAT | [Complete original MIT recipe](https://github.com/lythka/hao/tree/eb2beab7d468c1d9b96c7e028fb09da503cbbec5/patches/golden-gate-fat-kext-mount), declaration, three seed files and tests, pinned to `eb2beab7`. This is a source reference; no automatic activation. |
| HAO interface data | [Official release](https://github.com/lythka/hao-runtime/releases/tag/v0.0.1-beta.1) and published asset digest pinned; full locally recorded IF archive digest listed separately. Asset bytes and generator still need recovery. |
| macFUSE 5.5.0 | [Exact upstream source revision](https://github.com/macfuse/macfuse/tree/60ce6003f470896a0dfb6bf6649360d8484d2a65), submodule revisions and official release digest pinned. The kernel extension is closed source according to upstream; use the official dependency, not an alleged source rebuild. |
| NTFS-3G | [Original 2022.10.3 reference source](https://github.com/tuxera/ntfs-3g/tree/78414d93613532fd82f3a82aba5d4a1c32898781). This is the separately recorded build candidate, not confirmation of the installed MacPorts port version. |
| Swift Build | [Pinned historical upstream](https://github.com/swiftlang/swift-build/commit/2d847030c63961cb1cf8cbb6ad2bc7245fdfeb09); MBP receipt and Core2 tracked tree agree. Current installed lineage and platform-specific build contracts remain open. |
| Apple SDK / macOS donors | Authorized local inputs only. No redistribution of proprietary software, donor images or personal EFI. |

Prepare the FAT/exFAT recipe directly from the author and verify every file hash. [Instructions](../../tools/upstream/README.md) · [MIT notice](vendor/hao-fat-exfat/LICENSE).

```sh
python3 tools/upstream/prepare.py fat-exfat
python3 -B -m unittest discover -s golden-gate/source-closure/vendor/hao-fat-exfat/tests
```

The `plutil` byte-generation case requires Apple's compatible macOS tool. The test command does not install a recipe. The other upstream dependencies remain separately licensed; pinned Git revisions and official assets must not be confused with a redistributable full binary package.

## Acceptance

For each recovered tree, record origin, exact revision or original SHA-256, local changes, dependencies, compiler/SDK identities, output digests and tests. Retain original evidence separately from redactions. Reconcile only the missing dependency; do not rebuild unchanged components merely to collect sources. Do not mark the source collection complete until every project-owned gap is closed or a precise, independently verifiable limitation is recorded.

This inventory does not authorize EFI writes, installation, Cryptex replacement, or changes to original macOS/OCLP/PSP.

## 9 December addendum — two platforms

[R6E sources](../build-e/r6e-source/README.md): complete supplied publishable text handover, runtime tree reconstructed offline, adapter/cache tools, NTFS r3 and separate candidates. Full K1f-ds4 source, definition generator, r5f delta, R7R4 producer and exact toolchain remain to recover.

[Core 2 sources](../core2/SOURCE-STATUS.md): four verified Penryn deltas, 36 verified pre/post entries and source-tree manifest. No full binary or local Git object graph reproduction claim. Private raw Golden evidence is not redistributed. The JSON inventory remains complete=false.

## 10 December addendum — Core 2 R122 (historical; see Recovery R1 below)

[R122 dossier](../core2/archive/source-review/R6-R122/README.md) · [Claim/source/evidence matrix](../core2/archive/source-review/R6-R122/CLAIM-EVIDENCE.json). Verified source intake includes PCQ/Xgc, Kepler r3, CoreWiFi/CoreSpotlight and JSC-AVX; physical results are scoped, not full reproducibility. The exact missing common-input and link contracts, physical receipts, LS-SLICE ISA receipt, GG-C2-68 matrix sources and C2-L1 build/fixtures, and original GoldenGateStart source remain open. Do not request material already recovered under R85/R122. EFI and SimpleBCM implementation withheld. SOURCE-CLOSURE.json remains incomplete; the permanent handover reconciliation rule in [AGENTS.md](../../AGENTS.md) applies across platforms.

## 10 December addendum — MBP9,1 S3/K1g

Executor-reported recoveries only; the R1 ZIP could not be opened directly. Seven manifests remain unmatched by exact Git path; expected SHA-256 values not accessible. Original inventory and redaction corrections pending. [Intake audit](../build-e/s3-k1g-source/README.md).

## A1 update — seven manifests recovered (10 December, 17:55 EET)

The earlier seven-manifest omission is closed: 11/11 A1 checksums, 7/7 manifests, 1,860 inventory rows and 514/514 redaction rows reconciled. The nested manifests are published with exact delivered Git-blob identities. This does not close SRC-02/SRC-10 or the full R1 source intake. The full corrected metadata remains in the received A1 archive. [A1 audit](../build-e/s3-k1g-source/INTAKE-AUDIT.json).

## 10 December — R1/R2 source recovery update

R1 ZIP member access is now established. The exact ordered R3→L1→L2 source sequence is published (22 patches). The 12 December independent replay verified all five source checkpoints through L2. R1 root manifest audit: 90 direct paths, 22 digest references, 1,049 unreconciled entries (812 evidence entries). R2 accounting: 139 exact published files, 21 alias paths, 31 private holds and the original root checksum list retained with the archive. This is coverage accounting, not complete source or binary reproduction. Historical lowerer, Swift Build, IF generator, installed NTFS, SkyLight link-only and R7R6 remain open. No Core 2 changes.

[Runtime replay](../build-e/reproduction/RUNTIME-REPLAY.json) · [R2](../build-e/s4-source/README.md).

## R1 reconciliation — complete archive

1,161/1,161 SHA-256 entries verified. The 1,162-member inventory separates exact published material, content aliases and remaining review items. Complete source closure remains open; Apple images, restricted material and private data are not published. [R1 inventory](../build-e/s3-k1g-source/R1-ARCHIVE-RECONCILIATION.tsv) · [Local verifier](../build-e/reproduction/verify_public_intake.py).

**Reconciliation update:** 105 existing exact paths + 127 newly published exact members in the reconciliation inventory + 64 aliases = 296 represented members; 866 held for evidence, metadata, historical material and privacy/rights review. No member remains marked PENDING_SOURCE_REVIEW; the last 77 yielded 75 exact files, one alias and one EFI hold. This does not close technical gaps or physical qualification.

## 10 December — centralized local recovery

The iMac recovery inventory locates the exact historical framebuffer binary and candidate source archive (SRC-01), R7R6 constructor/receipt, original IF archive, RT4.3 Snapshot wrappers and Core 2 R6.2 archive and C2-L1 source tree. Locations are not yet source-to-binary proof. [Historical Xcode Locations source](historical-toolchain/GoldenGate-Xcode-Locations.command.txt) and [provenance](historical-toolchain/PROVENANCE.json) are now available as a privacy-redacted, non-deployable historical reference. Swift Build exact source, lowerer lineage, generator and physical qualification gaps remain open. No new physical results were claimed at this historical intake checkpoint; the later R7/R163 projection is recorded below. The private local inventory is not redistributed.

## Recovery R1 — recovered files, 10 December

[Reviewed intake](recovery-20261210/INTAKE.json) · [Framebuffer archive manifest](recovery-20261210/framebuffer-candidate/ARCHIVE-MANIFEST.json) · [R7R6 constructor and HOLD receipt](recovery-20261210/cryptex-r7r6/Result-PROJECTION.json) · [IF audit](recovery-20261210/IF-ARCHIVE-AUDIT.json) · [Core 2 R6.2/R7 evidence](../core2/archive/source-review/R6.2-R7-recovery/README.md). 19/19 selected file identities and 17/17 R6.2 checksums verified. 68 distinct historical framebuffer files: 63 already present, five additional candidates published; exact lowerer build still open. IF local archive matches all 1,899 previously published digests; upstream generation remains open. R7R6 is historical HOLD, not boot admission. R7 reports R6G installed; R163 contains later scoped results, not full physical qualification. No EFI or restricted Apple payload is distributed.

[Framebuffer source crosswalk and reconstruction procedure](recovery-20261210/framebuffer-candidate/README.md): all 68 archived distinct contents have matching Git blobs; exact installed lowerer provenance still open.

**Current Core 2 source-closure reference:** [R163 projection](../core2/archive/source-review/R6.2-R7-recovery/R163-PUBLIC-STATE.json). The LS-SLICE ISA and C2-L1 qualification receipts have been recovered; do not request them again. Raw GG-C2-70/71 apply/verification, GG-C2-68 and Swift/Xcode build receipts, exact PCQ/Xgc link flags, original GoldenGateStart source, C2-L1 build inputs and physical rollback remain open. Source closure remains incomplete.

## 11 December — SRC-04 Core 2 upstream source identity

The recovered local commit [2d847030](https://github.com/swiftlang/swift-build/commit/2d847030c63961cb1cf8cbb6ad2bc7245fdfeb09) and tree `bb993399bfcc4034a8e12d397c883143df244fa2` match official Swift Build upstream. All 1,310 tracked paths, modes, object types and SHAs match, zero differences. [Independent audit](recovery-20261210/SWIFTBUILD-CORE2-UPSTREAM-AUDIT.json) · [Build guide](../core2/BUILD.md). Retain the upstream Apache 2.0 licence with Runtime Library Exception; no duplicate source import. Build/link contract, dependency resolution, raw receipts, MBP revision and physical qualification remain open.

## 11 December — existing contract reconciliation

[MBP91 Swift Build and NTFS R3 audit](recovery-20261210/MBP91-SWIFTBUILD-NTFS-CONTRACT-AUDIT.json). Historical MBP native Swift Build receipt identifies the same upstream revision as Core2 and seven resolved dependencies; the Core2 inventory's observed swift-system checkout differs, so do not equate the platform locks. NTFS R3 constructor already contains the authored flags, frameworks, ad hoc signing and launchd template. Installed readback and remaining build inputs are open. No new physical result or installation.

## 11 December — ORIENT source replay (SRC-02)

[Independent audit](recovery-20261210/orient-replay/REPLAY-AUDIT.json) · [Replay helper](recovery-20261210/orient-replay/replay_orient.py). Exact original generator and predecessor Git blobs checked; 8 baseline records round-trip, 9 min and 50 fam records regenerated. Both unit and full-definition SHA-256 values match the historical manifest; family is the exact published R4 blob. Only one body line changed in each result. The recovered addition lists are decoded from published candidates, not a new inference of the Apple ABI. From repository root:

```sh
python3 golden-gate/source-closure/recovery-20261210/orient-replay/replay_orient.py
```

Source-only reproduction; no target changes or new physical qualification.

## 11 December — MBP91 GitHub source intake R1

[Verified intake](recovery-20261211-mbp91-r1/README.md) · [120-row material crosswalk](recovery-20261211-mbp91-r1/INTAKE.json) · [RT4 source replay](recovery-20261211-mbp91-r1/installer-rt4/REPLAY.json). Archive and 122/122 checksums verified; 120/120 material rows classified, 100 represented publicly and 20 raw disk logs retained privately. The 68 framebuffer source contents were already present. New material includes extracted NTFS compile/launchd templates, Login ABI R4 linking and SkyLight link-only stub, historical step10 metadata and RT4–RT4.4 reconstructed 5/5. No new physical qualification or source-to-installed-binary proof.

## 11 December — MBP91 R1 expanded archive

**11 December — MBP91 source delta:** 142/142 checksums, 140/140 manifest rows; 120 prior materials unchanged, 20 additional reviewed. Five lowerer source files verified against historical embedded payload; exact binary rebuild reported by Claude, the original execution receipt remained open at that checkpoint. Swift Build 78bee270 is a binary digest prefix, not a Git revision. Historical toolchain migration/LD sources recovered. [Audit and limits](recovery-20261211-mbp91-r1-delta/README.md). [Lowerer source audit](recovery-20261211-mbp91-r1-delta/lowerer/AUDIT.json) · [Receipt classification](recovery-20261211-mbp91-r1-delta/INTAKE.json). No source recollection of the five lowerer sources or a nonexistent Swift commit is required.

## 11 December — Core 2 R4 source recovery

[Reviewed archive](../core2/archive/source-review/R4-recovery-20261211/README.md) · [92-member crosswalk](../core2/archive/source-review/R4-recovery-20261211/INTAKE.json). All 92 material hashes match the manifest; 85 text members represented publicly, 2 binaries and one host-key warning retained privately, four empty files represented by metadata. The 14 C2-L1 patch headers match the original log; 26 index transitions cover 12 changed paths with zero endpoint mismatches against both recorded 1,089-entry manifests. GG-C2-70 PASS and GG-C2-71 14/0 receipts recovered. Original Swift lockfile and successful build log recovered (Core2 swift-system 1.9.1). GG-C2-81 final 3/0 app scope; SwiftPM xcodebuild rc74 outside counted PASS. GG-C2-68 aborted and rollback never executed. No new hardware test or independent binary rebuild.

**11 December — IF writer distinction (SRC-08):** [Pinned official reference writer](https://github.com/lythka/hao-runtime/blob/e0422273b6c78d35b065c903c2342cb3205b5286/tools/hao_ifunit.py) is present with the same Git blob at the checked main HEAD. It writes and validates units using supplied records TSV and library UUID; the original release-specific 1,899-unit input generation/selection and independent official asset verification remain open. [Evidence](recovery-20261210/IF-WRITER-UPSTREAM-REFERENCE.json). Do not request the writer again as a missing generator.

## 11 December — ICON-R4 historical deltas

[Recovery and replay guide](recovery-20261211-icon-r4/README.md) · [Audit](recovery-20261211-icon-r4/AUDIT.json). Two exact deltas retained; composer independently reproduced bit-identical. Transaction needs its historical preimage; the current R3 source is not equivalent. Historical archive only, no deployment or new physical qualification.

## 11 December — Tahoe historical archive intake

[Content audit and source links](recovery-20261211-tahoe-files/README.md). Twenty existing files matched (11 exact, 9 privacy-only); eight Step 16 source/text records recovered with a scratch-build guide. Historical macFUSE and First Launch evidence added. Nested archives/workspace and installed readback remain open.

**11 December — Stage A steps 2–4:** [55-member verified crosswalk and source verification guide](../etape-a/steps-2-4-recovered/README.md). Ten exact final integration sources linked to the historical commit, two intermediate targets and the original Step 4 constructor recovered. Independent build remains open.

**11 December — Stage A steps 14–15:** [Collector source and evidence](../etape-a/steps-14-15-recovered/README.md). Original Step 14 collector recovered with target identity redaction. Step 15 receipts and manifest matched; script and launchd template still missing, no captured observation or physical repair claim.

**11 December — original HAO checkout:** [Git index and candidate source crosswalk](../etape-a/steps-2-4-recovered/CHECKOUT-AUDIT.json). All 2,104 index entries match the original HAO tree; ten inspected delta files match the existing historical integration commit. Initial detection profile recovered, not an installed profile. Equal-size worktree edits not fully excluded.

**11 December — Step 3 hardware artifact build contract:** [original receipt-derived input/output contract](../etape-a/steps-2-4-recovered/STEP3-BUILD-CONTRACT.json). Ten exact source SHA-256 checks and original receipt digest match; 404 output entries recorded. Build-only helper and independent verification instructions supplied, not executed on macOS.

## Current functional closure — owner decision, 11 December

[Active baselines and source groups](ACTIVE-BASELINES.md) · [Machine-readable index](ACTIVE-BASELINES.json). Prioritize active source reconstruction and qualification. Historical gaps remain recorded but are nonblocking unless needed for active reproduction. Latest installed MBP delta and current Core2 carrier mapping remain open. No automatic activation or complete release claim.

## R5 — source preservation and verification

The preserved workspace archive was fully SHA-256 verified and inventoried in place. Step 2 has 14/14 identities verified across both archives. The workspace-only inventory retains its separate 8/14 result. [Stage A crosswalk](../etape-a/steps-2-4-recovered/INTAKE.json). Step 3 has 5/6 in the archive and 6/6 with the already published historical target. The Step 5 constructor matches the published copy. [Evidence](recovery-20261211-tahoe-files/INTAKE.json) · [Historical Step 3 contract](../etape-a/steps-2-4-recovered/STEP3-BUILD-CONTRACT.json).

For each technical handover, bind the eligible delta to the canonical inputs and existing retention evidence. The receipt records ACTIVE dependencies by path and identity, ARCHIVE references, and the reason and release condition for HOLD. Publication does not change local classification. Curent Codex handles transfers and restore verification separately.

[Exact lowerer 50d01dad replay](recovery-20261211-mbp91-r1-delta/lowerer/MACOS-REPLAY.json) with [documented invocation](recovery-20261211-mbp91-r1-delta/README.md#exact-macos-replay). The original historical execution receipt remains separate.

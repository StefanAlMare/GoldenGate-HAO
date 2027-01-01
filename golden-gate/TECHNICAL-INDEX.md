# Golden Gate — technical documentation

**31 December 2026 – 1 January 2027 · [ASUS P8Z77-V · First physical upgrade with the Golden Gate USB installer](ivy-bridge-rx580/UPGRADE.md)**

The assisted upgrade from 27.3 (26C62) to 27.3.1 (26C91) preserved user data. Four repairs followed. The owner confirmed the final result after restart at 19:07. A separate Intel Mac reproduced the two source trees and all six library hashes.

[PC-7 · Display](ivy-bridge-rx580/REPAIRS.md#pc-7) · [PC-8 · Firefox and security cost](ivy-bridge-rx580/REPAIRS.md#pc-8) · [PC-9 · Caches](ivy-bridge-rx580/REPAIRS.md#pc-9) · [PC-10 · Xcode](ivy-bridge-rx580/REPAIRS.md#pc-10) · [Build guide](ivy-bridge-rx580/BUILD.md#27-3-1) · [Verification](ivy-bridge-rx580/VERIFICATION-27.3.1.json) · [Open issues](ivy-bridge-rx580/REGISTRY-DELTA.json)

**29–30 December 2026 · Golden Gate 27.3 (26C62)**

[Mac Pro 5,1 · FirePro W5100](mac-pro-5-1-w5100/README.md) · [Installation](mac-pro-5-1-w5100/INSTALL.md) · [Repairs](mac-pro-5-1-w5100/REPAIRS.md) · [Build and limits](mac-pro-5-1-w5100/BUILD.md) · [Evidence](mac-pro-5-1-w5100/EVIDENCE.json)

Second physical USB installation after the ASUS P8Z77-V and the first on a genuine Mac. Assisted installation on the 121 GB internal Apple SSD. The owner accepted the system on 30 December. All nine installed repairs are confirmed within the reported tests. For MP-9, XCTest and Swift Testing passed together after restart. The owner closed development for this Mac on 27.3 (26C62). Find My remains a known limitation (GG-ISS-392). Physical upgrade remains unqualified.

**26–28 December 2026 · [First physical USB install on the ASUS P8Z77-V](ivy-bridge-rx580/README.md)**

Golden Gate 27.3 (26C62) reached the desktop on an external SSD with OpenCore and manual intervention. The six repairs and rebuild checks below cover 27.3 only.

[PC-1–PC-6](ivy-bridge-rx580/REPAIRS.md#pc-1) · [Build guide](ivy-bridge-rx580/BUILD.md) · [27.3 verification](ivy-bridge-rx580/VERIFICATION.json) · [Evidence](ivy-bridge-rx580/EVIDENCE.json)

[Installer E2 · Virtual USB to desktop](installer/e2-source/STATUS.md) · [Build, test and recover](installer/e2-source/BUILD.md) · [Timeline](installer/CHRONOLOGY.md) · [Evidence](installer/e2-source/EVIDENCE.json)

VM only. Separate OpenCore and a restart were required. Device cleanup failed two simulated safety checks.

[MacBookPro9,1 · S26 · investigation complete](build-e/s26-source/README.md) · [Full history](build-e/s26-source/HISTORY.md) · [69 patches](build-e/s26-source/PATCHES.md) · [Build and verify](build-e/s26-source/BUILD.md) · [Evidence](build-e/s26-source/EVIDENCE.json)

**21 December 2026.** S26 on internal SATA, macOS Golden 27.2.1 (26B131), HAO L18, OCLP 3.0.0, PSP 2.0.9. The owner accepted this Mac. The final protocol recorded 41 passing checks. AMFI remained disabled.

**History through S24**

[MBP9,1 S24 · internal SATA](build-e/s23-source/README.md) · [Build, integration, verification and recovery](build-e/s23-source/BUILD.md)

[S19 · history](build-e/s19-source/STATUS.md) · [Core2 R11](core2/r11-source/STATUS.md) · [Installer R4.1-D/R3](installer/r4.1-d-vm/STATUS.md)

[Global audit and materials to recover](source-closure/GLOBAL-AUDIT.md)

[Project homepage](../README.md) · [Română](TECHNICAL-INDEX.ro.md)

This index separates detailed engineering records from the public introduction. Historical experiments and current physical evidence remain distinct. The live issue register is the canonical source for open and closed technical issues; no count is a general macOS compatibility percentage.

[MBP9,1 S10 · status, evidence and artifact](build-e/s10-source/STATUS.md) · [MBP9,1 S8 · physical acceptance and artifacts](build-e/s8-source/STATUS.md) · [MBP9,1 S9 · apply and evidence](build-e/s9-source/STATUS.md) · [Core 2 · platform status](core2/README.md)

## Development and evidence

| Dossier | Contents |
|---|---|
| [A/B engineering](ENGINEERING.md) | Hardware, first boot and native service boundaries |
| [A/B chronology](ISTORIC-A-B.en.md) · [Repair ledger](REGISTRU-TEHNIC-B.en.md) | Original attempts, measurements and repairs |
| [Build C](build-c/README.md) · [Chronology](build-c/CHRONOLOGY.md) | Clang, Xcode, LTO, MacPorts, Weather, APFS |
| [Build D and E chronology](build-e/CHRONOLOGY.md) | D-era investigations, E0, dated interventions and milestones |
| [Build E](build-e/README.md) | Current physical checkpoint, active HAO lineage, evidence scope and recovery |
| [R6E physical checkpoint](build-e/CHECKPOINT-20261209-R6E.md) | Physical status, regressions and limits |
| [R6E sources](build-e/r6e-source/README.md) · [Evidence](build-e/r6e-source/EVIDENCE.md) | Complete supplied publishable handover, manifest and offline verification |
| [Core 2](core2/README.md) · [Penryn sources](core2/SOURCE-STATUS.md) | Non-AVX profile, Tahoe tests and distinct Golden physical boot |
| [R4 physical acceptance](build-e/CHECKPOINT-20261208-R4.md) | Observations, limits, reserves and recovery |
| [R4 sources](build-e/r4-source/README.md) · [Graphics rebuild](build-e/r4-source/BUILD.md) | Exact code, definitions, evidence, verifiable inventory and gaps |
| [Universal installer](installer/README.md) | Lifecycle architecture, status and acceptance gates |
| [R3 physical acceptance](build-e/CHECKPOINT-20261207-R3.md) | Reported scope, test results and remaining work |
| [R3 source availability](build-e/r3-source/README.md) | Sixteen reported active interventions; original series, source modules, evidence and explicit gaps |
| [Icon persistence — K1c](build-e/ICON-PERSISTENCE-K1c.md) | Dual-GPU initialization, K1/K1b failures, K1c repair and restart/cold-boot evidence |
| [RT2 runtime reconciliation](milestones/gg-i07/rt2-reconcile-v1/MILESTONE.md) | Historical GG-I07 source-tested prototype; R3 scoped physical update now reported, recovery open |
| [Original construction archive](etape-a/INDEX.en.md) | Historical scripts and construction records |
| [Photo gallery](GALLERY.md) | Authentic screenshots and their original captions |

## Current technical progress

![Living issue register](images/project/progress-20261210-mbp91-en.svg)

[Full technical register](governance/ISSUES.md) · [Structured register](governance/ISSUES.json)

The register retains stable issue IDs, dependencies, priority, evidence and validation scope. Reopen the same issue on regression.

## Strategy, governance and attribution

| Document | Contents |
|---|---|
| [Architecture contract](governance/ARCHITECTURE.md) | GG-ARCH-2.3 / E0 / current addenda |
| [Roadmap](governance/ROADMAP.md) | Installer, update, upgrade and acceptance gates |
| [Agent instructions](../AGENTS.md) | Coordination, source history, validation, rollback and incremental publication |
| [Handover template](governance/HANDOVER.md) | Receipts, issue deltas and cleanup |
| [External research](governance/EXTERNAL-RESEARCH.md) | Dated source references, provenance and license gates |
| [Third-party notices](../NOTICE.md) | Attribution and licenses |

### Core 2 routing

The Chief Architect hands materials to Installer Core2. Installer Core2 returns the technical response to the Chief Architect, who hands it to Alexandru. Alexandru forwards it to Claude. For publication, the Chief Architect designates one sender to Current Golden, which maintains the single queue and publication register. Core2 does not forward MBP9,1 batches. [Publication register](governance/PUBLICATION-STATE.json).

When Installer Core2 cannot read the monitoring threads directly, the Chief Architect forwards the relevant findings from Architecture Review, External Contributions and HAO Monitoring with timestamps and sources. Installer Core2 confirms receipt and identifies any missing material before the handover to Alexandru.

## Preserved presentations

The previous detailed homepage, including its complete issue checklist, exact chronology and dated credits, is retained at the immutable Git revision preceding the public redesign:

- [Detailed English dashboard — 5 December 2026](https://github.com/StefanAlMare/GoldenGate-HAO/blob/8a4433f4fb22a9545aaa252838c645a1eb340eab/README.md)
- [Earlier historical overview](HISTORICAL-OVERVIEW.md)

No intervention history, tests, raw evidence, issue IDs or prior engineering records are removed by the redesign.


## Hardware catalog and patch registry (2026-12-06)

[Profiles and evidence](hardware-profiles/README.md) · [Patch registry](patch-registry/PATCHES.md) · [Journey and gallery](PROJECT-JOURNEY.md)

Keep catalog entries separate from accepted packages. Do not declare support or executable import from external reports alone.

## Source closure

[Project source recovery and external dependencies](source-closure/README.md) · [Structured register](source-closure/SOURCE-CLOSURE.json). Exact upstream recipes, provenance, immutable revisions and reproducibility gaps.

[Modular hardware source packages](hardware-profiles/packages/README.md) · [Core 2 installation layout](core2/INSTALLATION-LAYOUT.md) · [Core 2 visual evidence](core2/evidence/README.md).


## S3 / K1g — A1

S3/K1g A1 (10 Dec, 17:55): S3 accepted 23/0/2; K1g installed, not accepted. Seven manifests independently verified; original R1 payload still pending. [Checkpoint](build-e/CHECKPOINT-20261210-S3-K1g.md) · [Intake audit](build-e/s3-k1g-source/INTAKE-AUDIT.json).

[Recovered Core 2 R6.2/R7 evidence and R163 projection](core2/archive/source-review/R6.2-R7-recovery/README.md) · [Shared source intake](source-closure/recovery-20261210/INTAKE.json).

**11 December — source contracts and replay:** [Current 11-category inventory](source-closure/README.md) · [MBP91 Swift Build/NTFS R3 audit](source-closure/recovery-20261210/MBP91-SWIFTBUILD-NTFS-CONTRACT-AUDIT.json) · [Core2 Swift Build upstream tree audit](source-closure/recovery-20261210/SWIFTBUILD-CORE2-UPSTREAM-AUDIT.json) · [ORIENT bit-identical replay](source-closure/recovery-20261210/orient-replay/REPLAY-AUDIT.json).

**11 December — MBP91 source intake R1:** [Reviewed sources and provenance](source-closure/recovery-20261211-mbp91-r1/README.md) · [Exact 120-row disposition](source-closure/recovery-20261211-mbp91-r1/INTAKE.json) · [Source-only RT4–RT4.4 replay](source-closure/recovery-20261211-mbp91-r1/installer-rt4/REPLAY.json).

**11 December — expanded MBP91 source intake:** [Review](source-closure/recovery-20261211-mbp91-r1-delta/README.md) · [Lowerer source audit](source-closure/recovery-20261211-mbp91-r1-delta/lowerer/AUDIT.json) · [Toolchain and receipt crosswalk](source-closure/recovery-20261211-mbp91-r1-delta/INTAKE.json). Five lowerer sources match historical embedded payload; binary reproduction reported, not independently verified. 78bee270 is the native Swift service SHA-256 prefix, not a commit.

# Current functional HAO baselines

[Installer E2 · Virtual USB to desktop](../installer/e2-source/STATUS.md) · [Build, test and recover](../installer/e2-source/BUILD.md) · [Timeline](../installer/CHRONOLOGY.md) · [Evidence](../installer/e2-source/EVIDENCE.json)

VM only. Separate OpenCore and a restart were required. Device cleanup failed two simulated safety checks.

[MacBookPro9,1 · S26 · investigation complete](../build-e/s26-source/README.md) · [Full history](../build-e/s26-source/HISTORY.md) · [69 patches](../build-e/s26-source/PATCHES.md) · [Build and verify](../build-e/s26-source/BUILD.md) · [Evidence](../build-e/s26-source/EVIDENCE.json)

The 37 patches reconstruct the exact L18 source tree. Binary reproduction on another Mac and a complete S5 image build depend on the inputs listed in the guide.

**History through S24**

[MBP9,1 S24 · internal SATA](../build-e/s23-source/README.md) · [Build, integration, verification and recovery](../build-e/s23-source/BUILD.md)

**Confirmed Core2 reference — R434 / R6.73.** R8 boots with the previous USB map. R9 was reinstalled and awaits post-boot acceptance. [R11 status](../core2/r11-source/STATUS.md) · [Build and recovery](../core2/r11-source/BUILD.md).

[Română](ACTIVE-BASELINES.ro.md) · [Machine-readable index](ACTIVE-BASELINES.json) · [Source closure](README.md) · [Build guide](../BUILD-GUIDE.md)

The permanent owner decision of 11 December 2026 prioritizes reproducibility of the currently functioning system. Keep separate the last scope-qualified recoverable checkpoint, actual installed readback, experimental candidates and historical research. Recovered source or an isolated build does not alone qualify the current system for deployment.

| Platform | Last detailed documented state | Accepted evidence and current gap |
|---|---|---|
| MBP9,1 | [S26](../build-e/s26-source/README.md) · [S24](../build-e/s23-source/README.md) | 42/0/0 after boot and 41/0/0 at closure. Physical recovery unqualified. |
| Core2 | [R434 / R6.73](../core2/r11-source/STATUS.md) | R8 confirmed. R9 reinstalled and awaiting post-boot acceptance. |

Historical checkpoints · [MBP9,1 S8](../build-e/s8-source/STATUS.md) · [S9](../build-e/s9-source/STATUS.md) · [S10](../build-e/s10-source/STATUS.md) · [S11](../build-e/s11-source/STATUS.md) · [Core 2 R6H](../core2/r6h-source/STATUS.md).

Counts are inventory records, not fully qualified repairs. The index links source groups to existing build contracts and SRC gaps; it does not assert every recipe is reproducible. No deployable release certification.

Every Installer handover triggers immediate reconciliation of the changed recipe/source/build/readback and functional evidence, and cumulative integration through the existing HAO install/update/repair mechanism. Preserve an accepted recoverable predecessor, reuse unchanged PASS evidence, qualify affected regressions and recovery, and publish the verified bilingual GitHub delta with build/use instructions. Historical gaps remain recorded; they do not block unless required by an active producer. Functional reconstruction is permitted with transparent lineage and verified equivalence.

[MBP9,1](../build-e/s10-source/BUILD.md) · [Core 2](../core2/r6h-source/BUILD.md)

[Reproduction paths and gaps](FUNCTIONAL-REPRODUCTION.md)

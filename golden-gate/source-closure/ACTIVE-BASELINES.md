# Current functional HAO baselines

**Current Core 2 reference — R348 / R6.28.** C2N-B + R2 with UPSTREAM-R1 and applied C2X. [R10](../core2/r10-source/STATUS.md).

[Română](ACTIVE-BASELINES.ro.md) · [Machine-readable index](ACTIVE-BASELINES.json) · [Source closure](README.md) · [Build guide](../BUILD-GUIDE.md)

The permanent owner decision of 11 December 2026 prioritizes reproducibility of the currently functioning system. Keep separate the last scope-qualified recoverable checkpoint, actual installed readback, experimental candidates and historical research. Recovered source or an isolated build does not alone qualify the current system for deployment.

| Platform | Last detailed documented state | Accepted evidence and current gap |
|---|---|---|
| MBP9,1 | [S12 accepted / S14 installed](../build-e/s14-source/STATUS.md) | S12 81/0/0. S14 44/2/0, 56 locally counted recipes and 78 issues. Call latency ISS-076 and physical rollback open. |
| Core2 | [R348 / R6.28 installed](../core2/r10-source/STATUS.md) | Snapshot `C57D92A6`; scoped installation, full acceptance and physical rollback open. |

Historical checkpoints · [MBP9,1 S8](../build-e/s8-source/STATUS.md) · [S9](../build-e/s9-source/STATUS.md) · [S10](../build-e/s10-source/STATUS.md) · [S11](../build-e/s11-source/STATUS.md) · [Core 2 R6H](../core2/r6h-source/STATUS.md).

Counts are inventory records, not fully qualified repairs. The index links source groups to existing build contracts and SRC gaps; it does not assert every recipe is reproducible. No deployable release certification.

Every Installer handover triggers immediate reconciliation of the changed recipe/source/build/readback and functional evidence, and cumulative integration through the existing HAO install/update/repair mechanism. Preserve an accepted recoverable predecessor, reuse unchanged PASS evidence, qualify affected regressions and recovery, and publish the verified bilingual GitHub delta with build/use instructions. Historical gaps remain recorded; they do not block unless required by an active producer. Functional reconstruction is permitted with transparent lineage and verified equivalence.

[MBP9,1](../build-e/s10-source/BUILD.md) · [Core 2](../core2/r6h-source/BUILD.md)

[Reproduction paths and gaps](FUNCTIONAL-REPRODUCTION.md)

# Current functional HAO baselines

**Current installed reference — C2N-B + R2.** Snapshot `5F1B9AA3`, Cryptex `415cc752`. R318 / R6.13 records scoped physical results. Full R2 acceptance remains open. [R9 status, evidence and build](../core2/r9-source/STATUS.md).

[Română](ACTIVE-BASELINES.ro.md) · [Machine-readable index](ACTIVE-BASELINES.json) · [Source closure](README.md) · [Build guide](../BUILD-GUIDE.md)

The permanent owner decision of 11 December 2026 prioritizes reproducibility of the currently functioning system. Keep separate the last scope-qualified recoverable checkpoint, actual installed readback, experimental candidates and historical research. Recovered source or an isolated build does not alone qualify the current system for deployment.

| Platform | Last detailed documented state | Accepted evidence and current gap |
|---|---|---|
| MBP9,1 | [S10 84C69357](../build-e/s10-source/STATUS.md), K1n / L6 / r5i, 54 counted recipes | 68 PASS / 0 FAIL / 0 NOT_VERIFIED. AIR-I16, Finder menus and both AirDrop transfer directions passed. Duplicate discovery, Find My, log stream and recovery are open. |
| Core2 | [R6H C2-L6 and R8 evidence](../core2/r6h-source/STATUS.md) | Installed C2-L6 passed scoped Swift qualification. AIR-I16 passed the Core 2 probe. R6G/C2-L1 remains the 14/0 reference. Physical rollback and full inventory remain open. |

[S8](../build-e/s8-source/STATUS.md) · [S9 52/0/0](../build-e/s9-source/STATUS.md). The S9 Delta and redacted registry were recovered. [S11 is installed, acceptance open](../build-e/s11-source/STATUS.md). S10 remains the accepted reference.

Counts are inventory records, not fully qualified repairs. The index links source groups to existing build contracts and SRC gaps; it does not assert every recipe is reproducible. No deployable release certification.

Every Installer handover triggers immediate reconciliation of the changed recipe/source/build/readback and functional evidence, and cumulative integration through the existing HAO install/update/repair mechanism. Preserve an accepted recoverable predecessor, reuse unchanged PASS evidence, qualify affected regressions and recovery, and publish the verified bilingual GitHub delta with build/use instructions. Historical gaps remain recorded; they do not block unless required by an active producer. Functional reconstruction is permitted with transparent lineage and verified equivalence.

[MBP9,1](../build-e/s10-source/BUILD.md) · [Core 2](../core2/r6h-source/BUILD.md)

[Reproduction paths and gaps](FUNCTIONAL-REPRODUCTION.md)

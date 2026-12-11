# Current functional HAO baselines

[Română](ACTIVE-BASELINES.ro.md) · [Machine-readable index](ACTIVE-BASELINES.json) · [Source closure](README.md) · [Build guide](../BUILD-GUIDE.md)

The permanent owner decision of 11 December 2026 prioritizes reproducibility of the currently functioning system. Keep separate the last scope-qualified recoverable checkpoint, actual installed readback, experimental candidates and historical research. Recovered source or an isolated build does not alone qualify the current system for deployment.

| Platform | Last detailed documented state | Accepted evidence and current gap |
|---|---|---|
| MBP9,1 | [S8 77A5E856](../build-e/s8-source/STATUS.md), L6 / r5h / K1h / S4 Cryptex, 51 counted recipe records | 43 PASS / 1 FAIL. Full Weather and AirDrop RX confirmed in S8. AirDrop TX last confirmed in S6. Finder GG-ISS-070 and jetsam remain open. |
| Core2 | R6G / C2-L1 / r5g; R163 23 active/embedded identifiers of 30 historical | GG-C2-70 PASS and GG-C2-71 14/0 recovered. R6H/C2-L3 remains candidate at this checkpoint. Physical rollback and complete current per-ID carrier map/rebuild remain open. |

The later [S9 transaction](../build-e/s9-source/STATUS.md) selected `C717523B` for boot. The post-boot receipt and S9 registry remain pending.

Counts are inventory records, not fully qualified repairs. The index links source groups to existing build contracts and SRC gaps; it does not assert every recipe is reproducible. No deployable release certification.

Every Installer handover triggers immediate reconciliation of the changed recipe/source/build/readback and functional evidence, and cumulative integration through the existing HAO install/update/repair mechanism. Preserve an accepted recoverable predecessor, reuse unchanged PASS evidence, qualify affected regressions and recovery, and publish the verified bilingual GitHub delta with build/use instructions. Historical gaps remain recorded; they do not block unless required by an active producer. Functional reconstruction is permitted with transparent lineage and verified equivalence.

[MBP9,1 build contracts](../build-e/s3-k1g-source/BUILD.md) · [Core2 build contracts](../core2/BUILD.md) · [Handover](../governance/HANDOVER.md). Next required evidence: the reconciled filesystem registry from Installer MBP9,1 and latest active carrier map/delta from Installer Core2. Independent build and recovery qualification remain open.

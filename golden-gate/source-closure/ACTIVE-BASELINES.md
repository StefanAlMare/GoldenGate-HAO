# Current functional HAO baselines

[Română](ACTIVE-BASELINES.ro.md) · [Machine-readable index](ACTIVE-BASELINES.json) · [Source closure](README.md) · [Build guide](../BUILD-GUIDE.md)

The permanent owner decision of 11 December 2026 prioritizes reproducibility of the currently functioning system. Keep separate the last scope-qualified recoverable checkpoint, actual installed readback, experimental candidates and historical research. Recovered source or an isolated build does not alone qualify the current system for deployment.

| Platform | Last detailed documented state | Accepted evidence and current gap |
|---|---|---|
| MBP9,1 | K1g / L1 / r5g / S3 Cryptex; 49 counted recipe records at 10 December 20:45 | S3 reported 23/0/2; K1g Weather not accepted at that checkpoint. Owner later confirmed all Weather functionality and outgoing AirDrop; incoming AirDrop remains open. Exact newer installed snapshot/runtime/recipe delta not yet received. |
| Core2 | R6G / C2-L1 / r5g; R163 23 active/embedded identifiers of 30 historical | GG-C2-70 PASS and GG-C2-71 14/0 recovered. R6H/C2-L3 remains candidate at this checkpoint. Physical rollback and complete current per-ID carrier map/rebuild remain open. |

Counts are inventory records, not fully qualified repairs. The index links source groups to existing build contracts and SRC gaps; it does not assert every recipe is reproducible. No deployable release certification.

Every Installer handover triggers immediate reconciliation of the changed recipe/source/build/readback and functional evidence, and cumulative integration through the existing HAO install/update/repair mechanism. Preserve an accepted recoverable predecessor, reuse unchanged PASS evidence, qualify affected regressions and recovery, and publish the verified bilingual GitHub delta with build/use instructions. Historical gaps remain recorded; they do not block unless required by an active producer. Functional reconstruction is permitted with transparent lineage and verified equivalence.

[MBP9,1 build contracts](../build-e/s3-k1g-source/BUILD.md) · [Core2 build contracts](../core2/BUILD.md) · [Handover](../governance/HANDOVER.md). Next required evidence: exact installed delta after Weather from Installer MBP9,1, and latest active carrier map/delta from Installer Core2. Independent build and recovery qualification remain open.

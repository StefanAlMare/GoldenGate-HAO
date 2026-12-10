# Core 2 — R6.2 and R7 recovered evidence

[Română](README.ro.md) · [Current status](../../../CURRENT-STATUS.json) · [Build guide](../../../BUILD.md) · [Shared intake](../../../../source-closure/recovery-20261210/INTAKE.json)

## Scope and evidence

The 10 December recovery contains the R6.2 original archive (17/17 checksums verified), selected build receipts, Git tree manifests, and historical constructors. Public files are exact or privacy-redacted as recorded in the shared intake. No new macOS build or hardware test was executed during publication. R122 remains historical; the R7 handover reports R6G installed and verified on Golden; R163 is the later private register revision, not a new fully qualified physical build.

| Material | Result and limit |
|---|---|
| [C2-L1 manifest](GG-C2-L1-MANIFEST.txt) and [GG-C2-69 receipt](r7/l1-20261210-153605.txt) | Exact build command, source identities and ISA witness; 18 PASS, 0 FAIL, 1 INFO on Q9300 in the private R6F environment. |
| [LS-SLICE stub witness](GG-C2-LSSLICE-STUB-ISA-BON.txt) | Recovered; no new run needed. |
| [R6.2 index](GG-C2-R6.2-INDEX.md) and [receipts](bonuri/) | Safari precompile/reuse, PCQ, Kepler r3, CoreWiFi/CoreSpotlight, JSC. GG-C2-54 had one GPU-unresponsive event and unqualified title read. JIT enabled is not actual DFG/FTL execution proof. |
| [Rebuild witness](GG-C2-REPRO-BON.txt) | Seven byte-identical products reported; PCQ and Xgc identical in __text only, exact original link flags open. |
| [Penryn](git/Penryn/) · [C2-L1](git/C2-L1/) · [Swift Build](git/Core2-SwiftBuild/) | Clean checkout and exact Git tree identities recorded; these are manifests, not full source trees. |
| [R6G constructor](r7/GG-C2-R6G-Construire.command.txt) · [transaction](r7/GG-C2-70-R6G.sh.txt) · [verification procedure](r7/GG-C2-71-R6G-VERIFICA-IMAC.sh.txt) | Historical scripts, not runnable universal installer. GG-C2-70 PASS and GG-C2-71 14/0 reported in R7; raw apply/verification logs remain open. |
| [R163 public projection](R163-PUBLIC-STATE.json) | Later registry reports Xcode Swift builds, including login persistence; R6H/C2-L3 and R6H-S4 are candidates, not accepted installations. |

The raw registries contain private/restricted material and stale historical fields; public projection keeps evidence levels explicit. No EFI, SimpleBCM implementation, Apple binaries, caches or raw machine identifiers are published. Retain the R6F rollback reference, but do not claim a physically exercised rollback without a receipt.

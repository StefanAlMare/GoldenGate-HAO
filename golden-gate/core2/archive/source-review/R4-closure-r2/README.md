# CORE2 — source recovery R2, registry R85

[Step-by-step build](../../../BUILD.md) — sources, requirements, commands, outputs and limits.


[Română](README.ro.md) · [Complete transfer inventory](R2-INVENTORY.json) · [Received report (Romanian historical record)](RECEIVED-REPORT.ro.md) · [R85 reconciliation](09-Registru/R85-STATE-RECONCILIATION.json)

Batch 20261210T020140Z-dvd533eeec-10426cbf: six files located; five text documents independently SHA-256 checked and identical to their ZIP members. 394 manifest rows: 333 export references (321 unique names), 61 hash-only. The ZIP has 324 members including manifest, report and SHA256SUMS. One ambiguous flattened name referred to two different hashes; both timestamped LS-SLICE inventories were separately verified and retained. The inventory records actual published/reused locations, hash-only material and material available for further source review. No complete member audit or independent reproduction is claimed.

## Claims and sources

| Component | Files |
|---|---|
| Wi-Fi / SimpleBCM | Outcome confirmed; implementation withheld. |
| XCRUN | [GG-XCRUN-Payload-R1.sh](02-XCRUN/GG-XCRUN-Payload-R1.sh) · [GG-XCRUN-Candidat-Build-R7.sh](02-XCRUN/GG-XCRUN-Candidat-Build-R7.sh) · [INVOCARE-hao-install.txt](02-XCRUN/INVOCARE-hao-install.txt) · [ISS-045_C2-06_E0_rapoarte_xcrun-20261209-201244.txt](08-Bonuri/ISS-045_C2-06_E0_rapoarte_xcrun-20261209-201244.txt) |
| LS-SLICE | [GG-RECON-R29.command](03-LS-SLICE/GG-RECON-R29.command) · [GG-RECON-R30.command](03-LS-SLICE/GG-RECON-R30.command) · [build-out_build.log](03-LS-SLICE/build-out_build.log) · [ISS-044_C2-06_E0_rapoarte_LSSLICE-C2-apply-20261209-202224_raport.txt](08-Bonuri/ISS-044_C2-06_E0_rapoarte_LSSLICE-C2-apply-20261209-202224_raport.txt) · [ISS-044_C2-06_E0_rapoarte_LSSLICE-C2-apply-root-20261209-203105_raport.txt](08-Bonuri/ISS-044_C2-06_E0_rapoarte_LSSLICE-C2-apply-root-20261209-203105_raport.txt) · [ISS-044_C2-06_E0_rapoarte_lansator-20261209-204106.txt](08-Bonuri/ISS-044_C2-06_E0_rapoarte_lansator-20261209-204106.txt) |
| NTFS / F-R1 | [F-R1-corp-rulat.sh](04-NTFS/F-R1-corp-rulat.sh) · [macFUSE-PROVENIENTA.json](04-NTFS/macFUSE-PROVENIENTA.json) · [ISS-041_ISS-049_C2-06_E0_rapoarte_dupa-36-20261210-013836.txt](08-Bonuri/ISS-041_ISS-049_C2-06_E0_rapoarte_dupa-36-20261210-013836.txt) |
| Xcode | [GoldenGate-D-Xcode-Launcher-R7.py](05-Xcode/GoldenGate-D-Xcode-Launcher-R7.py) · [ISS-053_C2-06_E0_rapoarte_proiectie-20261209-233308.txt](08-Bonuri/ISS-053_C2-06_E0_rapoarte_proiectie-20261209-233308.txt) · [ISS-053_C2-06_E0_rapoarte_licenta-234909.txt](08-Bonuri/ISS-053_C2-06_E0_rapoarte_licenta-234909.txt) |
| Cryptex | [GoldenGate-E-R7R4-Local-Cache-Build.command](06-Cryptex/GoldenGate-E-R7R4-Local-Cache-Build.command) · [R7R4_producer-local.diff](06-Cryptex/R7R4_producer-local.diff) · [R7R4_LocalHostTools.json](06-Cryptex/R7R4_LocalHostTools.json) · [R7R4_Result.json](06-Cryptex/R7R4_Result.json) · [R7R5R1_Result.json](06-Cryptex/R7R5R1_Result.json) · [ISS-041_ISS-049_C2-06_E0_rapoarte_cryptex-20261210-011158.txt](08-Bonuri/ISS-041_ISS-049_C2-06_E0_rapoarte_cryptex-20261210-011158.txt) |
| P7/P8/P9 | [P7-VERDICT-EXCERPT.txt](07-P2-P9/P7-VERDICT-EXCERPT.txt) · [P8-VERDICT-EXCERPT.txt](07-P2-P9/P8-VERDICT-EXCERPT.txt) · [P9-VERDICT-EXCERPT.txt](07-P2-P9/P9-VERDICT-EXCERPT.txt) · [hao-runtime-penryn_Makefile](07-P2-P9/hao-runtime-penryn_Makefile) · [kit-p8_MANIFEST.sha256](07-P2-P9/kit-p8_MANIFEST.sha256) |
| Safari | [GG-C2-47-CAPTURA.sh](ISS-054-capture-r1/GG-C2-47-CAPTURA.sh) · [Encoder.m](ISS-054-capture-r1/pipeline-captura/src/Encoder.m) · [build.sh](ISS-054-capture-r1/pipeline-captura/build.sh) · [ISS-054_C2-06_E0_rapoarte_captura-20261210-031204.txt](08-Bonuri/ISS-054_C2-06_E0_rapoarte_captura-20261210-031204.txt) · [ISS-054_C2-06_E0_rapoarte_cereri-20261210-025113.txt](08-Bonuri/ISS-054_C2-06_E0_rapoarte_cereri-20261210-025113.txt) |
| R85 | [GG-C2-PATCH-REGISTRY.json](09-Registru/GG-C2-PATCH-REGISTRY.json) · [GG-C2-HARDWARE-PROFILE.json](09-Registru/GG-C2-HARDWARE-PROFILE.json) · [GG-C2-ACTIVE-MANIFEST.json](09-Registru/GG-C2-ACTIVE-MANIFEST.json) · [R85-STATE-RECONCILIATION.json](09-Registru/R85-STATE-RECONCILIATION.json) |

## State reconciliation
- SimpleBCM: functional outcome confirmed, implementation withheld. Earlier identification superseded by R122.
- LS-SLICE: seven programs adapted as user and two as root; both global verdicts FAIL, four SIP-protected programs untouched. GG-C2-21 r2 PASS for three document associations. STUBSRC x86-64-v2 requires exact ISA admission, not assumed Penryn compatibility.
- XCRUN: GG-C2-20 receipt PASS, bless rc=0, 1/78/16 hard links; later launch/compilation is reported separately. Payload-R1 calls hao-embed to generate stubs; hao-install.py applies the result. Xcode FirstLaunch rc=0; original GoldenGateStart source remains missing.
- F-R1: executed body recovered. NTFS read-write supported by post-restart receipt; FAT/exFAT/EFI not closed. Exact ntfs-3g Portfile and installed macFUSE kext identity remain open.
- R7R4: producer and gg_local_host_tools module generated within command recovered; R7R4 HOLD, R7R5R1 PRIVATE_CRYPTEX_STAGED, not physically validated. Two resume scripts with encoded receipts/fixtures held for privacy review. R6E physical: GG-C2-36 PASS, bless rc=0; GG-C2-37 Safari running after 40 s, not navigation proof.
- P7/P8/P9 verdicts 4/4, 52/52, 58/58, ZERO_TRACES_PASS, extracted at source; full log digests are exporter-provided. Tests remain scoped to Tahoe. 53 kit-p8 binaries are hash-only. Already published templates/sources referenced through inventory rather than duplicated.
- R85: 54 issues, 22 historical recipes. Received manifest lists 11 active; eight reported integrated/applied IDs are missing. 19 reported applied/embedded historical IDs are NOT 19 independent HAO modules. PATCH-015 HOLD, 017 withdrawn, 022 suspended; 016 workaround. Received files retain stale fields and are not an installation manifest.
- Safari: capture r1 cd1de901 installed at 03:12, bless rc=0; r2 60dd2bdc, PBGRAXb_Xgc and slow navigation at 03:25 reported by R85. Full GG-C2-48 receipt, r2 installed identity, GG-C2-49/50 sources/receipts and successful independent compile/reuse proof absent. Navigation not closed.

## Remaining recovery, no redundant retests
1. Wi-Fi: outcome confirmed; driver and configuration withheld.
2. Read-only MacPorts registry Portfile ntfs-3g 2026.9.28_0, variants and hashes (GG-C2-51); owner verifies actual macFUSE EFI kext identity.
3. GoldenGateStart original C/D source from conversation or workspace; explicitly separate reconstructed alternative if original cannot be recovered.
4. R7R4R1/R7R5R1 resume scripts: separate encoded hex receipt and gzip/base64 fixtures into redacted text with hashes. Preserve exact generator; do not rerun producer.
5. STUBSRC: recover exact ISA scan/receipt for hao-stub and stub.o used on Penryn; do not extrapolate from -march=x86-64-v2. Reconcile P2–P9 build contract (SDK shim, kit generator, commands), reusing available sources.
6. Correct active-manifest generator, stale profile and historical PATCH-013 exclusion collision (transparency, not current dyld link).
7. GG-C2-48…50 and actual installed identity; do not distribute Apple bitcode, only evidence and local derivation method. No PATCH-022/015 activation, watchdog disablement or PASS without demonstrated rendering/reuse.

Historical redacted source-review copies. Do not execute unchanged on a disk. No Apple or compiled binary redistributed; not a release, installer or automatic activation admission.

**R122:** This dossier is historical; [current state](../R6-R122/README.md) supersedes obsolete conclusions.

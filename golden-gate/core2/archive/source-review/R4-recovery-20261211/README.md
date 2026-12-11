# Core 2 R4 — recovered historical source and receipts

[Română](README.ro.md) · [Inventory](INTAKE.json) · [Current state](../../../CURRENT-STATUS.json)

92/92 received material SHA-256 values and lengths verified against the manifest; 5 further requests explicitly unavailable. No external ZIP checksum was supplied. 85 text members have public representations: 73 new text blobs, six existing exact blobs and six aliases. Two original binaries are retained privately by identity, one SSH host-key warning withheld, four empty files represented by metadata. Redactions affect private owner paths, LAN address, snapshot/volume identifiers in raw apply log, and local disk names. Historical scripts are text references, not deployment instructions.

| Recovered receipt | Scoped result |
|---|---|
| [GG-C2-70](70-71/r6g70-20261210-162532.txt) | R6G apply PASS, C2-L1/r5g and Cryptex readback. |
| [GG-C2-71](70-71/verifica71-20261210-170147.txt) | 14/0 after boot; Weather and Photo Booth alive 60 seconds, not dynamic Weather/camera image acceptance; Find My still open. Earlier SSH verification attempt failed host-key check; original withheld. |
| GG-C2-68 | Empty report; aborted before results. Do not request a nonexistent matrix. |
| GG-C2-72/74/74B/79 | 7/0; 33/3; 6/1; 1/3 respectively. Swift Testing two tests passed in 79. Native-only arm64 LaunchServices open still fails; direct launch passed. |
| [GG-C2-81 final](matrice-xcode/rapoarte/xcodebuild81-20261210-211204.txt) | AppKit debug x86_64, release universal and open 3/0; SwiftPM xcodebuild rc74 explicitly outside counted PASS. |
| [GG-C2-82](proba-82/C2-10-XCODE-REAL/rapoarte/Xcode-Mutare-aplica-20261210-202519/raport.txt) | Relocation 11/0; 19 symlinks retargeted. |
| [GG-C2-84](matrice-xcode/rapoarte/cmdb84-aplica-20261210-220201.txt) | PASS_LA_LOGIN, agent installed; fields empty immediately after SSH. R163 records owner visual Build Succeeded 29.7 s, not a raw build transcript. Manifest timestamp conflicts with archive creation, not adopted. |

## Source and build provenance

- [C2-L1 build log](c2l1-r6g/build-c2l1.log) and [local head/tree](git/src-c2l1-head-tree.txt): 14 original ordered patch headers match Git log; 26 index transitions across 12 paths match both 1,089-entry tracked manifests at recorded endpoints with zero mismatches. Base 9518510, head d816081b. This is index/manifest comparison, not independent source replay.
- [R6G pack](c2l1-r6g/run-r6g-20261210-160157/pack.json): archived readback 8170 entries, zero content differences; selected output b02727c2 matches apply log. No Apple image distributed.
- [PCQ/Xgc flags](gg_pcq_xgc/GG-PCQ-XGC-FLAGS.txt) recovered in executor transcript projection; original binaries' SHA-256 checked, bit-identical rebuilt outputs reported by sender, not independently rebuilt here. Original source paths reused through inventory.
- [Original Swift Build lock](matrice-xcode/swb/Package.resolved) and [build log](matrice-xcode/swb/build.log) recover seven pins, swift-system 1.9.1, successful build rc0, installed service digest a6ae5aa5. Complete original invocation and local/generated input proof remain open. MBP9,1 lock is separate.

## Remaining

Original GoldenGateStart source unavailable in searched materials; [existing contract and proposed reconstruction](goldengatestart/GG-C2-P2-5-GOLDENGATESTART.md) must not be presented as original. Tahoe local transaction journal not delivered; iMac tee provides apply receipt, only retrieve genuinely additional recovery fields if needed. No R6G rollback was performed. Independent source replay/build and remaining functional acceptance gates are still open. No new tests on the physical machine; no EFI, Apple payload or restricted SimpleBCM implementation distributed. R163 registry counts unchanged.

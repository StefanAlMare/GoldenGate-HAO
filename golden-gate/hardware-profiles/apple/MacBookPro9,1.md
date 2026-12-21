# MacBookPro9,1 — first Golden Gate reference Mac

[MacBookPro9,1 · S26 · investigation complete](../../build-e/s26-source/README.md) · [Full history](../../build-e/s26-source/HISTORY.md) · [69 patches](../../build-e/s26-source/PATCHES.md) · [Build and verify](../../build-e/s26-source/BUILD.md) · [Evidence](../../build-e/s26-source/EVIDENCE.json)

**21 December 2026.** S26 on internal SATA, macOS Golden 27.2.1 (26B131), HAO L18, OCLP 3.0.0, PSP 2.0.9. The owner accepted this Mac. The final protocol recorded 41 passing checks. AMFI remained disabled.

**History through S24**

**20 December 2026 · S24.** The owner accepted S24 on one MacBookPro9,1 with internal SATA. S23 is the previous reference. All 17 post-boot checks passed. Separately, 39 integrity checks passed with 0 differences and 17 unread Preboot entries. **AMFI is disabled on the tested system.**

[MBP9,1 S24 · internal SATA](../../build-e/s23-source/README.md) · [Build, integration, verification and recovery](../../build-e/s23-source/BUILD.md)

**15 December 2026.** S19 installed, scoped acceptance 52/0/0. Xcode NORMAL 18/0 and Locations 22/0. [Status and evidence](../../build-e/s19-source/STATUS.md).

[Română](MacBookPro9,1.ro.md) · [Catalog](../README.md)

**15-inch Mid 2012 · Intel Core i7-3615QM · Intel HD 4000 · NVIDIA GT 650M · GMUX · 26B131**

S3 23 PASS/0 FAIL/2 NOT_VERIFIED reported physical acceptance: CMIO, green camera indicator and Metal compiler recovered in observed window; Finder Network reappeared without patch. K1g installed but not accepted: dynamic Weather background missing at 17:15, reported AIR metadata rejection in legacy GeForce compiler.

The USDZ placement-heap limit, service and authentication checks and coherent recovery remain open. The earlier SwiftPM xcodebuild rc74 is historical. S19 verified the SwiftPM and xcodebuild path.

[Physical checkpoint](../../build-e/CHECKPOINT-20261210-S3-K1g.md) · [Sources and evidence](../../build-e/s3-k1g-source/README.md) · [Journey](../../PROJECT-JOURNEY.md) · [JSON](MacBookPro9,1.json).

**S10 · 11.12.2026.** Physical receipt 68 PASS / 0 FAIL / 0 NOT_VERIFIED, K1n/L6/r5i. AirDrop TX and RX passed with receiver SHA-256 matching. Duplicate discovery in Everyone mode (GG-ISS-068) remains open. Dynamic Weather passed in the earlier recorded scope. Find My and physical rollback remain open. [S10](../../build-e/s10-source/STATUS.md) · [Build and recovery](../../build-e/s10-source/BUILD.md)

[S11](../../build-e/s11-source/STATUS.md) was installed and remained unaccepted. After restart, the scoped GG-ISS-071 log stream probe passed. The separate restart verdict was 19 PASS / 1 FAIL / 0 NOT_VERIFIED. S10 was the accepted reference at the S11 checkpoint.

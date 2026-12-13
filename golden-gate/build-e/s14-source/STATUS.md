# MBP9,1 S14 · installed, full acceptance open

[Română](STATUS.ro.md) · [Build, integration and recovery](BUILD.md) · [Evidence](EVIDENCE.json) · [Installed manifest](A-registru/GG-MANIFEST-MBP91-R1.json) · [Registry](A-registru/GG-PATCH-REGISTRY-R1.json) · [Hardware profile](A-registru/GG-HW-PROFILE-APPLE-MacBookPro9,1-R1.json)

| Checkpoint | Observed state |
| --- | --- |
| S12 `3DA267B4` | **Accepted, 81 PASS / 0 FAIL / 0 NOT_VERIFIED.** L10 `752866dd` with PATCH-29 SWIFT-ACFUNCS. The Mac appeared once in AirDrop on both receivers in the recorded discovery test (ISS-068). |
| S13 `0B3BFE8B` | **Failed physical qualification.** AVC r1 did not restore real calls. The post-boot script stopped before a complete verdict because of the Bash 3.2 and UTF-8 handling issue. S13 is the immediate S14 rollback target. |
| S14 `60BE1E0E` | **Installed, full acceptance open**, 44 PASS / 2 FAIL / 0 NOT_VERIFIED. L10, AVC r2 `83589c26`, K1n `a9e66d03` and r5i `68cacc08`. S12 remains the accepted reference. |

**FaceTime (ISS-034).** S14 confirmed video and sound in both directions in real FaceTime calls and sound on the mobile-call test. The tests cover the observed routes and preserve the no-HEVC scope of the build.

**Call delay (ISS-076).** The screen timing measured **+15.0 s FaceTime** and **+30.2 s mobile** versus the phone. The earlier comparators in the S14 report were +10.7 s and +15.0 s respectively. Both S14 checks failed. The S14 AOT inventory contains 958 files and the observed sandbox deny count was zero. Later samples point to native startup and notification work, with no HAO frames in the sparse captured CPU samples. The follow-up CPU probe reported 3,095 MHz mean under its single-core load. This is diagnostic evidence, with cold/warm timing and the contribution of the native work still open.

**Swift conformances (ISS-077).** Static inspection of the supplied shared-cache identity counted 3,946 images and 852,827 conformance descriptors, with three unresolved type references. Four classes from replaced wireless images have conformances in the cached WiFiSettingsKit. A blanket precomputed-table override would therefore be incorrect. The installed cache identity still needs confirmation. No repair or measured speedup has been established.

The final registry counts **56 active locally, 4 candidate/standby and 78 issues**. The intermediate S14 delta recorded 55 before the AVC r2 entry was counted. The final accounting is distinct from full checkpoint acceptance. AOT cache entries are excluded from recipe counts.

**S11 historical corroboration.** The full original restart receipt has now been verified in the restricted S14 intake against the 8,796-byte identity already recorded. The overall restart result stays **19/1/0 FAIL**, while the scoped log-stream restart test for ISS-071 passed. [S11 extract](../s11-source/RESTART-READBACK.json)

# Core2 R11 — R434 / R6.73

[Română](STATUS.ro.md) · [Build, verification and recovery](BUILD.md) · [Register and evidence](EVIDENCE.json) · [Source and digest index](INTAKE.json)

ASUS P5Q, Q9300 Penryn, GTX 780 Ti, Golden 26B131. This increment starts from the published [R348 checkpoint](../r10-source/STATUS.md).

| Area | Qualified scope and limits |
|---|---|
| Boot and recovery | R8 `e52e2f03` booted with the previous USB map. R9 `3e577cbd` was reinstalled at 21:15 local time. Post-boot readback and acceptance were still outstanding. Boot recovery is confirmed in ISS-104; a USBMap-only cause is unproven because rollback also took place. |
| Spotlight | R8 PATCH-064 EXCPORT-NATIVE addressed the observed exception storm. The scoped readback found live mds and zero exceptions. |
| Weather | K1za with PATCH-063 MANAGED-SYNC restored the dynamic minimap in the owner's observation. Prior failed or partial experiments remain historical. |
| Filesystems | NTFS read/write and FAT/exFAT were reported PASS (GG-C2U-12 and GG-C2U-11). NTFS r5 is the daemon carried by R8. Its follow-up observed a normal restart; an independent clean reinstall and rollback of r5 are open. FAT/exFAT uses the upstream HAO recipe. |
| C2X | Minimal MacPorts is in use. Xcode and build tools were demonstrated with the Core2 workarounds. The MBP9,1 normalization is a separate result and remains unqualified on Core2. |
| Connectivity | USB 1.1 remains open (ISS-067). In the Bluetooth comparison, AWDL and service discovery were observed, but Apple Bluetooth LE advertisements were absent in both environments. AirDrop reception and duplicate discovery remain open. |
| Candidates | PATCH-066–069 are still under evaluation on R9 (AirDrop, Find My and watch unlock among the witnesses). PATCH-055 and PATCH-062 were withdrawn. Registry markers are not a count of active patches. |

The nonpublic R11 original, registry database and private evidence stay in the authorized archive. The report's broader causal conclusion for USBMap is recorded here only as an unproven hypothesis.

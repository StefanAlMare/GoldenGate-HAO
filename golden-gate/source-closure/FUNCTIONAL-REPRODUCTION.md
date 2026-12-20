# Functional verification and reproduction

[Installer E2 · Virtual USB to desktop](../installer/e2-source/STATUS.md) · [Build, test and recover](../installer/e2-source/BUILD.md) · [Timeline](../installer/CHRONOLOGY.md) · [Evidence](../installer/e2-source/EVIDENCE.json)

VM only. Separate OpenCore and a restart were required. Device cleanup failed two simulated safety checks.

[MBP9,1 S24 · internal SATA](../build-e/s23-source/README.md) · [Build, integration, verification and recovery](../build-e/s23-source/BUILD.md)

S24 · L17 source replay succeeded. The x86_64 Wi-Fi helper matches byte for byte. SDK 26.5 cannot build all of L17 and the local r5k binary differs from the reported one.

[S19 · history](../build-e/s19-source/STATUS.md) · [Core2 R11](../core2/r11-source/STATUS.md) · [Installer R4.1-D/R3](../installer/r4.1-d-vm/STATUS.md)

[Română](FUNCTIONAL-REPRODUCTION.ro.md) · [Current baselines](ACTIVE-BASELINES.md)

Use the tested model and Golden build. Verify the input hashes and record a recoverable System/Data/Preboot reference. Build, transaction and physical observations have separate scope for each platform.

| Function | Source, patch and build | Installation, evidence and recovery |
| --- | --- | --- |
| MBP9,1 Kepler / AIR-I16 / Weather | [Inputs](../build-e/s10-source/BUILD-INPUTS.json) · [Tutorial](../build-e/s10-source/BUILD.md) | K1h, K1m and K1n match exactly with SDK 26.5. Physical S10→S9 and Data readback remain open. [Evidence](../build-e/s10-source/INSTALLED-MANIFEST.json) · [Status](../build-e/s10-source/STATUS.md) |
| MBP9,1 Finder menus and Network | [Inputs](../build-e/s9-source/src/MenuGuard.m) · [Tutorial](../build-e/s10-source/BUILD.md) | MenuGuard is in K1m/K1n. One intervention and zero action failures in each S9/S10 window. Finder Network discovery is separate. [Evidence](../build-e/s9-source/evidence/POST-BOOT.json) · [Status](../build-e/s8-source/STATUS.md) |
| MBP9,1 AirDrop | [Inputs](../build-e/s10-source/INSTALLED-MANIFEST.json) · [Tutorial](../build-e/s10-source/BUILD.md) | Send a synthetic file each way and check receiver SHA-256. S9 and S10 passed. Duplicate discovery and recovery regressions remain open. [Evidence](../build-e/s10-source/evidence/ISS-068-FOLLOWUP.json) · [Status](../build-e/s10-source/STATUS.md) |
| MBP9,1 camera, storage, wireless, desktop and boot | [Inputs](../build-e/s10-source/REGISTRY.json) · [Tutorial](../build-e/s8-source/STATUS.md) | CMIO/LED, storage and boot observations retain their recorded scope. Require current image, mount/unmount and restart/cold-boot checks for broader claims. Vendor inputs and rollback are incomplete. [Evidence](../build-e/s10-source/INSTALLED-MANIFEST.json) · [Status](../hardware-profiles/apple/MacBookPro9,1.md) |
| MBP9,1 runtime, identity, Find My, log stream | [Inputs](../build-e/s9-source/src/native_bundle_identity-r5i.gg.c) · [Tutorial](../build-e/s9-source/BUILD.md) | L6/r5i are the matching carriers. The r5i producer builds with SDK 26.5. Exact output and Find My remain open. S11/L8 failed and remains uninstalled. modelmanagerd disablement is operational. [Evidence](../build-e/s9-source/artifacts/SHA256SUMS.txt) · [Status](../build-e/s10-source/STATUS.md) |
| Core 2 runtime, Swift, AOT and toolchain | [Inputs](../core2/r6h-source/src/C2-L6-over-C2-L1.patch) · [Tutorial](../core2/r6h-source/BUILD.md) | Pinned upstream, Penryn and C2-L1 series, SDK 26.5 and shim reproduce the source tree and a signed build. C2-L6 code and data match. Debug metadata and the whole digest differ. Physical rollback remains open. [Evidence](../core2/r6h-source/READBACK.json) · [Status](../core2/r6h-source/STATUS.md) |
| Core 2 graphics and Weather | [Inputs](../core2/r6h-source/KEPLER-INPUTS.json) · [Tutorial](../core2/r6h-source/BUILD.md) | Exact K1k. Live readback and Weather map tiles observed. Dynamic Weather, Find My and physical rollback open. [Evidence](../core2/r6h-source/artifacts/SHA256SUMS.txt) · [Status](../core2/r6h-source/STATUS.md) |
| Core 2 camera, AirDrop, USB, Ethernet and Wi-Fi | [Inputs](../hardware-profiles/hackintosh/ASUS-P5Q-Q9300-GTX780Ti.md) · [Tutorial](../core2/INSTALLATION-LAYOUT.md) | Keep USB 2 and connectivity within the earlier tested scope. USB 1.1 and R-DINAMIC-1 have apply receipts only. Camera image, AirDrop, functional USB 1.1, complete current carrier map and recovery remain open. EFI and SimpleBCM implementation are restricted. [Evidence](../core2/r6h-source/READBACK.json) · [Status](../core2/r6h-source/STATUS.md) |
| Install, Update and Repair | [Inputs](SOURCE-CLOSURE.json) · [Tutorial](../installer/README.md) | HAO update, manual macOS upgrade and native OTA have separate status. Full deployment still needs provenance for stub-identities, trusted-cdhashes and install.json, eligible vendor inputs and physical recovery receipts. [Evidence](../hardware-profiles/CATALOG.json) · [Status](ACTIVE-BASELINES.md) |

Apple payloads, EFI, private logs, account/device identifiers and real locations are excluded. A new complete post-S10 Claude archive was not located. The full S9 delta and canonical registry remain missing despite separately recovered evidence.

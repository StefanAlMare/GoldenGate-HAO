# Installer milestones

[Română](CHRONOLOGY.ro.md) · [Installer](README.md)

| December 2026 | Evidence and scope |
|---|---|
| 14 | [R4.1](r4.1-source/STATUS.md) verified the first four changes against HAO, covering destination, medium selection, profile and plan. |
| 15 | [D](r4.1-d-vm/STATUS.md) prepared a virtual disk on the host. The audit recorded 144,798 blocks and 18 firmlinks. E1 extended that series through position 43. |
| 17 | Two independent alpha.906 builds were compared by content. This comparison does not extend to later releases. |
| 18 | E7 advanced to media Recovery. ISS-118 affected real volumes during image handling. The corrected report supersedes the first account. |
| 19 | A copy error interrupted alpha.913. [Alpha.914, run-13](e2-source/STATUS.md) reached desktop, stock disk Recovery and login. ISS-126 followed the cut. |
| 20 | The two private routes matched at all 168 positions. The [public source lab](e2-source/BUILD.md) reproduced the redacted tree. Cleanup safety, mandatory plan checks and recovery remain open. |
| 21 | The 37 MBP91 repairs were ported to a newer runtime. The macOS 27.3 image failed five times and passed on run 6. |
| 22 | Alpha.915 passed its release test. Install run-15 finished after a missing library was supplied by hand. |
| 23 | [27.3 reached the desktop in a VM](e3-source/STATUS.md) with trial repairs and a manual restart. The clean source has not been cut or confirmed. |
| 26 | [ASUS P8Z77-V](../ivy-bridge-rx580/README.md) · First physical USB installation with this project installer. OpenCore, Setup Assistant and the desktop on a separate external SSD. USB 2 and automatic Wi-Fi reconnection confirmed. |
| 27 | [RX 580 and HAO repairs](../ivy-bridge-rx580/REPAIRS.md) · Flicker gone. Weather wind map, browsers, Messages, FaceTime sign-in, development tools and Watch unlock checked. |
| 28 | [Sleep, wake and Watch unlock](../ivy-bridge-rx580/EVIDENCE.json) with the current extensions. [Six matching rebuilds](../ivy-bridge-rx580/VERIFICATION.json). The physical installer remains private. Upgrades remain untested. |
| 29 | [One USB drive for installation and upgrades](README.md). In a VM, we demonstrated same-version reinstallation and recovery after interruption in the tested scenarios. Next comes the 27.3 → 27.3.1 upgrade test with data preservation and recovery checks. Physical qualification for 27.3.1 remains open. |
| 29 | [MacPro5,1 · assisted installation](../mac-pro-5-1-w5100/INSTALL.md). Second physical USB installation after the ASUS P8Z77-V and first on a genuine Mac. Recovery, Terminal, owner EFI and a 121 GB internal Apple SSD on 27.3 (26C62). |
| 30 | [Nine repairs installed](../mac-pro-5-1-w5100/REPAIRS.md). The owner accepted the system for everyday use. [Evidence](../mac-pro-5-1-w5100/EVIDENCE.json) covers all nine repairs within the reported scope. For MP-9 the initial isolated result was followed by a normal `swift test` run after the 19:23:43 restart. XCTest and Swift Testing both passed on the installed Mac. At 20:18 the owner closed development for this Mac on 27.3, with Find My still a known limitation (GG-ISS-392). Four computers guide [shared development](README.md). The first 27.3 → 27.3.1 test is expected in late December 2026 or early January 2027. **UPGRADE in 917 and 918 can erase data.** |
| 31 | [ASUS P8Z77-V · first physical upgrade with our USB installer](../ivy-bridge-rx580/UPGRADE.md). The move from 27.3 to 27.3.1 preserved user data. The PC started with a black screen. |

| January 2027 | Evidence and scope |
|---|---|
| 1 · 16:07–16:16 | [PC-7 restored the ASUS display](../ivy-bridge-rx580/REPAIRS.md#pc-7). The owner confirmed an Xcode build, the Logitech C930e, Weather and MacPorts. |
| 1 · 18:17–18:50 | Firefox and the OpenCore menu worked. [PC-8](../ivy-bridge-rx580/REPAIRS.md#pc-8) reduces system-wide protection. [PC-9](../ivy-bridge-rx580/REPAIRS.md#pc-9) and [PC-10](../ivy-bridge-rx580/REPAIRS.md#pc-10) addressed the translation caches and Xcode. |
| 1 · [Owner check](../ivy-bridge-rx580/UPGRADE.md) | At 19:07 after restart, the owner played YouTube in 4K simultaneously in Safari and Firefox, used Messages, unlocked the PC with an Apple Watch and compiled an Xcode project. Work on this ASUS is closed for 27.3.1. Full rollback remains untested. |
| 1 · Separate rebuild | On another Intel Mac, [six library hashes matched](../ivy-bridge-rx580/VERIFICATION-27.3.1.json). The comparison excludes the installer and the full OS. |

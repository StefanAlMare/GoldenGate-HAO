# Golden Gate 27.3 on a Mac Pro 5,1 with FirePro W5100

[Română](README.ro.md) · [Installation](INSTALL.md) · [Repairs](REPAIRS.md) · [Build](BUILD.md) · [EFI](EFI/README.md) · [Scripts](scripts/README.md) · [Rights](RIGHTS.md) · [Evidence](EVIDENCE.json) · [Register](REGISTRY-DELTA.json)

**macOS Golden Gate 27.3 (26C62) runs on this Mac Pro 5,1 and was installed from a USB stick on 29 December 2026.** Two Xeon E5645 processors from 2010, no AVX at all, and an AMD FirePro W5100. The arm64 parts of macOS 27 run through [HAO](https://github.com/lythka/hao) by lythka. Status of 30 December 2026.

This was the first genuine Mac and the second computer in the project installed from a physical USB drive, after the [ASUS P8Z77-V](../ivy-bridge-rx580/README.md). Installation required manual steps in Recovery using Terminal and the owner’s EFI. On 30 December the owner accepted this system for everyday use and considered it comparable to Tahoe on this machine.

This folder holds the source of our repairs, the scripts that installed them and an example EFI configuration. It is not an installer. The installer used here is private and still changing.

**All nine installed repairs (MP-1 through MP-9) are confirmed within the [documented tests](REPAIRS.md).** MP-W1, the separate workaround for `displaypolicyd`, remains installed and under observation. It is excluded from the installer.

## Hardware

| Part | This computer |
|---|---|
| Model | Mac Pro 5,1, Intel 5520 / ICH10 |
| Processors | 2 × Intel Xeon E5645, Westmere, 2.40 GHz. No AVX, no AVX2, no F16C |
| Memory | 16 GB |
| VT-d | A DMAR table exists; no VT-d driver runs in Golden Gate |
| Graphics | AMD FirePro W5100 4 GB, Bonaire, GCN 2. Real ID 1002:6649, presented by OpenCore as 1002:665c |
| Display | Dell S2721HGF, DisplayPort, 1920×1080 at 144 Hz |
| Ethernet | Intel 82574L, two ports |
| Wi-Fi | Broadcom BCM43602 (14e4:43ba) |
| Bluetooth | Broadcom, internal, on USB 1.1 |
| USB | 2 EHCI (USB 2), 6 UHCI (USB 1.1), Fresco Logic 1b73:1100 (USB 3) |
| Disks | Golden Gate on a 121 GB internal Apple SSD; SATA card Marvell 1b4b:9183 |
| Other systems | macOS Tahoe 26.7.6 and Windows on their own disks |
| Camera, microphone | None |
| Boot | OpenCore built by OpenCore Legacy Patcher, model MacPro5,1 |

## What works

Confirmed by the owner on the real machine, 29–30 December:

| Area | State |
|---|---|
| Desktop with Metal acceleration, no flicker, menu bar, Control Center | Confirmed |
| Weather with its map | Confirmed |
| Safari, Chrome, Firefox | Confirmed |
| Wi-Fi | Confirmed |
| USB 2, USB 1.1, Bluetooth | Confirmed |
| Messages; Phone and FaceTime calls with sound | Confirmed. No camera or microphone here |
| AirDrop, Apple Watch unlock | Confirmed |
| Apple TV | Confirmed, after RadeonSensor.kext was turned off |
| NTFS and exFAT disks | Confirmed |
| MacPorts and Xcode 27.2 | Confirmed |

Confirmed by a report from the machine: C, C++, Objective-C, Swift, SwiftUI, a shader compiled at run time, `swift build`, `xcodebuild`, a signed universal app and a kernel extension bundle.

**MP-9 · `swift test`.** After the 19:23:43 restart, a normal run on the installed system passed one XCTest test and one Swift Testing test together, with exit code 0. The [test record](EVIDENCE.json) distinguishes this result from the earlier isolated run. At 20:18 on 30 December, the owner closed development for this Mac on 27.3 (26C62) with the decision “Yes, we’re closing Mac Pro.”

## Limits of the evidence

- **MP-9.** The ARM launch path covers `posix_spawn`. It does not cover `execve` or an already running Intel process loading an ARM-only plug-in later. The 27.3.1 variant remains unbuilt and untested.
- **Find My · GG-ISS-392.** Moving the caches resolved the Sandbox denials. Still, `findmylocateagent` exceeded Apple’s unchanged 15360 KB limit twice, at 20:10:19 (15364 KB) and 20:11:30 (16864 KB). The stops were 71 seconds apart. The cause remains unknown. Timing alone does not establish a link to `swift test`. The next HAO version will revisit this across platforms, taking account of GG-ISS-053 on MacBookPro9,1. No extra security exceptions.

## Not tested

- Any version other than 27.3, and any upgrade.
- Going back with the `--inapoi` options of the scripts, except for Weather.
- Shaders compiled ahead of time in Xcode: the Metal Toolchain component is not installed.
- Camera and microphone. This computer has none.
- Large DMA transfers of 32-bit devices, such as FireWire.
- Any other computer or graphics card. The black screen repair also covers Broadwell graphics in its source, but that was only read from the files.

## Open

- **`displaypolicyd`.** Apple's service that turns the picture on leaves by itself about two seconds after the start, on most starts. A small job starts it again. Why it leaves is not known, so the job is a workaround and stays out of the installer.
- **`amsengagementd`** crashed once, inside JavaScriptCore. This has also occurred on other computers. Monitoring continues.
- **RadeonSensor.kext** froze this Mac twice while Apple TV was playing. Keep it off on this card.
- **Five OpenCore patches and HaoExec 0.3.0 are tied to the 27.3 kernel.** They must be made again for another version. General versions exist in the [Ivy Bridge folder](../ivy-bridge-rx580/EFI/README.md); they have not run on this Mac.

## Security you give up

System Integrity Protection is reduced (`csr-active-config` 0x803), AMFI is relaxed (`amfi=0x80`), Secure Boot is off, and the System volume is not sealed. HAO and OpenCore Legacy Patcher install files on that volume. Do not keep your only copy of anything on such a system.

## How it got here

Local time.

| When | Step |
|---|---|
| 29 December, 16:30 | Stick written and verified |
| 29 December, 20:39 | Installed on the internal SSD |
| 29 December, 22:46 | Black screen repaired; first accelerated desktop |
| 30 December, 00:16 | Flicker repaired |
| 30 December, 01:11 | Weather and Wi-Fi |
| 30 December, 02:22 | Picture at start |
| 30 December, 03:48 | USB 2, USB 1.1, Bluetooth |
| 30 December, 05:24 | Messages, FaceTime, Xcode |
| 30 December, 15:20 | Translation caches on the System volume |
| 30 December, 17:12 | AirDrop and Apple Watch unlock confirmed |
| 30 December, 17:50 | First repair for `swift test` installed |
| 30 December, 18:37 | Swift Testing passed after the first restart |
| 30 December, 19:14 | XCTest and Swift Testing passed together in isolation |
| 30 December, 19:17 | Second repair for `swift test` installed |
| 30 December, after the 19:23:43 restart | Both tests passed on the installed system |
| 30 December, 20:18 | Owner closed development for 27.3 on this Mac with Find My still a known limitation |

## Thanks

lythka for HAO. Dortania and the contributors of OpenCore Legacy Patcher. Acidanthera for OpenCore, Lilu and the kexts. KGP for finding the Apple Watch cause in [HAO-X299](https://github.com/kgp-macPro/HAO-X299). laobamac for SimpleBCM.

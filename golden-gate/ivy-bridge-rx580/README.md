# Golden Gate on the ASUS P8Z77-V

[Română](README.ro.md) · [Repairs](REPAIRS.md) · [Build](BUILD.md) · [EFI](EFI/README.md) · [Rights](RIGHTS.md) · [Evidence](EVIDENCE.json) · [Register](REGISTRY-DELTA.json)

**1 January 2027 · Work on this PC is finished for macOS Golden Gate 27.3.1 (26C91).** It reopens at the next macOS upgrade.

Our [first assisted USB upgrade on a physical computer](UPGRADE.md) preserved the user’s data on the external SSD. After four repairs and a restart, the owner played YouTube in 4K in Safari and Firefox at the same time, used Messages, unlocked the PC with an Apple Watch and compiled an Xcode project. The final check was at 19:07.

[Gallery](GALLERY.md) · [Test record](EVIDENCE.json) · [27.3.1 build guide](BUILD.md#27-3-1) · [Six library hashes matched](VERIFICATION-27.3.1.json)

<a name="result-2731"></a>

## Golden Gate 27.3.1 · final state

The owner checked these functions on the PC on 1 January 2027.

| Area | Time |
|---|---|
| Display, Metal graphics, Weather | 16:07 |
| Logitech C930e on USB 2 in Photo Booth | 16:07 |
| MacPorts | 16:16 |
| OpenCore's graphical menu | 18:17 |
| Firefox | 18:17, again at 19:07 |
| Safari and Firefox together, YouTube in 4K | 19:07 |
| Messages | 19:07 |
| Apple Watch unlock | 19:07 |
| Xcode 27.2, a project compiled again | 19:07 |

The [upgrade report](UPGRADE.md) documents one AirDrop transfer sent from this PC. Receiving files here remains untested.

**Four repairs on 27.3.1**

- [x] [**PC-7 · Display restored**](REPAIRS.md#pc-7) — A Cryptex repair stopped the Metal compiler crashes.
- [x] [**PC-8 · Firefox loads pages**](REPAIRS.md#pc-8) — The change disables task control port hardening across the system.
- [x] [**PC-9 · Sandboxed programs read the translation caches**](REPAIRS.md#pc-9) — 967 caches rebuilt without a failure. The effect on speed was not measured.
- [x] [**PC-10 · Xcode**](REPAIRS.md#pc-10) — `ExternalViewService` passed the point where it had stopped.

[PC-1 through PC-6 on 27.3.1](REPAIRS.md#carried-forward) shows which components changed. On a separate Intel Mac, we rebuilt the [two source trees](BUILD.md#27-3-1) and matched all six recorded library hashes. This check covers those files only.

**Limits**

- **Startup speed was not measured,** before or after PC-9.
- **Find My.** The `findmylocateagent` process had stopped on 1 January. The 15 MB limit observed on the [Mac Pro 5,1](../mac-pro-5-1-w5100/README.md) is a likely explanation. We could not confirm the cause on this ASUS.
- **Universal Control · ISS-437.** At 16:51, WindowServer stopped once after a trackpad gesture from another Mac. The session restarted without a reboot. The issue remains open.
- Sleep and wake, FaceTime sign-in and Chrome were not checked again on 27.3.1. Wi-Fi, Bluetooth and audio have no separate results on this version.
- The list under [Checks still needed](#checks-still-needed) applies to 27.3.1 too.

## 26–28 December 2026 · First USB installation on 27.3

Intel Core i7-3770K · Ivy Bridge without AVX2 · 16 GB DDR3 · Radeon RX 580 8 GB

On 26 December we booted our USB installer, installed macOS 27.3 (26C62) on a separate 256 GB external SSD, selected macOS in OpenCore and completed Setup Assistant. This was the first physical computer to reach the desktop with this project’s USB installer. It took manual work. The [original photos and report](https://www.insanelymac.com/forum/topic/363611-from-usb-to-the-desktop-%E2%80%94-my-first-old-school-installation-of-macos-golden-gate-273-on-an-intel-pc/?comment=2858322&do=findComment) show the installation. The results below follow two days of repairs and checks.

[HAO by lythka](https://github.com/lythka/hao) runs the arm64 parts of macOS. This folder contains the repair sources for 27.3 and 27.3.1. The installer remains private. **Do not use this experiment for upgrades.** System protections were reduced. The mounting adapter used on 27.3 was withdrawn.

## Six repairs on 27.3

Each check below records a repair applied on 27.3. The [27.3.1 results](#result-2731) come from separate tests.

- [x] [**PC-1 · Safari loads pages**](REPAIRS.md#pc-1) — IntelCommpage 0.2.1, HaoExec 0.4.0 and five OpenCore entries.
- [x] [**PC-2 · USB 2 works again**](REPAIRS.md#pc-2) — Both EHCI controllers on a system without VT-d.
- [x] [**PC-3 · The RX 580 display is steady**](REPAIRS.md#pc-3) — Metal acceleration, Dock, Control Center and Weather’s wind map.
- [x] [**PC-4 · Rebuilt Cryptex**](REPAIRS.md#pc-4) — Four cache edits. Graphics crashes stopped with PC-3 and PC-4. The original mounting adapter has since been replaced.
- [x] [**PC-5 · Messages and FaceTime stay signed in**](REPAIRS.md#pc-5) — The runtime also restores Xcode and SwiftPM use.
- [x] [**PC-6 · Apple Watch unlocks the PC after wake**](REPAIRS.md#pc-6) — Sleep, wake and unlock were checked together on 28 December.

**Rebuild check · 6/6 SHA-256 matches.** On a separate Intel Mac we reconstructed both Git trees and built two kernel executables and four libraries. All six matched the files recorded on this ASUS on 27.3. [Results and limits](VERIFICATION.json) · [Build guide](BUILD.md) · [Checksums](SHA256SUMS)

## Hardware

[Hardware profile](../hardware-profiles/hackintosh/ASUS-Z77-i7-3770K-RX580.json) · [Kexts and EFI example](EFI/README.md)

The owner confirmed the board model. The SMBIOS identifies the emulated Mac. The audio and Ethernet rows identify controllers. Separate end-to-end results for those devices were not recorded.

| Part | This computer |
|---|---|
| Board | ASUS P8Z77-V, Intel Z77 (LPC 8086:1e44, subsystem 1043:84ca) |
| Processor | Intel Core i7-3770K, Ivy Bridge, 3.5 GHz. AVX and F16C, no AVX2 |
| Memory | 16 GB DDR3 |
| VT-d | Unavailable in this test. No firmware DMAR table |
| Graphics | AMD Radeon RX 580 8 GB, Polaris (1002:67df rev e7, subsystem 1da2:e387) |
| Display | Dell S2721HGF, DisplayPort, 1920×1080 at 144 Hz |
| Audio | Intel HD Audio 8086:1e20 (subsystem 1043:84fb) · HDMI audio of the card 1002:aaf0 |
| Ethernet | Intel 82579V (8086:1503) |
| Wi-Fi | Broadcom BCM4360 (14e4:43a0, subsystem 106b:0117) |
| Bluetooth | Broadcom BCM20702 on USB |
| USB | EHCI 8086:1e26 and 8086:1e2d (USB 2), xHCI 8086:1e31 (USB 3) |
| Disks | Golden Gate on an external 256 GB USB SSD · Samsung NVMe (144d:a808) · SATA AHCI 8086:1e02 |
| Other systems | macOS Tahoe and Windows on their own disks |
| Camera | Logitech C930e on USB 2 · working on 27.3.1 |
| Boot | OpenCore, SMBIOS iMacPro1,1 |

## What worked on 27.3

[Recorded observations and dates](EVIDENCE.json) · [Repair register](REGISTRY-DELTA.json)

The owner checked these functions on the PC.

| Area | Date |
|---|---|
| Desktop with Metal acceleration, no flicker · Dock, Control Center | 26–27 December |
| Weather with its wind map | 27 December |
| USB 2, Bluetooth, Wi-Fi (reconnects after a restart) | 26 December |
| Safari, Chrome, Firefox | 27 December · Safari again on 28 December |
| Messages and FaceTime sign in and stay connected | 27 and 28 December |
| Apple Watch unlock | 27 and 28 December |
| Sleep, wake, and Watch unlock after wake | 28 December |

The machine report covers Xcode 27.2, `swiftc`, SwiftPM and MacPorts (27 December). On 28 December at 21:44, the report showed all components of both kernel extensions active and no panic recorded in the previous two days.

## Checks still needed

- A FaceTime video call. The owner confirmed camera use separately on 27.3.1.
- Automatic disk mounting at a cold start with the replacement adapter.
- A program that exists only for arm64, started through HaoExec. That part is on, but no program had used it when it was read.
- Full rollback after a completed upgrade, including user data.
- The same installation and full repair set on another computer.

## Resolved on this PC

- **Mounting adapter.** The [withdrawn 27.3 adapter](REGISTRY-DELTA.json) used a fixed caller identity for some requests. Its replacement is [installed on 27.3.1](UPGRADE.md).
- **Shared folder permissions · ISS-308.** The sticky bit was present on all four folders checked after the upgrade on 1 January 2027 (`/private/var/tmp`, `/Users/Shared`, `/Library/Caches` and `/Library/Fonts`).
- **OpenCore menu.** The owner restored the [graphical menu](EFI/README.md) at 18:17. This change is separate from the ten repairs.

## Open observations from 27.3

- One refused sandbox profile and one `amsengagementd` crash on 27 December have not been examined.
- At 4× multisampling, 330 of 360 Metal test cases match exactly. The others differ by at most 1 step in 255. Measured on 27.3 and not repeated on 27.3.1.
- A rare panic (`pmap_recycle_page`) appeared in a virtual machine and once on a MacBook Pro 9,1. It has not appeared here. The cause is unknown.

## Security limits

System Integrity Protection is reduced (`csr-active-config` 0x803), AMFI is relaxed (`amfi=0x80`), Secure Boot is off, and the System volume is not sealed. HAO and OpenCore Legacy Patcher install files on that volume. One group of Sandbox rules new in macOS 27 is not enforced ([Repairs](REPAIRS.md#pc-1)). Do not keep your only copy of anything on such a system.

On 27.3.1, `ipc_control_port_options=0` also turns off task control port hardening across the system ([PC-8](REPAIRS.md#pc-8)). It weakens process isolation even on a system where SIP is already reduced.

## Installation, repairs and upgrade

| When (local time) | Step |
|---|---|
| 26 December, 15:46 | Installed from USB · accelerated first login screen |
| 26 December, 18:28 | USB 2 works |
| 26 December, 20:43 | Rebuilt Cryptex installed · the graphics crashes stop |
| 26 December, 22:57 | Wi-Fi reconnects by itself |
| 27 December, 00:48 | Metal library installed · no flicker, Weather correct |
| 27 December, 02:18 | HAO runtime update · Messages, FaceTime, Xcode |
| 27 December, 03:44 | Watch repair applied. Unlock confirmed at 03:49 |
| 28 December, 21:36 | Kernel extensions that carry no value tied to one kernel |
| 28 December, 22:23 | Sleep, wake and Apple Watch unlock after wake confirmed |
| 31 December 2026 | [Upgrade to 27.3.1](UPGRADE.md) completed with data preserved. The screen stayed black. |
| 1 January 2027, 15:50 | Repaired Cryptex put on the disk. Display confirmed at 16:07 |
| 1 January 2027, 18:17 | Firefox and OpenCore's graphical menu confirmed |
| 1 January 2027, 18:50 | HAO update for PC-9 and PC-10 installed |
| 1 January 2027, 19:07 | Final owner check after restart. Work on this PC is closed for 27.3.1 |

## Thanks

lythka for HAO. Dortania and the contributors of OpenCore Legacy Patcher. Acidanthera for OpenCore, Lilu and the kexts. KGP for finding the Apple Watch cause in [HAO-X299](https://github.com/kgp-macPro/HAO-X299). laobamac for SimpleBCM and SimpleHDA.

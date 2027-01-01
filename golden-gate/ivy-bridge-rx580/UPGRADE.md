# ASUS P8Z77-V · Golden Gate 27.3 → 27.3.1

[Română](UPGRADE.ro.md) · [Computer and original installation](README.md) · [Gallery](GALLERY.md) · [Installer](../installer/README.md) · [Timeline](../installer/CHRONOLOGY.md)

**31 December 2026 – 1 January 2027.** For the first time, the Golden Gate USB installer upgraded an existing installation on a physical computer and preserved the user’s data. The test required manual intervention on one ASUS P8Z77-V with a Core i7-3770K, a Radeon RX 580 and a 256 GB external USB SSD.

## What happened

- **31 December.** Four attempts stopped. Each time, the previous system stayed in place or was restored. The next attempt completed the upgrade from 27.3 (26C62) to 27.3.1 (26C91). The PC started, but the screen stayed black.
- **1 January.** A fault in a Golden Gate component caused the Metal compiler to crash while macOS was preparing the desktop. We connected the SSD to a Mac Pro to apply the repair. Back in the ASUS, the system started with a working display. The repair left the owner’s EFI unchanged.

## What the owner confirmed on 27.3.1

The owner’s screenshots from 1 January 2027 show the ASUS running 27.3.1 (26C91) after the display repair.

- **Hardware and display.** The system reports a Core i7-3770K, 16 GB of DDR3 memory, a Radeon RX 580 with 8 GB, Metal 2 and a display running at 1920 × 1080 at 144 Hz. OpenCore presents this PC to macOS as an iMac Pro.
- **Xcode.** The same build history shows a run on 27 December 2026 and a successful build on 1 January 2027 at 16:06. The latter took 17.5 seconds and Xcode reported no issues.
- **Camera and Weather.** Photo Booth shows a picture from the Logitech C930e on USB 2, alongside Weather. A FaceTime video call still needs a separate test.
- **AirDrop.** The ASUS displayed “Trimis” (“Sent”) for one outgoing transfer. Receiving files on this PC still needs testing.

The owner also confirmed MacPorts at 16:16 and OpenCore’s graphical menu at 18:17.

After [the display repair](REPAIRS.md#pc-7) we addressed [Firefox](REPAIRS.md#pc-8), [translation caches](REPAIRS.md#pc-9) and [Xcode’s view service](REPAIRS.md#pc-10). The Firefox change reduces system-wide protection. The PC rebuilt 967 caches without a failure. Startup speed was not measured.

**19:07, after restart.** The owner played 4K YouTube videos simultaneously in Safari and Firefox, used Messages, unlocked the PC with an Apple Watch and rebuilt a project in Xcode. [Work on this ASUS is closed for 27.3.1](README.md#result-2731).

The replacement disk mounting adapter is installed. We still need to check whether disks mount automatically after a cold start.

## Limits of this test

The [27.3 rebuild](VERIFICATION.json) covered two kernel executables and four libraries. A [separate rebuild for 27.3.1](VERIFICATION-27.3.1.json) matched the SHA-256 values of six libraries. Neither check covers a complete system. Wi-Fi, Bluetooth, audio, FaceTime, sleep and wake still lack separate tests on 27.3.1.

We have yet to test a full rollback after a completed upgrade, including recovery of user data. Unattended upgrades and native macOS Software Update also need separate tests.

The installer remains private. [Repair sources and build guide](BUILD.md#27-3-1) · [Public alpha plans](../installer/README.md).

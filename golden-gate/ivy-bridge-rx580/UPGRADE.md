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
- **Camera and Weather.** Photo Booth shows a camera image alongside the Weather app. The camera model is unknown. A FaceTime video call still needs a separate test.
- **AirDrop.** The ASUS displayed “Trimis” (“Sent”) for one outgoing transfer. Receiving files on this PC still needs testing.

The owner also confirmed that MacPorts worked.

The replacement disk mounting adapter is installed. We still need to check whether disks mount automatically after a cold start.

## Limits of this test

The [six earlier repairs](REPAIRS.md) and their [rebuild checks](VERIFICATION.json) apply to 27.3. Wi-Fi, Bluetooth, audio, Messages, FaceTime, Apple Watch unlock and sleep still need separate checks on 27.3.1.

We have yet to test a full rollback after a completed upgrade, including recovery of user data. Unattended upgrades and native macOS Software Update also need separate tests.

The installer and the new repair remain private. [Plans for a public alpha](../installer/README.md).

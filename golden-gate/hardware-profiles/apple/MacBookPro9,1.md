# MacBookPro9,1 — first Golden Gate reference Mac

[Română](MacBookPro9,1.ro.md) · [Hardware catalog](../README.md) · [Home](../../../README.md)

| Hardware | Reference configuration |
|---|---|
| Model | MacBook Pro, 15-inch Mid 2012 |
| Processor | Intel Core i7-3615QM (Ivy Bridge) |
| Integrated GPU | Intel HD 4000 |
| Discrete GPU | NVIDIA GeForce GT 650M (Kepler), GMUX |
| System under test | macOS 27.2.1 / 26B131; Build E / R4 |

The reference machine completed two reported physical boots with R4. NVIDIA transparency/flicker and direct external display were accepted in the tested scope; interface orientation and Xcode Command-B were demonstrated; existing storage interoperability and the R3 desktop were retained. See [physical checkpoint](../../build-e/CHECKPOINT-20261208-R4.md) and [sources and receipts](../../build-e/r4-source/README.md). Historical [journey and gallery](../../PROJECT-JOURNEY.md) preserve earlier screenshots and results.

Remaining qualification: Weather layer change, Safari Settings, AirDrop, SwiftPM, HEVC video calls, camera lifecycle, hub-specific HDMI, USB NTFS/eject, other GPU families, complete rollback and installer/update gates. Exact current PCI/USB, audio and network controller inventory must be discovered dynamically. This is an evidence profile, not an installable package or a general compatibility claim.

[Installer project](../../installer/README.md) · [Issue register](../../governance/ISSUES.md) · [Structured profile](MacBookPro9,1.json).

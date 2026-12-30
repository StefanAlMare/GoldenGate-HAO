# How it was installed

[Română](INSTALL.ro.md) · [Computer and status](README.md) · [Repairs](REPAIRS.md) · [EFI](EFI/README.md)

This is the record of what was done on this Mac, with what went wrong and what we learned. **The installer image is not published:** it is private, it erases disks, and it contains Apple files we cannot share. For the public route, start from [HAO](https://github.com/lythka/hao).

> **Data loss risk. Do not use UPGRADE in 917 or 918.** It can erase user data. Writing the USB drive overwrites its contents. The installation below erased the entire selected SSD. Keep a verified backup and a separate recovery system. Stop if the target is uncertain.

## What was used

| Piece | Here |
|---|---|
| Golden Gate | 27.3, 26C62 |
| Donor of the Intel kexts and drivers | macOS Tahoe 26.7.5, 25G342 |
| OpenCore Legacy Patcher | `bc165017`, unmodified, applied by the installer |
| Installer | Our build 918 of the HAO installer, with five later fixes |
| Stick | 250 GB USB disk; the image needs 64 GB |
| OpenCore | The owner's own EFI, built with OpenCore Legacy Patcher for MacPro5,1 |

## Procedure recorded on this particular Mac

1. **Choose an image that accepts a processor without AVX.** The older build 917 refused this Mac. Build 918 accepts it.
2. **Update the installer part of the image.** Five fixes were added before writing: the empty installer window, the lost sticky bit on shared folders, a leftover AMFI setting, the block of Apple's Zlib kext on processors without AVX, and the build stamp.
3. **Writing the USB drive overwrote its contents.** The data read back from it was compared with the image.
4. **Owner EFI.** On this Mac the USB drive appeared in the boot menu with the owner’s EFI and `System/Library/CoreServices/boot.efi` on the EFI volume alongside `EFI/OC`.
5. **Set the EFI for a processor without AVX.** `revpatch` holds `sbvmm,jsc`; Apple's `AppleFSCompressionTypeZlib` is blocked and `NoAVXFSCompressionTypeZlib-AVXpel-Tahoe` is on. Both are needed together ([EFI](EFI/README.md)).
6. **Start from the stick.** Hold Option, choose OpenCore, then press Space to see the hidden entries.
7. **The entire selected disk was erased.** The installer window in Recovery was blank. The owner used Terminal and confirmed erasure of the 121 GB internal Apple SSD to install 27.3 (26C62).
8. **Leave OCLP's own patches complete.** Leaving Wi-Fi and audio out stopped the installer. The audio group also carries the USB 1.1 drivers, so do not leave it out on this Mac.
9. **Keep your own EFI.** The EFI step was postponed and the owner's EFI was used on the internal disk.
10. **Start Golden Gate.** The first start ended in a black screen. That is [repair 1](REPAIRS.md#1-black-screen-with-the-monterey-graphics-driver).

## After the first start

The repairs were made one at a time, in the order of the [timeline](README.md#how-it-got-here). Those that write on the System volume were made in two ways:

- **From Tahoe on another disk**, while Golden Gate was not running: the graphics library and Wi-Fi.
- **From Golden Gate itself**: the HAO files and the caches. The file is written on the volume, a new snapshot is made and chosen, and the old snapshots stay.

No Apple file was changed by our repairs after the installation, with one exception that undoes a change: Apple's own RenderBox shader library was put back in place of the patched one.

## Rules worth keeping

- **Do not use UPGRADE of builds 917 and 918.** It can delete user data through active firmlinks.
- Keep another macOS on another disk. It is how the black screen was repaired.
- Keep the previous `config.plist` next to the new one.
- After changing `libhao.dylib`, make the translation caches again. The old ones no longer match.
- Turn off `RadeonSensor.kext` on this card.

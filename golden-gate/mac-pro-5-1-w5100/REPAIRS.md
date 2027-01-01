# Repairs active on this computer

[Română](REPAIRS.ro.md) · [Computer and status](README.md) · [Build](BUILD.md)

Nine repairs of ours, one workaround, and the components taken as they come. Withdrawn attempts, tests and caches are not counted.

Sections 1–9 correspond to MP-1 through MP-9 in the [registry](REGISTRY-DELTA.json). All nine are confirmed within the reported tests on this Mac on 26C62. MP-W1 remains installed and under observation, outside the installer.

## 1. Black screen with the Monterey graphics driver

**Problem.** After the installation WindowServer started and stopped in a loop. The screen stayed black.

**Cause.** GCN 1–3 cards use an AMD driver from macOS Monterey, supplied by OCLP. That driver asks Metal objects for `_metal31001BronzeDescriptorPrivate`. OCLP's library that answers starts on macOS 26 only, so on macOS 27 nobody answered.

**Repair.** The HAO library `libmetal-framebuffer` gives the answer itself. It builds the old layout from the names and types of the fields in the running Metal, not from fixed offsets.

**Proof.** On this card: 115 fields in four structures compared with OCLP's own answer, 0 different; 4096 computed values and 4096 drawn pixels, 0 wrong. Desktop confirmed on 29 December, 22:46.

**Limit.** The Broadwell branch was written from the driver files and has not run on such a computer.

Source: `sources/02-metal-framebuffer.patch`, `olderdriver.m`, `private_layout.c`.

## 2. Flicker

**Causes.** OCLP's patched RenderBox shader library had reached Golden Gate, and buffers written by the processor reached the card late.

**Repair.** Apple's own RenderBox library is back. In `libmetal-framebuffer`, small Managed buffers become Shared on cards with their own memory, and a read of a texture that the card has drawn but not synchronised goes through the card.

**Proof.** Confirmed by the owner on 30 December, after 00:16.

Source: `sources/02-metal-framebuffer.patch`, `coherence.m`, `legacy/`.

## 3. Weather

**Problem.** Weather crashed when it opened its map.

**Cause.** The card has no ASTC 8×8 textures and the old driver refuses them.

**Repair.** Those textures are decoded before they reach the card, in the same library.

**Proof.** Confirmed on 30 December. The repair was taken out and put back once, with the same result.

Source: `sources/02-metal-framebuffer.patch`, `legacy/WeatherASTC.m`. Test: `tests/textures-probe.m`.

## 4. USB 2 and USB 1.1 controllers

**Problem.** The USB controllers did not start. The log had about 55 errors a second.

**Cause.** These controllers need their lists below 4 GB. The Golden Gate kernel ignores that limit for requests of one page or less. With working VT-d nobody notices. This Mac has 16 GB, and although its firmware has a DMAR table, no VT-d driver runs.

**Repair.** One OpenCore patch in `_IOKernelAllocateWithPhysicalRestrict`: every limit below the real memory takes the path that respects it.

`4889D048C1E820741F8B05` → `4885D20F1F4000741F8B05`

**Proof.** No error afterwards. The same patch works on the Ivy Bridge PC.

Source: `EFI/kernel-patches.plist`, entry 6.

## 5. USB 1.1 transfers and Bluetooth

**Problem.** With the controllers running, the Bluetooth services still stopped every 20 seconds.

**Cause.** `IODMACommand` takes its bounce pages from a list that no longer knows the 4 GB limit, so data could land above it.

**Repair.** A second OpenCore patch sends these transfers to `createCopyBuffer`, Apple's own fallback, which asks for memory below 4 GB. Other transfers do not change. It needs repair 4.

`48C745C80000000049837F40000F95C008C27518` → `31C0488945C83943600F94C008D0490B47407518`

**Proof.** USB 1.1 and Bluetooth confirmed on 30 December, 03:53. Large transfers of 32-bit devices were not tested.

Source: `EFI/kernel-patches.plist`, entry 7.

## 6. Sandbox profiles

**Problem.** The Sandbox of macOS 27.3 has operations the donor Sandbox kext from Tahoe does not know. Profiles of web processes were refused, so pages did not load.

**Repair.** IntelCommpage adapts each profile when it is loaded. Rules for unknown operations are dropped and not enforced. That is a security cost.

**Proof.** Safari, Chrome and Firefox confirmed.

Source: `sources/01-kernel-foundation-sandbox.patch`. The kext here is version 0.1.0, built by the installer.

## 7. Rebuilt Cryptex

The system's shared library cache is built again on the Mac, with four edits found by code shape: the loader of the Metal library, the adapter between Golden Gate's `fskitd` and Tahoe's `lifs` kext, a Spotlight method missing from the Intel half, and JavaScriptCore's AVX check. The last one matters here: these processors have no AVX.

The Mac Pro adapter passes on the caller’s actual identity. The ASUS P8Z77-V originally used a different adapter on 27.3. Its [replacement on 27.3.1](../ivy-bridge-rx580/UPGRADE.md) matched the [rebuilt library](../ivy-bridge-rx580/VERIFICATION-27.3.1.json). Cold-start mounting still needs a test on the ASUS. The Mac Pro results on this page cover 27.3 only.

**Proof.** NTFS and exFAT disks mount; browsers and Weather work.

Source: `sources/03-cryptex-cachefix-lifs.patch`. It holds the edits, not the whole Cryptex build.

## 8. HAO runtime: Messages, FaceTime, Xcode, Apple Watch

**Problem.** The runtime from the installer did not carry our identity repairs for 27.3. Messages and FaceTime did not stay connected.

**Repair.** The runtime of our other computers, built from one source. It finds the system functions it bridges by role, gives CoreFoundation the real path of translated programs, and repeats the Apple Watch unlock request in the old form only after the kernel has refused exactly the new form.

**Proof.** Messages, FaceTime, Phone, AirDrop and Apple Watch unlock confirmed on 30 December.

Source: `sources/04-hao-runtime.patch`. Apple Watch cause found by KGP, HAO-X299.

## 9. `swift test`

**MP-9 · confirmed on this Mac within the reported scope.** The final run exercised `GG-CORE-ROUTED-DYLD r3` (`libhao.dylib`) and `GG-CORE-PLUGIN-HOST-ARM r1` (`libhao_identity.dylib`) together. Both reported SHA-256 values match the [installed libraries](EVIDENCE.json).

**Problem.** Everything else compiled and ran, but `swift test` could not open its test bundle.

**Two causes, two repairs:**

| Cause | Repair | Source |
|---|---|---|
| HAO's library search did not use `DYLD_FRAMEWORK_PATH` and `DYLD_LIBRARY_PATH`, which Xcode sets for tests | HAO follows dyld's own order. Never for restricted or set-ID programs; files found are checked as before | `sources/05-routed-dyld-r3.patch` |
| `xctest` is universal and started as Intel, while the test bundle made by Swift holds only ARM code | When a translated program starts a universal program and hands it an ARM-only bundle, the ARM part is started. Restricted and set-ID files are left out; signatures are checked as before | `sources/06-plugin-host-arm-r1.patch` |

**Test sequence on 30 December.** At 18:37, Swift Testing passed after the first restart. At 19:14, before the final installation, the isolated run passed both frameworks with exit code 0. All six Apple programs responded as before.

**Final run.** After the 19:23:43 restart, a normal `swift test` run on the installed system passed one XCTest test and one Swift Testing test in the same package. Exit code 0. The separate [macOS host check](BUILD.md) still stands at `plugin_host` 20/21.

**Limits.** The plug-in host repair covers `posix_spawn`. It does not cover `execve` or an Intel process loading an ARM-only plug-in after launch. The 27.3.1 variant has been written but has not been built or tested.

## MP-W1 · Workaround for the picture at start

Apple's `displaypolicyd` leaves with code 0 about two seconds after the start, and `launchd` does not start it again. The Mac then runs without a picture. A LaunchDaemon on the Data volume waits for the graphics node and starts Apple's service again when it is not running. It was needed at most starts. It changes no Apple file. **The cause is not known**, so this is not counted as a repair.

Source: `scripts/image/local.hao.display-policy.plist`.

## Not repairs, but part of the present state

- **Wi-Fi.** SimpleBCM drives the card from macOS 27 up. OCLP's Wi-Fi kexts are limited to older systems in the EFI, and OCLP's `legacycoexd` was removed, with a copy kept.
- **Translation caches.** 967 caches, made by the installed HAO on this Mac, moved to `/usr/lib/hao/aot`, where sandboxed programs can read them. Refusals went to 0. They are built, never shared: they contain translated Apple code.
- **MacPorts.** The official server has no `darwin_27.x86_64` archives. A small local source on the Data volume offers the official Intel packages under that name, after checking them.
- **RadeonSensor.kext** is off. It froze the Mac twice with Apple TV.

## Taken as they come

| Component | Here |
|---|---|
| macOS Tahoe 26.7.5 (25G342) | Donor of the Intel kexts and drivers |
| OpenCore Legacy Patcher `bc165017` | AMD Legacy GCN graphics, Wi-Fi, audio with USB 1.1 |
| IntelCommpage 0.1.0, HaoExec 0.3.0 and five OpenCore patches | HAO; prepared by the installer for the 27.3 kernel |
| SimpleBCM 1.2.2, laobamac | Wi-Fi |

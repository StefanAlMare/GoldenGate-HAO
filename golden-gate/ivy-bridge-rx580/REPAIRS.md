# ASUS P8Z77-V · Six repairs on Golden Gate 27.3

[Română](REPAIRS.ro.md) · [Computer and status](README.md) · [Build](BUILD.md)

These six repairs and their checks cover 27.3 (26C62). See the [upgrade report](UPGRADE.md) for what the owner confirmed on 27.3.1.

<a name="pc-1"></a>

## 1. Kernel extensions and five OpenCore patches

[`sources/01-kernel-foundation-haoexec.patch`](sources/01-kernel-foundation-haoexec.patch) · [`EFI/kernel-patches.plist`](EFI/kernel-patches.plist) · [Evidence](EVIDENCE.json)

**Problem.** Safari pages did not load. The Sandbox of macOS 27.3 has 204 operations, the donor Sandbox kext from Tahoe has 200, so web process profiles were refused.

**Repair.** IntelCommpage 0.2.1 adapts profiles when they are loaded. HaoExec 0.4.0 provides a route for arm64 programs through HAO. A standalone arm64-only launch remains untested. Both find their places in the running kernel by name and role when they start. They contain no address, offset, UUID or build number. A part that finds no match stays off and says so in the log.

The five OpenCore patches cover early memory (four) and one AMFI environment rule (one). They are masked patterns limited to Darwin 27.0.0–27.99.99.

**Cost.** Rules for operations that the Tahoe kext does not know, the `asr-parser-enter` group, are dropped and not enforced.

**Proof.** On 28 December the report showed 10/10 IntelCommpage and 2/2 HaoExec components active. The owner confirmed Safari, Messages, FaceTime sign-in, Watch unlock and sleep.

The registry label R48 covers the r49 executables. Entries 1–5 in the standalone plist match the generated HAO file.

<a name="pc-2"></a>

## 2. USB 2 on a PC without VT-d

[`EFI/kernel-patches.plist`](EFI/kernel-patches.plist) · [Evidence](EVIDENCE.json)

**Problem.** Both EHCI controllers stopped a few milliseconds after start with a Host System Error.

**Cause.** EHCI needs its lists below 4 GB. The Golden Gate kernel ignores that limit for requests of one page or less. This computer has 16 GB and no VT-d.

**Repair.** An OpenCore patch in `_IOKernelAllocateWithPhysicalRestrict` makes the allocator honor address limits below the installed memory size. Requests without a limit do not change.

`4889D048C1E820741F8B05` → `4885D20F1F4000741F8B05`

**Scope.** The result covers these two EHCI controllers on this PC. The pattern is found once in the 27.3 kernel. On another version, check that first.

Entry 6 in the standalone plist restored USB 2 on 26 December.

<a name="pc-3"></a>

## 3. Metal library for the RX 580

[`sources/02-metal-framebuffer.patch`](sources/02-metal-framebuffer.patch) · [Evidence](EVIDENCE.json)

**Problems.** Flicker, missing icons and glass, a missing Weather map and blue areas on the wind map.

The HAO library `libmetal-framebuffer` handles these four cases.

| Cause | Repair |
|---|---|
| The AMD Polaris compiler from macOS 12.5 crashes on shaders that read the frame being drawn (22 of 96 in RenderBox) | The shader is rewritten to read a texture |
| Small Managed buffers written by the processor reach the card late | They become Shared on cards with their own memory |
| The card has no ASTC 8×8 | Those textures are decoded |
| The processor reads a texture the card has drawn but not synchronised | The read goes through the card |

**Proof.** The RX 580 matched 360/360 cases exactly at 1× and 330/360 at 4×. The other 30 differed by at most 1/255. The owner confirmed the visual result on 27 December.

<a name="pc-4"></a>

## 4. Rebuilt Cryptex

[`sources/03-cryptex-cachefix-lifs.patch`](sources/03-cryptex-cachefix-lifs.patch) · [Evidence](EVIDENCE.json)

The system's shared library cache is built again on the Mac, with four edits found by code shape. They cover the loader of the Metal library, the adapter between Golden's `fskitd` and Tahoe's `lifs` kext, a Spotlight method missing from the Intel half, and JavaScriptCore's AVX check. Apple's own RenderBox shader library is back in place of the patched one.

**Result.** The graphics crashes ended with this step together with repair 3.

Patch 03 provides the edits. Rebuilding the entire Cryptex requires additional inputs.

**Withdrawn. Do not deploy this adapter.** The adapter in the 27.3 sources used a fixed caller identity in some requests. Its [replacement is installed on 27.3.1](UPGRADE.md). Automatic disk mounting after a cold start still needs testing.

<a name="pc-5"></a>

## 5. HAO runtime · Messages, FaceTime, Xcode

[`sources/04-hao-runtime.patch`](sources/04-hao-runtime.patch) · [Evidence](EVIDENCE.json)

**Problem.** Messages and FaceTime accepted the password but did not stay connected. The identity check failed. The runtime piece that serves it was tied to macOS 27.2.1 and did nothing on 27.3. A repair needed by Xcode and SwiftPM was also missing from this runtime.

**Repair.** The runtime finds the system functions it bridges by role, not by macOS build, and gives CoreFoundation the real path of a translated command line program.

**Result.** Messages and FaceTime sign-in persisted. The machine report also covers Xcode 27.2, swiftc, SwiftPM and MacPorts. No video call was made.

<a name="pc-6"></a>

## 6. Apple Watch unlock

[`sources/04-hao-runtime.patch`](sources/04-hao-runtime.patch) · [Evidence](EVIDENCE.json)

**Problem.** macOS 27 asks the AppleKeyStore for the unlock with two values. The Tahoe kext accepts one and answers `kIOReturnBadArgument`.

**Repair.** The request goes to the kernel unchanged. Only after exactly that refusal is it sent once more in the old form. The kernel still decides. No request is approved on its behalf.

**Result.** Watch unlock worked again after wake on 28 December. Credit to [KGP, HAO-X299](https://github.com/kgp-macPro/HAO-X299). See `src/gg_aks57.h` in patch 04.

## Third-party components

| Component | Here |
|---|---|
| macOS Tahoe 26.7.5 (25G342) | Donor of the Intel kexts and drivers |
| OpenCore Legacy Patcher `bc165017` | AMD Polaris graphics, OpenCL and OpenGL. AppleGVA, AppleGVACore and legacycoexd left out |
| SimpleBCM 1.2.2, laobamac | Wi-Fi |
| SimpleHDA 1.0.3, laobamac | Audio |

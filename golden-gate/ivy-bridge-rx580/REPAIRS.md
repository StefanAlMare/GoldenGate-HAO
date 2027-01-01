# ASUS P8Z77-V · Repairs on Golden Gate 27.3 and 27.3.1

[Română](REPAIRS.ro.md) · [Computer and status](README.md) · [Build](BUILD.md)

[PC-1–PC-6](#pc-1) were first checked on 27.3 (26C62). [PC-7–PC-10](#pc-7) followed the upgrade to 27.3.1 (26C91). See [which parts carried forward](#carried-forward).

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

# Four repairs on Golden Gate 27.3.1

These four repairs followed the [upgrade to 27.3.1 (26C91)](UPGRADE.md). The [1 January 2027 results](EVIDENCE.json) cover one ASUS. The [source guide](BUILD.md#27-3-1) covers PC-7, PC-9 and PC-10. PC-8 is an EFI setting.

<a name="pc-7"></a>

## 7. Display after the upgrade

[`sources/27.3.1/02-metal-framebuffer.patch`](sources/27.3.1/02-metal-framebuffer.patch) · [`sources/27.3.1/03-cryptex-cachefix-shims.patch`](sources/27.3.1/03-cryptex-cachefix-shims.patch) · [Evidence](EVIDENCE.json)

**Problem.** 27.3.1 started with a black screen. `MTLCompilerService` stopped at every request, then WindowServer stopped. macOS's watchdog then restarted the PC.

**Cause.** Our own mistake, in a piece added to the shared cache for this kit. Before using our Metal library the piece called `access()` from the cache's copy of `libsystem_kernel`. A process loads that library from its own file, so the copy in the cache is never set up. The compiler's sandbox refused the file, and the error path jumped through an empty table.

**Repair.** The piece makes the `access` system call directly. If the kernel refuses, Apple's function runs unchanged. The same change went into all five pieces that asked in this way, and a test now rejects any piece that calls a function of `libsystem_kernel`, `libsystem_platform` or `libsystem_pthread`, except `___error`.

**Scope.** This failure affected the 27.3.1 Cryptex used here. The sandbox still enforces the same access decision. Other computers require their own checks.

**Proof.** In a virtual machine the same request failed 4 of 4 times with the old image and passed 4 of 4 with the new one. The owner confirmed the display on this PC at 16:07. The repair wrote only to the Cryptex. macOS, HAO and the EFI stayed as they were.

<a name="pc-8"></a>

## 8. Firefox

[EFI settings](EFI/README.md) · [Evidence](EVIDENCE.json)

**Problem.** Firefox 162.0.2 opened but loaded no page, not even its settings. With an empty profile it failed 6 of 6 times.

**Cause.** The kernel stopped Firefox's child processes with `EXC_GUARD ILLEGAL_MOVE` when they sent their own control port to the parent. OpenCore Legacy Patcher adds `ipc_control_port_options=0` wherever it lowers SIP. This PC's own EFI lowered SIP without the argument. We read the mechanism in Apple's xnu-12377 source, not in the 27 kernel. Firefox worked here on 27 December with the same boot arguments, and we do not know why.

**Repair.** `ipc_control_port_options=0` in `boot-args`.

**Security cost.** This disables task control port hardening for the entire system. The risk applies beyond Firefox, even with SIP already reduced.

**Proof.** The owner confirmed Firefox at 18:17 and again at 19:07.

<a name="pc-9"></a>

## 9. Translation caches for sandboxed programs

[`sources/27.3.1/04-hao-runtime.patch`](sources/27.3.1/04-hao-runtime.patch), `src/aot_policy.c`, `src/jit.c` · [Evidence](EVIDENCE.json)

**Problem.** HAO kept the caches made on the computer in `/private/var/db/hao`. Programs in the App Sandbox cannot read that folder, so they translated their code again at every start.

**Repair.** HAO looks for the caches, and writes them, in `/Library/Apple/usr/lib/hao/aot` on the Data volume, under the same ownership rules. Without that folder it uses the old place.

**Limit.** A program whose sandbox allows only Apple's `system.sb` stays as before. **The effect on startup speed was not measured.**

**Proof.** After the restart the report showed 967 new caches (3.8 GB), no failure and no refused read in the log of the first 15 minutes.

<a name="pc-10"></a>

## 10. Xcode's ExternalViewService

[`sources/27.3.1/04-hao-runtime.patch`](sources/27.3.1/04-hao-runtime.patch), `src/process_identity.c`, `src/cf_identity.h` · [Evidence](EVIDENCE.json)

**Problem.** Xcode's `ExternalViewService` stopped with "unable to obtain XPC info dictionary". Builds worked.

**Cause.** AppKit asks for the main bundle while HAO is still loading the program's libraries. HAO wrote the program's path into CoreFoundation only after that, so the answer stayed `/usr/libexec`, where HAO is installed. A copy of HAO in another folder hides the fault.

**Repair.** HAO's identity library writes the path when it is loaded, before any library of the program.

**Proof.** Reproduced and repaired on a Mac Pro with HAO behaving as if installed. On this PC, after the restart, the service passed that point and no new crash was recorded. The owner compiled a project.

<a name="carried-forward"></a>

# PC-1 to PC-6 on 27.3.1

| Repair | On 27.3.1 |
|---|---|
| PC-1 | The same two kernel extensions and five OpenCore entries. `MinKernel` must be 27.0.0 for both extensions: without it the USB installer, which runs on Tahoe's kernel, stopped with a panic |
| PC-2 | The same OpenCore entry. Devices on both USB 2 controllers were listed on 1 January |
| PC-3 | Newer library from the same source line, `sources/27.3.1/02` |
| PC-4 | Cryptex rebuilt for 27.3.1, with more edits, `sources/27.3.1/03`. The withdrawn mounting adapter has been replaced |
| PC-5 | Newer runtime, `sources/27.3.1/04`. Messages confirmed. FaceTime sign-in not checked again |
| PC-6 | In the same runtime. Watch unlock confirmed at 19:07 |

**Further cache edits that came with the 27.3.1 Cryptex.** They are in `sources/27.3.1/03` and are not counted as repairs of this PC, because nobody compared it with and without them: USB cameras (the C930e works), arm64-only programs in LaunchServices, memory for MPSGraph on cards with their own memory, AMD OpenCL and OpenGL compiler, graphics drivers kept in the Cryptex, video groups in FaceTime calls, battery figures for laptops.

## Third-party components

| Component | Here |
|---|---|
| macOS Tahoe 26.7.5 (25G342) | Donor of the Intel kexts and drivers |
| OpenCore Legacy Patcher `bc165017` | AMD Polaris graphics, OpenCL and OpenGL. AppleGVA, AppleGVACore and legacycoexd left out |
| SimpleBCM 1.2.2, laobamac | Wi-Fi |
| SimpleHDA 1.0.3, laobamac | Audio |

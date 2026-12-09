# Golden Gate — HAO | External research and credits

[Română](EXTERNAL-RESEARCH.ro.md) · [Architecture](ARCHITECTURE.md) · [Governance](README.md)

**Review checkpoint: 2026-11-30 · GG-ARCH-2.0.** External projects below are credited for their own independently reported engineering and hardware evidence. Inclusion does not mean that their code has been imported, that they endorse this project, or that Golden Gate has independently reproduced their results.

## KGP — HAO-X299

- [Repository at reviewed commit eb9a13c](https://github.com/kgp-macPro/HAO-X299/tree/eb9a13cc3c1e01afc16a7a65f1a788f1cf9f87b2) (2026-11-29); [provenance](https://github.com/kgp-macPro/HAO-X299/blob/eb9a13cc3c1e01afc16a7a65f1a788f1cf9f87b2/docs/PROVENANCE.md).
- ASUS WS X299 Sage/10G, Core i9-7980XE, Radeon VII; Golden 26B131, Tahoe donor 25G342, no OCLP root patch sets. Physical boot and graphics, audio and network tests are reported by KGP. Assembly used Intel Tahoe Recovery in QEMU/HVF; disk-image deployment is not proof of our direct-target installer or native updates.
- Priority candidates: staged-kext ownership check for Intel KC linking, generic path/TMPDIR and Mach-O inspection fixes (check against current upstream first), capability-based no-OCLP profile, Vega 20 driver selection, Metal/OpenGL/OpenCL readbacks, RenderBox destination-texture handling, MPSGraph heap compatibility, and APFS regression/rollback fixtures. Keep per-user icon-cache repair separate from the durable system recipe.
- KGP explicitly attributes the original GoldenGate-MBP91 desktop adaptations and compressed-hardlink fix to StefanAlMare; preserve that attribution. Credit KGP for X299-specific engineering and independent validation, not authorship of those original fixes.
- License gate: the reviewed repository has no top-level general license; the HAO source patch retains upstream MIT notices. This does not establish a blanket grant for all new X299 files or third-party inputs. Check the exact file and author's rights; request explicit permission when ambiguous. No Apple binaries or generated proprietary overlays may be copied into this repository.

## henriquejsza — Dell Vostro 3520 / Intel Iris Xe

- [Repository at reviewed commit 3b2e340](https://github.com/henriquejsza/hao-patcher/tree/3b2e3400f0b0d6f8a7d8a2c901b8da24bf4cfc4c) (2026-11-24); [hardware notes](https://github.com/henriquejsza/hao-patcher/blob/3b2e3400f0b0d6f8a7d8a2c901b8da24bf4cfc4c/docs/vostro3520.md).
- Alder Lake Dell Vostro 3520; physical Golden 26B131 boot and Iris Xe Metal 2 reported, using VostroXe/NootedGreen and a Tiger Lake graphics stack; no legacy OCLP root patch sets. The repository's Intel Xe recipe metadata still says experimental/validated=false; do not treat the documented hardware report as full recipe certification.
- Priority candidates: canonical mount paths and no leaked host paths in SystemKC, volume ownership, CLT-independent validation, separation of safe/accelerated graphics profiles, and investigation of QuartzCore dirty-region flicker. Keep the hardware-specific driver solution conditional; do not import the EFI, boot arguments, third-party binaries or a broad workaround as a global fix.
- License gate: MIT at repository root; verify notices, contributions and the separate licenses and provenance of VostroXe, NootedGreen, HookCase and other inputs before copying any file. Credit the author and applicable dependency authors for their specific contributions.

## 1–5 December 2026 — dated research additions

**Reviewed as technical references/inspiration, not as confirmed third-party code imports.** Preserve the November entries above and their license gates.

| Documented review | Author / exact reference | Technical relevance / admission |
|---|---|---|
| 1 Dec | [Moon Tran — Swift Optional return ABI](https://github.com/minhnhan-tran/macOS27-HacktinMac/commit/32edcb78a0a2a1e29163a898c8909879664824ac) | ARM64/x86_64 Optional representation and View.body result boundary; informed independent Swift R10/RT4 investigations. Do not claim the same cause or copy source without rights. |
| 4 Dec | [Moon Tran — framebuffer/widget reference](https://github.com/minhnhan-tran/macOS27-HacktinMac/commit/d1e894faccc3687804303c1cf977b72dde4f4d12), [follow-up](https://github.com/minhnhan-tran/macOS27-HacktinMac/commit/e41c92757a9a80844951ffc85515275aefc3122c) | RX580-specific activation and rendering evidence; compared with the project's own common framebuffer path, not an AMD binary import. |
| 2 Dec | [Trung Kiên — GoldenGateGlassBackport](https://github.com/trungkiengrxer/GoldenGateGlassBackport/tree/053d6dc4d435d8bfb7608a28fc5f5bae7b6b4fb7) | glass-harness reflect.swift, abicompare.swift, compare.swift; independent Metal/QuartzCore ABI and render witnesses. Methodological reference, original MIT tools subject to exact license/provenance; Apple-derived shader material excluded. |
| 2–4 Dec | [Tarek Wasfy — metadata packs](https://github.com/tarekwasfy01/Intel-Hao-Xcode27---Xcode-27-on-Intel-MacOS-26/tree/a3d19adae41d6ef061a364fc27468a8bdb6d020a), [Xcode/XPC](https://github.com/tarekwasfy01/Intel-Hao-Xcode27---Xcode-27-on-Intel-MacOS-26/commit/d7c382df2d315d785ffe30bbcd694eee8c4d38e5) | Swift metadata packs, hao-embed, separate XPC service identity and toolchain. Candidate/reference; exact-file MIT/upstream notice and owner approval required for any import. No broad security or ABI bypass. |
| 3–4 Dec | [JulioNectar — XPS13Plus Iris Xe catalog](https://github.com/JulioNectar/Hackintosh-XPS13Plus-IrisXe-Tahoe/blob/main/docs/CATALOG.md) | Private Metal descriptor layouts and native compiler/plugin routing consulted for diagnosis. Exact historical commit not available in the handover; reference only. Driver and security changes are not adopted. |
| 5 Dec | [KGP — HAO-X299 555ffe7](https://github.com/kgp-macPro/HAO-X299/commit/555ffe724b5c8e1fdcd9ba657d7263d6b3fafcab), [report](https://github.com/kgp-macPro/HAO-X299/blob/555ffe724b5c8e1fdcd9ba657d7263d6b3fafcab/docs/DECEMBER-5-BREAKTHROUGH.md) | Reported same-build physical Control Center failure after runtime-only update, then success after matching interface units/thunks (1,895 files on X299). Use as a diagnostic priority for GG-CONTROLCENTER-R1/GG-I07; no copying of the X299 set. ASTC, Freeform value-borrow and AMD DestinationRead are separate research references. New X299 code requires rights clearance; report is not local reproduction. |

The K1c repair was accepted separately on MacBookPro9,1; none of these references is identified by the K1c handover as imported source. Do not attribute that original repair to the external authors. The X299 report informs the subsequent Control Center investigation.

**Credit update, 5 December:** project owner StefanAlMare; original HAO foundation lythka and contributors; stock OCLP/OpenCore dependencies retain [their notices](../../NOTICE.md). AI project coordination: ChatGPT (OpenAI); AI implementation engineer: Claude (Anthropic), from 4 December 2026; prior Codex (OpenAI) implementation assistance. [Public contributor record](../../README.md#people-contributors-and-acknowledgements).

## Review and admission protocol

1. Record source URL, exact commit and date, author, hardware/build and evidence scope; distinguish original work from a fork and from our own work reused externally.
2. Compare candidate files with the current HAO implementation and upstream. Record the expected installer/update/repair impact, ownership, applicability, dependencies, conflicts, superseded fixes, tests and rollback.
3. Classify each candidate as eligible for import review, permission required, independent implementation from public findings, reference only, or reject. Credit is not permission. Preserve the exact license/copyright notices on permitted imports; do not bypass restrictions or copy unlicensed source.
4. Obtain owner approval before importing; validate on isolated targets and preserve the known-good baseline. Keep OCLP inputs original and EFI user-controlled. Record actual import commits, paths and author credits only after verified integration.
5. Update both languages together. Never credit an unmodified mirror as an independent hardware contribution.

**Status (5 December):** this register documents consulted research references and attribution; no new external source import is confirmed by this checkpoint. The inventory is not exhaustive.


## Research addition — 6 December 2026

[KGP — Maps/RenderBox](https://github.com/kgp-macPro/HAO-X299/blob/3064cdb5db4db3638802d447a990e2459c81da04/docs/DECEMBER-6-MAPS-RENDERBOX.md): physical Radeon VII differential; broad activation associated with Maps regression, narrowing restored Maps while retaining widgets. Reference for common-adapter coverage and scope, no import or HD4000/Kepler applicability claim. [Intel Recovery/HVF](https://github.com/kgp-macPro/HAO-X299/blob/3064cdb5db4db3638802d447a990e2459c81da04/docs/INTEL-RECOVERY-VM.md): later GG-I03/I07 test research; verify licensing/dependencies. Do not interrupt R3.

## 7 December 2026 — R3/R4 reconciliation

- **lythka** — [runtime e0422273](https://github.com/lythka/hao-runtime/commit/e0422273b6c78d35b065c903c2342cb3205b5286) and [patcher eb2beab7](https://github.com/lythka/hao-patcher/commit/eb2beab7d468c1d9b96c7e028fb09da503cbbec5); AOT v10 and JIT/Swift improvements. R3 uses the public base; family 3DB88B9F and pinned 980aaf25 binary not imported; revision equivalence unconfirmed.
- **lythka** — [windowserver-filter r12](https://github.com/lythka/hao-patcher/commit/280ce6e229f9a879c142099957fdda64185f0620), backdrop/vibrancy and display-contract reference; no policy relaxation or automatic import. **Henrique** — [Iris Xe / dirty-region](https://github.com/henriquejsza/hao-patcher/blob/3b2e3400f0b0d6f8a7d8a2c901b8da24bf4cfc4c/docs/vostro3520.md), diagnostic lead, not demonstrated Kepler fix.
- **Moon Tran / moony-agent** — [CPS 7f04ad49](https://github.com/minhnhan-tran/macOS27-HacktinMac/commit/7f04ad493c66f5f1706bd2108fa9108a7a7882b9), independent confirmation of Boolean ABI family; R3 uses own definition solution, not imported code. [NTFS #20](https://github.com/minhnhan-tran/macOS27-HacktinMac/issues/20#issuecomment-7483339415), further confirmation of A/B precedent, not NTFS mounting repair. [0.6.4 recipe closure](https://github.com/minhnhan-tran/macOS27-HacktinMac/commit/7efe6110f3df3e69733510664cc8331689c7c0d6), packaging lesson. Apple Info.plist edit not adopted. **lythka** [FAT/exFAT/EFI beda9a71](https://github.com/lythka/hao-patcher/commit/beda9a71bd51ea975a1140849d8ccfe197576dae), upstream candidate for local qualification.
- **KGP** — [experimental.4](https://github.com/kgp-macPro/HAO-X299/blob/83664509b88593689ed39ce86ff67d0bd145705d/docs/EXPERIMENTAL-4-PROGRESS.md), Radeon VII widgets, dynamic icons, Weather/Maps/CC/Freeform, residual flicker. Reference only, no import or universal claim. **steelbrain** — [Memoryless semantics](https://github.com/steelbrain/metal2vulkan/commit/3cd6c95f933e9cb4c33d245f86e05de77a892d24), GPL/LGPL reference only, no copying; do not turn Metal errors into artificial success.

Before delegating a new problem: reconcile all three monitoring streams, own history, external solutions and delivery status; disclose access gaps. The references above are not locally validated repairs unless the R3 evidence supports that scope.

## 8 December 2026 — R4 contributions and dependencies

- [lythka / HAO](https://github.com/lythka/hao-patcher/commit/eb2beab7d468c1d9b96c7e028fb09da503cbbec5): native-driver FAT/exFAT mount recipe; MIT files and notice included in the [R4 export](../build-e/r4-source/README.md). Native NTFS is a separate issue.
- [KGP / Codex, X299](https://github.com/kgp-macPro/HAO-X299/commit/707a645008b4be8bad95762cf88c30e96075bd4e): external Xcode/SwiftPM and native Intel Swift Build service results. Research reference only; no direct import of code with unresolved rights. Preserve locally demonstrated LTO and Universal 2.
- [Moon Tran](https://github.com/minhnhan-tran/macOS27-HacktinMac/commit/0c36bf1dfc38c440fb4860a331e683a08d69bd46): recipe ordering across profiles, useful for installer tests; no import of Apple-file patches.
- [macFUSE](https://github.com/macfuse/macfuse) 5.5.0 and [NTFS-3G via MacPorts](https://ports.macports.org/port/ntfs-3g/): third-party dependencies, not Golden Gate-authored code. Owner-controlled EFI injection and BOOTCAMP mounting integration reported physically; not a general x86_64 AuxKC fix. No redistribution of binaries or personal EFI.

External qualifications remain distinct from local R4 results.

## 9 December — references for further qualification

[OpenUSD — Darwin initialization](https://github.com/PixarAnimationStudios/OpenUSD/blob/9b0c13b2efa6233c8a4a4af411833628c5435bde/pxr/base/arch/attributes.cpp): USDZ research reference, not imported code or a physical repair. [Moon Tran — guest backtrace](https://github.com/minhnhan-tran/macOS27-HacktinMac/commit/77f71d5494c0ee765e6aec5d106c88fb1238c5fa) and [Reims — architecture witness](https://github.com/steelbrain/reims-vgpu/commit/cba8614710103a4bdff4e81647c05630126949f7): diagnostic references, no automatic import. Core 2 reuses MBP9,1 lessons with independent qualification. [R6E research](../build-e/r6e-source/RESEARCH.md) · [Core 2](../core2/README.md).

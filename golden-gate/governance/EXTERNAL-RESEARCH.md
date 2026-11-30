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

## Review and admission protocol

1. Record source URL, exact commit and date, author, hardware/build and evidence scope; distinguish original work from a fork and from our own work reused externally.
2. Compare candidate files with the current HAO implementation and upstream. Record the expected installer/update/repair impact, ownership, applicability, dependencies, conflicts, superseded fixes, tests and rollback.
3. Classify each candidate as eligible for import review, permission required, independent implementation from public findings, reference only, or reject. Credit is not permission. Preserve the exact license/copyright notices on permitted imports; do not bypass restrictions or copy unlicensed source.
4. Obtain owner approval before importing; validate on isolated targets and preserve the known-good baseline. Keep OCLP inputs original and EFI user-controlled. Record actual import commits, paths and author credits only after verified integration.
5. Update both languages together. Never credit an unmodified mirror as an independent hardware contribution.

**Status:** research references only; no external code imported by this checkpoint. The two candidates are not a complete census of external HAO projects.

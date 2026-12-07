# Golden Gate — HAO

[Română](README.ro.md) · [Hardware catalog](golden-gate/hardware-profiles/README.md) · [Patch registry](golden-gate/patch-registry/PATCHES.md)

**Experimental Intel compatibility project for macOS Golden Gate, built on HAO.**

My goal is a modular, maintainable and reversible HAO distribution: systemic repairs, preservation of original components and hardware-based selection. MacBookPro9,1 is the first reference profile. I will extend the catalog to other genuine Macs and Hackintosh configurations only on the basis of evidence.

## Latest milestone — Build E / R3 · 7 December 2026

**Physical first boot and scoped acceptance on MacBookPro9,1 (2012).** macOS 27.2.1 / 26B131, Intel HD 4000 + NVIDIA GT 650M, HAO e0422273 with reconciled Golden Gate repairs.

| Working in the reported R3 tests | Still to qualify |
|---|---|
| Menu bar icons, Control Center controls | Slider/icon orientation, NVIDIA transparency/flicker |
| Dock indicators and Cmd+Tab (16/16) | Weather large-map layer changes, Safari Settings |
| Weather animated background and mini-map | EFI/FAT/exFAT/NTFS, Wi-Fi auto-join/wake |
| Share menu, camera preview without display reset | CMIO service, FaceTime calls, distinct sharingd crash |
| xcrun, genuine ARM64 LTO, CLT Python | Xcode Cmd+B / SwiftPM, second boot and recovery |
| Independent HAO update, 958 AOT v10 caches regenerated | USB installer / APFS coexistence and native OTA |

**51 PASS / 2 FAIL / 4 INFO** (both failures attributed to test-script errors; corrected rerun pending). **16 local active interventions**, 3 uninstalled candidates at 16:35; 69 canonical tracked entries, 17 scoped physical closures, not a compatibility percentage. OCLP, PSP, EFI and Cryptex unchanged in the reported R3 transaction.

**R3 source publication:** the reviewed export is now available in the repository: original five-patch HAO series, modules, interface data, definitions, build/integration scripts, and sanitized acceptance receipts, mapped to all 16 active interventions. 300/300 original file hashes passed; offline base/core/full tree digests match. The exact lowerer source and some rebuild/dependency evidence remain open. No installer or new physical acceptance is claimed.

[Full R3 checkpoint](golden-gate/build-e/CHECKPOINT-20261207-R3.md) · [R3 original sources and evidence](golden-gate/build-e/r3-source/README.md) · [What is still open](golden-gate/governance/ISSUES.md)

## Architecture and method

```mermaid
flowchart TD
  U[HAO upstream] --> C[Golden Gate common recipes]
  C --> A[Apple model + actual hardware]
  C --> H[Hackintosh component profiles]
  A --> R[GG-I01 / GG-I07]
  H --> R
  R --> V[Install / Update / Repair / Verify / Rollback]
```

Reuse the common core. Select graphics, Wi-Fi, Bluetooth, audio and other dependencies dynamically. OCLP/PSP remain original, and EFI remains separate and owner-controlled. Admit only permitted, tested and documented contributions, with attribution, provenance, applicability and rollback. Cataloging research does not mean executable integration.

## People, contributors and acknowledgements

- **[lythka](https://github.com/lythka)** — original HAO author and upstream foundation.
- **StefanAlMare** — Golden Gate creator and owner, direction and physical hardware testing.
- **ChatGPT (OpenAI)** — AI project coordinator; **Claude (Anthropic)** — AI implementation engineer; Codex (OpenAI) — earlier implementation assistance and attributed contributions in the records.
- **Dortania / OpenCore Legacy Patcher, Acidanthera / OpenCore** — original compatibility and boot foundations. This product includes software developed by Dortania and OpenCore Legacy Patcher contributors.
- External research consulted, with attribution and limits in the catalog: KGP, Moon Tran / moony-agent, Henrique, cook0001, laobamac and other authors in the research register. Acknowledgement does not imply code import or endorsement.

## Explore the HAO collection

| Section | Contents |
|---|---|
| [Hardware catalog](golden-gate/hardware-profiles/README.md) | Genuine Macs, Hackintosh, GPU, Wi-Fi, Bluetooth, audio, evidence and licenses |
| [Patch registry](golden-gate/patch-registry/PATCHES.md) | Logical recipes, linked issues, acceptance state |
| [Project journey and gallery](golden-gate/PROJECT-JOURNEY.md) | A–E chronology and historical milestones |
| [Technical index](golden-gate/TECHNICAL-INDEX.md) | Dossiers, evidence and detailed progress |
| [Architecture](golden-gate/governance/ARCHITECTURE.md) | GG-ARCH-2.3 / E0 |
| [External research and attribution](golden-gate/hardware-profiles/README.md#licenses-and-dependencies) | Provenance and permissions |

**Status:** research and development. The catalog is not an installer; universal compatibility and native macOS updates are not yet validated.

# Golden Gate — HAO

[Română](README.ro.md) · [Hardware catalog](golden-gate/hardware-profiles/README.md) · [Patch registry](golden-gate/patch-registry/PATCHES.md)

**Experimental Intel compatibility project for macOS Golden Gate, built on HAO.**

My goal is a modular, maintainable and reversible HAO distribution: systemic repairs, preservation of original components and hardware-based selection. MacBookPro9,1 is the first reference profile. I will extend the catalog to other genuine Macs and Hackintosh configurations only on the basis of evidence.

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

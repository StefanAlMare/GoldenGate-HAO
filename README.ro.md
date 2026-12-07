# Golden Gate — HAO

[English](README.md) · [Catalog hardware](golden-gate/hardware-profiles/README.ro.md) · [Registrul patch-urilor](golden-gate/patch-registry/PATCHES.ro.md)

**Proiect experimental de compatibilitate macOS Golden Gate pe Intel, construit peste HAO.**

Scopul meu este construirea unei distribuții HAO modulare, actualizabile și reversibile: reparații sistemice, păstrarea componentelor originale și selecție bazată pe hardware. Primul profil de referință este MacBookPro9,1. Voi extinde catalogul către alte Mac-uri originale și configurații Hackintosh numai pe baza dovezilor.

## Ultimul milestone — Build E / R3 · 7 decembrie 2026

**Primul boot fizic și acceptanță delimitată pe MacBookPro9,1 (2012).** macOS 27.2.1 / 26B131, Intel HD 4000 + NVIDIA GT 650M, HAO e0422273 cu reparațiile Golden Gate reconciliate.

| Funcționează în probele R3 raportate | Rămâne de calificat |
|---|---|
| Pictograme bară, comenzi Control Center | Orientare slidere/icoane, transparențe/flicker NVIDIA |
| Biluțe Dock și Cmd+Tab (16/16) | Straturi hartă mare Vremea, Safari Configurări |
| Fundal animat și mini-hartă Vremea | EFI/FAT/exFAT/NTFS, Wi-Fi auto-join/wake |
| Partajează, previzualizare cameră fără reset | CMIO, apeluri FaceTime, crash sharingd distinct |
| xcrun, LTO ARM64 autentic, Python CLT | Xcode Cmd+B / SwiftPM, al doilea boot și recuperare |
| Actualizare HAO independentă, 958 AOT v10 regenerate | Installer USB / coexistență APFS și OTA nativ |

**51 PASS / 2 FAIL / 4 INFO** (ambele eșecuri atribuite scriptului; rerularea corectată restantă). **16 intervenții locale active**, 3 candidați neinstalați la 16:35; 69 intrări canonice, 17 închideri fizice delimitate, nu procent de compatibilitate. OCLP, PSP, EFI și Cryptex neschimbate în tranzacția R3 raportată.

**Publicarea surselor R3:** exportul verificat este acum în repository: seria HAO originală de cinci patch-uri, modulele, datele de interfață, definițiile, scripturile build/integrare și bonurile anonimizate, corelate cu cele 16 intervenții active. 300/300 hash-uri originale verificate; digest-urile base/core/full coincid offline. Sursa exactă a lowerer-ului și unele dovezi de rebuild/dependențe rămân restante. Nu declarăm installer sau acceptanță fizică nouă.

[Checkpoint R3 complet](golden-gate/build-e/CHECKPOINT-20261207-R3.ro.md) · [Surse originale R3 și dovezi](golden-gate/build-e/r3-source/README.ro.md) · [Ce rămâne deschis](golden-gate/governance/ISSUES.ro.md)

## Structură și metodă

```mermaid
flowchart TD
  U[HAO upstream] --> C[Golden Gate common recipes]
  C --> A[Apple model + actual hardware]
  C --> H[Hackintosh component profiles]
  A --> R[GG-I01 / GG-I07]
  H --> R
  R --> V[Install / Update / Repair / Verify / Rollback]
```

Nucleul comun este reutilizat. Modulele grafice, Wi-Fi, Bluetooth, audio și celelalte dependențe sunt selectate dinamic. OCLP/PSP rămân originale, EFI rămâne separat și sub controlul proprietarului. Se acceptă numai contribuții permise, testate și documentate, cu atribuirea autorilor, proveniență, aplicabilitate și rollback. Catalogarea unei cercetări nu reprezintă integrarea ei executabilă.

## Autori, contributori și mulțumiri

- **[lythka](https://github.com/lythka)** — autorul HAO original și al fundației upstream.
- **StefanAlMare** — inițiator și proprietar Golden Gate, direcție și testare hardware.
- **ChatGPT (OpenAI)** — coordonator AI de proiect; **Claude (Anthropic)** — inginer AI de implementare; Codex (OpenAI) — asistență de implementare anterioară și contribuții atribuite în registre.
- **Dortania / OpenCore Legacy Patcher, Acidanthera / OpenCore** — fundații originale de compatibilitate și boot. This product includes software developed by Dortania and OpenCore Legacy Patcher contributors.
- Cercetări externe consultate, cu atribuiri și limite în catalog: KGP, Moon Tran / moony-agent, Henrique, cook0001, laobamac și ceilalți autori din registrul cercetării. Menționarea nu înseamnă import de cod sau susținere a proiectului de către autor.

## Ce adunăm și dezvoltăm în HAO

| Secțiune | Conținut |
|---|---|
| [Catalog hardware](golden-gate/hardware-profiles/README.ro.md) | Mac-uri originale, Hackintosh, GPU, Wi-Fi, Bluetooth, audio, dovezi și licențe |
| [Registrul patch-urilor](golden-gate/patch-registry/PATCHES.ro.md) | Rețete logice, probleme asociate, starea acceptării |
| [Evoluția proiectului și galeria](golden-gate/PROJECT-JOURNEY.ro.md) | Cronologie A–E și realizări istorice |
| [Index tehnic](golden-gate/TECHNICAL-INDEX.ro.md) | Dosare, dovezi și progres detaliat |
| [Arhitectură](golden-gate/governance/ARCHITECTURE.ro.md) | GG-ARCH-2.3 / E0 |
| [Cercetare externă și atribuiri](golden-gate/hardware-profiles/README.ro.md#licențe-și-dependențe) | Proveniență și permisiuni |

**Stadiu:** cercetare și dezvoltare. Catalogul nu este un installer, iar suportul universal și actualizarea macOS nativă nu sunt încă validate.

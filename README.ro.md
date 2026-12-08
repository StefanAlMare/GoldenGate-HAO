<div align="center">

<img src="golden-gate/images/project/hero-ro.svg" width="100%" alt="Golden Gate — HAO. Un nou viitor pentru Mac-urile Intel" />

**Un proiect de compatibilitate bazat pe hardware, construit peste [HAO al lui lythka](https://github.com/lythka/hao-patcher).**

[English](README.md) · [Surse și dovezi](golden-gate/build-e/r4-source/README.ro.md) · [Catalog hardware](golden-gate/hardware-profiles/README.ro.md) · [Evoluția proiectului](golden-gate/PROJECT-JOURNEY.ro.md) · [Installer universal](golden-gate/installer/README.ro.md)

**macOS 27.2.1 · Dezvoltare pe Intel fizic · 8 decembrie 2026**

</div>

Am inițiat Golden Gate pentru a face software-ul macOS mai nou util pe calculatoare Intel reale, nu doar pentru a-l porni. Obiectivul este un strat modular de compatibilitate care evoluează independent, păstrează funcționalitatea nativă și permite instalarea și actualizările viitoare.

<!-- GG:LATEST:START -->
## Ultima realizare — 8 decembrie 2026

<img src="golden-gate/images/project/milestone-20261208-ro.svg" width="100%" alt="Grafică NVIDIA stabilă, orientare corectă, acces la stocare și compilare Xcode" />

| Grafică și interfață | Stocare și dezvoltare |
|:--|:--|
| **Pâlpâirea NVIDIA remediată.** Suprafețe transparente stabile și dispariția contururilor albe, confirmate pe GeForce GT 650M de referință, inclusiv pe un monitor extern conectat direct. | **Montarea EFI, FAT32 și exFAT recuperată.** Driverele originale, cu integrarea cercetării FAT/exFAT a lui lythka. |
| **Orientarea interfeței corectă.** Sliderele de luminozitate și volum, comenzile afișate la tastele funcționale și pictogramele barei de meniu se comportă corect. | **NTFS citire-scriere.** macFUSE 5.5.0 prin OpenCore/EFI, ntfs-3g și montarea automată BOOTCAMP. |
| **Desktop persistent.** Noua etapă pornește, permite autentificarea și repornește cu succes; Dock, Finder și Control Center păstrează funcționalitatea observată. | **Compilarea proiectelor Xcode recuperată.** Command-B se finalizează prin serviciul de compilare Intel, păstrând fundația instrumentelor de dezvoltare. |

**Comunicații:** telefonia prin iPhone funcționează, conform confirmării proprietarului. FaceTime video rămâne limitat de traseul HEVC actual. AirDrop și Configurările Safari rămân în dezvoltare; harta mare din Vremea este stabilă în scenariul observat, dar schimbarea straturilor necesită încă o reparație.

[Checkpoint fizic](golden-gate/build-e/CHECKPOINT-20261208-R4.ro.md) · [Surse originale, ghid de reproducere și rezultate](golden-gate/build-e/r4-source/README.ro.md) · [Ce rămâne deschis](golden-gate/governance/ISSUES.ro.md)
<!-- GG:LATEST:END -->

## Primul calculator de referință: un Mac real

<table>
<tr><td width="43%" valign="top"><a href="golden-gate/images/mbp91/01-golden-gate-desktop-h264.webp"><img src="golden-gate/images/mbp91/01-golden-gate-desktop-h264.webp" width="100%" alt="Desktop Golden Gate dintr-o etapă anterioară, pe MacBook Pro 2012" /></a><br/><sub>Captură autentică din 20 noiembrie 2026. Imagine istorică, nu a ultimei etape.</sub></td><td valign="top"><h3>MacBook Pro (15 inchi, mijlocul anului 2012)</h3><strong>MacBookPro9,1</strong><br/>Intel Core i7 · Intel HD 4000 · NVIDIA GeForce GT 650M · Grafică duală / GMUX<br/><br/>Primul profil fizic de referință Golden Gate. Sistemul actual de dezvoltare a realizat două porniri reușite cu ultimele modificări de compatibilitate.<br/><br/><a href="golden-gate/hardware-profiles/apple/MacBookPro9,1.ro.md">Calculatorul de referință și dovezile →</a><br/><a href="golden-gate/PROJECT-JOURNEY.ro.md">Evoluția proiectului și galeria →</a></td></tr>
</table>

Alte Mac-uri Intel originale și configurații Hackintosh vor urma prin calificare măsurată pe hardware, nu prin presupunerea unui suport universal.

## Strategia noastră: păstrăm, adaptăm, evoluăm

<img src="golden-gate/images/project/strategy-ro.svg" width="100%" alt="Păstrăm componentele originale, adaptăm HAO și evoluăm printr-un ciclu comun" />

**Păstrăm originalele.** macOS autentic, OpenCore Legacy Patcher și PatcherSupportPkg rămân intrări protejate. **Adaptăm prin HAO.** Preferăm reparații sistemice, reutilizabile, selectate după hardware și cerințe de compatibilitate reale. **Separăm EFI.** OpenCore rămâne stratul de pornire și hardware autorizat separat. **Evoluăm în siguranță.** Un singur ciclu reversibil de instalare, actualizare, verificare și reparare; reconstruim doar ceea ce s-a schimbat efectiv.

## Proiectul installerului universal

Următorul obiectiv major este un installer USB bootabil pentru Mac-uri Intel originale și Hackintosh, cu rețete comune de compatibilitate și profiluri hardware. Va asambla un sistem nou direct pe destinația autorizată, inclusiv într-un grup de volume APFS separat lângă o instalare Tahoe existentă, fără clonarea unui disc experimental reparat.

```mermaid
flowchart LR
    A[Detectare hardware real] --> B[Selectare reparații comune și profil]
    B --> C[Asamblare destinație APFS autorizată]
    C --> D[Verificare înainte de pornire]
    D --> E[Actualizări HAO independente și recuperare]
```

Obiectivul pe termen lung este actualizarea și upgrade-ul macOS cu păstrarea datelor personale. Installerul universal și actualizarea macOS nativă sunt **obiective de dezvoltare, nu funcționalități lansate**.

[Proiect installer](golden-gate/installer/README.ro.md) · [Arhitectură](golden-gate/governance/ARCHITECTURE.ro.md) · [Foaie de parcurs](golden-gate/governance/ROADMAP.ro.md)

## Explorează, reproduce și contribuie

| Începe aici | Ce găsești |
|:--|:--|
| [Ultimele surse și dovezi](golden-gate/build-e/r4-source/README.ro.md) | Fișiere sursă verificate, referințe exacte către dependențe, teste și controlul integrității |
| [Fundația sursă anterioară](golden-gate/build-e/r3-source/README.ro.md) | Seria originală de patch-uri pentru nucleu și modulele păstrate |
| [Catalog hardware](golden-gate/hardware-profiles/README.ro.md) | Mac-uri originale, profiluri Hackintosh și cercetare cu dovezi |
| [Evoluția proiectului](golden-gate/PROJECT-JOURNEY.ro.md) | De la prima pornire la un desktop și un mediu de dezvoltare mai utile |
| [Index tehnic](golden-gate/TECHNICAL-INDEX.ro.md) | Dosare inginerești, construcție, registrele patch-urilor și problemelor |

Colecția de surse este publicată pentru studiu, comparație și dezvoltare. Utilitarele de verificare nu instalează macOS; lipsurile de reproducere și calificare sunt documentate explicit. Nu executa scripturi istorice asupra unui disc arbitrar și nu reutiliza EFI-ul altcuiva.

## Oameni și contribuții

<table>
<tr><td width="50%" valign="top"><h3><a href="https://github.com/lythka/hao-patcher">lythka — HAO original</a></h3>Proiectul original și fundația, inclusiv cercetarea FAT/exFAT utilizată în această etapă.</td><td valign="top"><h3><a href="https://github.com/StefanAlMare">StefanAlMare — Golden Gate</a></h3>Inițiator și proprietar: strategie, decizii și testare hardware fizică.</td></tr>
<tr><td valign="top"><h3>ChatGPT · OpenAI</h3>Coordonare AI de proiect, audit tehnic, documentare și arhitectură.</td><td valign="top"><h3>Claude · Anthropic</h3>Implementare și inginerie AI, cu asistența anterioară Codex (OpenAI).</td></tr>
</table>

**Fundații open-source:** [OpenCore](https://github.com/acidanthera/OpenCorePkg) · [OpenCore Legacy Patcher](https://github.com/dortania/OpenCore-Legacy-Patcher) · [macFUSE](https://github.com/macfuse/macfuse) · NTFS-3G · MacPorts · Swift Build.

**Cercetări independente:** KGP, Moon Tran / moony-agent, Henrique, Trung Kiên, Tarek Wasfy, JulioNectar, cook0001, laobamac și ceilalți contributori din [registrul cercetării](golden-gate/governance/EXTERNAL-RESEARCH.ro.md). Atribuirea separă munca originală, contribuțiile adoptate și referințele de cercetare; nu implică import de cod sau susținerea proiectului de către autor. Consultă [notificările și licențele](golden-gate/LEGAL.ro.md).

---
<div align="center">
<strong>Golden Gate — construit peste HAO, dezvoltat pentru a evolua.</strong><br/>
<sub>Cercetare experimentală independentă. Fără afiliere cu Apple. Nu distribuim software Apple proprietar, imagini de disc sau EFI personal.</sub>
</div>

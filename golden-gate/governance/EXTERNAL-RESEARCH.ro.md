# Golden Gate — HAO | Cercetare externă și credite

[English](EXTERNAL-RESEARCH.md) · [Arhitectură](ARCHITECTURE.ro.md) · [Guvernanță](README.ro.md)

**Checkpoint de analiză: 2026-11-30 · GG-ARCH-2.0.** Proiectele externe de mai jos sunt creditate pentru propriile dezvoltări și dovezi hardware raportate independent. Includerea nu înseamnă că am importat codul, că autorii susțin proiectul nostru sau că Golden Gate le-a reprodus independent rezultatele.

## KGP — HAO-X299

- [Repository la commitul analizat eb9a13c](https://github.com/kgp-macPro/HAO-X299/tree/eb9a13cc3c1e01afc16a7a65f1a788f1cf9f87b2) (2026-11-29); [proveniență](https://github.com/kgp-macPro/HAO-X299/blob/eb9a13cc3c1e01afc16a7a65f1a788f1cf9f87b2/docs/PROVENANCE.md).
- ASUS WS X299 Sage/10G, Core i9-7980XE, Radeon VII; Golden 26B131, donator Tahoe 25G342, fără root patch sets OCLP. Pornirea fizică și testele grafice, audio și de rețea sunt raportate de KGP. Asamblarea a folosit Intel Tahoe Recovery în QEMU/HVF; scrierea imaginii de disc nu dovedește installerul nostru direct pe destinație sau actualizările native.
- Candidați prioritari: verificarea proprietarului kext-urilor pregătite pentru linkarea KC pe Intel, corecțiile generice de căi/TMPDIR și inspecție Mach-O (compară întâi cu upstream actual), profil fără OCLP bazat pe capabilități, selecția driverelor Vega 20, testele Metal/OpenGL/OpenCL, citirea texturii destinație în RenderBox, compatibilitatea heap MPSGraph și testele APFS de regresie/rollback. Separă repararea cache-ului de iconuri al utilizatorului de rețeta permanentă de sistem.
- KGP atribuie explicit adaptările desktop originale GoldenGate-MBP91 și corecția hardlink-urilor comprimate lui StefanAlMare; păstrează atribuirea. Creditează KGP pentru dezvoltarea specifică X299 și validarea independentă, nu pentru paternitatea acelor corecții originale.
- Prag de licențiere: repository-ul analizat nu are licență generală la rădăcină; patch-ul sursă HAO păstrează notificările MIT upstream. Aceasta nu demonstrează o permisiune generală pentru toate fișierele X299 noi sau intrările terțe. Verifică fișierul exact și drepturile autorului; cere permisiune explicită dacă sunt ambigue. Nu copia binare Apple sau overlay-uri proprietare generate în repository.

## henriquejsza — Dell Vostro 3520 / Intel Iris Xe

- [Repository la commitul analizat 3b2e340](https://github.com/henriquejsza/hao-patcher/tree/3b2e3400f0b0d6f8a7d8a2c901b8da24bf4cfc4c) (2026-11-24); [note hardware](https://github.com/henriquejsza/hao-patcher/blob/3b2e3400f0b0d6f8a7d8a2c901b8da24bf4cfc4c/docs/vostro3520.md).
- Dell Vostro 3520 Alder Lake; pornire fizică Golden 26B131 și Iris Xe Metal 2 raportate, folosind VostroXe/NootedGreen și stiva grafică Tiger Lake; fără root patch sets OCLP legacy. Metadatele rețetei Intel Xe indică încă experimental/validated=false; nu confunda raportul hardware documentat cu certificarea integrală a rețetei.
- Candidați prioritari: căi canonice de montare și absența căilor gazdei în SystemKC, proprietarul volumului, validare fără CLT, separarea profilurilor grafice safe/accelerated și investigarea flickerului QuartzCore dirty-region. Păstrează soluția de driver condiționată de hardware; nu importa EFI, argumente de boot, binare terțe sau workaround-uri generale ca reparație globală.
- Prag de licențiere: MIT la rădăcina repository-ului; verifică notificările, contribuțiile și licențele/proveniența distincte pentru VostroXe, NootedGreen, HookCase și celelalte intrări înainte de a copia fișiere. Creditează autorul și autorii dependențelor aplicabile pentru contribuțiile lor concrete.

## 1–5 decembrie 2026 — completări datate ale cercetării

**Analizate drept referințe/inspirație tehnică, nu drept importuri confirmate de cod terț.** Intrările din noiembrie și condițiile de licențiere de mai sus rămân păstrate.

| Reper de analiză | Autor / referință exactă | Relevanță tehnică / admitere |
|---|---|---|
| 1 dec. | [Moon Tran — ABI rezultat Swift Optional](https://github.com/minhnhan-tran/macOS27-HacktinMac/commit/32edcb78a0a2a1e29163a898c8909879664824ac) | Reprezentarea Optional ARM64/x86_64 și frontiera rezultatului View.body; a orientat investigațiile Swift R10/RT4 independente. Fără presupunerea aceleiași cauze sau copiere fără drepturi. |
| 4 dec. | [Moon Tran — framebuffer/widgeturi](https://github.com/minhnhan-tran/macOS27-HacktinMac/commit/d1e894faccc3687804303c1cf977b72dde4f4d12), [continuare](https://github.com/minhnhan-tran/macOS27-HacktinMac/commit/e41c92757a9a80844951ffc85515275aefc3122c) | Dovezi de activare/randare specifice RX580, comparate cu traseul framebuffer comun propriu proiectului; fără import de binare AMD. |
| 2 dec. | [Trung Kiên — GoldenGateGlassBackport](https://github.com/trungkiengrxer/GoldenGateGlassBackport/tree/053d6dc4d435d8bfb7608a28fc5f5bae7b6b4fb7) | glass-harness reflect.swift, abicompare.swift, compare.swift; probe independente Metal/QuartzCore ABI și randare. Referință metodologică, instrumente MIT originale cu verificarea exactă a licenței/provenienței; material shader derivat Apple exclus. |
| 2–4 dec. | [Tarek Wasfy — metadata packs](https://github.com/tarekwasfy01/Intel-Hao-Xcode27---Xcode-27-on-Intel-MacOS-26/tree/a3d19adae41d6ef061a364fc27468a8bdb6d020a), [Xcode/XPC](https://github.com/tarekwasfy01/Intel-Hao-Xcode27---Xcode-27-on-Intel-MacOS-26/commit/d7c382df2d315d785ffe30bbcd694eee8c4d38e5) | Swift metadata packs, hao-embed, identitatea serviciilor XPC și toolchain. Candidat/referință; pentru import se verifică MIT/notificările upstream la fișierul exact și aprobarea proprietarului. Fără bypass general de securitate sau ABI. |
| 3–4 dec. | [JulioNectar — catalog XPS13Plus Iris Xe](https://github.com/JulioNectar/Hackintosh-XPS13Plus-IrisXe-Tahoe/blob/main/docs/CATALOG.md) | Layout descriptori Metal privați și rutare nativă compilator/plugin consultate pentru diagnostic. Commitul istoric exact nu este disponibil în handover; doar referință. Modificările driverului/securității nu sunt adoptate. |
| 5 dec. | [KGP — HAO-X299 555ffe7](https://github.com/kgp-macPro/HAO-X299/commit/555ffe724b5c8e1fdcd9ba657d7263d6b3fafcab), [raport](https://github.com/kgp-macPro/HAO-X299/blob/555ffe724b5c8e1fdcd9ba657d7263d6b3fafcab/docs/DECEMBER-5-BREAKTHROUGH.md) | Pe același build, Control Center a eșuat după update doar runtime, apoi a funcționat după interfețe/thunk-uri corespunzătoare (1.895 fișiere pe X299). Prioritate de diagnostic GG-CONTROLCENTER-R1/GG-I07, fără copierea setului X299. ASTC, Freeform value-borrow și AMD DestinationRead sunt referințe separate. Codul X299 nou necesită clarificarea drepturilor; raportul nu este reproducere locală. |

K1c a fost acceptată separat pe MacBookPro9,1; handoverul K1c nu identifică aceste referințe drept sursă de cod importată. Reparația originală nu se atribuie autorilor externi. Raportul X299 orientează investigația ulterioară Control Center.

**Creditare, 5 decembrie:** proprietar StefanAlMare; fundație HAO originală lythka și contributorii; dependențele OCLP/OpenCore originale păstrează [notificările lor](../../NOTICE.md). Coordonator AI de proiect: ChatGPT (OpenAI); inginer AI de implementare: Claude (Anthropic), din 4 decembrie 2026; asistență de implementare anterioară Codex (OpenAI). [Registru public al contributorilor](../../README.ro.md#autori-contributori-și-mulțumiri).

## Protocol de evaluare și admitere

1. Consemnează URL-ul sursă, commitul și data exacte, autorul, hardware/build și sfera dovezilor; distinge dezvoltarea originală de un fork și de munca noastră reutilizată extern.
2. Compară fișierele candidate cu HAO actual și upstream. Notează impactul așteptat asupra installer/update/repair, proprietarul, aplicabilitatea, dependențele, conflictele, corecțiile înlocuite, testele și rollback-ul.
3. Clasifică fiecare candidat: eligibil pentru analiză de import, permisiune necesară, implementare independentă pornind de la concluzii publice, doar referință sau respins. Creditarea nu înlocuiește permisiunea. Păstrează licențele/notificările de copyright exacte la importuri permise; nu ocoli restricțiile și nu copia surse nelicențiate.
4. Obține aprobarea proprietarului înainte de import; validează pe ținte izolate și păstrează referința funcțională. Păstrează intrările OCLP originale și EFI sub controlul utilizatorului. Consemnează commiturile, căile și creditele importului efectiv numai după integrare verificată.
5. Actualizează ambele limbi împreună. Nu credita o oglindă nemodificată drept contribuție hardware independentă.

**Stadiu (5 decembrie):** registrul documentează referințe consultate și atribuirea lor, fără import nou de cod extern confirmat prin acest checkpoint. Inventarul nu este exhaustiv.


## Completare de cercetare — 6 decembrie 2026

[KGP — Maps/RenderBox](https://github.com/kgp-macPro/HAO-X299/blob/3064cdb5db4db3638802d447a990e2459c81da04/docs/DECEMBER-6-MAPS-RENDERBOX.md): test diferențial fizic Radeon VII; activarea largă asociată regresiei Maps, restrângerea a recuperat Maps și a păstrat widgeturile. Referință pentru acoperirea și limitarea adaptorului comun, fără import sau afirmație de aplicabilitate HD4000/Kepler. [Intel Recovery/HVF](https://github.com/kgp-macPro/HAO-X299/blob/3064cdb5db4db3638802d447a990e2459c81da04/docs/INTEL-RECOVERY-VM.md): cercetare pentru testarea ulterioară GG-I03/I07; licențe și dependențe de verificat. Nu întrerupe R3.

## 7 decembrie 2026 — reconcilierea R3/R4

- **lythka** — [runtime e0422273](https://github.com/lythka/hao-runtime/commit/e0422273b6c78d35b065c903c2342cb3205b5286) și [patcher eb2beab7](https://github.com/lythka/hao-patcher/commit/eb2beab7d468c1d9b96c7e028fb09da503cbbec5); AOT v10 și optimizări JIT/Swift. R3 folosește baza publică; familia 3DB88B9F și binarul pin 980aaf25 nu sunt importate; echivalența reviziilor neconfirmată.
- **lythka** — [windowserver-filter r12](https://github.com/lythka/hao-patcher/commit/280ce6e229f9a879c142099957fdda64185f0620), referință backdrop/vibrancy și contract display; fără relaxarea protecțiilor sau import automat. **Henrique** — [Iris Xe / dirty-region](https://github.com/henriquejsza/hao-patcher/blob/3b2e3400f0b0d6f8a7d8a2c901b8da24bf4cfc4c/docs/vostro3520.md), pistă, nu reparație demonstrată pe Kepler.
- **Moon Tran / moony-agent** — [CPS 7f04ad49](https://github.com/minhnhan-tran/macOS27-HacktinMac/commit/7f04ad493c66f5f1706bd2108fa9108a7a7882b9), confirmare independentă a familiei Boolean; R3 are propria soluție prin definiții, nu import. [NTFS #20](https://github.com/minhnhan-tran/macOS27-HacktinMac/issues/20#issuecomment-7483339415), confirmare suplimentară a precedentului A/B, nu montare reparată. [0.6.4 recipe closure](https://github.com/minhnhan-tran/macOS27-HacktinMac/commit/7efe6110f3df3e69733510664cc8331689c7c0d6), lecție de împachetare. Nu importăm editarea Info.plist Apple. **lythka** [FAT/exFAT/EFI beda9a71](https://github.com/lythka/hao-patcher/commit/beda9a71bd51ea975a1140849d8ccfe197576dae), candidat upstream de calificat local.
- **KGP** — [experimental.4](https://github.com/kgp-macPro/HAO-X299/blob/83664509b88593689ed39ce86ff67d0bd145705d/docs/EXPERIMENTAL-4-PROGRESS.md), Radeon VII: widgeturi, icoane dinamice, Weather/Maps/CC/Freeform; flicker rezidual. Referință, fără import sau afirmație universală. **steelbrain** — [semantica Memoryless](https://github.com/steelbrain/metal2vulkan/commit/3cd6c95f933e9cb4c33d245f86e05de77a892d24), referință GPL/LGPL, fără copiere; nu transforma automat erorile Metal în succes.

Înainte de delegarea unei probleme noi: reconciliază toate cele trei monitorizări, istoricul propriu, soluțiile externe și starea transmiterii; documentează golurile de acces. Contribuțiile de mai sus nu sunt reparații locale validate dacă nu sunt susținute de bonul R3.

## 8 decembrie 2026 — contribuții și dependențe relevante R4

- [lythka / HAO](https://github.com/lythka/hao-patcher/commit/eb2beab7d468c1d9b96c7e028fb09da503cbbec5): rețeta montării FAT/exFAT prin drivere native; fișierele MIT și notificarea sunt incluse în [exportul R4](../build-e/r4-source/README.ro.md). Montarea NTFS nativă este o problemă separată.
- [KGP / Codex, X299](https://github.com/kgp-macPro/HAO-X299/commit/707a645008b4be8bad95762cf88c30e96075bd4e): rezultate externe Xcode/SwiftPM și serviciul nativ Intel Swift Build. Referință de cercetare, fără import direct de cod cu drepturi neclarificate. Păstrăm LTO și Universal 2 demonstrate local.
- [Moon Tran](https://github.com/minhnhan-tran/macOS27-HacktinMac/commit/0c36bf1dfc38c440fb4860a331e683a08d69bd46): ordinea rețetelor pe profiluri diferite, utilă pentru testele installerului; fără preluarea patch-urilor Apple.
- [macFUSE](https://github.com/macfuse/macfuse) 5.5.0 și [NTFS-3G prin MacPorts](https://ports.macports.org/port/ntfs-3g/): dependențe terțe, nu cod propriu Golden Gate. Injecția EFI controlată de proprietar și integrarea montării BOOTCAMP sunt raportate fizic; nu repară generic AuxKC x86_64. Fără redistribuirea binarelor și EFI personal.

Toate validările externe rămân distincte de rezultatele locale R4.

## 9 decembrie — direcții pentru următoarea calificare

[OpenUSD — inițializarea Darwin](https://github.com/PixarAnimationStudios/OpenUSD/blob/9b0c13b2efa6233c8a4a4af411833628c5435bde/pxr/base/arch/attributes.cpp): referință de cercetare USDZ, nu import sau reparație fizică. [Moon Tran — stivă guest](https://github.com/minhnhan-tran/macOS27-HacktinMac/commit/77f71d5494c0ee765e6aec5d106c88fb1238c5fa) și [Reims — martor arhitectură](https://github.com/steelbrain/reims-vgpu/commit/cba8614710103a4bdff4e81647c05630126949f7): referințe de diagnostic, fără import automat. Core 2 reutilizează lecțiile MBP9,1, cu calificare separată. [Cercetare R6E](../build-e/r6e-source/RESEARCH.ro.md) · [Core 2](../core2/README.ro.md).

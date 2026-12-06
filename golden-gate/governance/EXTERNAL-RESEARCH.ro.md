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

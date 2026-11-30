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

## Protocol de evaluare și admitere

1. Consemnează URL-ul sursă, commitul și data exacte, autorul, hardware/build și sfera dovezilor; distinge dezvoltarea originală de un fork și de munca noastră reutilizată extern.
2. Compară fișierele candidate cu HAO actual și upstream. Notează impactul așteptat asupra installer/update/repair, proprietarul, aplicabilitatea, dependențele, conflictele, corecțiile înlocuite, testele și rollback-ul.
3. Clasifică fiecare candidat: eligibil pentru analiză de import, permisiune necesară, implementare independentă pornind de la concluzii publice, doar referință sau respins. Creditarea nu înlocuiește permisiunea. Păstrează licențele/notificările de copyright exacte la importuri permise; nu ocoli restricțiile și nu copia surse nelicențiate.
4. Obține aprobarea proprietarului înainte de import; validează pe ținte izolate și păstrează referința funcțională. Păstrează intrările OCLP originale și EFI sub controlul utilizatorului. Consemnează commiturile, căile și creditele importului efectiv numai după integrare verificată.
5. Actualizează ambele limbi împreună. Nu credita o oglindă nemodificată drept contribuție hardware independentă.

**Stadiu:** doar referințe de cercetare; niciun cod extern importat prin acest checkpoint. Cei doi candidați nu constituie un inventar exhaustiv al proiectelor HAO externe.

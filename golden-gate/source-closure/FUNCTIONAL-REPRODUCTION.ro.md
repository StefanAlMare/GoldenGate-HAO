# Verificare și reproducere pe funcții

[Installer E2 · De la USB virtual la desktop](../installer/e2-source/STATUS.ro.md) · [Compilare, testare și revenire](../installer/e2-source/BUILD.ro.md) · [Cronologie](../installer/CHRONOLOGY.ro.md) · [Dovezi](../installer/e2-source/EVIDENCE.json)

Exclusiv VM. Au fost necesare OpenCore separat și o repornire. Eliberarea dispozitivelor a eșuat la două verificări simulate de siguranță.

[MBP9,1 S24 · SATA intern](../build-e/s23-source/README.ro.md) · [Compilare, integrare, verificare și revenire](../build-e/s23-source/BUILD.ro.md)

S24 · Sursa L17 a fost reprodusă. Biblioteca Wi-Fi x86_64 coincide octet cu octet. SDK 26.5 nu poate compila întregul L17, iar r5k compilat local diferă de exemplarul raportat.

[S19 · istoric](../build-e/s19-source/STATUS.ro.md) · [Core2 R11](../core2/r11-source/STATUS.ro.md) · [Installer R4.1-D/R3](../installer/r4.1-d-vm/STATUS.ro.md)

[English](FUNCTIONAL-REPRODUCTION.md) · [Baze actuale](ACTIVE-BASELINES.ro.md)

Folosește modelul și build-ul Golden testate. Verifică hash-urile și consemnează o referință System/Data/Preboot recuperabilă. Compilarea, tranzacția și proba fizică au domenii separate pentru fiecare platformă.

| Funcție | Sursă, patch și compilare | Instalare, probă și revenire |
| --- | --- | --- |
| MBP9,1 Kepler / AIR-I16 / Vreme | [Intrări](../build-e/s10-source/BUILD-INPUTS.json) · [Tutorial](../build-e/s10-source/BUILD.ro.md) | K1h, K1m și K1n coincid cu SDK 26.5. Revenirea fizică S10→S9 și citirea Data rămân deschise. [Dovadă](../build-e/s10-source/INSTALLED-MANIFEST.json) · [Stare](../build-e/s10-source/STATUS.ro.md) |
| MBP9,1 meniuri Finder și Network | [Intrări](../build-e/s9-source/src/MenuGuard.m) · [Tutorial](../build-e/s10-source/BUILD.ro.md) | MenuGuard este în K1m/K1n. O intervenție și zero acțiuni eșuate în fiecare fereastră S9/S10. Descoperirea Finder Network are probă separată. [Dovadă](../build-e/s9-source/evidence/POST-BOOT.json) · [Stare](../build-e/s8-source/STATUS.ro.md) |
| MBP9,1 AirDrop | [Intrări](../build-e/s10-source/INSTALLED-MANIFEST.json) · [Tutorial](../build-e/s10-source/BUILD.ro.md) | Trimite un fișier sintetic în fiecare sens și verifică SHA-256 la receptoare. S9 și S10 au trecut. Dublura și regresiile după revenire rămân deschise. [Dovadă](../build-e/s10-source/evidence/ISS-068-FOLLOWUP.json) · [Stare](../build-e/s10-source/STATUS.ro.md) |
| MBP9,1 cameră, stocare, wireless, desktop și pornire | [Intrări](../build-e/s10-source/REGISTRY.json) · [Tutorial](../build-e/s8-source/STATUS.ro.md) | Probele CMIO/LED, stocare și pornire păstrează domeniul consemnat. Probele extinse cer imagine, montare/demontare și restart/pornire la rece pe configurația actuală. Intrările de la furnizor și revenirea sunt incomplete. [Dovadă](../build-e/s10-source/INSTALLED-MANIFEST.json) · [Stare](../hardware-profiles/apple/MacBookPro9,1.ro.md) |
| MBP9,1 runtime, identitate, Găsire, log stream | [Intrări](../build-e/s9-source/src/native_bundle_identity-r5i.gg.c) · [Tutorial](../build-e/s9-source/BUILD.ro.md) | L6/r5i sunt componentele asociate. Producătorul r5i compilează cu SDK 26.5. Binarul identic și Găsire rămân deschise. S11/L8 a eșuat și rămâne neinstalat. Dezactivarea modelmanagerd este operațională. [Dovadă](../build-e/s9-source/artifacts/SHA256SUMS.txt) · [Stare](../build-e/s10-source/STATUS.ro.md) |
| Core 2 runtime, Swift, AOT și toolchain | [Intrări](../core2/r6h-source/src/C2-L6-over-C2-L1.patch) · [Tutorial](../core2/r6h-source/BUILD.ro.md) | Pinul upstream, seriile Penryn și C2-L1, SDK 26.5 și shim-ul reproduc arborele sursă și o compilare semnată. Codul și datele C2-L6 coincid. Metadatele de depanare și digestul integral diferă. Revenirea fizică rămâne deschisă. [Dovadă](../core2/r6h-source/READBACK.json) · [Stare](../core2/r6h-source/STATUS.ro.md) |
| Core 2 grafică și Vreme | [Intrări](../core2/r6h-source/KEPLER-INPUTS.json) · [Tutorial](../core2/r6h-source/BUILD.ro.md) | K1k identic. Citire live și dale ale hărții Vreme observate. Vremea dinamică, Găsire și revenirea fizică rămân deschise. [Dovadă](../core2/r6h-source/artifacts/SHA256SUMS.txt) · [Stare](../core2/r6h-source/STATUS.ro.md) |
| Core 2 cameră, AirDrop, USB, Ethernet și Wi-Fi | [Intrări](../hardware-profiles/hackintosh/ASUS-P5Q-Q9300-GTX780Ti.ro.md) · [Tutorial](../core2/INSTALLATION-LAYOUT.ro.md) | Se păstrează domeniul probelor USB 2 și de conectivitate. USB 1.1 și R-DINAMIC-1 au bonuri de aplicare. Imaginea camerei, AirDrop, USB 1.1 funcțional, harta completă și revenirea rămân deschise. EFI și implementarea SimpleBCM sunt restricționate. [Dovadă](../core2/r6h-source/READBACK.json) · [Stare](../core2/r6h-source/STATUS.ro.md) |
| Install, Update și Repair | [Intrări](SOURCE-CLOSURE.json) · [Tutorial](../installer/README.ro.md) | Actualizarea HAO, upgrade-ul macOS manual și OTA nativ au stări separate. Mai trebuie proveniența stub-identities, trusted-cdhashes și install.json, intrări eligibile de la furnizor și bonuri de revenire fizică. [Dovadă](../hardware-profiles/CATALOG.json) · [Stare](ACTIVE-BASELINES.ro.md) |

Componentele Apple, EFI, logurile private, identificatorii de cont și dispozitiv și localizarea reală sunt excluse. Nu a fost identificată o arhivă Claude completă după S10. Arhiva Delta S9 și registrul său canonic rămân lipsă, deși bonul a fost recuperat separat.

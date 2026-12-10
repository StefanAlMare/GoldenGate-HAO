# Build E / R4 — checkpoint fizic, 8 decembrie 2026

[Construire pas cu pas](r4-source/BUILD.ro.md) — surse, cerințe, comenzi, rezultate și limite.


[English](CHECKPOINT-20261208-R4.md) · [Build E](README.ro.md) · [Surse și dovezi R4](r4-source/README.ro.md) · [Registrul problemelor](../governance/ISSUES.ro.md)

**MacBookPro9,1, 15 inchi Mid 2012 · Intel i7-3615QM · HD 4000 și GT 650M / GMUX · macOS 27.2.1 (26B131).** Prefixul snapshotului pornit `0EAC206B`; referințe de recuperare păstrate `3E52E2F0`, `90FEAB55`, `BE08ECE5`. HAO upstream `e0422273` cu seria originală de patch-uri R3 și modulele reconciliate. Nu pretindem un sigiliu Apple stock.

## Dovezi fizice și tranzacționale

| Domeniu | Rezultat consemnat și limită | Dovadă |
|---|---|---|
| A doua pornire R3 | 28 PASS / 0 FAIL / 2 INFO, WeatherMenu la cerere verificat; 958 AOT v10 păstrate | [Bon](r4-source/evidence/Dupa-R3-scurt-20261207-190601.txt) |
| Preflight și aplicare R4 | PASS, aplicare autorizată de proprietar 00:48–00:51; două biblioteci HAO System, definițiile și chitanța Data; fără scriere EFI | [Preflight](r4-source/evidence/Snap-R4--preflight-20261208-004356.txt) · [Aplicare](r4-source/evidence/Snap-R4--apply-20261208-004832.txt) |
| Prima pornire R4 | 60 PASS / 3 FAIL / 7 INFO / 5 NOT_VERIFIED în bonul complet. Corecția explică instrumentarea și detecția FAT; schimbarea stratului Vremea este o eroare funcțională reală, preexistentă. | [Bon complet](r4-source/evidence/Dupa-R4-complet-20261208-010057.txt) · [Corecție](r4-source/evidence/Dupa-R4-complet-20261208-010057-CORECTIE.txt) |
| A doua pornire R4 | 36 PASS / 0 FAIL / 1 INFO / 4 NOT_VERIFIED, probă de persistență mai restrânsă; snapshot corect, fără crash WindowServer/loginwindow în intervalul măsurat | [A doua pornire](r4-source/evidence/Dupa-R4-scurt-20261208-021247.txt) |
| Transparențe NVIDIA | Proprietarul observă 80 s fără pâlpâire pe harta Vremii și monitor extern direct stabil. 0/59 diferențe temporale; 3.000 și 10.000 operații coerente pe modulul instalat; dezactivarea reproduce defectul. 2.000 cicluri lifetime, 1.773 adrese refolosite, zero marcaje moștenite. Intel 0 conversii. Comparația statică Intel/NVIDIA nu este identică pixel cu pixel (211.098/1.872.000 diferiți, abatere maximă 3). | [Probe binare instalate](r4-source/evidence/Raport-R4-NV-Dupa-20261208-013149.txt) · [Sursă BUFCOH](r4-source/source/graphics/K1f-bc/BufCoherence.m) |
| Garda texturilor | Prima incompatibilitate de texturi Vremea remediată. Trecerile Private 14/14; un pipeline intern GeForce eșuează independent fără adaptorul ABI activ. Schimbarea stratului încă eșuează la incompatibilitatea depth/stencil. | [Garda texturilor](r4-source/source/graphics/K1f-tg/TexGuard.m) · [P13b](r4-source/evidence/Raport-R4-K1f-tg-P13b-20261207-183739.txt) · [Probe instalate](r4-source/evidence/Raport-R4-NV-Dupa-20261208-013149.txt) |
| Orientare | FN și Control Center 10/10 vizual, pictograme corecte, 0/900 citiri ABI murdare; Dock 16/16 fără erori | [A doua pornire](r4-source/evidence/Dupa-R4-scurt-20261208-021247.txt) · [Definiții v4](r4-source/source/definitions/26B131-4.haodefs) |
| Xcode Command-B | Serviciu nativ x86_64 selectat prin adaptarea Data; Build Succeeded în 140,1 s, trei avertismente neblocante. SwiftPM, mediul GUI complet și serviciul tradus rămân distincte. | [Bon lansator](r4-source/evidence/Xcode-SWBENV-Offline-R1-aplicare-20261208-002639.txt) · [Acceptanță](r4-source/evidence/Dupa-R4-complet-20261208-010057.txt) · [Referință integrare](r4-source/historical/scripts/GG-XCODE-SWBENV-Offline-R1.command.txt) |
| Stocare | FAT32/exFAT scriere/citire pe imagini; EFI intern montat și volum Backup exFAT montat în probe fizice anterioare (9 PASS / 1 FAIL RAM disk). NTFS BOOTCAMP citire-scriere după dezactivarea hibernării, conservat în R4. Stick FAT și montare EFI în sesiunea R4 neverificate; USB NTFS hot-plug/Eject deschise. | [Bon FAT/exFAT](r4-source/evidence/F-R1--verifica-20261207-204338.txt) · [Probă macFUSE](r4-source/evidence/NTFS-MF-P1-20261207-205921.txt) · [Acceptanță R4](r4-source/evidence/Dupa-R4-complet-20261208-010057.txt) |
| Apeluri și cameră | Telefonia obișnuită prin iPhone funcționează conform proprietarului; exportul nu conține jurnal brut de apel. FaceTime video limitat de traseul HEVC actual, nu de o cerință universală a codec-ului. Previzualizare fără reset ecran; crash CMIO independent și indicator verde până la restart acceptate ca limitări. | [Proba cameră](r4-source/evidence/Dupa-R4-complet-20261208-010057.txt) · [Extras diagnostic HEVC](r4-source/evidence/research/R20-20261207-205615-excerpt.txt) |
| AirDrop / sharingd | Transferul încă eșuează; diagnostic ABI Optional pentru rezultate native generice în lucru, fără reparație instalată. | [Extras diagnostic](r4-source/evidence/research/AIRDROP-R2-20261207-212932-excerpt.txt) |

## Componente protejate și diferența activă

| Artefact | Prefix SHA-256 raportat | Stare |
|---|---|---|
| `libGGKeplerFramebuffer.dylib` | `57b07924` | K1e + TEXGUARD + BUFCOH |
| `libGGMetalABIIngress.dylib` | `c79544cf` | WSG r2 + BUFCOH comun |
| `26B131-4.haodefs` | `577094c7` | Orientare prin rezultat îngust; v3 păstrată |
| `libhao.dylib` / identity | `d8a7b8c5` / `0c8c395f` | Reutilizate din R3 |
| AOT v10 | 958 fișiere | Reutilizate fără regenerare |

Rapoartele pre/post acoperă cele 157 de fișiere OCLP/PSP inventariate și amprenta EFI. Inventarul Cryptex compară SHA-256 pentru 16 fișiere, doar metadate pentru cele două imagini OS mari; nu pretindem identitate criptografică a acestor două imagini. Nicio schimbare autorizată a fișierelor originale Apple/OCLP/PSP, EFI sau Cryptex în R4. Lucrările de stocare/EFI aprobate anterior sunt distincte de tranzacție. Recuperarea este păstrată, nu exersată integral. [Inventarul surselor](r4-source/SOURCE-INVENTORY.json) consemnează SHA-256 original și al copiei publice.

## Domeniu și pas următor

Auditul Installer acceptă R4 în domeniile demonstrate; nu este suport universal, installer finalizat, OTA lansat sau certificarea tuturor serviciilor. Registrul local al executorului: 45 probleme, 19 intervenții Golden Gate active; numărători distincte de registrul canonic și familiile publice. Exportul nu este instalabil direct. Sursa exactă a lowerer-ului, preimaginea sursă a daemonului NTFS instalat, generatorul și dependențele Swift Build complete rămân lipsuri.

Reparația depth/stencil din Vremea și actualizarea providerului arhivelor Safari sunt **candidați neinstalați**, cu teste și recuperare Cryptex separate; AirDrop rămâne deschis. Rezervele Installer 2,3,6,7,8 rămân; detecția APFS este adresată pe grupul unic testat, nu calificată într-un container partajat. Hub HDMI, admiterea ABI NVIDIA independentă, reconectarea Wi-Fi, CMIO și încărcarea generală a kexturilor terțe au domenii separate. Fără curățarea datelor istorice de recuperare fără aprobare.

[Arhitectură](../governance/ARCHITECTURE.ro.md) · [Foaie de parcurs](../governance/ROADMAP.ro.md) · [Profil hardware](../hardware-profiles/apple/MacBookPro9,1.ro.md).

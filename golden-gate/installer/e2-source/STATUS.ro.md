# Installer E2 — de la USB virtual la desktop

[English](STATUS.md) · [Compilare și revenire](BUILD.ro.md) · [Dovezi](EVIDENCE.json) · [Cronologie](../CHRONOLOGY.ro.md)

**19 decembrie 2026 · exclusiv VM.** Utilizatorul a instalat macOS 27.2.1 (26B131) pe un disc virtual gol, din butonul Golden Gate din Recovery. Pornirea sistemului instalat a cerut un mediu OpenCore separat. Configurarea s-a blocat și a necesitat repornire. **Nu folosiți această versiune pe disc.** Testul de siguranță descris mai jos eșuează.

## Ce a văzut utilizatorul în E7 run-13

| Pas | Rezultat consemnat |
|---|---|
| 1. Pornire | OpenCore de pe USB-ul virtual a deschis Recovery de pe mediu. Utilizatorul a ales Golden Gate și un disc virtual întreg, gol. Această rută folosește tot discul. |
| 2. Instalare | Versiunea locală nesemnată alpha.914 a anunțat finalizarea la 18:14. USB-ul avea prioritate la pornire, așa că VM-ul a revenit la alegerea limbii. |
| 3. Prima pornire | După scoaterea mediului de instalare, firmware-ul a deschis o consolă. Partiția ESP a țintei era goală. Un mediu virtual OpenCore separat a pornit sistemul instalat. Asistentul de configurare a apărut la 18:27. |
| 4. Configurare | Ecranul Liquid Glass a rămas blocat aproximativ între 18:47 și 20:36. După repornirea manuală, autentificarea a apărut în circa 2 min 20 s. Utilizatorul a ajuns la desktop în jurul orei 20:40. |
| 5. Recuperare | Utilizatorul a pornit Recovery original Tahoe 26.7.3 de pe discul instalat și a revenit la autentificare până la 20:47. **Reinstall de acolo instalează Tahoe.** Butonul Golden Gate se află pe mediul de instalare. |

Aceste observații provin din raportul probei. La publicare am recalculat la sursă amprentele imaginii păstrate de 64.000.000.000 B, ale celor patru fișiere ale versiunii și ale trei componente împachetate. Imaginea corespunde amprentei `014891230e7cb4d91ea28a4d3df0484a94bf167834982718a6b69878b2c0292d`. Raportul păstrat pentru release-test indică ieșirea 0 în 1.812 secunde. Nu am pornit, montat sau recreat imaginea.

## Care surse corespund probei?

[R4.1](../r4.1-source/STATUS.ro.md) a verificat contractele din surse. [D](../r4.1-d-vm/STATUS.ro.md) a pregătit sistemul cu `build-image` pe gazdă și a încheiat operația în Recovery. E2 a demonstrat instalarea de pe mediul virtual. Manifestul indică versiunea de lucru `e307214a`, exportată ca `e6de45d6`, la poziția 167. Aplicația din pachet provine din etapa anterioară `34f94514`. Următorul commit `03f5ec98` adaugă afișarea progresului ISS-126. Arborele său și arborele public redactat au nevoie de calificări proprii.

Profilul VM a fost generic. Nu există aici calificare pentru USB fizic, MBP9,1, Core 2, partiție, APFSVolumeTarget, Update, Upgrade, OTA sau Recovery Golden independent. Lista istorică de intrări MBP și S23 nu stabilesc ținta. S24 rămâne referința separată pe SATA intern. S25 și r2 sunt în afara acestui lot.

## Opriri obligatorii și probe necesare

Identificatorii de mai jos aparțin registrului `GG-INST-ISS-`. [Registru structurat](EVIDENCE.json) · [Ordinea surselor](ORDER.json).

| ID | Constatare și verificare următoare |
|---|---|
| 027, 042 | Comparația anterioară a vizat două construcții alpha.906. Se repetă pe versiunea următoare. D a folosit un Boot KC intermediar privat. Generați KC și legăturile sale din fiecare candidat. |
| 107 | Patch-ul 0077 creează și reconfirmă planul hardware. Instalarea cere acordul pentru tranzacție, dar nu impune acel plan reconfirmat. Legați amprenta planului înaintea scrierii și refuzați orice neconcordanță. |
| 118 | Raportul corectat confirmă demontarea volumelor reale System, Data și Preboot pe 18 decembrie. Cauza timeout-urilor USB ulterioare rămâne separată. Utilitarul privat verifică imaginea înregistrată față de asocierea curentă. Au trecut opt simulări în memorie. Registrul persistent singur nu dovedește apartenența la rularea curentă. |
| 118 · siguranță | După substituirea simulată, `disk/scratch.Close` din E2 a cerut demontarea și detașarea. A cerut detașare și după o nepotrivire inițială de identitate. Ambele [teste negative](tests/ownership_test.go) au eșuat. Reverificați imaginea, dispozitivul, montarea și rularea înainte de fiecare operație de eliberare. Orice ambiguitate trebuie să producă **zero** cereri. |
| 121, 123 | Pragul de 64 MiB permite omiterea recitirii pe baza manifestului și a metadatelor. Starea mediului cere în continuare o citire completă. Există numai ținte generică și MBP9,2. Profilul MBP9,1 cu două GPU și GMUX cere validare. |
| 125, 126 | După căderea `ditto`, reluarea este permisă doar pentru destinații noi. Suprapunerile se opresc la eroare. Testul cu eroare injectată a trecut. Afișarea progresului după crearea imaginii este ulterioară versiunii .914. |
| 127–129 | Explicați la final ordinea de pornire, OpenCore separat și ESP-ul gol. Demonstrați recuperarea Golden independentă. |
| 130–132 | Rămân de explicat cererea de permisiune pentru widgeturi și parola contului de configurare, lansările refuzate, blocajul configurării și o tastă ignorată în selector. Testați separat focalizarea ferestrei. O cauză comună nu este dovedită. |

Patch-urile 0102, 0103, 0105 și 0108 pregătesc și folosesc cryptex-urile OS și App. Producerea cache-ului comun Golden Gate pe Creator rămâne nedemonstrată. Lipsesc producătorul, intrările autorizate și comparația cu S4 pe 26B131. Fiecare versiune ulterioară necesită probe proprii pentru imagine, pornire, recuperare și revenire.

## Dependențe originale

| OCLP | PatcherSupportPkg |
|---|---|
| [b36abba1 · b36abba1](https://github.com/dortania/OpenCore-Legacy-Patcher/blob/b36abba19ce8494ae0e3e036df23b960ed61e56c/opencore_legacy_patcher/constants.py) | [2.0.9](https://github.com/dortania/PatcherSupportPkg/releases/tag/2.0.9) |
| [410815b2 · 410815b2](https://github.com/dortania/OpenCore-Legacy-Patcher/blob/410815b2efe6a3301652bc8b741b60dd5e09f387/opencore_legacy_patcher/constants.py) | [2.0.10](https://github.com/dortania/PatcherSupportPkg/releases/tag/2.0.10) |
| [3.0.0-rc.5 · e2107e05](https://github.com/dortania/OpenCore-Legacy-Patcher/blob/e2107e05d9ce574e9ac3fd8b223e20a2edb7ba53/opencore_legacy_patcher/constants.py) | [2.0.5](https://github.com/dortania/PatcherSupportPkg/releases/tag/2.0.5) |

Tabelul urmează fișierul oficial `constants.py` din fiecare revizie. [Documentația integrării HAO](https://github.com/lythka/hao/blob/63b057bdd84307c0dba9582d0945977cafe4d1f2/release/host-tools/oclp-integration/README.md) identifică `fd83bda09` din manifestul .914 drept integrare derivată din `e2107e05` cu `target.patch`. Acest document nu certifică o pereche OCLP/PSP originală în VM. Păstrați originalele intacte și cereți înainte de promovare selecția verificată independent și dovada construcției.

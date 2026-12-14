# Core 2 R9 · compilare, integrare și revenire

Acest contract păstrează checkpointul R9. [Contractul curent R348 de compilare și revenire](../r10-source/BUILD.ro.md).

[English](BUILD.md) · [Stare](STATUS.ro.md) · [Dovezi și digesturi rezultate](EVIDENCE.json) · [Identitatea fiecărui fișier](INTAKE.json)

## Identitate și pregătire

Rezolvă fiecare cale și verifică SHA-256 prin `INTAKE.json`. `SOURCE_EXACT` păstrează octeții arhivați. `SOURCE_REDACTED` elimină identificatorii locali de cont, rețea sau sistem. UUID-urile din sursele redactate sunt valori sintetice de test. Păstrează aceleași valori în toate fișierele simulatorului. Pentru o construcție autorizată, obține valorile reale prin operator și generează manifestul noului kit. Arborele public exclude configurația locală, rapoartele brute, pachetul privat, componentele Apple/OCLP/PSP și EFI.

| Intrare | Obținere și verificare |
| --- | --- |
| Golden E0 și donori | Obține referința E0 Core 2 autorizată și sursele Apple pentru Golden `26B131` și Tahoe `25G342`. KDK Tahoe are SHA-256 declarat `219f27c7e039b6ab3426496e0d5852d55a31d00b3d3984d855cba04377c5dba0`. Aplică digesturile de sursă și artefact din constructorii C2N. [Descărcări Apple Developer](https://developer.apple.com/download/all/) |
| OCLP / PSP | Folosește sursa OCLP și release-ul oficial PSP **2.0.9**, SHA-256 declarat `daf61d26539b074c8e0478b564b964eca76d580f685ec0bb5e14ed6ed1b28897`, cu harta Kepler de 17 intrări (Metal 3802 Common, Monterey OpenCL, NVIDIA Kepler). Constructorul consemnează o semnătură personalizată pe intrarea PSP. Release-ul public este referința furnizorului, iar octeții lui trebuie comparați separat. Identitatea exactă a pachetului OCLP folosit de traseul R9 rămâne de legat. [Sursa OCLP](https://github.com/dortania/OpenCore-Legacy-Patcher) · [PSP 2.0.9](https://github.com/dortania/PatcherSupportPkg/releases/tag/2.0.9) |
| Lowerer și baze HAO | Reutilizează [reproducerea exactă acceptată](../../source-closure/recovery-20261211-mbp91-r1-delta/lowerer/MACOS-REPLAY.json) și HAO fixat prin [utilitarul existent](../../../tools/upstream/prepare.py). Constructorul C2N-02 consemnează calea SDK 26.5 și selecția compilatorului. Confirmă identitățile compilatorului și linkerului înaintea comparării rezultatelor binare. |
| Bash simulator | Bash GNU 3.2 cu patch-urile 001–039 produce 3.2.39. Comparația istorică a folosit și Bash 5, fără nivel de patch consemnat în sumarul comun. [Surse GNU](https://ftp.gnu.org/gnu/bash/) · [Patch-uri Bash 3.2](https://ftp.gnu.org/gnu/bash/bash-3.2-patches/) |

## Secvența de compilare și verificare

1. C2N-01 construiește C2N-A pe o copie E0. Verifică harta Kepler și identitatea colecției System. C2N-02 construiește variantele NVIDIA și verifică digesturile surselor lowerer, ingress și Kepler, exporturile, dependențele și setul de instrucțiuni Penryn. C2N-03 asamblează C2N-B și verifică lista permisă de modificări și digesturile imaginii și Cryptex.
2. C2N-04 califică kitul C2N-B pe un disc virtual de unică folosință. Verifică integritatea sursei și kitului, destinația, conservarea partițiilor vecine, revenirea octet cu octet și recuperarea dintr-un exemplar independent verificat. Derogarea fizică istorică se aplică numai PROBA-174.
3. C2N-06 construiește R2 peste C2N-B. Verifică baza K1n și ingress N exacte, cele nouă unități de interfață, N2/K1nb, cele trei schimbări aprobate în Cryptex și cele 21 de intrări ale kitului. Confirmă că AWDL este dezactivat în lista de instalare. Folosește digesturile din [constructorul R2](sources/c2n/07-trecerea-R2/GG-C2N-06-CONSTRUIRE.command).
4. Refă structura surselor într-un spațiu nou cu `python3 golden-gate/core2/r9-source/prepare-sources.py DIRECTOR_NOU`. Comanda verifică digesturile publice și scrie numai surse. Verifică dependențele simulatoarelor B și R2. Folosește medii Linux izolate de unică folosință. Simulatoarele istorice resetează directoare temporare fixe, iar R2 folosește unelte GNU. Intrarea suitei este `c2n/07-trecerea-R2/simulare/test6.sh`, cu interpretul selectat prin `GG_BASH`. Rezultatul istoric 29/29 se referă la suita originală, iar rularea copiei publice rămâne deschisă.

## Recuperare

Revenirea virtuală C2N-B reface partiția anterioară din imaginea independentă verificată. Revenirea R2 restaurează Cryptex C2N-B, originalele System și Data și starea Preboot conform contractului tranzacției. Recuperarea fizică necesită o copie restaurabilă independent a stării pre-R2 și valorile destinației autorizate de proprietar. Repetă pe imagine de unică folosință și compară inventarele System/Data/Preboot după restaurare înaintea oricărei execuții fizice. Copiile originale rămân la proprietar. Revenirea fizică este neverificată. Arborele public singur nu reproduce imaginea instalată privată integral și nu califică instalatorul universal.

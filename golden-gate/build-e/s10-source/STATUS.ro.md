# Starea tehnică S10 pentru MacBookPro9,1

[English](STATUS.md) · [Compilare, verificare și folosire](BUILD.ro.md) · [Matricea dovezilor](CLAIM-EVIDENCE.json) · [Manifestul instalat](INSTALLED-MANIFEST.json) · [Registrul rețetelor](REGISTRY.json) · [Profilul hardware](HARDWARE-PROFILE.json)

Bonul original după pornirea din 11 decembrie consemnează **68 PASS / 0 FAIL / 0 NOT_VERIFIED** pentru **S10 84C69357**, Golden 27.2.1 / 26B131, cu **K1n `a9e66d03`**, **L6 `1758a308`** și **r5i `68cacc08`**. Acceptanța acoperă MacBookPro9,1 și intervalul consemnat în bon.

| Problemă sau funcție | Rezultat S10 | Ce rămâne |
| --- | --- | --- |
| AIR-I16 · GG-ISS-069 | GT 650M: 41 procese armate, 6 funcții legalizate, 0 refuzuri. | K1n recompilat cu SHA-256 identic. |
| Meniurile Finder · GG-ISS-070 | O intervenție MenuGuard și zero eșecuri ale acțiunilor din meniu în intervalul S10. | Calificarea regresiilor în afara probei rămâne deschisă. |
| Transferuri AirDrop | Ambele sensuri au trecut cu SHA-256 concordant la destinație. | Dublura de descoperire este urmărită separat. |
| Dublură AirDrop · GG-ISS-068 | Proba ulterioară a măsurat 2 → 2 → 1 → 2 la trecerile Everyone / Everyone după restart pe observator / Contacts Only / Everyone. | Asociere cu modul de descoperire. Cauza rămâne deschisă. [Dovezi](evidence/ISS-068-FOLLOWUP.json). |
| Găsire · GG-ISS-053 | 29 de opriri `findmylocateagent` după AOT. | Deschis. |
| `modelmanagerd` | Dezactivare persistentă pe sistemul de probă, urmată de 0 opriri de memorie în fereastra observată. | Ocolire operațională. Cauza și reparația de sistem rămân nevalidate. |
| `log stream` · GG-ISS-071 | S11/L8 este neinstalat. Proba izolată a produs 484 de linii în 12 secunde. Verdictul original L8 este **FAIL** (48 PASS / 1 FAIL / 5 INFO). | Expeditorul atribuie eșecul filtrului de avertismente. Revizia r2 așteaptă o probă nouă. |
| Revenire | Există planul S10 → S9 `C717523B`. | Revenirea fizică rămâne neverificată. Starea daemonului pe Data se verifică separat după restaurare. |

Intrările registrului S10 numără **73 de probleme, 72 de rețete și 54 contabilizate**, cu FAT-KEXT-MOUNT și NTFS-DA-GUARD distincte. Proiecția publică corectează antetul vechi și păstrează identitatea sursei.

[S9 52/0/0](../s9-source/evidence/POST-BOOT.json) · [Core 2 R6H](../../core2/r6h-source/STATUS.ro.md). Arhiva integrală S9 și registrul său rămân lipsă. Proba R-DINAMIC-1 Core 2 acoperă aplicarea, fără promovare funcțională ori EFI.

[Descarcă K1n](artifacts/libGGKeplerFramebuffer-K1n.dylib) · [SHA-256 și proveniență](artifacts/INDEX.json) · [Dovezile S9 anterioare](../s9-source/STATUS.ro.md) · [Core 2](../../core2/README.ro.md)

Raportul din 12 decembrie la 16:50 indică 73 de probleme, 54 de patch-uri active și patru candidați. Calificarea izolată L9/S11 r2 este raportată. Pentru publicare rămân de corelat registrul original, bonurile și acceptanța fizică. [Index tehnic pe ID](REGISTRY.json).

# Cum a fost instalat

[English](INSTALL.md) · [Calculatorul și starea](README.ro.md) · [Reparațiile](REPAIRS.ro.md) · [EFI](EFI/README.md)

Aici este scris ce s-a făcut pe acest Mac, ce nu a mers și ce am învățat. **Imaginea installerului nu se publică:** este privată, șterge discuri și conține fișiere Apple pe care nu le putem da mai departe. Pentru drumul public, porniți de la [HAO](https://github.com/lythka/hao).

> **Risc de pierdere a datelor. Nu folosiți UPGRADE din 917 sau 918.** Poate șterge datele utilizatorului. Scrierea stickului suprascrie conținutul lui, iar instalarea descrisă mai jos a șters întregul SSD ales. Păstrați o copie verificată a datelor și un sistem separat de recuperare. Opriți-vă dacă destinația este incertă.

## Ce s-a folosit

| Piesa | Aici |
|---|---|
| Golden Gate | 27.3, 26C62 |
| Donatorul kexturilor și driverelor Intel | macOS Tahoe 26.7.5, 25G342 |
| OpenCore Legacy Patcher | `bc165017`, nemodificat, aplicat de installer |
| Installerul | Varianta noastră 918 a installerului HAO, cu cinci corecturi ulterioare |
| Stickul | Disc USB de 250 GB; imaginea cere 64 GB |
| OpenCore | EFI-ul proprietarului, făcut cu OpenCore Legacy Patcher pentru MacPro5,1 |

## Procedura documentată pentru acest exemplar

1. **Se alege o imagine care acceptă un procesor fără AVX.** Varianta mai veche, 917, a refuzat acest Mac. Varianta 918 îl acceptă.
2. **Se actualizează partea de installer din imagine.** Înainte de scriere au fost adăugate cinci corecturi: fereastra goală a installerului, bitul sticky pierdut de pe folderele comune, o setare AMFI rămasă, blocarea kextului Zlib al Apple la procesoarele fără AVX și ștampila versiunii.
3. **Scrierea a suprascris stickul USB.** Datele citite de pe stick au fost comparate cu imaginea.
4. **EFI propriu.** Pe acest exemplar, stickul a apărut în meniul de pornire cu propriul EFI și cu `System/Library/CoreServices/boot.efi` pe volumul EFI, lângă `EFI/OC`.
5. **Se pregătește EFI-ul pentru un procesor fără AVX.** `revpatch` conține `sbvmm,jsc`; kextul Apple `AppleFSCompressionTypeZlib` este blocat, iar `NoAVXFSCompressionTypeZlib-AVXpel-Tahoe` este pornit. Cele două merg numai împreună ([EFI](EFI/README.md)).
6. **Se pornește de pe stick.** Se ține apăsat Option, se alege OpenCore, apoi se apasă Space pentru intrările ascunse.
7. **Ștergere integrală a discului ales.** Fereastra instalatorului era goală în Recovery. Proprietarul a folosit Terminalul și a confirmat ștergerea SSD-ului Apple intern de 121 GB pentru instalarea 27.3 (26C62).
8. **Patch-urile OCLP se lasă întregi.** Scoaterea grupurilor Wi-Fi și audio a oprit installerul. Grupul audio aduce și driverele USB 1.1, deci pe acest Mac nu se scoate.
9. **Se păstrează propriul EFI.** Pasul pentru EFI a fost amânat, iar pe discul intern s-a folosit EFI-ul proprietarului.
10. **Se pornește Golden Gate.** Prima pornire s-a oprit într-un ecran negru. Aceasta este [reparația 1](REPAIRS.ro.md#1-ecran-negru-cu-driverul-grafic-din-monterey).

## După prima pornire

Reparațiile au fost făcute una câte una, în ordinea din [cronologie](README.ro.md#cum-s-a-ajuns-aici). Cele care scriu pe volumul System au fost făcute în două feluri:

- **Din Tahoe, de pe alt disc**, cu Golden Gate oprit: biblioteca grafică și Wi-Fi.
- **Din Golden Gate**: fișierele HAO și cache-urile. Fișierul se scrie pe volum, se face și se alege un snapshot nou, iar cele vechi rămân.

După instalare, reparațiile noastre nu au schimbat niciun fișier Apple, cu o excepție care anulează o schimbare: biblioteca de shadere RenderBox a Apple a fost pusă la loc în locul celei modificate.

## Reguli de păstrat

- **Nu se folosește UPGRADE din variantele 917 și 918.** Poate șterge datele utilizatorului prin firmlink-urile active.
- Se păstrează alt macOS pe alt disc. Așa a fost reparat ecranul negru.
- Se păstrează `config.plist` de dinainte, lângă cel nou.
- După schimbarea `libhao.dylib` se refac cache-urile de traducere. Cele vechi nu se mai potrivesc.
- Pe această placă, `RadeonSensor.kext` se ține oprit.

# GG-C2-06 — Rețeta fundației pe 25G429 și planul probei de pornire · CORE2

Data: 09.12.2026, 01:30. Stare: PROPUNERE, neautorizată. Nimic construit, nimic scris pe P5Q.

## Ce este fundația (din hao-patcher, Build E MBP91, folosit aici doar ca lecție)
Imaginea Golden Gate 27.2.1 (26B131) pentru Intel se face în straturi:
- System, Data și kernelul Darwin 27 x86_64 din IPSW-ul Golden 26B131;
- extensiile de kernel, DriverKit, fișierele de boot și rădăcinile native Intel din **donorul Tahoe** (instalator + KDK);
- suprapunerea hardware OCLP;
- reparațiile de compatibilitate;
- libhao (HAO) pentru programele ARM.
Colecțiile de kernel (KC) se refac în jurul kernelului Darwin 27, cu `kmutil` din Tahoe, într-o mașină virtuală arm64 izolată pe iMac.

## Ce se schimbă pentru Core 2 (deviații față de rețeta 25G342)
| Strat | MBP91 (Build E) | Core 2 (propus) | Stare |
|---|---|---|---|
| Donor Tahoe | 26.7.3 25G342 | **26.7.4 25G429** (decizia Alex, 09.12) | KDK 25G429 există public (dortania/KdkSupportPkg, tag 25G429); instalatorul 25G429 din catalogul Apple: de descărcat la aprobare |
| libhao | upstream Ivy + seria Golden | **core2/golden-penryn-r1 @ 9518510** | CALIFICAT pe P5Q (P1–P9) |
| Kernel Darwin 27 | 26B131 x86_64 | același | scanat: 0 SSE4.2, 0 POPCNT; AVX/AVX-512 doar în căile gardate (xsave). Pornirea pe Q9300: NEDOVEDITĂ |
| Cache dyld x86_64 | generic (Ivy) | generic (Penryn), fără x86_64h | cerință P7 |
| Componente GG native | Build E | aceleași | curate pentru Penryn (inventarul C2-05) |
| Suprapunere OCLP | MacBookPro9,1 (HD4000 + GT 650M Kepler) | profil nou P5Q: GTX 780 Ti Kepler GK110B, fără HD4000/GMUX | de scris |
| Automount | NTFS și exFAT `ro,noauto` (lecția Setup Assistant) | NTFS Win, Windows Recovery, Linux, exFAT: `ro,noauto` după UUID | de scris |
| MouSSE, telemetrap, CryptexFixup | în EFI | în EFI-ul lui Alex | trebuie să se încarce și sub Darwin 27 (MaxKernel) |
| CPUID | nefalsificat | nefalsificat | cerință P7/P8 |

## Etape
**A. Laborator, pe iMac (nu atinge P5Q).** Descărcarea instalatorului 25G429 și a KDK-ului 25G429. Rândurile `inputs/25G429` și profilul P5Q. Construirea imaginii în VM. Scanarea ISA a tuturor binarelor x86_64 din imagine (poarta sistemică: nimic SSE4.2/POPCNT/AVX negardat). Raport.

**B. EFI (rămâne la Alex).** Am nevoie de o copie a config.plist-ului OpenCore de pe P5Q (o dă Alex; nu montez EFI). Verific doar dacă patch-urile de kernel și kexturile injectate (MouSSE, telemetrap, CryptexFixup, Kepler) au MaxKernel care acoperă Darwin 27. Ce trebuie schimbat i-l spun; editează el.

**C. Scrierea pe disc (confirmare separată, cu comanda exactă).** Propunere: partiția `disk0s6` exFAT „Backup” (246 GB, ~14 MB folosiți) refăcută ca un container APFS separat. Containerul Tahoe `disk1`, NTFS, Linux și EFI rămân neatinse. Alternativă: un SSD extern pe USB, ca pe MBP91.

**D. Proba de pornire.** Alex alege intrarea Golden în meniul OpenCore și se uită la ecran. O probă din Tahoe citește apoi jurnalele de pe volumul Golden, cu zero urme pe Tahoe.

## Revenire
Intrarea Tahoe în meniul OpenCore rămâne. Dacă Golden nu pornește, se alege Tahoe; containerul Golden se poate șterge fără să atingă nimic altceva. EFI nu e schimbat de mine.

## Ce nu e dovedit
- că kernelul Darwin 27 pornește pe Q9300;
- că Kepler GK110B are accelerare sub Darwin 27 (C2-07);
- aplicațiile grafice sub HAO.

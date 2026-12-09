# GG-C2-06 — Lista pentru EFI-ul P5Q (Golden lângă Tahoe) · CORE2 · R1

Data: 09.12.2026, 01:50. EFI-ul îl editează Alex; nimic nu a fost scris de Claude.
Surse: config.plist-ul P5Q trimis de Alex (`C2-06/P5Q-config.plist`, sha256 în SHA256SUMS); rețeta upstream `hao-opencore` (hao-patcher eb2beab7, `patches/hao-opencore/README.md`, `src/config-reasons.json`); config-ul imaginii MBP91 26B131 step12 din 18.11 (folosit doar ca lecție; Build E final poate diferi, NOT_VERIFIED).

## 0. Principiul: un singur EFI pornește și Tahoe, și Golden
- Tot ce e doar pentru Golden primește **MinKernel 27.0.0, MaxKernel 27.99.99**, ca Tahoe (Darwin 25) să nu-l vadă.
- Tot ce e doar pentru Tahoe și ar strica Darwin 27 primește **MaxKernel 25.99.99**.
- `boot-args` sunt **globale** (nu au MinKernel): vezi secțiunea 4.

## 1. De adăugat, doar pentru Golden (Min 27.0.0 / Max 27.99.99)
| Element | De unde vine | Motiv |
|---|---|---|
| `IntelCommpage.kext` | din construcția imaginii (per KC) | commpage-ul Intel pentru kernelul Darwin 27 |
| `HaoExec.kext` | din payload-ul HAO, ștampilat cu identitatea KC-ului imaginii | trimite programele doar-arm64 la `/usr/libexec/hao` |
| 4 patch-uri de kernel (Identifier `kernel`, Min=Max=versiunea Darwin a imaginii) | calculate de kc-binder pe KC-ul imaginii | „Initialize early VM range…”, „Pass early kernel-map reservation bounds…”, „Preserve bootstrap physical-page aliases” (code + registration). Pe Ivy Bridge sunt obligatorii; pe Penryn: NOT_VERIFIED |
| patch-ul AMFI „hao: hardened programs keep the dyld environment policy” (Min=Max=versiunea imaginii) | `src/amfi_dyld.py`, din construcție | închide DYLD_* în programele hardened (decizia D1 upstream) |

Octeții exacți (Find/Replace) și kexturile ies abia după construcția imaginii; îi dau atunci ca listă de copiat.

## 2. Ce există deja pe P5Q și rămâne
Lilu 1.7.3, RestrictEvents (revpatch `sbvmm,jsc,cpuname`, revcpu), AppleALC + SimpleHDA, USBToolBox + UTBMap, BlueToolFixup, AMFIPass, **CryptexFixup** (fără el, sistemul modificat nu se grefează), **AAAMouSSE + telemetrap** (cerute de P7: 614 funcții SSE4.2/POPCNT în cache), AppleIntelCPUPowerManagement(+Client), csr-active-config `03080000`, quirk-urile DisableLinkeditJettison, PanicNoKextDump, ThirdPartyDrives; patch-urile IOHIDFamily și „Force FileVault on Broken Seal”.
Sub Darwin 27 nedovedite: MouSSE, telemetrap, FakeSMC 3.5.6 și senzorii, AttansicL1e, SimpleBCM, FeatureUnlock, ASPP-Override (NOT_VERIFIED).

## 3. De limitat la Tahoe (MaxKernel 25.99.99)
| Kext | Motiv |
|---|---|
| `NoAVXFSCompressionTypeZlib-AVXpel-Tahoe.kext` | e făcut pentru Tahoe; pentru Golden scanarea imaginii (etapa A) spune dacă trebuie un echivalent |
| `KDKlessWorkaround.kext`, `RSRHelper.kext` | upstream le dezactivează pentru Golden (QEMU și MBP91 pornesc fără ele) |

## 4. boot-args: decizia lui Alex
Golden cere în plus (upstream hao-opencore): `amfi_get_out_of_my_way=1`, `amfi_force_policy=8`, `auxKCAtBoot=false`. P5Q are deja `-lilubetaall`, `keepsyms=1`, `ipc_control_port_options=0`. Pentru prima pornire păstrăm `-v` (vedem unde se oprește).
Fiindcă boot-args sunt comune, adăugarea lor schimbă și Tahoe:
- `amfi_get_out_of_my_way=1` dezactivează AMFI și sub Tahoe;
- `auxKCAtBoot=false` oprește colecția auxiliară de kexturi și sub Tahoe (risc dacă Tahoe are kexturi în /Library/Extensions).
Variante: (A) le adaugi pe toate (Tahoe pornește tot, dar cu AMFI relaxat); (B) le adaugi doar pentru proba Golden și le scoți la întoarcere în Tahoe (din meniul OpenCore nu se pot schimba per intrare); (C) un al doilea OpenCore doar pentru Golden (nedovedit pe P5Q). Recomandare: (A) cu `auxKCAtBoot=false` verificat întâi că Tahoe nu are kexturi auxiliare.

## 5. Alte puncte de verificat
- **SMBIOS MacPro7,1**: Golden pe MBP91 rula cu modelul propriu; MacPro7,1 sub Darwin 27 și porțile de model din imagine: NOT_VERIFIED, se verifică în etapa A.
- Patch-urile IOPCIFamily (Sonoma, fără MaxKernel) ajung și la 27; OpenCore le sare dacă nu găsește octeții.
- Ordinea kexturilor: IntelCommpage și HaoExec după Lilu; HaoExec nu depinde de Lilu.

## 6. Diferențe față de MBP91 (lecție)
MBP91 avea în plus: USB-Map, AppleUSBTopCase/Multitouch (tastatura laptopului), IOSkywalkFamily blocat + IO80211FamilyLegacy + AirPortBrcmNIC-Tahoe (Wi-Fi BCM4331), ECM-Override, revblock `gmux`, revpatch `f16c`. Nu se aplică la P5Q (alt hardware).

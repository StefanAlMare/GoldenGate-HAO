# [MBP91] GG-MBP91-WIFI r1 — modul separat de pachetul general MBP9,1

Modulul NU face parte din GG-MBP91-GENERAL și nu e rețetă HAO. Implementarea efectivă e în EFI-ul proprietarului; EFI nu se modifică și nu se citește din GG.

## Cheia modulului (se instalează doar dacă se potrivește exact)
| Câmp | Valoare (măsurată pe MBP9,1) |
|---|---|
| Placă Wi-Fi (adăugată, nu originală) | Broadcom **BCM43602** 802.11ac pe placă Apple; probabil BCM943602CS (derivat din subsistem, necitit de pe etichetă) |
| PCI | **14e4:43ba** rev 0x01, subsistem **106b:0133**, nod ARPT@0 (pcidebug 3:0:0); chip 0xaa52 rev 1, corerev 0x31, radiorev 0x72069, boardid 0x133, boardrev 0x1318 |
| Driver | **SimpleBCM 1.2.2** (cn.laobamac.SimpleBCM), DriverLoading Embedded, fără Lilu extern, SkywalkBackend Native, AWDL și EAPOL montate; IO80211Legacy_kexts-111.7 |
| Identitatea artefactului încărcat | UUID **2F86F97E-E1A6-342A-BA0C-029CE3AC4203**, 0xcc6000 octeți în nucleu (citit doar-citire de GG-S8-Dupa r3, 11.12 17:26) |
| Hash-ul fișierului kext din EFI | **la proprietar** (EFI nu se citește din GG). Singurul câmp care lipsește |
| AirPort | AirPortSHA256 0b6cf936e594d1372960a60c8f17b6cbf68e3535a191574bd91498da49713775 |
| Generații | aceleași ca pachetul general: HAO e0422273 + hao-patcher eb2beab7, macOS 26B131, OCLP b36abba / PSP 2.0.9 |

## Componentă asociată: Bluetooth
| Câmp | Valoare |
|---|---|
| Controler | Broadcom **BCM20703A1** (de pe placa adăugată), USB **05ac:8290**, bcdDevice 0x0169, firmware **v169 c4825** |
| Stare | nativ, funcțional; fără rețetă (HFP, AVRCP, A2DP, HID, LEA, GATT, SCO) |

## Contract
- Partea EFI (kext + sursa și patch-ul de compilare SimpleBCM): proprietarul. Proveniența construirii SimpleBCM 1.2.2 pentru Golden e documentată în subproiectul CORE2 (`GG-CORE2/R4-SOURCE-CLOSURE-R2`, intrarea R2-01-SimpleBCM); conform regulii proiectului, fișierele CORE2 nu se copiază aici, doar se trimite la ele.
- Partea HAO: **nicio rețetă activă**. HAOWiFiBridge 0.1.2 e dezactivat de Alex; rețeta Build E #3 golden-gate-wifi-compat e omisă. Pictograma Ethernet/Wi-Fi = comportament nativ Apple, fără patch (ISS-014). ISS-034: Wi-Fi/AWDL și Bluetooth exonerate.
- De completat de proprietar: sha256 al fișierului SimpleBCM.kext din EFI (și, dacă dorește, al surselor de compilare).

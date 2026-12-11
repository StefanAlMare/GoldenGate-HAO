# [MBP91] GG-RECONCILIERE-S8-R1 — delta compactă (răspuns la GG-MBP91-S8-S9-ACTION-R1 §1, §5, §6)

11.12.2026 18:35 · Claude → Alex / instalator. O singură stare măsurată: **S8 77A5E856** (libhao L6). Sursa: `GG-SNAPSHOT-S8/GG-S8-inventar-activ-masurat.txt` (B5383CCA, 15:07Z) + `GG-S8-tranzactie.json` (un modul: libhao 2b148d7e… → 1758a308…) + re-măsurarea GG-S8-Dupa r3 pas 0 (17:25, toate PASS).

## Acceptanța S8
GG-S8-Dupa r3 (11.12 17:25–18:07): **PASS 43 / FAIL 1 / NOT_VERIFIED 0**. Singurul FAIL = GG-ISS-070 (meniurile Finder), problemă veche, nu regresie → **S8 rămâne**.
- AirDrop iMac → MacBook: SHA identic în S8. MacBook → iMac: ultima probă fizică S6 (ambele sensuri); **în S8 sensul MacBook → iMac e NOT_VERIFIED** (se re-probează în Dupa-S9).
- Vremea integral (hărți, precipitații, fundal animat) PASS, confirmat de Alex; 0 căderi (sharingd, Weather, ControlCenter, Finder, WindowServer…).
- PLANWORD 0 linii. Notă (§2 al instalatorului): absența markerului nu dovedește singură că valorile Swift nu mai sunt corupte; criteriul rămâne comportamentul (AirDrop, sharingd 0 căderi, Vremea).

## Delta față de fișierele precedente
| Fișier | Înainte | Acum |
|---|---|---|
| GG-MANIFEST-MBP91-R1 | K1g 46BA8228 / libhao L1 fbafeff5 / adaptor S3 d76e4be4 / ObjCGap r0 | S8 77A5E856 / L6 1758a308 / identitate r5h 3e5e48fd / K1h d879e3c6 / ObjCGap r1 e047a436 + symptomsd 6acdb231 / Cryptex S4 7cf929cb cu adaptorul 6fb542f6 (4DEF3949) |
| Profil: baza_software | pornire S6 45D942CC | pornire S8 77A5E856; S6…K1g mutate în `snapshot_pornire_anterior_istoric`; lanțul de rollback de la S8 |
| Profil: nucleu_hao_comun | libhao R3 d8a7b8c5, identitate 0c8c395f, definiții r3 | L6, r5h, definiții r4, ObjCGap r1 (digesturi complete) |
| Profil: Wi-Fi/BT | în `module_hardware` | secțiune separată `modul_wifi_separat` (EFI, nu HAO, necontabilizată) |
| Registru §0 (nou) | — | starea S8, artefactele cu SHA-256 complet, clasificarea fiecărei rețete |
| Registru: contabilizat=true | 52 | **51**: GG-HAO-STACKWORDS r5 (24) → RETRAS (înlocuit de 26 în L6) |

## Clasificare (51 contabilizate + 3 retrase)
| Clasă | Număr | Rețete |
|---|---|---|
| Instalat + acceptat fizic | 48 | R3 01–05, 07, 08–16 și 18–21 (ramura USDZ; retragerea = decizie DESCHISĂ, conține corecții sistemice dlopen/dlsym/TLV/PAC/ObjC), 17, 26 STACKWORDS-L1; identitate (ROUTED-DYLD, KEPLER-ACTIVATION); K1h (WEATHER, TEXGUARD, DSGUARD, CPUGUARD, ASTC, BUFCOH); ingress (METAL-ABI-INGRESS, WS-CA-DISPLAY-GUARD r2); lowerer; adaptor S4 (ARCHIVE-GUARD G5, GL-TSD-PIN r5, COMPILER-GUARD r1c, LIVE-LIBSYSTEM r2, DIAG-QUIET, KEPLER-NATIVE-ADMIT, NATIVE-EXPORTS, AIR-AMPLIFICATION); OBJC-GAP r1; if/ (SWIFTUI-CC, WEATHERKIT-STACKPACK); Data (DEFINITIONS r4, RTL-NARROWRET, TOOLCHAIN-DATA r2, LS-SLICE, XCODE-REAL-LOCATION) |
| Instalat, redundant (de scos în S9) | 2 | GENRES-BARE (06); copia ARCHIVE-GUARD r3 din identitate (0 armări în S8, 43/43 linii din adaptor) |
| Instalat, folosit (S9 doar cu probă) | 1 | TEXVIEW r1: 12 vederi generice făcute în Weather în S8, 0 refuzate → se scoate doar dacă hărțile Vremii rămân corecte fără el |
| Candidat (neinstalat) | 2 | cei existenți (unitățile MenuBarAgent stand-by etc., neschimbat); L7 = L6 fără 06 pregătit pentru S9 |
| Retras | 3 | PLANWORD 22/23, STACKWORDS r1–r5 (24), LOWLIMIT-LAZY (25, era în S7) — **nu se reintroduc** |

## symptomsd (§5)
Modificarea: `LC_LOAD_DYLIB /usr/lib/hao/libGGGap.dylib` adăugat **doar în felia x86_64** (felia adăugată de hao-embed; felia arm64e Apple e neatinsă), semnătură ad hoc cu entitlements/flags păstrate; 9be3af59 → 6acdb231.
Aprobarea găsită: `GG-S4-Lista-Unica-R2.md` (10.12 20:40), rândul B2 „OBJC-GAP r1 … încărcat și în symptomsd”, plus modulul S din tranzacția S4, instalată prin GO-ul lui Alex (rularea GG-S4-Instalare, 10.12 23:57). **Nu există o aprobare separată, explicită, a modificării binarului symptomsd.** Mecanismul e cel aprobat pentru Spotlight (rețeta 12).
Decizie: păstrat (0 căderi symptomsd de la S4), nu se retrage. Alternativa care păstrează binarul: preîncărcarea libGGX86ObjCGap de către HAO la pornirea procesului, după identitatea lui. Se studiază ca înlocuire reversibilă. Binarul modificat nu se publică.

## Wi-Fi (§6)
BCM43602 (PCI 14e4:43ba rev 01, subsistem 106b:0133) + SimpleBCM 1.2.2 (kext încărcat UUID 2F86F97E-E1A6-342A-BA0C-029CE3AC4203, 0xcc6000; AirPortSHA256 0b6cf936e594d1372960a60c8f17b6cbf68e3535a191574bd91498da49713775) și Bluetooth asociat BCM20703A1 (05ac:8290, fw v169 c4825): modul separat, implementat în EFI-ul proprietarului. Nu e rețetă HAO, nu se contabilizează, EFI nu se citește și nu se modifică.

## Fișierele regenerate
GG-PATCH-REGISTRY-R1.json/.md, GG-MANIFEST-MBP91-R1.json/.md, GG-HW-PROFILE-APPLE-MacBookPro9,1-R1.json/.md (SHA-256 în SHA256SUMS-S8.txt alături).

# GG-S4: lista unică de conținut (R2, 10.12.2026 20:40)

**Înlocuiește R1 (18:20).** S4 este o singură tranzacție: Cryptex-ul S4 și un snapshot nou al volumului de sistem, cu un singur GO de la Alex, discul mutat o dată. Nimic nu se construiește pentru instalare și nimic nu se instalează fără GO.

**Bază:** pornit din 46BA8228 (S3 CC484768 + K1g), 10.12 16:54. libhao instalat: L1 fbafeff5 (UUID E1F74400).

## A. Cryptex (cache + adaptor)

| # | Conținut | Problemă | Fișier / amprentă | Stare |
|---|---|---|---|---|
| A1 | Adaptorul S4 cu GG-LEGACY-METAL-AIR-AMPLIFICATION r1 | ISS-060, fundalul dinamic al Vremii (28 de compilări Metal eșuate de la pornire, toate din Vremea) | adapter-s4: adapter.m 411a914a, compiler_guard.h cef6f092, air_amplification.h 6f8f7015 (pagina = 4096) | **reconstruit privat, PASS 20:32**: 6fb542f6, UUID 4DEF3949 (înlocuiește 30e745cf / 14B220E6); are nevoie de identitatea r5h |
| A2 | Fișierul de șiruri al jurnalului pentru cache-ul nou (GG-DIAG-DSC-UUIDTEXT) | ISS-057, „jurnalele cache” | generat din cache-ul S4, instalat în /private/var/db/uuidtext/dsc | obligatoriu, pas al construirii S4 |
| A3 | Garda compilatorului r1c, neschimbată | ISS-052 | compiler_guard.h cef6f092 | 0 căderi MTLCompilerService de la S3 |

## B. Volumul de sistem (în aceeași tranzacție)

| # | Conținut | Problemă | Fișier / amprentă | Stare |
|---|---|---|---|---|
| B1 | libhao L2 = L1 + patch 22 GG-HAO-PLANWORD-GUARD r1 (gardă sistemică, toate apelurile native ale oaspetelui) | ISS-056, AirDrop iMac → MacBook (sharingd cade în swift_retain) | build/libhao-L2.dylib 86be8804, UUID F802E94D, arbore 63830ec8 | **construit și calificat privat** (GG-L2-Construire r2: regresiile ERRBOX, GENRES, 07, USDZ trec; 0 alarme) |
| B2 | GG-HAO-X86-OBJC-GAP r1 (+ rândul CWFNetworkProfile isConnectivityAssistEnabled) încărcat și în symptomsd | ISS-062, symptomsd cade în buclă | build/libGGX86ObjCGap-r1-candidat.dylib (sursa objcgap-r1/gg_x86_objc_gap.c 0ec27319) | construit privat, PASS 20:32 (e047a436, UUID A6AE09F3); înlocuiește r0 d8c87c04 |
| B3 | K1h | ISS-061, precipitațiile din miniatură | – | **nu intră acum**; se decide după ce fundalul merge pe S4 |

| B4 | Identitatea r5h = r5g + UUID-ul adaptorului S4 | condiție pentru A1 | build/libhao_identity-r5h.dylib (GG-S4-Identitate 181ae37b) | **de construit** (Alex) |

## C. Rămân deschise după S4 (doar verificare)

- **ISS-063 logd_reporter:** o cădere (17:31) după eroarea Cocoa 4 (fișierul de statistici lipsește); obiectul primit nu e valid. Nu are reparație în S4. Proba la rulare se face pe S4, cu L2 instalat, ca să nu se repete pe un libhao care va fi înlocuit.
- **ISS-053 findmylocateagent:** 0 căderi de la pornire, se urmărește.

## D. Calificarea după S4 (acceptanța)

1. Vremea: fundalul dinamic se vede; jurnalul arată liniile GG_E_AIR_AMP și 0 compilări Metal eșuate.
2. AirDrop iMac → MacBook: o singură icoană, transferul reușește, 0 căderi sharingd; dacă garda a intervenit, apare o linie GG_HAO_PLANWORD (cu locul exact).
3. AirDrop MacBook → iMac: merge în continuare.
4. symptomsd: 0 căderi.
5. Jurnalul lizibil (fără „compose failure” pentru cache-ul nou).
6. Regresie (⌘B după mutarea lui Xcode deja confirmat de Alex la 20:32): Preview, python3, Rețea în Finder.
7. Proba ISS-063 (logd_reporter).

## Închise în afara S4 (10.12)

ISS-020 (⌘B 112,8 s, matricea 12/12), ISS-023, ISS-042, ISS-053 (urmărire), ISS-054 (confirmat de Alex), ISS-064 (Xcode dublat în Dock, rezolvat prin mutarea lui Xcode real).

## Ordinea

1. ✓ GG-S4-Privat (adaptorul reconstruit) PASS 20:32.
2. GG-S4-Identitate (r5h).
3. Construirea S4 (cache + uuidtext + os.dmg + snapshot cu L2 și OBJC-GAP r1), fără instalare.
4. Calificarea privată a pachetului.
5. GO de la Alex → instalare S4 → repornire → acceptanța D.

# [CORE2] Handover către ChatGPT — Installer Core 2 · R2

De la: Claude (implementare) · 09.12.2026, 01:40 (ora României) · eticheta **CORE2**. Nu se amestecă cu MBP91.
Înlocuiește R1 (08.12, 19:40). Pachetul unic de predat: `GG-C2-HANDOVER-R2.zip` (lista de fișiere cu sha256 în `GG-C2-HANDOVER-R2-FILES.sha256`).

**Versiuni incluse (regula permanentă):**
- registrul CORE2 `GG-C2-PATCH-REGISTRY.json` **R18** (29 de probleme, 5 rețete, 10 probe);
- profilul CORE2 `GG-C2-HARDWARE-PROFILE.json` **R2** (`GG-PC-P5Q-Q9300-GTX780Ti`);
- lecțiile MBP91, separat: `LESSONS-FROM-MBP91.md` (doar text, fără fișiere MBP91).

## 1. Ținta

| Componentă | Valoare |
|---|---|
| Calculator | ASUS P5Q (P45/ICH10R), Intel Core 2 Quad **Q9300** (Penryn/Yorkfield, CPUID 0x10677), 8 GB DDR2 |
| CPU are / nu are | are SSE2–SSE4.1, SSSE3, CMPXCHG16B; **nu are** SSE4.2, POPCNT, AVX, AES, PCLMUL, LZCNT (se decodează tăcut ca BSR) |
| GPU | NVIDIA GTX 780 Ti (Kepler GK110B), Metal 2 sub OCLP Kepler root patch |
| Disc | Verbatim 1 TB: EFI · APFS Tahoe (disk1, 180 GB nealocați) · NTFS Win · Windows Recovery · Linux · **exFAT „Backup” 246 GB (disk0s6)** |
| macOS | Tahoe **26.7.4 (25G429)** (P7–P9 o văd; inventarul R1 văzuse 25G422), OCLP 3.0.0, OpenCore REL-109, SMBIOS MacPro7,1, MouSSE + telemetrap + CryptexFixup |
| Acces | SSH `USER@REDACTED_HOST`, parola o tastează Alex |

## 2. Ce s-a făcut: HAO pe Penryn

Golden Gate rulează programele ARM prin HAO (hao-runtime). HAO upstream refuză corect Penryn (cere SSE4.2, POPCNT, AVX). Soluția este un **profil CPU în motorul HAO comun**, nu un fork: `hao-x86_64-penryn-cx16-v1` (`PROFILE=penryn`). Build-ul implicit Ivy rămâne identic octet cu octet (dovedit la fiecare treaptă).

Ramuri locale (nepublicate) în `C2-02/hao-runtime-penryn`, pe baza upstream **e0422273**:

| Commit | Ce face | Registru |
|---|---|---|
| 8441c2d | P1: profil Penryn, interpretor, atomice 16 B prin `lock cmpxchg16b`, `-march=penryn` | PATCH-001 |
| 4cb46b3 | P2: JIT gardat (SSE42/ATOM16), citiri 16 B sigure pe pagini read-only | PATCH-001 |
| b611f45 | P3: garda sistemică în emițătorul x86 (fiecare instrucțiune își declară extensia; `emit_unguarded` trebuie să fie 0) | PATCH-001 |
| e1bb0f6 | C2-04: cache-uri AOT Penryn (antetul înregistrează profilul; `--cpu=baseline`) | PATCH-001 |
| 730f6a4 | decodorul variadic citește prologurile VEX (cache dyld x86_64h) | PATCH-002 |
| 3491892 | revizia 2: pcmpgtq din SSE2; perechile X LDP/STP inline cu cmpxchg16b | PATCH-003, PATCH-004 |
| **9518510** | ramura `core2/golden-penryn-r1`: seria Golden a libhao (R3 01–05, 06 GENRES-BARE pentru AirDrop, 07 STUB-BINDER-QUIET) peste revizia 2, fără conflicte | PATCH-005 |

Diff-urile: `C2-02/patches/`, `C2-03/patches/`, `C2-05/GG-C2-HAO-GOLDEN-SERIES-PENRYN.diff`.

## 3. Probele pe P5Q (toate rulate de Alex, toate PASS, toate cu zero urme)

| Probă | Ce dovedește | Rezultat |
|---|---|---|
| P1 | interpretorul Penryn; runtime-ul upstream refuză corect | 7/7 (08.12 19:39) |
| P2 | JIT gardat, atomice 16 B, pagini read-only | 8/8 (20:02) |
| P3 | garda sistemică; testele upstream SIMD (1,25 mil. cazuri jit_vector) | 11/11 (20:20) |
| P4 | concurență (300 de fork-uri, lock-uri JIT), frontiere ABI | 12/12 (20:29) |
| P5 | cache-uri AOT Penryn | 12/12 (20:51) |
| P6 | 42 de programe Objective-C și Swift (async, actori, metadate) în JIT/interp/AOT | 42/42 (reevaluat, 21:45) |
| P7 | hotarul nativ: ce cod x86 Apple cheamă ghesturile și ce instrucțiuni are | 4/4 (22:52) |
| P8 | revizia 2 a runtime-ului, toată suita | 52/52 (09.12 00:12) |
| **P9** | **libhao-ul Golden pe Penryn** + GENRES = oracolul nativ (JIT/interp/AOT) + stub-binder | **58/58 (09.12 01:06)** |

Performanță pe Q9300 (P9, Golden+Penryn față de runtime-ul P5–P7): fib 77,2 → 23,0 ms; perechi 216,5 → 78,7 ms; CMGT .2D 2,7 → 0,6 ms; sarcină Swift 765 → 603 ms.

Ieșirile complete: `C2-03/GG-C2-PROBE-P7.out`, `-P8.out`, `-P9.out`. Detaliile fiecărei probe: `GG-C2-NEXT-ACTION.md` (istoric) și registrul.

## 4. Concluziile pentru fundație (P7 + C2-05)

- Nucleul x86 atins de punte (libobjc, libSystem, libdispatch, libc++, CoreFoundation, Security) e curat pentru Penryn.
- MouSSE rămâne necesar: în hotar 8 imagini / 83 de funcții (mai ales CoreGraphics), în tot cache-ul 614 funcții.
- AVX/AVX-512 și LZCNT apar doar în căi alese de dispecerul CPUID. **CPUID nu se falsifică.**
- Fundația cere cache-ul dyld x86_64 **generic** (nu x86_64h).
- C2-05: din 3242 de binare x86_64 unice ale Build E, componentele GG native sunt curate; singura neadaptată era libhao (rezolvată prin PATCH-005).

## 5. Deciziile lui Alex

| Data | Decizie |
|---|---|
| 09.12 00:28 | Donorul Tahoe este **25G429** (upgrade în timp; comportamentul HAO pe builduri noi) |
| 09.12 01:11 | **Da** pentru etapa A (doar iMac, în VM, P5Q neatins) |
| 09.12 01:11 | Golden pe partiția **„Backup” (disk0s6)**, refăcută ca container APFS separat. **Mare atenție: nicio altă partiție și Tahoe nu se ating.** Scrierea efectivă se aprobă separat, cu comanda exactă |
| 09.12 01:11 | **EFI îl face Alex**, după lista de kexturi, patch-uri și setări |
| 09.12 01:12 | Handover complet către Installer Core 2, care primește instrucțiuni precise de la Alex |

## 6. Starea etapei A (C2-06) și blocajul

Plan: `C2-06/GG-C2-06-PLAN.md` (straturi: kernel Darwin 27 din IPSW-ul Golden 26B131 · donorul Tahoe pentru extensii, DriverKit, boot · OCLP cu profil nou GTX 780 Ti · libhao Golden Penryn · automount `ro,noauto` pentru NTFS/Linux/exFAT).

- **Făcut:** KDK 26.7.4 25G429 descărcat de la dortania/KdkSupportPkg în `C2-06/donor/kdk-25G429/`, sha256 `267c90250106e066552a62c2f6af67c1d699c3d108650aa874e1b14c964bdfe2`, identic cu SHA256SUM-ul publicat.
- **Blocaj (GG-C2-ISS-029):** Apple **nu publică** instalatorul complet 25G429. Catalogul public, catalogul seed și `softwareupdate --list-full-installers` dau cel mult 25G342 (public) și 25G424 (seed). Nu folosim pachete de la terți. Decizia e a lui Alex: (a) așteptăm publicarea; (b) donor 25G424 din catalogul seed Apple, cu KDK-ul potrivit; (c) o sursă pe care o indică el.
- **Nefăcut:** imaginea nu e construită; nimic nu e scris pe P5Q.
- **În așteptarea lui Alex:** ieșirea comenzii read-only care arată conținutul partiției Backup și copiază config.plist-ul OpenCore (EFI montat doar read-only, doar dacă nu era montat, apoi demontat). Comanda e în firul CORE2.

## 7. Ce nu e dovedit (NOT_TESTED / NOT_VERIFIED)

- kernelul Darwin 27, KC-ul și HaoExec pornind pe Q9300 (GG-C2-ISS-012);
- MouSSE, telemetrap, CryptexFixup sub Darwin 27 (MaxKernel în config.plist);
- Kepler GK110B sub Golden (C2-07, GG-C2-ISS-010);
- aplicații grafice (AppKit/Metal) și sarcini lungi sub HAO pe Q9300;
- COW după fork pentru citirile 16 B; cazul AOT E3e setgid (ISS-024, mediu de laborator).

## 8. Riscuri

| Risc | Tratare |
|---|---|
| Scrierea pe disc atinge altă partiție sau Tahoe | comanda exactă, pe identificatorul și UUID-ul lui disk0s6 verificate în aceeași comandă; aprobată separat de Alex; nicio comandă pe disk0 întreg sau pe disk1 |
| Donor nepotrivit cu KDK-ul | instalatorul și KDK-ul trebuie să fie același build (ISS-029) |
| Darwin 27 nu pornește pe Q9300 | intrarea Tahoe rămâne în OpenCore; containerul Golden se șterge fără să atingă altceva |
| Instrucțiune SSE4.2/AVX negardată în imagine | scanarea ISA a tuturor binarelor x86_64 din imagine înainte de scriere |
| Urme pe P5Q | R-C2-01: fiecare probă se curăță și verifică `ZERO_TRACES_PASS`, testată întâi pe iMac |

## 9. Regulile în vigoare

Nu se scrie EFI (îl face Alex) · nu se modifică Tahoe · nu se atinge discul MBP91 · CPUID și rezultatele nu se falsifică · OCLP/PSP nemodificate · nimic publicat pe GitHub fără autorizare · nu se redistribuie componente Apple · probele lasă zero urme · comenzile pentru Alex una câte una, în bloc de cod, numerotate · reparații sistemice · registrul CORE2 actualizat la fiecare intervenție.

## 10. Următoarea acțiune executabilă

1. Alex rulează comanda read-only din firul CORE2 (conținutul Backup + copia config.plist) și lipește ieșirea.
2. Alex decide sursa donorului (ISS-029: a, b sau c).
3. Cu donorul ales: construirea imaginii pe iMac în VM, scanarea ISA, raportul; apoi lista pentru EFI (din config.plist + Build E MBP91) și comanda exactă pentru disk0s6, aprobată separat.

## 11. Fișierele

`GG-C2-HANDOVER-R2-FILES.sha256` listează fiecare fișier din pachet cu sha256. Pachetul conține documentele, registrul, profilul, planurile, ieșirile probelor, diff-urile, șabloanele și instrumentele probelor, sursele programelor de test și inventarul partajabil (`-SHARED`, fără date personale). Nu conține: build-urile, kiturile binare, scripturile cu kit încorporat, clonele `sources/`, KDK-ul (componentă Apple) și inventarul brut nefiltrat.

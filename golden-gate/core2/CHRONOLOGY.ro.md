# Cronologie Core 2

**Referință Core2 confirmată — R434 / R6.73.** R8 pornește cu harta USB anterioară. R9 a fost reinstalat și așteaptă acceptanța după pornire. [Stare R11](r11-source/STATUS.ro.md) · [Compilare și revenire](r11-source/BUILD.ro.md).

**R348 / R6.28 instalat.** C2N-B + R2 cu UPSTREAM-R1 și pașii C2X aplicați, snapshot `C57D92A6`. [Stare tehnică R10](r10-source/STATUS.ro.md).

**Referință instalată R9 — C2N-B + R2.** Snapshot `5F1B9AA3`, Cryptex `415cc752`. R318 / R6.13 consemnează rezultate fizice delimitate. Acceptanța integrală R2 rămâne deschisă. [Stare, dovezi și compilare R9](r9-source/STATUS.ro.md).

Orele sunt locale, România (EET). Evenimentele și stările urmează R3/R2 Claude și confirmarea proprietarului; execuția probelor este distinctă de acceptarea sistemului.

| Dată/oră | Etapă | Rezultat |
|---|---|---|
| 2026-12-08 19:39–20:51 | P1–P5 | Interpreter Penryn, gardă JIT, SIMD, atomice 16 octeți, frontieră nativă și AOT; calificare fizică runtime. |
| 2026-12-08 21:45–22:52 | P6–P7 | P6 42/42 după reconcilierea oracolului; P7 4/4 audit frontieră nativă. |
| 2026-12-09 00:12 | P8 | Runtime revizia 2: 52/52. |
| 2026-12-09 01:06 | P9 | Golden+Penryn 9518510: 58/58 sub Tahoe 25G429. |
| 2026-12-09 02:41 | E0 | Verificări de asamblare raportate PASS; Build E R13, 26B131, donor/KDK 25G342, Cryptex generic, HAO R4/Penryn. |
| 2026-12-09 03:28 | E0 install | Instalat în container APFS separat pe fosta partiție Backup. |
| 2026-12-09 12:27 | PATCH-008 | Permisiuni HAO corectate; EACCES eliminat. |
| 2026-12-09 13:29 | PATCH-007 | Recuperarea ingress/purtătorului Metal pentru WindowServer. |
| 2026-12-09 13:55 | PATCH-006 | Planificator Metal clasic; login atins. |
| 2026-12-09 16:47 | PATCH-009 | USB 2 recuperat prin patch OpenCore LOWDMA aplicat de proprietar. |
| 2026-12-09 18:14 | PATCH-011 | Toolchain copiat; MacPorts port rulează, xcrun/clang nerezolvate. |
| 2026-12-09 18:20–18:25 | R3 | Proprietarul confirmă bootul Golden; R3 raportează desktop/login și accelerare grafică, cu defecte restante. |
| 2026-12-09 18:52:59 | Captură fizică | Prima imagine autentică pe Q9300/GTX 780 Ti, macOS 27.2.1 (26B131); numele gazdei mascat. [Dovadă](evidence/README.ro.md). |

**Confirmare ulterioară a proprietarului:** instalare doar pe partiția dedicată, Tahoe păstrat pe același disc fizic, pornire din același OpenCore. [Topologie](INSTALLATION-LAYOUT.ro.md).

## R4 — stabilizare, evenimente raportate

[Predarea R4, surse și cereri exacte de bonuri](CHECKPOINT-20261210-R4.ro.md). Orele sunt EET.

| Dată/oră | Etapă | Rezultat raportat |
|---|---|---|
| 2026-12-09 19:42 | ISS-037 | Wi-Fi prin SimpleBCM MBP91, EFI aplicat de proprietar. |
| 2026-12-09 20:22 | PATCH-012/014 | xcrun/clang și LS-SLICE pe Data; SIP4 rămâne neaplicat. |
| 2026-12-09 21:51 | PATCH-010/013 | NTFS read-write confirmat în handover; mesaj dyld eliminat după restart. |
| 2026-12-09 22:30–22:35 | PATCH-016 | Workaround JSC fără JIT; OCC raportat recuperat. |
| 2026-12-09, seara | ISS-051 / PATCH-018 | Întârziere meniu atribuită aplicației terțe; cont MacPorts reparat, raportat. |
| 2026-12-10 00:03 | PATCH-019 | Lansator Xcode confirmat în handover. |
| 2026-12-10 01:27 | PATCH-020 | Cryptex R6E/identitate r5e; crash Safari Configurări raportat eliminat; PATCH-017 retras. |
| 2026-12-10 02:08 | PATCH-021 | Jurnal unificat lizibil după generarea șirurilor cache. |
| 2026-12-10 02:12–02:29 | ISS-054 | Blocaj pipeline Metal, buclă GPUProcess; PT_ATTACH eșuat. Navigarea rămâne deschisă. |
| 2026-12-10 02:35 | R4 | Predarea surselor, registru R78; GG-C2-45 suspendat ulterior, fără instalare. |

Nicio bifă de reproducere independentă nu este acordată exclusiv pe baza predării.

## R85 — recuperare surse și investigație Safari

| Dată/oră EET | Etapă | Dovadă / limită |
|---|---|---|
| 2026-12-10 02:45 | GG-C2-45 / PATCH-022 | Suspendat înainte de instalare; nu se returnează răspuns incomplet. |
| 2026-12-10 03:10 | GG-C2-46 | Bon cereri Metal recuperat; blocajul WebKit.GPU rămâne. |
| 2026-12-10 03:12 | GG-C2-47 | Captura r1 cd1de901 instalată, readback și bless rc=0; probă, nu reparație. |
| 2026-12-10 03:25 | ISS-054 | Navigare lentă raportată de proprietar în R85; pipeline Xgc raportat, r2 și GG-C2-50 necalificate. |
| 2026-12-10 03:56 | SOURCE-CLOSURE R2 / R85 | Producători și bonuri recuperate, registru 54 probleme/22 rețete istorice; manifest activ inconsistent, reconciliere editorială. |

[Dosar R2 cu fișiere și dovezi](archive/source-review/R4-closure-r2/README.ro.md). Nu promovăm o probă la patch activ și nu declarăm reproducerea integrală.

## R6/R6.1 — R122, 10 decembrie

| Ora EET | Etapă | Rezultat raportat / limită |
|---|---|---|
| 09:51–11:04 | GG-C2-53/54 | Precompilare Xgc reală și reutilizare; 29/29 apoi 96/96 pipeline-uri raportate. |
| 11:26 | PATCH-023 | Agent PCQ instalat, raportat. |
| 12:20–12:37 | PATCH-024/025/026 | Adaptor r3 și straturi CoreWiFi/CoreSpotlight, raportate funcționale. |
| 12:33 | PATCH-027 | Configurare temporară hybridsearchd, nu reparație structurală. |
| 13:47 | PATCH-028 | R6F/JSC-AVX; JIT reactivat, PATCH-016 retras, 2/2 teste raportate. |
| 14:40 | PATCH-029 | C2-L1 construit, neinstalat. |
| 15:24 | GG-C2-68 | C/C++/ObjC raportate funcționale; Swift lent, probă oprită. |
| 15:39 | GG-C2-51 | Portfile NTFS activ și GoldenGateStart recuperate documentar. |
| R122 | Registru | 54 probleme, 29 rețete istorice, 24 active/integrate, 26 probe. |

[Dosar R122](archive/source-review/R6-R122/README.ro.md). Bonurile brute R6 nu sunt încă disponibile. Nicio calificare automată.

## R6.2 / R7 și registrul ulterior R163 — 10 decembrie

| Ora (EET) | Înregistrare | Domeniu |
|---|---|---|
| 15:36–15:43 | GG-C2-69 | C2-L1 18 PASS / 0 FAIL / 1 INFO; bon recuperat. |
| 16:44 | GG-C2-70 r2 | Instalare R6G / C2-L1 / r5g raportată PASS. |
| 17:02 | GG-C2-71 | 14/0 raportate; Vremea și Photo Booth 60 s în viață, imagine cameră neverificată. |
| 22:14 | GG-C2-84 | R163 consemnează compilarea Swift Command Line Tool în 29,7 s după login, raportată de proprietar; log brut restant. |
| După 23:08 | R163 | Abort Preview atribuit în afara libhao; limită heap Placement Kepler. R6H/C2-L3 și R6H-S4 candidați neinstalați conform dovezilor disponibile. |

[Dosar recuperat](archive/source-review/R6.2-R7-recovery/README.ro.md) · [Proiecție publică R163](archive/source-review/R6.2-R7-recovery/R163-PUBLIC-STATE.json). 57 probleme, 30 ID-uri rețete istorice, 23 active/integrate, 48 probe în R163; nu procent compatibilitate. R122 rămâne istoric. Installer universal și rollback fizic necalificate.

**11 decembrie — recuperare bonuri Core 2 R4:** [Surse și bonuri originale auditate](archive/source-review/R4-recovery-20261211/README.ro.md). GG-C2-70 PASS, 71 14/0, 14 patch-uri C2-L1 ordonate și log compilare, flag-uri PCQ/Xgc, lock/log Swift original și matrice Xcode recuperate. AppKit xcodebuild final 3/0; SwiftPM xcodebuild rc74 deschis. GG-C2-68 oprit fără rezultate; rollback neexecutat. Fără calificare fizică sau installer/update nouă.

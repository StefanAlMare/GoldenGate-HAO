# MacBookPro9,1 pe SATA intern · S24

[English](README.md) · [Compilare și revenire](BUILD.ro.md) · [Dovezi](EVIDENCE.json) · [Registrul rețetelor](REGISTRY.json) · [Amprentele surselor](SOURCES.json) · [Cronologie](../CHRONOLOGY.ro.md)

La 20 decembrie 2026, proprietarul a acceptat **S24** pe un singur MacBookPro9,1 cu Golden 26B131. S23 a fost configurația acceptată anterior pe SATA intern. Directorul păstrează numele `s23-source` pentru ca trimiterile verificate să rămână valabile. S24 păstrează libhao L17, K1q și identitatea r5k.

**Avertisment de securitate.** Pe calculatorul testat, AMFI era oprit la nivelul întregului sistem. Protecția întregului Mac este redusă. Rezultatele au valoare de cercetare. Acest reper nu autorizează instalarea, utilizarea în producție sau schimbarea setărilor de securitate.

## Ce s-a schimbat

Soluția anterioară pentru Wi-Fi intervenea asupra `symptomsd`. S23 a introdus în CoreWiFi o dependență slabă pentru metoda lipsă din `CWFNetworkProfile`. [Biblioteca](sources/wifi/gg_cwf_gap.c) păstrează metoda existentă, citește câmpul boolean compatibil dacă îl găsește și întoarce fals în lipsa lui. S24 r1 s-a oprit înainte de scriere. Conform raportului, r2 a restaurat **symptomsd semnat de Apple** și a eliminat legătura `libGGGap`. **CoreWiFi rămâne modificat** și încarcă `libGGCWFGap`. Biblioteca separată `libGGX86ObjCGap` r1 rămâne doar pentru `corespotlightd` și `managedcorespotlightd`. Reconectarea la pornire și la trezire și varianta binară universală au criterii de acceptare separate.

| Probă raportată | Reușite | Eșecuri sau diferențe | Neverificate | Limita rezultatului |
|---|---:|---:|---:|---|
| S20 · L14 | 57 | 1 | 0 | Rezultat negativ. Echipa a retras 34 r3 pentru bugetul de cod. |
| S21 · L16 | 59 | 0 | 1 | Acceptare delimitată a livrării excepțiilor native. Safari a fost închis la a doua probă. |
| S22 · L17 | 61 | 1 | 1 | Proprietarul a acceptat problema reziduală Găsire. Safari a rămas neverificat. |
| S23 · L17 | 13 | 0 | 0 | Incluse în totalul SATA de mai jos. |
| S23 SATA | 20 | 0 | 0 | O singură măsurătoare a indicat 43 de secunde până la WindowServer. |
| **S24 după pornire** | **17** | **0** | **0** | Semnătura Apple, procesul, metoda și legăturile în intervalul observat. |
| **Integritate S24** | **39** | **0** | **17** | Toate cele 17 intrări necitite aparțin Preboot. |

Cele 39 de verificări acoperă 32 de fișiere nominalizate, snapshotul activ, patru snapshoturi păstrate, versiunea sistemului și manifestul AOT. Cele patru nume suplimentare sunt etichete bless. Ultimele două asocieri sunt deduse. Nu am repetat proba fizică și nu am recitit EFI. [Dovezile S19](../s19-source/EVIDENCE.json) rămân disponibile.

## Ce surse corespund S24?

[Manifestul ordonat](REPLAY.json) păstrează 34 r1 în L13. Se aplică [38 r5](sources/runtime/38-GG-HAO-EXCPORT-NATIVE-r5.patch) pentru L16, apoi [30 r1](sources/runtime/30-HAO-MAPPED-ADMIT-r1.patch) pentru L17. Prima modificare adaptează tratarea excepțiilor pentru apelanții nativi din procesele traduse. A doua calculează costul suplimentar al mapării fără să rezerve anticipat memoria pentru toate intrările posibile ale tabelei. Rămâne posibil ca Găsire să depășească limita de memorie. Se exclud [34 r3 retras](history/withdrawn-34-r3), 38 r4 înlocuit și 39 retras. Textele istorice [SATA](sources/history/SATA-r6), [S23](sources/history/S23) și [S24](sources/history/S24) sunt doar pentru analiză. Nu le executați și nu eliminați opririle de protecție.

Registrul cuprinde 69 de înregistrări contabilizate din 96 de rețete, 68 de nume și 68 de căi distincte. Înregistrările 3 și 4 folosesc același patch. G5 aparține adaptorului din cache, iar G6 aparține framebufferului. Ambele poartă același nume în registru. Cei doi candidați rămân inactivi. Clasificarea exprimă evaluarea curentă. Amprenta măsurată identifică binarul.

| Înregistrare | Etichetă istorică | Clasificare curentă |
|---|---|---|
| CPU guard | r1 | r2 |
| x86 Objective-C gap | r0 | r1, două servicii Spotlight |
| NTFS DA guard | r1 | r3, de reconciliat înainte de folosire |
| ASTC | r2 | r3 |

Corespondența surselor cuprinde 45 de originale selectate și verificate de proiectant, 27 de intrări GitHub reverificate aici și 18 poziții derivate cu 13 conținuturi distincte. Pentru ultimul grup s-a verificat numai conținutul derivatelor. Exporturile originale, inventarele și jurnalele private rămân la sursă.

<a name="issues"></a>

## Evoluția problemelor pe acest Mac

Inventarul platformei cuprinde 86 de probleme. Numerotarea locală `GG-ISS` este separată de cea a [registrului comun](../../governance/ISSUES.ro.md). Modificările sunt în [EVIDENCE.json](EVIDENCE.json).

| ID-uri locale | Rezultat și limită |
|---|---|
| 028, 035, 043, 060, 061 | Proprietarul a confirmat funcționarea camerei și a indicatorului, dispariția pâlpâirii și cele două afișări din Vremea. |
| 062, 066 | Metoda lipsă a fost observată în S23/S24. Proprietarul a închis problema repornirii la oprire după propria intervenție EFI. Cauza nu a fost izolată independent. |
| 053, 055, 080 | Găsire rămâne sub observație în utilizare. Plasarea USD rămâne limitată. Verificarea numelor mapate este amânată. |
| 070, 076, 077 | Proprietarul a închis monitorizarea meniurilor Finder și a comportamentului Swift. Întârzierea apelurilor primite cere o nouă măsurare. |
| 078, 082, 083 | Mesaje rămâne nerezolvat, fără legătură demonstrată cu identitatea clientului. Selecția Xcode este confirmată numai în linia de comandă. Identitatea clientului Setări rămâne deschisă. |
| 041, 047, 072, 084, 085 | Curățarea directoarelor temporare rămâne deschisă. Proprietarul controlează EFI. Tratarea excepțiilor are acceptare delimitată la S21. AMFI oprit global rămâne o problemă de securitate. |

**Următoarea verificare.** Comparați un raport autorizat, obținut doar prin citire, pentru cele 17 intrări Preboot cu intrările S4 așteptate. Păstrați pozițiile lipsă ca neverificate. Separat, reconstruiți cele două biblioteci cu uneltele raportate și comparați amprentele integrale înainte de promovare.

## Credite și condiții

StefanAlMare conduce Golden Gate. Claude a furnizat implementarea, iar Current Golden a refăcut lanțul de surse. [lythka și colaboratorii](https://github.com/lythka/hao-runtime/tree/e0422273b6c78d35b065c903c2342cb3205b5286) furnizează runtime-ul HAO sub [licența MIT](../r3-source/export/LICENSES/hao-runtime-e0422273.LICENSE). [KGP / HAO-X299](https://github.com/kgp-macPro/HAO-X299/commit/5f82c2ee) a documentat diagnosticul selectorului 57 și prima deblocare. [Adaptarea Golden Gate](sources/identity/src/gg_aks57.h) păstrează atribuirea. Consultați [licența](../../../LICENSE), [notificările](../../../NOTICE.md) și [condițiile terților](../../LEGAL.ro.md). Comentariile din cod și materialele istorice rămân în limbile originale. Sunt excluse componentele Apple, EFI privat, SDK-urile și inventarele.

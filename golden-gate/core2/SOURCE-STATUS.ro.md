# Starea surselor și publicării

**R348 / R6.28 instalat.** C2N-B + R2 cu UPSTREAM-R1 și pașii C2X aplicați, snapshot `C57D92A6`. [Stare tehnică R10](r10-source/STATUS.ro.md).

**Referință instalată R9 — C2N-B + R2.** Snapshot `5F1B9AA3`, Cryptex `415cc752`. R318 / R6.13 consemnează rezultate fizice delimitate. Acceptanța integrală R2 rămâne deschisă. [Stare, dovezi și compilare R9](r9-source/STATUS.ro.md).

[Construire pas cu pas](BUILD.ro.md) — surse, cerințe, comenzi, rezultate și limite.


Predarea R3 conține seria locală de patch-uri HAO Penryn, surse și șabloane de probe, sursa de referință și modificată a planificatorului WindowServer, rețete de asamblare/diagnostic și fragmente EFI limitate la build. Baza upstream este `lythka/hao-runtime@e0422273b6c78d35b065c903c2342cb3205b5286`; commitul local final `951851083a0c52d66b7d6a276ff25f599c45caaa`. Commiturile locale sunt proveniență, nu linkuri publice funcționale până la publicarea efectivă.

Auditul surselor trebuie să conserve notele MIT upstream și să confirme drepturile pentru adăugirile proiectului și celelalte dependențe. Diff-urile P1/P2/P3/P5 sunt checkpointuri de dezvoltare care se pot suprapune; verifică baza/indexurile și lanțul înainte de a declara reproducerea integrală. Nu aplica orbește toate diff-urile cumulative.

R3 nu include clonele surselor, binarele testate, componentele Apple proprietare, imaginea de disc, kexturile EFI și diagnosticul live privat. Recompilarea exactă independentă nu este demonstrată. Lacunele surselor MBP9,1, inclusiv lowerer-ul moștenit, rămân de reconciliat. Purtătorul WindowServer instalat folosește un `dss_shim` cu un load command; diferențiază codul HAO de purtătorul nativ și auditează proveniența/excepția GG-ARCH-2.3 înainte de a afirma că macOS a rămas integral nemodificat. Boot arguments au fost alese de proprietar; nu descrie politica de securitate ca standard și recuperarea ca integral calificată.

Publică doar sursele proprii și materialul upstream/terț redistribuibil legal. Nu redistribui binare Apple, imagini de disc, EFI complet, identificatori ai mașinii sau jurnale private. Fișierele source-review cu substituții de confidențialitate sunt copii istorice de audit, nu artefactele exacte executate. Fără activare automată ori instalare generală.

## Verificarea independentă a surselor

Arhiva de transfer: 134/134 intrări SHA-256 conforme; 115/115 înregistrări de proveniență conforme. Toate cele 135 de fișiere primite sunt reprezentate în [arhiva de studiu](archive/), inclusiv manifestul de intrare și versiunile istorice. În cele două scripturi de inventar am eliminat payloadul Mach-O compilat încorporat și am dezactivat execuția copiei publice. Sursele probei CPU sunt păstrate. Nu distribuim binare Apple, imagini de disc, EFI personal sau dovezi brute private.

[Inventar public și amprente](PUBLICATION-INTEGRITY.json) · [Manifestul copiei publice](archive/PUBLIC-SHA256SUMS.txt) · [Licența MIT HAO originală](HAO-UPSTREAM-LICENSE).

### Lanț verificat al runtime-ului Penryn

Am extras arhiva upstream deja verificată a runtime-ului e0422273 din exportul R3 și am aplicat, într-un director izolat, aceste patru diferențe, în ordine:

1. [Profil cumulativ Penryn P5](archive/source-review/R3/C2-03/patches/GG-C2-HAO-PROFILE-PENRYN-P5.diff).
2. [VARSNIFF VEX](archive/source-review/R3/C2-03/patches/GG-C2-HAO-VARSNIFF-VEX.diff).
3. [Runtime revizia 2](archive/source-review/R3/C2-03/patches/GG-C2-HAO-RUNTIME-REV2.diff).
4. [Seria Golden Penryn](archive/source-review/R3/C2-05/GG-C2-HAO-GOLDEN-SERIES-PENRYN.diff).

Toate cele 36 de intrări de modificare au preimaginile și postimaginile Git conforme. P1–P3 sunt checkpointuri cumulative istorice, nu patch-uri suplimentare de aplicat peste P5. [Bonul independent](SOURCE-PATCH-VERIFICATION.txt) și [manifestul arborelui reconstruit](CORE2-PENRYN-SOURCE.manifest) permit verificarea sursei. Nu deținem graful Git local sau manifestul complet de referință; nu declarăm reproducerea exactă a commitului local sau a binarului instalat.

[Sursele schedulerului](archive/source-review/R3/C2-06/E0/ws-scheduler/) și [diferența verificată](archive/source-review/CORE2-WINDOWSERVER-SCHEDULER-DELTA.diff) sunt pentru studiu. Fragmentul de pornire (nepublicat) este specific Darwin 27.2.0; nu este EFI-ul utilizatorului și nu este autorizat pentru activare automată. Integrarea carrierului implică o modificare a load command; nu distribuim binarul Apple și nu extrapolăm aprobările proprietarului. Originalele, notificările MIT și licențele terțe sunt respectate.

Toate scripturile istorice rămân documente de cercetare: conțin selectori locali și valori anonimizate, unele pot scrie pe disc. Nu le executa neschimbate. Calificarea unui installer general și reproducerea completă a E0 rămân deschise.

## Predarea R4 — 10 decembrie 2026

80/80 intrări interne SHA-256 verificate, 75 fișiere text arhivate, cinci artefacte compilate excluse. [Arhivă R4](archive/source-review/R4/README.ro.md) · [Inventar de integritate](archive/source-review/R4/PUBLICATION-INTEGRITY.json) · [Matricea afirmațiilor și cererilor exacte de recuperare](R4-CLAIM-EVIDENCE.json) · [Dosar R4](CHECKPOINT-20261210-R4.ro.md). Nu duplicăm sursele comune publicate; recuperăm intrările și bonurile exacte. Nicio activare automată.

## Recuperare incrementală — 10 decembrie 2026

[Seria originală de șapte patch-uri Penryn și manifestele XCRUN](archive/source-review/R4-closure/README.ro.md) · [Inventar de intrare și cereri restante](archive/source-review/R4-closure/INTAKE.json). Cele zece fișiere recuperate selectate au SHA-256 verificat. Lanțul incremental Penryn este compatibil la nivel de identități Git ale celor 27 de fișiere cu seria cumulativă deja verificată. Folosește o singură serie. Trei unelte XCRUN sunt identice cu upstream 52774882. Nu reprezintă o recompilare independentă, acceptanță fizică nouă sau închidere integrală; rapoartele private, producerii și drepturile restante trebuie recuperate. Nicio rețetă nu este promovată pentru activare automată.

## Recuperare R2 — registru R85, 10 decembrie 2026

[Dosarul bilingv cu surse și bonuri](archive/source-review/R4-closure-r2/README.ro.md) · [Inventar per fișier și dispoziție](archive/source-review/R4-closure-r2/R2-INVENTORY.json) · [Reconcilierea manifestului activ](archive/source-review/R4-closure-r2/09-Registru/R85-STATE-RECONCILIATION.json). Recuperate generatoarele SimpleBCM/XCRUN/LS-SLICE, producerul R7R4 și bonuri selectate; corecții LS-SLICE 7+2, patru SIP neatinse; NTFS RW confirmat în bonul de după restart. Registrul are 54 probleme și 22 rețete istorice, nu 22 patch-uri active. Safari navigare rămâne deschisă; captura r1 este probă, nu reparație. Nu se declară reproducerea integrală sau activarea automată.

## R122 — recuperare R6/R6.1

[Surse, dovezi și restanțe](archive/source-review/R6-R122/README.ro.md) · [Matrice](archive/source-review/R6-R122/CLAIM-EVIDENCE.json) · [Integritate](archive/source-review/R6-R122/PUBLICATION-INTEGRITY.json). 95/95 + 7/7 intrări verificate. Rezultatele R6 sunt raportate, nu reproduce integral. Configurațiile EFI și implementarea SimpleBCM sunt retrase din distribuția publică actuală la decizia proprietarului. Referințele istorice sunt supuse acestei politici.

## Recuperare R6.2 / R7, registrul ulterior R163

[Dovezi și contracte recuperate](archive/source-review/R6.2-R7-recovery/README.ro.md) · [Stare delimitată R163](archive/source-review/R6.2-R7-recovery/R163-PUBLIC-STATE.json). Bonurile R6.2 și contractul C2-L1 de construire/ISA sunt recuperate. GG-C2-69: 18/0/1; R7 raportează R6G instalat și verificare 14/0. [Recuperarea R4](archive/source-review/R4-recovery-20261211/README.ro.md) oferă flag-urile exacte PCQ/Xgc, bonurile originale GG-C2-70/71, seria ordonată și logul C2-L1, lock/log/matrice Swift Build. Rebuild independent și rollback fizic rămân deschise. Nicio probă fizică nouă. Scripturile istorice nu constituie admitere instalare.

**SRC-04, 11 decembrie:** arborele Git Swift Build recuperat este disponibil exact din [upstream oficial 2d847030](https://github.com/swiftlang/swift-build/commit/2d847030c63961cb1cf8cbb6ad2bc7245fdfeb09); 1.310/1.310 intrări urmărite concordă. [Verificare](../source-closure/recovery-20261210/SWIFTBUILD-CORE2-UPSTREAM-AUDIT.json). Intrările reale toolchain/compilare/linkare, bonurile și calificarea fizică rămân distincte și deschise.

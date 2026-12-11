# Core 2 R4 — surse și bonuri istorice recuperate

[English](README.md) · [Inventar](INTAKE.json) · [Stare curentă](../../../CURRENT-STATUS.json)

92/92 materiale primite verificate SHA-256 și dimensiune față de manifest; cinci solicitări explicit indisponibile. Nu a fost furnizat checksum extern al ZIP-ului. 85 texte reprezentate public: 73 obiecte noi, șase obiecte existente identice și șase aliasuri. Două binare originale păstrate privat prin identitate, un avertisment cheie SSH reținut, patru fișiere goale reprezentate prin metadate. Redactări: căi proprietar, adresă LAN, identificatori de volum/snapshot din bonul brut și nume locale disc. Scripturile istorice sunt referințe text, nu instrucțiuni de instalare.

| Bon recuperat | Rezultat delimitat |
|---|---|
| [GG-C2-70](70-71/r6g70-20261210-162532.txt) | Aplicare R6G PASS, readback C2-L1/r5g și Cryptex. |
| [GG-C2-71](70-71/verifica71-20261210-170147.txt) | 14/0 după boot; Weather și Photo Booth în viață 60 s, nu acceptanță fundal dinamic/imagine cameră; Find My deschis. Prima tentativă SSH a eșuat la verificarea cheii; original privat. |
| GG-C2-68 | Raport gol, oprit înainte de rezultate. Nu se cere o matrice inexistentă. |
| GG-C2-72/74/74B/79 | 7/0; 33/3; 6/1; 1/3. Două teste Swift Testing PASS în 79. LaunchServices open pentru arm64-only încă FAIL; pornire directă PASS. |
| [GG-C2-81 final](matrice-xcode/rapoarte/xcodebuild81-20261210-211204.txt) | AppKit debug x86_64, release universal și open 3/0; SwiftPM xcodebuild rc74 explicit în afara PASS numărat. |
| [GG-C2-82](proba-82/C2-10-XCODE-REAL/rapoarte/Xcode-Mutare-aplica-20261210-202519/raport.txt) | Mutare 11/0; 19 legături simbolice reorientate. |
| [GG-C2-84](matrice-xcode/rapoarte/cmdb84-aplica-20261210-220201.txt) | PASS_LA_LOGIN, agent instalat; câmpuri goale imediat după SSH. R163 consemnează confirmarea vizuală Build Succeeded 29,7 s, nu bon brut de compilare. Timestampul manifestului e inconsistent cu crearea arhivei; nu îl adoptăm. |

## Proveniență surse și build

- [Log C2-L1](c2l1-r6g/build-c2l1.log) și [head/tree local](git/src-c2l1-head-tree.txt): 14 antete patch ordonate concordă cu logul Git; 26 tranziții index pe 12 căi concordă cu capetele celor două manifeste de 1.089 intrări, fără neconcordanțe. Baza 9518510, head d816081b. Comparație index/manifeste, nu replay independent.
- [Împachetare R6G](c2l1-r6g/run-r6g-20261210-160157/pack.json): readback consemnat 8.170 intrări, zero diferențe conținut; b02727c2 concordă cu bonul aplicării. Nu distribuim imaginea Apple.
- [Flag-uri PCQ/Xgc](gg_pcq_xgc/GG-PCQ-XGC-FLAGS.txt) recuperate prin proiecția transcriptului; SHA-256 binare originale verificate, reconstruirea bit-identică raportată de expeditor, nu executată independent aici. Sursele existente reutilizate prin inventar.
- [Lock Swift Build original](matrice-xcode/swb/Package.resolved) și [log build](matrice-xcode/swb/build.log): șapte dependențe fixate, swift-system 1.9.1, build reușit rc0, digest serviciu instalat a6ae5aa5. Comanda integrală originală și dovada intrărilor locale/generate deschise. Lock-ul MBP9,1 este separat.

## Restanțe

Sursa originală GoldenGateStart indisponibilă în materialele cercetate; [contract și reconstrucție propusă](goldengatestart/GG-C2-P2-5-GOLDENGATESTART.md) nu se prezintă drept original. Jurnalul local Tahoe nu a fost livrat; tee-ul iMac confirmă aplicarea, se recuperează numai câmpuri suplimentare de revenire dacă sunt necesare. Rollback R6G neexecutat. Replay/build independent și calificările funcționale rămân deschise. Fără teste noi pe mașina fizică; fără distribuire EFI, payload Apple sau SimpleBCM restricționat. Numărătorile R163 neschimbate.

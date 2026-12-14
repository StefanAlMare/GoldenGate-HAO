# ASUS P5Q — Core 2 Quad și Kepler

**R348 / R6.28 instalat.** C2N-B + R2 cu UPSTREAM-R1 și pașii C2X aplicați, snapshot `C57D92A6`. [Stare tehnică R10](../../core2/r10-source/STATUS.ro.md).

**Referință instalată R9 — C2N-B + R2.** Snapshot `5F1B9AA3`, Cryptex `415cc752`. R318 / R6.13 consemnează rezultate fizice delimitate. Acceptanța integrală R2 rămâne deschisă. [Stare, dovezi și compilare R9](../../core2/r9-source/STATUS.ro.md).
**Checkpoint istoric — Core 2 R6H.** Citirea live Golden 26B131 confirmă C2-L6 și K1k. Bonul tranzacției indică r5h și selectarea `F4193AEB`; citirea live nu certifică acel snapshot. C2-L6 are 29 PASS / 0 FAIL / 2 INFO în calificarea Swift. R6G/C2-L1/r5g și bonul 14/0 rămân referința anterioară cu calificare mai largă. Camera, AirDrop, Vremea dinamică și revenirea fizică rămân deschise. [R6H](../../core2/r6h-source/STATUS.ro.md)


[English](ASUS-P5Q-Q9300-GTX780Ti.md) · [Catalog](../README.ro.md)

**ASUS P5Q / Core 2 Quad Q9300 / GTX 780 Ti · 8 GB DDR2 · 26B131**

Desktop Golden, login, accelerare grafică, USB 2 și Ethernet/SSH raportate. Profil Penryn HAO autentic; arbore patch-uri verificat offline. 58/58 probe runtime sub Tahoe, nu acceptanță Golden integrală.

R4 raportează recuperarea Wi-Fi, NTFS read-write, xcrun/clang și lansatorului Xcode, precum și eliminarea crash-ului Safari Configurări. La R4, navigarea Safari și JIT JavaScriptCore nativ fără AVX rămâneau deschise (workaround aplicat); camera, performanța, integrarea ARM64 și acceptanța integrală filesystem/toolchain erau de asemenea restante. Vezi R122 mai jos pentru rezultatele delimitate ulterioare. Terminal nu este închis în R4. Consultă cererile exacte de surse și bonuri. [Checkpoint și inventar R4](../../core2/CHECKPOINT-20261210-R4.ro.md).

[Dosarul Core 2](../../core2/README.ro.md) · [Cronologie](../../core2/CHRONOLOGY.ro.md) · [Surse](../../core2/SOURCE-STATUS.ro.md) · [JSON](ASUS-P5Q-Q9300-GTX780Ti.json).

**Un disc. Un OpenCore. Mai multe sisteme de operare.** Golden Gate a fost instalat exclusiv pe fosta partiție Backup, în containerul APFS propriu, lângă macOS Tahoe existent pe același disc fizic. Verificările R3 raportează conservarea celorlalte partiții; proprietarul confirmă mediul de pornire OpenCore comun. Nu este o restaurare a întregului disc. Un grup de volume separat într-un container APFS existent rămâne o destinație distinctă, necalificată încă.

[Captură fizică](../../core2/evidence/README.ro.md) · [Topologie](../../core2/INSTALLATION-LAYOUT.ro.md).

**Stare R122:** Wi-Fi recuperat cu SimpleBCM, implementare nepublicată; Safari și JIT recuperate în domeniul raportat; CoreWiFi/CoreSpotlight restaurate, C/C++/Objective-C raportate funcționale pe trei tipuri de ieșire. Dovada nivelurilor JIT și scrierea NTFS după update rămân deschise. Camera USB, Vremea/compilatorul Metal, Find My, toolchain Swift nativ Intel, aplicațiile ARM64 restante, acceptanța filesystem/recuperare și instalarea reproductibilă rămân deschise. R6G/C2-L1 pregătite, neinstalate. Bonurile brute R6 rămân de recuperat; fără retest independent. [Dosar](../../core2/archive/source-review/R6-R122/README.ro.md).

**Actualizare R7/R163:** R7 raportează R6G/C2-L1 instalate și verificarea 14/0; calificarea C2-L1 18/0/1 este documentată. R163 consemnează compilare Swift în Xcode după login. R6H/C2-L3 rămâne candidat; camera, AirDrop, Find My, Vremea dinamică, DFG/FTL, intrările exacte toolchain restante și recuperarea rămân deschise. Bonurile originale aplicare/verificare R6G recuperate la 11 decembrie (GG-C2-70 PASS; GG-C2-71 14/0); jurnalul original tranzacție Tahoe și rollback-ul fizic rămân deschise. [Dosar recuperat](../../core2/archive/source-review/R6.2-R7-recovery/README.ro.md).

[Baza funcțională actuală](../../source-closure/ACTIVE-BASELINES.ro.md) · [Dovezi R6G recuperate](../../core2/archive/source-review/R4-recovery-20261211/README.ro.md).

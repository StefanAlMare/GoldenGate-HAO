# Core 2 R6H · stare tehnică și limite

[English](STATUS.md) · [Compilare, utilizare și revenire](BUILD.ro.md) · [Extrase din bonurile originale](READBACK.json) · [Coordonare R8](R8-COORDINATION.json) · [Registrul R255 și profilul R6.6](R255-PUBLIC-STATE.json)

Citirea Golden 26B131 confirmă C2-L6 `58200944` instalat. Calificarea Swift izolată a obținut 29 PASS / 0 FAIL / 2 INFO. Citirea anterioară a identificat K1k `e2c16bbb`, iar bonul tranzacției consemnează r5h `3e5e48fd` și selectarea `F4193AEB`. R6G/C2-L1/r5g păstrează bonul istoric separat de 14/0.

| Funcție | Dovadă și restanță |
| --- | --- |
| Compilare nativă pe Penryn | CLT 26.6 izolat, 7 PASS / 0 FAIL, inclusiv C, C++ și Objective-C. Matricea extinsă a obținut 33/36 și 6/7. |
| Xcode și Swift Build | Xcode 27.2 (27B52) a afișat Build Succeeded în 227,9 s pe P5Q, conform predării R8. Serviciul Swift Build nativ Intel cu Swift 6.4.2 a trecut 3/3 probe AppKit. Rezolvarea dependențelor SwiftPM prin xcodebuild a rămas la rc=74 în proba disponibilă. |
| AWDL | Pe P5Q, interfața a revenit în 82 s în starea inițială și în 91 s după oprirea și repornirea Wi-Fi. Testele fizice de transfer AirDrop în ambele direcții rămân deschise. |
| AIR-I16 pe Kepler | Funcțional în proba Core 2 cu K1j. Martorul a avut 17 erori. Cu AIR-I16 activ, proba a avut 0 erori, 17 transformări și 0 refuzuri. Proba MPS cu K1j instalat a trecut. |
| Mini-harta Vremea | Dalele au fost observate punctual. Mini-harta rămâne nerezolvată. K1k-d4 este un diagnostic temporar, cu aplicare consemnată în R8. |
| Intervenții retrase sau respinse | R8 consemnează pornirea Golden pe colecția DYN `85824996` și retragerea ulterioară către E0. USB 1.1 a rămas nefuncțional. K1l a fost respins și a rămas neinstalat. |
| Reproducere C2-L6 | Legarea celor 65 de obiecte originale reproduce digestul instalat. Reproducerea integrală din surse rămâne deschisă. |
| Găsire | 36 terminări în raportul ulterior. Deschis. |
| modelmanagerd | Dezactivat și absent în domeniul observat, zero evenimente. Cauza și reparația de sistem rămân deschise. |
| Cameră, AirDrop și EFI | Nu au apărut probe fizice Core 2 noi pentru imagine, transfer sau EFI. |
| Revenire | Referința anterioară este R6G. Harta completă a componentelor instalate și revenirea fizică rămân deschise. |

R163 rămâne reperul istoric de 23 de intrări active sau integrate din 30. Proiecția R255 publică 69 de probleme și 39 de rețete. Cele 24 marcate active sau active în runtime sunt stări din registru. [Bonurile R6G](../archive/source-review/R4-recovery-20261211/README.ro.md)

Raportul ulterior R265 păstrează totalul de 69 de probleme și descrie K1k-d6 ca diagnostic temporar. Reconcilierea versiunii cere registrul R265 original. [Index tehnic pe ID](../CURRENT-STATUS.json) · [Producător Swift Build](SWIFTBUILD-PROVENANCE.json).

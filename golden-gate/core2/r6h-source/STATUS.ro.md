# Core 2 R6H · stare tehnică și limite

[English](STATUS.md) · [Compilare, utilizare și revenire](BUILD.ro.md) · [Extrase din bonurile originale](READBACK.json)

Citirea Golden 26B131 confirmă C2-L6 `58200944` și K1k `e2c16bbb` pe Core 2. Bonul tranzacției consemnează r5h `3e5e48fd` și selectarea `F4193AEB`. Citirea live nu certifică snapshotul, iar ceasul de pornire este nesigur. Calificarea Swift izolată are 29 PASS / 0 FAIL / 2 INFO. R6G/C2-L1/r5g are bonul istoric separat de 14/0.

| Funcție | Dovadă și restanță |
| --- | --- |
| Grafică și Vreme | K1k recompilat bit cu bit. Dalele hărții Vreme au fost observate pe Core 2. Vremea dinamică cere o probă dedicată. |
| Găsire | 36 terminări în raportul ulterior. Deschis. |
| modelmanagerd | Dezactivat și absent în domeniul observat, zero evenimente. Cauza și reparația de sistem rămân deschise. |
| USB 1.1 și R-DINAMIC-1 | Bonuri de aplicare separate. Fără verdict funcțional sau de revenire. |
| Cameră, AirDrop și EFI | Nu au apărut probe fizice Core 2 noi pentru imagine, transfer sau EFI. |
| Revenire | Referința anterioară este R6G. Harta completă a componentelor instalate și revenirea fizică rămân deschise. |

R163 este ultimul registru disponibil. Cele 23 de intrări active sau integrate din 30 istorice se referă la acel registru. [Bonurile R6G](../archive/source-review/R4-recovery-20261211/README.ro.md).

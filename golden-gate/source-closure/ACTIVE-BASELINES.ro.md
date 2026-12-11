# Bazele HAO funcționale actuale

[English](ACTIVE-BASELINES.md) · [Index prelucrabil automat](ACTIVE-BASELINES.json) · [Completarea surselor](README.ro.md) · [Ghid de construire](../BUILD-GUIDE.ro.md)

Decizia permanentă a proprietarului din 11 decembrie 2026 prioritizează reproductibilitatea sistemului funcțional actual. Separați ultima referință recuperabilă calificată în domeniul demonstrat, readback-ul efectiv instalat, candidații experimentali și cercetarea istorică. Sursa recuperată sau un build izolat nu califică singure sistemul actual pentru instalare.

| Platformă | Ultima stare documentată detaliat | Dovezi acceptate și lacuna curentă |
|---|---|---|
| MBP9,1 | [S8 77A5E856](../build-e/s8-source/STATUS.ro.md), L6 / r5h / K1h / Cryptex S4, 51 de înregistrări contabilizate | 43 PASS / 1 FAIL. Vremea integral și AirDrop RX confirmate în S8. AirDrop TX confirmat ultima dată în S6. Finder GG-ISS-070 și opririle jetsam rămân deschise. |
| Core2 | R6G / C2-L1 / r5g; R163: 23 identificatori activi/integrați din 30 istorici | GG-C2-70 PASS și GG-C2-71 14/0 recuperate. R6H/C2-L3 rămâne candidat la acest checkpoint. Rollback fizic și mapare/reconstruire integrală a purtătorilor curenți per ID rămân deschise. |

[Tranzacția ulterioară S9](../build-e/s9-source/STATUS.ro.md) a selectat `C717523B` pentru pornire. Bonul după pornire și registrul S9 rămân în verificare.

Numărătorile sunt înregistrări de inventar, nu reparații integral calificate. Indexul leagă familiile de surse de contractele existente de construire și lacunele SRC; nu afirmă reproductibilitatea tuturor rețetelor. Fără certificare de release instalabil.

Fiecare handover Installer declanșează reconcilierea imediată a deltei rețetei/sursei/compilării/readback-ului și dovezilor funcționale, și integrarea cumulativă prin mecanismul HAO existent installer/update/repair. Păstrează un predecesor acceptat recuperabil, reutilizează dovezile PASS neschimbate, califică regresiile afectate și recuperarea și publică delta GitHub bilingvă verificată, cu instrucțiuni de construire/utilizare. Lacunele istorice rămân consemnate; nu blochează decât dacă sunt necesare unui producător activ. Reconstrucția funcțională este permisă cu proveniență transparentă și echivalență verificată.

[Contracte construire MBP9,1](../build-e/s3-k1g-source/BUILD.ro.md) · [Contracte construire Core2](../core2/BUILD.ro.md) · [Handover](../governance/HANDOVER.ro.md). Dovezile următoare necesare: registrul filesystem reconciliat de la Installer MBP9,1 și ultima mapare/delta a purtătorilor activi de la Installer Core2. Calificarea independentă a construirii și recuperării rămâne deschisă.

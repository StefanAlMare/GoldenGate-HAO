# Bazele HAO funcționale actuale

**Referință instalată curentă — C2N-B + R2.** Snapshot `5F1B9AA3`, Cryptex `415cc752`. R318 / R6.13 consemnează rezultate fizice delimitate. Acceptanța integrală R2 rămâne deschisă. [Stare, dovezi și compilare R9](../core2/r9-source/STATUS.ro.md).

[English](ACTIVE-BASELINES.md) · [Index prelucrabil automat](ACTIVE-BASELINES.json) · [Completarea surselor](README.ro.md) · [Ghid de construire](../BUILD-GUIDE.ro.md)

Decizia permanentă a proprietarului din 11 decembrie 2026 prioritizează reproductibilitatea sistemului funcțional actual. Separați ultima referință recuperabilă calificată în domeniul demonstrat, readback-ul efectiv instalat, candidații experimentali și cercetarea istorică. Sursa recuperată sau un build izolat nu califică singure sistemul actual pentru instalare.

| Platformă | Ultima stare documentată detaliat | Dovezi acceptate și lacuna curentă |
|---|---|---|
| MBP9,1 | [S12 acceptat / S14 instalat](../build-e/s14-source/STATUS.ro.md) | S12 81/0/0. S14 44/2/0, 56 rețete contabilizate local și 78 de probleme. Întârzierea ISS-076 și revenirea fizică rămân deschise. |
| Core2 | [C2N-B + R2 instalat](../core2/r9-source/STATUS.ro.md) | R318 / R6.13. PATCH-043…046 instalați cu rezultate delimitate. Acceptanța integrală și revenirea fizică rămân deschise. |

Checkpointuri istorice · [MBP9,1 S8](../build-e/s8-source/STATUS.ro.md) · [S9](../build-e/s9-source/STATUS.ro.md) · [S10](../build-e/s10-source/STATUS.ro.md) · [S11](../build-e/s11-source/STATUS.ro.md) · [Core 2 R6H](../core2/r6h-source/STATUS.ro.md).

Numărătorile sunt înregistrări de inventar, nu reparații integral calificate. Indexul leagă familiile de surse de contractele existente de construire și lacunele SRC; nu afirmă reproductibilitatea tuturor rețetelor. Fără certificare de release instalabil.

Fiecare handover Installer declanșează reconcilierea imediată a deltei rețetei/sursei/compilării/readback-ului și dovezilor funcționale, și integrarea cumulativă prin mecanismul HAO existent installer/update/repair. Păstrează un predecesor acceptat recuperabil, reutilizează dovezile PASS neschimbate, califică regresiile afectate și recuperarea și publică delta GitHub bilingvă verificată, cu instrucțiuni de construire/utilizare. Lacunele istorice rămân consemnate; nu blochează decât dacă sunt necesare unui producător activ. Reconstrucția funcțională este permisă cu proveniență transparentă și echivalență verificată.

[MBP9,1](../build-e/s10-source/BUILD.ro.md) · [Core 2](../core2/r6h-source/BUILD.ro.md)

[Trasee de reproducere și lacune](FUNCTIONAL-REPRODUCTION.ro.md)

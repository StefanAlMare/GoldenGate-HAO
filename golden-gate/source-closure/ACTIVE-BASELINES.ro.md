# Bazele HAO funcționale actuale

[Installer E2 · De la USB virtual la desktop](../installer/e2-source/STATUS.ro.md) · [Compilare, testare și revenire](../installer/e2-source/BUILD.ro.md) · [Cronologie](../installer/CHRONOLOGY.ro.md) · [Dovezi](../installer/e2-source/EVIDENCE.json)

Exclusiv VM. Au fost necesare OpenCore separat și o repornire. Eliberarea dispozitivelor a eșuat la două verificări simulate de siguranță.

[MBP9,1 S24 · SATA intern](../build-e/s23-source/README.ro.md) · [Compilare, integrare, verificare și revenire](../build-e/s23-source/BUILD.ro.md)

**Referință Core2 confirmată — R434 / R6.73.** R8 pornește cu harta USB anterioară. R9 a fost reinstalat și așteaptă acceptanța după pornire. [Stare R11](../core2/r11-source/STATUS.ro.md) · [Compilare și revenire](../core2/r11-source/BUILD.ro.md).

[English](ACTIVE-BASELINES.md) · [Index prelucrabil automat](ACTIVE-BASELINES.json) · [Completarea surselor](README.ro.md) · [Ghid de construire](../BUILD-GUIDE.ro.md)

Decizia permanentă a proprietarului din 11 decembrie 2026 prioritizează reproductibilitatea sistemului funcțional actual. Separați ultima referință recuperabilă calificată în domeniul demonstrat, readback-ul efectiv instalat, candidații experimentali și cercetarea istorică. Sursa recuperată sau un build izolat nu califică singure sistemul actual pentru instalare.

| Platformă | Ultima stare documentată detaliat | Dovezi acceptate și lacuna curentă |
|---|---|---|
| MBP9,1 | [S24](../build-e/s23-source/README.ro.md) · [S23](../build-e/s23-source/EVIDENCE.json) | 17/0/0 după pornire. 39/0/17 la integritate. Revenirea fizică rămâne nevalidată. |
| Core2 | [R434 / R6.73](../core2/r11-source/STATUS.ro.md) | R8 confirmat. R9 reinstalat, fără acceptanță după pornire. |

Checkpointuri istorice · [MBP9,1 S8](../build-e/s8-source/STATUS.ro.md) · [S9](../build-e/s9-source/STATUS.ro.md) · [S10](../build-e/s10-source/STATUS.ro.md) · [S11](../build-e/s11-source/STATUS.ro.md) · [Core 2 R6H](../core2/r6h-source/STATUS.ro.md).

Numărătorile sunt înregistrări de inventar, nu reparații integral calificate. Indexul leagă familiile de surse de contractele existente de construire și lacunele SRC; nu afirmă reproductibilitatea tuturor rețetelor. Fără certificare de release instalabil.

Fiecare handover Installer declanșează reconcilierea imediată a deltei rețetei/sursei/compilării/readback-ului și dovezilor funcționale, și integrarea cumulativă prin mecanismul HAO existent installer/update/repair. Păstrează un predecesor acceptat recuperabil, reutilizează dovezile PASS neschimbate, califică regresiile afectate și recuperarea și publică delta GitHub bilingvă verificată, cu instrucțiuni de construire/utilizare. Lacunele istorice rămân consemnate; nu blochează decât dacă sunt necesare unui producător activ. Reconstrucția funcțională este permisă cu proveniență transparentă și echivalență verificată.

[MBP9,1](../build-e/s10-source/BUILD.ro.md) · [Core 2](../core2/r6h-source/BUILD.ro.md)

[Trasee de reproducere și lacune](FUNCTIONAL-REPRODUCTION.ro.md)

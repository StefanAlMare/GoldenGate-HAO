# MBP9,1 — R2 / S4 dosar surse candidat

[Construire pas cu pas](BUILD.ro.md) — surse, cerințe, comenzi, rezultate și limite.


[English](README.md) · [Predare surse R1](../s3-k1g-source/README.ro.md) · [Completare surse](../../source-closure/SOURCE-CLOSURE.json)

**Checkpoint: 10 decembrie 2026, 20:45 EET. Surse de cercetare, nu release.**

K1g 46BA8228 rămâne instalat și neacceptat pentru fundalul dinamic Vremea. S3 păstrează acceptanța delimitată 23/0/2. Mutarea Xcode pe Data este confirmată de proprietar (594 legături, tranzacție PASS 11/0; Command+B reconfirmat, anterior 112,8 s). AirDrop MBP→iMac funcționează; sensul invers rămâne deschis. Adaptorul S4, L2, r5h și OBJC-GAP r1 sunt candidați calificați privat, nu un S4 instalat. AIR 19/19 reprezintă calificare sintetică, nu acceptanța shaderelor reale Vremea.

| Material | Surse / dovezi |
|---|---|
| L2 | [Patch 22](patches/etapa2/libhao/22-HAO-PLANWORD-GUARD-r1.patch) · [Contract construire](build-contracts/etapa2/l2/GG-L2-Construire.command) · [Reproducere sursă ordonată](../reproduction/RUNTIME-REPLAY.json) |
| S4 AIR | [Surse adaptor](sources/etapa2/adapter-s4/) · [Probă izolată](sources/vreme-r5-air-amp/src/gg_amp_test.c) |
| r5h | [Deltă](patches/etapa2/build/r5h/r5g-la-r5h-gg_cache_provider.diff) |
| OBJC-GAP | [Sursă](sources/etapa2/objcgap-r1/gg_x86_objc_gap.c) |
| Xcode | [Contract portabil](evidence/etapa2/xcode-real/GG-XCODE-REAL-LOCATION-r1-Rezumat-Portabil.md) · [Revenire](ROLLBACK.md) |
| Registre istorice | [JSON](evidence/registry/GG-PATCH-REGISTRY-R1.json) · [Generator](generators/registry/) |

Contabilizare arhivă: 139 fișiere publicate exact, 21 căi alias și 31 materiale păstrate privat; o listă checksum rădăcină originală. Reconstrucția aliasurilor cere verificarea digesturilor; utilitarul copiază exclusiv aliasurile într-un arbore nou de examinare. Vezi cele patru manifeste de integrare, handoverul original și matricea afirmațiilor. Dovezile brute private nu sunt substituite cu hashuri ale unor fișiere goale fără legătură. Fără binare Apple, EFI sau implementarea SimpleBCM restricționată.

[HANDOVER](HANDOVER.md) · [CURRENT-STATE](CURRENT-STATE.json) · [CLAIM-EVIDENCE](CLAIM-EVIDENCE.json) · [MISSING](MISSING.md) · [Inventar aliasuri](../reproduction/R2-ALIASES.json).

Limită de reproducere: scripturile istorice folosesc căi locale și identități specifice tranzacției. Sunt dovezi, nu comenzi de instalare portabile. Constructorul S4 r2 efectiv, bonurile cache/tranzacție finalizate și acceptanța fizică nu sunt incluse în R2; handoverul ulterior de spațiu raportează relocarea intrărilor și corecția constructorului. Păstrează intrările originale și perechile rollback.

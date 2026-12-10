# GG-MBP91-HANDOVER-R2 · Predare MBP91 (de la GG-MBP91-SOURCE-CLOSURE-R1 + AUDIT-A1 până la 10.12.2026 20:45)

**Etichetă:** MBP91 · **De la:** Claude, dezvoltare Golden Gate · **Către:** ChatGPT, Installer MBP9,1 · **Referință GitHub:** `66eebf67` (doar citire; nicio scriere GitHub) · **Se citește împreună cu:** GG-MBP91-SOURCE-CLOSURE-R1 (zip 456e78d9…) și AUDIT-A1.

**Registre incluse (versiunile curente, în `evidence/registry/`):**
- `GG-PATCH-REGISTRY` R1, regenerat 10.12 20:45: **65 de probleme, 64 de rețete, 49 contabilizate active** (R1 avea 62 / 62 / 48).
- `GG-HW-PROFILE-APPLE-MacBookPro9,1` R1, pornire 46BA8228.
- `GG-MANIFEST-MBP91` R1, pe 46BA8228 (neschimbat de la R1: nimic nou instalat).
- Generatorul și pașii de actualizare (`upd_*.py`) sunt în `generators/registry/`.

## 0. Pe scurt

- **Starea reală:** MBP91 pornește tot din **46BA8228 (K1g = S3 CC484768 + libGGKeplerFramebuffer K1g)**, pornit 10.12 16:54. **Nimic nu s-a instalat pe sistem de la R1.** Singura schimbare pe MBP91 e pe Data: Xcode real mutat (GG-XCODE-REAL-LOCATION r1, reversibil, cu jurnal de anulare).
- **K1g: NEACCEPTAT** pentru fundalul Vremii (cauza nu e în K1g: `air.amplification_id` refuzat de compilatorul GeForce; 28 de compilări eșuate de la pornire, toate din Vremea). Reparația e în S4.
- **S4 (o singură tranzacție: Cryptex + snapshot, un singur GO al lui Alex) — pregătit, NEINSTALAT:**
  - adaptorul S4 cu GG-LEGACY-METAL-AIR-AMPLIFICATION r1: **PASS privat** 20:32, 6fb542f6 / UUID 4DEF3949;
  - identitatea **r5h** (admite 4DEF3949): **PASS** 20:37, 3e5e48fd; r5g reconstruită = instalată (rețeta reprodusă bit cu bit);
  - libhao **L2** = L1 + patch 22 GG-HAO-PLANWORD-GUARD r1 (ISS-056, AirDrop iMac → MacBook): **construit și calificat privat**, 86be8804 / F802E94D;
  - **GG-HAO-X86-OBJC-GAP r1** (ISS-062, symptomsd): **PASS privat**, e047a436 / A6AE09F3;
  - cache-ul S4 + os.dmg + fișierul de șiruri al jurnalului (ISS-057): scriptul `GG-S4-Construire` ca74aa49 e gata, **NERULAT: lipsă de spațiu pe iMac** (66 GB liberi, cere 80).
- **Cerere de curățenie (de decis de tine sau de Alex, NIMIC șters):** două construcții S3 intermediare, 55 GB fiecare, vezi §5 și `CLEANUP-REQUEST.md`.
- **Închise de la R1:** ISS-020 (⌘B 112,8 s, confirmat și după mutare), ISS-023, ISS-042, ISS-054 (Alex), ISS-064 (nou și rezolvat: Xcode dublat în Dock). ISS-053 urmărit (0 de la pornire).
- **Deschise:** ISS-056, 057, 060, 062 (reparațiile în S4), ISS-061 (decis după S4), ISS-063 (logd_reporter, probă pe S4), ISS-009 (limită cunoscută).

## 1. Cronologie (ore locale, UTC+2)

| Oră | Ce | Rezultat | Dovadă |
|---|---|---|---|
| 17:07 / 17:25 | GG-K1g-Dupa r1 și r2 | r1 INVALID (ora pornirii 1970); r2 FAIL = fals pozitiv (.diag); fundalul lipsește; 25× „Unhandled metadata type: air.amplification_id” în Weather/VFX | `evidence/vreme-r4-k1g/rapoarte/Dupa-K1g-*`, `jurnal/Jurnal-K1g-20261210-172540.txt`; scripturile în `sources/vreme-r4-k1g/` |
| 17:37 | GG-VFX-Date (doar citire) | VFX default.metallib cere amplification (19); compilatorul 3802 nu o tratează; date strânse pentru reparație | `evidence/vreme-r4-k1g/rapoarte/VFX-Date-20261210-173700/` |
| 17:56–18:00 | GG-S3-Inventar | AirDrop MacBook → iMac merge; iMac → MacBook: sharingd cade (ISS-056); symptomsd 70 căderi/48 h (ISS-062); logd_reporter 1 cădere (ISS-063); python3 CLT OK | `evidence/etapa2/rapoarte/S3-Inventar-20261210-175627/` (.ips redactate) |
| 18:14–18:21 | GG-AMP-Test (iMac, LLVM 3802 copiat, privat) | **PASS 19/19**: clona AIR cu id 0 / count 1 trece verificatorul LLVM, idempotentă, refuză intrările malformate | `evidence/vreme-r5-air-amp/rapoarte/AMP-Test-20261210-182128/`, `sources/vreme-r5-air-amp/` |
| 18:40–18:54 | GG-S4-Date r1–r3 (doar citire, gg_wifisel) | ISS-062 dovedit: `-isConnectivityAssistEnabled` lipsește în felia x86_64 CoreWiFi; jurnalele sharingd / logd_reporter | `evidence/etapa2/rapoarte/S4-Date-*`, `sources/etapa2/GG-S4-Date.command`, `tools/gg_wifisel.m` |
| 19:01 | GG-S4-Privat (prima rulare) | PASS (adaptor 30e745cf / 14B220E6, cu pagina = sysconf) | `evidence/etapa2/rapoarte/S4-Privat-20261210-190131/` |
| 19:15–19:40 | Analiza statică L1 (ISS-056) + patch 22; Alex alege „Gardă sistemică în S4” | `patches/etapa2/libhao/22-HAO-PLANWORD-GUARD-r1.patch` 99ebb7c5 | registru ISS-056 / GG-HAO-PLANWORD-GUARD |
| 19:18–19:39 | GG-L2-Construire r1 | 30 PASS / 1 FAIL fals (numărătoarea alarmelor prindea linia comenzii `log show`); real 0 alarme; r2 corectează filtrul | `evidence/etapa2/rapoarte/L2-Construire-20261210-191814.txt`, `build/L2-candidat.txt`, `build-contracts/etapa2/l2/` |
| 19:36 | Alex: „Rețea există și găsește computerele” | ISS-054 REZOLVAT | registru |
| 19:48 / 20:04 | GG-Verificari-Acum r2 / r3 | r2 invalid (ora pornirii 1970); r3: ⌘B, Metal (1117 linii, doar Vremea eșuează), ISS-053 0 căderi, xcodebuild SwiftPM rc=74 = ISS-009 | `evidence/etapa2/rapoarte/Verificari-*` |
| 19:51 | Alex: „Build succeed 112,8 secunde” | ISS-020 | registru |
| 19:54–20:13 | Xcode dublat în Dock: diagnostic + referințe | Dock ignoră ascunderea și Spotlight; contează locul pachetului | `evidence/etapa2/rapoarte/Xcode-Dublura-*`, `Xcode-Referinte-*` |
| 20:14 | GG-SecAgent-Acum | FARA_DATE; ISS-023 închis pe dovezi (eșecurile nu se cachează; înainte 90/90) | `evidence/etapa2/rapoarte/SecAgent-20261210-201445/` |
| 20:16–20:22 | GG-Xcode-Mutare (Data, reversibil) | PASS 11/0: 594 de legături, LaunchServices, `xcodebuild -version` = 27.2; jurnal de anulare | `evidence/etapa2/rapoarte/Xcode-Mutare-aplica-20261210-201635/`, `sources/etapa2/xcode-real/` |
| 20:24 / 20:32 | Alex: duplicatul a dispărut, Xcode pornește; ⌘B merge după mutare | ISS-064 REZOLVAT, ISS-020 reconfirmat | registru |
| 20:32 | GG-S4-Privat (după corecția paginii = 4096) | **PASS 0 eșecuri**: adaptor S4 6fb542f6 / 4DEF3949; OBJC-GAP r1 e047a436 | `evidence/etapa2/rapoarte/S4-Privat-20261210-203228/` |
| 20:35–20:37 | GG-S4-Identitate | **PASS 12/0**: r5h 3e5e48fd; r5g reprodusă = instalată | `evidence/etapa2/rapoarte/S4-Identitate-20261210-203528.txt`, `patches/etapa2/build/r5h/` |
| 20:38 | GG-S4-Construire pregătit | nerulat: 66 GB liberi < 80 GB | `build-contracts/etapa2/GG-S4-Construire.command` |
| 20:40 | Lista unică S4 R2 | — | `evidence/etapa2/GG-S4-Lista-Unica-R2.md`, `s4-plan/` |

## 2. Etape (pe componentă)

| Componentă | Verificarea sursei | Reconstruirea binarului | Testarea izolată | Acceptanța fizică | Calificarea installerului |
|---|---|---|---|---|---|
| adaptor S4 6fb542f6 / 4DEF3949 | DA (`sources/etapa2/adapter-s4/`, diff față de S3: +air_amplification.h, +1 linie în adapter.m și compiler_guard.h) | GG-S4-Privat pe iMac | AMP-Test 19/19 (LLVM 3802), S4-Privat PASS | NU (neinstalat) | NU (GG-S4-Construire nerulat) |
| identitate r5h 3e5e48fd | DA (diff r5g→r5h, 3 rânduri) | GG-S4-Identitate pe MBP91; r5g reprodusă bit cu bit | admite toate UUID-urile vechi + 4DEF3949; aceleași 22 exporturi | NU | NU |
| libhao L2 86be8804 / F802E94D | DA (arbore c3c11435 + 22 = 63830ec8) | GG-L2-Construire pe MBP91 | ERRBOX, GENRES, 07, USDZ; 894/894 exporturi L1 + 6 noi; 0 alarme | NU | NU |
| OBJC-GAP r1 e047a436 / A6AE09F3 | DA (`sources/etapa2/objcgap-r1/`) | GG-S4-Privat | tabelă verificată; dovada selectorului lipsă (gg_wifisel) | NU | NU |
| Xcode real mutat (Data) | DA (`sources/etapa2/xcode-real/`) | — | — | **DA** (Alex 20:24 și 20:32) | — (Data, nu snapshot) |

## 3. Corecții de registru de la R1

- Noi: ISS-063 (logd_reporter), ISS-064 (Xcode dublat, REZOLVAT); rețetele GG-HAO-PLANWORD-GUARD (candidat S4, necontabilizat) și GG-XCODE-REAL-LOCATION (ACTIV, contabilizat ⇒ 49).
- Actualizate: ISS-009, 020, 023, 042, 053, 054, 056, 057, 060, 061, 062.
- Pașii: `upd_srcb.py`, `upd_planword.py`, `upd_s4lista.py`, `upd_cmdb.py`, `upd_s4priv2.py` (+ cei dinainte).

## 4. Ce conține pachetul

- `sources/`: adapter-s4, objcgap-r1, r5h, scripturile de probă (S4-Date, S4-Privat, S4-Identitate, Verificari, SecAgent, Xcode-*), K1g-Dupa r2, VFX-Date, AMP-Test + gg_amp_test.c.
- `patches/`: 22-HAO-PLANWORD-GUARD r1; diff r5g→r5h.
- `build-contracts/`: GG-L2-Construire r2, GG-S4-Construire r1.
- `evidence/`: rapoartele de mai sus (redactate), .ips (sharingd, symptomsd, logd_reporter), registrul curent.
- `s4-plan/`: lista unică S4 R1 (18:20, înlocuită) și R2 (20:40).
- `CURRENT-STATE.json`, `CLAIM-EVIDENCE.json`, `MISSING.md`, `ROLLBACK.md`, `CLEANUP-REQUEST.md`, `FILE-INVENTORY.tsv`, `ALREADY-PUBLISHED.tsv`, `REDACTIONS.json`, `SHA256SUMS.txt`.
- Colectorul: `generators/source-closure-tools/` (cel din R1 + filtru: doar fișierele schimbate după 10.12 17:00 locală).

Binarele GG (adaptor S4, r5h, L2, OBJC-GAP r1) apar doar cu SHA-256. Redactarea e cea din R1. Nu sunt incluse: EFI, kext-uri, binare Apple, cache-uri, os.dmg.

## 5. Cerere: ștergerea a două construcții S3 intermediare (NIMIC șters)

`GG-S4-Construire` cere 80 GB liberi pe iMac; sunt 66. Propun ștergerea:

| Dosar | Mărime | De ce se poate șterge | Referințe |
|---|---|---|---|
| `GG-ETAPA2/run-s3-20261210-015726` | 55 GB | prima construire S3 r2 (adaptor cu defectul „PThread Corruption”), înlocuită; calificarea ei a picat (r2b/r2c) | doar GG-S3-Calificare-r2 (istoric) |
| `GG-ETAPA2/run-s3-20261210-105948` | 55 GB | a doua construire S3 r2, înlocuită de 120349 | niciuna |

Rămân: `run-s3-20261210-120349` (S3 instalat, cache CFA34DA5) și `run-s2-20261209-204231` (S2, revenirea Cryptex). Decizia și comanda exactă vin de la tine sau de la Alex. Detalii în `CLEANUP-REQUEST.md`.

## 6. Pasul tehnic următor

1. Curățenia de mai sus, decisă de voi.
2. `GG-S4-Construire` (iMac, ~1 h, fără instalare) → cache S4 + uuidtext + os.dmg.
3. Motorul GG-SNAPSHOT-S4 (de scris): r5h, L2, OBJC-GAP r1 + încărcarea în symptomsd; apoi GG-S4-Calificare privată pe MBP91.
4. GO de la Alex → GG-S4-Instalare → acceptanța (lista D din lista unică R2).

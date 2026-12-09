# libhao/ — patch-urile GG pentru libhao (nucleul HAO)

**Baza:** upstream `hao-runtime` e0422273. Arhiva sursă nu e inclusă: sha256 be131f4c…, licență MIT; se găsește în `GG-R3-SOURCE-EXPORT` și pe iMac la `GG-R3-UPSTREAM/R3-sursa/`. Peste ea se aplică seria R3 (01–05), în ordine, cu `patch -p1`. Rezultatul e arborele **R3 full c8fca352** (imaginea d8a7b8c5).

Digestul unui arbore (exclude `build/`):
```
find . -type f ! -path './build/*' -print0 | sort -z | xargs -0 shasum -a 256 | shasum -a 256
```

| Ordine | Patch | Stare | Arbore după |
|---|---|---|---|
| 01–05 | `serie-R3/` | **INSTALAT** (R3, din 07.12) | c8fca352 |
| 06 | `instalat/06-GENRES-BARE-r1.patch` | **INSTALAT** în 46C43500 (libhao 17cf46cb); insuficient pentru AirDrop | — |
| 07 | `candidati/07-STUB-BINDER-QUIET-r1.patch` (44704b34) | CANDIDAT (ISS-030), neinstalat | R3+06+07 (`R3-06-07.manifest`) |
| 08 | `ramura-usdz/08-CXXSTR-VEC-r1.patch` (14ca3a53) | doar în probe (USDZ) | 79f636f1 (S2) |
| 08 (!) | `ramura-airdrop/08-ERRBOX-XI-r1.patch` (597a63fb) | CANDIDAT (AirDrop, ISS-036/039) | 759582b0 |
| 09 | `ramura-usdz/09-CXX-TYPEINFO-r1.patch` (d5cf2fdd) | doar în probe; PASS în r2–r7 | f677e2f2 (S2b) |
| 10 r4 | `ramura-usdz/10-USD-GUEST-r4.patch` (1e4488cd) | doar în probe | — |
| 11 | `ramura-usdz/11-SWIFT-LAYOUT-STATE-r1.patch` (56a6c236) | doar în probe; PASS în r5–r7 | d49a6880 (S2e = …+10 r4+11) |
| 12 | `ramura-usdz/12-OBJC-DATA-MASK-r1.patch` (cedcc836) | doar în probe (r7) | — |
| 13 | `ramura-usdz/13-DYLD-IMAGE-NOTIFY-r1.patch` (4a451966) | doar în probe (r7); **neexersat** (0 înregistrări) | — |
| 14 | `ramura-usdz/14-OBJC-BATCH-PREPARE-r1.patch` (063f1b6f) | doar în probe (r7) | 498bb74b (S2f) |

**Coliziune de numerotare:** există două patch-uri „08”, ramuri paralele peste R3+06+07. La combinare trebuie renumerotate (de exemplu ERRBOX-XI după 14) și recalificate împreună.

Ordinea pentru ramura USDZ: `patch -p1` cu 06, 07, 08-CXXSTR-VEC, 09, 10 r4, 11, 12, 13, 14. Testele `teste/T-*` (nelivrate) se aplică doar în construirile de probă (de exemplu S2fT = S2f + T-GUEST-STIVA, ca8333e9).

Verificat local: patch-urile se aplică curat în ordine. Compilarea s-a făcut cu clang, ținta x86_64-apple-macos13.0, SDK MacOSX14.5, fără avertismente noi.

## Subfoldere
- `candidati/`
- `instalat/`
- `ramura-airdrop/`
- `ramura-usdz/`
- `retrase/`
- `serie-R3/`
- `teste/`

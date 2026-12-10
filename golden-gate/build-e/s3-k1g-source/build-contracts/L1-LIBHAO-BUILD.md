# Contract de construire · libhao L1 (MBP91, instalat în S3)

**Ținta:** `libhao.dylib` fbafeff519f3d2ef6b3f75645bdc040cfd09e90d48cfe76d37760953f739d603, 4.861.280 B, UUID E1F74400-F2CF-3577-A396-C5C3E499BB8E. Hardware: orice Mac x86_64 cu HAO pe macOS 27.2.1 26B131. Cod comun HAO, fără parte specifică MBP91.

## 1. Sursa (verificarea sursei)

1. Arhiva originală `hao-runtime-e0422273.tar.gz`, SHA-256 `be131f4c53cc6230a53c22d1419fceae5d9004ed7e1096524b2c3c610a3c3683`. Se ia din exportul R3 publicat (`golden-gate/build-e/r3-source`).
2. Seria R3 01–05 (`golden-gate/build-e/r6e-source/export/libhao/serie-R3/SERIES`), aplicată în ordine. Rezultă arborele R3 `c8fca352a21aae9354fcf1e467a64e8424784d891e626fc353e5ce88752c4a6f`.
3. Se aplică apoi, în ordinea de mai jos, cu `patch -p1 --fuzz=0 --no-backup-if-mismatch`:

| Nr | Fișier | SHA-256 (prefix) | Unde |
|---|---|---|---|
| 06 | 06-GENRES-BARE-r1.patch | 62e038eb | publicat: r6e-source/export/libhao/instalat/ |
| 07 | 07-STUB-BINDER-QUIET-r1.patch | 44704b34 | publicat: r6e-source/export/libhao/candidati/ |
| 08 | 08-CXXSTR-VEC-r1.patch | 14ca3a53 | publicat: r6e-source/export/libhao/ramura-usdz/ |
| 09 | 09-CXX-TYPEINFO-r1.patch | d5cf2fdd | publicat: ramura-usdz |
| 10 | 10-USD-GUEST-r4.patch | 1e4488cd | publicat: ramura-usdz |
| 11 | 11-SWIFT-LAYOUT-STATE-r1.patch | 56a6c236 | publicat: ramura-usdz |
| 12 | 12-OBJC-DATA-MASK-r1.patch | cedcc836 | publicat: ramura-usdz |
| 13 | 13-DYLD-IMAGE-NOTIFY-r1.patch | 4a451966 | publicat: ramura-usdz |
| 14 | 14-OBJC-BATCH-PREPARE-r1.patch | 063f1b6f | publicat: ramura-usdz |
| 15 | 15-DSC-TLV-TEMPLATE-r2.patch | f24f92db | **NOU: patches/etapa2/libhao/** |
| 16 | 16-GUEST-DLOPEN-PLACEMENT-r2.patch | 1d8d7acc | **NOU: patches/etapa2/libhao/** |
| 17 | ERRBOX-XI-r1 (fișierul se numește `08-ERRBOX-XI-r1.patch` în ramura AirDrop) | 597a63fb | publicat: r6e-source/export/libhao/ramura-airdrop/ |
| 18 | 18-GUEST-DLSYM-DEPENDENTS-r1.patch | e491740a | **NOU: patches/etapa2/libhao/** |
| 19 | 19-DSC-A64-PAC-DECODE-r1.patch | 62c550ec | **NOU: patches/etapa2/libhao/** |
| 20 | 20-OBJC-SEL-BOUNDARY-r1.patch | 01768c08 | **NOU: patches/etapa2/libhao/** |
| 21 | 21-OBJC-IMP-EMPTY-TYPES-r1.patch | f8466977 | **NOU: patches/etapa2/libhao/** |

Numerotarea NU e cumulativă. „08” există de două ori (08-CXXSTR-VEC în ramura USDZ, 08-ERRBOX-XI în ramura AirDrop). În L1, ERRBOX-XI intră pe poziția 17. Patch-urile de test `T-*` nu intră.

Digesturile intermediare de arbore se calculează așa: `find . -type f ! -path './build/*' -print0 | sort -z | xargs -0 shasum -a 256 | shasum -a 256`.

- după 06..17: `6db41e1f923271cda663f1f3734eb77c32c2dcdeab9e1bea4d3f4dbbe53b736a`
- după 18: `e333f4da…`
- după 19, 20, 21: `c3c11435…` (prefixe din `evidence/etapa2/build/L1-candidat.txt` și din martorul R15)

Verificarea sursei se poate face oriunde: aplicare fără fuzz și digesturile de mai sus.

## 2. Reconstruirea binarului

Construirea originală a rulat pe MBP91, în martorul `sources/etapa2/usdz/GG-USDZ-R15-Martor.command`, pasul 1 („libhao F”):

```
make CC="<clang>" B=build HAO_LIBDIR="<dir privat>" build/libhao.dylib
```

`<clang>` este fie unealta XCRUN locală (`GoldenGate-XCRUN-R1/toolchain/clang`, gestionată de firul Core 2), fie `xcrun --sdk macosx clang`. L1 fbafeff5 e „identic bit cu bit cu F din R15”, după registru și după `GG-L1-Calificare` r2.

Limite:

- Bonul R15 nu înregistrează versiunea exactă a clang-ului și a SDK-ului de pe MBP91. O reconstruire bit cu bit de către un terț NU e dovedită.
- `HAO_LIBDIR` intră în rpath-ul lansatorului de test, nu în libhao.
- Semnătura e ad hoc.

## 3. Testarea izolată și calificarea

- `GG-USDZ-R15-Martor`: diferențial C (L1+18) vs F (L1+18+19+20+21) în Preview cu un cub USDZ, într-o oglindă privată a `/usr/lib/hao`. Rezultat: C reproduce eliberarea greșită. F nu a pornit, din cauza unui defect al probei (binar semnat înlocuit în același inode).
- `sources/etapa2/l1/GG-L1-Calificare.command` r2 (29e25c3d) cu raportul `evidence/etapa2/rapoarte/L1-Calificare-20261210-012719.txt`:
  - linia scriptului este `GG_L1_VERDICT=FAIL`, singurul criteriu picat fiind „viu la 120 s”;
  - defectul HAO e reparat: dealloc patch-uit, fără eliberare greșită;
  - Preview se oprește în aserțiunea Metal „Placement heap type is not supported”, limita hardware GT 650M;
  - registrul a acceptat L1 pentru S3 cu această limită. **Preview/USDZ nu e declarat reparat.**

## 4. Integrarea offline și acceptanța

- Integrare: `GG-SNAPSHOT-S3` (modulul L: `/usr/lib/hao/libhao.dylib` 17cf46cb → fbafeff5), cu `GG-S3-Instalare`, care scrie și Cryptex-ul S3.
- Acceptanța sistemului: `GG-S3-Dupa`, PASS 23/0/2.
- Revenire: `rollback/ROLLBACK.md`.

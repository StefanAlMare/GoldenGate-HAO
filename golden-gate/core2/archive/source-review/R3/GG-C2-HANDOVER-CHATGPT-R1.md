# [CORE2] Handover către ChatGPT — Installer Core 2 · GG-C2-FEASIBILITY-R1 · R1

De la: Claude (implementare) · 08.12.2026, ~19:40 (ora României) · eticheta **CORE2**. Nu se amestecă cu MBP91.

**Versiuni incluse** (regula permanentă: registrul și profilul curente însoțesc fiecare handover):
- **registrul CORE2:** `GG-C2-PATCH-REGISTRY.json` R1 (13 probleme, 1 rețetă candidat de laborator, 0 rețete active);
- **profilul CORE2:** `GG-C2-HARDWARE-PROFILE.json` R1 (`GG-PC-P5Q-Q9300-GTX780Ti`);
- **registrul MBP91:** `GG-PATCH-REGISTRY R1` (08.12, 18:00), consultat doar ca sursă de lecții (`LESSONS-FROM-MBP91.md`). Nimic copiat.

## 1. Ce s-a identificat

- **Calculatorul Core 2**: ASUS P5Q, **Intel Core 2 Quad Q9300 (Penryn/Yorkfield)**, NVIDIA **GTX 780 Ti (Kepler GK110B)**, macOS Tahoe 26.7.4 (25G422) cu OCLP 3.0.0.
- **HAO e0422273 refuză Penryn**, corect: poarta cere SSE4.2, POPCNT și AVX. AVX e cerut ca garanție de atomicitate pentru movdqa pe 16 B.
- **Problema HAO e mică și bine delimitată:**
  - poarta CPU;
  - `-march=x86-64-v2`;
  - un singur loc de emisie CRC32 și 18 locuri PCMPGTQ în JIT;
  - movdqa la atomicele de 16 B;
  - antetul AOT fără cerințele de bază.
- **Profilul `hao-x86_64-penryn-cx16-v1` există în laborator** (felia P1, doar interpretor), cu atomicele de 16 B prin `lock cmpxchg16b`. Pe iMac trece; pe P5Q n-a rulat încă.

## 2. Configurația (din colectorul rulat pe REDACTED_HOST, 08.12, 17:16 UTC)

| Componentă | Valoare |
|---|---|
| CPU | Q9300 @ 2,5 GHz, CPUID 0x10677, microcod 0x705, 4 nuclee pe 2 dies, 2×3 MB L2, fără L3, TSC neinvariant |
| Placă | ASUS P5Q (P45/ICH10R); 8 GB DDR2 (4×2 GB) |
| GPU | GTX 780 Ti GK110B, 10de:100a, ASUS 1043:0010, VBIOS 80.80.34.00.10, 3 GB; Metal 2 sub OCLP Kepler root patch; 2 monitoare (Philips 1080p, DELL 1280×1024 pe DP) |
| Rețea | Atheros L1e; BCM94360 prin punte PLX |
| Disc | Verbatim 1 TB: APFS cu Tahoe, **180 GB nealocați în container**, exFAT „Backup” 246 GB aproape goală |
| macOS / OCLP | Tahoe 26.7.4 25G422; OCLP 3.0.0 (e3928523), PSP 2.0.9, root patch din 29.11; OpenCore REL-109; SMBIOS MacPro7,1; kexturi încărcate: MouSSE, telemetrap, CryptexFixup |
| Dezvoltare | Xcode și clang 21 pe țintă; KDK absent; niciun kernel panic istoric |

## 3. Dovezile

**Inventarul brut**
- fișier: `C2-00/raw/GG-C2-INVENTORY-RAW-R1.txt`;
- sha256 `72e8c641…14d0`, 2549 de linii;
- varianta partajabilă `-SHARED`, fără dispozitive BT, share SMB sau utilizator.

**CPUID și execuție**
- Sonda arată că CRC32, PCMPGTQ și POPCNT rulează prin trap MouSSE, la ~740 ns/op. Asta e emulare, nu capabilitate.
- PCMPESTRI, AVX, AES, PCLMUL, RDTSCP și RDRAND dau SIGILL.
- LZCNT se decodează tăcut ca BSR.
- CMPXCHG16B merge la 10 ns.

**Auditul de surse și binare**
- `GG-C2-HAO-SOURCE-AUDIT.md` acoperă reperele e0422273, HEAD d25585f7, hao-patcher eb2beab7, hao-assets d2025cd5 și GoldenGate-HAO 49ac0da4.
- Scannerul ISA a rulat pe libhao v2, core2 și Penryn.

**Laboratorul P1**
- Ramura locală `core2/penryn-p1` @ `8441c2db`; diff-ul are sha256 `5e8a8904…6f93`.
- `libhao` Penryn are sha256 `b0e8cd03…`. Scannerul nu găsește nicio instrucțiune negardată.
- Pe iMac au trecut:
  - smoke-ul arm64: `crc=6454de24 gt=ffffffffffffffff,0 cnt=80 pair=7:9`;
  - atomic16 cu 4 fire, de 5 ori: `torn=0`, contor exact.

**Risc Ivy zero, dovedit**
- Am construit ramura fără `PROFILE`. `__text` e identic cu upstream-ul v2 pentru toate cele 4 binare.
- `libhao` are identice și secțiunile de constante și date, plus LC_UUID.

**Curățenia pe țintă**
- Cele 5 `.ips` lăsate de colectorul R1 au fost șterse cu CLEANUP-R2 (deleted=5, remaining=0, PASS).

## 4. Ce lipsește (NOT_TESTED / NOT_VERIFIED)

- **Orice rulare HAO pe P5Q.** P1 e pregătit, dar nerulat.
- **JIT și AOT Penryn**: nescrise.
- **Kernelul Darwin 27, KC-ul Golden și HaoExec pe Penryn**: NOT_VERIFIED.
- **Modulele Kepler Build E pe GK110B**: NOT_TESTED. Sunt dovedite doar pe GK107, în dual-GPU.
- **Componentele GG native recompilate pentru Penryn**: nefăcute (GG-C2-ISS-007).
[Owner-only boot-layer details withheld under R122 publication policy.]
- **Sursa publică a commitului 980aaf25**: inexistentă, deci nu poate fi fundație.

## 5. Diferențele Penryn față de HAO

| Cerință sau emisie HAO | Penryn | Tratare în profilul Penryn |
|---|---|---|
| Poarta: SSE4.2, POPCNT, AVX | lipsesc | profil separat, cu cerințele lui complete (SSE2/SSSE3/SSE4.1/CX16); poarta nu se elimină |
| Compilare `-march=x86-64-v2` | PCMPGTQ ×43 și POPCNT ×3 în libhao | `-march=penryn`: 0 |
| JIT CRC32 (jit.c:1847) | lipsă (trap MouSSE) | P1: doar interpretor; C2-03: bit SSE42, apoi interpretor sau helper |
| JIT PCMPGTQ (18 locuri) | lipsă | C2-03: helper `vcmpgt64` cu SSE4.1 |
| movdqa ca atomic de 16 B | fără garanție (SDM §9.1.1) | interpretor: cmpxchg16b (P1); JIT: C2-03 |
| AOT v10 fără bazele CPU | — | P1: v10 refuzat explicit; C2-04: format v11 |
| AES, PCLMUL | lipsesc | deja gardate upstream |

## 6. Surse reutilizabile

- **hao-runtime e0422273**: tot motorul, prin profilul comun. Mecanismul `t->cpu` / `HAO_CPU_JIT` e deja folosit pentru AES și PCLMUL.
- **hao-patcher eb2beab7 și hao-assets d2025cd5**: neschimbate.
- **GoldenGate-HAO (golden-gate/mbp91-stage-1)**:
  - pipeline-ul se refolosește;
  - ținta `generic.json` are baza Ivy Bridge și trebuie un target Penryn separat;
  - `opencore-generic` cere sse4.2 și popcnt.
- **Build E MBP91**: modulele Kepler și `libhao_identity` se refolosesc ca sursă, recompilate pentru Penryn. Fișierele MBP91 nu se copiază în CORE2.
- **Instrumentele CORE2**:
  - scannerul ISA `C2-01/tools/gg_c2_isa_scan.sh`;
  - sonda CPU R2;
  - colectorul R2;
  - programele de test ghest `C2-01/probe-src`.

## 7. Blocaje

1. **Autorizarea fizică a probei P1.** E singurul blocaj imediat.
2. **SDK-ul macOS 27 nu se leagă pe Intel**: fișierele `.tbd` au doar arm64e. Pentru laborator folosim SDK 26.5 cu shim (`O_CLOFORK`, `_dyld_get_dlopen_image_header`). Varianta de release se decide separat.
3. **Donorul.** Golden are rețete pentru 25G342, iar P5Q rulează 25G422. Trebuie o decizie înainte de C2-06.
4. **Kernelul și KC-ul Golden pe Penryn**: neîncercate. Sunt fundație, nu HAO.

## 8. Strategia

Un singur motor, cu profiluri selectate la build sau la pornire. Ordinea de calificare are 8 etape (audit §5), fiecare cu scanner ISA, probă pozitivă, probă negativă și diferențial Ivy:

1. runtime compilat Penryn;
2. interpretor (P1, gata în laborator);
3. JIT scalar;
4. SIMD;
5. atomice și concurență;
6. frontiere ABI;
7. ObjC și Swift;
8. AOT v11.

În paralel, dar separat: fundația (kernel, KC, donor) și grafica Kepler GK110B.

## 9. Riscuri și teste

| Risc | Test |
|---|---|
| Instrucțiune negardată în libhao Penryn | scanner ISA (0 găsite) și T2 pe P5Q |
| cmpxchg16b la citire pe pagini read-only sau COW (e o scriere) | C2-03: fallback la fault cu 2×8 B; testele (d) pagină RO și (e) COW după fork, cu RSS măsurat |
| Rupere a atomicelor de 16 B între cele 2 dies | atomic16 cu 4 fire, de 5 ori (T3); scriitor nativ x86 (C2-03) |
| Performanța interpretorului pe Q9300 | timpii T2 și T3 și watchdogul de 180 s; măsurătorile cu `mach_absolute_time`, pentru că TSC-ul e neinvariant |
| MouSSE ascunde emisii SSE4.2 (le rulează lent, fără SIGILL) | scanner ISA pe codul generat, nu doar „nu cade” |
| Regresie Ivy Bridge | build fără `PROFILE`: cod identic (dovedit); la JIT, aceiași octeți cu bitul prezent; oracolul NEON pe ambele profiluri |
| Urme pe țintă | R-C2-01: proces copil cu porturile Mach dezactivate, watchdog, verificare `ZERO_TRACES_PASS`, test întâi pe iMac |

## 10. Next action executabil

Alex rulează proba P1 (detalii complete în `GG-C2-NEXT-ACTION.md`):

```bash
ssh USER@REDACTED_HOST 'bash -s' < /Users/REDACTED/Desktop/Golden/GG-CORE2/C2-02/GG-C2-PROBE-P1.sh
```

- **Scriptul**: sha256 `c3c69ac2…8f41`. Kitul inclus: sha256 `f3170fd2…7181`.
- **Așteptat**: `SUMAR pass=7 fail=0`, `RESULT P1 PASS` și `ZERO_TRACES_PASS`.
- **Ce face**: nu folosește sudo și nu instalează nimic. Lucrează doar în directorul temporar, pe care îl șterge la final.
- **Dacă trece**, urmează C2-03 (JIT Penryn în motorul comun).
- **Dacă pică**, citirea rezultatului fiecărui test e descrisă în `GG-C2-NEXT-ACTION.md`.

**Ce nu s-a făcut, conform mandatului:**
- nu s-a scris nimic pe EFI;
- nu s-a modificat Tahoe;
- nu s-a atins discul MBP91;
- nu s-au modificat OCLP sau PSP;
- nu s-a construit imaginea Golden;
- nu s-a publicat nimic pe GitHub; ramura `core2/penryn-p1` e doar locală.

## Livrabile (în `GG-CORE2/`)

`GG-C2-HARDWARE-INVENTORY.md`, `GG-C2-HARDWARE-PROFILE.json`, `GG-C2-CPU-COMPATIBILITY.md`, `GG-C2-HAO-SOURCE-AUDIT.md`, `GG-C2-FEASIBILITY-REPORT.md`, `GG-C2-PATCH-REGISTRY.json`, `GG-C2-NEXT-ACTION.md`, `LESSONS-FROM-MBP91.md`, `README.md` (cu regula R-C2-01), plus `C2-02/patches/GG-C2-HAO-PROFILE-PENRYN-P1.diff`.


> R122 publication note: owner-controlled boot-layer details withheld from this historical public copy. Current state: R6/R122; this is not the original private receipt.

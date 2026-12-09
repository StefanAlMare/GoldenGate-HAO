# GG-C2-HAO-SOURCE-AUDIT — R1 · CORE2

Intervenție: GG-C2-FEASIBILITY-R1 · C2-01 · 08.12.2026 · Claude (implementare), pentru ChatGPT — Installer Core 2.
Statut: audit de surse și de binare compilate pe iMac. **Nimic din acest document nu este testat pe Core 2** (NOT_TESTED).

## 0. Fundația auditată și proveniența

| Depozit | Revizie | Verificare (08.12.2026, clonă publică în `GG-CORE2/sources/`) |
|---|---|---|
| lythka/hao-runtime | `e0422273b6c78d35b065c903c2342cb3205b5286` (07.12, R4 de referință) | prezent pe `main`; auditul principal e pe această revizie |
| lythka/hao-runtime | `d25585f7d4ad1215953fc0ee2fe9876c339e5944` (08.12, HEAD `main`) | 85 de commituri după e0422273; **niciun loc nou de emisie SSE4.2 și nicio schimbare la poarta CPU** (diff pe Makefile, main.c, cpufeat.*, x86_emit.c, a64_interp.c: neschimbate; jit.c +225 linii fără P38/CRC32/movdqa noi) |
| lythka/hao-runtime | `980aaf25` | **NOT_VERIFIED: nu există în nicio ramură sau etichetă publică.** Apare doar în hao-patcher (`patches/hao-runtime-fold-catalog`, r13) ca payload pentru familia 3DB88B9F. Nu poate fi fundație până nu i se găsește sursa. |
| lythka/hao-patcher | `eb2beab7d468c1d9b96c7e028fb09da503cbbec5` (07.12, HEAD) | confirmat: „Pin runtime 980aaf25 for family 3DB88B9F” |
| lythka/hao-assets | `d2025cd5da2050cc73a6198ef7130ec4a413ec15` (22.11, HEAD) | confirmat |
| StefanAlMare/GoldenGate-HAO | `49ac0da431a0dd79bfed398d135d5d94f94e0a13` pe `golden-gate/mbp91-stage-1` | confirmat ca HEAD al ramurii (0 commituri după) |

Recomandare de fundație: **e0422273 pentru analiză și prima probă** (este runtime-ul R4 dovedit fizic pe MBP9,1, deci diferențialul Ivy Bridge are referință), cu port înainte pe d25585f7 doar după ce proba Penryn trece. 980aaf25 nu se folosește.

## 1. Cerința CPU declarată de HAO

- `Makefile:18-22`: profilul `hao-x86_64-avx-cx16-v1`; tot codul C se compilează cu `-march=x86-64-v2 -mcx16`.
- `src/main.c:1247 cpu_profile_missing()`: refuză pornirea fără SSE2, SSE3, SSSE3, CMPXCHG16B, SSE4.1, **SSE4.2**, **POPCNT** și (în afara Rosetta) **AVX**. Mesaj: „hao needs an Intel CPU with AVX (Sandy Bridge or later)”, cod 126.
- De ce AVX, deși codul nu folosește AVX: comentariul din main.c și din `a64_interp.c:71-78` spune explicit că AVX e cerut ca **garanție de atomicitate**: Intel SDM vol. 3A §9.1.1 garantează acces atomic de 16 octeți pentru `movdqa` aliniat doar pe procesoarele care enumeră AVX. Pe Penryn această garanție **nu există**.
- `tools/hao_release.py:295` fixează și el profilul `hao-x86_64-avx-cx16-v1` cu `required_features = {sse2, cx16, avx}`.
- GoldenGate-HAO: `patches/opencore-generic` cere `cpu: [ssse3, sse4.1, sse4.2, popcnt]`; `pipeline/targets/generic.json` are baza Ivy Bridge (AVX, AES, F16C, RDRAND).

## 2. Inventarul instrucțiunilor incompatibile cu Penryn

Penryn (Core 2 Quad Q8300/Q9300 = Yorkfield, 45 nm) are SSE, SSE2, SSE3, SSSE3, **SSE4.1**, CMPXCHG16B, LAHF/SAHF în 64 de biți. Nu are SSE4.2 (CRC32, PCMPGTQ, PCMPxSTRx), POPCNT, AVX, AES-NI, PCLMULQDQ, MOVBE, BMI, F16C, RDRAND, RDTSCP (confirmat absent de C2-00: CPUID 80000001 EDX bit 27 = 0 și SIGILL la execuție). Confirmarea completă pe placa reală: `GG-C2-CPU-COMPATIBILITY.md`.

### 2.1 Cod nativ HAO generat de compilator (libhao.dylib)

Metodă: build complet al libhao.dylib la e0422273 pe iMac, de două ori, apoi dezasamblare cu `otool` și scanare cu `C2-01/tools/gg_c2_isa_scan.sh` (rezultate brute: `C2-01/isa-scan-v2-libhao.tsv`, `C2-01/isa-scan-core2-libhao.tsv`). SDK-ul de pe iMac este 26.5, iar runtime-ul cere SDK 27, așa că build-ul de audit a avut două adaptări care nu schimbă instrucțiunile: `-DO_CLOFORK=0` și `-Wno-error=implicit-function-declaration` pentru `_dyld_get_dlopen_image_header`. **Acest build nu se livrează.**

| Instrucțiune | `-march=x86-64-v2` (cum se livrează) | `-march=core2 -msse4.1` | Funcții | Origine |
|---|---|---|---|---|
| PCMPGTQ | 43 | 0 | `simd_three_diff` 28, `hao_swiftmeta_image` 8, `leaf_callback` 3, `parse_type` 2, `sig_node` 2 | autovectorizare a compilatorului |
| POPCNT | 3 | 0 | `generic_context`, `parse_type`, `simd_two_misc` (CNT în a64_simd.c:1119) | `__builtin_popcount` |
| TZCNT | 18 | 18 | diverse | `rep bsf`, emis de clang numai unde zero e nedefinit: pe Penryn rulează ca BSF, cu același rezultat. Compatibil, de reconfirmat prin probă |
| VZEROUPPER | 2 | 2 | `hao_native_call`, `hao_callback_entry` (bridge_x86_64.S) | asamblare scrisă de mână, **gardată** de `hao_vzeroupper` (0 fără AVX) |
| VINSERTF128, VINSERTI64X4, VMOVDQU64, KMOVQ | 16+16+16+8 | la fel | `hao_sig_resume_ctx` | asamblare, **gardată** de tipul mcontext (0 = doar xmm pe Penryn) |
| XGETBV | 1 | 1 | `host_probe` (cpufeat.c) | **gardată** de OSXSAVE |

Concluzie 2.1: incompatibilitatea codului nativ HAO vine **numai din flagul de compilare**. Cu `-march=penryn` (sau core2 + sse4.1) libhao nu mai conține nicio instrucțiune Penryn-ilegală negardată. Asamblarea (bridge_x86_64.S) e deja corect gardată. HaoExec.kext se compilează cu `-mkernel` fără `-march`: bază x86-64, compatibil prin construcție (NOT_TESTED).

### 2.2 Cod emis de JIT (src/jit.c, src/jit-conversions.inc, src/x86_emit.c)

| Instrucțiune | Locuri | Instrucțiuni ARM64 care o produc | Activare |
|---|---|---|---|
| CRC32 (F2 0F 38 F0/F1) | `jit.c:1847` | CRC32CB/CH/CW/CX | mereu (comentariu: „x86-64-v2, so no profile bit”) |
| PCMPGTQ (66 0F 38 37) | 18 locuri, în 13 funcții: `vcmpgt` (CMGT/CMHI/CMGE .2D), `t_simd_two_misc` 5, `t_simd_three_same` 4, `t_simd_satadd` 3, `vsaturate_narrow` 3, `t_simd_register_shift` 2, `vfp_half_round` 4, `vfp_half_pair_round` 2, `vfp_half_increment` 2, `vfp_half_normal`, `vabsdiff`, `t_simd_shift`, `t_vfp_rint` | comparări și saturări pe 64 de biți, deplasări cu semn de qword, conversii FP16 | mereu |
| MOVDQA ca **atomic 16 B** | `jit.c:2141/2149` (`pair128`: LDP/STP de X-uri, aliniat 16), `jit.c:2176` (LDP de pe SP aliniat) | LDP/STP Xn (FEAT_LSE2: Apple garantează atomicitatea perechii aliniate) | mereu |
| AES*, PCLMULQDQ | `jit.c:2857-2865`, `2943` | AESE/AESD/AESMC/AESIMC, PMULL .1Q | **gardate** de `t->cpu & HAO_CPU_AES/PCLMUL`; fără ele translatorul întoarce false și instrucțiunea merge în interpretor |
| VZEROUPPER | `jit.c:7605` | trampoline | **gardat** |
| SSSE3/SSE4.1 (PSHUFB, PABS*, PMULLD, PMULDQ, PMINx/PMAXx, PCMPEQQ, PMOVSX/ZX, PACKUSDW, ROUNDSS/SD/PS/PD, PALIGNR, PHADD, PMULHRSW) | multe | NEON/FP | toate **există pe Penryn** |
| POPCNT, LZCNT, MOVBE, BMI, VEX | 0 | — | JIT-ul nu le emite (CNT folosește tabel PSHUFB) |

### 2.3 Interpretorul (src/a64_interp.c)

- CRC32/CRC32C: software, tabele de slicing (`a64_interp.c:708`). **Compatibil.**
- `ld128_atomic`/`st128_atomic` (`a64_interp.c:79-93`): movdqa, folosit de LDXP/LDAXP pe 16 B. Aceeași dependență de garanția AVX.
- `cas128` (`a64_interp.c:431`): `__sync_val_compare_and_swap` pe 16 B, adică `lock cmpxchg16b`. Penryn are CX16. **Compatibil.**
- Atomicele de 1–8 B: `lock cmpxchg`/`xadd`, compatibile.

### 2.4 AOT

- `include/hao/aot.h:82`: un cache înregistrează `cpu_profile`, dar **numai biții opționali** din `HAO_CPU_JIT = AES | PCLMUL`. Cerințele de bază (SSE4.2, POPCNT, atomicitatea movdqa) sunt implicite și **nu sunt înregistrate**.
- Consecință: un cache AOT generat pe un procesor x86-64-v2 conține CRC32/PCMPGTQ/movdqa-atomic și nu declară asta. Cache-urile actuale `--cpu=baseline` generate pe Ivy Bridge sunt refuzate pe Penryn **doar întâmplător**, pentru că poartă biții AES/PCLMUL. Un cache generat cu masca 0 ar fi acceptat pe Penryn și ar da SIGILL. Este un defect de proiectare, nu doar o problemă Core 2.
- Cache-urile de familie (3DB88B9F, 8FF27903) din patcher sunt deci **inutilizabile pe Core 2**: trebuie o familie AOT proprie profilului Penryn.

### 2.5 Fundația nativă (în afara HAO), delimitată separat

- Componentele Build E R3/R4 compilate de echipa MBP91 folosesc și ele `-march=x86-64-v2`: `01-libhao_identity` (build.log) și `04-gfx-kepler-weather` (`GG-METAL-KEPLER-R1-Construire.command:42`). Toate componentele GG native trebuie recompilate pentru profilul Penryn și trecute prin scanner.
- Bibliotecile Apple Intel din Tahoe 25G342 (donor) și shared cache-ul x86_64 nu se modifică. Pe Penryn ele rulează astăzi sub OCLP (CryptexFixup pentru cryptexul non-AVX2, telemetrap pentru plugin-ul de telemetrie SSE4.2, eventual MouSSE). Starea lor reală pe P5Q o dă colectorul C2-00 (kexturi încărcate, crash-uri SIGILL, cryptex). Orice SIGILL din cod Apple este problemă de **fundație**, nu de HAO, și se tratează separat.
- Kernelul Darwin 27 / KC Golden și kextul HaoExec (EFI, al proprietarului) pe Penryn: NOT_VERIFIED.

## 3. Pentru fiecare incompatibilitate: origine, alternativă, cost, test, risc Ivy Bridge

| # | Incompatibilitate | Origine | Activare | Alternativă Penryn | Cost estimat | Test necesar | Risc Ivy Bridge+ |
|---|---|---|---|---|---|---|---|
| I-1 | Poarta `cpu_profile_missing` (SSE4.2, POPCNT, AVX) | cod nativ HAO | la fiecare pornire | **nu se elimină**: se înlocuiește cu selecția profilului (`v2-avx` sau `penryn`), fiecare cu cerințele lui complete; tot ce lipsește ambelor profiluri refuză în continuare | 0 | pozitiv pe Penryn, negativ pe un CPU fără SSE4.1 sau CX16 (emulat prin `HAO_CPU_FEATURES` în build de test), diferențial Ivy (profilul ales trebuie să rămână v2-avx) | zero, dacă Ivy alege același profil și aceleași bytes |
| I-2 | `-march=x86-64-v2` | compilator | tot libhao | build separat `-march=penryn -mcx16` (payload Penryn distinct) sau, sistemic, o singură bază `penryn` + căi rapide gardate la runtime | POPCNT software: câteva ns pe apel, pe căi reci (parse/metadata); PCMPGTQ autovectorizat devine scalar sau SSE2 | scannerul ISA = 0 instrucțiuni negardate; suita de unit tests pe iMac în ambele builduri | dacă se alege un singur build Penryn și pentru Ivy: pierdere mică de performanță, de măsurat; altfel zero |
| I-3 | CRC32 emis de JIT | JIT | CRC32C* în codul ghest (Swift hashing, compresie, rețea) | translatorul întoarce false fără bitul SSE42 → interpretorul (deja software), sau apel la un helper din tabelul de slicing | interpretor: ~20-50x pe acea instrucțiune; helper: ~3-5x; doar pe CRC, rar | diferențial interpretor vs JIT pe vectori CRC32C cunoscuți, toate cele 4 lățimi | zero (cu bitul SSE42 prezent bytes identici) |
| I-4 | PCMPGTQ emis de JIT | JIT | NEON pe 64 de biți, FP16 | lowering SSE2/SSE4.1 al comparării signed qword: `pcmpgtd` + `pcmpeqd` + `psubq` + `pshufd` (5-7 instrucțiuni) într-un singur helper `vcmpgt64()`, folosit de toate cele 18 locuri | 3-5x pe acea operație, rar | oracolul existent (tests/oracle) pe toate formele .2D și FP16 cu ambele profiluri; comparare cu interpretorul | zero cu bitul prezent |
| I-5 | movdqa ca atomic 16 B | JIT (LDP/STP), interpretor (LDXP) | orice LDP/STP de X-uri aliniat la 16, pe altă bază decât SP | vezi §4 | vezi §4 | test multi-thread de rupere (tearing), nu single-thread | zero cu bitul prezent |
| I-6 | AOT fără cerințele de bază în header | AOT | orice cache | biți expliciți de bază în `cpu_profile` (SSE42, POPCNT, ATOM16) și formatul v11; cache-urile v10 sunt tratate ca „cer v2-avx” | 0 la rulare | negativ: un cache v2 trebuie refuzat pe Penryn cu motiv; pozitiv: cache Penryn acceptat pe Penryn și pe Ivy | Ivy acceptă ambele; cache-urile vechi rămân valide pe Ivy |
| I-7 | Componente GG native compilate v2 | compilator (Build E) | fiecare dylib GG | recompilare cu profilul Penryn și scanner în pipeline | mic | scanner ISA pe tot `/usr/lib/hao` și payload | zero dacă Ivy păstrează buildul v2 |
| I-8 | Cod Apple Tahoe care cere SSE4.2 | bibliotecă nativă | dependent de proces | nu ține de HAO: OCLP/telemetrap/MouSSE pe fundație; fără modificarea componentelor Apple | — | colectorul C2-00 (SIGILL în rapoarte) | — |

## 4. Atomicele de 128 de biți pe Penryn (CMPXCHG16B)

Semantica de reprodus: pe Apple silicon (FEAT_LSE2) un LDP/STP de două registre X la adresă aliniată la 16 este single-copy atomic; LDXP/STXP și CASP sunt atomice pe 16 B. HAO reproduce asta cu movdqa pentru citiri și scrieri și cu cmpxchg16b pentru CAS.

Pe Penryn:

1. **Scrieri atomice (STP aliniat, STXP)**: `lock cmpxchg16b` într-o buclă (citește expected, încearcă, repetă). Scrie oricum, deci nu schimbă semantica paginilor. Cost ~20-40 de cicluri față de ~1. Corect, fără ambiguitate.
2. **Citiri atomice (LDP aliniat, LDXP)**: `lock cmpxchg16b` cu expected = desired (de ex. RDX:RAX = RCX:RBX = 0) întoarce valoarea atomic, dar **este o scriere**: pe o pagină read-only produce fault, iar pe una copy-on-write sau partajată o murdărește. HAO evită tocmai de aceea cmpxchg16b la citire (`a64_interp.c:76`).
   - Strategie propusă: citire prin `lock cmpxchg16b`; dacă faultul de scriere apare pe o pagină fără drept de scriere, handlerul existent al HAO (on_fault) reexecută citirea ca două încărcări de 8 B. O pagină read-only nu poate fi scrisă concurent prin această mapare. Excepția teoretică (alias writable al aceleiași memorii fizice în alt proces) se documentează ca risc rezidual și se măsoară.
   - Pentru LDP pe baza SP (stiva firului curent, `jit.c:2176` și ramura `sp_base`): memoria e privată firului, deci atomicitatea perechii nu poate fi observată. Se pot folosi două încărcări de 8 B fără nicio pierdere de semantică. Asta acoperă majoritatea LDP-urilor (epilogurile).
3. **Cost**: LDP/STP non-SP aliniate sunt frecvente (copieri de structuri). `lock cmpxchg16b` pe fiecare costă mult și serializează. Opțiune de măsurat: pentru LDP/STP *non-exclusive* (nu LDXP/CASP), ARMv8.0 garantează atomicitatea doar per registru de 64 de biți; atomicitatea perechii e o proprietate LSE2. Întrebarea deschisă este **câte locuri din codul ghest arm64e chiar depind de LSE2**, de exemplu încărcările atomice de 128 de biți emise de clang ca LDP când ținta are LSE2. Până la dovadă, profilul Penryn folosește varianta corectă (cmpxchg16b), iar varianta rapidă (2×8 B) rămâne un experiment măsurat, niciodată implicit.
4. **Ordine de memorie**: `lock cmpxchg16b` este o barieră completă pe x86, mai tare decât cer LDP/STP; corect, doar mai lent. LDAXP/STLXP: TSO + barieră, deja tratate.
5. **Aliniere**: cmpxchg16b cere aliniere la 16, altfel #GP. Calea nealiniată existentă (două încărcări de 8 B, `pair128`) rămâne.
6. **Interacțiunea cu accesul nativ concurent**: codul nativ x86 (bibliotecile Apple Intel) care atinge aceeași memorie cu `lock cmpxchg16b` (libatomic, os_unfair_lock nu) rămâne coerent, pentru că ambele părți folosesc lock. Codul nativ care citește 16 B cu movdqa pe Penryn ar fi deja greșit nativ, deci nu e o regresie introdusă de HAO.

Teste obligatorii (nu single-thread): (a) 2-8 fire scriu tipare complementare (A:A și B:B) într-o celulă aliniată, alte fire citesc prin LDP translatat și numără perechi rupte (A:B); (b) aceeași probă cu scriitor nativ x86; (c) LDXP/STXP contor cu N fire, rezultat exact; (d) LDP pe pagină read-only (fără fault vizibil); (e) LDP pe pagină COW după fork (fără duplicarea paginii la citire; se măsoară RSS). Pe Ivy Bridge aceleași teste trebuie să rămână identice.

## 5. Strategia de dezvoltare a profilului Penryn (ordinea de calificare)

Principiul sistemic: **un singur motor, profiluri selectate la pornire**, nu un fork Core 2. Toate deciziile trec prin mecanismul existent `t->cpu` / `HAO_CPU_JIT`, care deja gardează AES și PCLMUL și deja face fallback în interpretor.

1. **Runtime compilat pentru Penryn**: build `-march=penryn -mcx16`; scannerul ISA trebuie să dea 0 instrucțiuni negardate. Probă pozitivă: `hao --version` pornește pe P5Q. Negativă: build-ul v2 neschimbat refuză pe P5Q cu codul 126 (dovada că poarta funcționează). Diferențială: aceleași teste unitare pe iMac în ambele builduri.
2. **Interpreter ARM64** (`--interp`): niciun cod JIT. Probe pe binarele de test arm64 existente (tests/). Diferențial față de Ivy și față de iMac.
3. **JIT scalar**: noi biți `HAO_CPU_SSE42` (CRC32, PCMPGTQ), `HAO_CPU_POPCNT`, `HAO_CPU_ATOM16` (movdqa atomic) în `cpufeat.h`, incluși în `HAO_CPU_JIT`. CRC32 fără bit → false (interpretor).
4. **SIMD**: helper `vcmpgt64` cu lowering SSE4.1 pentru toate cele 18 locuri. Oracolul de teste NEON pe ambele profiluri.
5. **Atomice și concurență**: §4, cu testele multi-thread.
6. **Frontiere ABI native și callback-uri**: neschimbate ca semantică. Se verifică doar că trampolinele nu ating AVX (deja gardate).
7. **Objective-C și Swift**: rulate prin aceleași teste de integrare ca pe MBP91 (lecții, nu fișiere).
8. **AOT Penryn**: format v11 cu biții de bază expliciți; familia de cache generată pe Penryn (sau pe iMac cu `--cpu=` restrâns la profilul Penryn, care trebuie să poată exprima „fără SSE4.2”).

Pentru fiecare etapă: binarul rezultat trece prin `gg_c2_isa_scan.sh`, se verifică instrucțiunile generate efectiv, nu flagurile.

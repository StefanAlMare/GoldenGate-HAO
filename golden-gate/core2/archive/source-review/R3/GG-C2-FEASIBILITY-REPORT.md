# GG-C2-FEASIBILITY-REPORT — R1 · CORE2

Intervenție: **GG-C2-FEASIBILITY-R1** (P0) · 08.12.2026 · Claude (implementare), pentru ChatGPT — Installer Core 2.
Ținta: **REDACTED_HOST** (ASUS P5Q, Intel Core 2 Quad Q9300 Penryn, NVIDIA GTX 780 Ti Kepler GK110B, macOS Tahoe 26.7.4 25G422 cu OCLP 3.0.0).
Statut: inventar citit de pe țintă, audit de surse, profil HAO Penryn construit și testat **pe iMac**. **Pe P5Q nu a rulat încă niciun cod HAO** (NOT_TESTED). Imaginea Golden Gate nu s-a construit.

## 1. Verdict

**FEZABIL CU CONDIȚII, la nivelul HAO; NEDOVEDIT la nivelul fundației native.**

| Strat | Verdict | Pe ce se sprijină |
|---|---|---|
| Procesorul | **Confirmat Q9300 Penryn**: SSE4.1 și CX16 da; SSE4.2, POPCNT, AVX nu | CPUID brut + sonda de execuție (C2-00) |
| Poarta CPU HAO actuală | **refuză Penryn**, corect | `main.c cpu_profile_missing`, cerințe SSE4.2/POPCNT/AVX (audit §1) |
| HAO, interpretor (felia P1) | **DOVEDIT PE P5Q** (P1, 08.12 19:39: pass=7 fail=0) | profil `hao-x86_64-penryn-cx16-v1` (GG-C2-PATCH-001): build `-march=penryn` fără instrucțiuni negardate; smoke arm64 și testul atomic 16 B cu 4 fire trec |
| HAO, JIT | **DOVEDIT PE P5Q** (P2, 08.12 20:02: pass=8; P3, 20:20: pass=11 — garda în emițător, testele upstream SIMD jit_vector/helper_descriptor/round16/imm_cond) | biții `HAO_CPU_SSE42`/`HAO_CPU_ATOM16` în `HAO_CPU_JIT`; CRC32 și orice emisie PCMPGTQ (18 locuri, o regulă) refăcute prin interpretor fără SSE4.2; perechile X prin interpretor fără ATOM16; oracolul upstream `atomic16` trece cu căile Penryn forțate (0 perechi rupte, citiri read-only ok) |
| HAO, concurență și frontiere ABI | **DOVEDIT PE P5Q** (P4, 08.12 20:29: pass=12 fail=0) | testele upstream fork.c (300 fork-uri cu lock-uri ținute), gmap.c, bridge.c, jitlock.c (sigs, closure, cache plin), stubfollow.c, native_callback.c, x86args.c, test_layout.m |
| HAO, Objective-C și Swift (ghești arm64e prin punte) | **DOVEDIT PE P5Q** (P6, 08.12 21:32: 42/42 față de referința corectată) | 41 de programe din sursele upstream, în JIT, interpretor și AOT. Singura diferență la prima rulare era o eroare a referinței de pe iMac: cache-ul x86_64h și prologurile VEX, reparate sistemic în decodorul HAO (GG-C2-ISS-026, GG-C2-PATCH-002); P5Q nu e afectat. Rămâne exclus un caz upstream (objcmeta cu biblioteca slabă lipsă, GG-C2-ISS-025) |
| Hotarul HAO / fundația nativă | **INVENTARIAT PE P5Q** (P7, 08.12 22:52: pass=4) | Nucleul atins de punte (libobjc, libSystem, libdispatch, libc++, CoreFoundation, Security) nu are SSE4.2/POPCNT/AVX/BMI. Dependența de MouSSE din hotar e îngustă: 8 imagini, 83 de funcții, mai ales CoreGraphics. AVX apare în biblioteci vectoriale cu dispecer CPU (Accelerate, imagine, video, Metal, libm). lzcnt/tzcnt din Swift/Foundation par rep bsf (NOT_VERIFIED). Prezență statică, nu execuție |
| HAO, AOT | **DOVEDIT PE P5Q** (P5, 08.12 20:51: pass=12 fail=0) | C2-04 fără schimbare de format: cache-urile numesc libhao-ul generator și profilul CPU (cu sse42/atom16); baseline Penryn = nimic; generatorul nu scrie cod peste profil; suita upstream AOT 105/111 pe iMac (6 explicate), policy.c și cpu_profile.c în variante Penryn PASS |
| Bibliotecile Apple x86_64 (donor Tahoe) | **probabil bun** | P5Q rulează azi Tahoe 26.7.4 x86_64 complet, cu CryptexFixup (cache dyld non-AVX2), telemetrap și MouSSE. Donorul Golden e 25G342, P5Q are 25G422: aceeași familie, build diferit |
| Kernel Darwin 27 / KC Golden / HaoExec pe Penryn | **NOT_VERIFIED, riscul principal** | nimic rulat; HaoExec e compilat `-mkernel` (bază x86-64), dar kernelul și KC Golden nu au fost încercate pe Penryn |
| GPU Kepler GK110B | **probabil reutilizabil, NOT_TESTED** | sub Tahoe are azi Metal 2 (OCLP Kepler root patch, GeForceMTLDriver). Modulele Build E Kepler sunt dovedite pe GK107 (GT 650M), alt cip, și într-o configurație dual-GPU |

Concluzie: nimic din ce am găsit nu blochează definitiv proiectul. Problema HAO este bine delimitată și am rezolvat-o în laborator pentru interpretor. Ce rămâne cu adevărat necunoscut este fundația nativă: kernelul Golden pe Penryn și compilatorul Metal macOS 27 cu NVIDIA ca singur GPU.

## 2. Separarea problemelor: HAO față de fundația nativă

Regula de clasificare: o instrucțiune ARM64 tradusă care cere SSE4.2, POPCNT sau AVX ține de **HAO** și se repară în motorul comun, prin profil. Un SIGILL în cod Apple x86_64 nativ, o problemă de kernel, KC, cryptex sau dyld ține de **fundație** și nu se repară în HAO.

| Problemă | Strat | Registru |
|---|---|---|
| Poarta CPU, `-march=x86-64-v2`, CRC32/PCMPGTQ în JIT, movdqa ca atomic 16 B, AOT fără cerințele de bază | HAO | GG-C2-ISS-001…006, 013 |
| Componentele GG native Build E compilate v2 (`libhao_identity`, Metal Kepler) | fundație GG (componente proprii) | GG-C2-ISS-007 |
| Cod Apple Tahoe care cere SSE4.2 (telemetrie, CRC în framework-uri) | fundație Apple, acoperită azi de OCLP (telemetrap, MouSSE) | audit I-8 |
| Shared cache-ul dyld x86_64 non-AVX2 | fundație Apple, CryptexFixup | profil, kexturi |
| Kernel Darwin 27 / KC / HaoExec | fundație | GG-C2-ISS-012 |
| Kepler GK110B sub macOS 27 | modul hardware | GG-C2-ISS-010 |
| Donorul 25G342 față de 25G422 | fundație (alegerea donorului) | GG-C2-ISS-011 |

Observație importantă: MouSSE emulează CRC32, PCMPGTQ și POPCNT prin trap în kernel (~740 ns/op, măsurat). Asta poate ascunde, nu repara, o problemă HAO: un JIT care ar emite CRC32 ar „merge” pe P5Q, dar de ~1000 de ori mai lent. De aceea profilul Penryn nu se bazează pe MouSSE, iar testele verifică instrucțiunile generate efectiv (scanner ISA), nu doar absența căderilor. MouSSE și telemetrap rămân plasa de siguranță pentru codul Apple x86_64 (nemodificate). Dacă se încarcă și pe kernelul Golden (Darwin 27, injectate de OpenCore, domeniul EFI al lui Alex) este **NOT_VERIFIED** și face parte din C2-06.

## 3. Criteriile PASS ale acestei intervenții

| Criteriu | Stare |
|---|---|
| Inventarul real al Core 2 (CPU brut și execuție, placă, GPU, stocare, OS, OCLP/cryptex, dezvoltare) | **PASS**, cu lipsurile declarate: revizia plăcii, BIOS, `config.plist` OpenCore (EFI al proprietarului), tipul de firmware |
| Profil hardware separat MBP91 / CORE2 | **PASS** (`GG-C2-HARDWARE-PROFILE.json`) |
| Auditul HAO pe e0422273, cu reperele upstream reverificate | **PASS**; HEAD d25585f7 nu schimbă nimic din punctul de vedere al CPU; 980aaf25 nu există public (NOT_VERIFIED) |
| Pentru fiecare incompatibilitate: origine, activare, alternativă, cost, test, risc Ivy | **PASS** (audit §3, I-1…I-8) |
| Studiul CMPXCHG16B și testele multi-thread | **PASS** pentru studiu și interpretor (iMac și P5Q); JIT cu căile Penryn: PASS pe iMac și pe P5Q (P2 T3/T5). Defect găsit și reparat: cmpxchg16b pe pagină read-only (GG-C2-ISS-014) |
| Zero urme pe țintă (R-C2-01) | **PASS** după corectură: cele 5 `.ips` ale colectorului R1 au fost șterse (CLEANUP-R2, deleted=5 remaining=0). Sonda R2 și scriptul P1 se verifică singure (`ZERO_TRACES_PASS`) |
| Nicio modificare la EFI, Tahoe, OCLP, discul MBP91; nimic publicat | **PASS** |

## 4. Riscul pentru Ivy Bridge (MBP91)

Profilul Penryn se activează **doar** la build cu `PROFILE=penryn`. Ca să verific că buildul implicit nu se schimbă, am construit ramura `core2/penryn-p1` fără `PROFILE` și am comparat rezultatul cu buildul upstream e0422273 v2:

- `__text` este identic pentru toate cele 4 binare: `hao`, `libhao`, `libhao_identity` și `libhao_swift_compat`;
- `libhao` are identice și `__cstring`, `__const`, `__data`, `__got`, `__eh_frame` și `__unwind_info`, cu același LC_UUID;
- diferențele rămase sunt doar în `__LINKEDIT` (semnătură și metadate de legare).

Concluzie: pentru MacBook Pro 9,1 riscul de regresie este zero.

Pentru treptele următoare (JIT, AOT v11), regresia Ivy se verifică așa:

1. **Diferențial de cod.** Buildul cu bitul de profil prezent trebuie să genereze aceiași octeți JIT ca acum, pe aceleași intrări. Se verifică pe iMac, cu `--cpu=` restrâns.
2. **Oracolul NEON** (`tests/oracle`) rulează pe ambele profiluri, plus testul atomic 16 B.
3. **Pe MBP91, doar diferențial și doar la nevoie.** Nu se instalează nimic Core 2 pe MBP91.

## 5. Ce trebuie dovedit, în ordine

1. **P1 pe P5Q**: FĂCUT, PASS 08.12 19:39 (pass=7 fail=0).
2. **JIT Penryn** (C2-03): P2 FĂCUT, PASS pe P5Q 08.12 20:02. P3 FĂCUT, PASS pe P5Q 08.12 20:20 (calificare SIMD, garda sistemică în emițător); apoi performanța (GG-C2-ISS-016, 019).
3. **AOT v11** (C2-04).
4. **Fundația**: kernelul și KC Golden pe Penryn, separat de HAO, cu autorizare fizică separată.
5. **Kepler GK110B sub macOS 27**, cu lecțiile MBP91 privind NVIDIA ca GPU de ecran și compilatorul Metal.

## 6. Referințe

- `GG-C2-HARDWARE-INVENTORY.md`, `GG-C2-HARDWARE-PROFILE.json`, `GG-C2-CPU-COMPATIBILITY.md`, `GG-C2-HAO-SOURCE-AUDIT.md`
- `GG-C2-PATCH-REGISTRY.json` R4 (19 probleme, 1 rețetă: P1 și P2 calificate pe P5Q, P3 candidat de laborator)
- `GG-C2-NEXT-ACTION.md`, `LESSONS-FROM-MBP91.md`
- `C2-02/patches/GG-C2-HAO-PROFILE-PENRYN-P1.diff` (sha256 `5e8a8904…6f93`), ramura locală `core2/penryn-p1` @ `8441c2db`, nepublicată
- `C2-03/patches/GG-C2-HAO-PROFILE-PENRYN-P2.diff` (sha256 `978230e5…6fc26`, cumulativ P1+P2), aceeași ramură @ `4cb46b39`; proba `C2-03/GG-C2-PROBE-P2.sh`
- `C2-03/patches/GG-C2-HAO-PROFILE-PENRYN-P3.diff` (sha256 `bbb1655c…f05c`, cumulativ), ramura @ `b611f45e`; proba `C2-03/GG-C2-PROBE-P3.sh`; laboratorul `C2-03/tools/gg_c2_lab_p3.sh`

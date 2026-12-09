# GG-C2-CPU-COMPATIBILITY — R1 · CORE2

Intervenție: GG-C2-FEASIBILITY-R1 · 08.12.2026. Sursa datelor: `C2-00/raw/GG-C2-INVENTORY-RAW-R1.txt` (colector GG-C2-COLLECTOR-R1, sha256 `0610dedc…ede1`, rulat de Alex pe REDACTED_HOST la 17:16 UTC), sonda `gg_c2_cpuprobe` (sha256 `d37ec402…8423`, verificată la rulare: identică).

## 1. Procesorul confirmat

| Câmp | Valoare | Sursă |
|---|---|---|
| Model comercial | **Intel Core 2 Quad Q9300 @ 2.50 GHz** | CPUID 0x80000002-4 (instrucțiune hardware, în user space) și machdep.cpu.brand_string |
| Microarhitectură | **Penryn (Yorkfield, 45 nm)**, două dies dual-core în pachet | family 6, model 0x17 (23), stepping 7 (CPUID 1 EAX = 0x00010677, C1) |
| Nuclee / fire | 4 / 4 (fără Hyper-Threading) | machdep.cpu.core_count/thread_count |
| Microcod | 1797 (0x705) | machdep.cpu.microcode_version |
| Cache | L1d 32 KB 8-way, L1i 32 KB 8-way per nucleu; L2 3 MB 12-way, partajat de 2 nuclee (2 × 3 MB) ; linie 64 B; fără L3 | CPUID leaf 4 decodat |
| TSC | prezent, **fără Invariant TSC** (80000007 EDX bit 8 = 0), fără TSC-deadline, fără RDTSCP | CPUID |
| Hipervizor | nu (bit 31 = 0): hardware fizic | CPUID 1 ECX |

Concluzie: lista istorică „Q8300 sau Q9300” se închide: **Q9300**.

## 2. Capabilități: hardware (CPUID) vs OS (sysctl) vs execuție efectivă

| Extensie | CPUID hardware | macOS raportează | Execuție (sonda) | Observație |
|---|---|---|---|---|
| SSE, SSE2, SSE3 | 1 | da | OK | |
| SSSE3 | 1 | da | OK 0,67 ns | |
| SSE4.1 | 1 | da (`hw.optional.sse4_1: 1`) | OK 0,67 ns | |
| **SSE4.2** | **0** | **0** | CRC32 **OK 745 ns/op**, PCMPGTQ **OK 737 ns/op**, PCMPESTRI **SIGILL** | **emulare prin trap în kernel** (semnătura MouSSE: emulează doar POPCNT, PCMPGTQ, CRC32). De ~1000 de ori mai lent decât nativ |
| **POPCNT** | **0** | 0 | **OK 746 ns/op** | aceeași emulare |
| CMPXCHG16B | 1 | da (CX16) | OK 10 ns | baza atomicelor de 128 de biți |
| LAHF/SAHF în 64 biți | 1 | da (LAHF) | OK | folosit de JIT (`x_lahf`) |
| LZCNT/ABM | 0 | — | se decodează ca **BSR** (LZCNT(1)=0) | pericol semantic tăcut, nu SIGILL |
| TZCNT/BMI1 | 0 | — | rulează ca BSF | compatibil doar pentru intrare nenulă |
| MOVBE, XSAVE/OSXSAVE/XGETBV, AVX, AVX2, FMA, F16C, BMI1/2, AES-NI, PCLMULQDQ, RDRAND, RDTSCP | 0 | 0 | **SIGILL** | |
| MFENCE/LFENCE/SFENCE, PAUSE | 1 | — | OK | |

Diferența hardware/OS: CPUID și macOS spun același lucru (OpenCore nu falsifică CPUID în user space). Diferența reală este între **CPUID** și **execuție**: trei instrucțiuni SSE4.2/POPCNT rulează fără SIGILL, dar prin trap. Pentru HAO asta **nu** se socotește capabilitate: HAO decide după CPUID (corect), iar o cale prin trap de ~1800 de cicluri în bucla JIT ar fi inutilizabilă. Regula GG rămâne: nu se falsifică CPUID și nu se folosește emularea din kernel ca bază de profil.

## 3. Profilul Penryn față de profilul HAO existent

| Cerință HAO (`hao-x86_64-avx-cx16-v1`) | Q9300 | Efect |
|---|---|---|
| SSE2, SSE3, SSSE3, SSE4.1, CX16 | da | OK |
| SSE4.2 (poartă + CRC32/PCMPGTQ în JIT și compilator) | nu | poarta refuză; JIT și libhao emit instrucțiuni prinse doar de MouSSE (lent) sau SIGILL (PCMPxSTRx) |
| POPCNT (poartă + compilator) | nu | la fel |
| AVX (poartă; garanția de atomicitate movdqa 16 B) | nu | poarta refuză; garanția SDM §9.1.1 lipsește |
| AES, PCLMUL (opționale) | nu | deja gardate: fallback în interpretor |

Profil propus: **`hao-x86_64-penryn-cx16-v1`** = SSE2, SSE3, SSSE3, SSE4.1, CX16, LAHF64; fără SSE4.2, POPCNT, AVX; atomic 16 B numai prin `lock cmpxchg16b`. Detaliile de implementare sunt în `GG-C2-HAO-SOURCE-AUDIT.md` §3-5.

## 4. Relevanță pentru traducerea ARM64

- **Atomice**: CX16 prezent, deci CASP/LDXP/STXP sunt implementabile corect; LDP/STP cu atomicitate de pereche (LSE2) cer cmpxchg16b, mai lent (10 ns măsurat, față de ~0,7 ns un movdqa).
- **TSC neinvariant**: frecvența TSC poate varia cu stările de putere (EIST). Orice măsurare de performanță pe P5Q se face cu `mach_absolute_time` și cu mai multe repetări, iar CNTVCT_EL0 / commpage-ul HAO trebuie verificate pe Penryn (NOT_TESTED).
- **Concurență**: 4 nuclee pe două dies, fără L3 comun: transferul liniilor între die-uri trece prin FSB, deci testele de rupere atomică trebuie să pună scriitorii și cititorii pe dies diferite (afinitate neasigurabilă pe macOS; se rulează cu 4 fire și număr mare de iterații).
- **Microcod 0x705** și **fără XSAVE**: contextul de semnal este doar FXSAVE (512 B); calea `hao_sig_resume_ctx` cu `vec = 0` e cea folosită.

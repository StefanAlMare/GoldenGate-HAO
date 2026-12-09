# GG-C2-NEXT-ACTION — R14 · CORE2

Data: 09.12.2026, 01:40 · după P9 PASS pe P5Q (58/58).

## Unde suntem
- HAO cu profilul Penryn și libhao-ul Golden (9518510) e calificat pe P5Q (P1–P9 PASS, zero urme).
- Etapa A (C2-06) autorizată de Alex; KDK 25G429 descărcat; **blocată** de GG-C2-ISS-029 (Apple nu publică instalatorul 25G429).
- Handover complet: `GG-C2-HANDOVER-CHATGPT-R2.md` + `GG-C2-HANDOVER-R2.zip`.

## Acțiunea următoare
1. Alex rulează comanda read-only (conținutul Backup + copia config.plist) din firul CORE2.
2. Alex alege sursa donorului (ISS-029).
3. Construirea imaginii pe iMac, scanarea ISA, raportul; lista EFI; comanda pentru disk0s6, aprobată separat.

## Istoric: P9 (făcut) — PASS pe P5Q 09.12 01:06, pass=58 fail=0, ZERO_TRACES_PASS

## Decizii ale lui Alex

1. ~~Donorul~~: decis de Alex (09.12 00:28): **25G429**, ce rulează P5Q; deviațiile față de rețetele 25G342 se documentează. HAO revizia 2 e deja calificat pe 25G429 (P7, P8).
2. ~~Autorizarea etapei A~~: Da (09.12 01:11), Golden pe disk0s6 „Backup”; EFI îl face Alex. Scrierea pe disc: aprobare separată. Cerințe pentru fundație: cache-ul dyld x86_64 generic, MouSSE sau echivalent pentru SSE4.2/POPCNT, CPUID nefalsificat.

## Mai departe

1. **C2-07:** Kepler GK110B sub macOS 27.
2. **GG-C2-ISS-027 (opțional):** perechile pe SP încă blocate cu lock; doar dacă aplicațiile reale o cer.

## Istoric: P8 (făcut) — PASS pe P5Q 09.12 00:12, pass=52 fail=0, ZERO_TRACES_PASS

Comanda a fost `ssh USER@REDACTED_HOST 'bash -s' < C2-03/GG-C2-PROBE-P8.sh | tee C2-03/GG-C2-PROBE-P8.out | grep -v ...`; detaliile în registrul R13.

## Istoric: revizia 2 a runtime-ului (făcută în laborator, 08.12 23:40)

- Commit local 3491892 pe core2/penryn-p1; diff `C2-03/patches/GG-C2-HAO-RUNTIME-REV2.diff`. Include și 730f6a4 (GG-C2-PATCH-002).
- iMac, cuvântul Penryn: bench fib 26 → 9 ms, copiere LDP/STP 80 → 32 ms, CMGT .2D 1,4 → 0,2 ms; sarcina Swift 283 → 215 ms; jit_vector cu rutări 56824 → 1028 și 0 nepotriviri; profilul Ivy neschimbat (75 de obiecte identice).
- Comparația a fost făcută din SSE2, nu din SSE4.1 cum scria R9: SSE4.1 nu are pcmpgtq.

## Istoric: P7 (făcut)

### Proba P7 pe P5Q — PASS 08.12 22:52 (pass=4 fail=0)

**Comanda, din Terminal pe iMac.** Ieșirea completă se salvează în `C2-03/GG-C2-PROBE-P7.out`, iar pe ecran apare doar rezumatul.

```bash
ssh USER@REDACTED_HOST 'bash -s' < /Users/REDACTED/Desktop/Golden/GG-CORE2/C2-03/GG-C2-PROBE-P7.sh | tee /Users/REDACTED/Desktop/Golden/GG-CORE2/C2-03/GG-C2-PROBE-P7.out | grep -v $'^[FBICTH]\t'
```

**Rezultatul așteptat:** `SUMMARY pass=4 fail=0`, `RESULT P7 PASS`.

**Detalii:**
- Scriptul are sha256 `f5bc1d343e23299831c95598fcf8aa662fbd3c86811988a2c126d48029a2e44b`. Kitul se construiește cu `tools/gg_c2_kit_p7.sh`, iar scanerul e `probe-src/gg_c2_isa_boundary.c`.
- Autotestul pe iMac: 4/4, zero urme, 50 s.

**Ce face P7.** Inventariază, pe P5Q, ce cod nativ x86_64 cheamă ghesturile: libobjc, Foundation, CoreFoundation, libswiftCore și restul imaginilor încărcate în procesele HAO. Pentru fiecare, P7 notează instrucțiunile SSE4.2, POPCNT și AVX pe care le conține, adică ce depinde azi de MouSSE sau ar cădea fără el.
- **Rezultat:** lista a ce trebuie să ofere fundația Golden pe Core 2 (C2-06).
- **Inclus în aceeași comandă:** blocks2 secțiunea 5 (repusă după GG-C2-ISS-026).
- **Reguli:** citire doar, zero urme.

**Concluzie.**
- Nucleul atins de punte (libobjc, libSystem, libdispatch, libc++, CoreFoundation, Security) e curat pentru Penryn.
- MouSSE e necesar în hotar pentru 8 imagini și 83 de funcții, mai ales CoreGraphics; pe tot cache-ul, pentru 614 funcții.
- AVX și AVX-512 apar doar în biblioteci vectoriale cu dispecer CPU. Dispecerul trebuie să vadă CPUID-ul real, nefalsificat.
- Pentru fundația C2-06 rezultă:
  - cache-ul dyld x86_64 generic;
  - MouSSE sau un echivalent pentru SSE4.2/POPCNT;
  - CPUID nemodificat.
- Rămâne de verificat împărțirea exactă lzcnt/tzcnt (NOT_VERIFIED).

## Istoric: P6 (făcut)

### Proba P6 pe P5Q (Objective-C și Swift) — PASS, reevaluat 08.12 21:45

**Ce aduce P6.** Runtime-ul e același cu P5, octet cu octet; nu s-a schimbat nimic în HAO. P6 rulează pe Q9300 41 de programe arm64e construite din sursele oficiale HAO (`tests/guest`, `tests/objc`):
- **Swift:** key paths, `swift_dynamicCast` (-O și -Onone), metadate cu layout strings, descrierea tuturor celor 65536 de valori Float16, async nil;
- **concurența Swift:** async/await, task groups, actori, continuations, anulare, apelanți nativi async (cu o bibliotecă universală x86_64+arm64e);
- **Objective-C:** metadate (liste de metode relative, protocoale, ivar-uri, proprietăți, categorii, +load), protocoale moștenite între imagini, manipularea IMP-urilor, blocuri și câmpuri de biți peste puntea ghest/nativ.

**Cum se verifică.** Fiecare program rulează în JIT, `--interp` și dintr-un cache AOT făcut pe P5Q. Ieșirea și codul de ieșire trebuie să fie identice cu cele ale runtime-ului upstream Ivy de pe iMac (adresele sunt mascate), iar `emit_unguarded` trebuie să fie 0. Bibliotecile native de ajutor sunt compilate pentru Penryn, iar scanarea ISA le găsește curate.

**Ce e exclus.** Două cazuri upstream pică identic și pe runtime-ul Ivy, pe gazdă Intel, deci nu țin de Penryn (GG-C2-ISS-025).

**Pe iMac:**
- cu setul Penryn (kit de autotest): 42/42, `ZERO_TRACES_PASS`, 163 s;
- cu kitul real: 41/42, iar T1 pică intenționat, pentru că iMac-ul își face cache-uri cu profilul lui.

Pe Q9300 proba durează probabil 4–8 minute.

**Scriptul** este `C2-03/GG-C2-PROBE-P6.sh`, cu sha256 `ec81aecb567f8f0ddc78769ec9bc9cc0ac251f2a5edd964fc846d8b24bbfa25b`. Kitul are sha256 `0c8b51f2…b7e5`. Kitul se construiește cu `C2-03/tools/gg_c2_lab_p6.sh` (ghești și referință) și `C2-03/tools/gg_c2_kit_p6.sh`.

**Comanda folosită:**

```bash
ssh USER@REDACTED_HOST 'bash -s' < /Users/REDACTED/Desktop/Golden/GG-CORE2/C2-03/GG-C2-PROBE-P6.sh
```

**Rezultatul așteptat:** `SUMMARY pass=42 fail=0`, `RESULT P6 PASS`. `RESULT` cere și zero urme.

**Rezultat.**
- Rulările lui Alex au dat 41/42 (P6 21:13; P6D 21:32 cu detalii).
- Singura diferență a fost objcmeta, linia 137: P5Q a scris `[b 2.5 3]`, cum cere sursa, iar referința de pe iMac avea `[0 0.0 0]`.
- Cauza era o eroare a referinței: iMac-ul încarcă cache-ul x86_64h, cu prologuri VEX nerecunoscute de decodorul variadic HAO (GG-C2-ISS-026, reparat în GG-C2-PATCH-002 @ 730f6a4).
- Referința a fost regenerată integral; s-a schimbat doar acea linie.
- Față de referința corectată, P5Q e 42/42, cu `ZERO_TRACES_PASS`, fără re-rulare.
- Kitul și scripturile P6/P6D au fost reconstruite cu referința corectată; runtime-ul a rămas neschimbat.

## Istoric: P5 (făcut)

### Proba P5 pe P5Q — PASS 08.12 20:51 (pass=12 fail=0)

**Ce s-a schimbat în runtime (C2-04, commit local `e1bb0f6`):**
- **Fără format nou.** Un cache numește deja libhao-ul care l-a generat, iar în build-ul Penryn antetul înregistrează și sse42/atom16. De aceea un cache făcut pe un procesor cu SSE4.2 e refuzat pe nume, iar unul de la build-ul Ivy e refuzat ca „altă versiune hao”. Refuzul general al cache-urilor v10 din P1 a fost retras.
- **`--cpu=baseline` înseamnă nimic opțional** (ce are orice Core 2). Un cache de release făcut pe iMac e identic cu cel făcut pe Q9300.
- **Generatorul refuză** să scrie un cache al cărui cod cere ceva peste profilul din antet.
- **Două reparații sistemice găsite de suita oficială AOT:**
  - statisticile Penryn se citesc acum odată cu instantaneul de pornire, fără getenv (GG-C2-ISS-021);
  - codul compilat fără define-ul profilului nu se mai poate lega de libhao Penryn (GG-C2-ISS-022).
- **Build-ul Ivy** a rămas identic secțiune cu secțiune.

**Ce verifică P5 pe Q9300:**

| Test | Ce verifică |
|---|---|
| T1 (×3) | `hao --aot` pe P5Q înregistrează profilul 0, iar fișierul e octet cu octet cel făcut de iMac cu `--cpu=baseline` |
| T2 (×3) | programele rulează din aceste cache-uri: încărcate, răspuns corect, `emit_unguarded=0` |
| T3 | `hao --aot --check` le găsește valide |
| T4 | cache-urile făcute de iMac pentru procesorul lui (aes, pclmul, sse42, atom16) sunt refuzate pe nume, iar programele rulează corect |
| T5 | cache-urile build-ului Ivy sunt refuzate, iar programele rulează corect |
| T6 | `tests/aot/policy.c`, varianta Penryn: validarea cache-urilor, încrederea în directoare, cuvântul CPU al lui Q9300 (443 de verificări, 200000 de antete mutate) |
| T7 | `tests/aot/cpu_profile.c`, varianta Penryn (GG-C2-ISS-018): CRC32/CRC32C/CMGT .2D merg la helper cu aceeași stare; aceiași octeți în emisia JIT, AOT și de recuperare |
| T8 | `tests/host/jitlock.c aot`: 40 de copii încărcate cât timp 4 fire traduc, 3 rulări |

**Pe iMac:**
- cu setul Penryn (kit de autotest): 12/12, `ZERO_TRACES_PASS`, 25 s;
- cu kitul real: 8/12, iar T1 ×3 și T4 pică intenționat, pentru că iMac-ul are SSE4.2.

**Scriptul** este `C2-03/GG-C2-PROBE-P5.sh`, cu sha256 `60162fbd9ac44d1cd95f5b75471f76b112ed8c6244503db99d647f1d5ed527ea`. Kitul are sha256 `02f7ce76…ef53` și se construiește cu `C2-03/tools/gg_c2_kit_p5.sh`. Totul rulează în directorul temporar al probei, cu cale canonică.

**Comanda folosită:**

```bash
ssh USER@REDACTED_HOST 'bash -s' < /Users/REDACTED/Desktop/Golden/GG-CORE2/C2-03/GG-C2-PROBE-P5.sh
```

**Rezultatul așteptat:** `SUMMARY pass=12 fail=0`, `RESULT P5 PASS`. `RESULT` cere și zero urme.

## Istoric: P4 (făcut)

### Proba P4 pe P5Q — PASS 08.12 20:29 (pass=12 fail=0)

**Ce aduce P4.** Rulează pe Q9300 real testele upstream ale HAO pentru concurență și frontierele ABI. Runtime-ul e același cu P3 și toate testele rulează fără referințe arm64 native.

| Test | Ce verifică |
|---|---|
| T1 | smoke cu JIT: garda Penryn e activă (`jit_declined>=1`, `emit_unguarded=0`) |
| T2 | `tests/host/fork.c`: 300 de fork-uri cât timp alte fire țin lock-urile JIT, thunk, semnături, bridge, dispoziții de semnal și indexul de nume; fiecare copil traduce, face thunk-uri și iese cu 0 |
| T3 | `gmap.c`: citiri lock-free în timp ce tabelele cresc, plus fork |
| T4 | `bridge.c`: tabela de planuri bridge, citiri lock-free în timp ce crește, callback-uri imbricate |
| T5 | `jitlock.c` (4 verificări): pool-urile de thunk-uri de semnături și closure-uri sub contenție (`sigs`, `closure-20000`, `closure-60000`); cache JIT plin de 8 MB, adică trecerea JIT ↔ interpretor cu flaguri vii (`full`) |
| T6 | `stubfollow.c`: toate tipurile de stub-uri de intrare |
| T7 (frontierele ABI) | contractele callback-urilor native; sloturile de argumente pe stivă x86_64; layout-ul tipurilor comparat cu clang (108 verificări) |

**Atenție la T5.** Verificarea `sigs` oprește intenționat un proces copil cu SIGABRT (GG-C2-ISS-020). Proba așteaptă raportul de crash și îl șterge, așa că starea finală rămâne zero urme.

**Pe iMac** (08.12, 20:26, HOME real): 11 din 12 în 40 s, cu `ZERO_TRACES_PASS`. T1 pică intenționat, pentru că iMac-ul are SSE4.2. Toate testele au trecut și în laborator, cu setul Penryn (`HAO_CPU_FEATURES=0`).

**Scriptul** este `C2-03/GG-C2-PROBE-P4.sh`, cu sha256 `7be6dca37616ab9e15ab44798f47c74e4ef482d93859afc41110e61c407b046b`. Kitul are sha256 `4064e48c…e656`. Fișierele temporare ale testelor rămân în directorul probei, pentru că `TMPDIR` e redirecționat acolo.

**Comanda folosită:**

```bash
ssh USER@REDACTED_HOST 'bash -s' < /Users/REDACTED/Desktop/Golden/GG-CORE2/C2-03/GG-C2-PROBE-P4.sh
```

**Rezultatul așteptat:** `SUMMARY pass=12 fail=0`, `RESULT P4 PASS`. `RESULT` cere și zero urme.

## Istoric: P3 (făcut)

### Proba P3 pe P5Q — PASS 08.12 20:20 (pass=11 fail=0)

**Ce aduce P3.**
- **Garda Penryn devine sistemică.** În P2 era punctuală, la două locuri (PCMPGTQ și CRC32). Acum emițătorul x86 al HAO declară, pentru fiecare instrucțiune pe care o codifică, ce extensie de CPU cere: SSE4.2, AES, PCLMUL, SHA, MOVBE, LZCNT, TZCNT sau AVX.
  - Dacă Q9300 nu are extensia cerută, instrucțiunea ARM merge la interpretor, indiferent din ce cale de cod vine.
  - Contorul `emit_unguarded` numără orice scăpare și trebuie să rămână 0.
  - Garda contează pentru că pe P5Q MouSSE ar emula tăcut o instrucțiune scăpată, fără să cadă nimic. Acum scăparea se vede.
- **Testele upstream de translator rulează pe Q9300 real**, fără referințe arm64 native, deci nu e nevoie de un Mac Apple silicon:
  - `jit_vector`: 1,25 milioane de cazuri SIMD/FP/load-store, JIT comparat cu interpretorul;
  - `helper_descriptor`;
  - `round16`;
  - `imm_cond`.

**Pe iMac, cu setul exact de extensii Penryn** (`tools/gg_c2_lab_p3.sh`):
- 0 nepotriviri de rezultat;
- 56824 aserțiuni de rutare, adică operații care pe Penryn merg corect, dar lent, prin interpretor (GG-C2-ISS-019).

**Buildul implicit (Ivy)** rămâne identic.

**Ce rulează proba:**

| Test | Ce face |
|---|---|
| T0 | șterge urmele P1/P2 rămase pe P5Q, dacă există |
| T1 | smoke cu JIT: ieșirea exactă, `jit_declined>=1`, `emit_unguarded=0` |
| T2 | smoke cu interpretor |
| T3 | atomic16 de 2 ori |
| T4 | ro16 cu JIT și cu interpretor, cu `emit_unguarded=0` |
| T5 | oracolul upstream atomic16 |
| T6 | `jit_vector` upstream: 0 nepotriviri de rezultat; numărul de rutări e afișat informativ (iMac: 56824) |
| T7 | `helper_descriptor` |
| T8 | `round16` |
| T9 | `imm_cond` |

La final: `ZERO_TRACES_PASS`.

**Scriptul** este `C2-03/GG-C2-PROBE-P3.sh`, cu sha256 `b7426b3c040f733d0eff80996809d78be7ef883d8025da64185a04b1fad24d7a`. Kitul are sha256 `59861570…c774`. Pe iMac (08.12, 20:16): 10 din 11 în 39 s, cu `ZERO_TRACES_PASS`. T1 pică intenționat, pentru că iMac-ul are SSE4.2. Pe Q9300 durata estimată este de câteva minute.

**Comanda folosită:**

```bash
ssh USER@REDACTED_HOST 'bash -s' < /Users/REDACTED/Desktop/Golden/GG-CORE2/C2-03/GG-C2-PROBE-P3.sh
```

**Rezultatul așteptat:** `SUMMARY pass=11 fail=0`, `RESULT P3 PASS`, `ZERO_TRACES_PASS`. Pentru măsurători mai sunt utile liniile `secs=` din T6 și liniile `hao: gg-c2` din T1/T4.

## Istoric: P2 (făcut)

### Proba P2 pe P5Q — PASS 08.12 20:02 (pass=8 fail=0)

**Context.** P1 a dovedit interpretorul Penryn pe Q9300. Felia P2 face trei lucruri:

1. **Pornește JIT-ul**, cu două gărzi pe biții de profil `HAO_CPU_SSE42` și `HAO_CPU_ATOM16`:
   - pentru CRC32 și PCMPGTQ, instrucțiunea se reface prin interpretor;
   - perechile atomice de 16 B merg tot la interpretor.
2. **Repară un defect latent din P1**: un LDP/LDXP aliniat dintr-o pagină read-only cădea cu SIGBUS, pentru că cmpxchg16b scrie. Defectul a fost reprodus pe iMac. Acum faultul e recuperat, iar paginile care nu pot deveni scriibile sunt reținute.
3. **Rulează și testul oficial al HAO** pentru atomicitatea perechilor (`tests/oracle/atomic16.c`).

Buildul implicit (Ivy) rămâne identic ca instrucțiuni și date.

**Ce rulează proba:**

| Test | Ce face |
|---|---|
| T0 | șterge urmele probelor anterioare găsite pe P5Q (rapoarte `.ips` ale proceselor noastre, directoare `ggc2.*`) și le numără |
| T1 | JIT Penryn: ieșirea exactă a smoke-ului și `jit_sse42_declined>=1` (dovada că pe Penryn CRC32/PCMPGTQ nu se emit) |
| T2 | interpretor: aceeași ieșire |
| T3 | atomic16 cu JIT, de 3 ori |
| T4 | ro16 (memorie read-only), cu JIT și cu interpretor |
| T5 | oracolul upstream atomic16: interpretor și JIT, bază registru și SP, pagini read-only, plus controlul care trebuie să se rupă |

La final se verifică urmele (`ZERO_TRACES_PASS`). Fiecare proces are watchdog. Proba nu folosește sudo și nu instalează nimic.

**Scriptul** este `C2-03/GG-C2-PROBE-P2.sh`, cu sha256 `65032d0f8688fabdc39841fbc4750910b714f9ed5d009fa2ebdaa7b08c14e816`. Kitul inclus are sha256 `a0d8c586…dc6`.

**Pe iMac (08.12, 20:05)** rezultatul a fost 7 din 8, cu `ZERO_TRACES_PASS`. T1 a picat, cum era de așteptat: iMac-ul are SSE4.2, deci nu declină nimic.

**Comanda folosită:**

```bash
ssh USER@REDACTED_HOST 'bash -s' < /Users/REDACTED/Desktop/Golden/GG-CORE2/C2-03/GG-C2-PROBE-P2.sh
```

**Rezultatul așteptat** este `SUMMARY pass=8 fail=0`, `RESULT P2 PASS` și `ZERO_TRACES_PASS`. Liniile `hao: gg-c2 ...` din T1 și T4 dau măsurătorile de pe Penryn: faulturi, pagini reținute și instrucțiuni declinate.

## Istoric: P1 (făcut)

### Proba P1 pe P5Q — PASS 08.12 19:39 (pass=7 fail=0)

**Ce este.** Primul cod HAO rulat pe Penryn. Profilul `hao-x86_64-penryn-cx16-v1` rulează în modul interpretor, sub Tahoe-ul existent, fără instalare. Este o probă fizică, deci o rulează doar Alex, iar rularea ei înseamnă autorizarea lui.

**Ce face pe P5Q:**
- Despachetează un kit de 2,6 MB în `$TMPDIR/ggc2.XXXXXX` și verifică manifestul sha256.
- Redirecționează cache-ul HAO în același director temporar.
- Rulează patru teste:

| Test | Ce face | Rezultat așteptat |
|---|---|---|
| T1 (negativ) | runtime-ul v2 neschimbat pe Penryn | refuz, cod 126, „lacks SSE4.2” |
| T2 | runtime-ul P1 rulează un program arm64 (CRC32C, CMGT .2D, CNT, CASP) | ieșirea exactă de pe iMac: `crc=6454de24 gt=ffffffffffffffff,0 cnt=80 pair=7:9` |
| T3 | atomice de 128 biți cu 4 fire, de 5 ori | `torn=0`, contor exact, PASS la fiecare rulare |
| T4 | rulare informativă cu `-v` | — |

- Fiecare proces are un watchdog de 180 s, așa că nimic nu rămâne agățat.
- La final:
  - șterge directorul temporar;
  - șterge rapoartele de crash ale proceselor probei, dacă există; când un proces a căzut, mai întâi așteaptă ca ReportCrash să termine de scris;
  - șterge `~/Library/Caches/hao`, doar dacă l-a creat proba;
  - verifică și scrie `ZERO_TRACES_PASS` sau `ZERO_TRACES_FAIL`.

**Ce nu face:** nu folosește sudo; nu scrie în `/usr`, `/Library`, EFI sau pe alt volum; nu instalează nimic. Singurele urme pe care nu le controlăm sunt intrarea de login SSH și jurnalul unificat macOS, și le declarăm aici.

**Scriptul** este `C2-02/GG-C2-PROBE-P1.sh`, cu sha256 `c3c69ac26c164a14e50d4428ff045e720af75f69f880b8945446078632808f41`. Kitul inclus are sha256 `f3170fd28aa866367dedb04960a54dd1af66333c8fb197bba8f7169043427181`. Pe iMac, ultima rulare de verificare (08.12, 19:35):
- T1 a dat FAIL, cum era de așteptat, pentru că iMac-ul are SSE4.2;
- T2 și T3 (de 5 ori) au trecut;
- verificarea finală a dat `ZERO_TRACES_PASS`.

Watchdogul a fost verificat separat: un proces agățat se oprește la limită, fără procese rămase.

**Comanda, din Terminal pe iMac** (parola SSH o introduce Alex):

```bash
ssh USER@REDACTED_HOST 'bash -s' < /Users/REDACTED/Desktop/Golden/GG-CORE2/C2-02/GG-C2-PROBE-P1.sh
```

**Rezultatul așteptat pe P5Q** este `SUMAR pass=7 fail=0` și `RESULT P1 PASS`, cu `ZERO_TRACES_PASS`. Rezultatul complet se lipește în fir.

**Cum citim rezultatul:**
- **T1 FAIL**: poarta nu refuză Penryn. Ar însemna că CPUID-ul văzut de proces e altul decât cel inventariat; ne oprim și investigăm.
- **T2 cu SIGILL**: există o instrucțiune negardată în libhao Penryn. Scannerul ISA o caută pe adresa din ieșire, iar reparația intră în profil, nu în aplicație.
- **T2 cu altă ieșire**: diferență semantică în interpretor pe Penryn (de exemplu, POPCNT/LZCNT decodate tăcut ca BSR). Comparăm cu iMac-ul, instrucțiune cu instrucțiune.
- **T3 cu `torn>0`**: atomicitatea de 16 B prin cmpxchg16b nu ține pe Penryn. Atunci profilul nu e valid, iar JIT-ul nu începe.
- **Rulare oprită de watchdog**: interpretorul e prea lent sau blocat pe Penryn. Măsurăm separat.

### Planul C2-03 față de ce s-a făcut în P2

Planul de după P1 s-a realizat în P2, cu câteva diferențe:
- **POPCNT.** Bitul `HAO_CPU_POPCNT` nu a fost necesar: auditul JIT nu a găsit nicio emisie POPCNT.
- **PCMPGTQ.** Toate cele 18 locuri sunt acoperite de o singură regulă: fără SSE4.2, instrucțiunea se reface prin interpretor. Helperul `vcmpgt64` rămâne o optimizare.
- **Perechile X de 16 B.** În JIT merg deocamdată prin interpretor. Emisia inline e GG-C2-ISS-016.
- **COW după fork.** Testul nu a fost făcut: NOT_TESTED.

## Ce NU se face până la autorizare

- imaginea Golden Gate pentru Core 2;
- orice scriere pe discul P5Q în afara directorului temporar al probei;
- publicarea ramurii locale `core2/penryn-p1` (e1bb0f6, P1+P2+P3+C2-04) sau propunerea ei upstream.

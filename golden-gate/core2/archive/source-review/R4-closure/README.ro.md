# Recuperare surse CORE2 R4 — verificare incrementală

[Construire pas cu pas](../../../BUILD.ro.md) — surse, cerințe, comenzi, rezultate și limite.


[English](README.md) · [Dosar R4](../../../CHECKPOINT-20261210-R4.ro.md) · [Inventar de intrare și proveniență](INTAKE.json) · [SHA-256](SHA256SUMS.txt)

Predarea Claude conține 86 membri publici în două ZIP-uri, toate căile și dimensiunile declarate fiind regăsite. Manifestul declară suplimentar 218 înregistrări private, 13 hash-only și 43 referințe identice deja publicate. Aceste înregistrări nu sunt toate verificate individual și arhiva privată nu a fost transmisă. Nu este release sau închidere integrală a surselor.

## Seria Penryn recuperată
Șapte patch-uri generate din ramura locală existentă, baza e0422273, capul istoric 951851083a0c. Toate cele șapte SHA-256 corespund manifestului. Lanțurile de identificatori Git pre/post pentru cele 27 de fișiere coincid cu cele patru delte cumulative verificate anterior, fără tranziții rupte. Aplică **ori seria incrementală, ori seria cumulativă**, nu ambele. Nu s-a reconstruit independent binarul și nu s-a repetat P9.

| Patch | SHA-256 |
|---|---|
| [0001-CORE2-Penryn-profile-P1-slice-interpreter-only-cmpxc.patch](penryn-series/0001-CORE2-Penryn-profile-P1-slice-interpreter-only-cmpxc.patch) | `69e6092e02b9…` |
| [0002-CORE2-Penryn-profile-P2-slice-JIT-gated-by-SSE42-ATO.patch](penryn-series/0002-CORE2-Penryn-profile-P2-slice-JIT-gated-by-SSE42-ATO.patch) | `044c50380311…` |
| [0003-CORE2-Penryn-guard-in-the-x86-encoder-systemic-emiss.patch](penryn-series/0003-CORE2-Penryn-guard-in-the-x86-encoder-systemic-emiss.patch) | `80e5ecf47374…` |
| [0004-CORE2-C2-04-AOT-caches-for-the-Penryn-profile.patch](penryn-series/0004-CORE2-C2-04-AOT-caches-for-the-Penryn-profile.patch) | `4958c21d769a…` |
| [0005-CORE2-varsniff-reads-VEX-encoded-va_start-XMM-saves-.patch](penryn-series/0005-CORE2-varsniff-reads-VEX-encoded-va_start-XMM-saves-.patch) | `1c960d376fd5…` |
| [0006-CORE2-Penryn-runtime-revision-2-inline-X-pair-atomic.patch](penryn-series/0006-CORE2-Penryn-runtime-revision-2-inline-X-pair-atomic.patch) | `66d73244fe66…` |
| [0007-CORE2-Golden-libhao-series-on-the-Penryn-profile-C2-.patch](penryn-series/0007-CORE2-Golden-libhao-series-on-the-Penryn-profile-C2-.patch) | `e57ed68c8717…` |

Licență upstream: [MIT](https://github.com/lythka/hao-runtime/blob/e0422273b6c78d35b065c903c2342cb3205b5286/LICENSE). Antetul autorului a fost anonimizat de exportator; hash-urile de aici identifică exact fișierele exportate, nu obiectele Git originale.

## XCRUN
[Manifestul payload](xcrun/payload-manifest.json), [manifestul embed](xcrun/embed/manifest.json) și [jurnalul embed](xcrun/embed/embed.log) au fost recuperate și verificate SHA-256. Cele trei unelte Python sunt identice cu upstream 52774882; legăturile exacte și amprentele sunt în INTAKE.json. Nu duplicăm codul upstream. Manifestul conține numai identitățile intrărilor/ieșirilor, nu binare Apple sau payload instalabil. Generatorul efectiv și comenzile private R5/R6/R7 trebuie recuperate în formă redactată înainte de acceptarea reproducerii.

## Ce trebuie recuperat
Lista concretă este în INTAKE.json. SimpleBCM rămâne restricționat până la clarificarea licenței și a producerului adaptării alpha/EAPOL. Scripturile P2–P9 cu kituri compilate și arhivele tar.gz imbricate nu sunt publicate orbește. Recuperează fișierele text separate și rapoartele fizice redactate din materialele existente, fără retest. Registrul R83 trebuie furnizat separat. GG-C2-45 rămâne suspendat, PATCH-015 HOLD, PATCH-016 workaround; Safari navigare rămâne deschis. Nicio rețetă nu este promovată pentru activare automată.

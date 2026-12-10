# [CORE2] R6.2 · materialele cerute pentru audit (handover R6.1 / R122 → R6G, punctul 7) · 10.12.2026

Doar ce s-a cerut; nimic din R1/R2/R6/R6.1 retransmis, nicio probă repetată pe țintă. Bonurile sunt redactate: căile utilizatorului → `~`, IP-uri → `<IP-P5Q>`/`<IP-LAN>`, directorul temporar → `<TMPDIR>`. Fără binare, shadere sau imagini Apple.

| Fișier | Ce este |
|---|---|
| `GG-C2-LSSLICE-STUB-ISA-BON.txt` | bonul ISA LS-SLICE menționat în R5 (hao-stub și stub.o, x86-64-v2) |
| `bonuri/GG-C2-53-precompilare-095157.txt` | Safari: precompilarea reală în spațiul clientului (1259 s), apoi redeschidere: 29/29 pipeline-uri, cea mai lentă 82 ms, 0 compilări cerute de GPU, 0 „GPU unresponsive” |
| `bonuri/GG-C2-54-pass-110445.txt` | Safari: 2 runde × 3 pagini. Titlurile paginilor nu s-au putut citi (osascript a depășit limita de 14 s: „Alarm clock”), deci titlul e **necalificat**. Jurnalul intervalului: 96/96 pipeline-uri, cel mai lent 610 ms, 15 compilări cerute de GPU, **1 „GPU unresponsive”**, 0 rapoarte de cădere |
| `bonuri/GG-C2-55-pcq-112343.txt` | instalarea agentului PCQ (PATCH-023) și primul ciclu: intrarea Xgc din seed compilată și pusă în depozit în 2 s |
| `bonuri/GG-C2-56-r3-122043.txt` | biblioteca Kepler r3 (PATCH-024): cap2 → r3, snapshot nou verificat read-only |
| `bonuri/GG-C2-63-compat-122137.txt` | CoreWiFi + CoreSpotlight (PATCH-025/026), 5 fișiere citite înapoi și verificate în snapshotul nou. Notă: „snapshot de pornire înainte: niciunul” = `listSnapshots` citit cu volumul nemontat (eroare de plist); drumul de întoarcere a fost originalele din `~/GG-E0/c2-63-orig`. Corectat în GG-C2-70 (rootto cu volumul montat) |
| `bonuri/GG-C2-65-verificare-123724.txt`, `-124428.txt` | verificarea după repornire: hash-urile r3/CoreWiFi/CoreSpotlight, 0 căderi corespotlightd/managedcorespotlightd/symptomsd/airportd/sharingd; hybridsearchd ținut oprit prin PATCH-027 (configurare temporară) |
| `bonuri/GG-C2-66-jscavx-132612.txt` | instalarea Cryptex R6F (JSC-AVX, PATCH-028): R6E → R6F, pereche os.dmg = os.clone.dmg verificată |
| `bonuri/GG-C2-67-jit-134508-FAIL-rc127.txt` | prima rulare JIT: **eșuată din scriptul de test** (`env: to`), nu din JSC; nimic schimbat |
| `bonuri/GG-C2-67-jit-134658-PASS.txt` | rularea corectată: JIT permis, rezultate JS corecte, 0 căderi. Dovedește JIT permis + execuție corectă; **nu** dovedește execuția pe nivelurile DFG/FTL (în registru, BL-JSC-TIER) |
| `GG-C2-L1-MANIFEST.txt` | C2-L1: baza 9518510 + seria 08..21 (sha per patch), HEAD/arbore git, comanda de construire, sha și LC_UUID, bonul ISA comparat cu libhao-ul instalat, sha256 pentru fiecare fișier sursă |
| `GG-C2-REPRO-BON.txt` (+ `GG-C2-REPRO-BON.sh`) | bonul reconstruirilor declarate identice, refăcute azi pe iMac în director temporar: r3, cap2, cap1, corewifi_compat, corespotlight_compat, gg_macho, gg_jscavx identice la octet; gg_pcq și gg_xgc identice în `__text`, fișierul diferă (flag-urile de legare nenotate) |
| `GG-C2-PATCH-REGISTRY.json` | registrul **R124**: ISS-037 corectat (istoricul păstrat în `istoric_stare`), regula de publicare, calificarea GG-C2-69, tranzacția GG-C2-70 r2, backlog-ul de consolidare |
| `GG-C2-HARDWARE-PROFILE.json` | profilul R6.2 (Wi-Fi corectat) |

Wi-Fi: rezultat funcțional obținut cu SimpleBCM (autor laobamac), adaptat pentru Golden Gate. Nu se publică EFI, fragmente de configurație, kext sau implementarea SimpleBCM.

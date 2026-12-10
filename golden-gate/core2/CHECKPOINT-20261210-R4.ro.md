# CORE2 — checkpoint R4, 10 decembrie 2026

[Construire pas cu pas](BUILD.ro.md) — surse, cerințe, comenzi, rezultate și limite.


[English](CHECKPOINT-20261210-R4.md) · [Dosar Core 2](README.ro.md) · [Cronologie](CHRONOLOGY.ro.md) · [Matrice surse/dovezi](R4-CLAIM-EVIDENCE.json)

**Predare de surse și dovezi, nu release.** Handover Claude R4, ora 02:35 EET. ASUS P5Q / Q9300 / GTX 780 Ti, Golden 26B131, HAO Penryn 9518510, Cryptex R6E și identitate r5e raportate. E0, istoricul R3 și calificarea P9 sub Tahoe se păstrează.

Auditul pachetului: 80/80 intrări SHA-256 interne corespund; 75 fișiere text arhivate, 5 artefacte compilate excluse. SHA-256 ZIP calculat local, fără checksum extern R4 furnizat. Predarea privată de dovezi nu a fost primită. Confirmările din handover sunt raportări ale executorului/proprietarului, nu retest independent sau dovadă de reproducere completă. Nu promovăm nicio rețetă la activare automată.

[Handover R4](archive/source-review/R4/GG-C2-HANDOVER-CHATGPT-R4.md) · [Registru R78 istoric](archive/source-review/R4/GG-C2-PATCH-REGISTRY.json) · [Profil R4 istoric](archive/source-review/R4/GG-C2-HARDWARE-PROFILE.json) · [Inventar de integritate](archive/source-review/R4/PUBLICATION-INTEGRITY.json) · [Surse R4](archive/source-review/R4/README.ro.md).

## Afirmație → fișiere → dovadă → ce trebuie recuperat

**Regulă:** fiecare afirmație publică are ID și referințe. Sursele istorice nu sunt comenzi de executat; hash-urile intrărilor se reconciliază la build. Coloana de recuperare cere materialele exacte deja produse de Claude, nu repetarea testelor.

### ISS-037 — Owner EFI / SimpleBCM

**Wi-Fi BCM94360 raportat recuperat** — `OWNER_CONFIRMED_IN_R4`.

Fișiere: [GG-C2-18-VERIFICA.sh](archive/source-review/R4/C2-06/E0/kit/GG-C2-18-VERIFICA.sh) · [GG-C2-18-VERIFICA-IMAC.sh](archive/source-review/R4/C2-06/E0/kit/GG-C2-18-VERIFICA-IMAC.sh) · [GG-C2-HANDOVER-CHATGPT-R3.md](archive/source-review/R3/GG-C2-HANDOVER-CHATGPT-R3.md).

**De recuperat exact:** Sursa exactă SimpleBCM 5544E0D3: revizia upstream, diff-ul local sau sursele originale adăugate, comanda de build/SDK/flags, licența și SHA-256 complet al binarului cu prefix 1239cc0c; fragment Kernel/Add fără date private (dependențe, ordine, interval kernel, nu EFI complet); raportul GG-C2-18 `verifica-golden-*`, inclusiv `2-wifi.txt`, și confirmarea existentă a conectării de la 19:42.

### ISS-038 — PATCH-010

**NTFS read-write raportat pe volumul Windows; FAT/exFAT/EFI necalificate distinct** — `OWNER_CONFIRMED_NTFS_RW_ONLY`.

Fișiere: [GG-C2-17-REPARA-IMAC.sh](archive/source-review/R4/C2-06/E0/kit/GG-C2-17-REPARA-IMAC.sh) · [GG-C2-18-VERIFICA.sh](archive/source-review/R4/C2-06/E0/kit/GG-C2-18-VERIFICA.sh) · [GG-C2-12-FS-IMAC.sh](archive/source-review/R3/C2-06/E0/kit/GG-C2-12-FS-IMAC.sh) · [GG-FSKIT-F-R1.command.txt](../build-e/r4-source/historical/scripts/GG-FSKIT-F-R1.command.txt) · [GG-NTFS-GUARD-R3.command](../build-e/r6e-source/export/data/ntfs-guard-r3/GG-NTFS-GUARD-R3.command) · [gg-ntfsd.c](../build-e/r6e-source/export/data/ntfs-guard-r3/gg-ntfsd.c) · [ggntfs_core.h](../build-e/r6e-source/export/data/ntfs-guard-r3/ggntfs_core.h) · [ggntfs_util.c](../build-e/r6e-source/export/data/ntfs-guard-r3/ggntfs_util.c).

**De recuperat exact:** SHA-256 exacte ale celor cinci intrări F-R1 și NTFS-GUARD-R3 folosite de GG-C2-17 (reutilizăm sursele publice dacă identice), fr1.sh/c2fs.sh generate sau bonul generării; rapoartele `REPARA-*`, `repara-golden-*`, `chitanta-*.txt`, GG-C2-18 `1-fs-dyld.txt`, dovada existentă NTFS read-write de la 21:51; proveniența macFUSE 5.5.0 și fragment Kernel/Add fără date private; Portfile ntfs-3g 2026.9.28_0, variante, patch-uri/hash-uri sursă și bon build. Dovezi FAT/exFAT/EFI și rollback doar dacă există.

### ISS-044 — PATCH-012 / PATCH-015 HOLD

**Integrare aplicații ARM64 pe Data, șapte aplicații raportate; etapa celor patru protejate neaplicată** — `APPLIED_PARTIAL_REPORTED`.

Fișiere: [GG-C2-21-LANSATOR.sh](archive/source-review/R4/C2-06/E0/kit/GG-C2-21-LANSATOR.sh) · [GG-C2-21-LANSATOR-IMAC.sh](archive/source-review/R4/C2-06/E0/kit/GG-C2-21-LANSATOR-IMAC.sh) · [GG-C2-22-SIP4.sh](archive/source-review/R4/C2-06/E0/kit/GG-C2-22-SIP4.sh) · [GG-C2-16-LSSLICE-IMAC.sh](archive/source-review/R3/C2-06/E0/kit/GG-C2-16-LSSLICE-IMAC.sh) · [GG-HAO-ARM64-LS-SLICE-R2.command](../build-e/r6e-source/export/scripts/xcode/GG-HAO-ARM64-LS-SLICE-R2.command) · [gg_lsinv.py](../build-e/r6e-source/export/tools/xcode/gg_lsinv.py) · [gg_root_install.sh](../build-e/r6e-source/export/tools/xcode/gg_root_install.sh).

**De recuperat exact:** Arborele exact LS-SLICE r2b/payload2 cu manifest, generator și bon de compilare/semnare a feliei x86_64 HAO (Penryn), hash-urile scripturilor, GG-C2-16 --apply și GG-C2-21 `lansator-*.txt`, `tipuri.txt` și TSV handlere înainte/după, lista aplicațiilor și observațiile de lansare/rollback. PATCH-015 rămâne neaplicat; cerem doar planul păstrat și dovada neaplicării, nu binarele Apple protejate modificate.

### ISS-045 — PATCH-014

**xcrun și clang raportate funcționale; nu calificare Xcode integrală** — `OWNER_CONFIRMED_IN_R4`.

Fișiere: [GG-C2-20-XCRUN.sh](archive/source-review/R4/C2-06/E0/kit/GG-C2-20-XCRUN.sh) · [GG-C2-20-XCRUN-IMAC.sh](archive/source-review/R4/C2-06/E0/kit/GG-C2-20-XCRUN-IMAC.sh) · [linii.txt](archive/source-review/R4/C2-06/E0/kit/xcrun-r1/linii.txt) · [xcrun_main-typed-entry-R1.diff](../build-e/r3-source/export/R3-active/00-hao-core/original-patches/xcrun_main-typed-entry-R1.diff) · [CORE2-PENRYN-SOURCE.manifest](CORE2-PENRYN-SOURCE.manifest).

**De recuperat exact:** Generatorul și sursa de build exactă XCRUN-HAO R5 cu invocarea care produce xcrun/ar/actool (inclusiv 78 aliasuri ar și 16 actool), SDK/compiler/flags/semnare, generator linii.txt, hash-urile intrărilor Apple locale autorizate și ale ieșirilor/CDHash. Bonul GG-C2-20 `xcrun-*.txt` cu snapshot/bless și martorul xcrun/clang de la 20:22, aprobarea și rollback-ul. Nu se trimit binare Apple originale/modificate; se recuperează contractul de generare.

### ISS-046 — PATCH-013

**Mesajul repetitiv dyld ENOENT raportat eliminat** — `REPORTED_CONFIRMED_AFTER_REBOOT`.

Fișiere: [GG-C2-17-EXTRA.sh](archive/source-review/R4/C2-06/E0/kit/GG-C2-17-EXTRA.sh) · [GG-C2-18-VERIFICA.sh](archive/source-review/R4/C2-06/E0/kit/GG-C2-18-VERIFICA.sh).

**De recuperat exact:** Raportul GG-C2-17 `repara-golden-*`, inclusiv `dyld-xcrun.txt` și martorii existenți fs_usage înainte/după și citirea legăturii; GG-C2-18 `1-fs-dyld.txt` după restart; scopul exact al rollback-ului și ținta legăturii. Fără retest dacă bonul există.

### ISS-039 / ISS-047 — PATCH-016

**JIT și RegExp JIT JavaScriptCore dezactivate ca workaround; OCC raportat recuperat** — `WORKAROUND_APPLIED_NOT_NATIVE_JIT_FIX`.

Fișiere: [GG-C2-23-OCC.sh](archive/source-review/R4/C2-06/E0/kit/GG-C2-23-OCC.sh) · [GG-C2-24-JSC.sh](archive/source-review/R4/C2-06/E0/kit/GG-C2-24-JSC.sh) · [GG-C2-24b-JSCPROBA.sh](archive/source-review/R4/C2-06/E0/kit/GG-C2-24b-JSCPROBA.sh) · [gg-jschost.c](archive/source-review/R4/C2-06/E0/kit/jsc-host/gg-jschost.c).

**De recuperat exact:** Bonurile GG-C2-24 `jsc-*.txt`, `jscproba-*.txt`, bonul de build gg-jschost și hash-urile plist/script instalate; raportul existent OCC `occ-golden-*`, `rez.txt`, `2-mers-*`, `3-cache-occ.txt` și confirmarea de la 22:35. JIT nativ non-AVX rămâne deschis; fără bifă definitivă.

### ISS-051 — No patch

**Întârzierea clicului în meniu atribuită event tap-ului AppleMonitorCenter** — `OWNER_CONFIRMED_IN_R4`.

Fișiere: [GG-C2-26-MENIU.sh](archive/source-review/R4/C2-06/E0/kit/GG-C2-26-MENIU.sh).

**De recuperat exact:** GG-C2-26 `meniu-golden-*`, `spindump-sistem.txt`, `jurnal.txt`, `ps.txt`, `hao.txt` și observația existentă înainte/după a proprietarului cu starea aplicației terțe. Fără patch sistem.

### ISS-052 — PATCH-018

**Contul de sistem MacPorts reparat, raportat; ieșiri port/Python/pip/Git furnizate de proprietar** — `REPORTED_REPAIRED`.

Fișiere: [GG-C2-28-MACPORTS-USER.sh](archive/source-review/R4/C2-06/E0/kit/GG-C2-28-MACPORTS-USER.sh) · [GG-C2-28-MACPORTS-USER-IMAC.sh](archive/source-review/R4/C2-06/E0/kit/GG-C2-28-MACPORTS-USER-IMAC.sh) · [MACPORTS-20261210-OWNER-EXCERPT.txt](evidence/MACPORTS-20261210-OWNER-EXCERPT.txt).

**De recuperat exact:** GG-C2-28 `macports-user-*.txt` și starea cont/grup/ownership înainte/după (redactată), ID-urile alocate în tranzacția concretă, hash-ul sursei și dovada rollback dacă există. Nu actualiza porturile și nu repeta selfupdate; întreținerea aparține proprietarului.

### ISS-053 — PATCH-019

**Lansator Xcode raportat funcțional, nu calificare integrală a build system** — `OWNER_CONFIRMED_LAUNCH_ONLY`.

Fișiere: [GG-C2-30-XCODE-LANSATOR.sh](archive/source-review/R4/C2-06/E0/kit/GG-C2-30-XCODE-LANSATOR.sh) · [GG-C2-32-LANSATOR-DIR.sh](archive/source-review/R4/C2-06/E0/kit/GG-C2-32-LANSATOR-DIR.sh) · [GG-C2-34-PROIECTIE.sh](archive/source-review/R4/C2-06/E0/kit/GG-C2-34-PROIECTIE.sh) · [GG-C2-35-LICENTA.sh](archive/source-review/R4/C2-06/E0/kit/GG-C2-35-LICENTA.sh) · [GG-C2-15-UNELTE-COPIE.sh](archive/source-review/R3/C2-06/E0/kit/GG-C2-15-UNELTE-COPIE.sh) · [GG-XCODE-LANSATOR-Interpretor-R1.sh](../build-e/r3-source/export/R3-active/07-toolchain-data/GG-XCODE-LANSATOR-Interpretor-R1.sh) · [GG-XCODE-LANSATOR-Reparatie-R1.sh](../build-e/r3-source/export/R3-active/07-toolchain-data/GG-XCODE-LANSATOR-Reparatie-R1.sh).

**De recuperat exact:** Sursele exacte GoldenGateStart/prepare.py și ale lansatorului, generator/manifest/intrări pentru proiecția v1-d82da1eaba5f8a885a4a, bon build cu SDK și hash executabil; lista nume/versiune/hash a celor patru pachete originale Apple și bonul nativ licență/first-launch (fără pachete). Rapoartele GG-C2-30/32/34/35 `xcode-lansator-*`, `lansator-dir-*`, `proiectie-*`, `licenta-*`, confirmarea lansării la 00:03 și bonurile pre/post/rollback existente.

### ISS-041 / ISS-049 — PATCH-020; PATCH-017 withdrawn

**Crash-urile de arhivă Safari Configurări și Elemente de conectare raportate eliminate; navigarea rămâne deschisă** — `OWNER_CONFIRMED_SETTINGS_NOT_NAVIGATION`.

Fișiere: [GG-C2-36-CRYPTEX.sh](archive/source-review/R4/C2-06/E0/kit/GG-C2-36-CRYPTEX.sh) · [GG-C2-36-CRYPTEX-IMAC.sh](archive/source-review/R4/C2-06/E0/kit/GG-C2-36-CRYPTEX-IMAC.sh) · [GG-C2-37-DUPA.sh](archive/source-review/R4/C2-06/E0/kit/GG-C2-37-DUPA.sh) · [GG-C2-25-ARHIVA.sh](archive/source-review/R4/C2-06/E0/kit/GG-C2-25-ARHIVA.sh) · [gg_mtlarchive.c](archive/source-review/R4/C2-06/E0/kit/mtlarchive/gg_mtlarchive.c) · [archive_guard.h](../build-e/r6e-source/export/adapter/R6C-instalat/archive_guard.h) · [archive_policy.h](../build-e/r6e-source/export/adapter/R6C-instalat/archive_policy.h) · [gg_cache_provider.h](../build-e/r6e-source/export/adapter/identitate-r5e/gg_cache_provider.h) · [gg_r6e_cryptex.py](../build-e/r6e-source/export/tools/r6/gg_r6e_cryptex.py) · [Construire-R6E-20261209-003007.txt](../build-e/r6e-source/export/reports/r6/Construire-R6E-20261209-003007.txt).

**De recuperat exact:** Lanțul exact de construire R6E și intrările originale autorizate pentru a7708f62 (referim adaptorul/identitatea/uneltele cache publicate; recuperăm producerul R7R4 și intrările build lipsă, sursa lowerer/K1f-ds4 unde folosite); SHA-256/UUID complete și bon build pentru ambele libhao_identity-r5e/E0; bonurile CORE2 GG-C2-36 `cryptex-*.txt`/`c2-36-*.txt` (os/clone, identitate, bless rc, snapshotul efectiv pornit), GG-C2-37 `dupa-36-*.txt`, confirmarea Configurări/Elemente de conectare, bonul retragerii PATCH-017 și rollback dacă există. Fără DMG/binare Apple; instrucțiuni de derivare. Scriptul istoric GG-C2-36 nu este aprobat pentru reluare: atomicitatea și tratarea bless rămân deschise.

### PATCH-021 — Unified-log strings

**Șiruri jurnal unificat generate pentru cache R6E** — `REPORTED_APPLIED`.

Fișiere: [GG-C2-40-JURNAL-WEB.sh](archive/source-review/R4/C2-06/E0/kit/GG-C2-40-JURNAL-WEB.sh) · [GG-C2-40-JURNAL-WEB-IMAC.sh](archive/source-review/R4/C2-06/E0/kit/GG-C2-40-JURNAL-WEB-IMAC.sh) · [gg_dsc_uuidtext.py](archive/source-review/R4/C2-06/E0/kit/jurnal-r6e/gg_dsc_uuidtext.py) · [65AAF8BCC21A34738D00C7D140F89B39.sha](archive/source-review/R4/C2-06/E0/kit/jurnal-r6e/65AAF8BCC21A34738D00C7D140F89B39.sha).

**De recuperat exact:** Comanda exactă a generatorului și identitatea cache-ului de intrare, rezultatul existent verify 3946/3946 imagini, hash complet al ieșirii și GG-C2-40 `jurnal-web-*.txt` cu mesajele lizibile. Fără fișierul derivat Apple de 187 MB; se generează local din cache autorizat.

### ISS-054 — OPEN / GG-C2-METAL-PRECOMPILE-R1

**Navigare Safari: buclă de terminare GPUProcess; precompilarea este cercetare, nu reparație** — `OPEN_RESEARCH`.

Fișiere: [GG-C2-38-WEB-CAMERA.sh](archive/source-review/R4/C2-06/E0/kit/GG-C2-38-WEB-CAMERA.sh) · [GG-C2-39-WEB.sh](archive/source-review/R4/C2-06/E0/kit/GG-C2-39-WEB.sh) · [GG-C2-40-JURNAL-WEB.sh](archive/source-review/R4/C2-06/E0/kit/GG-C2-40-JURNAL-WEB.sh) · [GG-C2-41-GPU-SAMPLE.sh](archive/source-review/R4/C2-06/E0/kit/GG-C2-41-GPU-SAMPLE.sh) · [GG-C2-42-METALCACHE.sh](archive/source-review/R4/C2-06/E0/kit/GG-C2-42-METALCACHE.sh) · [GG-C2-43-PREINCALZIRE.sh](archive/source-review/R4/C2-06/E0/kit/GG-C2-43-PREINCALZIRE.sh) · [gg_gpuwarm.c](archive/source-review/R4/C2-06/E0/kit/gpuwarm/gg_gpuwarm.c) · [GG-C2-44-COMPILATOR.sh](archive/source-review/R4/C2-06/E0/kit/GG-C2-44-COMPILATOR.sh) · [archive_guard.h](../build-e/r6e-source/export/adapter/R6C-instalat/archive_guard.h).

**De recuperat exact:** Recuperează rapoartele existente `web-camera-*`, `web-*`, `jurnal-web-*`, `gpu-sample-*.txt` și membrii `gpu-sample-*.tgz` (în special sample la 7 s), `metalcache-*.txt`, `preincalzire-*.txt`, `compilator-*.txt`. Identifică pipeline-ul exact și dovada cerere/răspuns în cercetarea următoare. GG-C2-43 PT_ATTACH eșuat, GG-C2-45 suspendat/neinstalat; conservă bonurile, fără promovare. Nu repeta eșecul cunoscut. Implementare și dovezi noi doar după soluție reală.

### ISS-048 / ISS-050 / ISS-040 — OPEN

**Camera, crash compilator și performanța rămân deschise** — `OPEN_RESEARCH`.

Fișiere: [GG-C2-38-WEB-CAMERA.sh](archive/source-review/R4/C2-06/E0/kit/GG-C2-38-WEB-CAMERA.sh) · [GG-C2-44-COMPILATOR.sh](archive/source-review/R4/C2-06/E0/kit/GG-C2-44-COMPILATOR.sh).

**De recuperat exact:** Extrasul existent cameră/Photo Booth și crash CMIO; raportul photolibraryd/MTLCompilerService și martorii CPU/performanță existenți. Fără probe noi de acceptanță; S3 cameră nu se consideră calificat. Terminal nu figurează închise în R4; recuperează spindump-ul și starea dacă există.

## Condiții de publicare și următoarea acțiune

Registrul R78 are 55 intrări în lista problemelor (54 ID-uri ISS și PATCH-018 clasificat greșit), 20 intrări în lista rețetelor (21 ID-uri PATCH în total), incluzând variante pregătite/retrase. Nu sunt 21 de reparații active acceptate. Starea veche din antetul profilului se păstrează doar ca istoric. Reconcilierea finală cere manifestul activ System/Data/Cryptex/Preboot, intrările autentice, aprobările punctuale pentru fișiere Apple, pre/post hash și rollback, inclusiv verificarea OCLP/PSP nemodificate.

Claude trebuie să livreze `GG-C2-R4-SOURCE-CLOSURE-EXPORT.zip` cu manifest SHA-256, surse și bonuri existente redactate, index per ID și identitatea exactă a surselor deja publicate. Separă eventualele dovezi private și nu redistribui Apple/EFI personal. Dacă nu există un martor, precizează exact care și nu inventa un test. Nu întrerupe investigația Safari pentru această exportare. Următorul pas tehnic rămâne precompilarea reală și dovada reutilizării pipeline-ului; GG-C2-45 nu se rulează.

## Recuperare incrementală — 10 decembrie 2026

[Seria originală de șapte patch-uri Penryn și manifestele XCRUN](archive/source-review/R4-closure/README.ro.md) · [Inventar de intrare și cereri restante](archive/source-review/R4-closure/INTAKE.json). Cele zece fișiere recuperate selectate au SHA-256 verificat. Lanțul incremental Penryn este compatibil la nivel de identități Git ale celor 27 de fișiere cu seria cumulativă deja verificată. Folosește o singură serie. Trei unelte XCRUN sunt identice cu upstream 52774882. Nu reprezintă o recompilare independentă, acceptanță fizică nouă sau închidere integrală; rapoartele private, producerii și drepturile restante trebuie recuperate. Nicio rețetă nu este promovată pentru activare automată.

## Recuperare R2 — registru R85, 10 decembrie 2026

[Dosarul bilingv cu surse și bonuri](archive/source-review/R4-closure-r2/README.ro.md) · [Inventar per fișier și dispoziție](archive/source-review/R4-closure-r2/R2-INVENTORY.json) · [Reconcilierea manifestului activ](archive/source-review/R4-closure-r2/09-Registru/R85-STATE-RECONCILIATION.json). Recuperate generatoarele SimpleBCM/XCRUN/LS-SLICE, producerul R7R4 și bonuri selectate; corecții LS-SLICE 7+2, patru SIP neatinse; NTFS RW confirmat în bonul de după restart. Registrul are 54 probleme și 22 rețete istorice, nu 22 patch-uri active. Safari navigare rămâne deschisă; captura r1 este probă, nu reparație. Nu se declară reproducerea integrală sau activarea automată.

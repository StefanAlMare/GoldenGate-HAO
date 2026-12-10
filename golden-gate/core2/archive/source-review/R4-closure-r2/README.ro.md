# CORE2 — recuperarea surselor R2, registrul R85

[Construire pas cu pas](../../../BUILD.ro.md) — surse, cerințe, comenzi, rezultate și limite.


[English](README.md) · [Inventarul complet al predării](R2-INVENTORY.json) · [Raportul istoric primit](RECEIVED-REPORT.ro.md) · [Reconcilierea R85](09-Registru/R85-STATE-RECONCILIATION.json)

Batch 20261210T020140Z-dvd533eeec-10426cbf: șase fișiere identificate și cinci documente text verificate SHA-256 și identice cu membrii ZIP. 394 rânduri în manifest: 333 referințe la exporturi (321 nume unice), 61 hash-only. ZIP are 324 membri, incluzând manifest, raport și SHA256SUMS. Un nume plat ambigu avea două hash-uri; am păstrat ambele inventare LS-SLICE cu timestamp, verificate separat. Inventarul indică pentru fiecare rând locul efectiv publicat, reutilizat, hash-only sau rămas la sursă pentru audit. Nu pretindem audit integral al tuturor membrilor sau reproducere independentă.

## Afirmații și surse

| Componentă | Fișiere |
|---|---|
| Wi-Fi / SimpleBCM | Rezultat confirmat; implementarea nu se publică. |
| XCRUN | [GG-XCRUN-Payload-R1.sh](02-XCRUN/GG-XCRUN-Payload-R1.sh) · [GG-XCRUN-Candidat-Build-R7.sh](02-XCRUN/GG-XCRUN-Candidat-Build-R7.sh) · [INVOCARE-hao-install.txt](02-XCRUN/INVOCARE-hao-install.txt) · [ISS-045_C2-06_E0_rapoarte_xcrun-20261209-201244.txt](08-Bonuri/ISS-045_C2-06_E0_rapoarte_xcrun-20261209-201244.txt) |
| LS-SLICE | [GG-RECON-R29.command](03-LS-SLICE/GG-RECON-R29.command) · [GG-RECON-R30.command](03-LS-SLICE/GG-RECON-R30.command) · [build-out_build.log](03-LS-SLICE/build-out_build.log) · [ISS-044_C2-06_E0_rapoarte_LSSLICE-C2-apply-20261209-202224_raport.txt](08-Bonuri/ISS-044_C2-06_E0_rapoarte_LSSLICE-C2-apply-20261209-202224_raport.txt) · [ISS-044_C2-06_E0_rapoarte_LSSLICE-C2-apply-root-20261209-203105_raport.txt](08-Bonuri/ISS-044_C2-06_E0_rapoarte_LSSLICE-C2-apply-root-20261209-203105_raport.txt) · [ISS-044_C2-06_E0_rapoarte_lansator-20261209-204106.txt](08-Bonuri/ISS-044_C2-06_E0_rapoarte_lansator-20261209-204106.txt) |
| NTFS / F-R1 | [F-R1-corp-rulat.sh](04-NTFS/F-R1-corp-rulat.sh) · [macFUSE-PROVENIENTA.json](04-NTFS/macFUSE-PROVENIENTA.json) · [ISS-041_ISS-049_C2-06_E0_rapoarte_dupa-36-20261210-013836.txt](08-Bonuri/ISS-041_ISS-049_C2-06_E0_rapoarte_dupa-36-20261210-013836.txt) |
| Xcode | [GoldenGate-D-Xcode-Launcher-R7.py](05-Xcode/GoldenGate-D-Xcode-Launcher-R7.py) · [ISS-053_C2-06_E0_rapoarte_proiectie-20261209-233308.txt](08-Bonuri/ISS-053_C2-06_E0_rapoarte_proiectie-20261209-233308.txt) · [ISS-053_C2-06_E0_rapoarte_licenta-234909.txt](08-Bonuri/ISS-053_C2-06_E0_rapoarte_licenta-234909.txt) |
| Cryptex | [GoldenGate-E-R7R4-Local-Cache-Build.command](06-Cryptex/GoldenGate-E-R7R4-Local-Cache-Build.command) · [R7R4_producer-local.diff](06-Cryptex/R7R4_producer-local.diff) · [R7R4_LocalHostTools.json](06-Cryptex/R7R4_LocalHostTools.json) · [R7R4_Result.json](06-Cryptex/R7R4_Result.json) · [R7R5R1_Result.json](06-Cryptex/R7R5R1_Result.json) · [ISS-041_ISS-049_C2-06_E0_rapoarte_cryptex-20261210-011158.txt](08-Bonuri/ISS-041_ISS-049_C2-06_E0_rapoarte_cryptex-20261210-011158.txt) |
| P7/P8/P9 | [P7-VERDICT-EXCERPT.txt](07-P2-P9/P7-VERDICT-EXCERPT.txt) · [P8-VERDICT-EXCERPT.txt](07-P2-P9/P8-VERDICT-EXCERPT.txt) · [P9-VERDICT-EXCERPT.txt](07-P2-P9/P9-VERDICT-EXCERPT.txt) · [hao-runtime-penryn_Makefile](07-P2-P9/hao-runtime-penryn_Makefile) · [kit-p8_MANIFEST.sha256](07-P2-P9/kit-p8_MANIFEST.sha256) |
| Safari | [GG-C2-47-CAPTURA.sh](ISS-054-capture-r1/GG-C2-47-CAPTURA.sh) · [Encoder.m](ISS-054-capture-r1/pipeline-captura/src/Encoder.m) · [build.sh](ISS-054-capture-r1/pipeline-captura/build.sh) · [ISS-054_C2-06_E0_rapoarte_captura-20261210-031204.txt](08-Bonuri/ISS-054_C2-06_E0_rapoarte_captura-20261210-031204.txt) · [ISS-054_C2-06_E0_rapoarte_cereri-20261210-025113.txt](08-Bonuri/ISS-054_C2-06_E0_rapoarte_cereri-20261210-025113.txt) |
| R85 | [GG-C2-PATCH-REGISTRY.json](09-Registru/GG-C2-PATCH-REGISTRY.json) · [GG-C2-HARDWARE-PROFILE.json](09-Registru/GG-C2-HARDWARE-PROFILE.json) · [GG-C2-ACTIVE-MANIFEST.json](09-Registru/GG-C2-ACTIVE-MANIFEST.json) · [R85-STATE-RECONCILIATION.json](09-Registru/R85-STATE-RECONCILIATION.json) |

## Reconciliere de stare
- SimpleBCM: rezultat funcțional confirmat, implementarea nepublicată. Identificarea istorică a fost înlocuită de R122.
- LS-SLICE: șapte programe adaptate ca utilizator, două ca root; ambele campanii globale FAIL, patru SIP-protected neatinse. GG-C2-21 r2 PASS pentru cele trei asocieri de documente. Flag-ul x86-64-v2 din STUBSRC cere contractul ISA exact, nu presupunere de compatibilitate Penryn.
- XCRUN: bon GG-C2-20 PASS, bless rc=0, 1/78/16 hard links; lansarea/compilarea ulterioară raportată separat. Generatorul este hao-embed în Payload-R1; hao-install.py aplică rezultatul. Xcode FirstLaunch rc=0; sursa originală GoldenGateStart încă lipsă.
- F-R1: corpul rulat recuperat. NTFS read-write dovedit în bonul de după restart; FAT/exFAT/EFI nu sunt închise. Portfile ntfs-3g și dovada kextului macFUSE efectiv folosit rămân.
- R7R4: producerul și modulul gg_local_host_tools generat în command recuperate; R7R4 HOLD, R7R5R1 PRIVATE_CRYPTEX_STAGED, nu fizic validat. Două scripturi resume cu bonuri/fixture-uri codificate sunt reținute pentru analiză de confidențialitate; nu ascundem payloadurile. R6E fizic: GG-C2-36 PASS, bless rc=0, GG-C2-37 Safari rulează după 40 s, nu dovadă de navigare.
- P7/P8/P9: verdicturile 4/4, 52/52, 58/58, ZERO_TRACES_PASS, extrase de la sursă; hash-urile complete ale jurnalelor sunt cele ale exportatorului. Probele rămân sub Tahoe. 53 binare kit-p8 numai hash. Șabloane și surse deja publicate se referă prin inventar, fără duplicare.
- R85: 54 probleme, 22 rețete istorice. Manifestul primit are 11 active; opt ID-uri raportate integrate/aplicate lipsesc. 19 ID-uri istorice aplicate/încorporate raportate, NU 19 module HAO independente. PATCH-015 HOLD, 017 retras, 022 suspendat; 016 workaround. Documentele primite păstrează stări vechi, nu sunt utilizabile ca manifest de instalare.
- Safari: captura r1 cd1de901 instalată la 03:12, bless rc=0; captura r2 60dd2bdc, pipeline PBGRAXb_Xgc și navigare lentă la 03:25 raportate în R85. Lipsesc bonul complet GG-C2-48, dovada instalării r2, sursele/bonul GG-C2-49/50 și dovada compilării și reutilizării. Nu declara remedierea navigării.

## Cereri rămase, fără probe redundante
1. Wi-Fi: rezultatul este confirmat; nu se publică driverul sau configurația.
2. Portfile ntfs-3g 2026.9.28_0, variante și hash-uri din registrul MacPorts (GG-C2-51 doar citire); macFUSE kext efectiv din EFI verificat de proprietar.
3. GoldenGateStart: recuperare istoric C/D din conversații sau surse; reconstrucție distinctă dacă originalul nu poate fi găsit.
4. Cele două scripturi resume R7R4R1/R7R5R1: separă bonul hex și fixture-urile gzip/base64 în documente text redactate cu amprente. Păstrează generatorul exact; nu repeta producerul.
5. STUBSRC: recuperare scan ISA/bon exact pentru hao-stub și stub.o utilizate pe Penryn; nu extrapola din -march=x86-64-v2. Verifică și manifestul complet de build P2–P9 (SDK shim, generator kit, comenzi), reutilizând toate sursele disponibile.
6. Reconcilierea generatorului manifestului activ R85, starea din profil și excluderea istorică PATCH-013 (transparență, nu link-ul dyld curent).
7. GG-C2-48…50 și identitatea efectiv instalată; nu exporta bitcode Apple, doar dovada și metoda de derivare locală. Nu activa PATCH-022/015, nu dezactiva watchdog-ul și nu declara PASS fără randare și reutilizare demonstrată.

Arhiva este istorică, cu copii redactate. Nu executa scripturi nemodificate pe disc. Niciun binar Apple ori compilat nu a fost redistribuit; nu este release, installer sau admitere pentru activare automată.

**R122:** Acest dosar rămâne istoric; [starea curentă](../R6-R122/README.ro.md) înlocuiește concluziile depășite.

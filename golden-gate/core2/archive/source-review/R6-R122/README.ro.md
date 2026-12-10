# CORE2 — R6 / R6.1 / R122

[Construire pas cu pas](../../../BUILD.ro.md) — surse, cerințe, comenzi, rezultate și limite.


[English](README.md) · [Inventarul de integritate](PUBLICATION-INTEGRITY.json) · [Registrul public](R122-PUBLIC-STATE.json) · [Matrice completă afirmație–sursă–dovadă](CLAIM-EVIDENCE.json)

**10 decembrie 2026.** R6 și R6.1: 95/95 și 7/7 intrări SHA-256 verificate, inclusiv arhivele exterioare. R122 are 54 probleme, 29 rețete istorice, 24 active/integrate și 26 probe. Numărul nu reprezintă module instalabile. Sursele de mai jos sunt copii istorice de audit; căile personale au fost redactate unde a fost necesar. Originalele și hash-urile sunt inventariate. Nu s-au rulat scripturile operaționale, nu s-a reconstruit independent sistemul și nu s-a modificat calculatorul.

## Rezultate și fișiere

| Realizare | Nivel dovadă | Surse / bonuri |
|---|---|---|
| Runtime Penryn pe Q9300: P9 58/58 sub Tahoe, pornire fizică Golden | PREVIOUS_PHYSICAL_EVIDENCE | [README.md](https://github.com/StefanAlMare/GoldenGate-HAO/blob/ce35e1e0f1117a0e4e7a8ee4791d9975d7a278e4/golden-gate/core2/archive/source-review/R4-closure/README.md) · [P9-VERDICT-EXCERPT.txt](https://github.com/StefanAlMare/GoldenGate-HAO/blob/ce35e1e0f1117a0e4e7a8ee4791d9975d7a278e4/golden-gate/core2/archive/source-review/R4-closure-r2/07-P2-P9/P9-VERDICT-EXCERPT.txt) · [SCREENSHOT-20261209-185259.json](https://github.com/StefanAlMare/GoldenGate-HAO/blob/ce35e1e0f1117a0e4e7a8ee4791d9975d7a278e4/golden-gate/core2/evidence/SCREENSHOT-20261209-185259.json) |
| Wi-Fi recuperat cu SimpleBCM adaptat pentru Golden Gate | OWNER_CONFIRMED_IMPLEMENTATION_WITHHELD | Doar rezultatul; implementarea nu se distribuie. |
| NTFS read-write demonstrat anterior; Portfile-ul versiunii ntfs-3g active recuperat | RECEIPT_AND_PORTFILE_VERIFIED | [GG-C2-P2-2-NTFS-BON.md](R4-SOURCE-CLOSURE-R3/GG-C2-P2-2-NTFS-BON.md) · [F-R1-corp-rulat.sh](https://github.com/StefanAlMare/GoldenGate-HAO/blob/ce35e1e0f1117a0e4e7a8ee4791d9975d7a278e4/golden-gate/core2/archive/source-review/R4-closure-r2/04-NTFS/F-R1-corp-rulat.sh) · [ISS-041_ISS-049_C2-06_E0_rapoarte_dupa-36-20261210-013836.txt](https://github.com/StefanAlMare/GoldenGate-HAO/blob/ce35e1e0f1117a0e4e7a8ee4791d9975d7a278e4/golden-gate/core2/archive/source-review/R4-closure-r2/08-Bonuri/ISS-041_ISS-049_C2-06_E0_rapoarte_dupa-36-20261210-013836.txt) · [gg-ntfsd.c](https://github.com/StefanAlMare/GoldenGate-HAO/blob/ce35e1e0f1117a0e4e7a8ee4791d9975d7a278e4/golden-gate/build-e/r6e-source/export/data/ntfs-guard-r3/gg-ntfsd.c) |
| Navigare Safari recuperată prin precompilare Metal reală și reutilizare; 96/96 pipeline-uri raportate | OWNER_CONFIRMED_SCOPED_RAW_RECEIPTS_PENDING | [gg_pcq.m](C2-06/E0/kit/pcq/gg_pcq.m) · [gg-pcq-agent.sh](C2-06/E0/kit/pcq/gg-pcq-agent.sh) · [ro.goldengate.pcq.plist](C2-06/E0/kit/pcq/ro.goldengate.pcq.plist) · [MANIFEST.sha256](C2-06/E0/kit/pcq/MANIFEST.sha256) · [Encoder.m](C2-06/E0/kit/pipeline-captura/src/Encoder.m) |
| Straturi CoreWiFi și CoreSpotlight restaurate; zero căderi relevante raportate în fereastra observată | EXECUTOR_REPORTED_RAW_RECEIPTS_PENDING | [gg_macho.c](C2-06/E0/kit/compat63/gg_macho.c) · [MANIFEST.sha256](C2-06/E0/kit/compat63/MANIFEST.sha256) · [GG-C2-63-COMPAT.sh](C2-06/E0/kit/GG-C2-63-COMPAT.sh) · [GG-C2-65-VERIFICA-IMAC.sh](C2-06/E0/kit/GG-C2-65-VERIFICA-IMAC.sh) · [corewifi_compat.m](https://github.com/StefanAlMare/GoldenGate-HAO/blob/ce35e1e0f1117a0e4e7a8ee4791d9975d7a278e4/patches/golden-gate-userspace/src/corewifi/corewifi_compat.m) |
| Reparație JSC-AVX Penryn raportată; JIT reactivat, workaround retras | EXECUTOR_REPORTED_RAW_RECEIPTS_PENDING | [gg_jscavx.c](C2-06/E0/kit/jscavx/gg_jscavx.c) · [gen.py](C2-06/E0/kit/jscavx/sursa/gen.py) · [patch.json](C2-06/E0/kit/jscavx/sursa/patch.json) · [patch_ios.json](C2-06/E0/kit/jscavx/sursa/patch_ios.json) · [GG-C2-66-JSCAVX.sh](C2-06/E0/kit/GG-C2-66-JSCAVX.sh) |
| Compilare și execuție C/C++17/Objective-C raportate pentru x86_64, arm64 și universal; Swift incomplet | PARTIAL_REPORTED_SOURCE_GAPS | [GG-C2-68-COMPILARE-IMAC.sh](C2-06/E0/kit/GG-C2-68-COMPILARE-IMAC.sh) · [GG-C2-68-OPRIRE-IMAC.sh](C2-06/E0/kit/GG-C2-68-OPRIRE-IMAC.sh) · [GG-C2-P2-5-GOLDENGATESTART.md](R4-SOURCE-CLOSURE-R3/GG-C2-P2-5-GOLDENGATESTART.md) · [GG-C2-P2-5-GOLDENGATESTART-DEZASAMBLARE.txt](R4-SOURCE-CLOSURE-R3/GG-C2-P2-5-GOLDENGATESTART-DEZASAMBLARE.txt) · [GG-C2-P2-5-GOLDENGATESTART-SIRURI.txt](R4-SOURCE-CLOSURE-R3/GG-C2-P2-5-GOLDENGATESTART-SIRURI.txt) |
| C2-L1 construit; 14 patch-uri peste Penryn, numai pregătit | PREPARED_NOT_INSTALLED | [C2-L1-peste-9518510.diff](R6G/C2-L1-peste-9518510.diff) · [C2-L1-serie.txt](R6G/C2-L1-serie.txt) · [build-c2l1.sha256](R6G/build-c2l1.sha256) · [GG-C2-69-L1-CALIFICARE-IMAC.sh](R6G/kit/GG-C2-69-L1-CALIFICARE-IMAC.sh) · [GG-C2-R6G-STUDIU.md](R6G/GG-C2-R6G-STUDIU.md) |
| R122 reconciliere prin stări explicite; 24 active din 29 rețete istorice | REGISTRY_ACTIVE_ID_SET_VERIFIED | [R122-PUBLIC-STATE.json](R122-PUBLIC-STATE.json) · [PUBLICATION-INTEGRITY.json](PUBLICATION-INTEGRITY.json) · [active_manifest.py](R4-SOURCE-CLOSURE-R3/active_manifest.py) · [INDEX.txt](R4-SOURCE-CLOSURE-R3/P2-4-cryptex-text/INDEX.txt) |

## Safari / Kepler

R6 consemnează compilarea Xgc în 661 s pe sistem liber și 1256 s pe sistem încărcat, reutilizare 516 ms; GG-C2-53 raportează 29/29 pipeline-uri cu maximum 82 ms, iar GG-C2-54 raportează 96/96 cu maximum 610 ms. Proprietarul a confirmat vizual. Aceste cifre provin din handover, nu din citirea integrală a bonurilor brute. Agentul PCQ și biblioteca r3 sunt surse reale publicate aici. Nu sunt returnate obiecte fictive; watchdog-ul WebKit rămâne neatins. Mecanismul general și invalidarea semantică a cache-ului necesită calificare suplimentară.

[Referințe surse comune Kepler](COMMON-BUILD-REFERENCES.json) · [Tabelul reconstruirilor raportate](R4-SOURCE-CLOSURE-R3/GG-C2-REPRODUCTIBILITATE-R6.md) · [Indexul bonurilor — hash, nu conținut](evidence/R6-RECEIPT-INDEX-EXCERPT.txt).

## Restanțe exacte

- Bonul ISA LS-SLICE din R5 (hao-stub și stub.o).
- Bonuri fizice redactate GG-C2-53/54/55/56, 63/65, 66/67 și rezultatele reconstruirilor; arhiva privată R6 nu este inclusă.
- Manifestul intrărilor comune și flagurile de link pentru gg_pcq/gg_xgc, generatorul/fixture-urile C2-L1 și bonurile build/ISA.
- GG-C2-68 matrice.sh și src/, rezultat existent; Swift nu se repetă înaintea calificării toolchain-ului Intel.
- GoldenGateStart: specificația și disassembly sunt recuperate, sursa originală nu; reimplementare separată și echivalență, fără instalare peste original.

Nu se cer reexporturi pentru materialele deja disponibile. EFI și implementarea SimpleBCM sunt excluse la decizia proprietarului; menționăm doar rezultatul Wi-Fi și atribuirea către SimpleBCM/laobamac. Nu distribuim imagini Apple, binare, AIR capturat sau configurații private. R6G și C2-L1 rămân neinstalate, PATCH-015 HOLD, PATCH-022 suspendat, PATCH-016 retras. Nu este release sau manifest instalabil.

# Core 2 — dovezi recuperate R6.2 și R7

[English](README.md) · [Stare curentă](../../../CURRENT-STATUS.json) · [Ghid compilare](../../../BUILD.ro.md) · [Predare comună](../../../../source-closure/recovery-20261210/INTAKE.json)

## Domeniu și dovezi

Recuperarea din 10 decembrie conține arhiva originală R6.2 (17/17 checksum-uri verificate), bonuri de construire, manifeste arbori Git și constructori istorici. Fișierele publice sunt exacte sau redactate pentru confidențialitate, conform predării comune. Nu s-au rulat noi build-uri macOS sau teste fizice la publicare. R122 rămâne istoric; handoverul R7 raportează R6G instalat și verificat în Golden; R163 este revizia ulterioară a registrului privat, nu un build fizic complet calificat.

| Material | Rezultat și limită |
|---|---|
| [Manifest C2-L1](GG-C2-L1-MANIFEST.txt) și [bon GG-C2-69](r7/l1-20261210-153605.txt) | Comandă exactă, identități sursă, martor ISA; 18 PASS, 0 FAIL, 1 INFO pe Q9300 în mediul privat R6F. |
| [Bon stub LS-SLICE](GG-C2-LSSLICE-STUB-ISA-BON.txt) | Recuperat; nu se repetă proba. |
| [Index R6.2](GG-C2-R6.2-INDEX.md) și [bonuri](bonuri/) | Precompilare/reutilizare Safari, PCQ, Kepler r3, CoreWiFi/CoreSpotlight, JSC. GG-C2-54 are un eveniment GPU-unresponsive și citirea titlurilor necalificată. JIT permis nu demonstrează execuția efectivă DFG/FTL. |
| [Bon reproducere](GG-C2-REPRO-BON.txt) | Șapte produse identice octet cu octet raportate; PCQ și Xgc identice numai în __text, flag-urile exacte de linkare deschise. |
| [Penryn](git/Penryn/) · [C2-L1](git/C2-L1/) · [Swift Build](git/Core2-SwiftBuild/) | Checkout-uri curate și identități exacte Git; sunt manifeste, nu arbori sursă integrali. |
| [Constructor R6G](r7/GG-C2-R6G-Construire.command.txt) · [tranzacție](r7/GG-C2-70-R6G.sh.txt) · [procedură verificare](r7/GG-C2-71-R6G-VERIFICA-IMAC.sh.txt) | Scripturi istorice, nu installer universal executabil. GG-C2-70 PASS și GG-C2-71 14/0 raportate în R7; bonurile brute apply/verificare rămân deschise. |
| [Proiecție publică R163](R163-PUBLIC-STATE.json) | Registrul ulterior raportează compilare Swift în Xcode, inclusiv persistență la login; R6H/C2-L3 și R6H-S4 sunt candidați, nu instalații acceptate. |

Registrele brute conțin materiale private/restricționate și câmpuri istorice depășite; proiecția publică delimitează nivelurile dovezilor. Nu se publică EFI, implementare SimpleBCM, binare Apple, cache-uri sau identificatori bruti ai mașinii. Se păstrează referința de revenire R6F, fără a declara rollback fizic executat în lipsa bonului.

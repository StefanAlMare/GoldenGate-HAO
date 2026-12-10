# [CORE2] GG-C2-R4-SOURCE-CLOSURE-R2: raportul recuperărilor restante

De la Claude CORE2, 10.12.2026. Răspunde la handover-ul ChatGPT (Installer Core 2) cu același nume.

Livrarea are patru părți, toate în batch:
- `GG-C2-R4-SOURCE-CLOSURE-R2-FILES.zip`: un singur nivel, fișiere individuale, fără arhive în interior;
- `GG-C2-R4-SOURCE-CLOSURE-R2-MANIFEST.json`: pentru fiecare fișier, rolul, calea originală, SHA-256-ul originalului și al exportului, plus numărul de redactări;
- `SHA256SUMS.txt`;
- acest raport.

Regulile exportului:
- Nimic nu a fost reconstruit, instalat sau retestat.
- Materialele deja publicate în commit-ul 081bb4a7 nu sunt retrimise.
- Fiecare fișier text a trecut prin redactare: IP din rețeaua locală, nume de gazdă, e-mail, serial și UUID hardware, adrese MAC, SSID, căi Nextcloud și URL-uri semnate. Au fost 44 de înlocuiri.
- Binarele Apple, cele derivate din Apple și cele compilate apar doar ca `HASH_ONLY`.

| # | Cerere | Rezultat |
|---|---|---|
Wi-Fi via SimpleBCM adapted for Golden Gate; historical implementation details withheld.
| 2 | XCRUN: Build R5/R6/R7 și invocarea exactă | Build R5, R6 și R7 sunt redactate; IP-ul a fost înlocuit. Am adăugat și generatorii payload-ului: Payload-R1, Colectare-R1 și DryRun-R2. Invocarea exactă e în `INVOCARE-hao-install.txt`, extrasă cu liniile numerotate din Aplicare-R5: `"$PYI" -B -I "$PAY/hao-install.py" "$mpt" "$PAY"`. Cele trei stub-uri le produce instalatorul HAO oficial, la embed. Uneltele Python nu sunt duplicate. |
| 3 | LS-SLICE: generatorul STUBSRC și comanda exactă | `build-out` a fost produs de `GG-RECON-R30.command`, cu pregătirea din R29, pe MBP91. Sursa este hao-runtime f3abab48 plus diff-urile `gg-local-on-*`. Lista membrilor arborelui sursă are SHA-256 pentru fiecare fișier. Comenzile exacte de compilare sunt în `build-out_build.log` (clang din toolchain `-march=x86-64-v2 -O2 …`), iar comanda `make … build/hao-stub` și semnarea sunt în R30. Ieșirile compilate apar doar ca hash. Pentru Core 2 am verificat că `hao-stub` și `stub.o` nu conțin POPCNT, CRC32 sau alte instrucțiuni SSE4.2 sau BMI, deși flagul este v2. |
| 4 | NTFS: Portfile, F-R1, macFUSE | **F-R1:** sha-ul `GG-FSKIT-F-R1.command` și corpul exact rulat pe P5Q, derivat determinist, cu 3 substituții. **macFUSE:** 5.5.0, dmg cu sha 92c21ef2…, release GitHub osxfuse/macfuse (via macfuse.github.io), semnat Developer ID Benjamin Fleischer (3T5GSNBU6W). **Portfile ntfs-3g 2026.9.28_0:** se poate citi numai din Golden, iar iMac-ul nu are acces fără parolă. Scriptul doar-citire `GG-C2-51-PORTFILE-IMAC.sh` este gata și îl rulează Alex după proba Safari. Rezultatul îl trimit separat. |
| 5 | Xcode: sursa GoldenGateStart | **Negăsit.** Am căutat după nume și după conținut (`GoldenGateStart`, `GoldenGateSingleEntry`, `ro.goldengate.xcode-single`, calea `prepare.py`) în: `~/Desktop` (inclusiv toate workspace-urile MBP91 și Golden), `~/Documents` (inclusiv Codex 2026-09-12 … 2026-12-04), `~/Downloads`, `~/Developer`. Am căutat și în toate cele 510 sesiuni Codex (`~/.codex/sessions`, decomprimate) și în bazele `~/.codex/*.sqlite`. Singurul producător găsit este `GoldenGate-D-Xcode-Launcher-R7.py`, care doar repară `prepare.py`; nu creează executabilul. Lansatorul existenta deja pe C/D înainte de migrare. Variante de recuperare: (a) istoricul conversațiilor ChatGPT sau Codex din perioada C/D, înainte de 29.11; (b) citirea doar-citire a bundle-ului de pe Golden (componentă GG) și reconstruirea sursei din dezasamblare, explicit ca reconstrucție, nu ca sursa originală. |
| 6 | Cryptex: producătorul R7R4 | Comenzile R7R4, R7R4R1, R7R5 și R7R5R1. Codul producătorului: `producer.py`, `objc_emit.py` și `run_metadata.py`. `Result.json`, `feature.json`, `build.log`, `LocalHostTools.json` (dyld fd8d0c4d, AvailabilityVersions 149b1777, helper-e compilate local cu sha-ul sursei). Rândurile de intrare oficiale. Toate jurnalele `command-*.log`. Arborele `producer` apare prin commit și lista `git ls-files`, plus modificările locale. Imaginile, cache-ul și `work/` (7,6 GB, Apple) sunt excluse. |
| 7 | P2–P9: membri individuali | Pentru fiecare probă: șablonul sursă (scriptul livrat = șablon + payload Base64 compilat), plus ieșirile P7, P8 și P9. Sursele programelor de probă din C2-00…C2-03, Makefile-ul runtime-ului Penryn și jurnalele de build. kit-p8 e despărțit în membri individuali: așteptările (`exp/`, `guest/*.exp`), `PROGRAMS.tsv` și `MANIFEST.sha256` ca text; cele 53 de binare compilate doar ca hash. |
| 8 | Bonuri redactate | 119 bonuri text din arhiva privată, redactate, cu rezultatele, orele și hash-urile păstrate. Am exclus jurnalul aplicațiilor pe 30 de minute (activitate personală) și copiile uneltelor din payload (sunt upstream). Probele nu au fost repetate. |
| 9 | Registru, profil, manifest activ | Registrul este acum **R85**, nu R83. R84 a înregistrat exportul R1. R85 a adăugat probele Safari GG-C2-49/50 și constatarea despre shaderul CoreAnimation Xgc. Niciuna dintre aceste revizii nu schimbă rețete active. Mai sunt incluse profilul hardware curent și `GG-C2-ACTIVE-MANIFEST.json`, derivat din registru: rețete active, rețete necontabilizate și probe instalate acum. Captura Safari r2 (60dd2bdc) este o probă, nu un patch. |

Neschimbat: GG-C2-45 rămâne suspendat, PATCH-015 HOLD, PATCH-016 workaround temporar, iar GG-C2-METAL-PRECOMPILE-R1 continuă.


> R122 publication note: owner-controlled boot-layer details withheld from this historical public copy. Current state: R6/R122; this is not the original private receipt.

# [MBP91] GG-RECONSTRUIRE-MBP91-R2 — refacerea tuturor patch-urilor active de pe MacBook Pro 9,1

11.12.2026 · Claude → Alex / ChatGPT / Installer · R2 = R1 + cerințele Installer GG-MBP91-S8-S9-ACTION-R1 pct. 6–7 (script public sigur, digesturi complete, separare construire/probe/instalare/rollback, modulul Wi-Fi separat, delta separată) · doar citire și împachetare; nimic rulat sau modificat pe MacBook, nimic oprit în threadurile active.
Stare acoperită: **S8 77A5E856** (L6). Rollback S8: `GG-SNAPSHOT-S8.command --rollback --approve aaba6be7db`.

## Ce e în pachet
| Director | Conținut |
|---|---|
| `MANIFEST-ACTIV.md` | fiecare artefact activ: sha256, rețetele pe care le poartă, sursele, scriptul de construire, ce s-a dovedit |
| `LIPSURI.md` | ce nu se poate reface doar din fișiere și de ce |
| `00-baza-R3/` | exportul R3 (upstream hao-runtime e0422273 + seria 01–05 + sursele R3 active: identitate de bază, if/, definiții, K1c–K1e, lowerer, ingress, toolchain) |
| `golden/` | oglinda căilor din `~/Desktop/Golden` pe care le cer scripturile (patch-uri, fixture-uri, surse Kepler, adaptor, unelte Cryptex, ObjC gap, identitate) |
| `CONTRACTE.md` | pentru fiecare script: ce pași sunt construire, ce pași sunt probă, unde se instalează |
| `10-construire/` | DOAR construire: rețeta exactă a fiecărui artefact (scripturile originale) + contractele de build |
| `20-probe/` | DOAR probe/acceptanță (GG-Sx-Dupa, Calificare, Colect, probele FAT/NTFS) |
| `25-date-tinta/` | rețetele de pe Data, aplicate pe țintă (toolchain, Xcode real, LS-SLICE, FAT/NTFS) |
| `30-instalare-tinta/` | DOAR instalarea pe țintă: motoarele de tranzacție S4–S8 + definițiile R4 |
| `35-rollback/` | DOAR revenirea: comenzile și tokenurile pentru fiecare treaptă |
| `50-modul-wifi-separat/` | modulul Wi-Fi BCM43602 + Bluetooth BCM20703A1, separat de pachetul general; implementarea e în EFI, fără rețetă HAO |
| `../MBP91/registry-current/` | registrul, profilul și manifestul curente |
| `SHA256SUMS.txt`, `REDACTIONS.json` | verificare; ce s-a redactat (și sha256 al originalului) |

## Ordinea reconstrucției
Pentru toate scripturile: `G` (= `~/Desktop/Golden`) se înlocuiește cu directorul `golden/` din pachet. Scripturile verifică singure sha256 al fiecărei intrări și se opresc dacă ceva diferă.

1. **libhao L6** (MacBook, prin HAO). Offline, oriunde: `bash 10-construire/libhao-L6/reface-arbore-L6.sh <director-nou>` reface arborele sursă într-un director NOU (refuză o destinație existentă, nu șterge nimic) și verifică cu sha256 complet toate intrările și digest-urile (rezultatul nostru: `reface-arbore-L6.log`, PASS, L6 = 9c35a9bb3520c504…). Apoi compilarea și calificarea: `GG-L6-Construire.command` (patch-urile în ordinea 06 07 08 09 10 11 12 13 14 15r2 16r2 17 18 19 20 21 26; fără 22, 23, 24, 25). Țintă: 1758a308…, UUID C8A4CAEE.
2. **Identitatea r5h** (MacBook): baza `golden/GG-SWIFT-CC-R5/GG-RECON-R1/hao-runtime-f3abab48-gg-r1.tar.gz` dezarhivată ca `~/Developer/GG-RECON-R1/source`, apoi `GG-S4-Identitate.command` (MODA-R1 + G5 r5 + antetele Kepler + gg_cache_provider r5g/r5h). Țintă 3e5e48fd….
3. **Adaptorul S4** (iMac, Xcode 26.6/SDK 26.5): pasul 1 din `GG-S4-Privat.command` pe `golden/GG-ETAPA2/adapter-s4`. Țintă 6fb542f6…, UUID 4DEF3949.
4. **Cryptex S4** (iMac, root la pasul 4): `GG-S4-Construire.command`; cere intrările Apple din LIPSURI #1–#3. Țintă os.dmg 7cf929cb….
5. **Kepler K1h** (iMac construiește, MacBook probează): `GG-VREME-R5-K1h.command`. Țintă d879e3c6….
6. **Lowerer**: `10-construire/lowerer/SRC-01-lowerer-exact` (build.sh). Țintă 50d01dad… (reprodus deja bit cu bit).
7. **Ingress R4**: sursele WSG r2 (`GG-FACETIME-R1`) + `golden/GG-R4/K1f-bc/ingress`, pasul ingress din `GG-R4-K1f-bc.command`. Țintă c79544cf….
8. **ObjC gap + symptomsd**: `10-construire/objc-gap/`. Ținte e047a436… și 6acdb231….
9. **Date ABI**: if/ din `00-baza-R3` (02-swift-if), definițiile 26B131-4 din `GG-ORIENT-R2` + `GG-SNAPSHOT-R4.command`. Ținte în MANIFEST-ACTIV.
10. **Data**: `25-date-tinta/` (toolchain r2, Xcode-Mutare, LS-SLICE, FAT/NTFS).
11. **Instalare**: tranzacțiile `30-instalare-tinta/S4…S8`, în ordine; după fiecare, proba din `20-probe/Sx`; revenirea din `35-rollback/ROLLBACK.md`.

## De știut
- **Patch-urile active de scos în S9** (hotărât de Alex, 11.12 17:12): GENRES-BARE (06), TEXVIEW r1, copia gărzii arhivei din identitate. Sunt încă active în S8, deci sunt aici. Ramura USDZ (08–16, 18–21) e activă; decizia de a o scoate e deschisă.
- **Retrase, deci NU sunt aici ca patch-uri active**: 22–23 PLANWORD, 24 STACKWORDS r1–r5 (înlocuit de 26), 25 LOWLIMIT-LAZY. Sunt în pachetul de handover R7 (`RETRAS-in-L6/`, `istoric/`).
- Fișierele text care conțineau calea utilizatorului, gazda sau adrese de rețea sunt redactate (vezi `REDACTIONS.json`, cu sha256 al originalului). Pinii din scripturi se referă la original. Fișierele pinuite de scripturile de construire nu conțin astfel de date, deci au rămas byte cu byte.

## Verificări făcute pe pachet (11.12.2026)
- `reface-arbore-L6.sh` rulat din pachet: PASS, toate cele 7 digest-uri de arbore = valorile fixate (L6 9c35a9bb).
- Toate intrările fixate cu sha256 în scripturile de construire (GG-L6-Construire, GG-VREME-R5-K1h, GG-S4-Construire, GG-S4-Identitate, ObjC gap): **47/47 prezente și identice în `golden/`**, plus cei 5 pini ai identității și ai adaptorului.
- `SHA256SUMS.txt` acoperă fiecare fișier; zip-ul are sha256 în fișierul `.sha256` alăturat.

## Livrare separată: delta
`GG-RECONSTRUIRE-MBP91-R2-DELTA.zip` conține DOAR fișierele care nu au fost în livrările anterioare către ChatGPT (export R3, SOURCE-CLOSURE-R1, HANDOVER-R2, GITHUB-SURSE-R1, R4/R5-DELTA, handover R7), comparate după sha256 (la fișierele redactate, după sha256 al originalului). Pentru Current Golden se folosește delta; pachetul complet rămâne pentru reconstrucția de la zero.

## Registrele
`../MBP91/registry-current/` e copia registrului, profilului și manifestului din momentul împachetării. Reconcilierea lor într-o singură stare măsurată S8 (pct. 1 al Installer-ului) o face threadul MacBook; acest pachet nu modifică registrele.

# golden-gate-mbp91 · Golden Gate Build E pe MacBookPro9,1 — predare MBP91 R1 (09.12.2026)

Depozitul strânge sursele, patch-urile, scripturile, uneltele, testele, rapoartele-cheie și registrul **Golden Gate Build E** pentru MacBook Pro 9,1 (Mid 2012, 15", Intel Ivy Bridge + NVIDIA GT 650M). Pe acest Mac, **macOS 27.2.1 (26B131)** rulează prin stratul de traducere **HAO** (hao-runtime, upstream e0422273, MIT), cu adaptările GG.

Acoperă perioada **08.12.2026 17:05 → 09.12.2026 16:52** (ora României). Atunci proprietarul a oprit lucrul pe MacBook Pro și a cerut un handover către ChatGPT. **Core 2 (P5Q) nu e inclus**: continuă separat.

> Depozitul e pregătit pentru GitHub, dar **nu a fost publicat**. Publicarea o decide proprietarul.

## Citește întâi
1. `docs/GG-MBP91-Handover-ChatGPT-20261209-R1.md`: starea reală, cronologia, ce e instalat și ce e doar artefact, problemele după prioritate, USDZ r1–r7, „Rețea”, deciziile, lecțiile și pașii următori.
2. `registry/GG-PATCH-REGISTRY-R1.md` și `registry/GG-HW-PROFILE-APPLE-MacBookPro9,1-R1.md`: registrul problemelor și al patch-urilor și profilul hardware, la zi (09.12 16:55).

## Starea pe scurt (09.12 16:52)
- **Instalat:**
  - snapshotul **46C43500** și Cryptex-ul **R6E** (os.dmg a7708f62, cache 65aaf8bc; adaptorul R6C ea40049d);
  - libhao **17cf46cb** (R3 + 06), identitatea r5e 208e1ed1, K1f-ds4 a2a23150, OBJC-GAP d8c87c04;
  - pe Data: LS-SLICE r1c + r2 + r2b și garda NTFS r3.
- **Calificat, neconstruit:** etapa 2 (camera; adaptorul S2 3ad4bd55, identitatea r5f a0a3a1af).
- **Doar în probe:** ramura USDZ (patch-urile libhao 08–14). Ultima probă, r7, cade în OpenUSD oaspete.
- **Deschise, după prioritate:** camera (ISS-028/043), USDZ (ISS-032), AirDrop (ISS-036/039), „Rețea” în Finder (ISS-054), WallpaperAgent/findmylocateagent (ISS-053), MTLCompilerService (ISS-052) și altele. Detaliile sunt în handover §4.

## Structura
| Folder | Conținut |
|---|---|
| `docs/` | handover-ul curent, cel precedent, studiile și predările |
| `registry/` | registrul, profilul, manifestul și generatorul lor |
| `libhao/` | seria R3 (01–05), 06 instalat, 07 și ERRBOX candidați, ramura USDZ 08–14, testele și variantele retrase |
| `adapter/` | adaptorul GG din cache-ul Cryptex: R6C instalat, S2 calificat, rezerva LPR; identitatea r5e, OBJC-GAP |
| `scripts/` | scripturile `.command` finale, pe tranșe |
| `tools/` | uneltele Python și shell (construire/citire Cryptex, inventare, USD) |
| `data/` | componentele de pe volumul Data (garda NTFS r3) |
| `tests/` | teste unitare, sonde și fixture-uri |
| `reports/` | rapoartele text care susțin afirmațiile din handover |

Fiecare folder are un `README.md` cu explicații și lista fișierelor (mărime, sha256 scurt).

## Cum se reconstruiește libhao
```
tar xzf hao-runtime-e0422273.tar.gz          # upstream, nu e inclus (sha256 be131f4c…, MIT)
cd hao-runtime-e0422273
for p in ../libhao/serie-R3/0[1-5]-*.{diff,patch}; do patch -p1 < "$p"; done   # ordinea din SERIES; arbore R3 full c8fca352
patch -p1 < ../libhao/instalat/06-GENRES-BARE-r1.patch                         # = libhao instalat 17cf46cb
# etapa 2: + 07; ramura USDZ: + 08-CXXSTR-VEC, 09, 10 r4, 11, 12, 13, 14 (vezi libhao/README.md)
find . -type f ! -path './build/*' -print0 | sort -z | xargs -0 shasum -a 256 | shasum -a 256   # digestul arborelui
```
Ordinea exactă a seriei R3 e în `libhao/serie-R3/SERIES`. Compilarea s-a făcut pe MacBook, prin clang tradus. Verificarea locală s-a făcut cu clang, ținta x86_64-apple-macos13.0, SDK MacOSX14.5.

## Ce NU e inclus, și de ce
- **Binarele:** dylib-urile GG construite (identificate prin sha256 în handover §2.2), os.dmg, metallib, arhiva upstream, `.tgz`, PNG-urile.
- **Materialul Apple:** imaginile macOS, dyld cache-ul, componentele Apple/OCLP/PSP. **EFI nu se citește și nu se atinge** (e sub controlul proprietarului).
- **Fișierele cu date personale:** `.sfl4` (favoritele din Finder) și jurnalele mari de probă.
- **Parolele și cheile:** nu există în fișiere. Scripturile doar cer parola la rulare.

## Ce e mascat în copiile din acest depozit
Originalele de pe iMac rămân neschimbate. sha256 al fiecărui original e în `PROVENIENTA.tsv`, coloana `sha256_original`.
- calea contului local: `/Users/<cont>` → `/Users/USER`;
- loginul SSH: `<cont>@…` → `user@…`;
- adresele LAN `192.168.x.y` → `192.0.2.y` (bloc de documentație RFC 5737; ultimul octet păstrat);
- identificatorii aparatului din rapoartele `.ips` (`crashReporterKey`, `sleepWakeUUID`) și amprenta cheii SSH a unei gazde.

## Verificare
```
shasum -a 256 -c SHA256SUMS
```
`PROVENIENTA.tsv`: pentru fiecare fișier, calea din depozit, calea originală (iMac `~/Desktop/Golden/…` sau folderul proiectului), sha256 original, sha256 în depozit și dacă a fost mascat.

## Reguli de lucru (ale proprietarului), pe scurt
- Reparațiile sunt **sistemice** (pentru tot sistemul, toate procesele și drumurile de cod) și **fără patch peste patch**.
- Build E adaptează software-ul doar în HAO. EFI e al proprietarului. OCLP, PSP și macOS rămân originale.
- Fără snapshot până nu se închid erorile urmărite. Nicio tranzacție fără aprobarea proprietarului.
- Comenzile pentru proprietar se dau una câte una. Fără teste care nu acoperă un risc nou.
- Fiecare intervenție se înregistrează în registrul problemelor și în cel al patch-urilor. Nu se contabilizează ca patch-uri active: variantele retrase, testele, markerii, cache-urile și componentele Apple/OCLP/PSP.

## Licențe
hao-runtime și hao-patcher: MIT (upstream). Codul GG din acest depozit e scris pentru proiectul proprietarului; licența publică o alege proprietarul la publicare.

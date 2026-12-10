# GG-S4 — lista unică de conținut (propunere R1, 10.12.2026 18:20)

**Scop:** discul se mută o singură dată. Cryptex-ul S4 și un snapshot nou al volumului de sistem intră în aceeași tranzacție, cu un singur GO. Ce ține de Data se face fără mutarea discului.

**Bază:** GG-S3-Inventar 18:00, pe 46BA8228 (S3 + K1g) — `GG-ETAPA2/rapoarte/S3-Inventar-20261210-175627`; registrul curent.

## A. Cryptex (cache + adaptor) — motivul pentru S4

| # | Rețetă | Problemă | Ce face | Stare |
|---|---|---|---|---|
| A1 | GG-LEGACY-METAL-AIR-AMPLIFICATION r1 | ISS-060, fundalul dinamic al Vremii | În MTLCompilerService, între adaptorul OCLP și backendul GPU real: argumentul `air.amplification_id` devine 0 (`amplification_count` devine 1), iese din semnătură și din metadate, iar clona e verificată. Merge pentru GeForce și Intel, în toate procesele și pentru toate cele 18 biblioteci de sistem afectate (VFX, CoreRE, SceneKit, Compositor…). Niciun fișier Apple sau OCLP nu e modificat. | cod scris; testul privat pe iMac urmează |
| A2 | GG-DIAG-DSC-UUIDTEXT (pentru cache-ul nou) | ISS-057 | Fișierul de șiruri al jurnalului pentru noul cache. Fără el, jurnalul redevine ilizibil. | obligatoriu la orice cache nou |
| A3 | garda compilatorului r1c (neschimbată) | ISS-052 | rămâne așa | 0 rapoarte MTLCompilerService de la S3 |

## B. Volumul de sistem — în aceeași tranzacție, fără altă mutare a discului

| # | Rețetă | Problemă | Dovadă (inventar 18:00) | Stare |
|---|---|---|---|---|
| B1 | libhao L2 = L1 + reparația ISS-056 | AirDrop iMac → MacBook: două icoane MacBook Pro, prima dă eroare, a doua cere un cod care nu apare | sharingd cade exact în timpul primirii (17:59:37): `swift_retain` ← martorul de copiere `Character` ← `hao_swift_witness_native`. E a treia oară (08.12, 09.12, 10.12). | de analizat din rapoartele existente, apoi calificat privat |
| B1b | (același libhao, dacă e aceeași familie) | ISS-063, logd_reporter | `objc_retain` ← `hao_native_call`, o cădere la 17:31 | de analizat |
| B2 | GG-HAO-X86-OBJC-GAP r1 (CoreWiFi) | ISS-062, symptomsd | 70 de căderi în 48 h, 3 de la pornire: selector nerecunoscut în `-[WiFiShim networkProfileAttributes]`. E stratul corewifi_compat omis de Build E; sharingd folosește și `-activateWithCompletion:`. | selectorul lipsă se citește printr-o probă doar-citire; apoi tabela OBJC-GAP + încărcarea în symptomsd (și sharingd), cu mecanismul aprobat deja pentru Spotlight |
| B3 | K1h (doar dacă e nevoie) | ISS-061, precipitațiile din miniatură | Texturile ASTC se creează, dar nu se vede încărcarea. VFX influențează și harta. | se decide după ce fundalul merge pe S4; altfel rămâne pentru o tranzacție ulterioară fără Cryptex |

## C. Fără S4 (Data sau doar verificare)

- **ISS-020** Xcode ⌘B: Data, separat.
- **ISS-023 / 042:** citirea jurnalului din inventar a întors 0 linii, deci problemele nu sunt verificate. Se refac cu citirea din GG-K1g-Dupa r2. Nu se așteaptă un patch.
- **ISS-054** „Rețea” în Finder: de confirmat de Alex.
- **ISS-053** findmylocateagent: 10 căderi în 48 h, dar 0 de la pornirea S3. Se urmărește.

## Închise sau confirmate de inventar

- **AirDrop MacBook → iMac merge** (ISS-039, reparat de ERRBOX-XI din L1). Sensul invers trece la ISS-056.
- **python3 din CLT:** pornește, cu 0 linii „hao:” (ISS-029/030).
- **MTLCompilerService:** 0 rapoarte de crash de la S3 (ISS-052).

## Ordinea propusă

1. A1: test privat pe iMac, cu LLVM 3802 copiat de pe MacBook.
2. B1: analiza ISS-056 din rapoartele existente. B2: o probă doar-citire pe MacBook pentru selectorii CoreWiFi lipsă.
3. Construire și calificare privată pentru A1, B1 și B2.
4. S4: o singură tranzacție (Cryptex + snapshot), un singur GO, discul mutat o dată.
5. Acceptanța: fundalul dinamic al Vremii, AirDrop în ambele sensuri, symptomsd cu 0 căderi, jurnalul lizibil.

**În afara listei** (decizii anterioare ale lui Alex sau limite hardware): Thunderbolt (044), heap-urile Placement (032), video FaceTime (034), hybridsearchd (046B).

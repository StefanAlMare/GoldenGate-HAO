# GG-SNAPSHOT-R1 · candidatul unic de snapshot (06.12.2026)

Pe iMac: `~/Desktop/Golden/GG-SNAPSHOT-R1/`. Nimic rulat sau instalat pe MacBook la pregătire.

## 1. Ce conține (doar module dovedite privat)
| Modul | Ce face | Fișiere pe volumul de sistem E | Dovadă |
|---|---|---|---|
| A | ld/libLTO: DYLD_* nu se mai pierd la re-lansare prin `/usr/libexec/hao` (restricted) | `usr/lib/hao/libhao.dylib` 680bbd02 → **dc4bd934** · `usr/lib/hao/libhao_identity.dylib` 5280938b → **0c8c395f** | GG-MODA-R1 (5 probe), construit pe sursa exactă a libhao instalat |
| B | Control Center: crash `swift_setAtWritableKeyPath` (nil ARM citit de SwiftUI nativ) | `usr/lib/hao/if/`: 7 unități (AppKit, SwiftUICore, SwiftUI, libswiftCore, libsystem_c, libsystem_platform, libobjc) + `swift.thunks` | R34–R36 (37/37), R37b (C/ObjC/Swift neafectate), R38 (direcție, Wi-Fi neafectate) |
| C | Vremea: argumente pe stivă decalate la WeatherKit (WeatherMenu și prognoza) | `usr/lib/hao/if/e87ba82e…` = unitatea D, 2.800 B, c1d7ccf9 | P2 (cauza), P3 (4/4 înregistrări legate), a mers pe D |

Hash-urile complete ale celor 9 fișiere `if/` sunt fixate în script; fișierele A se citesc la preflight de pe volumul Data al discului E (`~/Developer/GG-MODA-R1/priv`, doar citire) și se verifică după hash.

**Nu conține:** `thunks.thunks`, `optional-data-nil.thunks`, contractul async, Wi-Fi (închis), modulul D (calea executabilului în Foundation, nereparat), nicio reparație grafică pentru Vremea (P4: fișierele din C nu se potrivesc pe E).

**Nu atinge:** `/usr/libexec/hao`, `trusted-cdhashes`, `stub-identities`, `install.json`, Kepler/K1c, OCLP, PSP, macOS original, EFI, Cryptex, KC, cache-urile AOT, Data. Scriptul oprește și compensează dacă apare orice diferență în afara celor 2 + 9 fișiere; după bless verifică hash-urile OCLP/PSP/patcher, Cryptex și EFI.

## 2. Riscuri
- **B (mediu-mare, la pornire).** R14 și R16 n-au pornit cu `if/`. Ambele au instalat unitățile **fără** fișierele `.thunks` (filtrate cu `grep -v .thunks`). R36 arată exact ce se întâmplă atunci: HAO refuză apelul (`required generated thunk pair not loaded`) și procesul se oprește cu semnal 6. Asta explică plauzibil boot loop-ul, iar B include acum `swift.thunks`. E însă o deducție, nu o probă la pornire: unitatea libswiftCore se încarcă în toate procesele ARM traduse, inclusiv cele de sistem.
- **A (mic).** Schimbă doar `main.c` și `process_identity.c`. Combinația A+B+C nu a rulat împreună privat: B și C au fost probate cu libhao 680bbd02, nu cu dc4bd934.
- **C (mic).** Un singur fișier de 2.800 B, legat 4/4. C și D au pornit cu `if/` mic care conținea WeatherKit.
- Un libhao nou face din nou stale cache-urile AOT, deci prima rulare a programelor e mai lentă.
- Dacă nu pornește: rollback de pe iMac (secțiunea 4). Varianta de rezervă e același script cu `--module A,C`, fără B.

## 3. Pașii pentru owner (MacBook oprit, discul E la iMac)
1. `bash ~/Desktop/Golden/GG-SNAPSHOT-R1/GG-SNAPSHOT-R1.command --preflight` cere parola o dată și nu scrie nimic pe disc. Durează 5–15 min. La final afișează TOKEN-ul de aplicare și TOKEN-ul de rollback.
2. `bash ~/Desktop/Golden/GG-SNAPSHOT-R1/GG-SNAPSHOT-R1.command --apply --approve <TOKEN>` scrie fișierele, apoi rulează updatePreboot, bless și o verificare minimă. Dacă eșuează înainte de bless, compensează automat la BE08ECE5.
3. Ejectezi discul, îl pui în MacBook și pornești.
4. Pe iMac, cu MacBook-ul pornit: `bash ~/Desktop/Golden/GG-SNAPSHOT-R1/GG-SNAPSHOT-R1-Dupa.command`. Verifică fișierele, crash-urile de la pornire și refuzurile HAO. Testează A (re-lansare cu DYLD, LTO arm64) și regresia C/ObjC. La B îți cere să tragi sliderele. La C urmărește WeatherMenu 2 min, apoi pe Vremea îți cere: pornește, fundal, miniatură, miniatură → hartă mare → înapoi (de 2 ori). După fiecare pas verifică crash-urile.

Ambele scripturi au progres live cu ora pe fiecare linie, test de viață în 30 s și puls la ~30 s fără linii noi, care doar afișează. Limitele reale pe pași sunt: inventare 20 min, updatePreboot 20 min, bless 10 min, hash-uri 10 min, compilări 5 min, iar întrebările așteaptă 2–4 min.

## 4. Rollback
Cu discul la iMac: `bash ~/Desktop/Golden/GG-SNAPSHOT-R1/GG-SNAPSHOT-R1.command --rollback --approve <RTOKEN>`. Readuce libhao 680bbd02 și identitatea 5280938b din BE08ECE5 și scoate `if/`. Apoi rulează updatePreboot și bless, creează un snapshot nou cu conținut identic cu BE08ECE5 și compară tot volumul cu BE08ECE5. BE08ECE5 rămâne neatins tot timpul și nu se șterge niciun snapshot.

## 5. Grafica Vremii și patch-ul HAO comun (după snapshot)
- Fundal (ColorRamps / `libmetalold-selectors`) și harta mare (12 fișiere Metal pe C): pe E stratul Metal e altul (libGGMetalABI, K1c), iar 11 din 12 fișiere au alte versiuni. Nu se copiază. Dacă P4 sau proba de după arată că fundalul cade sau e static, reparația se portează ca **extensie a stratului HAO/Metal din `/usr/lib/hao`**, legată de UUID-urile imaginilor. Nu se suprascriu fișiere macOS sau OCLP, deci nu schimbă nimic pentru alte aplicații. Se instalează cu același script tranzacțional (încă o linie în setul așteptat) și se anulează prin același rollback. Până atunci, ocolirea e: `open -a Weather --args -weather_vfx_animatedBackgrounds_enabled NO`.
- Miniatura hărții n-a mers în niciun build. Proba de după îi notează doar starea.
- A, B, C și viitoarele reparații grafice stau toate sub `/usr/lib/hao` (libhao, identitate, `if/`). Se actualizează printr-o tranzacție nouă pe snapshotul curent, iar rollback-ul se face la snapshotul anterior.

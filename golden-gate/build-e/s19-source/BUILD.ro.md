# MBP9,1 S19 — compilare, verificare și revenire

[English](BUILD.md) · [Stare](STATUS.ro.md) · [Surse pe fișier și digest](INTAKE.json) · [Extrase din bonurile fizice](EVIDENCE.json)

1. **L12 și L13.** Pregătește arborele L11 autorizat și verifică intrările S16 înainte de PATCH-33 pentru L12. Din arborele L12 calificat, aplică PATCH-34 → 35 → 36 → 37 pentru L13. [Producătorul L12](sources/01-libhao-L12-patch33/L12/GG-L12-Construire.command), [producătorul L13](sources/02-libhao-L13-patch34-37/L13/GG-L13-Construire.command) și generatoarele din aceleași directoare descriu construirea și verificarea. L13 a trecut ACFUNCS, W^X, MEMLAZY, numele și bugetul de cod. Criteriul DSC istoric a eșuat. [Martorul DSC2](sources/02-libhao-L13-patch34-37/L13/GG-L13-DSC2.command) revizuit a trecut separat. PATCH-31 și PATCH-32 și generatorul L11 sunt recuperate. Proveniența integrală S15–S16 rămâne deschisă.
2. **K1q.** [MenuGuard r3, testul și construirea](sources/03-K1q-garda-meniuri-r3/GG-K1q-Construire.command) folosesc intrările K1o anterioare și compilatorul și SDK-ul identificate în producător. Verifică prefixul rezultatului `288fa158`. Bonul distinct K1q este recuperat. Sursele K1o sunt indexate. Reconstrucția independentă a binarului K1o rămâne deschisă.
3. **r5k și Xcode.** [Producătorul identității](sources/04-identitate-r5k-CF-IDENTITY-r3/GG-CFID-r5k-Construire.command) documentează baza r5j și testele pentru pornirea CLI și încărcarea târzie CoreFoundation. Verifică `08257ea8` înainte de a folosi binarul. [Proba de normalizare Xcode](sources/07-xcode-normal/GG-XCODE-NORMAL-Proba.command) și [proba Locations](sources/07-xcode-normal/locations/GG-XCODE-Locations-Proba.command) documentează observații distincte. Verifică uneltele native, compilarea și rularea x86_64, rezolvarea dependențelor și rezultatul SwiftPM. Operațiile arhivate pe Data au bonuri separate de anulare. Istoricul complet r5j și reproducerea locală fără orchestrarea gazdei inițiale lipsesc.
4. **AOT și integrare.** Regenerează pe țintă cache-urile v11 cu L13 și intrările autorizate pentru 26B131. Păstrează verificările HAO de autenticitate și destinație. Bonul fizic enumeră 959 fișiere și 963 verificări valide de programe. Sunt publicate [clasificatorul](sources/06-unelte-AOT/gg-aot-clasificare.pl) și testul sintetic. Dependențele istorice sunt documentate în [HAO original](https://github.com/lythka/hao), [descărcările Apple pentru dezvoltatori](https://developer.apple.com/download/all/) și [contractul S14](../s14-source/BUILD.ro.md). Compoziția S19 trebuie inclusă în următorul contract Installer. Install, Update HAO, Upgrade macOS manual, OTA nativ și Repair au nevoie de calificări proprii.
5. **Revenire.** Traseul raportat este S19 → S18 → S17 → S16. Verifică destinația și bonul local real de revenire înaintea oricărei intervenții autorizate. Lanțul snapshoturilor nu restaurează modificările Xcode pe Data. Exporturile operaționale leagă snapshoturile mașinii, rapoartele locale și valorile de aprobare. Acestea rămân HOLD până la un contract public de generare cu intrări locale valide. Nu s-a executat o revenire fizică nouă în această etapă.

Extrasele sursă păstrează verificările și digesturile așteptate. Copiile publice pot referi căi sintetice de gazdă și cer intrări locale concordante. Rapoartele redactate au digesturi distincte de cele originale. Bazele W^X/AOT și de identitate aparțin lythka / HAO și KGP / HAO-X299. Patch-urile, martorii și tranzacțiile sunt contribuții Golden Gate.

[Generatorul de acceptanță S19](sources/05-tranzactii-S17-S18-S19/S19/dupa/mkdupa19.py) a reprodus scriptul original octet cu octet din intrarea S18 verificată. Rezultatul a trecut verificarea sintaxei shell. Sunt incluse și generatoarele de acceptanță S17 și S18. Reproducerea lor integrală cere intrările concordante S16 și bonurile locale de compilare.

## Repetarea auditului

Din dosarul S19, rulează `bash sources/06-unelte-AOT/check-exit-status.sh`. Verificarea aplică [patch-ul de ieșire](sources/06-unelte-AOT/test-r3-exit-status.patch) într-un director temporar, schimbă eticheta ORFAN într-o copie și verifică cele patru coduri de ieșire. Pentru martorii CF-IDENTITY, compilează separat cele două fișiere `sim-cfid-r3-*.c` cu `cc`, în director temporar. Rulează martorul dlopen o dată și pe cel de pornire fără argument și cu `exports`.

Pentru r5j, din `sources/04-identitate-r5k-CF-IDENTITY-r3/src`:
```sh
work=$(mktemp -d)
patch -s -R -o "$work/r5j.c" native_bundle_identity-r5k.gg.c < r5j-la-r5k.diff
printf '%s  %s\n' fbf5cf87e33f3d54121ccedee3d99b1552ae377ee4d2b5dbeae5dba0d21f9ae6 "$work/r5j.c" | shasum -a 256 -c -
patch -s -o "$work/r5k.c" "$work/r5j.c" < r5j-la-r5k.diff
cmp native_bundle_identity-r5k.gg.c "$work/r5k.c"
```

Sursa r5j de 15.257 B este reproductibilă. Istoricul și binarul r5j rămân deschise. Pentru L11, aplică 31 → 32 peste L10 `c29c81e2`. Pentru L12, `mk-L12.py` a regenerat octet cu octet producătorul original din intrarea locală verificată `GG-L11-AOT.command` și `burst.pl`. [Surse S16](sources/continuity-s16) · [Digesturi și bon K1q](EVIDENCE.json).

## Ce intrări permit regenerarea scripturilor?

[Inventarul S14](../s14-source/INTAKE.json) consemnează trei identități pentru producătorul L10. [Generatorul L11](sources/continuity-s16/libhao/L11/mk-L11.py) cere originalul `793c1381…` sub numele `L10.command`. Copia publică anonimizată începe cu `efe53c7b…` și este respinsă la verificarea intrării. Păstrează verificarea intactă.

Dacă ai acces autorizat la original, verifică SHA-256 integral în inventar. Într-o copie izolată a directorului L11, pune intrarea verificată lângă `mo.pl`, `mem.swift`, `burst.pl` și `steps_new.sh`. Rulează `python3 -B mk-L11.py .` doar pentru a genera scriptul. Regenerarea în memorie a produs 74.013 octeți cu SHA-256 `d7e147f5cac522859abb2ac11b7d497f2ca9922a96075b1b1b5708006e29ab70`. Comparația cu rezultatul istoric rămâne deschisă. Scriptul rezultat nu a fost rulat în această verificare.

Următoarea intrare pentru `mk-L12.py` este scriptul distinct `GG-L11-AOT.command` (`19c5b16b…`). Generatoarele L13 și DSC2 cer originalele L12 (`f1facb68…`), respectiv L13 (`3f08642f…`). Verifică separat digesturile originale și cele publice în [INTAKE.json](INTAKE.json). [Reproducerea anterioară](EVIDENCE.json) a folosit intrări cu acces restricționat. Reproducerea publică a întregului lanț rămâne deschisă.

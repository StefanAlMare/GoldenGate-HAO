# Cum reconstruiți și verificați sursele S24

[English](BUILD.md) · [Rezultate și limite](README.ro.md) · [Rețete](REGISTRY.json) · [Verificări și amprente](EVIDENCE.json)

**Înainte de începere.** Folosiți un director de lucru separat pe un Mac Intel, Git, Python 3.10+, patch, Bash, Make și o instalare autorizată Xcode. Porniți din rădăcina depozitului în aceeași sesiune de terminal. Rulați comenzile pe rând și investigați orice eroare. Nu aveți nevoie de drepturi de administrator, disc țintă sau EFI. Nu executați fișierele istorice `.txt`. **AMFI era oprit pe întregul Mac testat. Nu copiați setările sale de securitate.**

## 1. Pregătirea surselor

Prima verificare folosește doar copia locală. Pregătirea aduce [runtime-ul MIT al lui lythka](https://github.com/lythka/hao-runtime/tree/e0422273b6c78d35b065c903c2342cb3205b5286) la revizia stabilită. Pentru compilare fără internet, [pregătiți din timp dependența verificată](../../../tools/upstream/README.ro.md). Păstrați `W` în afara depozitului.

```bash
D=golden-gate/build-e/s23-source
W=$(mktemp -d)
python3 -B "$D/replay.py"
python3 tools/upstream/prepare.py hao-runtime-e0422273
python3 tools/upstream/prepare.py --check hao-runtime-e0422273
python3 -B "$D/replay.py" --source .upstream-cache/hao-runtime-e0422273 --out "$W/source"
```

[replay.py](replay.py) verifică 30 de fișiere de intrare, 69 de referințe prin SHA-256 și identificatorul Git, precum și ordinea exactă din [REPLAY.json](REPLAY.json). Amprenta exportului începe cu `4cf65e76`. Pentru arbore se calculează SHA-256 pe rânduri `SHA256  ./cale-relativă` cu LF, ordonate după octeții căilor, fără metadatele Git sau produsele compilării. Ordinea este 01–21, 26–29, 31–37, 38 r5, apoi 30 r1. Poziția 17 folosește fișierul istoric ERRBOX numerotat 08. Nu sortați după numele fișierelor.

Rezultatele așteptate sunt L13 `6a73b999` → L16 `ae12fea5` → L17 `b7500a0a` și `src/jit.c` `8f54e371`. Lanțul separat pentru identitate aplică MODA-R1 și CF r3 peste sursa originală a procesului, plus r5i → r5j → r5k pentru identitatea pachetului nativ. Ambele surse finale sunt verificate înainte de compilare. Rezultă un arbore L17 și un director separat pentru identitate.

## 2. Compilarea și probele

```bash
xcodebuild -version
xcrun --show-sdk-version
bash "$D/check-local.sh" "$W/tests"
bash "$D/build-local.sh" "$W/source" identity
bash "$D/build-local.sh" "$W/source" runtime
```

[check-local.sh](check-local.sh) folosește numai fișiere sintetice noi pentru probele binare. [build-local.sh](build-local.sh) compilează pentru x86-64-v2, minimum macOS 27.0, și verifică semnăturile ad hoc fără să încarce runtime-ul rezultat. Fiecare compilare cere ieșiri noi. Selectați un SDK macOS 27 compatibil pentru cele două biblioteci. Notați versiunile Xcode, SDK, compilator și linker. Comparați amprentele integrale cu `reported.carriers` din [dovezi](EVIDENCE.json).

| Probă | Rezultat independent pe Mac Intel cu Xcode 26.6 (17F113), SDK 26.5 |
|---|---|
| Wi-Fi, țintă 13.0 | `tests/wifi/libGGCWFGap.dylib` coincide integral cu `966b7d38…`. Au trecut cele patru cazuri cu câmp absent, câmp boolean, metodă existentă și bibliotecă simulată cu legătură slabă. Dublarea dependenței a fost refuzată. |
| Ordinea încărcării | La încărcarea separată a clasei după bibliotecă, metoda a lipsit până la următoarea imagine încărcată. Păstrați proba legăturii slabe. Varianta universală rămâne nevalidată. |
| Selector 57 și comparator | Au trecut 11 probe scalare și șase probe Mach-O sintetice. Nu am repetat cele 44/44 raportate și comparația istorică symptomsd. Nu am interogat serviciul real de chei. |
| Admiterea AOT mapat și L11 | Cele 4.000 de funcții native au întors `1575827304`. Pentru arm64e am verificat doar compilarea. Textul L11 AOT a fost regenerat octet cu octet din exemplarul cu oprire de protecție. |
| Identitate | `source/identity/libhao_identity.dylib` s-a compilat și a trecut verificarea semnăturii. `ecd8ea22…` diferă de valoarea raportată `08257ea8…`. Nu folosiți rezultatul la instalare. |
| Runtime | `source/L17/build/libhao.dylib` nu s-a putut construi aici. SDK 26.5 nu declară `O_CLOFORK` și `_dyld_get_dlopen_image_header`. Patru obiecte modificate s-au compilat. Reluați cu antetele și uneltele potrivite, păstrând verificările sursei. |

## 3. Integrarea în planul offline

1. Comparați procesorul fizic i7-3615QM, profilul AVX, HD 4000, GT 650M, GMUX, stocarea și dispozitivele PCI și USB reale cu [profilul](../../hardware-profiles/apple/MacBookPro9,1.ro.md). Verificați Golden 26B131, donatorul Intel autorizat și versiunile originale raportate OCLP b36abba și PSP 2.0.9. Revalidați donatorul exact, kernelul și legăturile hardware pentru fiecare țintă.
2. În GG-I01/GG-I07 selectați un singur runtime L17 și o singură identitate r5k împreună cu [K1q și dependențele sale](../s19-source/BUILD.ro.md). Reconciliați separat definițiile, ingress R4, lowerer, garda AVC r2, Swift, adaptorul din cache și framebufferul. Păstrați G5 și G6 în componentele lor. Includeți în plan dependența slabă Wi-Fi și cei doi clienți Spotlight conform [modificărilor S24](README.ro.md). Păstrați symptomsd semnat de Apple fără legătura veche. Intervenția existentă asupra CoreWiFi este o excepție consemnată. Nu există autorizare pentru modificarea fișierelor Apple.
3. Comparați componentele planificate cu cele 32 de căi raportate. Verificați semnăturile, ABI, generația AOT, dimensiunile și amprentele. Opriți promovarea dacă lipsesc dovezi sau apar conflicte. Manifestul AOT acoperă 959 .aot, 958 .aot9 și 958 fișiere de amprentă, în total 9.690.987.555 B. Conținutul rămâne privat. Raportul producătorului S4 acoperă 83/83 de fișiere și 8/9 intrări ale cache-ului. Cache-ul principal diferă. Imaginea S4 nu a fost reprodusă identic.
4. Pentru metadatele S23 rulați proba sintetică. A doua comandă este opțională și cere ca `PRIVATE_S22` să indice inventarul istoric autorizat. Filtrul exclude directoarele, căile volatile și vechile poziții Wi-Fi, adaugă cele două rânduri măsurate, sortează după octeți și comprimă gzip fără nume sau dată. Sunt așteptate 523.492 → 335.159 de rânduri și SHA-256 `d3153dfa…` pentru lista necomprimată. Aceasta verifică metadatele, fără a compara conținutul fișierelor. Aici am repetat doar proba sintetică.

```bash
python3 -I "$D/list-s23.py" --test
# Optional / Opțional
python3 -I "$D/list-s23.py" "$PRIVATE_S22" "$W/S23-lista.gz"
```

## 4. Verificarea și revenirea

Păstrați separat rezultatele raportate după pornire 17/0/0 și cele de integritate 39/0/17. Pe o țintă autorizată verificați semnătura Apple și amprenta symptomsd, absența legăturii vechi, furnizorul real al metodei și funcționarea serviciilor. Clarificați cele 17 intrări Preboot necitite înainte de extinderea calificării. Acest reper nu califică instalarea curată, USB, actualizarea, trecerea la altă versiune sau repararea.

Pentru **revenirea surselor**, inspectați `$W/source/reverse`. Inversarea lui 30 reface L16. După inversarea lui 38 rămân cele patru fișiere de test goale din REPLAY.json. Scriptul le verifică individual și produce o copie L13 separată fără aceste căi. Pentru continuare porniți de la o reconstrucție nouă.

**Revenirea fizică rămâne netestată.** Ordinea documentată este S24 → S23 → S22 → S21. Numai S24 → S23 a fost simulată. Tranzacția anterioară cere stocare externă, iar S20 lipsește. Nu porniți cu ambele copii APFS conectate. Păstrați toate snapshoturile. Recuperarea autorizată cere un mediu de pornire independent, bonuri concordante pentru System, Data, Preboot, Cryptex, colecțiile kernel și AOT, precum și o copie de siguranță verificată. Opriți-vă dacă ținta este ambiguă. Inversarea surselor nu recuperează un Mac.

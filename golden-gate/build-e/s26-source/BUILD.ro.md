# MacBookPro9,1 S26 · Cum verifici și construiești sursele

[S26](README.ro.md) · [English / Română](BUILD.md) · [Istoric](HISTORY.ro.md) · [Toate intervențiile](PATCHES.ro.md)

Folosește o clonă completă, cu legături simbolice păstrate, Git și Python 3.10 sau mai nou. Pornește din rădăcina proiectului. Verificarea nu cere drepturi de administrator, acces la dispozitive sau modificări în EFI. Pentru compilare ai nevoie de un Mac și de uneltele Apple obținute legal.

## 1. Verifică fișierele publice

```bash
D=golden-gate/build-e/s26-source
python3 -I -B "$D/verify.py"
```

Rezultatul așteptat este 69 de înregistrări, 68 de identificatori și 55 / 11 / 3 pe straturi. [Verificatorul](verify.py) recalculează SHA-256 și identitatea Git a referințelor. Verifică separat descrierile bilingve, ordinea patch-urilor, cele zece intervale S5 și bonul public de citire. O diferență oprește verificarea.

## 2. Reconstruiește sursa L18

Pregătește [dependența originală](../../../tools/upstream/README.md) cât timp ai acces la internet. Dacă ai exportul verificat, folosește direct calea lui. Pentru compilare, alege un director temporar nou, în afara clonei, cu o **cale absolută fără spații**. Makefile-ul original transmite `-ffile-prefix-map=$(CURDIR)=.` fără ghilimele. Un spațiu în cale ar împărți opțiunea în mai multe argumente.

```bash
python3 tools/upstream/prepare.py hao-runtime-e0422273
python3 tools/upstream/prepare.py --check hao-runtime-e0422273
W=$(mktemp -d /tmp/gg-l18.XXXXXXXX) || exit 1
python3 -I -B "$D/verify.py" --source .upstream-cache/hao-runtime-e0422273 --out "$W/L18"
```

Fără opțiunea `--out`, reconstrucția are loc numai în memorie. [REPLAY.json](REPLAY.json) fixează toate cele 37 de intrări și fiecare arbore rezultat. Ordinea este 01–21, 26–29, 31–37, 38 r5, 30 r1, 40, 41, 42. Păstrează 34 r1. Exclude 34 r3, 38 r4 și 39. Nu sorta numele fișierelor.

| Etapă | SHA-256 |
|---|---|
| L17 | `b7500a0ab5fc02b26ba3263ebdec1cbb26296537bb3a617d2367a527bde47257` |
| L17 + 40 | `7c7414f3b232fb52cb6bddefbc9468ccde44667dfae2459e022499a738b82d23` |
| L17 + 40 + 41 | `2e97fa2d15d8a933b4fd93f7595199df55777a2505bafbeba938b977e029f0d6` |
| L18 | `2ee279e04df434e6f2c441f78bfa8c651934d69bff01d03684dcd0199e2d9314` |

Arborele final are 1.094 fișiere. Verificarea independentă a refăcut toate cele 353 de secțiuni de diferențe și a comparat rezultatul octet cu octet cu exportul L18. [Generatorii](runtime/) documentează ultimele trei schimbări. Nu îi rula din nou pe sursa deja reconstruită.

## 3. Compilează biblioteca într-un director separat

Mediul raportat pe MacBook a folosit GoldenGate-XCRUN-R1. Inventarul ulterior identifică Apple clang 21.0.0 (clang-2100.4.1.1), CLT 27.2 și SDK 27.2. Jurnalul original nu tipărește versiunea compilatorului. Comanda de mai jos folosește uneltele locale selectate. Compară versiunile înainte de construire.

```bash
xcrun clang --version
xcrun --sdk macosx --show-sdk-version
xcrun ld -v 2>&1 | head -n 3
mkdir "$W/priv" || exit 1
(cd "$W/L18" && make -j6 CC="$(xcrun --find clang)" B=build HAO_LIBDIR="$W/priv" build/libhao.dylib) || exit 1
shasum -a 256 "$W/L18/build/libhao.dylib"
file "$W/L18/build/libhao.dylib"
```

Două compilări raportate pe MacBook au produs același fișier de 4.898.592 B. Verifică [rezultatul](evidence/L18-calificare.txt) și [procedura istorică](history/L18/corp-L18.sh.txt). Două alarme inițiale, despre avertismente și numele etichetelor, au fost reevaluate în calificare. Pe Mac Pro, compilatorul 2100.1.1.101 și ld-1267 nu au putut lega SDK-ul 27.2 din cauza arhitecturii arm64e.x1. Un nou binar necesită verificări proprii.

SHA-256 · `f1c5dadbdf9c7b7e6e52b4eccfc152a6d04f806daf03f6d899312985fc881457`

## 4. Verifică adaptorul FaceTime și cache-ul S5

Testul de sintaxă reutilizează antetul deja publicat. Următoarele comenzi lucrează numai în directorul temporar. Ultimul pas construiește o bibliotecă de probă pentru x86_64.

```bash
mkdir "$W/avc" || exit 1
cp "$D"/cryptex/src/* "$W/avc/"
cp golden-gate/build-e/s3-k1g-source/sources/etapa2/adapter-s3/live_libsystem.h "$W/avc/"
(cd "$W/avc" && xcrun clang -arch x86_64 -mmacosx-version-min=13.0 -O2 -fsyntax-only gg_avc_groupguard_cache.c gg_s5_test.c)
(cd "$W/avc" && xcrun clang -arch x86_64 -mmacosx-version-min=13.0 -O2 -Wall -Wextra -Werror -fvisibility=hidden -dynamiclib -install_name /usr/lib/hao/libGGAVCGuard.dylib -Wl,-not_for_dyld_shared_cache -Wl,-reproducible gg_avc_groupguard_cache.c -lobjc -o libGGAVCGuard.dylib)
```

Auditul a verificat sintaxa sursei r4 și a testului cu SDK 26.5. [Testul diferențial](cryptex/src/gg_s5_test.sh) necesită varianta r3 de comparație și Python 3.14 la calea indicată în script. Biblioteca rezultată este destinată cache-ului. Nu o copia în System.

Producătorul folosește intrări Apple autorizate, adaptorul S4, [R7R4](../../core2/archive/source-review/R4-closure-r2/06-Cryptex/R7R4_producer-TREE.txt), [S3](../s3-k1g-source/build-contracts/etapa2/tools/gg_s3r2_make.py), [S5](cryptex/unelte/gg_s5_make.py), [R5B](../r6e-source/export/tools/r5b/gg_r5b_pack.py) și [jurnalul dyld](../s11-source/src/gg_dsc_uuidtext.py). Ordinea și argumentele apar în [constructorul de referință](history/S5/GG-S5-Construire.command.txt). Verifică [editările](cryptex/unelte/gg_s5_edits.py) și [citirea](cryptex/unelte/gg_s5_readback.py) față de [bonul public](evidence/S5.json). Pachetul nu conține familia S4 de comparație, lista originală PINI.txt, toate intrările gazdei sau imagini Apple. Reproducerea integrală a imaginii S5 rămâne neconfirmată.

## 5. Integrare, probe și revenire

Consultă [registrul](PATCHES.ro.md) înainte de selectarea componentelor. Identitatea r5k, K1q și celelalte componente grafice au propriile instrucțiuni. Fișierele AOT se regenerează pe țintă. Cu propriul manifest în formatul S26, opțiunea `--aot-manifest CALE` verifică perechile și amprentele din listă. Nu citește fișierele cache.

Ordinea probelor istorice este [pregătire](history/S26/GG-S26-Pregatire.command.txt), [tranzacție](history/S26/GG-S26-motor.sh.txt), [după pornire](history/S26/GG-S26-Dupa.command.txt) și [închidere](history/S26/GG-Inchidere-S26.command.txt). Fișierele din history sunt referințe. Am eliminat identificatorii locali și am oprit executarea comenzilor de sistem. Nu rula procedurile pe calculatorul tău.

Reconstrucția de mai sus nu instalează nimic. Pentru o probă viitoare, păstrează o copie recuperabilă a sistemului, datelor, Preboot, Recovery și Cryptex. [Revenirea](history/S26/GG-S26-Revenire.sh.txt) raportată pentru acest Mac păstrează Cryptex S5 și restabilește L17 împreună cu setul AOT anterior. Nu a fost demonstrată prin repornire. Traseul spre S25 nu mai este disponibil după retragerea S4. Niciun rezultat de aici nu califică instalarea de la zero, USB sau actualizarea fizică.

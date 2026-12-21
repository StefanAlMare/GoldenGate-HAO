# MacBookPro9,1 · Cele 69 de intervenții și fișierele lor

[English / Română](PATCHES.md) · [S26](README.ro.md) · [JSON](REGISTRY.json) · [SHA-256](SOURCES.json) · [L18](REPLAY.json)

Numerele păstrează ordinea tabelului original. Deschide numele fișierului pentru sursă și ghidul pentru instrucțiuni. O referință de componentă identifică implementarea publicată sau componenta din care provine. Reproducerea exactă a fost verificată pentru arborele sursă L18.

Patch-ul 40 extinde poziția 62, iar 41 actualizează poziția 42. Marcajul 42 de diagnostic rămâne în lanțul de compilare, în afara celor 69. G5 și G6 au poziții distincte. La pozițiile 20, 44 și 48, revizia din registrul istoric diferă de cea calificată în [manifestul S8](../s8-source/MBP91/registry-current/GG-MANIFEST-MBP91-R1.json).

<a name="p01"></a>

### 01 · Pornirea utilitarelor Xcode

**HAO · libhao** · `GG-CORE-XCRUN-MAIN` · r1  
Permite lansarea uneltelor Xcode prin xcrun pe Intel.

Sursă L18 reprodusă — [01-XCRUN-MAIN+DYLD-IMAGE-VERSIONS.diff](../../../golden-gate/build-e/r6e-source/export/libhao/serie-R3/01-XCRUN-MAIN+DYLD-IMAGE-VERSIONS.diff) · [Ghid](BUILD.ro.md) · [Dovezi](REPLAY.json)

<a name="p02"></a>

### 02 · Versiunile bibliotecilor

**HAO · libhao** · `GG-CORE-DYLD-IMAGE-VERSIONS` · r2  
Oferă aplicațiilor versiunile bibliotecilor încărcate de dyld.

Sursă L18 reprodusă — [01-XCRUN-MAIN+DYLD-IMAGE-VERSIONS.diff](../../../golden-gate/build-e/r6e-source/export/libhao/serie-R3/01-XCRUN-MAIN+DYLD-IMAGE-VERSIONS.diff) · [Ghid](BUILD.ro.md) · [Dovezi](REPLAY.json)

<a name="p03"></a>

### 03 · Variabilele de mediu DYLD

**HAO · libhao** · `GG-CORE-ROUTED-DYLD` · r2  
Aplică proceselor traduse aceleași reguli DYLD pe care le folosesc uneltele native de compilare.

Sursă L18 reprodusă — [02-MODA-R1R2-ROUTED-DYLD.patch](../../../golden-gate/build-e/r6e-source/export/libhao/serie-R3/02-MODA-R1R2-ROUTED-DYLD.patch) · [Ghid](BUILD.ro.md) · [Dovezi](REPLAY.json)

<a name="p04"></a>

### 04 · Meniul Partajează

**HAO · libhao** · `GG-CORE-AGGSPI-ORDER` · r1  
Corectează ordinea argumentelor pentru ca meniul contextual să afișeze opțiunile de partajare.

Sursă L18 reprodusă — [03-AGGSPI-ORDER-r1.patch](../../../golden-gate/build-e/r6e-source/export/libhao/serie-R3/03-AGGSPI-ORDER-r1.patch) · [Ghid](BUILD.ro.md) · [Dovezi](REPLAY.json)

<a name="p05"></a>

### 05 · Clase opționale absente

**HAO · libhao** · `GG-CORE-UNRESOLVED-DATA` · r1  
Tratează clasele indisponibile pe Intel ca valori nule, inclusiv la descărcările în fundal.

Sursă L18 reprodusă — [04-UNRESOLVED-DATA-r1.patch](../../../golden-gate/build-e/r6e-source/export/libhao/serie-R3/04-UNRESOLVED-DATA-r1.patch) · [Ghid](BUILD.ro.md) · [Dovezi](REPLAY.json)

<a name="p06"></a>

### 06 · Lansarea programelor ARM

**HAO · libhao** · `GG-CORE-SPAWN-ARMPREF` · r1  
Trimite cererile de pornire ARM către HAO pentru programe precum Python și instrumentele de diagnostic.

Sursă L18 reprodusă — [05-SPAWN-ARMPREF-r1.patch](../../../golden-gate/build-e/r6e-source/export/libhao/serie-R3/05-SPAWN-ARMPREF-r1.patch) · [Ghid](BUILD.ro.md) · [Dovezi](REPLAY.json)

<a name="p07"></a>

### 07 · Camera în FaceTime și Photo Booth

**HAO · intrare Metal** · `GG-WS-CA-DISPLAY-GUARD` · r2  
Protejează WindowServer la pornirea camerei, astfel încât imaginea de pe ecran să rămână stabilă.

Referință de componentă — [ws_display_guard.c](../../../golden-gate/build-e/r3-source/export/R3-active/06-gfx-metal-abi-ingress/WSG-r2/source/ws_display_guard.c) · [Ghid](../r3-source/BUILD.ro.md) · [Dovezi](SOURCES.json)

<a name="p08"></a>

### 08 · Arhive Metal pentru alte plăci grafice

**Cryptex · adaptor Metal în cache-ul dyld** · `GG-LEGACY-METAL-ARCHIVE-GUARD` · G5-adapter-r1  
Permite Dock și Safari să refuze o arhivă precompilată pentru altă placă fără să se închidă.

Referință de componentă — [archive_guard.h](../../../golden-gate/build-e/r6e-source/export/adapter/S2-calificat/archive_guard.h) · [Ghid](../s4-source/BUILD.ro.md) · [Dovezi](SOURCES.json)

<a name="p09"></a>

### 09 · Centru de control

**HAO · definiții pe volumul Data** · `GG-CORE-IF-SWIFTUI-CC` · r1  
Adaugă descrierile necesare pentru glisoare și tastele funcționale.

Referință de componentă — [0ce597f8a4db3f90a7248147a168bd48](../../../golden-gate/build-e/r3-source/export/R3-active/02-swift-if/units/0ce597f8a4db3f90a7248147a168bd48) · [Ghid](../r3-source/BUILD.ro.md) · [Dovezi](SOURCES.json)

<a name="p10"></a>

### 10 · Pornirea aplicației Vremea

**HAO · definiții pe volumul Data** · `GG-CORE-IF-WEATHERKIT-STACKPACK` · r1  
Descrie formatul datelor WeatherKit de care aplicația are nevoie la pornire.

Referință de componentă — [GoldenGate-D-WeatherKit.py](../../../golden-gate/build-e/r3-source/export/R3-active/02-swift-if/weatherkit/GoldenGate-D-WeatherKit.py) · [Ghid](../r3-source/BUILD.ro.md) · [Dovezi](SOURCES.json)

<a name="p11"></a>

### 11 · Orientarea interfeței

**HAO · definiții pe volumul Data** · `GG-UI-RTL-NARROWRET` · r1  
Corectează direcția glisoarelor și poziția pictogramelor din bara de meniu.

Referință de componentă — [mkunit.py](../../../golden-gate/build-e/s3-k1g-source/sources/orient-r2/sursa/mkunit.py) · [Ghid](../s3-k1g-source/BUILD.ro.md) · [Dovezi](SOURCES.json)

<a name="p12"></a>

### 12 · Rezultate asincrone în Swift

**HAO · libhao** · `GG-CORE-GENRES-BARE` · r1  
Convertește rezultatele generice folosite de AirDrop și de serviciul de partajare.

Sursă L18 reprodusă — [06-GENRES-BARE-r1.patch](../../../golden-gate/build-e/r6e-source/export/libhao/instalat/06-GENRES-BARE-r1.patch) · [Ghid](BUILD.ro.md) · [Dovezi](REPLAY.json)

<a name="p13"></a>

### 13 · Erori Swift fără valoare

**HAO · libhao** · `GG-CORE-ERRBOX-XI` · r1  
Păstrează valoarea nulă între ARM și Intel când AirDrop verifică dacă a apărut o eroare.

Sursă L18 reprodusă — [08-ERRBOX-XI-r1.patch](../../../golden-gate/build-e/r6e-source/export/libhao/ramura-airdrop/08-ERRBOX-XI-r1.patch) · [Ghid](BUILD.ro.md) · [Dovezi](REPLAY.json)

<a name="p14"></a>

### 14 · Definiții de interfață pentru Dock

**HAO · definiții pe volumul Data** · `GG-I01-HAO-DEFINITIONS` · r4  
Leagă interfețele Dock și SkyLight de definițiile pregătite pentru această versiune de macOS.

Referință de componentă — [replay_orient.py](../../../golden-gate/source-closure/recovery-20261210/orient-replay/replay_orient.py) · [Ghid](../r4-source/BUILD.ro.md) · [Dovezi](SOURCES.json)

<a name="p15"></a>

### 15 · Intrarea apelurilor Metal

**HAO · intrare Metal** · `GG-METAL-ABI-INGRESS` · Scheduler-HAO  
Adaptează cererile grafice ale aplicațiilor traduse pentru driverele Intel HD 4000 și NVIDIA GT 650M.

Referință de componentă — [gate4.c](../../../golden-gate/build-e/r3-source/export/R3-active/06-gfx-metal-abi-ingress/Scheduler-HAO-src/source/gate4.c) · [Ghid](../r3-source/BUILD.ro.md) · [Dovezi](SOURCES.json)

<a name="p16"></a>

### 16 · Fundalul animat din Vremea

**HAO · modul grafic K1** · `GG-LEGACY-METAL-WEATHER` · r2  
Pregătește texturile și efectele meteo pentru cele două plăci grafice ale MacBook-ului.

Referință de componentă — [WeatherRamp.m](../../../golden-gate/build-e/r3-source/export/R3-active/04-gfx-kepler-weather/K1e-active-src/WeatherRamp.m) · [Ghid](../r3-source/BUILD.ro.md) · [Dovezi](SOURCES.json)

<a name="p17"></a>

### 17 · Crearea texturilor

**HAO · modul grafic K1** · `GG-LEGACY-METAL-TEXGUARD` · r1  
Adaptează cererile pentru texturi pe care driverele vechi nu le pot crea în forma solicitată.

Referință de componentă — [TexGuard.m](../../../golden-gate/build-e/r4-source/source/graphics/K1f-tg/TexGuard.m) · [Ghid](../r4-source/BUILD.ro.md) · [Dovezi](SOURCES.json)

<a name="p18"></a>

### 18 · Driverele OpenGL și OpenCL

**Cryptex · adaptor Metal în cache-ul dyld** · `GG-LEGACY-GL-TSD-PIN` · r5  
Împiedică apelarea funcțiilor de curățare ale driverului grafic după ce acesta a fost scos din memorie.

Identificatorul este istoric. În r5, [libSystem.B](../s3-k1g-source/generators/etapa2/tools/gg_s3_exports.py) redirecționează apelurile `pthread_key_create` și `pthread_key_delete` către adaptor. Acesta urmărește cheile de date specifice firelor de execuție și le elimină la descărcarea driverului.

Referință de componentă — [gl_tsd_pin.h](../../../golden-gate/build-e/s3-k1g-source/sources/etapa2/adapter-s3/gl_tsd_pin.h) · [Ghid](../s4-source/BUILD.ro.md) · [Dovezi](SOURCES.json)

<a name="p19"></a>

### 19 · Adâncime și șablon grafic

**HAO · modul grafic K1** · `GG-LEGACY-METAL-DSGUARD` · r3  
Combină două formate de randare pentru ca placa să poată desena harta din Vremea.

Referință de componentă — [DSGuard.m](../../../golden-gate/build-e/s3-k1g-source/sources/vreme-r3-cpuguard/CPUGUARD/K1f-ds4/DSGuard.m) · [Ghid](../s3-k1g-source/BUILD.ro.md) · [Dovezi](SOURCES.json)

<a name="p20"></a>

### 20 · Accesul procesorului la texturi

**HAO · modul grafic K1** · `GG-LEGACY-METAL-CPUGUARD` · registru istoric r1 · revizie calificată r2<br/>
Folosește placa grafică pentru citire și scriere când procesorul nu poate accesa direct textura.

Referință de componentă — [CpuGuard.m](../../../golden-gate/build-e/s8-source/RECONSTRUIRE/golden/GG-VREME-R5/K1h/CpuGuard.m) · [Compilare K1h](../s8-source/RECONSTRUIRE/10-construire/kepler-K1h/GG-VREME-R5-K1h.command) · [Ghid K1q](../s19-source/BUILD.ro.md) · [Dovezi](SOURCES.json)

<a name="p21"></a>

### 21 · Căutarea Spotlight

**Cryptex S5 · cache dyld** · `GG-HAO-X86-OBJC-GAP` · r0  
Permite absența unei valori Objective-C din versiunea Intel și evită repornirile repetate ale serviciului.

Sursă și bon S5 — [gg_s5_edits.py](cryptex/unelte/gg_s5_edits.py) · [gg_s5_readback.py](cryptex/unelte/gg_s5_readback.py) · [S5.json](evidence/S5.json) · [Ghid](BUILD.ro.md) · [Dovezi](evidence/S5.json)

<a name="p22"></a>

### 22 · Sincronizarea memoriei grafice

**HAO · K1 și intrare Metal** · `GG-LEGACY-METAL-BUFCOH` · r1  
Menține aceleași date în memoria procesorului și în cea a plăcii grafice dedicate.

Referință de componentă — [BufCoherence.m](../../../golden-gate/build-e/r4-source/source/graphics/K1f-bc/BufCoherence.m) · [Ghid](../r4-source/BUILD.ro.md) · [Dovezi](SOURCES.json)

<a name="p23"></a>

### 23 · Accelerarea NVIDIA în aplicațiile traduse

**HAO · identitate și K1** · `GG-KEPLER-ACTIVATION` · r1  
Permite proceselor care rulează prin HAO să folosească Metal pe GT 650M.

Referință de componentă — [gg_kepler_activation.h](../../../golden-gate/build-e/r3-source/export/R3-active/01-libhao_identity/kepler-activation-K1/source/gg_kepler_activation.h) · [Ghid](../r3-source/BUILD.ro.md) · [Dovezi](SOURCES.json)

<a name="p24"></a>

### 24 · Adaptarea funcțiilor Metal

**HAO · conversie Metal** · `GG-GFX-FB-LOWERER` · r1  
Transformă operațiile Metal recente în operații pe care le înțeleg driverele vechi.

Referință de componentă — [rebuild_lowerer.py](../../../golden-gate/source-closure/recovery-20261211-mbp91-r1-delta/lowerer/rebuild_lowerer.py) · [Ghid](../s19-source/BUILD.ro.md) · [Dovezi](SOURCES.json)

<a name="p25"></a>

### 25 · Aplicații Xcode disponibile numai pentru ARM

**Data · aplicații Xcode** · `GG-HAO-ARM64-LS-SLICE` · r2  
Adaugă o componentă de lansare Intel pentru ca Finder să poată deschide aplicațiile vizate.

Referință de componentă — [GG-HAO-ARM64-LS-SLICE-R2.command](../../../golden-gate/build-e/r6e-source/export/scripts/xcode/GG-HAO-ARM64-LS-SLICE-R2.command) · [Ghid](../r6e-source/BUILD.ro.md) · [Dovezi](SOURCES.json)

<a name="p26"></a>

### 26 · Montarea FAT32 și exFAT

**Data · configurare de montare** · `GG-DATA-FAT-KEXT-MOUNT` · r1  
Selectează driverul de sistem compatibil pentru stickuri și partiții FAT și exFAT.

Referință de componentă — [GG-FSKIT-F-R1.command.txt](../../../golden-gate/build-e/r4-source/historical/scripts/GG-FSKIT-F-R1.command.txt) · [Ghid](../r4-source/BUILD.ro.md) · [Dovezi](SOURCES.json)

<a name="p27"></a>

### 27 · Volume NTFS și BOOTCAMP

**Data · serviciul NTFS și ntfs-3g** · `GG-DATA-NTFS-DA-GUARD` · r1  
Folosește ntfs-3g și păstrează accesul doar pentru citire când Windows a lăsat date în cache.

Referință de componentă — [ggntfs_util.c](../../../golden-gate/build-e/r6e-source/export/data/ntfs-guard-r3/ggntfs_util.c) · [Ghid](../r6e-source/BUILD.ro.md) · [Dovezi](SOURCES.json)

<a name="p28"></a>

### 28 · Metal în programele Intel native

**Cryptex · adaptor Metal în cache-ul dyld** · `GG-METAL-ABI-NATIVE-EXPORTS` · r1  
Expune funcțiile prin care Safari și alte aplicații Intel detectează plăcile grafice.

Referință de componentă — [gg_iss042_exports.py](../../../golden-gate/build-e/r6e-source/export/tools/iss042/gg_iss042_exports.py) · [Ghid](../s4-source/BUILD.ro.md) · [Dovezi](SOURCES.json)

<a name="p29"></a>

### 29 · NVIDIA în procesele native

**Cryptex · adaptor Metal în cache-ul dyld** · `GG-KEPLER-NATIVE-ADMIT` · r1  
Permite Safari și serviciilor de autentificare să folosească GT 650M direct.

Referință de componentă — [kepler_native_admit.h](../../../golden-gate/build-e/r6e-source/export/adapter/R6C-instalat/kepler_native_admit.h) · [Ghid](../s4-source/BUILD.ro.md) · [Dovezi](SOURCES.json)

<a name="p30"></a>

### 30 · Jurnalul importurilor opționale

**HAO · libhao** · `GG-CORE-STUB-BINDER-QUIET` · r1  
Elimină mesajele repetitive despre simboluri care pot lipsi prin proiectare.

Sursă L18 reprodusă — [07-STUB-BINDER-QUIET-r1.patch](../../../golden-gate/build-e/r6e-source/export/libhao/candidati/07-STUB-BINDER-QUIET-r1.patch) · [Ghid](BUILD.ro.md) · [Dovezi](REPLAY.json)

<a name="p31"></a>

### 31 · Șiruri și vectori C++

**HAO · libhao** · `GG-CORE-CXXSTR-VEC` · r1  
Convertește șirurile și vectorii când aplicațiile ARM apelează biblioteci Intel.

Sursă L18 reprodusă — [08-CXXSTR-VEC-r1.patch](../../../golden-gate/build-e/r6e-source/export/libhao/ramura-usdz/08-CXXSTR-VEC-r1.patch) · [Ghid](BUILD.ro.md) · [Dovezi](REPLAY.json)

<a name="p32"></a>

### 32 · Identitatea tipurilor C++

**HAO · libhao** · `GG-CORE-CXX-TYPEINFO` · r1  
Permite excepțiilor și conversiilor dinamice să recunoască același tip în biblioteci diferite.

Sursă L18 reprodusă — [09-CXX-TYPEINFO-r1.patch](../../../golden-gate/build-e/r6e-source/export/libhao/ramura-usdz/09-CXX-TYPEINFO-r1.patch) · [Ghid](BUILD.ro.md) · [Dovezi](REPLAY.json)

<a name="p33"></a>

### 33 · Structuri Swift la pornire

**HAO · libhao** · `GG-CORE-SWIFT-LAYOUT-STATE` · r1  
Corectează inițializarea tipurilor Swift pentru a evita blocarea aplicației.

Sursă L18 reprodusă — [11-SWIFT-LAYOUT-STATE-r1.patch](../../../golden-gate/build-e/r6e-source/export/libhao/ramura-usdz/11-SWIFT-LAYOUT-STATE-r1.patch) · [Ghid](BUILD.ro.md) · [Dovezi](REPLAY.json)

<a name="p34"></a>

### 34 · Previzualizarea modelelor 3D

**HAO · libhao** · `GG-CORE-USD-GUEST` · r4  
Ține componentele OpenUSD în același mediu HAO. Unele fișiere USDZ rămân incompatibile.

Sursă L18 reprodusă — [10-USD-GUEST-r4.patch](../../../golden-gate/build-e/r6e-source/export/libhao/ramura-usdz/10-USD-GUEST-r4.patch) · [Ghid](BUILD.ro.md) · [Dovezi](REPLAY.json)

<a name="p35"></a>

### 35 · Citirea claselor Objective-C

**HAO · libhao** · `GG-CORE-OBJC-DATA-MASK` · r1  
Folosește masca de adrese stabilită de mediul de execuție pentru datele claselor.

Sursă L18 reprodusă — [12-OBJC-DATA-MASK-r1.patch](../../../golden-gate/build-e/r6e-source/export/libhao/ramura-usdz/12-OBJC-DATA-MASK-r1.patch) · [Ghid](BUILD.ro.md) · [Dovezi](REPLAY.json)

<a name="p36"></a>

### 36 · Notificări la încărcarea bibliotecilor

**HAO · libhao** · `GG-CORE-DYLD-IMAGE-NOTIFY` · r1  
Anunță o singură dată încărcarea fiecărei biblioteci ARM urmărite prin dyld.

Sursă L18 reprodusă — [13-DYLD-IMAGE-NOTIFY-r1.patch](../../../golden-gate/build-e/r6e-source/export/libhao/ramura-usdz/13-DYLD-IMAGE-NOTIFY-r1.patch) · [Ghid](BUILD.ro.md) · [Dovezi](REPLAY.json)

<a name="p37"></a>

### 37 · Ordinea claselor Objective-C

**HAO · libhao** · `GG-CORE-OBJC-BATCH-PREPARE` · r1  
Pregătește clasele dintr-un grup de biblioteci în ordinea așteptată de macOS.

Sursă L18 reprodusă — [14-OBJC-BATCH-PREPARE-r1.patch](../../../golden-gate/build-e/r6e-source/export/libhao/ramura-usdz/14-OBJC-BATCH-PREPARE-r1.patch) · [Ghid](BUILD.ro.md) · [Dovezi](REPLAY.json)

<a name="p38"></a>

### 38 · Variabile proprii fiecărui fir

**HAO · libhao** · `GG-CORE-DSC-TLV-TEMPLATE` · r2  
Inițializează pentru fiecare fir de execuție datele locale ale bibliotecilor ARM.

Sursă L18 reprodusă — [15-DSC-TLV-TEMPLATE-r2.patch](../../../golden-gate/build-e/s3-k1g-source/patches/etapa2/libhao/15-DSC-TLV-TEMPLATE-r2.patch) · [Ghid](BUILD.ro.md) · [Dovezi](REPLAY.json)

<a name="p39"></a>

### 39 · Încărcarea dinamică a bibliotecilor

**HAO · libhao** · `GG-CORE-GUEST-DLOPEN-PLACEMENT` · r2  
Așază bibliotecile cerute de codul ARM în poziția așteptată de dyld.

Sursă L18 reprodusă — [16-GUEST-DLOPEN-PLACEMENT-r2.patch](../../../golden-gate/build-e/s3-k1g-source/patches/etapa2/libhao/16-GUEST-DLOPEN-PLACEMENT-r2.patch) · [Ghid](BUILD.ro.md) · [Dovezi](REPLAY.json)

<a name="p40"></a>

### 40 · Căutarea simbolurilor

**HAO · libhao** · `GG-CORE-GUEST-DLSYM-DEPENDENTS` · r1  
Extinde căutarea în bibliotecile de care depinde aplicația, în ordinea folosită de dyld.

Sursă L18 reprodusă — [18-GUEST-DLSYM-DEPENDENTS-r1.patch](../../../golden-gate/build-e/s3-k1g-source/patches/etapa2/libhao/18-GUEST-DLSYM-DEPENDENTS-r1.patch) · [Ghid](BUILD.ro.md) · [Dovezi](REPLAY.json)

<a name="p41"></a>

### 41 · Citirea instrucțiunilor ARM

**HAO · libhao** · `GG-CORE-DSC-A64-PAC-DECODE` · r1  
Recunoaște instrucțiunile de autentificare a pointerilor la procesarea selectorilor din cache.

Sursă L18 reprodusă — [19-DSC-A64-PAC-DECODE-r1.patch](../../../golden-gate/build-e/s3-k1g-source/patches/etapa2/libhao/19-DSC-A64-PAC-DECODE-r1.patch) · [Ghid](BUILD.ro.md) · [Dovezi](REPLAY.json)

<a name="p42"></a>

### 42 · Selectori Objective-C între ARM și Intel

**HAO · libhao** · `GG-CORE-OBJC-SEL-BOUNDARY` · r2  
Traduce numai argumentele de tip selector. Astfel, logd_reporter își păstrează valorile numerice.

Sursă L18 reprodusă — [41-GG-HAO-SEL-BOUNDARY-TYPED-r1.patch](runtime/41-GG-HAO-SEL-BOUNDARY-TYPED-r1.patch) · [20-OBJC-SEL-BOUNDARY-r1.patch](../../../golden-gate/build-e/s3-k1g-source/patches/etapa2/libhao/20-OBJC-SEL-BOUNDARY-r1.patch) · [Ghid](BUILD.ro.md) · [Dovezi](REPLAY.json)

<a name="p43"></a>

### 43 · Metode Objective-C fără tipuri declarate

**HAO · libhao** · `GG-CORE-OBJC-IMP-EMPTY-TYPES` · r1  
Preia tipurile metodei existente atunci când o aplicație adaugă o metodă fără descriere.

Sursă L18 reprodusă — [21-OBJC-IMP-EMPTY-TYPES-r1.patch](../../../golden-gate/build-e/s3-k1g-source/patches/etapa2/libhao/21-OBJC-IMP-EMPTY-TYPES-r1.patch) · [Ghid](BUILD.ro.md) · [Dovezi](REPLAY.json)

<a name="p44"></a>

### 44 · Compilatorul Metal

**Cryptex · adaptor Metal în cache-ul dyld** · `GG-METAL-COMPILER-GUARD` · registru istoric r1 · revizie calificată r1c<br/>
Permite aplicației să primească o eroare de compilare și să continue să ruleze.

Referință de componentă — [compiler_guard.h](../../../golden-gate/build-e/s4-source/sources/etapa2/adapter-s4/compiler_guard.h) · [Ghid](../s4-source/BUILD.ro.md) · [Dovezi](SOURCES.json)

<a name="p45"></a>

### 45 · Serviciile de sistem ale adaptorului

**Cryptex · adaptor Metal în cache-ul dyld** · `GG-LIVE-LIBSYSTEM` · r2  
Folosește firele și datele inițializate de procesul care a încărcat adaptorul grafic.

Referință de componentă — [live_libsystem.h](../../../golden-gate/build-e/s3-k1g-source/sources/etapa2/adapter-s3/live_libsystem.h) · [Ghid](../s4-source/BUILD.ro.md) · [Dovezi](SOURCES.json)

<a name="p46"></a>

### 46 · Mesajele adaptorului Metal

**Cryptex · adaptor Metal în cache-ul dyld** · `GG-METAL-ABI-DIAG-QUIET` · r1  
Trimite diagnosticul în jurnal și lasă liberă ieșirea programelor din Terminal.

Referință de componentă — [diag.h](../../../golden-gate/build-e/s3-k1g-source/sources/etapa2/adapter-s3/diag.h) · [Ghid](../s4-source/BUILD.ro.md) · [Dovezi](SOURCES.json)

<a name="p47"></a>

### 47 · Vizualizări de textură

**HAO · modul grafic K1** · `GG-LEGACY-METAL-TEXVIEW` · r1  
Adaptează varianta cu cinci argumente pentru plăcile grafice mai vechi.

Referință de componentă — [WeatherRamp.m](../../../golden-gate/build-e/s3-k1g-source/sources/vreme-r4-k1g/K1g/WeatherRamp.m) · [Ghid](../s19-source/BUILD.ro.md) · [Dovezi](SOURCES.json)

<a name="p48"></a>

### 48 · Texturi comprimate ASTC

**HAO · modul grafic K1** · `GG-LEGACY-METAL-ASTC` · registru istoric r2 · revizie calificată r3<br/>
Decomprimă texturile ASTC pentru plăcile care nu acceptă formatul direct.

Referință de componentă — [WeatherASTC.m](../../../golden-gate/build-e/s8-source/RECONSTRUIRE/golden/GG-VREME-R5/K1h/WeatherASTC.m) · [Ghid](../s19-source/BUILD.ro.md) · [Dovezi](SOURCES.json)

<a name="p49"></a>

### 49 · Meniurile Finder

**HAO · modul grafic K1** · `GG-HAO-MENUGUARD` · r3  
Închide un meniu rămas fără fereastră, astfel încât Finder să poată primi din nou comenzi.

Referință de componentă — [MenuGuard.m](../../../golden-gate/build-e/s19-source/sources/03-K1q-garda-meniuri-r3/src/MenuGuard.m) · [Ghid](../s19-source/BUILD.ro.md) · [Dovezi](SOURCES.json)

<a name="p50"></a>

### 50 · Coordonate grafice pe NVIDIA

**HAO · modul grafic K1** · `GG-KEPLER-AIR-I16` · r1  
Adaptează programele grafice care folosesc coordonate de 16 biți pentru GT 650M.

Referință de componentă — [AirI16.mm](../../../golden-gate/build-e/s10-source/src/AirI16.mm) · [Ghid](../s10-source/BUILD.ro.md) · [Dovezi](SOURCES.json)

<a name="p51"></a>

### 51 · Argumente transmise prin stivă

**HAO · libhao** · `GG-HAO-STACKWORDS-L1` · r1  
Transferă între ARM și Intel argumentele care nu încap în registrele procesorului.

Sursă L18 reprodusă — [26-HAO-STACKWORDS-L1-r1.patch](../../../golden-gate/build-e/s8-source/MBP91/patches/libhao/26-HAO-STACKWORDS-L1-r1.patch) · [Ghid](BUILD.ro.md) · [Dovezi](REPLAY.json)

<a name="p52"></a>

### 52 · Stiva firului principal

**HAO · libhao** · `GG-HAO-MAINSTACK-KEEP` · r1  
Păstrează stiva pentru programele care continuă după funcția principală, precum log stream.

Sursă L18 reprodusă — [27-HAO-MAINSTACK-KEEP-r1.patch](../../../golden-gate/build-e/s10-source/candidate-s11/27-HAO-MAINSTACK-KEEP-r1.patch) · [Ghid](BUILD.ro.md) · [Dovezi](REPLAY.json)

<a name="p53"></a>

### 53 · Servicii din sesiunea utilizatorului

**HAO · libhao** · `GG-HAO-XPC-USERSESSION` · r2  
Permite proceselor de sistem să găsească serviciile AirDrop și Rapport ale utilizatorului conectat.

Sursă L18 reprodusă — [28-HAO-XPC-USERSESSION-r2.patch](../../../golden-gate/build-e/s11-source/src/28-HAO-XPC-USERSESSION-r2.patch) · [Ghid](BUILD.ro.md) · [Dovezi](REPLAY.json)

<a name="p54"></a>

### 54 · Actori distribuiți în Swift

**HAO · libhao** · `GG-HAO-SWIFT-ACFUNCS` · r1  
Expune funcțiile Swift folosite la asocierea dispozitivelor și la transferurile AirDrop.

Sursă L18 reprodusă — [29-HAO-SWIFT-ACFUNCS-r1.patch](../../../golden-gate/build-e/s14-source/C-L10-S12/sursa-L10/29-HAO-SWIFT-ACFUNCS-r1.patch) · [Ghid](BUILD.ro.md) · [Dovezi](REPLAY.json)

<a name="p55"></a>

### 55 · Negocierea video în FaceTime

**Cryptex S5 · AVConference în cache-ul dyld** · `GG-HAO-AVC-GROUPGUARD` · r4  
Permite continuarea apelului când unul dintre fluxurile video propuse nu poate fi decodat.

Sursă și bon S5 — [gg_avc_groupguard_cache.c](cryptex/src/gg_avc_groupguard_cache.c) · [gg_s5_readback.py](cryptex/unelte/gg_s5_readback.py) · [S5.json](evidence/S5.json) · [gg_s5_edits.py](cryptex/unelte/gg_s5_edits.py) · [gg_s5_test.c](cryptex/src/gg_s5_test.c) · [live_libsystem.h](../../../golden-gate/build-e/s3-k1g-source/sources/etapa2/adapter-s3/live_libsystem.h) · [Ghid](BUILD.ro.md) · [Dovezi](evidence/S5.json)

<a name="p56"></a>

### 56 · Efecte vizuale în Vremea

**Cryptex · adaptor Metal în cache-ul dyld** · `GG-LEGACY-METAL-AIR-AMPLIFICATION` · r1  
Adaptează efectele care folosesc amplificarea grafică pentru Intel HD 4000 și GT 650M.

Referință de componentă — [air_amplification.h](../../../golden-gate/build-e/s4-source/sources/etapa2/adapter-s4/air_amplification.h) · [Ghid](../s4-source/BUILD.ro.md) · [Dovezi](SOURCES.json)

<a name="p57"></a>

### 57 · Verificarea codului pregătit în avans

**HAO · libhao** · `GG-HAO-WX-VERIFY-ON-ENTRY` · r1  
Verifică blocul de cod AOT la prima execuție, evitând verificarea lui la fiecare copiere.

Sursă L18 reprodusă — [33-HAO-WX-VERIFY-ON-ENTRY-r1.patch](../../../golden-gate/build-e/s19-source/sources/01-libhao-L12-patch33/33-HAO-WX-VERIFY-ON-ENTRY-r1.patch) · [Ghid](BUILD.ro.md) · [Dovezi](REPLAY.json)

<a name="p58"></a>

### 58 · Memoria pentru codul tradus

**HAO · libhao** · `GG-HAO-CODE-BUDGET` · r1  
Limitează memoria rezervată codului tradus în procesele cu un buget redus.

Sursă L18 reprodusă — [34-GG-HAO-CODE-BUDGET-r1.patch](../../../golden-gate/build-e/s19-source/sources/02-libhao-L13-patch34-37/34-GG-HAO-CODE-BUDGET-r1.patch) · [Ghid](BUILD.ro.md) · [Dovezi](REPLAY.json)

<a name="p59"></a>

### 59 · Gestionarea excepțiilor protejate

**HAO · libhao** · `GG-HAO-EXCPORT-NATIVE` · r5  
Adaptează transmiterea excepțiilor către mecanismele native de tratare a erorilor.

Sursă L18 reprodusă — [38-GG-HAO-EXCPORT-NATIVE-r5.patch](../../../golden-gate/build-e/s23-source/sources/runtime/38-GG-HAO-EXCPORT-NATIVE-r5.patch) · [Ghid](BUILD.ro.md) · [Dovezi](REPLAY.json)

<a name="p60"></a>

### 60 · Indexul codului precompilat

**HAO · libhao** · `GG-HAO-AOT-GUEST-INDEX` · r2  
Salvează indexul în fișierul AOT pentru a evita reconstruirea lui la pornire.

Sursă L18 reprodusă — [35-GG-HAO-AOT-GUEST-INDEX-r2.patch](../../../golden-gate/build-e/s19-source/sources/02-libhao-L13-patch34-37/35-GG-HAO-AOT-GUEST-INDEX-r2.patch) · [Ghid](BUILD.ro.md) · [Dovezi](REPLAY.json)

<a name="p61"></a>

### 61 · Memoria folosită de OpenUSD

**HAO · libhao** · `GG-HAO-USD-TABLES-RELEASE` · r1  
Eliberează tabelele temporare după ce biblioteca 3D a terminat de lucrat cu ele.

Sursă L18 reprodusă — [36-GG-HAO-USD-TABLES-RELEASE-r1.patch](../../../golden-gate/build-e/s19-source/sources/02-libhao-L13-patch34-37/36-GG-HAO-USD-TABLES-RELEASE-r1.patch) · [Ghid](BUILD.ro.md) · [Dovezi](REPLAY.json)

<a name="p62"></a>

### 62 · Cache separat pentru fiecare program

**HAO · libhao** · `GG-HAO-AOT-NAME-GUESTID` · r1  
Cele două copii VoiceOver Utility primesc fișiere AOT distincte, chiar dacă au același identificator.

Sursă L18 reprodusă — [40-GG-HAO-AOT9-NAME-GUESTID-r1.patch](runtime/40-GG-HAO-AOT9-NAME-GUESTID-r1.patch) · [37-GG-HAO-AOT-NAME-GUESTID-r1.patch](../../../golden-gate/build-e/s19-source/sources/02-libhao-L13-patch34-37/37-GG-HAO-AOT-NAME-GUESTID-r1.patch) · [Ghid](BUILD.ro.md) · [Dovezi](REPLAY.json)

<a name="p63"></a>

### 63 · Încărcarea cache-ului AOT

**HAO · libhao** · `GG-HAO-MAPPED-ADMIT` · r1  
Folosește costul real de memorie pentru a decide dacă un cache poate fi încărcat.

Sursă L18 reprodusă — [30-HAO-MAPPED-ADMIT-r1.patch](../../../golden-gate/build-e/s23-source/sources/runtime/30-HAO-MAPPED-ADMIT-r1.patch) · [Ghid](BUILD.ro.md) · [Dovezi](REPLAY.json)

<a name="p64"></a>

### 64 · Deblocarea cu Apple Watch

**HAO · libhao_identity** · `GG-HAO-IDENTITY-AKS57` · r2  
Adaptează comunicarea cu AppleKeyStore pentru deblocarea Mac-ului de la ceas.

Referință de componentă — [gg_aks57.h](../../../golden-gate/build-e/s23-source/sources/identity/src/gg_aks57.h) · [Ghid](../s23-source/BUILD.ro.md) · [Dovezi](SOURCES.json)

<a name="p65"></a>

### 65 · Numele și calea aplicației

**HAO · libhao_identity** · `GG-HAO-CF-IDENTITY` · r3  
Permite aplicațiilor lansate prin HAO să își identifice propriul nume și dosar în CoreFoundation.

Referință de componentă — [a2-GG-HAO-CF-IDENTITY-r3.patch](../../../golden-gate/build-e/s19-source/sources/04-identitate-r5k-CF-IDENTITY-r3/src/a2-GG-HAO-CF-IDENTITY-r3.patch) · [Ghid](../s23-source/BUILD.ro.md) · [Dovezi](SOURCES.json)

<a name="p66"></a>

### 66 · Scrierea paginilor de cod

**HAO · libhao** · `GG-HAO-WX-PAGEONCE` · r1  
Completează și verifică pagina înainte de execuție pentru a evita căderile serviciului Găsire.

Sursă L18 reprodusă — [31-HAO-WX-PAGEONCE-r1.patch](../../../golden-gate/build-e/s19-source/sources/continuity-s16/libhao/31-HAO-WX-PAGEONCE-r1.patch) · [Ghid](BUILD.ro.md) · [Dovezi](REPLAY.json)

<a name="p67"></a>

### 67 · Tabelele cache-ului ARM

**HAO · libhao** · `GG-HAO-DSC-TABLES` · r1  
Reduce memoria ocupată de tabelele bibliotecilor ARM în fiecare proces tradus.

Sursă L18 reprodusă — [32-HAO-DSC-TABLES-r1.patch](../../../golden-gate/build-e/s19-source/sources/continuity-s16/libhao/32-HAO-DSC-TABLES-r1.patch) · [Ghid](BUILD.ro.md) · [Dovezi](REPLAY.json)

<a name="p68"></a>

### 68 · Arhive Metal în modulul grafic

**HAO · modul grafic K1** · `GG-LEGACY-METAL-ARCHIVE-GUARD` · G6-K1o-r1  
Permite modulului K1 să semnaleze o arhivă incompatibilă fără să oprească procesul care o deschide.

Referință de componentă — [ArchiveGuard.m](../../../golden-gate/build-e/s19-source/sources/continuity-s16/K1o/src/ArchiveGuard.m) · [Ghid](../s19-source/BUILD.ro.md) · [Dovezi](SOURCES.json)

<a name="p69"></a>

### 69 · Compatibilitatea Wi-Fi

**Cryptex S5 · cache dyld** · `GG-HAO-CWF-GAP` · r3  
Tratează o funcție absentă pe Intel pentru ca serviciul de rețea și configurările Wi-Fi să funcționeze.

Sursă și bon S5 — [gg_s5_edits.py](cryptex/unelte/gg_s5_edits.py) · [gg_s5_readback.py](cryptex/unelte/gg_s5_readback.py) · [S5.json](evidence/S5.json) · [Ghid](BUILD.ro.md) · [Dovezi](evidence/S5.json)

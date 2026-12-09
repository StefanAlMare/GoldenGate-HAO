# GG-LEGACY-GL-TSD-PIN r1b — predare către firul R5
08.12.2026 · reparație sistemică pentru GG-ISS-028 (căderea com.apple.cmio.registerassistantservice) și efectul ei vizibil GG-ISS-043 (pictograma verde „Video” rămasă în bară după Photo Booth) · stare: PREGĂTIT, neconstruit pe macOS, neinstalat · fără test suplimentar cerut lui Alex (decizia 08.12 16:01)

## Cauza (dovedită în GG-CAMIND R1–R3 și GG-FACETIME R14/R15)
1. Driverele GPU legacy (PSP) înregistrează chei TSD cu destructor (GeForceGLDriver+0x27172d cheia 265; libclh+0x62a020 cheia 264) și nu le șterg când imaginea e descărcată.
2. După descărcare, la ieșirea unui fir, `_pthread_tsd_cleanup` cheamă destructorul mort: SIGSEGV în serviciul cmio (10 rapoarte 07–08.12).
3. Dacă asta se întâmplă în timpul unei sesiuni a camerei, serviciul repornit face „Crash recovery: loading the saved process group records” și reîncarcă aplicația ca activă. ControlCenter primește `VideoEffectsModuleShouldBeShownForBundleID com.apple.PhotoBooth active:1`, deci pastila verde rămâne după închidere (R5 faza 1, 08.12, reconfirmat de Alex).

## Reparația (sistemică: toate procesele, toate drumurile de cod)
Driverele GL/CL legacy nu se mai descarcă niciodată. **r1b (îngustat după revizia R5, 08.12):** se marchează `RTLD_NOLOAD|RTLD_NODELETE` imediat după încărcare doar imaginile din afara cache-ului dyld care sunt: (a) un driver GL sau CL din `/System/Library/Extensions` (executabil terminat în `GLDriver`/`CLDriver`: GeForceGLDriver, AppleIntelHD4000GraphicsGLDriver), (b) `libclh.dylib`, (c) imagini din `OpenGL.framework` / `OpenCL.framework`. Driverele Metal, pluginurile AIR, decodoarele video și orice alt bundle NU sunt atinse (r1 fixa tot `/System/Library/Extensions`; retras). Același lucru pentru cele deja încărcate la instalarea gărzii, pentru că notificatorul dyld le reia. Destructorul rămâne mapat, deci cheia rămasă rămâne validă și căderea dispare. Fără cârlige, fără rezultat schimbat, fără fișier Apple/OCLP/PSP atins.
- Regula dyld: notificatorul add-image doar pune antetul într-o coadă serială privată, iar lookup-ul și dlopen se fac în afara lacătului dyld.
- Comutator: `GG_GLPIN_DISABLE` în mediul procesului.
- Diagnoză: `GG_E_GLPIN INSTALLED`, `GG_E_GLPIN PINNED path=…` (primele 24), `GG_E_GLPIN REFUSED …`.

## Unde stă
Vehiculul este adaptorul comun G5 (`/usr/lib/hao/libGGMetalABI.dylib`, ruta A a fazei 2 R5). `gg_glpin_install()` e prima linie din `gg_metal_abi_prepare()`, înaintea admiterii ABI, ca să ruleze și unde adaptorul refuză.
- Procese native: prin `__interpose` pe `MTLCreateSystemDefaultDevice` și `MTLCopyAllDevices` (native_demand.c). Serviciul cmio încarcă GeForceMTLDriver, deci enumeră dispozitive Metal.
- Procese HAO: prin `gg_cache_admit` → `prepare()`.
- Acoperire neatinsă: un proces care folosește doar GL, fără nicio cerere de dispozitiv Metal. Nu e cazul serviciului cmio.

## Fișiere (`/mnt/project-files/GG-GLPIN-R1/`)
- `source/gl_tsd_pin.h` — garda (nouă).
- `source/adapter.m` — adaptorul G5 f42a1fcc + 2 linii (`#include "gl_tsd_pin.h"` și apelul din prepare); diff: `adapter-G5-la-GLPIN.diff`.
- restul surselor = identice cu G5 (GG-METAL-ADAPTER-R1/source); `SHA256SUMS`.
- Verificat aici: sintaxă C cu -Wall -Wextra -Werror (gcc + clang, antete macOS simulate). NU e construit cu SDK-ul macOS.

## Construire (aceeași rețetă ca ef4b6ba1, GG-METAL-ADAPTER-R1-Proba pas 2)
`clang $CF -DGG_ARCHIVE_GATE_NONEMPTY=1 -dynamiclib -install_name /usr/lib/hao/libGGMetalABI.dylib adapter.m native_demand.c -lobjc -framework Metal -Wl,-not_for_dyld_shared_cache` + `codesign -f -s -`. Exporturile, dependențele, install_name și __interpose trebuie să rămână identice cu ef4b6ba1. Dependența nouă e doar libdispatch, care e parte din libSystem.

## Ce decide firul R5
1. Construiește adaptorul G5+GLPIN în locul ef4b6ba1 pentru faza 2 (ruta A) sau ca adaptor separat, după planul R5. Hash-ul și UUID-ul se schimbă, deci gg_cache_provider din identitatea r5 trebuie să accepte noul UUID.
2. Acceptanță fizică (în Dupa-R5 / G5-A-Dupa, fără test separat): Photo Booth deschis → închis cu Cmd+Q, apoi FaceTime la fel. Pastila verde dispare. Niciun raport nou `com.apple.cmio.registerassistantservice-*.ips` după ora pornirii. În jurnal apare `GG_E_GLPIN PINNED …GeForceGLDriver` în serviciul cmio.
3. Rollback: adaptorul anterior (ef4b6ba1, respectiv BAC8CC00 din cache) prin rollback-ul fazei 2.

## Răspuns la întrebările firului R5 (08.12 16:06)
- **Comutarea GPU NVIDIA↔Intel (ISS-035) și WindowServer.** r1b nu atinge driverele Metal (GeForceMTLDriver, AppleIntelHD4000GraphicsMTLDriver), deci BUFCOH, garda de texturi și compozitorul Metal din WindowServer nu sunt afectate. Fixarea împiedică doar demaparea codului unui driver GL după ultimul lui context. Comutarea GPU urmează contextele deschise și clienții IOAccelerator, nu imaginea mapată, iar un driver GL fără context nu ține GPU-ul activ. Proba R2 (pas 2) verifică asta: conexiunile GPU la repaus ale procesului candidat trebuie să fie egale cu ale martorului. WindowServer nu-și descarcă driverele GL pe durata procesului, deci fixarea nu schimbă nimic acolo.
- **Ce livrează proba R2** (`GG-GLPIN-R2-Calificare.command`, rulată de Alex pe iMac, o parolă):
  1. adaptorul G5+GLPIN construit (`GG-GLPIN-R1/build/libGGMetalABI-G5-GLPIN.dylib`), cu sha, UUID, exporturi, dependențe, install_name și __interpose identice cu ef4b6ba1;
  2. regresia G5: GG-G5-R1 și GG-G5-R1c rulate neschimbate cu noul adaptor (arhiva RenderBox nil + domeniu 1 pe gpu0/gpu1, pipeline normal);
  3. GLPIN: martorul reproduce ISS-028, candidatul nu cade, comutatorul funcționează, cgl/ci/mtl fără regresie, conexiunile GPU egale, niciun driver Metal/AIR fixat;
  4. identitatea r5d = r5c + antet care admite și noul UUID ca variantă 2 (diff de 3 linii, păstrează BAC8CC00 și D7513343), calificată cu GG-G5-R5G5c neschimbat (36 de verificări). Fișierul ajunge în `GG-G5-R1/r5/build/libhao_identity-r5d.dylib`.
- **Pentru G5-A-Dupa (după instalare):** Photo Booth deschis → Cmd+Q, apoi FaceTime → Cmd+Q, iar pastila verde Video dispare. Nu apare niciun `com.apple.cmio.registerassistantservice-*.ips` nou după ora pornirii. În jurnalul serviciului cmio apare `GG_E_GLPIN PINNED …GeForceGLDriver`, iar `GG_E_GLPIN INSTALLED` apare cel mult o dată per proces. Nu apare niciun `PINNED` pentru `*MTLDriver` sau `*AIRPlugin`. Pâlpâirea NVIDIA (ISS-035) și comutarea GPU rămân ca în R4. Starea orfană deja salvată de serviciu dispare la prima pornire cu reparația.

## Actualizare 08.12 17:10 (după GG-ISS-050)
Faza 2 a fost retrasă prin rollback. Rootul /usr/lib/hao/libGGMetalABI.dylib de pe disc nu înlocuiește imaginea din cache (BAC8CC00), ci rulează lângă ea. Când rootul face primul PREPARED, providerul din cache este refuzat și Kepler nu se mai armează. Consecința pentru GLPIN: adaptorul G5+GLPIN se livrează **doar pe ruta B**, înlocuind imaginea din cache, ca să existe o singură instanță. Nu se livrează niciodată ca root pe disc. Sursa și R2 (edbf1c53) rămân valabile pentru construire și calificare. Garda UUID din R2 („D7513343 absent din proces”) rămâne utilă și după rollback.

## Actualizare 08.12 18:20: r1b retras, r2 (garda destructorilor TSD)
GG-GLPIN-R2 (18:00) a ieșit 51 PASS / 1 FAIL. Pe acest dyld, RTLD_NODELETE nu oprește descărcarea GeForceGLDriver, iar fixarea asincronă pierde cursa. **r2** atacă direct cauza:
- În notificatorul add-image, care rulează sincron înainte de inițializatorii imaginii, importurile `pthread_key_create`/`pthread_key_delete` ale imaginilor non-cache legate de OpenGL/OpenCL/GPUSupport/libclh se redirecționează spre adaptor.
- Destructorii aflați în drivere GL/CL (același domeniu ca r1b) primesc o trambulină a adaptorului.
- În notificatorul remove-image, destructorii driverului descărcat se neutralizează și cheile lui se șterg.
- O cheie ștearsă de driver își eliberează slotul, așa că un număr de cheie refolosit nu e atins.
- Driverul se descarcă normal.
- Metal/AIR și celelalte imagini rămân neatinse.
- `__interpose`, exporturile și dependențele sunt neschimbate. `adapter.m` e neschimbat (2debeb50); se schimbă doar `gl_tsd_pin.h` (f5fa5345).
- Comutatorul de oprire este `GG_GLPIN_DISABLE`.
- Mesaje de diagnostic: `GG_E_GLPIN INSTALLED r2 / REBOUND / GUARDED / NEUTRALIZED / FULL`.

Limitare: un driver deja încărcat înainte de instalare (instalarea se face la prima cerere Metal) își păstrează destructorii originali.

Verificare locală pe iMac cu GG-GLPIN-R3-Local (8882ec3f): 28/28 PASS. S-a folosit un driver GL fals, cu legare modernă și cu legare veche. Martorul și comutatorul cad, garda nu. Destructorul rulează normal cât timp driverul e încărcat.

Calificarea pe MacBook se face cu GG-GLPIN-R2-Calificare.command (e8fb4a6c). Criteriile pentru G5-A-Dupa rămân cele de mai sus. În locul liniei „PINNED …GeForceGLDriver” se cere `GG_E_GLPIN GUARDED …GeForceGLDriver` în serviciul cmio și nicio cheie Metal/AIR păzită.

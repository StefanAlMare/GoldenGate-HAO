# ASUS P8Z77-V · Reparații pe Golden Gate 27.3 și 27.3.1

[English](REPAIRS.md) · [Calculatorul și starea](README.ro.md) · [Construire](BUILD.ro.md)

[PC-1–PC-6](#pc-1) au fost verificate inițial pe 27.3 (26C62). [PC-7–PC-10](#pc-7) au urmat după upgrade-ul la 27.3.1 (26C91). Vedeți [ce componente s-au păstrat](#carried-forward).

<a name="pc-1"></a>

## 1. Extensiile de nucleu și cinci patch-uri OpenCore

[`sources/01-kernel-foundation-haoexec.patch`](sources/01-kernel-foundation-haoexec.patch) · [`EFI/kernel-patches.plist`](EFI/kernel-patches.plist) · [Dovezi](EVIDENCE.json)

**Problema.** Paginile din Safari nu se încărcau. Sandbox-ul din macOS 27.3 are 204 operații, iar kextul Sandbox luat din Tahoe are 200, așa că profilurile proceselor web erau refuzate.

**Reparația.** IntelCommpage 0.2.1 adaptează profilurile la încărcare. HaoExec 0.4.0 oferă o cale de lansare prin HAO. Nu a fost probat cu o aplicație exclusiv arm64. Amândouă își găsesc locurile în nucleul pornit, după nume și rol. Nu conțin nicio adresă, offset, UUID sau număr de build. O parte care nu găsește potrivirea rămâne oprită și scrie asta în jurnal.

Cele cinci patch-uri OpenCore privesc memoria timpurie (patru) și o regulă AMFI pentru mediul programelor (unul). Sunt tipare cu mască, limitate la Darwin 27.0.0–27.99.99.

**Prețul.** Regulile pentru operațiile pe care kextul din Tahoe nu le cunoaște, grupul `asr-parser-enter`, sunt scoase și nu se aplică.

**Dovada.** Pe 28 decembrie, raportul a indicat 10/10 componente IntelCommpage și 2/2 componente HaoExec active. Proprietarul a confirmat Safari, Messages, conectarea la FaceTime, deblocarea cu ceasul și somnul.

Eticheta R48 din registru acoperă executabilele r49. Intrările 1–5 din lista separată coincid cu cele generate de HAO.

<a name="pc-2"></a>

## 2. USB 2 pe un PC fără VT-d

[`EFI/kernel-patches.plist`](EFI/kernel-patches.plist) · [Dovezi](EVIDENCE.json)

**Problema.** Ambele controlere EHCI se opreau la câteva milisecunde după pornire, cu Host System Error.

**Cauza.** Controlerele EHCI trebuie să poată accesa listele de transfer sub limita de 4 GB. Nucleul Golden Gate ignoră limita pentru cererile de cel mult o pagină. Calculatorul are 16 GB și nu are VT-d.

**Reparația.** Un patch OpenCore în `_IOKernelAllocateWithPhysicalRestrict` obligă alocatorul să respecte limitele de adresare inferioare memoriei instalate. Cererile fără limită nu se schimbă.

`4889D048C1E820741F8B05` → `4885D20F1F4000741F8B05`

**Domeniu testat.** Cele două controlere EHCI de pe acest calculator. Tiparul apare o singură dată în nucleul 27.3. Pe altă versiune, verificați întâi asta.

Intrarea 6 din lista separată a restabilit USB 2 pe 26 decembrie.

<a name="pc-3"></a>

## 3. Biblioteca Metal pentru RX 580

[`sources/02-metal-framebuffer.patch`](sources/02-metal-framebuffer.patch) · [Dovezi](EVIDENCE.json)

**Problemele.** Imaginea pâlpâia, lipseau pictograme și efecte de transparență, iar harta din Vremea lipsea sau afișa zone albastre în modul vânt.

**Cauzele și reparațiile**, toate în biblioteca HAO `libmetal-framebuffer`:

| Cauza | Reparația |
|---|---|
| Compilatorul AMD Polaris din macOS 12.5 cade la shaderele care citesc cadrul în lucru (22 din 96 în RenderBox) | Shaderul este rescris să citească o textură |
| Bufferele Managed mici scrise de procesor ajung târziu la placă | Devin Shared pe plăcile cu memorie proprie |
| Placa nu are ASTC 8×8 | Texturile acestea sunt decodate |
| Procesorul citește o textură desenată de placă, dar nesincronizată | Citirea trece prin placă |

**Dovada.** RX 580 a redat identic 360/360 de cazuri la 1× și 330/360 la 4×. Celelalte 30 au diferit cu cel mult 1/255. Proprietarul a confirmat rezultatul vizual pe 27 decembrie.

<a name="pc-4"></a>

## 4. Cryptex refăcut

[`sources/03-cryptex-cachefix-lifs.patch`](sources/03-cryptex-cachefix-lifs.patch) · [Dovezi](EVIDENCE.json)

Cache-ul de biblioteci al sistemului se construiește din nou pe Mac, cu patru modificări identificate după forma codului. Acestea privesc încărcarea bibliotecii Metal, adaptorul dintre `fskitd` din Golden și kextul `lifs` din Tahoe, o metodă Spotlight care lipsește din partea Intel și verificarea AVX din JavaScriptCore. Biblioteca de shadere RenderBox originală a Apple a revenit în locul celei modificate.

**Rezultat.** Căderile grafice s-au oprit cu acest pas, împreună cu reparația 3.

Patch-ul 03 conține modificările. Reconstruirea întregului Cryptex necesită și alte componente.

**Retras. Nu instalați acest adaptor.** Adaptorul din sursele pentru 27.3 folosea o identitate fixă a apelantului pentru unele cereri. [Înlocuitorul este instalat pe 27.3.1](UPGRADE.ro.md). Montarea automată a discurilor la pornirea la rece mai trebuie verificată.

<a name="pc-5"></a>

## 5. Runtime-ul HAO · Messages, FaceTime, Xcode

[`sources/04-hao-runtime.patch`](sources/04-hao-runtime.patch) · [Dovezi](EVIDENCE.json)

**Problema.** Messages și FaceTime acceptau parola, dar nu rămâneau conectate. Verificarea identității eșua. Partea din runtime care o servește era legată de macOS 27.2.1 și nu făcea nimic pe 27.3. Din acest runtime lipsea și o reparație de care au nevoie Xcode și SwiftPM.

**Reparația.** Runtime-ul găsește funcțiile de sistem după rol, nu după build-ul macOS, și îi dă lui CoreFoundation calea reală a unui program tradus din linia de comandă.

**Rezultat.** Messages și FaceTime au rămas conectate. Raportul acoperă și Xcode 27.2, swiftc, SwiftPM și MacPorts. Nu s-a testat un apel video.

<a name="pc-6"></a>

## 6. Deblocarea cu Apple Watch

[`sources/04-hao-runtime.patch`](sources/04-hao-runtime.patch) · [Dovezi](EVIDENCE.json)

**Problema.** macOS 27 cere deblocarea de la AppleKeyStore cu două valori. Kextul din Tahoe acceptă una și răspunde `kIOReturnBadArgument`.

**Reparația.** Cererea merge la nucleu neschimbată. Numai după exact acest refuz se mai trimite o dată, în forma veche. Nucleul decide în continuare. Nu se aprobă nimic în locul lui.

**Rezultat.** Deblocarea cu ceasul a funcționat și după trezire pe 28 decembrie. Cauza a fost găsită de [KGP, HAO-X299](https://github.com/kgp-macPro/HAO-X299). Vezi `src/gg_aks57.h` în patch-ul 04.

# Patru reparații pe Golden Gate 27.3.1

Aceste patru reparații au urmat după [upgrade-ul la 27.3.1 (26C91)](UPGRADE.ro.md). [Rezultatele din 1 ianuarie 2027](EVIDENCE.json) privesc un singur ASUS. [Ghidul surselor](BUILD.ro.md#27-3-1) acoperă PC-7, PC-9 și PC-10. PC-8 este o setare EFI.

<a name="pc-7"></a>

## 7. Imaginea după upgrade

[`sources/27.3.1/02-metal-framebuffer.patch`](sources/27.3.1/02-metal-framebuffer.patch) · [`sources/27.3.1/03-cryptex-cachefix-shims.patch`](sources/27.3.1/03-cryptex-cachefix-shims.patch) · [Dovezi](EVIDENCE.json)

**Problema.** 27.3.1 pornea cu ecranul negru. `MTLCompilerService` cădea la fiecare cerere, apoi se oprea WindowServer. Mecanismul de supraveghere din macOS repornea apoi calculatorul.

**Cauza.** O greșeală a noastră, într-o piesă adăugată în cache-ul comun pentru acest kit. Înainte să folosească biblioteca noastră Metal, piesa chema `access()` din copia `libsystem_kernel` aflată în cache. Un proces încarcă biblioteca aceasta din fișierul ei, deci copia din cache nu este inițializată niciodată. Sandbox-ul compilatorului refuza fișierul, iar drumul de eroare trecea printr-o tabelă goală.

**Reparația.** Piesa face direct apelul de sistem `access`. Dacă nucleul refuză, rulează funcția Apple neschimbată. Aceeași schimbare s-a făcut în toate cele cinci piese care întrebau așa. Un test respinge acum orice piesă care cheamă o funcție din `libsystem_kernel`, `libsystem_platform` sau `libsystem_pthread`, în afară de `___error`.

**Domeniu.** Defectul a afectat versiunea de Cryptex folosită aici pe 27.3.1. Sandbox-ul păstrează aceeași decizie de acces. Alte calculatoare cer verificări proprii.

**Dovada.** Într-o mașină virtuală, aceeași cerere a eșuat de 4 ori din 4 cu imaginea veche și a trecut de 4 ori din 4 cu cea nouă. Proprietarul a confirmat imaginea pe acest PC la 16:07. Reparația a scris numai în Cryptex. macOS, HAO și EFI au rămas neschimbate.

<a name="pc-8"></a>

## 8. Firefox

[Setări EFI](EFI/README.md) · [Dovezi](EVIDENCE.json)

**Problema.** Firefox 162.0.2 se deschidea, dar nu încărca nicio pagină, nici măcar setările. Cu un profil gol a eșuat de 6 ori din 6.

**Cauza.** Nucleul oprea procesele-copil ale Firefox cu `EXC_GUARD ILLEGAL_MOVE`, când își trimiteau portul de control către părinte. OpenCore Legacy Patcher adaugă `ipc_control_port_options=0` oriunde coboară SIP. EFI-ul acestui PC cobora SIP fără argument. Mecanismul l-am citit în sursa Apple xnu-12377, nu în nucleul 27. Pe 27 decembrie Firefox mergea aici cu aceleași argumente de pornire și nu știm de ce.

**Reparația.** `ipc_control_port_options=0` în `boot-args`.

**Cost de securitate.** Modificarea dezactivează protecția porturilor de control ale proceselor în întregul sistem. Riscul se extinde dincolo de Firefox, chiar dacă protecția SIP este deja redusă.

**Dovada.** Proprietarul a confirmat Firefox la 18:17 și din nou la 19:07.

<a name="pc-9"></a>

## 9. Cache-urile de traducere pentru programele din sandbox

[`sources/27.3.1/04-hao-runtime.patch`](sources/27.3.1/04-hao-runtime.patch), `src/aot_policy.c`, `src/jit.c` · [Dovezi](EVIDENCE.json)

**Problema.** HAO ținea cache-urile făcute pe calculator în `/private/var/db/hao`. Programele din App Sandbox nu pot citi folderul, deci își traduceau codul din nou la fiecare pornire.

**Reparația.** HAO caută și scrie cache-urile în `/Library/Apple/usr/lib/hao/aot`, pe volumul Data, cu aceleași reguli de proprietate. Dacă folderul lipsește, folosește locul vechi.

**Limita.** Un program al cărui sandbox permite numai `system.sb` de la Apple rămâne ca înainte. **Efectul asupra vitezei de pornire nu a fost măsurat.**

**Dovada.** După repornire, raportul arăta 967 de cache-uri noi (3,8 GB), niciun eșec și nicio citire refuzată în jurnalul primelor 15 minute.

<a name="pc-10"></a>

## 10. ExternalViewService din Xcode

[`sources/27.3.1/04-hao-runtime.patch`](sources/27.3.1/04-hao-runtime.patch), `src/process_identity.c`, `src/cf_identity.h` · [Dovezi](EVIDENCE.json)

**Problema.** `ExternalViewService` din Xcode se oprea cu „unable to obtain XPC info dictionary”. Compilările mergeau.

**Cauza.** AppKit cere folderul principal al programului cât timp HAO încă îi încarcă bibliotecile. HAO scria calea programului în CoreFoundation abia după aceea, deci răspunsul rămânea `/usr/libexec`, unde este instalat HAO. O copie a HAO din alt folder ascunde defectul.

**Reparația.** Biblioteca de identitate a HAO scrie calea când este încărcată, înaintea oricărei biblioteci a programului.

**Dovada.** Defectul a fost reprodus și reparat pe un Mac Pro, cu HAO pus să se poarte ca la locul instalat. Pe acest PC, după repornire, serviciul a trecut de acel punct și nu s-a înregistrat nicio cădere nouă. Proprietarul a compilat un proiect.

<a name="carried-forward"></a>

# PC-1 – PC-6 pe 27.3.1

| Reparația | Pe 27.3.1 |
|---|---|
| PC-1 | Aceleași două extensii de nucleu și cinci intrări OpenCore. `MinKernel` trebuie să fie 27.0.0 la ambele extensii: fără el, instalatorul USB, care rulează cu nucleul din Tahoe, s-a oprit cu o panică |
| PC-2 | Aceeași intrare OpenCore. Pe 1 ianuarie apăreau dispozitive pe ambele controlere USB 2 |
| PC-3 | Bibliotecă mai nouă, din aceeași linie de surse, `sources/27.3.1/02` |
| PC-4 | Cryptex refăcut pentru 27.3.1, cu mai multe modificări, `sources/27.3.1/03`. Adaptorul de montare retras a fost înlocuit |
| PC-5 | Runtime mai nou, `sources/27.3.1/04`. Messages confirmat. Conectarea la FaceTime nu a fost verificată din nou |
| PC-6 | În același runtime. Deblocarea cu ceasul, confirmată la 19:07 |

**Alte modificări din cache, venite cu Cryptex-ul pentru 27.3.1.** Sunt în `sources/27.3.1/03` și nu le numărăm ca reparații ale acestui PC, fiindcă nimeni nu l-a comparat cu și fără ele: camere USB (C930e funcționează), programe numai arm64 în LaunchServices, memoria pentru MPSGraph la plăcile cu memorie proprie, compilatorul AMD pentru OpenCL și OpenGL, drivere grafice păstrate în Cryptex, grupurile video din apelurile FaceTime, datele bateriei la laptopuri.

## Componente externe

| Componenta | Aici |
|---|---|
| macOS Tahoe 26.7.5 (25G342) | Sursa kexturilor și driverelor Intel |
| OpenCore Legacy Patcher `bc165017` | Grafica AMD Polaris, OpenCL și OpenGL. AppleGVA, AppleGVACore și legacycoexd sunt scoase |
| SimpleBCM 1.2.2, laobamac | Wi-Fi |
| SimpleHDA 1.0.3, laobamac | Sunet |

# ASUS P8Z77-V · Șase reparații pe Golden Gate 27.3

[English](REPAIRS.md) · [Calculatorul și starea](README.ro.md) · [Construire](BUILD.ro.md)

Aceste șase reparații și verificările lor se referă la 27.3 (26C62). [Raportul de upgrade](UPGRADE.ro.md) prezintă ce a confirmat proprietarul pe 27.3.1.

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

## Componente externe

| Componenta | Aici |
|---|---|
| macOS Tahoe 26.7.5 (25G342) | Sursa kexturilor și driverelor Intel |
| OpenCore Legacy Patcher `bc165017` | Grafica AMD Polaris, OpenCL și OpenGL. AppleGVA, AppleGVACore și legacycoexd sunt scoase |
| SimpleBCM 1.2.2, laobamac | Wi-Fi |
| SimpleHDA 1.0.3, laobamac | Sunet |

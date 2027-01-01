# Reparațiile active pe acest calculator

[English](REPAIRS.md) · [Calculatorul și starea](README.ro.md) · [Construirea](BUILD.ro.md)

Nouă reparații ale noastre, o soluție de ocolire și componentele luate așa cum vin. Încercările retrase, testele și cache-urile nu se numără.

Secțiunile 1–9 corespund intervențiilor MP-1–MP-9 din [registru](REGISTRY-DELTA.json). Toate nouă sunt confirmate în limitele probelor raportate pe acest Mac cu 26C62. MP-W1 rămâne instalată și sub observație, în afara installerului.

## 1. Ecran negru cu driverul grafic din Monterey

**Defectul.** După instalare, WindowServer pornea și se oprea în buclă. Ecranul rămânea negru.

**Cauza.** Plăcile GCN 1–3 folosesc un driver AMD din macOS Monterey, adus de OCLP. Driverul cere obiectelor Metal `_metal31001BronzeDescriptorPrivate`. Biblioteca OCLP care răspunde pornește numai pe macOS 26, deci pe macOS 27 nu răspundea nimeni.

**Reparația.** Biblioteca HAO `libmetal-framebuffer` dă ea răspunsul. Construiește forma veche după numele și tipurile câmpurilor din Metal-ul care rulează, nu după offseturi fixe.

**Dovada.** Pe această placă: 115 câmpuri din patru structuri comparate cu răspunsul OCLP, 0 diferite; 4096 de valori calculate și 4096 de pixeli desenați, 0 greșiți. Desktopul a fost confirmat pe 29 decembrie, la 22:46.

**Limita.** Partea pentru Broadwell a fost scrisă după fișierele driverului și nu a rulat pe un asemenea calculator.

Sursa: `sources/02-metal-framebuffer.patch`, `olderdriver.m`, `private_layout.c`.

## 2. Pâlpâirea

**Cauzele.** În Golden Gate ajunsese biblioteca de shadere RenderBox modificată de OCLP, iar bufferele scrise de procesor ajungeau târziu la placă.

**Reparația.** Biblioteca RenderBox a Apple este la loc. În `libmetal-framebuffer`, bufferele Managed mici devin Shared pe plăcile cu memorie proprie, iar citirea unei texturi desenate de placă, dar nesincronizate, trece prin placă.

**Dovada.** Confirmat de proprietar pe 30 decembrie, după 00:16.

Sursa: `sources/02-metal-framebuffer.patch`, `coherence.m`, `legacy/`.

## 3. Vremea

**Defectul.** Vremea cădea la deschiderea hărții.

**Cauza.** Placa nu are texturi ASTC 8×8, iar driverul vechi le refuză.

**Reparația.** Texturile se decodează înainte să ajungă la placă, în aceeași bibliotecă.

**Dovada.** Confirmat pe 30 decembrie. Reparația a fost scoasă și pusă înapoi o dată, cu același rezultat.

Sursa: `sources/02-metal-framebuffer.patch`, `legacy/WeatherASTC.m`. Testul: `tests/textures-probe.m`.

## 4. Controlerele USB 2 și USB 1.1

**Defectul.** Controlerele USB nu porneau. În jurnal apăreau cam 55 de erori pe secundă.

**Cauza.** Aceste controlere au nevoie de listele lor sub 4 GB. Nucleul Golden Gate ignoră limita la cererile de cel mult o pagină. Cu un VT-d care merge, nu se observă. Acest Mac are 16 GB și, deși firmware-ul lui are un tabel DMAR, niciun driver VT-d nu rulează.

**Reparația.** Un patch OpenCore în `_IOKernelAllocateWithPhysicalRestrict`: orice limită aflată sub memoria reală trece pe drumul care o respectă.

`4889D048C1E820741F8B05` → `4885D20F1F4000741F8B05`

**Dovada.** Nicio eroare după aceea. Același patch merge pe PC-ul Ivy Bridge.

Sursa: `EFI/kernel-patches.plist`, intrarea 6.

## 5. Transferurile USB 1.1 și Bluetooth

**Defectul.** Cu controlerele pornite, serviciile Bluetooth se opreau în continuare la fiecare 20 de secunde.

**Cauza.** `IODMACommand` ia paginile intermediare dintr-o listă care nu mai cunoaște limita de 4 GB, deci datele puteau ajunge deasupra ei.

**Reparația.** Un al doilea patch OpenCore trimite aceste transferuri la `createCopyBuffer`, drumul de rezervă al Apple, care cere memorie sub 4 GB. Celelalte transferuri nu se schimbă. Are nevoie de reparația 4.

`48C745C80000000049837F40000F95C008C27518` → `31C0488945C83943600F94C008D0490B47407518`

**Dovada.** USB 1.1 și Bluetooth confirmate pe 30 decembrie, la 03:53. Transferurile mari ale dispozitivelor pe 32 de biți nu au fost probate.

Sursa: `EFI/kernel-patches.plist`, intrarea 7.

## 6. Profilurile Sandbox

**Defectul.** Sandbox-ul din macOS 27.3 are operații pe care kextul Sandbox luat din Tahoe nu le cunoaște. Profilurile proceselor web erau refuzate, deci paginile nu se încărcau.

**Reparația.** IntelCommpage adaptează fiecare profil la încărcare. Regulile pentru operațiile necunoscute sunt scoase și nu se aplică. Acesta este un cost de securitate.

**Dovada.** Safari, Chrome și Firefox confirmate.

Sursa: `sources/01-kernel-foundation-sandbox.patch`. Kextul de aici este versiunea 0.1.0, construită de installer.

## 7. Cryptex refăcut

Cache-ul bibliotecilor de sistem se construiește din nou pe Mac, cu patru modificări găsite după forma codului: încărcătorul bibliotecii Metal, adaptorul dintre `fskitd` din Golden Gate și kextul `lifs` din Tahoe, o metodă Spotlight care lipsește din jumătatea Intel și verificarea AVX din JavaScriptCore. Ultima contează aici: procesoarele nu au AVX.

Adaptorul de pe Mac Pro transmite identitatea reală a apelantului. ASUS P8Z77-V folosea inițial un alt adaptor pe 27.3. [Înlocuitorul de pe 27.3.1](../ivy-bridge-rx580/UPGRADE.ro.md) a avut aceeași amprentă cu [biblioteca recompilată](../ivy-bridge-rx580/VERIFICATION-27.3.1.json). Montarea la rece mai cere o probă pe ASUS. Rezultatele pentru Mac Pro din această pagină privesc doar 27.3.

**Dovada.** Discurile NTFS și exFAT se montează; browserele și Vremea merg.

Sursa: `sources/03-cryptex-cachefix-lifs.patch`. Conține modificările, nu toată construirea Cryptex-ului.

## 8. Runtime-ul HAO: Mesaje, FaceTime, Xcode, Apple Watch

**Defectul.** Runtime-ul venit cu installerul nu avea reparațiile noastre de identitate pentru 27.3. Mesaje și FaceTime nu rămâneau conectate.

**Reparația.** Runtime-ul celorlalte calculatoare ale noastre, construit dintr-o singură sursă. Găsește după rol funcțiile de sistem pe care le leagă, dă CoreFoundation-ului calea reală a programelor traduse și repetă cererea de deblocare cu Apple Watch în forma veche numai după ce nucleul a refuzat exact forma nouă.

**Dovada.** Mesaje, FaceTime, Telefon, AirDrop și deblocarea cu Apple Watch confirmate pe 30 decembrie.

Sursa: `sources/04-hao-runtime.patch`. Cauza pentru Apple Watch a fost găsită de KGP, HAO-X299.

## 9. `swift test`

**MP-9 · confirmată pe acest Mac în limitele probelor raportate.** Proba finală a verificat împreună `GG-CORE-ROUTED-DYLD r3` (`libhao.dylib`) și `GG-CORE-PLUGIN-HOST-ARM r1` (`libhao_identity.dylib`). Ambele amprente SHA-256 raportate corespund [bibliotecilor instalate](EVIDENCE.json).

**Defectul.** Tot restul se compila și pornea, dar `swift test` nu putea deschide pachetul lui de teste.

**Două cauze, două reparații:**

| Cauza | Reparația | Sursa |
|---|---|---|
| Căutarea bibliotecilor din HAO nu folosea `DYLD_FRAMEWORK_PATH` și `DYLD_LIBRARY_PATH`, puse de Xcode pentru teste | HAO urmează ordinea lui dyld. Niciodată la programele restricționate sau set-ID; fișierele găsite se verifică la fel ca înainte | `sources/05-routed-dyld-r3.patch` |
| `xctest` este universal și pornea ca Intel, iar pachetul de teste făcut de Swift are numai cod ARM | Când un program tradus pornește un program universal și îi dă un pachet numai ARM, se pornește partea ARM. Fișierele restricționate și set-ID sunt excluse; semnăturile se verifică la fel ca înainte | `sources/06-plugin-host-arm-r1.patch` |

**Ordinea probelor din 30 decembrie.** La 18:37, Swift Testing a trecut după prima repornire. La 19:14, înaintea instalării finale, proba izolată a trecut în ambele frameworkuri, cu cod de ieșire 0. Toate cele șase programe Apple au răspuns ca înainte.

**Proba finală.** După repornirea de la 19:23:43, la o rulare normală `swift test` pe sistemul instalat, au trecut un test XCTest și unul Swift Testing din același pachet. Cod de ieșire 0. [Verificarea separată pe gazda macOS](BUILD.ro.md) rămâne la `plugin_host` 20/21.

**Limite.** Reparația pentru procesul gazdă acoperă `posix_spawn`. Nu acoperă `execve` sau încărcarea ulterioară a unui modul exclusiv ARM de către un proces Intel deja pornit. Varianta pentru 27.3.1 este scrisă, dar rămâne necompilată și neprobată.

## MP-W1 · Soluție de ocolire pentru imaginea la pornire

`displaypolicyd`, serviciul Apple, iese cu codul 0 la circa două secunde după pornire, iar `launchd` nu îl mai pornește. Mac-ul rămâne atunci fără imagine. Un LaunchDaemon de pe volumul Data așteaptă nodul plăcii grafice și pornește din nou serviciul Apple când acesta nu rulează. A fost nevoie de el la cele mai multe porniri. Nu schimbă niciun fișier Apple. **Cauza nu este cunoscută**, de aceea nu este numărat ca reparație.

Sursa: `scripts/image/local.hao.display-policy.plist`.

## Nu sunt reparații, dar țin de starea de acum

- **Wi-Fi.** De la macOS 27 în sus, placa merge cu SimpleBCM. Kexturile Wi-Fi din OCLP sunt limitate în EFI la sistemele mai vechi, iar `legacycoexd` din OCLP a fost scos, cu o copie păstrată.
- **Cache-urile de traducere.** 967 de cache-uri, făcute pe acest Mac de HAO-ul instalat, stau acum în `/usr/lib/hao/aot`, unde le pot citi și programele din Sandbox. Refuzurile au ajuns la 0. Se construiesc, nu se împart niciodată: conțin cod Apple tradus.
- **MacPorts.** Serverul oficial nu are arhive `darwin_27.x86_64`. O mică sursă locală, pe volumul Data, oferă pachetele Intel oficiale sub acest nume, după ce le verifică.
- **RadeonSensor.kext** este oprit. A blocat Mac-ul de două ori cu Apple TV.

## Luate așa cum vin

| Componenta | Aici |
|---|---|
| macOS Tahoe 26.7.5 (25G342) | Donatorul kexturilor și driverelor Intel |
| OpenCore Legacy Patcher `bc165017` | Grafica AMD Legacy GCN, Wi-Fi, audio cu USB 1.1 |
| IntelCommpage 0.1.0, HaoExec 0.3.0 și cinci patch-uri OpenCore | HAO; pregătite de installer pentru nucleul 27.3 |
| SimpleBCM 1.2.2, laobamac | Wi-Fi |

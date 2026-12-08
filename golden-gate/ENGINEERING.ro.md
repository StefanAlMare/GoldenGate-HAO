# Dosar de inginerie — Golden Gate / MacBookPro9,1

[Pagina proiectului](../README.ro.md) · [English](ENGINEERING.md) · [Probele fizice](STADIUL-1.md) · [Checkpoint actual](build-e/CHECKPOINT-20261208-R4.ro.md)

Dosarul separă **măsurătorile hardware verificate**, **observațiile operatorului**, **proveniența construcției** și **problemele nerezolvate**. Subiectul este adaptarea [HAO al lui lythka](https://github.com/lythka/hao-patcher) pentru MacBookPro9,1 de 15″, nu modelul upstream MacBookPro9,2 cu o singură placă grafică.

> [!IMPORTANT]
> **Completare tehnică C (21–25 noiembrie 2026):** [Cronologie](build-c/CHRONOLOGY.ro.md), [Dovezi CLT/Clang](build-c/TOOLCHAIN-EVIDENCE.ro.md), [Xcode Intel/ARM64/Universal 2](build-c/XCODE.ro.md), [Registrul MacPorts](build-c/MACPORTS.ro.md). Măsurătorile de mai jos descriu milestone-ul istoric A/B și rămân în context cronologic.

## Întrebarea inginerească

MacBookPro9,2 de 13″ are Ivy Bridge și Intel HD 4000; MacBookPro9,1 de 15″ adaugă NVIDIA GT650M și GMUX. Poate Golden Gate 27 să ruleze cu ambele GPU-uri și comutarea originală a afișajelor?

Am păstrat Golden Gate pe **SSD extern separat**, cu Tahoe/OCLP intern funcțional pentru dezvoltare și recuperare.

## Intrările fixate și proveniența

| Intrare | Sursă identificată |
|---|---|
| Calculator test | MacBookPro9,1, i7-3615QM, HD 4000, GT 650M (512 MB), GMUX |
| macOS | Golden Gate 27.2.1, build 26B131 |
| Donator Intel | Tahoe 26.7.3, build 25G342 |
| HAO Patcher original | [6bd75aab112d1078acd8e75180eb510672461365](https://github.com/lythka/hao-patcher/commit/6bd75aab112d1078acd8e75180eb510672461365) |
| HAO Runtime local | [1547dcb4e19a2ab0843086e3288223f998507a4c](https://github.com/lythka/hao-runtime/commit/1547dcb4e19a2ab0843086e3288223f998507a4c) |
| Fundația de pornire | OpenCore 1.0.5 și suport OCLP |
| Imagine A, fișier brut original | SHA-256 <code>52a930a84a37b3fdd3443636426503c716e723f7c781332d605f964ad3922f35</code> |
| Imagine B, după asamblare | SHA-256 <code>35eeb62d4558ac7e094d40841e8964778001fe0cf499bce1c760a9cb5cb1c465</code> |
| Sursa adaptării | [Snapshot constructor inițial](https://github.com/StefanAlMare/GoldenGate-MBP91/tree/0b3d86aba06b3c0d85fc9436f4395194664e75fe) |

SHA-256 al imaginii A identifică 80 GiB înaintea extinderii GPT/APFS, nu discul final de 256 GB. Gazda constructorului a folosit Tahoe pe Intel iMac20,2 Hackintosh cu Xcode 26.6; dovada release upstream privește alt toolchain Xcode.

## Etapele dezvoltării

| Pași | Lucrări | Dovezi |
|---|---|---|
| 2–4 | Profil MacBookPro9,1, selecție OCLP Intel/NVIDIA/GMUX, EFI OpenCore | ocvalidate trecut |
| 5–6 | Surse Golden Gate, donatori Intel Tahoe/KDK, DriverKit, Recovery și boot | Amprente și verificări donator |
| 7–8 | HAO runtime local, HaoExec și stub-uri pentru circa 963 executabile numai ARM | Teste pe gazdă și împachetare, nu acoperire ABI externă integrală |
| 9–11 | Metal/grafică, extensii kernel Intel/Kepler, AppleMuxControl și colecții kernel | Verificări statice, de compilare și asociere |
| 12 | Imagine APFS 80 GiB, System/Data, Preboot, EFI | 31 etape finalizate, EFI verificat |
| 13 | Scriere SSD extern, recitire integrală; extindere GPT/APFS | Hash-ul recitirii 80 GiB coincide |

[Surse originale și bonuri](etape-a/INDEX.md).

## Setup Assistant — primul blocaj

Pornirea ajungea la loginwindow, dar se bloca la circa 60%. Sistemul procesa intrări și trafic Ethernet. Stivele arătau așteptare DiskImages, Disk Arbitration și FSKit, iar discul RAM temporar Setup Assistant rămânea nepartiționat.

Condiția decisivă observată a fost excluderea ambelor volume interne NTFS și exFAT de la automontare prin reguli UUID specifice `ro,noauto`. Setup Assistant a progresat, s-a creat contul, iar login la desktop a reușit după restart. Este un rezultat specific calculatorului, nu dovadă că un singur volum a fost cauza.

## Dual-GPU: măsurători și observații

**Instrumentat:** LCD intern identificat pe Intel HD 4000. Proba Metal a selectat explicit GT650M, a umplut o textură 4×4 și a recitit **16/16 pixeli corecți**. Succes al unei probe specifice, nu test grafic complet.

**Observat pe laptop de StefanAlMare:**
- Panoul intern singur utilizează în mod obișnuit Intel HD 4000.
- Conectarea monitorului extern prin adaptorul direct funcțional trece ambele afișaje pe NVIDIA.
- Deconectarea directă readuce Intel pe panoul intern.
- Deschiderea aplicației Poze poate activa NVIDIA și fără monitor extern.
- HDMI prin hub Thunderbolt funcționa dacă era conectat la boot, dar o deconectare a provocat ecran negru pe ambele afișaje.

Comutarea observată este distinctă de stabilitatea hardware, toate cazurile GMUX și traseul de deconectare prin hub.

## Starea hardware și aplicațiilor la etapa istorică

**Confirmate de utilizator:** Wi-Fi, Bluetooth, Ethernet, tastatură, mouse, trackpad, iluminare tastatură, luminozitate afișaj, volum, USB și sunet. Wi-Fi și Bluetooth erau utilizabile, deși pictogramele native din bară nu erau vizibile.

**Aplicații, 25 noiembrie (C):** Vremea pornea și rămânea deschisă pe snapshotul de atunci, cu fundal animat, prognoze, harta mare și panouri testate. Mini-harta de prezentare rămânea incompletă inclusiv după comutarea diagnostică a GPU-ului. Crash-ul A/B la lansare este istoric. Control Center avea crash-uri Swift distincte. [Dovezi și domeniu](build-c/WEATHER-MENUBAR-20261125.ro.md).

**Baterie:** corecția Foundation/Swift DateComponents a oprit crash-ul la deschiderea configurărilor. Graficele istorice rămâneau incorecte.

**Stocare:** în imaginea istorică, NTFS și exFAT nu se montau; prima configurare depindea de excluderea lor de la automontare.

## Imaginea B: modificări hardware și de interfață controlate

B a păstrat driverele Intel HD 4000 și GT650M, eliminând două suprascrieri Kepler ImageIO/CMPhoto (38 → 36 operații hardware). Reparațiile ulterioare instalării au fost măsurate:

| Zonă | Modificare istorică | Rezultat |
|---|---|---|
| Finder / IconServices | Agent Intel nativ Tahoe 25G422 | Patru cereri de la 73 erori fiecare la zero; Finder receptiv după restart |
| Dock | Corecție ABI retur buton mouse SkyLight | Stări false eliminate; etichete, mărire, reapariție recuperate |
| Tragere ferestre | Corecție ABI stare Option SkyLight | Tragere normală, fără mozaic nedorit |
| Configurări Baterie | Punte Foundation Swift DateComponents | Panou și selectori funcționali; grafice încă greșite |

[Registrul B](REGISTRU-TEHNIC-B.md) · [Cronologie A/B](ISTORIC-A-B.md). Rezultatele istorice nu descriu starea curentă C sau E și nu autorizează transplanturi Apple în E.

## Frontiere de inginerie la etapa C

- Vizual: orientarea pictogramelor bateriei/sunetului corectată la 25 noiembrie după restart; pictogramele Wi-Fi/Bluetooth și alți indicatori încă neconfirmați.
- Stocare: NTFS/exFAT nefuncționale la acel moment.
- Baterie: panoul reparat, graficele incomplete.
- Aplicații: Vremea pornea fiabil și funcțiile principale mergeau în C; mini-harta incompletă; unele apeluri Control Center încă provocau crash.
- Afișaje: observații pozitive pentru adaptor direct și GMUX; deconectarea prin hub Thunderbolt cu ecran negru documentată; artefacte transparență NVIDIA persistau.
- HAO: bootstrap-ul local nu reproducea toate unitățile externe de interfață, selecția thunk-urilor sau providerul async opțional. Gol de acoperire, nu explicație demonstrată a tuturor defectelor.
- Distribuție: fără imagine macOS Apple publică, installer general sau suport universal declarat.

## Navigație tehnică

[Arhiva inițială](etape-a/INDEX.md) · [Prima pornire și GPU](STADIUL-1.md) · [Cronologie A/B](ISTORIC-A-B.md) · [Registrul B](REGISTRU-TEHNIC-B.md) · [Kit de probe volume](kit-volume/Citeste.md) · [Galerie](GALLERY.ro.md) · [Licențe](LEGAL.ro.md).

**Atribuire:** HAO original — [lythka](https://github.com/lythka); direcție MacBookPro9,1 și validare hardware — **[StefanAlMare](https://github.com/StefanAlMare)**; asistență implementare — Codex (OpenAI), cu contribuțiile upstream recunoscute în notificările proiectului.

*Etapa 1 închisă la 20 noiembrie 2026. Cercetare neoficială.*

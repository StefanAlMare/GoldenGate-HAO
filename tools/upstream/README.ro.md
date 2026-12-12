# Intrări upstream verificate

[English](README.md) · [Surse exacte și SHA-256](SOURCES.json) · [Inventarul publicării](UPSTREAM-CLEANUP.json)

Pregătește intrările pe o gazdă conectată. Transferă checkout-ul pregătit și cache-ul de intrări pe gazda offline prin fluxul proiectului. Compilarea, instalarea, actualizarea și repararea folosesc intrările locale. Utilitarul descarcă ori verifică intrările de compilare și nu execută deployment.

```bash
python3 tools/upstream/prepare.py
python3 tools/upstream/prepare.py --check
```

Poți indica numele unei dependențe sau ale mai multora. Folosește `--sources /cale/intrări` pentru pregătirea offline din descărcări existente. În acel director pune clonele `hao-runtime`, `hao`, `MacKernelSDK` și `Lilu`, wheel-ul Rich fixat și descărcările în subdirectoarele `xnu`, `frida-gum` și `swift-remote-mirror`, cu numele `source` din manifest. Arborii Git se pregătesc în `.upstream-cache`. Subseturile verificate merg în căile documentate ale uneltelor și rețetelor, unde Git ignoră copiile pregătite. Fișierele existente sunt verificate înainte de reutilizare. Transferă-le împreună cu exportul Git pentru compilarea offline.

| Intrare | Referință oficială |
| --- | --- |
| Runtime HAO R3–L6 | [e0422273](https://github.com/lythka/hao-runtime/tree/e0422273b6c78d35b065c903c2342cb3205b5286), MIT, 1.088 fișiere cu octeți și moduri identice. [Reproducerea runtime](../../golden-gate/build-e/reproduction/RUNTIME-REPLAY.json) folosește arborele pregătit. |
| Baza istorică de identitate HAO | [f3abab48](https://github.com/lythka/hao-runtime/tree/f3abab48c2a6022c2bd1a24aede6ba42fdb7076e), MIT. [Delta Golden Gate](../../golden-gate/build-e/reproduction/f3abab48-golden-gate.patch), cu regenerarea copiei de rezervă runtime din upstream. Arborele istoric de 1.053 de fișiere are același hash pentru fișiere și moduri. |
| FAT/exFAT | [Rețeta HAO Patcher eb2beab7](https://github.com/lythka/hao/tree/eb2beab7d468c1d9b96c7e028fb09da503cbbec5/patches/golden-gate-fat-kext-mount), MIT. Testele originale rulează pe rețeta pregătită, cu plutil Apple pentru testul de generare octet cu octet. |
| Intrări de dezvoltare kernel-fixes | [MacKernelSDK 3f750085](https://github.com/acidanthera/MacKernelSDK/tree/3f750085caa17ec3a7880f11c11bf4f48cd6a164), APSL 2.0, [Lilu 0249c3a9](https://github.com/acidanthera/Lilu/tree/0249c3a918c68a43891350f35fded615b1575776), BSD 3-Clause, și [Apple XNU ac9718fb](https://github.com/apple-oss-distributions/xnu/tree/ac9718fb1af618d5ce8678d0dc6e8a58f252216f), APSL 2.0. [Notificări](../kernel-fixes/NOTICE.md). |
| Intrări de dezvoltare shared-cache | [Swift caab90f7](https://github.com/swiftlang/swift/tree/caab90f7f930e77ac7e460151754f73cb3a848bc), Apache 2.0 cu excepția Swift, și [Frida Gum 17.25.0](https://github.com/frida/frida-gum/tree/5ebe3aeccab8dcd4b727378dab67fb15fa8a3cca), wxWindows Library License 3.1. Devkit-ul Frida rămâne intrare separată. [Notificări](../shared-cache/NOTICE.md). |
| Consola Rich | [Wheel Rich 13.9.4](https://pypi.org/project/rich/13.9.4/#files), MIT. Manifestul fixează SHA-256 al wheel-ului. Pregătirea HAO command include fișierele și licența verificate. |
| OpenCore, OCLP, PSP | [OpenCorePkg](https://github.com/acidanthera/OpenCorePkg), [OCLP fd83bda09](https://github.com/dortania/OpenCore-Legacy-Patcher/tree/fd83bda09bdebc6d128287f5c599b5e0d679b8de) și [PSP 2.0.5](https://github.com/dortania/PatcherSupportPkg/releases/tag/2.0.5). Verifică binarul PSP cu [digestul fixat](https://github.com/lythka/hao/blob/eb2beab7d468c1d9b96c7e028fb09da503cbbec5/pipeline/inputs/common/psp_2.0.5). Versiunea OpenCore urmează profilul hardware/EFI autorizat. [Proveniență OCLP](../../pipeline/inputs/common/oclp_source). |
| Alte dependențe publice | [Swift Build 2d847030](https://github.com/swiftlang/swift-build/commit/2d847030c63961cb1cf8cbb6ad2bc7245fdfeb09), [macFUSE 5.5.0](https://github.com/macfuse/macfuse/releases/tag/macfuse-5.5.0), [sursă NTFS-3G 2022.10.3](https://github.com/tuxera/ntfs-3g/tree/78414d93613532fd82f3a82aba5d4a1c32898781) și [distribuție MacPorts](https://www.macports.org/install.php). Intrările de pachet/compilare și domeniul instalării istorice rămân în [registrul provenienței](../../golden-gate/source-closure/SOURCE-CLOSURE.json). |

## SDK Apple 27.2 și identitate

[Apple Xcode 27.2, build 27B52](https://developer.apple.com/news/releases/release-20261029a/), include SDK-ul macOS 27.2. [Instrucțiunile Apple pentru Command Line Tools](https://developer.apple.com/documentation/xcode/installing-the-command-line-tools/) descriu selectarea versiunii și catalogul More Downloads autentificat. Folosește pachetul furnizorului pe gazda autorizată de pregătire.

Ambele binare originale, r5h și r5i, declară SDK **27.2**, macOS minim **27.0** și linker **27106.1** în `LC_BUILD_VERSION`. Compilarea Golden Gate R24, separată și contemporană, consemnează `clang-2100.4.1.1` cu acest SDK și un wrapper local. Aceasta identifică familia candidată de compilator. Bonul producătorului trebuie să lege exact wrapperul și compilatorul de r5h/r5i. [Bonul identității](../../golden-gate/build-e/s9-source/evidence/IDENTITY-BUILD.json).

După selectarea toolchain-ului oficial pe gazda de dezvoltare, înregistrează versiunea și build-ul SDK, compilatorul și linkerul. Rulează compilarea offline și compară ambele rezultate cu SHA-256 originale.

```bash
xcrun --sdk macosx --show-sdk-version
xcrun --sdk macosx --show-sdk-build-version
xcrun --sdk macosx clang --version
xcrun --sdk macosx ld -v 2>&1
python3 tools/upstream/prepare.py --check identity-base
bash golden-gate/build-e/s9-source/build-identity.sh
```

## Suprapunerea surselor Golden Gate

Grupul `hao-overlay` reface fișierele nemodificate din [lythka/hao la eb2beab7](https://github.com/lythka/hao/tree/eb2beab7d468c1d9b96c7e028fb09da503cbbec5), repository cu ID `1453192224`. Arborele Git este fixat. Fiecare destinație are propriul SHA-256 și bit executabil verificat. Sunt incluse mutările verificate față de structura originală. Modificările proprii Golden Gate rămân urmărite în acest checkout. Git ignoră doar căile pregătite explicit. Grafica protejată, dovezile istorice, notificările și fișierele de pornire care trebuie distribuite direct prin Git rămân urmărite.

Pregătește grupul înainte de release-cut, pipeline sau tutorialele care cer arborele complet. Verificarea offline folosește același manifest:

```bash
python3 tools/upstream/prepare.py --sources /cale/intrări hao-overlay
python3 tools/upstream/prepare.py --check hao-overlay
python3 pipeline/release-cut --dry-run pipeline/assemblies/mbp92-26B131.json --json
```

Intrarea `in_checkout` din release păstrează repository-ul, commitul, calea upstream și digestul fișierului pregătit. Release-cut citește manifestul din Git HEAD și verifică octeții locali, modul și digestul explicit din lock, dacă există. Pregătirea surselor pentru USB copiază intrările locale verificate împreună cu sursele urmărite și exclude cache-ul arborilor de dezvoltare. Pregătește toate dependențele de tip fișier înaintea pachetului USB.

## Închiderea curățeniei generale

[Inventarul de închidere](UPSTREAM-CLEANUP.json) consemnează decizia pentru toate cele 23 de poziții R2 cu filiație neclară. Același grup `hao-overlay` reface încă 21 de surse și declarații de intrare fixate. Notificarea XNU APSL rămâne urmărită. Selectorul gol al setului stock rămâne la calea proiectului, deoarece fișierele upstream de zero octeți au alte roluri. Inventarul consemnează motivul fiecărei poziții păstrate.

Cele 62 de intrări absente din dry-run-ul MBP9,2 moștenit sunt consemnate separat, pe clase de conținut. Ele țin de depozitul local al acelei rulări și includ descărcări de la furnizori și intrări derivate. Recuperarea muncii proprii Golden Gate, dovezile fizice și reproducerea pe MBP9,1 și Core 2 rămân în [SOURCE-CLOSURE](../../golden-gate/source-closure/SOURCE-CLOSURE.json). [Politica de securitate](../../SECURITY.md) separă responsabilitățile proiectului de cele upstream HAO.

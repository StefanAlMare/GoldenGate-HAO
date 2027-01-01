# Golden Gate — cum construiești sursele, pas cu pas

**1 ianuarie 2027 · [ASUS P8Z77-V](ivy-bridge-rx580/README.ro.md) · Golden Gate 27.3.1 (26C91)**

Începeți cu [secțiunea 5](ivy-bridge-rx580/BUILD.ro.md#27-3-1) într-un director nou. Păstrați patch-ul 01. Folosiți versiunile 27.3.1 ale patch-urilor 02–04 în locul celor vechi. Pe un alt Mac Intel am reprodus ambii arbori de surse și [amprentele celor șase biblioteci](ivy-bridge-rx580/VERIFICATION-27.3.1.json). [Comparația pe 27.3](ivy-bridge-rx580/VERIFICATION.json) a acoperit două executabile de nucleu și patru biblioteci. Niciun rezultat nu verifică sistemul complet sau revenirea. Aplicația Installer & Upgrader rămâne privată.

**29–30 decembrie 2026 · Golden Gate 27.3 (26C62)**

[Mac Pro 5,1 · FirePro W5100](mac-pro-5-1-w5100/README.ro.md) · [Instalare](mac-pro-5-1-w5100/INSTALL.ro.md) · [Reparații](mac-pro-5-1-w5100/REPAIRS.ro.md) · [Compilare și limite](mac-pro-5-1-w5100/BUILD.ro.md) · [Dovezi](mac-pro-5-1-w5100/EVIDENCE.json)

Aplicați 01–03 peste HAO și 04–06 peste hao-runtime în ordinea indicată, fără suprapunerea seriei ASUS sau E3. Arborii sursă au fost verificați. Runtime-ul complet nu a fost recompilat pe Mac din export. Imaginea și instalatorul rămân private.

[Installer E2 · De la USB virtual la desktop](installer/e2-source/STATUS.ro.md) · [Compilare, testare și revenire](installer/e2-source/BUILD.ro.md) · [Cronologie](installer/CHRONOLOGY.ro.md) · [Dovezi](installer/e2-source/EVIDENCE.json)

Exclusiv VM. Au fost necesare OpenCore separat și o repornire. Eliberarea dispozitivelor a eșuat la două verificări simulate de siguranță.

[MacBookPro9,1 · S26 · investigație încheiată](build-e/s26-source/README.ro.md) · [Istoric complet](build-e/s26-source/HISTORY.ro.md) · [69 de patch-uri](build-e/s26-source/PATCHES.ro.md) · [Compilare și verificare](build-e/s26-source/BUILD.ro.md) · [Dovezi](build-e/s26-source/EVIDENCE.json)

Cele 37 de patch-uri reconstruiesc exact arborele sursă L18. Reproducerea binarului pe alt Mac și reconstruirea integrală a imaginii S5 depind de intrările descrise în ghid.

**Istoric până la S24**

[MBP9,1 S24 · SATA intern](build-e/s23-source/README.ro.md) · [Compilare, integrare, verificare și revenire](build-e/s23-source/BUILD.ro.md)

S24 · Sursa L17 a fost reprodusă. Biblioteca Wi-Fi x86_64 coincide octet cu octet. SDK 26.5 nu poate compila întregul L17, iar r5k compilat local diferă de exemplarul raportat.

[English](BUILD-GUIDE.md) · [Acasă](../README.ro.md)

[S10 · compilare, verificare și folosire](build-e/s10-source/BUILD.ro.md) · [Construirea și verificarea artefactelor MBP9,1 S8](build-e/s8-source/STATUS.ro.md#fișiere-și-verificare) · [Reproducerea offline a scripturilor S9 MBP9,1](build-e/s9-source/BUILD.ro.md)

Acesta este ghidul de intrare pentru oricine dorește să înțeleagă și să compileze componentele proiectului, inclusiv fără experiență anterioară cu HAO. Compilarea produce fișiere într-un director nou; nu instalează macOS, nu modifică EFI și nu demonstrează funcționarea pe hardware. Etapele istorice rămân documentate chiar dacă nu au un kit complet.

[Dependențe oficiale și verificare offline](../tools/upstream/README.ro.md)

## 1. Pregătește calculatorul

Folosește un Mac gazdă de dezvoltare, cu Xcode sau Command Line Tools și SDK-ul macOS obținut legal de la Apple, Git și Python 3.12+. Nu schimba toolchain-ul de pe sistemul Golden Gate țintă. Deschide Terminal. Comenzile pornesc dintr-un director în care ai drept de scriere.

```sh
git clone --branch golden-gate/mbp91-stage-1 https://github.com/StefanAlMare/GoldenGate-HAO.git
cd GoldenGate-HAO
ROOT="$(pwd -P)"
xcrun --find clang
xcrun --sdk macosx --show-sdk-path
python3 --version
git --version
python3 tools/upstream/prepare.py
python3 tools/upstream/prepare.py --check
```
Dacă lipsește o unealtă, oprește-te și instaleaz-o pe gazda de dezvoltare. Pentru reproduceri istorice, ghidul fiecărei etape indică SDK-ul și contractul original; nu presupune că ultima versiune Xcode produce aceiași octeți.

## 2. Alege etapa

| Etapa | Ce poți construi / verifica | Ghid |
|---|---|---|
| A/B | Istoric boot, desktop și stabilizare; nu există încă un build complet reproductibil din surse | [A](ISTORIC-A-B.md) · [B](REGISTRU-TEHNIC-B.md) |
| C | Patch sursă livepatch / compresie, matricea toolchain; fără imagine C redistribuită | [Build C](build-c/BUILD.ro.md) |
| D | Referință de regresie; surse parțiale recuperate în E, nu un installer D | [Cronologie](build-e/CHRONOLOGY.ro.md) · [Lacune](source-closure/README.ro.md) |
| E/R3 | Reconstituire sursă HAO, 5 patch-uri, compilare izolată | [R3](build-e/r3-source/BUILD.ro.md) |
| E/R4 | Framebuffer și ingress; ingress necesită intrări locale autorizate | [R4](build-e/r4-source/BUILD.ro.md) |
| E/R6E | Sursă R3 + 06, constructor cache istoric | [R6E](build-e/r6e-source/BUILD.ro.md) |
| E/S3, K1g | L1, adaptor și Kepler; S3 acceptat delimitat, K1g neacceptat | [S3/K1g](build-e/s3-k1g-source/BUILD.ro.md) |
| E/S4 | L2 și adaptor candidat; neinstalat | [S4](build-e/s4-source/BUILD.ro.md) |
| Core 2 | R6H / C2-L6 / K1k | [R6H](core2/r6h-source/BUILD.ro.md) |
| Installer / Update | Reconstrucția surselor E2 și instalare virtuală. Update și OTA rămân necalificate. | [Installer](installer/README.ro.md) · [Arhitectură](governance/ARCHITECTURE.ro.md) |

## 3. Verifică sursele, apoi compilează

În checkout, rulează verificatorul de mai jos pentru materialele publice R1 și aliasurile R2. Un alias este un fișier identic păstrat sub altă cale pentru a evita duplicarea. Verificarea SHA-256 nu este o probă funcțională.

```sh
python3 golden-gate/build-e/reproduction/verify_public_intake.py
```
Apoi urmează exclusiv ghidul etapei alese. Dacă un pas eșuează, nu continua cu instalarea. Salvează comanda, ieșirea completă, SHA-256, arhitectura și versiunile clang/SDK. `file` identifică tipul fișierului; `shasum -a 256` îi identifică octeții. Un hash diferit poate proveni din toolchain sau semnare; nu dovedește echivalență.

**Regulă permanentă de publicare:** fiecare etapă trebuie să lege afirmația de sursă, ordinea de construire, intrările, rezultat și verificarea disponibilă. Separăm codul recuperat, compilarea raportată, testul izolat și acceptanța fizică. Materialele Apple, EFI, SimpleBCM restricționat și datele private nu se redistribuie. Consultă [registrul de completare a surselor](source-closure/README.ro.md). Nu rula scripturi istorice direct pe un disc funcțional.

**Baza funcțională actuală:** Pornește de la [ACTIVE-BASELINES](source-closure/ACTIVE-BASELINES.ro.md). Verifică domeniul acceptat, delta efectiv instalată și pragurile deschise de sursă/compilare/recuperare înainte de instrucțiunile componentelor. Lacunele doar istorice nu blochează dacă nu sunt necesare producătorului activ.

[Trasee de reproducere pe funcții](source-closure/FUNCTIONAL-REPRODUCTION.ro.md)

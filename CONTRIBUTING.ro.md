# Contribuții la Golden Gate — HAO

> **Regulă canonică obligatorie — 14.12.2026:** [GG-ARCH-COMUN-3.0-R2](golden-gate/governance/ARCHITECTURE.ro.md#gg-arch-comun-3-0-r2) și [GG-GOV-INSTALLER-USB-R1](golden-gate/governance/PUBLICATION-POLICY.ro.md#gg-gov-installer-usb-r1). Installer USB & Update — Strategy este direcție activă sub proiectantul șef, fără Work/Codex. Instalarea directă cu imagine utilizabilă, inclusiv neaccelerată, precedă cercetarea MetalPluginName. R2 înlocuiește R1; GG-ARCH-2.3, E0 și GG-PUB-1.0 rămân obligatorii.

[English](CONTRIBUTING.md)

**Citește mai întâi:** [AGENTS.ro.md](AGENTS.ro.md), [GG-ARCH-2.3](golden-gate/governance/ARCHITECTURE.ro.md) și [foaia de parcurs](golden-gate/governance/ROADMAP.ro.md) de pe ramura implicită actuală. Regulile de proiect aprobate de proprietar guvernează adaptarea noastră, inclusiv compatibilizare prin HAO și OpenCore/EFI conform contractului, intrări OCLP originale imuabile, fără scrieri EFI automate, operațiuni autorizate exclusiv pe destinație și validare independentă. Respectă [protocolul checkpoint](golden-gate/governance/HANDOVER.ro.md) și menține documentația proiectului bilingvă.

**Regulă obligatorie de dezvoltare:** detectează și reconciliază dinamic ținta și versiunile autorizate. Nu folosi UID/GID, UUID, hash-uri sau revizii istorice drept blocaje permanente. Reutilizează dovezile și testează proporțional cu riscul; continuă lucrările independente sigure. Respectă verificările reale de autorizare, integritate și compatibilitate conform contractului.

**Condiție esențială:** fiecare raport semnificativ trebuie să includă acțiunea tehnică recomandată pentru progres, nu doar constatările. La blocaje, propune o corecție, un test diferențiator ori o alternativă motivată. Execută acțiunile utile autorizate sau livrează un handover utilizabil; nu repeta teste și rapoarte fără valoare nouă.

Ghidul HAO moștenit și politica de dovezi sunt păstrate mai jos și în [versiunea engleză](CONTRIBUTING.md). Contractul de arhitectură guvernează adaptarea noastră dacă o instrucțiune veche specifică builderului necesită clarificare; interdicția istorică asupra modificărilor nesigure ale discurilor gazdei nu constituie autorizare de scriere pe destinație.

## Ghid HAO de dezvoltare moștenit

Sunt binevenite rapoartele de erori și pull request-urile. Precizează build-ul macOS, hardware-ul și rețeta exactă a imaginii folosite, deoarece majoritatea problemelor depind de toate trei.

## Mediul de dezvoltare

În fluxul upstream, maintainerii lucrează pe un Mac Apple Silicon cu Xcode Command Line Tools, Python 3.14 și QEMU (pentru testele de boot); construirea imaginilor folosește builder VM și intrările din [docs/inputs.md](docs/inputs.md), iar construirea propriilor resurse din sursă necesită Xcode 27. În acel flux, utilizatorii nu au nevoie de acestea: o versiune publicată construiește installerul USB cu `hao`, fără Apple Silicon sau mașină virtuală ([fluxul builderului](docs/builder-path.md)). Aceasta descrie upstream, nu disponibilitatea unui installer universal Golden Gate validat.

## Teste

Testele pe gazdă utilizează fixture-uri și nu pornesc VM-uri, nici nu ating discurile:

```sh
python3.14 -I -B -m unittest discover -s pipeline/tests
python3.14 -I pipeline/patches.py check
```

Fiecare instrument și patch cu director `tests/` (sau `test.sh`) documentează propria comandă în README; rulează suitele pentru codul modificat. Apoi construiește o imagine și pornește-o în [QEMU](tools/qemu-vm/README.md) înainte de testarea pe hardware, conform fluxului upstream și autorizării primite.

## Modificarea unei corecții

O corecție este o rețetă din `patches/` împreună cu sursa care construiește intrările acesteia. [patches/README.md](patches/README.md) descrie formatul. Pe scurt:

- Incrementează `revision` în `patch.json` al corecției și adaugă o linie în secțiunea `## Revisions` din README-ul său.
- Setează `validated` la `false` până când un test de boot dovedește noua revizie și începe secțiunea `## Validation` din README cu `NEEDS VALIDATION`.
- Regenerează trackerul cu `python3.14 -I pipeline/patches.py tracker`.
- Menține datele specifice versiunii (build-uri OS, modele, hash-uri) în rândurile de intrări, ținte și `patch.json`, nu în codul pipeline-ului.

## Reguli

- Nu publica în Git binare Apple, IPSW-uri sau conținut de installer, kerneluri, cache-uri sau fișiere mai mari de 1 MB. Păstrează-le în `store/` și consemnează SHA256 într-un rând de intrare.
- Nu rula pe gazdă instrumentele de formatare sau modificare APFS (`newfs_apfs`, `apfs_*`); fluxul builder upstream le rulează exclusiv în VM. Operațiunile destinației reale necesită autorizare specifică potrivit contractului.
- Semnează ad-hoc fiecare binar x86_64 construit înaintea executării (`codesign -s - FILE`).
- Nu lansa pe gazdă aplicații GUI construite pentru țintă.
- Păstrează sursele terțe cu licența lor și enumeră-le în `NOTICE.md` al instrumentului respectiv.
- Repository-ul este public: `pipeline/tests/test_private_references.py` eșuează la identificarea căilor către repository-uri private sau directoare home.

## Mesaje de commit

Precizează ce s-a schimbat și de ce, și încheie cu o linie `Tested:` care indică ce ai rulat efectiv.

## Golden Gate C: adăugarea dovezilor verificate MacPorts și Xcode

[Convenția de dovezi a etapei C](golden-gate/build-c/README.ro.md) distinge PASS fizic, PASS raportat de operator, în desfășurare și în așteptare. Pentru actualizarea inventarului de pachete, colectează mai întâi `port installed` și lista solicitată de pe **Golden Gate C** real (nu Tahoe), folosind [scriptul read-only](golden-gate/build-c/collect-macports.sh); elimină datele private din rezultat, apoi adaugă versiunea, revizia, variantele, arhitectura, starea de construire/activare și rezultatul unui smoke test real în [ports.csv](golden-gate/build-c/ports.csv). Actualizează [MACPORTS.md](golden-gate/build-c/MACPORTS.md) și echivalentul românesc numai atunci când se schimbă dovezile. Nu marca fiecare dependență drept testată doar pentru că este instalată. **24 noiembrie 2026:** inventarul operatorului de 15/15 BASIC și 173 porturi active este consemnat în [dovada originală](golden-gate/build-c/evidence/macports-basic-20261124.md) și [ports.csv](golden-gate/build-c/ports.csv). Instalarea/activarea nu dovedește proveniența build-ului din sursă sau certificarea runtime; actualizează aceste coloane doar pe baza testelor separate.

Pentru Clang sau Xcode utilizează OS/build exact, model, versiune instrument și arhitecturile solicitate; păstrează codul de ieșire `xcodebuild`/linker, slice-urile Mach-O (`lipo -archs`) și rezultatul efectiv al execuției. Separă compilarea ARM64 pe Intel de execuția nativă Apple Silicon, respectiv lansarea interfeței Xcode de construirea unui proiect interactiv. Evită publicarea jurnalelor brute din directoarele home, seriilor, binarelor Apple proprietare sau imaginilor de build păstrate în cache.

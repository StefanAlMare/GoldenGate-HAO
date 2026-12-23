# Installer E3 — macOS 27.3 ajunge pe desktop într-un VM

[English](STATUS.md) · [Construire](BUILD.ro.md) · [Delta registrului](REGISTRY-DELTA.json) · [Dovezi](EVIDENCE.json)

**23 decembrie 2026 · MBP91 · doar VM.** macOS 27.3 (26C62), instalat din Recovery cu butonul Golden Gate, a ajuns pe desktop la 02:03, ora locală. Asistentul de configurare s-a blocat la ultimul ecran, iar VM-ul a trebuit repornit manual. **Nu folosiți acest punct pe un disc.**

Rezultatele VM provin din raportul de test. Eticheta MBP91 identifică fluxul de lucru. Acceptarea [S26 pe SATA](../../build-e/s26-source/README.ro.md) rămâne limitată la acel Mac și la 26B131. Codul curat `65333688` nu a fost verificat de la început până la sfârșit. [Etapa E2](../e2-source/STATUS.ro.md) · [Cronologie](../CHRONOLOGY.ro.md) · [Note tehnice](docs/README.md)

## Ce dovedește și ce nu dovedește rezultatul

| Afirmație | Stare |
|---|---|
| Construirea imaginii 26C62 | PASS la rularea 6. Rulările 1–5 au eșuat. |
| Testul de versiune alpha.915 | PASS. Nesemnată, doar pentru VM. |
| Instalare din Recovery, run-15 | Terminată după ce `libffi` a fost pus manual. |
| De la prima pornire la desktop | Atins pe un disc virtual cu reparații de probă, după o repornire manuală. |
| Ramura de sursă curată | Reparațiile sunt refăcute, testele pachetelor au rulat. Rămân trei eșecuri mai vechi. |
| Versiune produsă din ramura curată | **Nefăcută.** Nu există confirmare cap-coadă. |
| Accelerare grafică | Nu se poate testa în acest VM. |
| USB fizic, Mac fizic, partiție, volum APFS, upgrade, OTA | Neexecutate. |

## Ce s-a schimbat de la E2

| Zonă | Schimbare | Registru |
|---|---|---|
| Siguranță | Fluxul din sursă cere un plan acceptat înaintea scrierii. Proprietatea asupra discului se verifică înainte de curățare. Testul public care pica la E2 trece acum în simulare. Folosirea pe dispozitive rămâne oprită. | SRC-096, 098, 099 |
| Detecție | Se văd plăcile PCI din spatele punților, inclusiv GT 650M. | SRC-095 |
| Intrări | macOS 27.3, hao-runtime `d25585f7`, OCLP `feef30bf`, PatcherSupportPkg 2.0.11. | SRC-107, 108, 112 |
| Runtime | 37 de patch-uri MBP91 portate pe runtime-ul nou. Format AOT v12. | SRC-108 |
| Kernel | Reparații remăsurate pe kernelul 26C62. Producătorul raportează că a reprodus Boot KC. Verificarea independentă rămâne deschisă. | SRC-119, 121 |
| Prima pornire | O lungime greșită la memoria partajată producea panică. Tabelele ABI au oprit căderile MenuBarAgent. | ISS-154, 155 |
| Configurare | Alegerea limbii se termină cu un ecran Metal, negru fără GPU. OpenCore furnizează acum `prev-lang:kbd=en-US:0`. | SRC-129 |
| Fișiere OCLP | Stratul se generează din selecția motorului OCLP. Pentru MBP91 este identic, octet cu octet, cu rândul verificat. | SRC-134, 135 |

## Ce lipsește înaintea versiunii următoare

- Se scot profilurile și țintele fixe pe model. Din 43 de legături cu o singură versiune macOS, 41 mai au nevoie de generatoare.
- Reparațiile MBP91 „narrow-result” trebuie generate pe țintă. Astăzi nu se aplică pe 27.3 (ISS-159).
- Pasul care construiește cache-ul Golden Gate după prima pornire trebuie integrat (ISS-158).
- Se trece de la OCLP `feef30bf` la `bc165017` cu PatcherSupportPkg 2.0.12, conform deciziei proprietarului.
- Plasa de siguranță pentru asistent și setarea discului de pornire trebuie confirmate în VM. Există doar în sursă (SRC-137, 138).
- Urmează o nouă construire din ramura curată și confirmarea în VM.

## Schimbare upstream de analizat

OCLP main a ajuns la [`bc165017`](https://github.com/dortania/OpenCore-Legacy-Patcher/commit/bc1650174849c0ff09a462b8bf1e997524d27d13) pe 22 decembrie și cere PatcherSupportPkg 2.0.12. Commit-ul [`567d4361`](https://github.com/dortania/OpenCore-Legacy-Patcher/commit/567d4361dcb220806b72b0bbddc291dd3214785f) înlocuiește patch-urile de sistem pentru Wi-Fi Broadcom modern cu un daemon de coexistență și un kext nou, `LegacyWiFiCompat`. Placa BCM43602 montată în MacBookPro9,1 de referință face parte din acel grup, deci selecția înregistrată, cu 8 seturi și 31 de operații, este valabilă doar pentru `feef30bf`. Root patch-urile și EFI-ul trebuie să vină din același commit OCLP. Concluzia vine din citirea sursei, nu dintr-o rulare.

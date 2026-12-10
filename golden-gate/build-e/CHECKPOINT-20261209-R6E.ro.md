# Build E / R6E — checkpoint de dezvoltare fizică

[Construire pas cu pas](r6e-source/BUILD.ro.md) — surse, cerințe, comenzi, rezultate și limite.


[English](CHECKPOINT-20261209-R6E.md) · [Build E](README.ro.md) · [Surse](r6e-source/README.ro.md) · [Dovezi](r6e-source/EVIDENCE.ro.md) · [Restanțe](r6e-source/RESEARCH.ro.md)

**9 decembrie 2026, 16:52 EET · MacBookPro9,1 · macOS 27.2.1 / 26B131.** Handover executor și observații fizice raportate de proprietar, auditate de Installer. Referința desktop funcțională este snapshotul `46C43500` cu Cryptex R6E, nu certificare generală de compatibilitate sau release.

## Schimbări de la R4

| Etapă | Rezultat fizic/tranzacțional raportat |
|---|---|
| R5 faza 2 | Provider Metal duplicat pe disc înlocuia providerul din cache; regresie icoane, widgeturi și Safari. Revenire la faza 1; `224990E0` raportat echivalent cu `AC9DC9AB`. |
| R5B | G5 integrat în shared cache, fără root pe disc; `473967BD`; framebuffer cu DSGUARD r3 și CPUGUARD r1. Proprietarul confirmă Configurări Safari, icoane/widgeturi, straturi Vremea și Spotlight. |
| R6C | Snapshot `46C43500`; GENRES-BARE instalat; provider nou cu exporturi native. Regresie fundal/cameră asociată `_MTLCopyAllDevicesWithObserver` și `_tlv_bootstrap_error`. |
| R6D | Eliminată o redirecționare, dar patru sloturi GOT interpose rămase; regresia persistă. |
| R6E | Eliminată interpunerea restantă, păstrate 24 sloturi de referință; același snapshot System. Fundal și detectarea camerei recuperate; Safari și desktop confirmate. Rămân erori CMIO, AirDrop și servicii de fundal. |
| Data / lansator | Garda NTFS r3 instalată, montare BOOTCAMP confirmată; Xcode LS-SLICE r2/r2b recuperează icoanele pop-out/documente. |

[Handover complet original](r6e-source/export/docs/GG-MBP91-Handover-ChatGPT-20261209-R1.md) · [Acceptanța R5B](r6e-source/export/reports/r5b/Acceptare-20261208-192418.txt) · [Construire R6E](r6e-source/export/reports/r6/Construire-R6E-20261209-003007.txt) · [Instalare R6E](r6e-source/export/reports/r6/Instalare-R6E-20261209-010219.txt) · [Acceptanță R6E](r6e-source/export/reports/r6/Acceptare-20261209-021413.txt).

## Identitatea instalată raportată

| Componentă | Stare |
|---|---|
| Snapshot System | `46C43500-3C25-4BA6-BC7B-3854F0517665` |
| Cryptex | `a7708f623227570d8aafabbb899f4b8500aa02faae1f0e46bc720a2919e28836`; cache `65AAF8BC-C21A-3473-8D00-C7D140F89B39` |
| Provider în cache | `ea40049d` / `41549E3B`; fără redirect/interpose WithObserver |
| Runtime HAO | `17cf46cb` — upstream `e0422273`, R3 + 06 |
| Identitate | `208e1ed1` (r5e) |
| Framebuffer / ingress | `a2a23150` / `c79544cf`; lowerer `50d01dad` |
| ObjC gap | `d8c87c04` |
| Data | definiții `577094c7`; LS-SLICE r2/r2b; gardă NTFS r3 `b32050d4`; toolchain r2 |

Vezi [starea structurată reconciliată](r6e-source/INSTALLED-STATE.json). Cele 958 fișiere AOT de la R4 sunt reper istoric; inventarul curent după schimbarea runtime-ului nu este demonstrat de export.

## Acceptanță și limite

Probe fizice brute R5B: 36 PASS / 4 FAIL / 5 NOT_VERIFIED. Executorul atribuie patru FAIL grafice incompatibilității probei de pe disc cu rutarea prin cache. Comanda integrală a încheiat ulterior FAIL din cauza întreruperii conexiunii; confirmările fizice specifice ale proprietarului sunt separate. Acceptanța brută R6E: 46 PASS / 6 FAIL / 6 NOT_VERIFIED. Există crash-uri reale CMIO, sharingd și WallpaperAgent; alte erori privesc ipotezele instrumentului sau verificări combinate. Nu reclasificăm numărătoarea brută. Verificarea root Xcode ulterioară: 5/0. Șapte probleme locale raportate închise/acceptate, inclusiv MenuBarAgent fără patch. Inventar local: 55 probleme, 24 intervenții contabilizate; nu procent de compatibilitate.

Spotlight returnează rezultate (819 aplicații în bonul R6E), cu hybridsearchd dezactivat ca limitare reversibilă aprobată. OBJC-GAP include modificarea load-command aprobată explicit în feliile x86_64 a două servicii Spotlight. Modificările Xcode LS-SLICE sunt adaptări aprobate și înregistrate; nu autorizează modificări Apple arbitrare. OCLP/PSP rămân raportate originale; EFI este al proprietarului. Sistemul este instalare hibridă HAO, nu instalare Apple standard cu sigiliu original.

## Restanțe și recuperare

USDZ/Quick Look 3D, ciclul CMIO, AirDrop, Rețea în bara Finder, crash-uri Swift de fundal, compilare Metal, ruta de compilare Xcode și diagnosticul Python stub-binder rămân deschise. S2 cameră calificat privat, neconstruit și neinstalat. [Cercetare și pașii următori](r6e-source/RESEARCH.ro.md). Limitarea HEVC video rămâne distinctă de apelurile obișnuite iPhone. Rămân calificări hardware, NTFS și recuperare completă.

Ruta de revenire raportată: Cryptex R6E → Cryptex R5B compatibil `1c47f2ca`, apoi System `473967BD` dacă este necesar. Verifică starea reală System/Data/Preboot și perechea provider/identitate înaintea revenirii. Referințele R4/R3 rămân consemnate; snapshotul fazei 2 eșuate `9C25E00B` a fost eliminat de executor. Rollback-ul coerent complet nu a fost exercitat independent. Nu executa scripturile istorice pe discuri arbitrare. [Completarea surselor](../source-closure/README.ro.md) rămâne deschisă.

# Cercetarea tehnică rămasă — 9 decembrie 2026

[English](RESEARCH.md) · [Checkpoint](../CHECKPOINT-20261209-R6E.ro.md) · [Index surse](README.ro.md)

## USDZ / Quick Look

CoreUSDEdit translatat traversează către tipuri C++ OpenUSD native cu layouturi libc++ incompatibile, inclusiv `std::string` și RTTI. Cele șapte probe și patch-urile 08–14 sunt păstrate; niciunul nu este instalat. [Bonul r7](export/reports/usdz/punte-20261209-164603/raport.txt) arată crash guest `libusd_ms+0x1223ae8`, adresa 0xd8 după 46 s. Patch-ul 13 de notificare dyld guest a avut zero înregistrări observate. Domeniul USD extins a mutat 63 de framework-uri Preview pe guest înainte de USDZ; ulterior au fost raportate 62 copii native, deci reducerea duplicatelor ObjC nu demonstrează singură unicitatea stării C++. Proba privată nu avea nici biblioteca Kepler așteptată relativ la identitate.

Următorul pas: simbolizează defectul existent, selectează imaginea CoreUSDEdit exactă, inspectează secțiunile de inițializare și înregistrările dyld din Apple 26B131, apoi califică o scenă USD minimală. [Implementarea constructorilor Darwin în OpenUSD upstream](https://github.com/PixarAnimationStudios/OpenUSD/blob/9b0c13b2efa6233c8a4a4af411833628c5435bde/pxr/base/arch/attributes.cpp) este referință, nu dovadă a implementării Apple. Evită extinderea necontrolată a domeniului guest. Păstrează Preview PDF/imagini și ambele GPU-uri. [Patch-uri cercetare](export/libhao/ramura-usdz/) · [Toate cele șapte rapoarte](export/reports/usdz/) · [Instrumentare](export/tools/usdz/).

## Cameră și AirDrop

[Calificarea S2](export/reports/etapa2/S2-Calificare-20261209-131845.txt) raportează garda GL r4 și identitatea trecute în probe private. Cryptex S2 nu a fost construit sau instalat. Păstrează runtime-ul actual dacă nu se demonstrează dependență; verifică toate traseele de redirecționare/fixup și recuperarea înaintea autorizării. Recuperarea detectării camerei nu este reparația ciclului CMIO.

AirDrop încă eșuează după acceptare; GENRES-BARE instalat este insuficient. Incompatibilitatea reprezentării `(any Error)??` motivează [ERRBOX-XI](export/libhao/ramura-airdrop/08-ERRBOX-XI-r1.patch). Conservă ownership și semantica Optional; primul fixture a eșuat înaintea compilării. Cele două patch-uri numerotate 08 sunt ramuri distincte, de reconciliat înaintea combinării.

## Alte probleme și calificări deschise

- Rețea în bara Finder: [comparația](export/reports/retea/) confirmă Bonjour și Go → Rețea. Mesajul NetworkBrowser nu este cauză demonstrată; folosește diagnosticul Finder pregătit, doar citire.
- Sarcini Swift de fundal: crash-uri guest WallpaperAgent și findmylocateagent; citește diagnosticul autorizat. Compilator Metal: investighează cererea efectivă Vremea și ruta GeForceAIRPlugin/LLVM, nu alt patch global speculativ.
- Xcode: icoanele uneltelor recuperate fizic, dar Command+B/xcodebuild/SwiftPM nu sunt toate funcționale. Candidatul Python stub-binder 07 este neinstalat.
- SecurityAgent, pipeline NVIDIA intern, USB FAT/EFI și NTFS hot-plug/Eject, restart/cold boot și recuperare coerentă necesită acceptanță delimitată. HEVC FaceTime video și hub Elgato sunt limitări acceptate/amânate. Pauza inițială Metal nu s-a reprodus în R6E.

Niciun runtime, cache sau candidat nou nu a fost activat prin publicare. Installerul și actualizarea nativă rămân obiective deschise.

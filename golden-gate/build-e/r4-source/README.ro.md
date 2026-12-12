# R4 — cod sursă, referințe de compilare și dovezi

[English](README.md) · [Checkpoint fizic](../CHECKPOINT-20261208-R4.ro.md) · [Fundația R3](../r3-source/README.ro.md) · [Pagina principală](../../../README.ro.md)

**8 decembrie 2026 · MacBookPro9,1 · 26B131 · snapshot raportat `0EAC206B`.** Export verificat pentru cercetare, **nu installer sau pachet binar gata de aplicare**. Diferența sursă originală este păstrată; seria și modulele R3 rămân fundația, fără duplicarea lor aici.

## Începe aici

Din rădăcina repository-ului, cu Python 3.12 sau ulterior:

```sh
python3 tools/upstream/prepare.py hao-runtime-e0422273 hao-runtime-f3abab48 fat-exfat
python3 golden-gate/build-e/r3-source/verify-export.py
python3 golden-gate/build-e/r4-source/verify-export.py
```

Utilitarele citesc sursele locale, compară dimensiunea și SHA-256 și nu schimbă sistemul. [Fragmentul XML istoric macFUSE](source/storage/ntfs/GG-OC-KernelAdd-macfuse.plist) a fost recuperat cu SHA-256 original. Este un exemplu de arhivă. [Inventarul R4](SOURCE-INVENTORY.json) identifică hash-urile originale și ale copiei publice, căile, proveniența și starea. Fișierele originale de cod/configurație sunt identice octet cu octet cu intrările verificate; scripturile istorice și jurnalele sunt marcate separat când au fost anonimizate. Dovezile originale și comentariile codului păstrează limba consemnării; explicațiile în engleză și română sunt în pagini separate.

## Corespondența surse–rezultate

| Reparație sau adaptare | Sursă / contract de compilare | Dovadă |
|---|---|---|
| Coerența bufferelor NVIDIA | [BufCoherence.m](source/graphics/K1f-bc/BufCoherence.m), [activare Kepler](source/graphics/K1f-bc/KeplerHAO.m), [test buffere](source/graphics/K1f-bc/p12.m), [test lifetime](source/graphics/NV-Dupa/bclife.m) | [P10](evidence/Raport-NVFLICKER-P10-20261207-230153.txt), [P12](evidence/Raport-NVFLICKER-P12-20261207-232720.txt), [test binare instalate](evidence/Raport-R4-NV-Dupa-20261208-013149.txt) |
| Integrare ingress WindowServer | [ws_bufcoh.c](source/graphics/K1f-bc/ingress/ws_bufcoh.c), [antet](source/graphics/K1f-bc/ingress/bc_ingress.h), modul comun și sursele WSG R3 | [Compilare](evidence/Raport-R4-K1f-bc-20261207-234953.txt), [fizic](evidence/Dupa-R4-complet-20261208-010057.txt) |
| Garda texturilor legacy | [TexGuard.m](source/graphics/K1f-tg/TexGuard.m), [integrare](source/graphics/K1f-tg/KeplerHAO.m), [test](source/graphics/K1f-tg/tgtest.m), [test separat](source/graphics/NV-Dupa/tgsplit.m) | [Calificare](evidence/Raport-R4-K1f-tg-P13b-20261207-183739.txt), [test instalat](evidence/Raport-R4-NV-Dupa-20261208-013149.txt); schimbarea stratului Vremea rămâne deschisă |
| Orientarea interfeței | [Definiții active](source/definitions/26B131-4.haodefs), [preimagine R3](source/definitions/26B131-3.haodefs.predecesor), [comparație definiții și integrare](historical/scripts/GG-SNAPSHOT-R4.command.txt) | [A doua pornire](evidence/Dupa-R4-scurt-20261208-021247.txt); generator restant |
| FAT32/exFAT/EFI | [Fișiere inițiale upstream MIT](https://github.com/lythka/hao/tree/eb2beab7d468c1d9b96c7e028fb09da503cbbec5/patches/golden-gate-fat-kext-mount), [referință reconciliere Data](historical/scripts/GG-FSKIT-F-R1.command.txt) | [Bon fizic](evidence/F-R1--verifica-20261207-204338.txt) |
| NTFS prin macFUSE | Configurație de pornire nepublicată, [sursă daemon — corecție candidat](source/storage/ntfs/gg-ntfsd.c), [referință integrare](historical/scripts/GG-NTFS-AUTO-R2.command.txt) | [Probă macFUSE](evidence/NTFS-MF-P1-20261207-205921.txt), [montare BOOTCAMP păstrată](evidence/Dupa-R4-complet-20261208-010057.txt); preimaginea exactă a daemonului instalat lipsește |
| Xcode Command-B | [Mediu lansare offline](historical/scripts/GG-XCODE-SWBENV-Offline-R1.command.txt), [diagnostic](historical/scripts/GG-XCODE-CmdB-Diag.command.txt) | [Bon aplicare](evidence/Xcode-SWBENV-Offline-R1-aplicare-20261208-002639.txt), [Build Succeeded](evidence/Dupa-R4-complet-20261208-010057.txt) |
| Tranzacție fizică | [Referință tranzacție istorică](historical/scripts/GG-SNAPSHOT-R4.command.txt), [referință acceptanță](historical/scripts/GG-SNAPSHOT-R4-Dupa.command.txt) | [Preflight](evidence/Snap-R4--preflight-20261208-004356.txt), [aplicare](evidence/Snap-R4--apply-20261208-004832.txt), [prima](evidence/Dupa-R4-complet-20261208-010057.txt) și [a doua pornire](evidence/Dupa-R4-scurt-20261208-021247.txt), [corecție](evidence/Dupa-R4-complet-20261208-010057-CORECTIE.txt) |

## Compilare pe calculator de dezvoltare, nu pe un volum de sistem

Exportul R3 public conține encoderul Kepler și antetele, sursele texturilor Vremea și arborele WSG necesare construirii R4. Cele 15 amprente ale fișierelor referite coincid cu SHA-256 cerute de constructorul original R4. [Ghidul de compilare](BUILD.ro.md) și [referința izolată](build-graphics-reference.sh) descriu cele două căi de compilare. Dezvoltatorul trebuie să procure propriul SDK macOS autorizat și artefactele locale necesare pentru linkare. Noua referință izolată este verificată sintactic; compilarea și reproducerea identică prin aceasta nu au fost demonstrate independent. Bonul original și scriptul istoric anonimizat sunt păstrate distinct.

**Nu executa** fișierele istorice `.command.txt` pe un disc activ. Acestea conțin ipoteze tranzacționale, căi și dependențe locale. Studiază-le și implementează descoperirea dinamică a țintei și verificarea precondițiilor în motorul comun. Exportul nu distribuie software Apple, imagini donor, EFI personal, binare terțe sau arhive private de crash-uri.

## Stare activă și lipsuri

Tranzacția R4 schimbă două biblioteci HAO System și definițiile Data; nucleul R3 și AOT sunt reutilizate. Sursa daemonului exportat este corecția pregătită pentru cursa din jurnal, nu reconstrucția demonstrată octet cu octet a daemonului NTFS instalat. macFUSE și ntfs-3g trebuie procurate conform licențelor proprii. Generatorul complet al definițiilor, sursa exactă a lowerer-ului și arborele Swift Build rămân de recuperat. Checkpointul documentează domeniul verificării fizice; rollback-ul integral nu a fost exersat. Safari, depth/stencil Vremea și AirDrop rămân cercetări în curs, nu remedieri active R4 acceptate. Reproducerea la nivel de sursă nu dovedește installer general sau OTA.

## Drepturi și proveniență

Fișierele inițiale FAT/exFAT sunt exact cele din [rețeta upstream MIT a lui lythka](https://github.com/lythka/hao/tree/eb2beab7d468c1d9b96c7e028fb09da503cbbec5/patches/golden-gate-fat-kext-mount), cu [notificarea MIT](../../source-closure/vendor/hao-fat-exfat/LICENSE). Codul și testele Golden Gate păstrează atribuirea și notificările aplicabile repository-ului. macFUSE, NTFS-3G, MacPorts, Swift Build, OpenCore și OCLP sunt dependențe independente; nu revendicăm codul sau binarele lor. Consultă [notificările proiectului](../../LEGAL.ro.md) și [cercetarea externă](../../governance/EXTERNAL-RESEARCH.ro.md).

## Completarea colecției de surse

[Registrul recuperării surselor și al dependențelor fixate](../../source-closure/README.ro.md) inventariază lipsurile proprii și proveniența terță. Rețeta upstream FAT/exFAT completă și testele originale sunt conservate cu licența MIT. Sursele adaptorului Metal ABI și ale gărzii arhivei au fost identificate în exportul existent; bonul ulterior R5ID raportează reproducerea identității instalate. Limitele compilării exacte a lowererului și ale dependențelor locale rămân explicite.

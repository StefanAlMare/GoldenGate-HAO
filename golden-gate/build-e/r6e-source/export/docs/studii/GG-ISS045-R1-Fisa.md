# [MBP91] GG-ISS-045 — pauza de ~3 minute la prima pornire a unei aplicații noi (pista nouă, 08.12 seara)

## Ce schimbă față de fișa de la 04:35
Fișa veche concludea „LIMITARE DOCUMENTATĂ”: compilatorul Intel din PSP (libIGIL-Metal) e pătratic pe un shader mare, iar PSP-ul e exclus. Pista nouă nu atinge compilatorul. Întrebarea devine **de ce se compilează pentru HD 4000**, când ecranul e pe GT 650M.

## Dovezi (deja adunate, nimic repetat)
- OCCPLIST-R3: în aplicația de probă `MTLCopyAllDevices` dă HD 4000 (lowPower=1) și GT 650M (lowPower=0); `MTLCreateSystemDefaultDevice` dă GT 650M. Totuși compilarea de 84 s rulează în libIGIL (Intel).
- OCCPLIST-R2: compilările de 180 s sunt cerute de procesul aplicației (TextMate 4 compilări, una de 180 s; OCC; PlistEdit). Pe GT 650M, prin Kepler/HAO, maximul e ~1 s (g_arm 1029 ms, loginwindow 552 ms, WindowServer 392 ms).
- Importuri (dyld_info): RenderBox, WebCore, QuartzCore, CoreImage, AppKit și SkyLight importă `MTLCopyAllDevices` (unele și `...WithObserver`). Concluzie: cadrele aleg singure GPU-ul „low power” din listă, deci HD 4000.
- ISS-023/042: pe NVIDIA, shaderele RenderBox cer lowerer-ul Kepler. R6C îl aduce în procesele native (GG-KEPLER-NATIVE-ADMIT) și învelește toate cele 3 exporturi de enumerare (NATIVE-EXPORTS).

## Cauza rădăcină
Pe un Mac cu două GPU-uri, cadrele sistemului preferă GPU-ul „low power”. Pe MacBookPro9,1 acesta e HD 4000, iar compilatorul lui e pătratic pe pipeline-ul RenderBox din Tahoe. Rezultatul e ~180 s per aplicație nouă (sau variantă nouă), cu GT 650M liber. GT 650M e oricum GPU-ul ecranului.

## Reparația sistemică: GG-METAL-LOWPOWER-ROUTE r1 (candidat, neinstalat)
- Unde: adaptorul comun libGGMetalABI (stratul GG din cache), în învelișurile `MTLCopyAllDevices` și `MTLCopyAllDevicesWithObserver` din R6C. Acoperă toate procesele: native, HAO, servicii, WebKit GPU.
- Ce face: când lista are un GPU low-power și unul high-power intern, îl scoate pe cel low-power. Cadrele aleg atunci GT 650M, care compilează prin Kepler în ~1 s.
- Neschimbate: `MTLCreateSystemDefaultDevice`, `MTLCreateDeviceWithRegistryID`, dispozitivul ecranului, notificările ulterioare ale observatorului, fișierele Apple/PSP/OCLP.
- Excluse: WindowServer, VTDecoderXPCService, VTEncoderXPCService (motorul media Intel).
- Oprire fără reconstruire: variabila `GG_LOWPOWER_ROUTE_DISABLE` sau fișierul `/var/db/GoldenGate/lowpower-route.off`.
- Depinde de GG-KEPLER-NATIVE-ADMIT (R6C).
- Fișiere: `GG-ISS045-R1/adapter/lowpower_route.h` (nou); 1 linie în `adapter.m`, 2 în `demand.h`, 2 în `native_demand.c`. Baza este R6C (`baza-R6C-adapter.sha256`).
- iMac: se compilează cu flagurile R6C (-Werror). Testul unitar `tests/lpr_unit.m` dă PASS 8/8, iar kill switch-ul e verificat.

## Ce urmează
1. Proba privată pe MacBook, `GG-ISS045-R1-Proba.command` (~5 min, fără instalare), după proba AirDrop. Criterii: GG_E_LPR ROUTED, Kepler armat, compilările aplicației sub 10 s, 0 „Compiler failed”, fără libIGIL, aplicația vie.
2. Dacă e PASS: adaptorul intră în următoarea reconstruire a cache-ului (după R6C sau în locul ei, decizia lui Alex), cu aprobarea pe lista exactă.
3. Acceptanța fizică: prima pornire a unei aplicații terțe noi sub ~10 s.

## Registru
- Problema: GG-ISS-045 trece din „LIMITARE DOCUMENTATĂ” în „CAUZĂ DOVEDITĂ (selecția GPU), REPARAȚIE CANDIDAT”.
- Patch nou (candidat, neactiv): **GG-METAL-LOWPOWER-ROUTE r1**, stratul adaptor comun.

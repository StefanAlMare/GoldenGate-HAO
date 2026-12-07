# -*- coding: utf-8 -*-
PROFILE = {
 "id": "GG-APPLE-MacBookPro9,1", "revizie": "R1 (actualizat la GG-SNAPSHOT-R3)", "data": "2026-12-07",
 "tip": "Mac original Apple",
 "selectie": {
   "regula": "Mac original: model fizic (hw.model / SMBIOS din ROM-ul Apple) ȘI hardware-ul detectat efectiv (ioreg/PCI). Un modul se activează doar dacă dispozitivul lui e detectat; modelul singur nu e suficient.",
   "chei_model": {"hw.model": "MacBookPro9,1", "board-id": "Mac-4B7AC7E43945597E", "an": "Mid 2012, 15\""},
   "verificare": "DE COLECTAT pe 3E52E2F0 (citire): sysctl hw.model, ioreg -l -p IODeviceTree board-id, ioreg PCI vendor/device. Valorile PCI de mai jos sunt cele publice ale modelului, nu încă citite de pe țintă."
 },
 "baza_software": {
   "macOS": "27.2.1 (26B131), dyld cache 262FA161",
   "volum": "GoldenGate-E-R6 (grup 6EE3990C…)",
   "snapshot_pornire": "3E52E2F0-0000-0000-0000-000000000000 (GG-SNAPSHOT-R3, 07.12 15:40; ACCEPTAT FIZIC Dupa-R3 16:09, PASS 51; AOT v10 stabilizat)",
   "snapshot_rollback": "90FEAB55-0000-0000-0000-000000000000 (GG-SNAPSHOT-R1; RTOKEN R3 REDACTED_APPROVAL), apoi BE08ECE5-0000-0000-0000-000000000000 (token REDACTED_APPROVAL)",
   "OCLP": "b36abba (original)", "PSP": "2.0.9 (original)",
   "EFI": "OpenCore + HaoExec 0.3.0 + Lilu 1.7.3 — al proprietarului, separat de profil"
 },
 "nucleu_hao_comun": {
   "descriere": "Independent de hardware. Același pentru orice Mac Intel cu 26B131. Selecție după build macOS și UUID-urile imaginilor.",
   "componente": [
     "/usr/libexec/hao d838eee0 (upstream)",
     "/usr/lib/hao/libhao.dylib d8a7b8c5 (UUID 62007fa8) = HAO upstream e0422273 + seria R3: 01 GG-CORE-XCRUN-MAIN r1 + GG-CORE-DYLD-IMAGE-VERSIONS r2, 02 GG-CORE-ROUTED-DYLD r2, 03 GG-CORE-AGGSPI-ORDER r1, 04 GG-CORE-UNRESOLVED-DATA r1, 05 GG-CORE-SPAWN-ARMPREF r1 (în 90FEAB55: dc4bd934 pe f3abab48)",
     "/usr/lib/hao/libhao_identity.dylib 0c8c395f = upstream + GG-CORE-ROUTED-DYLD (+ cod grafic găzduit temporar: vezi module)",
     "/usr/lib/hao/libhao_swift_compat.dylib (upstream)",
     "/usr/lib/hao/if/: GG-CORE-IF-SWIFTUI-CC r1 (8) + GG-CORE-IF-WEATHERKIT-STACKPACK r1 (1)",
     "GG-I01-HAO-DEFINITIONS r3 (Data: 26B131-3.haodefs 9560842e, cu reparația Dock 21acabfa)",
     "AOT: cache-urile v8 ale libhao f3960130 retrase la R3 (chitanță Data private/var/db/gg-r3-aot-20261207-153703); regenerare automată hao.aot pentru libhao 62007fa8 după primul login (cache, nu patch)"
   ]
 },
 "module_hardware": [
   {"modul":"cpu-intel-ivybridge","dispozitiv":"Intel Core i7 Ivy Bridge (3615QM/3720QM/3820QM), fără AVX2","detectie":"sysctl machdep.cpu.features (AVX1.0 da, AVX2 nu)","stare":"fără rețetă activă","retete":[],"note":"Build E #8 golden-gate-av1-encoder-x86 (NEDOVEDIT) aparține aici."},
   {"modul":"gpu-intel-hd4000","dispozitiv":"Intel HD Graphics 4000","detectie":"PCI 8086:0166; driver AppleIntelHD4000GraphicsMTLDriver (PSP)","stare":"lowerer framebuffer activ (atribuit canonic aici)","retete":["GG-GFX-FB-LOWERER r1 (canonic GG-PATCH-GPU-IVY-FB-001; de reconciliat cu Kepler)"],"note":"Build E #9, #13–#16 (HOLD_PSP_COLLISION) nu se aplică; orice adaptare intră pe rută HAO."},
   {"modul":"gpu-nvidia-kepler","dispozitiv":"NVIDIA GeForce GT 650M (GK107)","detectie":"PCI 10de:0fd5; GeForceMTLDriver 16.0.14 (UUID 8eca20a6)","stare":"ACTIV","retete":["GG-KEPLER-ACTIVATION r1","GG-KEPLER-FRAMEBUFFER (în fișierul K1e)","GG-GFX-FB-LOWERER r1 (încărcat de K1; atribuire de reconciliat)"],"note":"Fișierul libGGKeplerFramebuffer e K1e c3d4a1cd din 3E52E2F0 (înlocuiește K1c 5010f742; conține și GG-LEGACY-METAL-WEATHER r2). DESCHIS, PRIORITATE MAXIMĂ R4: GG-ISS-035 (canonic GG-ISSUE-17) — cu GT 650M ca GPU al ecranului, pâlpâire în zonele transparente și contururi albe la granița transparent/solid. P1 07.12: pâlpâirea e în bară, meniuri, contururi, nu în harta Vremii ⇒ suspectă compoziția WindowServer/QuartzCore pe Kepler (vibrancy/backdrop, dirty regions, load/store), nu coborârea K1; P2 în curs."},
   {"modul":"gfx-legacy-metal","dispozitiv":"orice GPU pe drivere Metal legacy (HD4000, Kepler)","detectie":"driver fără metoda newTextureView…swizzle:, fără ASTC, fără binary archive","stare":"ACTIV parțial","retete":["GG-LEGACY-METAL-ARCHIVE-GUARD r3","GG-METAL-ABI-INGRESS (planificator)","GG-WS-CA-DISPLAY-GUARD r2 (3E52E2F0)","GG-LEGACY-METAL-WEATHER r2 (K1e, 3E52E2F0)"],"note":"Selecție după capabilitatea driverului, nu după model. LIPSĂ: garda generală de descriptori de textură (formatele comprimate ale GPU-urilor Apple, proprietăți fără suport) pentru toate procesele; azi doar ASTC 8×8 în Vremea. Cazul deschis: GG-ISS-033 (harta mare a Vremii), candidat R4."},
   {"modul":"gmux","dispozitiv":"Apple GMUX (comutare HD4000 ↔ GT650M)","detectie":"ioreg AppleMuxControl / gmux ACPI","stare":"fără rețetă; comportament nativ","retete":[],"note":"Interacțiunea cu ordinea de încărcare a driverelor e documentată în ISS-015 (K1 result=6)."},
   {"modul":"wifi-bcm4331","dispozitiv":"Broadcom BCM4331 (802.11n)","detectie":"PCI 14e4:4331","stare":"fără rețetă activă în HAO","retete":[],"note":"HAOWiFiBridge 0.1.2 (kext, EFI) dezactivat de owner. Pictograma Ethernet/Wi-Fi = comportament nativ Apple, FĂRĂ PATCH (ISS-014). Suspect (owner) pentru GG-ISS-034: apelurile FaceTime cu telefonul (Continuity/AWDL), nedovedit."},
   {"modul":"bluetooth-bcm20702","dispozitiv":"Broadcom BCM20702 (USB)","detectie":"USB vendor 05ac/0a5c, IOBluetoothHostController","stare":"neinventariat","retete":[],"note":"Posibil implicat în GG-ISS-034 (descoperirea Continuity prin Bluetooth LE), nedovedit."},
   {"modul":"audio-cs4206","dispozitiv":"Cirrus Logic CS4206 pe Intel 7-series HDA","detectie":"PCI 8086:1e20, AppleHDA layout","stare":"neinventariat","retete":[],"note":"Nicio problemă înregistrată."},
   {"modul":"ethernet-bcm57765","dispozitiv":"Broadcom BCM57765 Gigabit (en0)","detectie":"PCI 14e4:16b4","stare":"nativ, funcțional (R38: en0 primar)","retete":[],"note":""},
   {"modul":"storage-fs","dispozitiv":"SSD/HDD SATA intern (Intel 7-series AHCI) cu partiții NTFS (disk0s3) și exFAT (disk0s6) + EFI FAT; stick-uri USB FAT/exFAT/NTFS","detectie":"diskutil (Type Bundle ntfs/exfat/msdos), /System/Library/Filesystems/*.fs FSImplementation","stare":"FAT/exFAT/NTFS nemontabile prin FSKit (lifs.kext Tahoe 737 vs FSKit 974); protecție istorică fstab ro,noauto (GG-E-DEFER-NTFS-EXFAT-R1, de confirmat pe R3)","retete":[],"note":"GG-ISS-037 / GG-ISSUE-34. Candidat GG-DATA-FAT-KEXT-MOUNT r1 (Lythka, Data, reconciliere + rollback) după GG-FSKIT-R2-Proba. NTFS: protecție fstab generalizată; montarea efectivă după N2-P1. Fără modificarea ntfs.fs/lifs.kext Apple."},
   {"modul":"altele","dispozitiv":"USB 3 xHCI 7-series (8086:1e31), SD BCM57765 (14e4:16bc), Thunderbolt DSL3510, FireWire 800, FaceTime HD, SMC/baterie, tastatură/trackpad","detectie":"ioreg","stare":"neinventariat","retete":[],"note":"Build E #29 deep-sleep-off ține de power/SMC. Camera FaceTime HD: GG-ISS-025 reparat și acceptat în 3E52E2F0 (WSG r2; camera nu mai doboară WindowServer). Deschise: GG-ISS-028 (serviciul camerei cade la ieșirea unui worker) și GG-ISS-034 (apeluri cu telefonul)."}
 ],
 "hackintosh": "Nu se aplică acestui profil. Pentru Hackintosh selecția se face după componentele reale și contractele ABI (driver, UUID imagini, capabilități), nu după SMBIOS."
}

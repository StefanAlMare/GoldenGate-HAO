# GG-C2-HARDWARE-INVENTORY — R1 · CORE2

Intervenție GG-C2-FEASIBILITY-R1 · C2-00 · 08.12.2026, 19:16–19:19 (România).
Metodă: un singur colector read-only (`C2-00/GG-C2-COLLECTOR-R1.sh`, sha256 `0610dedc…ede1`), rulat de Alex prin `ssh USER@REDACTED_HOST 'bash -s'`. Gazda a fost identificată dinamic prin mDNS: `REDACTED_HOST` = REDACTED_IP și REDACTED_IP. Rezultat brut: `C2-00/raw/GG-C2-INVENTORY-RAW-R1.txt` (sha256 `72e8c641…14d0`). Copia pentru partajare, cu dispozitivele Bluetooth asociate, share-ul SMB și numele de utilizator omise: `…-SHARED.txt` (sha256 `c71af8c6…c0ac`). Profil structurat: `GG-C2-HARDWARE-PROFILE.json`.

Ce nu s-a făcut: nu s-a montat EFI (era deja montat de sistem la `/Volumes/EFI`; nu l-am citit), nu s-a folosit sudo, nu s-a scris pe discuri. **Abatere:** sonda CPU R1 a provocat 5 rapoarte de crash `p-2026-12-08-191633*.ips` în contul lui Alex. Curățate de Alex cu `GG-C2-CLEANUP-R2.sh` la 08.12 ~19:25: deleted=5 remaining=0, **PASS** (R1 avea un filtru greșit și dăduse PASS fals). Regula R-C2-01 („zero urme”) a fost introdusă după acest incident. Colectorul R2 (`C2-00/GG-C2-COLLECTOR-R2.sh`, sonda R2 cu porturile de excepție Mach dezactivate și verificare ZERO_TRACES la final) înlocuiește R1 pentru orice reluare; R1 nu se mai rulează.

## A. Procesor — confirmat

**Intel Core 2 Quad Q9300 @ 2.50 GHz, Penryn/Yorkfield 45 nm**, family 6, model 0x17, stepping 7 (C1), microcod 0x705, 4 nuclee / 4 fire, L1 32+32 KB per nucleu, L2 2 × 3 MB, fără L3. Are SSE4.1 și CMPXCHG16B. **Nu are** SSE4.2, POPCNT, AVX, AES, PCLMUL, XSAVE, Invariant TSC sau RDTSCP. MouSSE 0.95 emulează prin trap CRC32, PCMPGTQ și POPCNT (~740 ns/op). Detalii: `GG-C2-CPU-COMPATIBILITY.md`.

## B. Placă de bază, firmware, boot

| | |
|---|---|
| Placă | ASUSTeK **P5Q** (din OpenCore `oem-board`/`oem-vendor`); revizie: NOT_COLLECTED |
| Chipset | Intel **P45** (MCH 8086:2E20, PEG 8086:2E21) + **ICH10R** (LPC 8086:3A16) |
| BIOS | versiune NOT_COLLECTED (SMBIOS-ul e înlocuit de OpenCore). Tipul de firmware (BIOS legacy + bootloader OC vs UEFI) este NOT_VERIFIED; placa P5Q are BIOS legacy AMI |
| Boot | OpenCore **REL-109** (2026-11-08), `\EFI\OC\OpenCore.efi` de pe disk0s1 (SATA ICH10, port 0) |
| SMBIOS | **MacPro7,1** (board-id Mac-27AD2F918AE68F61, producător Acidanthera, firmware raportat 2094.80.5.0.0) |
| boot-args | `-v keepsyms=1 debug=0x100 -nomt_core -lilubetaall alcid=7 shda-lang=ro ipc_control_port_options=0` |
| SIP / ARV | csr-active-config 0x803 (kext signing și fs protections dezactivate); authenticated-root dezactivat; AMFI cu Developer Mode |
| RAM | **8 GB DDR2**, 4 × 2 GB, raportat 1003 MHz; sloturile 4-11 sunt intrări SMBIOS fictive de 1 MB (Acidanthera) |
| ACPI | AppleACPICPU ×4, AppleIntelCPUPowerManagement 222.0.0, ACPI_SMC_PlatformPlugin; tabelele ACPI nu au fost listate (NOT_COLLECTED) |

Topologia PCI/PCIe: PEG x16 → GTX 780 Ti + HDMI audio; ICH10: UHCI ×6, EHCI ×2, HDA, root ports 1C.0/1C.1/1C.5 (FL1100 USB 3.0 pe 1C.1, Atheros L1e pe 1C.5), punte DMI-PCI 1E.0 → PLX PEX8112 → Fenvi BCM94360, FireWire FW323, SATA AHCI 1F.2, SMBus 1F.3.

## C. Placă video — confirmat NVIDIA Kepler

**NVIDIA GeForce GTX 780 Ti**, **GK110B** (Kepler), PCI 10de:100a rev a1, subsystem 1043:0010 (ASUS), **3 GB** VRAM, VBIOS **80.80.34.00.10**, PCIe x16. La colectare legătura era la 2,5 GT/s, deși P45 suportă 5 GT/s; poate fi coborâre de frecvență în repaus (NOT_VERIFIED). Accelerare completă: Metal 2 prin GeForceMTLDriver (OCLP „Nvidia Kepler”, drivere Big Sur 12.0 Beta 6, AIR plugin 3802) și GL prin GeForceGLDriver. Două monitoare: Philips 221V 1920×1080@60 (principal) și DELL P1913S 1280×1024@75 (DisplayPort).
Reutilizare Build E R4: aceeași familie ca GT 650M de pe MBP9,1 (GK107), dar cip diferit (GK110B, alt Hal și altă configurație). Reparațiile R4 Kepler/Metal sunt candidate, nu validate (NOT_TESTED).

## D. Alte componente

| Componentă | Identificare | Driver |
|---|---|---|
| SATA | ICH10 AHCI 8086:3A22, 3 Gb/s | Apple AHCIPort (nativ) |
| Disc | Verbatim Vi550 S3, 1,02 TB SSD, SMART Verified, TRIM | — |
| USB | ICH10 UHCI/EHCI; Fresco Logic FL1100 USB 3.0 | OCLP Legacy USB 1.1; USBToolBox 1.2.0 |
| Ethernet | Atheros/Attansic L1e 1969:1026 (en0); Realtek RTL8153 USB (en2) | AttansicL1eEthernet 1.0.1b0; AppleUserECM |
| Wi-Fi/BT | Fenvi FV-T919, BCM94360 14e4:43a0, prin PLX PEX8112 | AirPortBrcmNIC nativ, AirDrop disponibil; BT pe UART, BlueToolFixup 2.7.2 |
| Audio | ICH10 HDA 8086:3a3e | AppleALC 1.9.9 (alcid=7) + SimpleHDA 1.0.2 |
| Senzori | FakeSMC 3.5.6, GeforceSensor, IntelCPUMonitor, W836x | — |
| Alte componente OCLP/OC | RestrictEvents, FeatureUnlock, AMFIPass, RSRHelper, KDKlessWorkaround, SimpleBCM | — |

## E. Sisteme și stocare

- Sistem pornit: **macOS Tahoe 26.7.4 (25G422)**, Darwin 25.6.0, xnu-12377.161.15.702.20~1 RELEASE_X86_64.
- disk0 (GPT): EFI 209,7 MB · **APFS container disk1 350,2 GB, din care 180,0 GB nealocați** · NTFS „Win” 326,9 GB · Windows Recovery · Linux 100,1 GB · exFAT „Backup” 246 GB (aproape gol).
- Container disk1: System „P5Q” 12,8 GB (sigiliu Broken, normal după root patch-ul OCLP), Data 146,6 GB, Preboot 9,1 GB, Recovery 1,5 GB (prezent), VM. Snapshoturi: `com.apple.os.update-71E330A1…` și `com.apple.bless.DB324A5C…` (cel pornit).
- La colectare, volumul System era montat și la `/System/Volumes/Update/mnt1`. Este starea lăsată de OCLP; nu l-am atins. Aplicația OpenCore-Patcher din `/Library/Application Support/Dortania` are data 08.12 19:03.
- Starea Tahoe: funcțională (sesiune grafică, Wi-Fi conectat, Metal activ).
- Destinații posibile pentru Golden (doar candidate, nimic creat): un volum sau grup de volume nou în cei 180 GB nealocați ai disk1, sau partiția exFAT „Backup”, dacă Alex decide. Recuperare: Recovery prezent, Windows și Linux pe același disc. Nu există al doilea disc fizic.

## F. Compatibilizarea existentă

- **OCLP v3.0.0** (commit `e3928523…`), **PatcherSupportPkg v2.0.9**, root patch aplicat la 29.11.2026, 21:37: Nvidia Kepler, Metal 3802 Common, Monterey OpenCL, Legacy USB 1.1 (Extended, Webcam). Ca informație externă, versiunile Dortania oficiale nu suportă Tahoe; suportul vine din forkuri 3.0.0 (de verificat proveniența exactă a acestui OCLP față de commitul înregistrat).
- **Non-AVX / SSE4.2:** MouSSE 0.95 (trap-and-emulate CRC32/PCMPGTQ/POPCNT, încărcat devreme), telemetrap 0.22, CryptexFixup 1.0.6. Cryptexul OS conține `dyld_shared_cache_x86_64` (fără x86_64h), plus arm64e și `aot_shared_cache.*`.
- KDK: absent (KDKlessWorkaround). KC: BootKernelExtensions.kc și SystemKernelExtensions.kc din 14.11, AuxiliaryKernelExtensions.kc din 29.11.
- Rapoarte panic istorice (Cryptex): **nu există** în `/Library/Logs/DiagnosticReports` (NOT_FOUND). Singurele SIGILL găsite sunt cele 5 provocate de sondă.

## G. Mediu de dezvoltare

- Hostul de dezvoltare este iMac i9-9900K, macOS 26.7.3 (25G342), Xcode cu clang 21.0.0 și SDK-urile 26 / 26.5. SDK-ul MacOSX27.2 există doar despachetat într-un workspace Codex, iar `.tbd`-urile lui nu se pot lega cu ld-ul de pe Intel. 250 GB liberi. SSH către P5Q merge doar cu parolă; nu există acces non-interactiv.
- Ținta are Xcode și clang 21.0.0, swift, python3 și git, deci poate compila local dacă se autorizează.
- Cross-compilare: x86_64 (inclusiv `-march=penryn`) și arm64 pe iMac funcționează. Runtime-ul HAO e0422273 a fost compilat pe iMac pentru Tahoe (macos-26.0) în două variante, v2 și penryn, cu un shim de laborator documentat (`C2-01/shim/`). Ambele rulează pe iMac un program de test arm64 (CRC32C, CMGT .2D, CNT, CASP) corect, prin JIT și prin interpretor.

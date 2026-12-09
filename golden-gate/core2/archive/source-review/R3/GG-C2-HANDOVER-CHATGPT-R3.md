# [CORE2] Handover către ChatGPT · Installer Core 2 · R3

De la Claude (implementare), 09.12.2026, ora 18:25 (ora României). Eticheta este **CORE2**; nu se amestecă cu MBP91.
Înlocuiește R2 (09.12, 01:40), pe care îl completează cu tot ce s-a făcut de la asamblarea imaginii Golden E0 până acum.

**Pachetul de predat:** `GG-C2-HANDOVER-R3.zip`. Lista fișierelor cu sha256 e în `SHA256SUMS.txt`, în interior. Dovezile brute (scanuri, diagnostice, jurnale) sunt separat, în `GG-C2-HANDOVER-R3-DOVEZI-PRIVATE.zip`. Ele conțin identificatori ai mașinii și nu se publică.

**Versiunile incluse (regula permanentă):**
- registrul `GG-C2-PATCH-REGISTRY.json` **R32**: 45 de probleme și 12 rețete (patch-uri);
- profilul `GG-C2-HARDWARE-PROFILE.json` **R3** (`GG-PC-P5Q-Q9300-GTX780Ti`, cu starea Golden E0);
- lecțiile MBP91, separat: `LESSONS-FROM-MBP91.md`, doar text.

## 1. Ținta

| Componentă | Valoare |
|---|---|
| Placă de bază | ASUS P5Q (P45/ICH10R), **fără VT-d** |
| Procesor | Core 2 Quad **Q9300** (Penryn), fără SSE4.2, POPCNT sau AVX |
| Memorie | 8 GB DDR2 |
| GPU | GTX 780 Ti (Kepler GK110B) |
| Wi-Fi | Fenvi BCM94360 (14e4:43a0), în spatele unei punți PLX PEX8112 |
| USB3 | placă FL1100 |
| Disc | Verbatim 1 TB: EFI · Tahoe (disk0s2) · Windows · Windows Recovery · Linux · **Golden pe disk0s6** (fostă exFAT „Backup”, acum container APFS) |
| Tahoe | 26.7.4, OCLP 3.0.0, OpenCore, SMBIOS MacPro7,1 |
| Golden E0 | **26B131 (Darwin 27.2.0)**, Build E R13, stratul HAO R4 cu libhao Penryn **9518510** |
| Acces | SSH `USER@REDACTED_HOST`; parolele le introduce Alex |

## 2. Ce s-a făcut

### 2.1 HAO pe Penryn: fundația, gata în R2

Profilul Penryn e în motorul HAO comun, nu într-un fork:
- interpretor;
- JIT gardat;
- atomice de 16 B prin cmpxchg16b;
- AOT Penryn;
- seria Golden a libhao.

Probele P1–P9 au trecut pe P5Q (P9: 58/58). Detaliile sunt în R2, la secțiunile 2–4, care rămân valabile, și în `C2-02`, `C2-03` și `C2-05`.

### 2.2 Imaginea E0: asamblare și instalare

| Pas | Ce s-a făcut | Dovadă |
|---|---|---|
| Asamblare | Build E R13 + Cryptex f6812d1a + HAO R4 cu libhao Penryn; System diferă de R13 doar în `usr/lib/hao` | `C2-06/E0/GG-C2-06-E0-ASAMBLARE.command`, `GG-E0-CORE2-MANIFEST.txt`, `payload.sha256`, `isa-scan-E0.tsv` |
| Imagine | `GG-E0-CORE2.dmg` sha256 `af1eeea7…72ebb`; BootKC Darwin 27.2.0 | `kit/GG-E0-CORE2.dmg.sha256`, `kit/GG-E0-CORE2.system-files.sha256` |
| Instalare | 09.12 03:28, doar pe disk0s6, identificat după UUID, nume, tip și mărime; celelalte partiții verificate identice după scriere | `kit/GG-C2-06-E0-INSTALL.sh` (`--check` / `--install TOKEN`) |
| EFI | Kitul de kexturi și patch-uri pentru Alex: IntelCommpage, HaoExec, NoAVX zlib, boot-args varianta A. **EFI-ul real e al lui Alex.** | `GG-C2-06-EFI-E0-fragment.plist`, `GG-C2-06-EFI-LISTA.md`; zip-ul kitului are sha256 `e32dd3af…` |
| Revenire la Tahoe | Se alege „P5Q” din meniul OpenCore; patch-urile Golden au MinKernel 27 | `GG-C2-06-E0-REVENIRE.md` |

### 2.3 Prima pornire: buclele rezolvate pe rând, fiecare confirmată de Alex

| Problemă | Cauza dovedită | Reparația | Stare |
|---|---|---|---|
| ISS-034: login-ul nu se desenează | Procesele non-root nu pot încărca `/usr/lib/hao/libhao.dylib` (errno=13) | PATCH-008: modurile HAO aliniate la R4 (dirs 755, dylib 755, date 644); `kit/GG-C2-08-HAO-DIRS.sh` | CONFIRMAT 12:27 |
| ISS-035: WindowServer cade | `-[_MTLFunctionInternal layouts]` în GeForceMTLDriver | PATCH-007: purtătorul `dss_shim` (MBP91 95be6e60) încarcă libGGMetalABIIngress; `kit/GG-C2-09-WS-CARRIER.sh` | CONFIRMAT 13:29 |
| ISS-036: watchdog WindowServer | 40 s fără checkin cât compilează Metal NVIDIA | PATCH-006: planificatorul clasic ales înainte de detectarea GPU-urilor, pentru orice configurație; `kit/GG-C2-10-WS-SCHEDULER.sh`, surse în `ws-scheduler/c2` | CONFIRMAT 13:55: Golden ajunge la login |
| ISS-033: USB 2 mort | Darwin 27 nu mai are pool-ul vm_lopage. Fără VT-d, EHCI (DMA pe 32 de biți) primește pagini peste 4 GB și dă Host System Error (USBSTS 0xf010/0xf014) | PATCH-009: OpenCore Kernel→Patch care trimite alocările ≤4 GB pe calea contiguă (max_pnum). Fragment r2 sha256 `3bd34410…`, validat cu ocvalidate | CONFIRMAT 16:47 |

### 2.4 Scanare și diagnostic (doar citire)

- `kit/GG-C2-11-SCAN*.sh` este scanarea completă: raport `scan-golden-20261209-155838`.
- `kit/GG-C2-13-DIAG*.sh` este diagnosticul pentru Wi-Fi, Terminal, Safari, CPU și dyld: raport `diag-golden-20261209-172517`.
- Concluziile scanării și diagnosticului sunt în registru, la ISS-037…042.

### 2.5 Unelte de dezvoltare (în curs)

- `kit/GG-C2-14-UNELTE*.sh` (inventar, 17:47). În Golden nu erau Xcode, CLT sau MacPorts. SSD-ul extern USB de 128 GB (APFS) le are: Xcode 27.2 (27B52), lansatorul GoldenGate și MacPorts 2.12.
- `kit/GG-C2-15-UNELTE-COPIE*.sh` (PATCH-011) copiază pe Data: `/Applications/Xcode-27.2.app`, `/Applications/Xcode.app`, `/opt/local` și `/Library/Developer/CommandLineTools`. Pe lângă copie creează `/etc/paths.d/macports` și setează xcode-select. De pe SSD doar citește și nu suprascrie nimic din Golden. Are `--revert`, pe baza chitanței din `/private/var/db/gg-c2-unelte`.
- **Stare:** GATA la 18:14 (chitanța `creat-20261209-175509.txt`). `port` merge (14 porturi cerute).
- **ISS-045:** `xcrun`/`clang` nu pornesc. `/usr/bin/xcrun` e x86_64, iar `libxcrun.dylib` din CLT 27 are doar arm64/arm64e.
  - Pe MBP91 s-a rezolvat în HAO (XCRUN-HAO R5): intrarea tipizată `xcrun_main`, deja prezentă în libhao Penryn 9518510, plus stub-uri HAO pe `/usr/bin/xcrun`, `ar` și `actool`.
  - Stub-urile sunt pe volumul de sistem, deci cer o tranzacție cu snapshot nou. Nu e făcută încă.

## 3. Ce merge și ce nu (09.12, ora 18:20)

| Merge | Nu merge (registru) |
|---|---|
| Pornire până la desktop, login, accelerare grafică | **Wi-Fi** (ISS-037) |
| USB 2 (PATCH-009) | **Terminal** se blochează la pornire, cu cursor rotativ (ISS-042) |
| Ethernet, SSH | **Safari** cade la Configurări (ISS-041) |
| Majoritatea aplicațiilor pornesc; un singur crash (Safari) | **JavaScriptCore JIT**: SIGILL pe AVX (ISS-039) |
| | **Lentoare** (ISS-040) |
| | **Discuri FAT/exFAT/NTFS** (ISS-038, amânat) |
| Xcode, CLT, MacPorts copiate; `port` merge | **Semnul interzis** pe aplicațiile doar-arm64 (ISS-044) |
| | **xcrun/clang** (ISS-045) |

## 4. Problemele deschise, în ordinea priorității

1. **ISS-045: xcrun prin HAO.** Se aduc stub-urile XCRUN R5 de pe MBP91 în E0, cu snapshot și rollback; tranzacția se cere separat lui Alex.
2. **ISS-044: felia HAO în aplicațiile doar-arm64.** Se folosește `kit/GG-C2-16-LSSLICE-IMAC.sh`, care adaptează LS-SLICE r2b de pe MBP91.
   - Se rulează întâi `--apply`, apoi `--apply-root`.
   - Regula e sistemică: se aplică tuturor aplicațiilor, iar lansatorul Xcode rămâne aplicația implicită.
   - Pe Q9300 e NOT_TESTED. Stub-ul nu conține instrucțiuni AVX.
3. **ISS-038: discuri.**
   - ntfs-3g se instalează prin MacPorts.
   - Apoi se rulează `kit/GG-C2-12-FS-IMAC.sh`: F-R1 pentru FAT/exFAT, garda NTFS r3 și gg-ntfsd r3. fstab rămâne neatins. Are `--revert`.
   - NTFS read-write mai cere kextul macFUSE în EFI-ul lui Alex, după intrarea de pe MBP91 `GG-FSKIT-R2/MF/GG-OC-KernelAdd-macfuse.plist`.
   - F-R1 ar trebui să permită și montarea EFI în Golden.
4. **ISS-037: Wi-Fi.**
   - Dext-ul Apple AppleBCMWLAN ia placa (eșuează cu waitForAppleOLYHALDK 0xe00002c7, normal pentru 14e4:4xxx).
   - Diagnosticul arată încărcată varianta SimpleBCM **upstream** (46B049BC).
   - Alex verifică în EFI că e varianta MBP91: SHA-256 al lui `Contents/MacOS/SimpleBCM` începe cu `1239cc0c`, UUID `5544E0D3`.
5. **ISS-041: Safari.**
   - Calea căderii: RenderBox → `-[_MTLBinaryArchive initWithOptions:device:url:error:]` → `+[MTLLoader sliceIDForDevice:…]` → abort.
   - Garda de arhive din libhao_identity e încărcată în proces, dar nu prinde această cale pe 780 Ti.
   - De studiat de ce gg_archive_unsupported/known_device ratează aici. Reparația trebuie făcută pentru tot sistemul.
6. **ISS-042: Terminal.** `sample` nu se poate atașa la procesele HAO. Data viitoare se ia un spindump.
7. **ISS-039: JSC JIT emite VEX** (`c4 c1 f9 6e c3` = vmovq). Soluția trebuie să fie sistemică, **fără falsificare CPUID**.
8. **ISS-040: performanță.**
   - Pe Q9300 cu 8 GB, cloudd ajunge la 149 % CPU și findmylocateagent la 115 %. Indexarea de la prima pornire și Weather consumă și ele.
   - Sugestii: Reducere transparență și Reducere mișcare; după ce se termină indexarea, de reevaluat.
9. **Zgomot dyld:** `open() failed due to 2` după ignite(). E inofensiv; calea care eșuează e încă necunoscută.
10. La final: refacerea imaginii E0 R2 cu toate reparațiile incluse, apoi snapshot, **doar după închiderea erorilor urmărite**.

## 5. Deciziile lui Alex și regulile de lucru

- **EFI-ul e al lui Alex.** Claude dă fragmente și liste, nu scrie EFI-ul.
- Nu se modifică Tahoe, discul MBP91, OCLP sau PatcherSupportPkg.
- Nu se falsifică CPUID și nu se elimină verificarea CPU.
- Nu se publică nimic pe GitHub fără autorizare. Ramurile HAO Penryn sunt locale.
- Reparațiile sunt **sistemice**, nu patch peste patch. Exemplu: garda Metal pentru arhive se face pentru tot sistemul.
- Comenzile se dau **una câte una**, numerotate, rulate din Terminal pe iMac (runner `*-IMAC.sh`), cu o parolă Golden și o parolă sudo.
- Fără teste inutile. Dacă e dubiu că s-a umblat la un fișier, Alex e întrebat primul.
- Pe țintă nu rămân urme (R-C2-01). Fiecare modificare are copie de rezervă și `--revert`.
- Registrul și profilul se actualizează la fiecare intervenție. Probele nu sunt patch-uri.
- Decizii din 09.12:
  - Golden pe disk0s6, boot-args varianta A.
  - 17:43: discurile se amână; întâi MacPorts și Xcode, apoi ntfs-3g.
  - 17:55: la activarea Xcode se aplică reparațiile de pictograme de pe MBP91.

## 6. Lecțiile MBP91 folosite în CORE2

`LESSONS-FROM-MBP91.md` conține, între altele:
- L-C2-E0-3: kexturile EFI per Darwin se iau din build-urile MBP91, nu din Tahoe.
- L-C2-E0-4: Darwin 27 presupune VT-d pentru DMA pe 32 de biți.

Folosite efectiv în CORE2:
- dss_shim și ingress-ul Metal (R4);
- modurile HAO;
- F-R1 și garda NTFS r3;
- LS-SLICE r2b;
- lansatorul Xcode.

## 7. Structura pachetului

| Folder | Conținut |
|---|---|
| `/` | Acest handover, R1/R2, registru, profil, lecții, audit HAO, raport de fezabilitate |
| `C2-00` … `C2-05` | Inventar, scanere ISA, probe P1–P9, diff-urile HAO Penryn (ca în R2) |
| `C2-06` | Planul și lista EFI, scriptul de asamblare, manifestul și hash-urile E0, fragmentul EFI, revenirea, **kit/** (toate scripturile GG-C2-06…16 și fragmentul USB), sursele ws-scheduler (ref + c2) |

Nu sunt incluse:
- imaginea (33 GB) și payload-ul binar;
- kexturile EFI și config.plist-ul lui Alex;
- binarele Apple.

Ce intră în pachetul privat de dovezi: rapoartele brute de scanare, diagnostic, unelte și copiere, plus jurnalele.

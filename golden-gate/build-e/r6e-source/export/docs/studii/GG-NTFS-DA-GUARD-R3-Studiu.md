# GG-DATA-NTFS-DA-GUARD r1 · garda Disk Arbitration pentru orice NTFS, inclusiv discurile conectate ulterior (08.12.2026)

Problema: **GG-ISS-037** (canonic GG-ISSUE-34), obiectivul (1) rămas deschis: „gardă DA pentru discurile conectate ulterior”.
Strat: **doar Data** pe MacBook. Fără fișiere Apple, EFI, Cryptex, OCLP/PSP; `/etc/fstab` și `ntfs.fs` Apple neatinse.
Nimic instalat. Nimic rulat pe MacBook (acolo rulează calificările R5).

## 1. Ce exista

- **fstab `noauto`** (GG-E-DEFER-NTFS-EXFAT-R1): doar BOOTCAMP, după UUID. Nu acoperă niciun alt disc.
- **gg-ntfsd** (GG-ISS-040, instalat 07.12 22:47, b7550e9b; r2 7318a9a4 scris, neinstalat): daemon DA care refuză prin
  mount-approval montarea DA a volumelor NTFS și le montează prin ntfs-3g. A rezolvat practic cazul obișnuit (USB NTFS cu
  partiție MBR/GPT și sectoare de 512 B), dar e o gardă **punctuală**, cu goluri.

## 2. Ce lipsește (verificat în cod, nu presupus)

| # | Gol | De ce contează |
|---|---|---|
| G1 | Garda există doar cât rulează daemonul. La pornire, până se înregistrează, și la fiecare repornire a lui (KeepAlive, ThrottleInterval 10 s), DA nu întreabă pe nimeni și merge pe drumul Apple NTFS = FSKit/lifs (blocajul dovedit 07.12 20:03). | Un disc NTFS conectat la pornire sau în acea fereastră poate ține DA, DiskImages și Setup Assistant. |
| G2 | Detectarea citește fix 512 B din `/dev/rdiskXsY`. Pe dispozitivele raw macOS cere citiri multiple de mărimea blocului; la discurile USB cu sectoare logice de 4096 B (des la HDD-urile externe mari) citirea eșuează ⇒ „nu e NTFS” ⇒ fără gardă. | Disc extern NTFS 4Kn ⇒ blocaj DA. |
| G3 | Discurile întregi sunt sărite (`MediaWhole`). NTFS fără tabelă de partiții (stick formatat direct, imagini disc) nu e păzit. | Același blocaj. |
| G4 | Partițiile Windows Recovery nu primesc refuzul DA (funcția întoarce „nu e NTFS”). Un „Mount” din Disk Utility pe ele ar merge pe FSKit. | Blocaj la o acțiune manuală. |
| G5 | Tipul dat de DA nu e folosit, doar semnătura. | Robustețe. |

## 3. Reparația sistemică: două straturi independente

**Stratul 1 · `/Library/Filesystems/ggntfs.fs`** (nou, pe Data). Dovada din sursa Apple (DiskArbitration-535.0.10, mount 757):
- `DASupport.m` 1316–1371: diskarbitrationd citește pachetele din `/System/Library/Filesystems` **și** `/Library/Filesystems`,
  le ordonează după `FSProbeOrder` și reface lista singur când se schimbă data directorului (fără repornire).
- `DAProbe.c` 95–190: candidații clasici se sondează primii; `ntfs` e amânat la faza FSKit, iar FSKit se întreabă **doar dacă
  niciun pachet clasic nu a recunoscut volumul**. Cheia `autodiskmount=false` a candidatului oprește montarea automată.
- `DAFileSystem.c` 799–947: sondarea rulează `FSProbeExecutable -p diskXsY` ca root; `-k` dă UUID-ul.
- `DAFileSystem.c` 1316+: fără `FSImplementation` ⇒ fără UserFS ⇒ `/sbin/mount -t ggntfs`, iar `mount.c` (757) caută
  `mount_ggntfs` în `/Library/Filesystems/ggntfs.fs/Contents/Resources`. Al nostru refuză imediat: DA primește eroare, nu așteaptă.

Efect: orice volum NTFS (GPT Basic Data, Windows Recovery, MBR 0x07, MBR 0x27, disc întreg) e revendicat de `ggntfs` la
prima sondare, **înaintea FSKit**, fără montare automată, chiar dacă gg-ntfsd nu rulează încă. Volumele FAT/exFAT din
partiții Basic Data sunt respinse de sondă (o citire de 4 KB) și merg mai departe la msdos/exfat, ca acum. `FSProbeOrder`
nu e fixat: se citește la instalare din `ntfs.fs` Apple (minimul minus 1); instalarea refuză dacă nu îl poate citi.

**Stratul 2 · gg-ntfsd r3** (înlocuiește b7550e9b/r2): montarea rămâne la el (ntfs-3g, read-write, hibernat ⇒ read-only),
plus G2–G5: tipul DA `ggntfs`/`ntfs` sau semnătura; citire aliniată la blocul dispozitivului (`DKIOCGETBLOCKSIZE`); disc
întreg acceptat; Windows Recovery refuzat la DA, dar nemontat; numele volumului din eticheta NTFS dacă DA nu-l are.
Include corecția r2 (așteptare 15 s, fără mesajul fals „NU s-a montat”) și plist-ul r2 cu `AbandonProcessGroup`.

Sistemic, nu punctual: un singur mecanism pentru toate drumurile DA (montare automată la pornire și la conectare, Disk
Utility, `diskutil mount`, aplicații prin `DADiskMount`, DiskImages/hdiutil), toate interfețele și toate tipurile de partiție.

## 4. Ce s-a testat aici (container Linux, imagini NTFS reale create cu mkntfs)

- Sonda: NTFS cu sectoare de 512 și 4096 B, cluster 4 K și 64 K, citită cu bloc de dispozitiv 512 și 4096 (cu verificare
  că fiecare citire e aliniată): recunoscut, eticheta corectă inclusiv diacritice și caractere în afara BMP, UUID stabil
  derivat din seria NTFS (verificat octet cu octet). FAT și disc gol: nerecunoscute. 300 de imagini corupte aleator: fără cădere.
- gg-ntfsd r3: compilare de sintaxă cu antete de probă; compilarea reală se face pe iMac la `--test`.
- `Info.plist` generat: valid, cele 5 tipuri de mediu, `autodiskmount=false`.
- NEVERIFICAT până la rularea pe MacBook: că diskarbitrationd din 27 (nu 535) păstrează același comportament. `--verifica`
  dovedește asta pe imagini disc reale (Type (Bundle) = ggntfs, montare prin gg-ntfsd, `diskutil mount` care revine, Eject).

## 5. Pachetul

`~/Desktop/Golden/GG-FSKIT-R2/NTFS-GUARD-R3/`: `GG-NTFS-GUARD-R3.command`, `gg-ntfsd.c`, `ggntfs_core.h`, `ggntfs_util.c`.
Moduri: `--test` (doar citire, nu instalează) · `--instaleaza` · `--verifica` · `--dezinstaleaza` (rollback).
Pe MacBook scrie doar: `/Library/Filesystems/ggntfs.fs` (nou), `/Library/Application Support/GoldenGate/gg-ntfsd`,
`/Library/LaunchDaemons/com.goldengate.ntfsd.plist`; copie de rezervă în `/private/var/db/gg-ntfs-guard-r3/<oră>/`.
Fără repornire. La instalare, BOOTCAMP se demontează curat și se remontează singur (plist-ul vechi nu are `AbandonProcessGroup`).
Rollback: `--dezinstaleaza` (scoate ggntfs.fs, readuce gg-ntfsd din copie). Snapshoturile System nu sunt implicate.

Efecte secundare cunoscute: tipul volumelor NTFS în Disk Utility devine „ggntfs”; UUID-ul DA al BOOTCAMP se schimbă,
deci linia fstab istorică pe UUID devine inertă (rămâne neatinsă; protecția vine acum din `autodiskmount=false`).
Retragerea ei rămâne decizia lui Alex. Montarea NTFS prin drumul Apple (FSKit) rămâne N2, separat.

## 6. Registru

Rețetă nouă pe Data **GG-DATA-NTFS-DA-GUARD r1**: CANDIDAT, neaplicat. Se contabilizează ca patch activ doar după
`--instaleaza` + `--verifica` PASS. gg-ntfsd r1/r2 rămân în istoricul GG-ISS-040.

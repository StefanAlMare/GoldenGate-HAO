# Checkpoint tehnic S8 pentru MacBookPro9,1

[English](STATUS.md) · [Baze active](../../source-closure/ACTIVE-BASELINES.ro.md) · [Profil hardware](MBP91/registry-current/GG-HW-PROFILE-APPLE-MacBookPro9%2C1-R1.md) · [Contracte de construire](RECONSTRUIRE/CONTRACTE.md)

Citirea R8 consemnează Apple MacBookPro9,1 (Ivy Bridge x86_64, Intel HD Graphics 4000 și GeForce GT 650M), snapshotul `77A5E856`, macOS Golden 27.2.1 / 26B131, baza runtime HAO `e0422273`, hao-patcher `eb2beab7`, OCLP `b36abba` și PSP 2.0.9. Contractele identifică și donorul Intel, instrumentele de construire și intrările locale necesare.

Bonul fizic S8 r3 din 11 decembrie 2026 consemnează **43 PASS / 1 FAIL / 0 NOT_VERIFIED**. Singurul eșec consemnat este GG-ISS-070, la meniurile Finder. Vremea a trecut proba pentru hărți, precipitații și fundaluri animate. Primirea AirDrop pe MacBook a trecut cu SHA-256 identic. Trimiterea AirDrop a fost confirmată fizic ultima dată în S6 și rămâne de repetat în S8 sau într-un succesor. Opririle jetsam pentru Find My și `modelmanagerd` rămân în investigație.

Registrul R8 conține 72 de probleme, 68 de înregistrări istorice de rețetă și 51 contabilizate. FAT-KEXT-MOUNT r1 și NTFS-DA-GUARD r3 sunt două intervenții distincte instalate, din aceeași familie de sisteme de fișiere. Totalul publicat rămâne 51 până la primirea registrului reconciliat.

## Fișiere și verificare

- [Domeniu și sume de control ale binarelor S8](artifacts/INDEX.json) și [proveniența construirii](artifacts/MANIFEST-BINARE.md). Din `golden-gate/build-e/s8-source/artifacts`, rulează `shasum -a 256 -c SHA256SUMS.txt` pentru verificarea celor șapte fișiere.
- [Registrul rețetelor](MBP91/registry-current/GG-PATCH-REGISTRY-R1.json), [manifestul instalat](MBP91/registry-current/GG-MANIFEST-MBP91-R1.json) și [inventarul măsurat](MBP91/evidence/GG-SNAPSHOT-S8/GG-S8-inventar-activ-masurat.txt).
- Pentru a reface **arborele sursă** L6, pregătește sursa fixată cu `python3 tools/upstream/prepare.py hao-runtime-e0422273`, apoi rulează `bash golden-gate/build-e/s8-source/reface-arbore-L6-github.sh /tmp/gg-l6-source` din rădăcina repository-ului, cu o destinație nouă. Scriptul verifică intrările și amprenta așteptată a arborelui. [Contractul de construire a binarului L6](RECONSTRUIRE/10-construire/libhao-L6/GG-L6-Construire.command) consemnează intrările și uneltele macOS. Alte comenzi arhivate pot include probe sau scrieri. Consultă [contractele](RECONSTRUIRE/CONTRACTE.md) și [revenirea](RECONSTRUIRE/35-rollback/ROLLBACK.md) înainte de orice utilizare pe hardware.
- [Aliasurile canonice](SOURCE-ALIASES.json) trimit la material identic deja prezent în Git. [Fișa de primire](PUBLICATION-INTAKE.json) consemnează completările verificate și anonimizările. [Completarea surselor](../../source-closure/README.ro.md) urmărește intrările încă necesare.

Cele șapte binare arhivate corespund sumelor de control primite. Calificarea fizică se aplică hardware-ului și probelor consemnate. Payload-urile Apple, `symptomsd` modificat, SimpleBCM restricționat, EFI personal și jurnalele brute rămân în afara publicării. Reproducerea integrală și rezultatele S9 rămân deschise.

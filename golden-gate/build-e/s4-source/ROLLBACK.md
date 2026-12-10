# MBP91 · Revenire (stare 10.12.2026 20:45)

**Sistemul:** neschimbat față de R1. Lanțul din `rollback/ROLLBACK.md` (R1) rămâne valabil: pornire 46BA8228 (K1g) → CC484768 (S3) → F237AE10 (S2) → …

**Data, nou:** GG-XCODE-REAL-LOCATION r1.
- Anulare: `~/Desktop/Golden/GG-ETAPA2/xcode-real/GG-Xcode-Mutare-Anulare.command` (același conținut ca scriptul de aplicare; modul se alege după nume).
- Folosește jurnalul `~/Library/Application Support/GoldenGate/Xcode-Real/mutare-20261210-202119.tsv`: mută pachetul înapoi în /Applications/Xcode-27.2.app, refacerea celor 594 de legături și LaunchServices.

**S4 (viitor):** revenirea va fi ca la S3: întâi Cryptex-ul (perechea S3 5e52428f; r5h admite și adaptorul S3 F68F36C2), apoi snapshotul (→ 46BA8228). Se scrie odată cu motorul GG-SNAPSHOT-S4.

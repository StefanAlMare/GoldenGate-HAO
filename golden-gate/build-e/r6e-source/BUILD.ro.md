# Reconstruire și verificare — cercetare sursă, nu instalare

[English](BUILD.md) · [Index surse](README.ro.md)

1. Verifică [inventarul publicării](PUBLICATION-INTEGRITY.json). Din `export/`, `shasum -a 256 -c SHA256SUMS` verifică fișierele publicate. Lista originală primită este istorică după anonimizarea suplimentară.
2. Restaurează arhiva originală `hao-runtime-e0422273.tar.gz` din [exportul R3 verificat](../r3-source/README.ro.md), folosind utilitarul de restaurare. SHA-256 așteptat: `be131f4c53cc6230a53c22d1419fceae5d9004ed7e1096524b2c3c610a3c3683`. Extrage într-un director sursă izolat, nu într-un volum System macOS.
3. Aplică numai cele cinci patch-uri din [SERIES](export/libhao/serie-R3/SERIES), în ordinea consemnată. Fără fuzz; nu lăsa GNU patch să creeze fișiere `.orig` la hunks cu offset (`--no-backup-if-mismatch` pentru GNU patch). Arborele R3 original: `c8fca352a21aae9354fcf1e467a64e8424784d891e626fc353e5ce88752c4a6f`. Aplică [06](export/libhao/instalat/06-GENRES-BARE-r1.patch) pentru sursa runtime R6E; digestul calculat este `e7f3a65daacbde940a77f00c272e3d38cbdbc02563b6ba81402b07c2b386d19e`. [Bon independent](SOURCE-PATCH-VERIFICATION.txt) și [manifestul arborelui](R6E-RUNTIME-SOURCE.manifest).
4. Executorul raportează compilare pentru `x86_64-apple-macos13.0` cu clang și SDK 14.5. Reconciliază compilatorul, ținta, intrările Apple private, flagurile, semnarea și identitatea rezultatului înaintea compilării. Verificarea patch-urilor sursă nu reproduce binarul runtime instalat `17cf46cb`.
5. Candidatul 07 nu este instalat. Dintr-un arbore R3+06+07 separat aplică fie AirDrop 08, fie USDZ 08–14, niciodată ambele doar pe baza numerotării. Digesturile verificate sunt în bon. Patch-ul stivei r7 este doar pentru probe. Nicio instalare candidat nu este autorizată.

Grafică și Cryptex: [sursa adaptorului](export/adapter/R6C-instalat/), [uneltele de construire](export/tools/r6/), [citirea înapoi](export/tools/r6/gg_r6e_readback.py) și [bonurile](export/reports/r6/) documentează tranzacția. Producerul R7R4 original și intrările exacte rămân necesare; nu redistribui binare Apple și nu substitui upstream modern. Lipsurile sursă sunt consemnate explicit în index. [Ghidul grafic R4](../r4-source/BUILD.ro.md) rămâne istoric, nu contractul K1f-ds4 actual.

Toate scripturile de instalare sunt istorice. Reconciliază destinația reală și recuperarea independentă, verifică originalele protejate și obține aprobarea specifică înaintea scrierii. EFI este controlat de proprietar. Ghidul nu este o instrucțiune executabilă de instalare.

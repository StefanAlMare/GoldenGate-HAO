# Core2 R11 — compilare, verificare și revenire

[English](BUILD.md) · [Stare](STATUS.ro.md) · [Surse și digesturi](INTAKE.json) · [Dovezi](EVIDENCE.json)

1. Pornește de la [fundația Penryn R348 și contractul bundle-urilor](../r10-source/BUILD.ro.md). Compilează într-un director temporar cu ISA Penryn. Păstrează licența MIT HAO și notificările upstream. Delta R8 este PATCH-064 peste sursa identificată prin `aae5c19d`, cu prefixul libhao așteptat `e52e2f03`. R9 adaugă PATCH-066, 067, 068 și 069 în această ordine. Prefixul instalat este `3e577cbd`. Reproducerea publică integrală de la bază la binar și acceptanța candidatului rămân deschise.
2. Sursele K1za păstrează [sincronizarea texturilor](sources/src/CpuGuard-z.m) și [încărcătorul K1za](sources/src/KeplerHAO-za.m) din kitul R8. Prefixul așteptat al rezultatului K1za este `c5df4ad6`. Martorul de acceptanță este harta dinamică a Vremii pe GTX 780 Ti. Reproducerea independentă a construirii K1za rămâne deschisă.
3. Compilează [gg-ntfsd r5](sources/ntfs/gg-ntfsd.c) conform rețetei din [CONSTRUIRE.txt](sources/ntfs/CONSTRUIRE.txt). Bonul folosește clang și ld64.lld 18, SDK macOS 15.4 și o țintă x86_64 la macOS 12.0. Rezultatul așteptat de 30.944 de octeți are prefixul digestului `69a25830`. macFUSE și ntfs-3g originale rămân intrări externe. Folosește [contractul de dependențe și revenire R10](../r10-source/BUILD.ro.md). Păstrează verificările de consistență ale volumului. Verifică separat citirea și scrierea, respectiv demontarea sigură la oprire.
4. Pentru revenire folosește identitatea R8 autorizată și originalele verificate. R8 cu harta USB anterioară este referința pornită. R9 are bon de reinstalare raportat și așteaptă citirea după pornire. Recuperarea independentă R2, reconstrucția integrală R8/R9 și calificarea portabilă Install/Update/Repair rămân deschise. Păstrează separat digesturile candidatului și ale referinței.

MacPorts, uneltele Apple, OCLP, PSP și firmware-ul se obțin din sursele upstream sau din intrări locale autorizate conform contractului R10. Sursele Golden Gate din această deltă completează fundația.

[Fișierele sursă PATCH-064/066–069 în ordine](sources/hao) păstrează codul. Indexul de proveniență consemnează digesturile din arhivă și digesturile publice după eliminarea referințelor private la sesiuni.

## Reproducerea verificată a arborelui

Verifică digestul arhivei de bază autorizate `hao-aae5c19d-runtime-swift.tar` din dovezi. Într-un Git separat, indexează arborele extras și aplică seria prin `git apply --cached`. După primul patch, `git write-tree` trebuie să dea arborele R8. După toate cele cinci, trebuie să dea arborele R9. Producătorii consemnați folosesc profilul Penryn și SDK 26.5, cu verificări ISA. Pentru K1za verifică sincronizarea texturilor Managed și martorul hărții Vremea. Califică integrarea și revenirea independentă pe copia autorizată, cu confirmarea țintei și a digesturilor, înainte să promovezi un candidat. [Dovezi](EVIDENCE.json) · [Fișe R434](R434-ISSUE-CARDS.json).

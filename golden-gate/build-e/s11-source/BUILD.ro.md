# MBP9,1 S11 · compilare, verificare și revenire

[Stare S11](STATUS.ro.md)

## Construirea L9

Pornește de la [L6 instalat](../s8-source/artifacts/libhao-L6.dylib) și [contractul L6](../s10-source/BUILD.ro.md). Aplică mai întâi [27 MAINSTACK-KEEP r1](../s10-source/candidate-s11/27-HAO-MAINSTACK-KEEP-r1.patch), apoi [28 XPC-USERSESSION r2](src/28-HAO-XPC-USERSESSION-r2.patch). [Delta ordonată](DELTA-L9.md) documentează arborii de la bază la L9. Consultă [contractul construirii](build-contract/GG-L9-Construire.command) și [proba root](build-contract/GG-L9-XUS-Root.command) pentru intrările și baremele istorice. Artifactul L9 publicat a trecut verificarea strictă a semnăturii.

## Generare și integrare

Cu fișierele S10 originale în `GG-S10/tranzactie/` și generatoarele într-un subdirector al `GG-S11/`, execută doar generatoarele Python `mk11.py` și `mk_dupa11.py` dintr-un director temporar. Pentru `mk_l9.py`, păstrează ierarhia originală și adaptează calea containerului în copia de lucru. Verificarea exactă a contractului L9 cere baza L8 originală cu prefix `f0522bd9`. Forma redactată public are digest separat. [Manifestul de intrare și reproducerea 4/4](INTAKE.json) păstrează ambele identități.

[Scripturile tranzacției](transactions) descriu integrarea și citirea ulterioară. Individualizează căile pentru mediul autorizat și recitește preflight-ul înainte de orice aplicare. Dosarul documentează o instalare deja executată, cu acceptanța S11 încă deschisă.

## Swift Build MBP9,1

Cele [17 invocări istorice](swift-build-invocations) acoperă construirea, matricea, validarea și diagnosticul SwiftPM. [Invocarea Cmd+B publicată anterior](../r3-source/export/R3-active/07-toolchain-data/GG-BUILD-GUI-CmdB-E-R1.sh) rămâne referință. Setează `GG_MBP91_SSH_TARGET` la adresa SSH autorizată în mediul tău. Arborele și intrările originale ale producătorului rămân de recuperat, iar digestul MBP9,1 `78bee270` rămâne separat de binarul Core 2.

## Revenire planificată

Lanțul este S11 `41290CA7` → S10 `84C69357` → S9 `C717523B` → S8 `77A5E856`. Pentru S11 → S10, folosește ruta `--revenire` din [scriptul instalatorului](transactions/GG-S11-Instalare.command), în configurația autorizată și cu tranzacția păstrată. Motorul folosește aprobarea calculată local după preflight. Procedura urmărește restaurarea L6 `1758a308` într-un snapshot nou. Verifică separat volumele, hash-urile, pornirea și starea Data. **Revenirea nu a fost executată fizic.**

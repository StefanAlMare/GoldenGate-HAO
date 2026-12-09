# Instalare Golden Gate pe partiție — Core 2

[English](INSTALLATION-LAYOUT.md) · [Dosar](README.ro.md) · [Dovezi vizuale](evidence/README.ro.md)

**Un disc. Un OpenCore. Mai multe sisteme de operare.** Golden Gate a fost instalat exclusiv pe fosta partiție Backup, în propriul container APFS, lângă instalarea macOS Tahoe existentă pe același disc fizic — fără ștergerea sau restaurarea întregului disc. Verificările de instalare au raportat conservarea celorlalte partiții. Proprietarul confirmă că ambele instalații macOS pornesc prin același OpenCore. Este o realizare fizică la nivel de partiție; instalarea într-un grup System/Data separat în interiorul unui container APFS deja partajat rămâne un obiectiv distinct.

## Ce susține afirmația

- Predarea R3 descrie instalarea la 03:28 exclusiv pe fosta partiție Backup și verificarea celorlalte partiții după scriere. Destinația actuală se identifică dinamic; nu reutiliza identificatorii istorici.
- Proprietarul confirmă ulterior explicit că Golden Gate și celelalte instalații macOS de pe disc folosesc același OpenCore.
- Captura de la 18:52:59 arată Golden Gate activ și versiunea OpenCore raportată de utilitare. Nu afișează tabela GPT/APFS sau meniul picker.
- Nu declarăm testate toate celelalte sisteme, rollback integral sau suport pentru un grup nou în același container APFS.

[Predarea R3 originală](archive/source-review/R3/GG-C2-HANDOVER-CHATGPT-R3.md) · [Scriptul istoric — numai studiu](archive/source-review/R3/C2-06/E0/kit/GG-C2-06-E0-INSTALL.sh) · [Profil reconciliat](PROFILE.json) · [Proveniență captură](evidence/SCREENSHOT-20261209-185259.json).

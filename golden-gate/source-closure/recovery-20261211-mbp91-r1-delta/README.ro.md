# MBP9,1 — audit arhivă R1 extinsă

[English](README.md) · [Predare](INTAKE.json) · [Registru central](../SOURCE-CLOSURE.json)

142/142 checksum-uri și 140/140 materiale verificate; 120 neschimbate, 20 suplimentare auditate. Arhivele originale rămân private.

| Material | Verdict |
|---|---|
| Cinci surse lowerer | Identice 5/5 cu ZIP-ul sursă încorporat în instalatorul istoric recuperat. Două obiecte Git reutilizate, trei adăugate. |
| build.sh și exporturi lowerer | Reconstruite de Claude, nu bonuri originale. Rezultat bit-identic de 326.752 B raportat; fără bon brut build/nm. |
| Toolchain | Șapte wrapper-e istorice recuperate; surse comune proof/LD reprezentate o dată. Bonul corecției LD din 21 noiembrie nu este verificarea finală din 22 noiembrie. |
| Helper Swift Build | Reconstrucție redundantă. Reviziile din comentarii nu constituie lockfile. |
| Cryptex | Contract parțial derivat; fără tranzacție sau rollback nou demonstrat. |
| Extractor IF | Respins în forma primită; înlocuit cu verificator read-only al setului exact. Generator original nerecuperat. |

## Continuare exclusiv surse

[Audit lowerer](lowerer/AUDIT.json): comparație surse și constrângeri toolchain. [Utilitar reconstruire](lowerer/rebuild_lowerer.py): compilează în director temporar nou pe macOS autorizat, verifică toolchain-ul istoric, hash-urile surselor, digestul/dimensiunea/exporturile rezultatului și produce bon. Vezi reproducerea independentă de mai jos.. Proiecția instalatorului și scriptul primit nu sunt rețete de instalare. Fixture-urile donor sunt reținute până la clarificarea drepturilor.

[Proiecție bon LD](toolchain/LD-20261121-RECEIPT-PROJECTION.json) și [bonul serviciului nativ deja publicat](../../build-e/r4-source/evidence/Xcode-SWBENV-Offline-R1-aplicare-20261208-002639.txt): 78bee2709c159cd0 este prefixul SHA-256 al executabilului, nu revizie Git. Upstream istoric 2d847030. Lock/build local exact și bonul integral de rezultat rămân deschise.

[Contract Cryptex parțial](cryptex/CONTRACT-CRYPTEX-as-received.md) și [verificator IF](if/verify_official_if.py): document istoric derivat și utilitar de verificare derivat. Octeții release-ului oficial nu au fost verificați independent prin acest utilitar. Predarea nu autorizează modificări macOS original/OCLP/PSP, EFI sau instalare.

## Reproducerea macOS exactă

[Bon macOS](lowerer/MACOS-REPLAY.json). Build-ul independent a reprodus exact biblioteca de 326.752 octeți, cu exporturi identice și semnătură strict validată. Bonul original istoric rămâne deschis. Folosește CLT-ul fixat și un director nou.

```bash
export DEVELOPER_DIR=/Library/Developer/CommandLineTools
export SDKROOT="$(xcrun --sdk macosx --show-sdk-path)"
output="$(mktemp -d)/lowerer"
python3 golden-gate/source-closure/recovery-20261211-mbp91-r1-delta/lowerer/rebuild_lowerer.py "$output"
```

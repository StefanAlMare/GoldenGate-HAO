# MBP9,1 — S19

[English](STATUS.md) · [Compilare, verificare și revenire](BUILD.ro.md) · [Registru și dovezi](EVIDENCE.json) · [Indexul surselor și digesturilor](INTAKE.json)

**Golden 26B131 · S19 instalat și acceptat în limitele matricei 52/0/0.** Normalizarea Xcode a fost o operație ulterioară pe Data. Cele două bonuri Xcode au domenii proprii.

| Checkpoint | Delta calificată | PASS / FAIL / neverificate |
|---|---|---|
| S17 | L12 (PATCH-33), 958 cache-uri AOT regenerate | 38 / 0 / 0 |
| S18 | L13 (PATCH-34–37), K1q / MenuGuard r3, 959 cache-uri AOT v11 | 44 / 0 / 0 |
| S19 | r5k / CF-IDENTITY r3. L13, K1q și AOT păstrate din S18 | 52 / 0 / 0 |
| Xcode pe Data | Aplicația Xcode originală și propriul serviciu Swift Build readuse în fluxul normal. Selecția uneltelor CLI verificată separat | NORMAL 18 / 0, Locations 22 / 0 |

`swiftc` a găsit bibliotecile Xcode, legarea x86_64 a reușit, `xcodebuild -resolvePackageDependencies` a returnat 0, iar SwiftPM prin `swift build --arch x86_64` a produs un program care a rulat. Lansatorul și serviciul Intel vechi au fost arhivate. Selectorul din Settings este încă respins la verificarea semnăturii (ISS-083). Rezultatul 22/0 acoperă selecția din linia de comandă și uneltele.

**Probleme deschise.** ISS-053 (Find My) rămâne activă. S17 a consemnat 11 terminări la o medie de 20,1 MB, S18 a consemnat 31 la 15,6 MB, iar S19 șapte la 15,6 MB. Ferestrele diferă, deci numărătorile nu măsoară o îmbunătățire a ratei. ISS-070 rămâne sub observație, cu zero intervenții ale gărzii în fereastra S19. ISS-072 privește cuplajul dintre mediul de pornire existent și colecția kernelului. ISS-076/077 privesc apelurile întârziate. ISS-078 rămâne fără confirmarea cozii Mesaje în iCloud. ISS-083 rămâne o problemă de compatibilitate a semnăturii clientului. Plasarea USDZ (ISS-055) rămâne amânată. Matricea nu promovează PATCH-30 sau candidații încă deschiși.

Registrul producătorului indică 60 de intrări active, patru candidați și 84 de probleme. Două ocoliri Xcode au fost înlocuite. Normalizarea și selecția globală a uneltelor sunt operații de configurare, în afara numărului activ. Proiecția publică prezintă delta observată. Manifestul vechi și contractul Installer v0.4 sunt intrări istorice. Actualizarea contractului pentru S19 rămâne deschisă.

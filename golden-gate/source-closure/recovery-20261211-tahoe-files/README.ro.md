# Fișiere istorice Tahoe — predare incrementală, 11 decembrie 2026

[English](README.md) · [Închiderea surselor](../README.ro.md) · [Predare](INTAKE.json) · [Sursele pasului 16 și ghidul de compilare](../../etape-a/probe-16-19/step16-recovered/README.ro.md)

Arhiva de 3.240.409.493 octeți a fost localizată prin Reader; SHA-256 înregistrat corespunde identității furnizate. Nu a existat transfer integral sau recalculare independentă a digestului întregii arhive. ZIP raportează 10.620 intrări. Predarea este limitată la conținutul inspectat, nu reconcilierea tuturor membrilor ZIP.

Douăzeci de fișiere text/sursă NTFS/exFAT și DiskImages2 istorice concordă cu reprezentarea publică: 11 exacte, 9 diferite exclusiv prin anonimizare (UUID sau etichetă launchd personală). Nu se dublează și nu se anulează anonimizarea. Opt membri text/sursă din pasul 16 sunt recuperați, cu dovezi CRC/SHA-256 și reprezentări istorice fără identificatori privați; fără activare. Arhiva conține un kext macFUSE 5.5.0 (pachet istoric, nu readback instalat) și raportul First Launch din 5 decembrie (rc69 înainte, rc0 după, patru bonuri noi). Un raport toolchain istoric separat arată că ruta xcrun implicită a eșuat cu libxcrun exclusiv ARM. Nu se generalizează la rutele calificate ulterior.

Deschise: celelalte arhive istorice imbricate, diferențele locale patcher față de upstream verificat (ref local 6bd75aab, interogare upstream nerezolvată), readback stocare instalată, intrările/bonurile Swift Build restante și recompilarea independentă a observatorului. Nu redistribuim fișiere proprietare Apple, binare kext, jurnale brute sau identificatori privați. Fără modificări de rețetă activă, acceptanță boot sau arhitectură.

R5 a verificat la sursă digestul integral și inventarul TAR-ului workspace. [Bonul R5](INTAKE.json) identifică intrările Step 2 și Step 3 care coincid, plus constructorul Step 5 deja publicat.

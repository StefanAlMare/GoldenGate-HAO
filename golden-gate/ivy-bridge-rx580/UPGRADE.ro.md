# ASUS P8Z77-V · Golden Gate 27.3 → 27.3.1

[English](UPGRADE.md) · [Calculatorul și instalarea inițială](README.ro.md) · [Galerie](GALLERY.ro.md) · [Instalator](../installer/README.ro.md) · [Cronologie](../installer/CHRONOLOGY.ro.md)

**31 decembrie 2026 – 1 ianuarie 2027.** Pentru prima dată, instalatorul USB Golden Gate a făcut upgrade pe un calculator fizic și a păstrat datele utilizatorului. Proba a necesitat intervenții manuale pe un singur ASUS P8Z77-V cu procesor Core i7-3770K, placă video Radeon RX 580 și SSD USB extern de 256 GB.

## Ce s-a întâmplat

- **31 decembrie.** Patru încercări s-au oprit. De fiecare dată, sistemul anterior a rămas pe disc sau a fost restaurat. La următoarea încercare, upgrade-ul de la 27.3 (26C62) la 27.3.1 (26C91) s-a încheiat. Calculatorul a pornit, dar ecranul a rămas negru.
- **1 ianuarie.** O eroare dintr-o componentă Golden Gate provoca oprirea compilatorului Metal în timp ce macOS pregătea desktopul. Am conectat SSD-ul la un Mac Pro pentru a aplica reparația. Cu SSD-ul înapoi în ASUS, sistemul a pornit cu imagine. Reparația a lăsat neschimbat EFI-ul proprietarului.

## Ce a confirmat proprietarul pe 27.3.1

Capturile proprietarului din 1 ianuarie 2027 arată sistemul ASUS cu 27.3.1 (26C91) după ce a revenit imaginea.

- **Componente și afișare.** Sistemul raportează un procesor Core i7-3770K, 16 GB de memorie DDR3, o placă Radeon RX 580 cu 8 GB, Metal 2 și o rezoluție de 1920 × 1080 la 144 Hz. OpenCore prezintă acest PC în macOS drept iMac Pro.
- **Xcode.** În același istoric apar o rulare din 27 decembrie 2026 și o compilare reușită pe 1 ianuarie 2027 la 16:06. Aceasta a durat 17,5 secunde, iar Xcode nu a semnalat probleme.
- **Cameră și Vremea.** Photo Booth afișează imaginea camerei Logitech C930e pe USB 2, alături de aplicația Vremea. Un apel video prin FaceTime necesită o probă separată.
- **AirDrop.** Pe ASUS a apărut mesajul „Trimis” pentru un singur transfer de pe acest calculator. Primirea fișierelor pe ASUS mai trebuie testată.

Proprietarul a confirmat și funcționarea MacPorts la 16:16 și meniul grafic OpenCore la 18:17.

După [reparația pentru afișare](REPAIRS.ro.md#pc-7) au urmat intervențiile pentru [Firefox](REPAIRS.ro.md#pc-8), [cache-urile de traducere](REPAIRS.ro.md#pc-9) și [serviciul de ferestre din Xcode](REPAIRS.ro.md#pc-10). Modificarea pentru Firefox reduce protecția întregului sistem. PC-ul a refăcut 967 de cache-uri fără erori. Viteza de pornire nu a fost măsurată.

**19:07, după repornire.** Proprietarul a redat simultan clipuri YouTube în 4K în Safari și Firefox, a folosit Mesaje, a deblocat PC-ul cu Apple Watch și a recompilat un proiect în Xcode. [Lucrul la acest ASUS s-a încheiat pentru 27.3.1](README.ro.md#result-2731).

Noul adaptor pentru montarea discurilor este instalat. Mai avem de verificat dacă discurile se montează automat la pornirea la rece.

## Limitele probei

[Recompilarea pentru 27.3](VERIFICATION.json) a acoperit două executabile de nucleu și patru biblioteci. [Recompilarea separată pentru 27.3.1](VERIFICATION-27.3.1.json) a reprodus valorile SHA-256 pentru șase biblioteci. Niciuna nu verifică sistemul complet. Wi-Fi, Bluetooth, sunetul, FaceTime, somnul și trezirea necesită probe separate pe 27.3.1.

Rămâne de testat revenirea completă după încheierea upgrade-ului, inclusiv recuperarea datelor utilizatorului. Upgrade-ul fără intervenții și actualizarea nativă din macOS necesită probe separate.

Instalatorul rămâne privat. [Sursele reparațiilor și ghidul de compilare](BUILD.ro.md#27-3-1) · [Planuri pentru versiunea alfa publică](../installer/README.ro.md).

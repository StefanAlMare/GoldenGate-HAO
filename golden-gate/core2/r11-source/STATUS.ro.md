# Core2 R11 — R434 / R6.73

[English](STATUS.md) · [Compilare, verificare și revenire](BUILD.ro.md) · [Registru și dovezi](EVIDENCE.json) · [Indexul surselor și digesturilor](INTAKE.json)

ASUS P5Q, Q9300 Penryn, GTX 780 Ti, Golden 26B131. Delta pornește de la [checkpointul R348 publicat](../r10-source/STATUS.ro.md).

| Domeniu | Calificare delimitată și limite |
|---|---|
| Pornire și revenire | R8 `e52e2f03` a pornit cu harta USB anterioară. R9 `3e577cbd` a fost reinstalat la 21:15, ora locală. Citirea și acceptanța după pornire rămâneau în așteptare. ISS-104 confirmă recuperarea pornirii. Cauza exclusivă USBMap rămâne nedemonstrată, deoarece a avut loc și revenirea. |
| Spotlight | PATCH-064 EXCPORT-NATIVE în R8 a tratat avalanșa observată de excepții. Citirea delimitată a găsit mds activ și zero excepții. |
| Vremea | K1za cu PATCH-063 MANAGED-SYNC a redat harta mică dinamică în observația proprietarului. Experimentele anterioare eșuate sau parțiale sunt istorice. |
| Sisteme de fișiere | Citirea și scrierea NTFS și funcționarea FAT/exFAT au PASS raportat (GG-C2U-12 și GG-C2U-11). NTFS r5 este daemonul din R8. Proba ulterioară a observat o repornire normală. Reinstalarea curată și revenirea independentă pentru r5 rămân deschise. FAT/exFAT folosește rețeta upstream HAO. |
| C2X | MacPorts minim este în uz. Xcode și uneltele de construire au fost demonstrate cu ocolirile Core2. Normalizarea de pe MBP9,1 este un rezultat separat și rămâne necalificată pe Core2. |
| Conectivitate | USB 1.1 rămâne deschis (ISS-067). Comparația Bluetooth a observat AWDL și descoperirea serviciilor, dar anunțurile Bluetooth LE Apple lipseau în ambele medii. Recepția AirDrop și descoperirea dublă rămân deschise. |
| Candidați | PATCH-066–069 rămân în evaluare pe R9, inclusiv martorii AirDrop, Find My și deblocarea cu ceasul. PATCH-055 și PATCH-062 sunt retrase. Markerii registrului nu reprezintă un număr de patch-uri active. |

Originalul R11, baza de date a registrului și dovezile private rămân în arhiva autorizată. Concluzia cauzală mai largă din raport privind USBMap este consemnată ca ipoteză nedemonstrată.

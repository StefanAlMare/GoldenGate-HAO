# Golden Gate — HAO | Șablon checkpoint / handover

[English](HANDOVER.md) · [Arhitectură](ARCHITECTURE.ro.md) · [Foaie de parcurs](ROADMAP.ro.md)

Utilizează după fiecare sarcină semnificativă, înainte de schimbarea sesiunii sau începerea implementării. Un checkpoint autorizat poate fi publicat în repository ca înregistrare bilingvă, datată; jurnalele private și intrările proprietare rămân în afara repository-ului public. Nu marca șablonul în sine drept rezultat.

| Câmp | Completează |
|:--|:--|
| Contract / commit canonic | GG-ARCH-2.2 / SHA exact citit de pe ramura implicită |
| Dată și direcție responsabilă / sesiune destinatară | Dată UTC sau cu fus; HAO / installer / update / validare |
| Scop și autorizare | Ce este permis, ce rămâne nemodificat |
| Ramură sursă / commituri | SHA înainte și după; revizii upstream |
| Țintă / gazdă | Hardware fizic, separat SMBIOS declarat, CPU/GPU; builder după caz |
| Matrice build | Golden, donator, HAO, OCLP/PSP originale, KDK/metallib după caz |
| Detectare dinamică și securitate | Ținta/rolurile detectate, proveniența, schimbări legitime UID/UUID/hash/revizie, plan reconciliat, verificări limitate tranzacției și riscul concret dacă există blocaj |
| Referință și rollback | Snapshot funcțional și System/Data/Preboot recuperabile |
| Starea rezultatului | Propus / testat sursă / testat VM / testat hardware / blocat |
| Modificări | ID/revizii rețete, proprietar fișiere, dependențe, conflicte, corecții înlocuite |
| Dovezi | Comenzi/ID teste, ieșiri/hash-uri exacte și linkuri; elimină datele private |
| Regresii și limite | Ce a trecut, ce a eșuat sau nu a fost testat; fără PASS nefundamentat |
| Impact installer / update / repair | Aplicabilitate offline, condiții înainte de primul boot, migrare/rollback |
| Următoarea acțiune concretă (obligatorie) | Recomandare tehnică prioritară; componentă, modificare/test sau alternativă, argument, rezultat așteptat și criteriu de decizie; dacă e blocat, ce dovadă lipsește și cum se obține |
| Destinația handover-ului | Sesiunea/persoana responsabilă; text de copiat dacă nu există livrare directă |

Sesiunea destinatară trebuie să recitească regulile canonice actuale și să reconcilieze reviziile, scopul și dovezile înainte de execuție. Handover-ul nu autorizează automat execuția. Păstrează dovezile finalizate și snapshot-urile funcționale. Dacă nu există modificări relevante, evită alertele repetitive.

Nu repeta verificări fără motiv tehnic; notează dovezile reutilizate, verificările punctuale necesare și lucrările independente care pot continua. O diferență față de valorile istorice nu este în sine un blocaj de securitate.

**Nu încheia cu un simplu raport.** Dacă acțiunea este autorizată, execut-o și consemnează rezultatul real; altfel, furnizează handover-ul utilizabil pentru Current Golden sau Current Work, conform responsabilității. Evită propuneri generice, teste repetitive și alerte fără valoare nouă. Nu inventa cauze sau rezultate.

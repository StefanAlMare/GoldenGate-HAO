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

## Câmpuri obligatorii E0 / evoluție controlată (2026-12-02)

Pe lângă câmpurile de mai sus, aplică regula permanentă [GG-ARCH-2.2 §10](ARCHITECTURE.ro.md#10-evoluție-controlată-și-compatibilitate-dinamică) aprobată de proprietar fiecărei intervenții, inclusiv experimentelor eșuate, temporare și retrase.

| Câmp | Completează |
|:--|:--|
| E0 / referința imediată | Inventar integral înaintea corecțiilor, referințe manifest/hash-uri/loguri și recuperare independentă; separat rezultatul primei porniri fizice, prima incompatibilitate demonstrată dacă nu pornește |
| Registrul permanent | ID/revizie stabilă, problemă, cauză demonstrată sau ipoteză nedemonstrată, soluție propusă/efectivă, fișiere/hookuri/dependențe și responsabil |
| Diferențe | Hash-uri înainte/după, inclusiv căi absente/șterse; aplicabilitate reală; set exact de modificări față de referința precedentă |
| Manifest activ | Versiuni și ordine rețete, stare activă/suspendată/retrasă/înlocuită; registru istoric separat; conflicte rezolvate înaintea activării |
| Integritate originale / semantică nativă | Verificare OCLP/PSP, inclusiv payload-uri instalate, înainte și după; comportament nativ macOS restabilit; EFI nemodificat dacă nu există autorizare separată a proprietarului |
| Dovezi funcționale și regresii | Teste diferențiale, rezultate efective și stadiu de validare; separă preflight, asamblare offline, prima pornire fizică și acceptare de producție |
| Retragere / recuperare | Procedură rollback și verificarea absenței reziduurilor în System, Data, Preboot/Cryptex, cache, KC, stuburi sau AOT; conservă independent dovezile istorice |
| Reconciliere actualizare | Versiuni/capabilități/ABI/simboluri/dependențe reale, necesitatea continuă a rețetelor, artefacte incompatibile regenerate, corecții rezolvate upstream și redundante retrase după teste; recuperare verificată |
| Reproductibilitate | Intrări originale versionate și manifest rețete HAO pentru motorul comun offline Installer/Update/Repair, fără clonă de sistem reparat sau modificări manuale nedocumentate |

Prioritate imediată: finalizează Build E și conservă E0 înaintea corecțiilor experimentale. Eșecul primei porniri trebuie conservat și diagnosticat, nu raportat ca validare. Înregistrează și retrage experimentele eșuate/redundante fără reziduuri; nu transforma UUID-urile/hash-urile/offseturile istorice în praguri permanente de eligibilitate.

Sesiunea destinatară trebuie să recitească regulile canonice actuale și să reconcilieze reviziile, scopul și dovezile înainte de execuție. Handover-ul nu autorizează automat execuția. Păstrează dovezile finalizate și snapshot-urile funcționale. Dacă nu există modificări relevante, evită alertele repetitive.

Nu repeta verificări fără motiv tehnic; notează dovezile reutilizate, verificările punctuale necesare și lucrările independente care pot continua. O diferență față de valorile istorice nu este în sine un blocaj de securitate.

**Nu încheia cu un simplu raport.** Dacă acțiunea este autorizată, execut-o și consemnează rezultatul real; altfel, furnizează handover-ul utilizabil pentru Current Golden sau Current Work, conform responsabilității. Evită propuneri generice, teste repetitive și alerte fără valoare nouă. Nu inventa cauze sau rezultate.

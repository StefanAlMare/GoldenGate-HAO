# Golden Gate — HAO | Șablon checkpoint / handover

> **Addendum operațional obligatoriu — GG-PUB-1.0 (11.12.2026):** aplică [politica publicării](PUBLICATION-POLICY.ro.md) și starea persistentă înaintea fiecărui handover sau publicări. Proiectantul șef conduce arhitectura, rutarea și schimbările vizuale/editoriale aprobate de proprietar și auditează independent publicarea. Numai Current Golden coordonează și invocă direct Work când este justificat și rămâne unicul publicator operațional. Numai expeditorul desemnat explicit per batch îl transmite. Work nu proiectează, nu editează autonom prezentarea protejată, nu execută dezvoltarea tehnică Claude și nu se autoaprobă. Decizia prevalează asupra rolurilor/rutării operaționale vechi incompatibile, nu asupra GG-ARCH-2.3, E0 sau limitelor de autorizare.

[English](HANDOVER.md) · [Arhitectură](ARCHITECTURE.ro.md) · [Foaie de parcurs](ROADMAP.ro.md)

Utilizează după fiecare sarcină semnificativă, înainte de schimbarea sesiunii sau începerea implementării. Un checkpoint autorizat poate fi publicat în repository ca înregistrare bilingvă, datată; jurnalele private și intrările proprietare rămân în afara repository-ului public. Nu marca șablonul în sine drept rezultat.

| Câmp | Completează |
|:--|:--|
| Contract / commit canonic | GG-ARCH-2.3 / SHA exact citit de pe ramura implicită |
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
| Reproductibilitate | Intrări originale versionate și manifest rețete HAO, profiluri OpenCore/EFI aprobate și eventuale diferențe macOS excepționale aprobate explicit pentru motorul comun offline Installer/Update/Repair, fără clonă de sistem reparat sau modificări manuale nedocumentate |

Prioritate imediată: finalizează Build E și conservă E0 înaintea corecțiilor experimentale. Eșecul primei porniri trebuie conservat și diagnosticat, nu raportat ca validare. Înregistrează și retrage experimentele eșuate/redundante fără reziduuri; nu transforma UUID-urile/hash-urile/offseturile istorice în praguri permanente de eligibilitate.

## Câmpuri obligatorii GG-ARCH-2.3 — cele două straturi

| Câmp | Completează |
|:--|:--|
| Alegerea stratului | HAO sau OpenCore/EFI; motiv, alternative, semantica nativă păstrată |
| Profil OpenCore/EFI | Release/schema config, diferențe/hash-uri, kext-uri/drivere, ordine, aplicabilitate, conflicte, backup EFI bootabil, test și aprobare specifică; fără scrieri automate |
| Integritate macOS/OCLP/PSP | Originale și proveniență înainte/după; separă intrările autentice de starea hibridă asamblată |
| Excepție macOS | Numai dacă este necesară: dovada insuficienței ambelor straturi, aprobarea separată explicită, delta minimă, preimagine, impact securitate/update și rollback; niciodată OCLP/PSP |
| Reconciliere | Registru și manifest activ pentru ambele straturi, revizii OpenCore/HAO/macOS/OCLP/PSP, dependențe regenerate, retrageri și regresii verificate |

Sesiunea destinatară trebuie să recitească regulile canonice actuale și să reconcilieze reviziile, scopul și dovezile înainte de execuție. Handover-ul nu autorizează automat execuția. Păstrează dovezile finalizate și snapshot-urile funcționale. Dacă nu există modificări relevante, evită alertele repetitive.

Nu repeta verificări fără motiv tehnic; notează dovezile reutilizate, verificările punctuale necesare și lucrările independente care pot continua. O diferență față de valorile istorice nu este în sine un blocaj de securitate.

**Nu încheia cu un simplu raport.** Dacă acțiunea este autorizată, execut-o și consemnează rezultatul real; altfel, furnizează handover-ul utilizabil pentru Current Golden sau Current Work, conform responsabilității. Evită propuneri generice, teste repetitive și alerte fără valoare nouă. Nu inventa cauze sau rezultate.

## Instrucțiune permanentă a proprietarului — nu te opri niciodată la un raport de dezvoltare (2026-12-03)

Aceasta întărește obligația existentă GG-ARCH-2.2 de raport plus acțiune; se aplică Current Golden, Current Work, Codex și tuturor sesiunilor ulterioare de dezvoltare.

- Într-o sarcină de dezvoltare activă, **nu încheia niciodată doar cu un raport, diagnostic, recomandare sau enunțarea pasului următor.** După analiza și raportarea dovezilor, continuă imediat cu următoarea acțiune tehnică utilă, în aceeași sarcină/același răspuns, în limitele autorizării proprietarului. Nu aștepta confirmări de primire, aprecieri sau o comandă redundantă de tipul „continuă”.
- Dacă pasul următor necesită Terminalul proprietarului sau hardware-ul fizic, pregătește și livrează scriptul efectiv executabil ori comanda exactă, cu ținta corectă, verificările preliminare relevante, rezultatul urmărit și rollback, după caz. Promisiunea de a pregăti ulterior sau o direcție generică nu constituie un pas executabil.
- Dacă un blocaj concret împiedică reparația, efectuează acum lucrările independente utile și furnizează cea mai mică acțiune concretă de recuperare sau colectare de dovezi care avansează reparația. Reutilizează sursele, jurnalele și testele validate; nu inventa rezultate și nu repeta investigații doar pentru a furniza o acțiune.
- Obligația nu anulează limitele aprobărilor explicite, monitorizarea read-only, integritatea macOS/OCLP/PSP originale, controlul EFI al proprietarului, E0 sau garanțiile de recuperare. Dacă este necesară o aprobare specifică reală, finalizează întâi pregătirea sigură și identifică exact acțiunea rămasă.

## Instrucțiune permanentă a proprietarului — verificarea istoricului proiectului înaintea oricărei reparații (2026-12-03)

Înainte de proiectarea, modificarea, compilarea, testarea, livrarea sau aplicarea **oricărei reparații, de orice fel**, verifică mai întâi istoricul relevant al proiectului. Aceasta este o precondiție tehnică obligatorie, nu o recomandare opțională, și se aplică tuturor sesiunilor de dezvoltare, inclusiv Current Golden, Current Work, Codex și agenților viitori.

- Citește regulile canonice curente, ultimele handover-uri relevante, registrul intervențiilor, manifestul rețetelor active, conversațiile/PDF-urile istorice, sursele și scripturile, bonurile/jurnalele efective și testele validate relevante pentru componentă, semnătura erorii, dependență și operațiune. Caută aceeași eroare, eșecurile similare și soluția deja demonstrată înainte de a propune o implementare nouă.
- Reconciliază intrarea/build-ul/ABI-ul curent cu aceste precedente; identifică explicit sursele, binarele și testele reutilizabile, abordările eșuate cunoscute și motivul pentru care o soluție validată anterior este sau nu aplicabilă. Reutilizează dovezile valide și implementarea existentă ori de câte ori este posibil. Nu repeta greșeli cunoscute, nu recrea artefacte recuperate și nu relua teste încă valide fără un motiv tehnic concret.
- Finalizează această verificare înainte de a livra proprietarului orice comandă de reparație sau de a solicita un test fizic. Verifică și etapele ulterioare previzibile (inclusiv compilare/linkare, instalare, selectare snapshot, boot și rollback, după caz), nu doar linia care eșuează imediat. Validează local diferența nouă în măsura posibilului; nu obliga niciodată proprietarul să redescopere o eroare cunoscută prin încercări succesive.
- Consemnează precedentul concret și decizia în bonul intervenției/checkpoint: sursa exactă sau referința istorică, ce ai reutilizat, ce ai evitat deliberat, ce ai schimbat și de ce este necesar orice test nou. Este suficientă o evidență concisă; nu transforma verificarea într-o sarcină care se termină doar cu un raport și nu întrerupe lucrările independente sigure.
- Dacă dovezile istorice relevante nu sunt accesibile, precizează exact lipsa, folosește înregistrările verificate disponibile și recuperează strict dovezile lipsă necesare; nu pretinde că verificarea a fost finalizată și nu aplica o reparație speculativă nesigură. Continuă imediat lucrările independente autorizate. Păstrează toate garanțiile privind originalele, EFI, autorizarea și recuperarea.

## Delta obligatorie registru probleme și curățare — 5 decembrie 2026

| Câmp | Conținut obligatoriu |
|---|---|
| ID-uri probleme | Stare înainte/după pentru GG-ISSUE afectate, domeniu, distincție fizic/izolat/istoric; redeschidere la regresie |
| Cauză comună / dependențe | Frontiera demonstrată și simptome dependente măsurate separat; atribuiri rămase |
| Residual artifacts & cleanup | Activ necesar / înlocuit / eșuat / rollback / necunoscut, cale, dovadă, verificare dependențe, retragere și rollback; sursele istorice utile în afara căilor active |
| Verificări proporționale | Bonuri reutilizate, dependențe efectiv schimbate, motivul oricărui rehash/rebuild costisitor sau test repetat |
| Coordonare | Thread Claude existent/nou, model chat general, model thread, Effort, Ultracode ON/OFF; checkpointuri de lectură incrementală efectivă și lacune restante |
| Publicare | Delta cronologiei și registrului bilingv; fără stări nesusținute, loguri private sau payload-uri Apple |

Continuă către următoarea acțiune executabilă. Nu transforma documentarea sau auditul integral în întreruperea unei intervenții active sigure.

## Reconcilierea obligatorie a publicării — fiecare handover Claude (10 decembrie 2026)

**Execuție centralizată — decizia proprietarului, 10 decembrie 2026.** Current Golden coordonează și execută în mod unic reconcilierea și publicarea repository-ului pentru ambele platforme. Installer MBP9,1 și Installer Core2 rămân responsabili de managementul tehnic și dezvoltarea cu Claude pe platforma proprie și transmit către Current Golden fiecare handover incremental, delta surselor și a dovezilor, fără să dubleze independent publicarea. Current Golden menține un singur inventar comun source-closure, coordonează dependențele comune, auditează HEAD-ul canonic real și publică atomic delta bilingvă scrisă, vizuală și tehnică. Obligația de reconciliere după fiecare handover Claude rămâne neschimbată; se schimbă numai responsabilitatea operațională de publicare. Proprietarul păstrează deciziile strategice, validarea fizică și toate limitele de autorizare. Această atribuire nu autorizează implementarea, scrierile EFI sau publicarea materialelor restricționate.

| Câmp | Completează |
|:--|:--|
| Delta fizică actuală | Platformă, checkpoint anterior/nou; confirmare proprietar vs raport executant; remedieri, regresii, restante și candidați neinstalați |
| Preflight GitHub | HEAD canonic și rânduri afirmație/sursă/dovadă afectate; fișiere existente reutilizate, lipsuri exacte și restricții de publicare |
| Publicare tehnică | Surse, generator, compilare/integrare, dependențe, teste, rollback, linkuri registru și source-closure; limite delimitate |
| Reconciliere vizuală și scrisă | Prima pagină bilingvă, listele realizărilor, parcursul, cronologia, registrele, profilurile/modulele și SVG-urile afectate verificate față de aceeași stare fizică |
| Coordonare între instalatori | Installer transmite delta tehnică; Current Golden execută publicarea comună, gestionează sursele comune, evită cererile duplicate și confirmă commitul; următoarea acțiune |
| Bon publicare | Commit anterior/nou sau motiv lipsă schimbări/blocaj; căi modificate; paritate bilingvă, referințe/numărători, concordanță text–grafică; verificarea obiectelor Git ale bannerelor originale |

Aplică regula permanentă din 10 decembrie din [Arhitectură](ARCHITECTURE.ro.md). Starea publicării și calificarea fizică sunt distincte.

## Delta funcțională obligatorie la fiecare handover Installer (11 decembrie 2026)

Completează acest handover existent, fără ritual suplimentar. Pentru fiecare rețetă/purtător activ schimbat: revizia efectivă veche/nouă și readback instalat, sursa/delta ordonată și dependențele sau derivarea legală, compilator/SDK/comandă/rezultat, dovezi funcționale/de regresie delimitate și limite, integrare și revenire. Referă dovezile PASS neschimbate; listează separat candidații retrași/înlocuiți și schimbările instalate necalificate. Current Golden reconciliază imediat [ACTIVE-BASELINES](../source-closure/ACTIVE-BASELINES.json), SOURCE-CLOSURE și instrucțiunile publice de construire/utilizare afectate, verificând commitul. Avansează referința acceptată doar după calificare. Nu recolta originale istorice decât dacă sunt necesare unui producător activ.

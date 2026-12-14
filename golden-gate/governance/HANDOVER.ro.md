# Golden Gate — HAO | Șablon checkpoint / handover

> **Regulă canonică obligatorie — 14.12.2026:** [GG-ARCH-COMUN-3.0-R2](ARCHITECTURE.ro.md#gg-arch-comun-3-0-r2) și [GG-GOV-INSTALLER-USB-R1](PUBLICATION-POLICY.ro.md#gg-gov-installer-usb-r1). Installer USB & Update — Strategy este direcție activă sub proiectantul șef, fără Work/Codex. Instalarea directă cu imagine utilizabilă, inclusiv neaccelerată, precedă cercetarea MetalPluginName. R2 înlocuiește R1; GG-ARCH-2.3, E0 și GG-PUB-1.0 rămân obligatorii.

> **Addendum operațional obligatoriu — GG-PUB-1.0 (11.12.2026):** aplică [politica publicării](PUBLICATION-POLICY.ro.md) și starea persistentă înaintea fiecărui handover sau publicări. Proiectantul șef conduce arhitectura și rutarea, auditează independent publicarea tehnică și redactează, proiectează, publică și verifică modificarea exactă EN/RO a homepage-ului, cu aprobarea proprietarului. Current Golden publică materialele tehnice și este singurul rol autorizat să coordoneze Work. Numai expeditorul desemnat transmite batch-ul. Decizia prevalează asupra atribuirilor operaționale anterioare.

[English](HANDOVER.md) · [Arhitectură](ARCHITECTURE.ro.md) · [Foaie de parcurs](ROADMAP.ro.md)

Utilizează după fiecare sarcină semnificativă, înainte de schimbarea sesiunii sau începerea implementării. Un checkpoint autorizat poate fi publicat în repository ca înregistrare bilingvă, datată; jurnalele private și intrările proprietare rămân în afara repository-ului public. Nu marca șablonul în sine drept rezultat.

## Handover și bon obligatoriu copiabil

**GG-HANDOVER-FORMAT-PERMANENT — regula proprietarului.** Orice handover, mandat, addendum sau bon de retur destinat altui participant trebuie să fie complet într-un singur bloc de text copiabil (writing block unde există, altfel bloc text delimitat). La început include titlul/ID-ul stabil, **Emitent**, **Destinatar** (denumirea exactă a rolului/conversației), data, starea și scopul/autorizarea. Include rezultatul sau instrucțiunile, referințele dovezilor, limitările/HOLD, decizia și următoarea acțiune concretă. Include decizia explicită de rutare a publicării când este relevantă. Nu lăsa instrucțiuni necesare în afara blocului. Proprietarul trebuie să poată copia întreaga predare printr-o singură acțiune. Documentul desemnat explicit ca mandat executabil reprezintă sarcina de lucru; nu cere un câmp separat „My request”. Un bon, o propunere sau un draft nu conferă autoritate de execuție. Niciun handover nu înlocuiește aprobarea separată obligatorie pentru intervenții fizice, EFI, operațiuni distructive, modificări vizuale ori de guvernanță. Distinge pregătit, transmis, recepționat și executat. Aplică [regulile permanente de coordonare și retenție](PUBLICATION-POLICY.ro.md#42-coordonare-permanentă-și-succesiune); la fiecare predare tehnică materială include manifestul intrări/ieșiri și retenție, bugetul maxim de stocare când este relevant, dependențele active canonice, referințele arhivate și condițiile de ridicare HOLD. Datele voluminoase rămân la sursă.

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
| Bon incremental de retenție (obligatoriu) | PĂSTREAZĂ PE SSD / ARHIVEAZĂ / CANDIDAT DELETE / HOLD: numai delta de căi/identități, consumatori, justificări, contracte de restaurare persistente și condiții de eliberare; delta de spațiu, materialele eligibile pentru GitHub și restanțele SOURCE-CLOSURE; «Fără modificări de retenție» dacă nu există delta. Nu autorizează ștergerea. |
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

Sesiunea destinatară trebuie să recitească regulile canonice actuale și să reconcilieze reviziile, scopul și dovezile înainte de execuție. Numai mandatul explicit executabil este o sarcină în limitele autorizate; handover-ul informativ nu autorizează automat execuția. Păstrează dovezile finalizate și snapshot-urile funcționale. Dacă nu există modificări relevante, evită alertele repetitive.

Nu repeta verificări fără motiv tehnic; notează dovezile reutilizate, verificările punctuale necesare și lucrările independente care pot continua. O diferență față de valorile istorice nu este în sine un blocaj de securitate.

**Nu încheia cu un simplu raport.** Dacă acțiunea este autorizată, execut-o și consemnează rezultatul real; altfel, furnizează handover-ul utilizabil pentru rolul responsabil, conform politicii canonice de publicare și coordonare. Evită propuneri generice, teste repetitive și alerte fără valoare nouă. Nu inventa cauze sau rezultate.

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

**Publicare coordonată — GG-PUB-1.0.** Installerii predau delta tehnică prin expeditorul desemnat. Current Golden menține inventarul comun de surse, reconciliază HEAD-ul real și publică documentația și materialele tehnice EN/RO. Proiectantul șef pregătește homepage-ul în același handover, aplică exact modificarea aprobată de proprietar și verifică paginile randate și legăturile după publicarea tehnică.

| Câmp | Completează |
|:--|:--|
| Delta fizică actuală | Platformă, checkpoint anterior/nou; confirmare proprietar vs raport executant; remedieri, regresii, restante și candidați neinstalați |
| Preflight GitHub | HEAD canonic și rânduri afirmație/sursă/dovadă afectate; fișiere existente reutilizate, lipsuri exacte și restricții de publicare |
| Bonul tehnic Current Golden | Pentru fiecare calculator și problemă: simptom, rezultat, restanță, configurație și nivelul probei. Commit public, paritate EN/RO, linkuri directe și verificate la surse, compilare, folosire, verificare, dovezi și revenire. Enumeră golurile exacte. |
| Predarea homepage-ului | Proiectantul șef redactează și pregătește EN/RO în același handover. După publicarea tehnică, verifică legăturile, aplică exact modificarea aprobată de proprietar și verifică randarea, bannerele și commitul editorial. |
| Coordonare între instalatori | Installer transmite delta tehnică; Current Golden execută publicarea comună, gestionează sursele comune, evită cererile duplicate și confirmă commitul; următoarea acțiune |
| Bon publicare | Leagă commitul tehnic și, când homepage-ul este afectat, commitul editorial verificat. Consemnează căile modificate per commit și eventualele restanțe. |

Aplică regula permanentă din 10 decembrie din [Arhitectură](ARCHITECTURE.ro.md). Starea publicării și calificarea fizică sunt distincte.

## Delta funcțională obligatorie la fiecare handover Installer (11 decembrie 2026)

Completează acest handover existent, fără ritual suplimentar. Pentru fiecare rețetă/purtător activ schimbat: revizia efectivă veche/nouă și readback instalat, sursa/delta ordonată și dependențele sau derivarea legală, compilator/SDK/comandă/rezultat, dovezi funcționale/de regresie delimitate și limite, integrare și revenire. Referă dovezile PASS neschimbate; listează separat candidații retrași/înlocuiți și schimbările instalate necalificate. Current Golden reconciliază imediat [ACTIVE-BASELINES](../source-closure/ACTIVE-BASELINES.json), SOURCE-CLOSURE și instrucțiunile publice de construire/utilizare afectate, verificând commitul. Avansează referința acceptată doar după calificare. Nu recolta originale istorice decât dacă sunt necesare unui producător activ.

## Protocol batch și câmpuri obligatorii — toate direcțiile

Contractul curent: GG-ARCH-2.3 + GG-ARCH-COMUN-3.0-R2 + GG-PUB-1.0, commitul actual al ramurii implicite. Înaintea mandatului Claude: checkpointuri externe efectiv citite, revizii verificate, lacune de acces, decizii și probe de acceptanță. Direcție MBP9,1/Core2/Installer USB; dependențe minime de boot vs module suplimentare; circuit și autorizare explicită, dovezi și retenție.

- LOCATE FIRST: Reader/MCP imediat; dacă indisponibil, traversare directă Google Drive ChatGPT Project Bridge/<categorie>/<data>/<batch> dacă există acces autorizat. Elimină numai prefixul ChatGPT-Live/. Identifică nume, BYTES și SHA-256 disponibil; search gol nu dovedește lipsa.
- LOCATE RETRY: aceeași traversare/relistare la 30 s, maximum 900 s; search global doar fallback. Dacă mediul nu permite retry-ul, declară limita reală; nu pretinde așteptare în fundal. La oprire indică exact eșecul.
- ANALYZE AT SOURCE: list/find/member-info/chunk/range/read, numai fragmente necesare și membrii ZIP la sursă. FULL TRANSFER doar când analiza formatului la sursă nu este posibilă, cu justificare. READ CONTENT, NOT METADATA: citește conținutul relevant înaintea răspunsului; separă digestul declarat de recalcularea efectivă.
- Respectă NU TRANSMITE CĂTRE CURRENT GOLDEN. Publică numai proiecții eligibile autorizate; niciun export brut privat.

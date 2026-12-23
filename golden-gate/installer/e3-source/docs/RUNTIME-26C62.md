# Tabelele generate din runtime-ul HAO, comparate pe 26C62 (20.12.2026)

Sursă: cache-ul dyld x86_64 din rosetta.dmg 26B131 (golden-gate-userspace-26B131) și 26C62 (IPSW 4a7db30f),
citit ca fișier (7zz + decmpfs LZBITMAP), simboluri listate cu ipsw 3.1.737 (`dyld macho -a -n`). Nimic nu e atașat.

- Biblioteci: 3945 în 26B131, 3964 în 26C62; 28 noi, 9 scoase. Din cele 3936 comune, 2247 au __TEXT de altă mărime.
- UUID-urile bibliotecilor: din 3945, doar 1 e la fel. Fiecare bibliotecă e un build nou.

Tabele pe simbol (aggspi, cxxstr, fmtattr, fmtfamily, gss, intvarargs, narrowret, regvar, sigdb, stackargs, varargs,
varcb, variants, vecfn, vlist; 3158 de simboluri): niciunul care era în 26B131 nu lipsește din 26C62. Tipurile
(semnăturile) nu pot fi verificate fără SDK-ul 27.3; aici e doar SDK 26.5.

Tabele pe UUID de imagine + adresă (cheia: UUID-ul x86_64 al bibliotecii):
| tabel | rânduri | imagini | găsite în 26B131 | găsite în 26C62 |
|---|---|---|---|---|
| archdiff | 43 | 20 | 20 | 0 |
| frozenstruct | 704 | 29 | 29 | 0 |
| mpenum | 2525 | 578 | 578 | 0 |
| swiftwalk | (cheie: cache x86_64 954AA5DE) | | | nu se potrivește |

Pe 26C62 niciun rând din aceste 4 tabele nu se potrivește: runtime-ul ar lua implicitul („nelistat”), de exemplu
frozenstruct consideră atunci orice structură „resilient”. Trebuie regenerate pentru 26C62. Generatoarele nu sunt în
repository (runtime/CONTRIBUTING.md: „The generators of src/*_gen.inc are not in this repository”).

## Remapare (tools/swift_types.py, tools/remap.py) — candidați în gen-26C62/

Fiecare rând: tipul de la (UUID, offset) citit în cache-ul x86_64 26B131 trebuie să aibă exact numele din rând
(comentariu sau câmp), apoi e căutat după (install name, nume calificat, fel) în același image din 26C62.

| tabel | rânduri | nume verificate pe 26B131 | găsite unic în 26C62 | lăsate deoparte |
|---|---|---|---|---|
| frozenstruct | 704 | 704 | 704 | 0 |
| archdiff | 43 | 43 | 43 | 0 |
| mpenum | 2525 | 2500 | 2474 | 51 (25 nume nerecunoscute de cititor, 3 image-uri dispărute, 20 tipuri dispărute, 3 ambigue) — mpenum-dropped.txt |
| swiftwalk | 141 tipuri | — | cheie pe nume mangled; cele 9 UUID-uri de bibliotecă mutate pe 26C62 | — |

frozenstruct e sigur prin construcție: @frozen e o promisiune ABI permanentă. archdiff, mpenum și swiftwalk păstrează
valorile din 26B131: aranjamentul (biți liberi, tag-uri, mărimi) trebuie recalculat din cache-urile x86_64 și arm64e
26C62. Runtime-ul verifică la rulare mărimea, pasul, flag-urile și numărul de XI față de tipul viu (rândul „layout”),
dar imaginile tag-urilor (10 rânduri CONVERT) și măștile mpenum nu sunt verificate la rulare. Cache-ul x86_64 al tabelei
swiftwalk e cel refăcut de Golden Gate (954AA5DE pentru 26B131), deci pentru 26C62 vine din refacerea cryptex-ului.

## Declarații comparate (tools/fields.py, tools/drop-changed.py) — 20.12.2026

Pentru fiecare rând remapat: câmpurile tipului (nume, tip mangled cu referințele simbolice rezolvate la nume, flag-uri)
și, recursiv, ale tipurilor din același image la care trimit, în cache-ul x86_64 26B131 față de 26C62. Aceeași
declarație în același modul ⇒ aceleași intrări pentru aranjament (biți liberi, tag-uri, XI).

| tabel | comparate | declarație identică | schimbată | ilizibilă | rămân în gen-26C62 |
|---|---|---|---|---|---|
| archdiff | 43 | 42 | 1 (NewsFeed.FormatGroupBinding.Image: FormatSymbolConfig cu cazuri noi, indirecte) | 0 | 42 |
| mpenum | 2474 | 2216 | 230 (37 în câmpurile proprii) | 28 | 2216 |

Rândurile scoase sunt în *-dropped.txt cu motivul. Fără rând, runtime-ul (Enum.c native_spare_of) folosește testul
conservator pe biți și dovada la rulare: refuză mai mult, nu greșește. Cache-ul arm64e nu a fost citit: declarația e
aceeași sursă pentru ambele arhitecturi; recalcularea pe arm64e rămâne pentru rândurile scoase, dacă se cer înapoi.
swiftwalk se închide la refacerea cryptex-ului 27.3 (cheia e UUID-ul cache-ului refăcut).

## Regenerate din cache-urile 26C62 (21.12.2026) — înlocuiește remaparea pentru mpenum și archdiff

Am scris generatoarele care lipseau din repository (r2-26c62/tools):
- mpenum_dump.py citește înregistrările __swift5_mpenum ale fiecărei imagini, din cache-ul x86_64 și din cel arm64e
  (slide v2 și v5).
- mpenum_calc.py calculează rândul după regulile de layout IRGen descrise în antetul tabelei. Am calibrat trei lucruri:
  - XI = 2^(biți liberi + 8·octeți extra) − tag-uri, iar 0x7fffffff de la exponentul 31 în sus;
  - flag 2 se pune numai împreună cu flag 1;
  - flag 4 se pune când fiecare XI e codat la fel (~k pe 32 de biți, risipit în biții liberi).
  Măștile se iau pe reuniunea celor două intervale.
- mpenum_gen.py scrie tabela.
- archdiff_dump.py și archdiff_gen.py: câmpurile tuturor struct/enum din ambele arhitecturi. Un rând apare când
  arhitecturile adaugă sau scot câmpuri sau cazuri (după nume): 's', 't' sau 'p'. Un câmp care diferă doar ca tip
  nu face rând, fiindcă runtime-ul îl găsește recursiv în tipul guest.

Ce verifică generatoarele:
- XI x86_64: toate cele 2525 de rânduri ale tabelei 26B131 recalculate din cache-ul x86_64 26B131 sunt exacte.
  Cache-ul arm64e 26B131 nu e aici.
- mpenum 26C62: toate cele 2216 rânduri păstrate (aceeași declarație) ies identice, câmp cu câmp, inclusiv
  măștile.
- archdiff 26C62: cele 42 de rânduri păstrate ies identice și nu apare niciun altul.

| tabel | rânduri | rânduri păstrate, identice | rânduri noi |
|---|---|---|---|
| mpenum | 2593 | 2216 | 377 |
| archdiff | 42 | 42 | 0 |

Cele 377 de rânduri noi la mpenum:
- 221 din cele „declarație schimbată”. La 40 dintre ele valorile 26C62 diferă de cele din 26B131, deci a fost
  corect că nu le-am purtat. 9 nu mai au rând.
- 28 cu „referință ilizibilă” la cititorul vechi.
- 2 dintre cele ambigue.
- tipuri noi din 26C62.

Lăsate deoparte: 5 (gen-26C62/mpenum-left-out.txt).
- 2 au numărul de cazuri diferit pe arhitecturi și sunt deja în archdiff.
- 3 au două înregistrări arm64e cu același nume.

archdiff: NewsFeed.FormatGroupBinding.Image nu mai diferă pe arhitecturi în 26C62, deci nu mai are rând.

Remarcă: fields.py citea o deplasare relativă 0 ca adresă. La un tip fără descriptor de câmpuri, citea octeții care
urmau. Asta a putut doar să scoată în plus rânduri la compararea 26B131/26C62 (conservator). archdiff_dump.py o
tratează corect.

## Runtime 27.3: copia, tabelele și verificările (21.12.2026)

Copia este r2-26c62/runtime-26C62: o clonă a R4.1/hao/runtime, pe care am pregătit-o cu tools/assemble_runtime.py.
În repository nu am schimbat nimic.

| tabel | 26C62 |
|---|---|
| mpenum, archdiff | regenerate din cache-urile 26C62 (secțiunea de mai sus) |
| regvar (154), variants (50) | regenerate (tools/regvar_gen.py, variants_gen.py): aceleași rânduri ca 26B131 |
| frozenstruct (704) | remapate, cu numele verificate |
| aggspi, cxxstr, fmtfamily, vlist | purtate. Am comparat codul x86_64 al fiecărei funcții între 26B131 și 26C62, instrucțiune cu instrucțiune, cu operanzii relativi rezolvați la ținte (tools/codeid_x86.py). Același cod: aggspi 515/525, fmtfamily 76/78, cxxstr 21/21, vlist 16/16. Cele 4 funcții vlist rămase sunt Ruby, care nu e în cache; rândurile lor vin din SDK. Funcțiile cu cod schimbat (cadru, registre, constante) sunt numite în antetul fiecărui tabel. |
| enumabi, swiftguest | fără rânduri, ca în 26B131; nu le-am regenerat |
| swiftwalk, swiftcall | rămân la 26B131 până când cache-ul cryptex 27.3 este refăcut (cheia lor e acel cache) |

Stamp-ul este 27.3 (26C62). În generated.lock, 11 tabele de cache sunt legate de cache-ul x86_64 26C62
(2FAF0E8B…), verificate față de cel arm64e (E5C038AD…), cu export_id gg-26c62-r1. Am scos din lock cele 3 contracte de
valoare optional-data-26B131: imaginile lor țintă nu există în 26C62, deci adaptorul URLRequest.httpBody nu se
aplică pe 27.3 până la o recenzie nouă. Verificarea generated-lock din ci/contract raportează doar swiftwalk și
swiftcall, adică exact ce rămâne pentru cryptex.

Am construit copia cu comutatoarele de test (B=build-ts TEST_SWITCHES=1, rc=0). Pentru calea cu spațiu am pus
REPRO= și OSO=, care schimbă doar căile de depanare.

Verificări:
- host: tests/host/swift_table_rows.c trece cu biblioteca nouă: „PASS all 2593 enum table rows and masks”.
- Testele guest care ating tabelele (svmpenum, svarchdiff, svfacts, svrowimage, svnoncopy, svnativeopt, layoutxi,
  aggspi6, atoken, swiftlayout) pică pe acest Mac Pro la fel cu runtime-ul 26B131 neschimbat, construit lângă el.
  Rezultatul fiecărui test e același pe ambele (check-tables.results și check-tables-baseline-26B131.results).
- Cauza: acest Mac Pro rulează macOS 26.7.4 pe x86 și nu poate rula arm64 nativ („arch: Unknown architecture:
  arm64”). Aceste teste se rulează pe MacBook.

## Completări (21.12.2026, după observațiile coordonatorului)

- Funcțiile cu cod schimbat: _FatalErrorV a fost o alarmă falsă. E ultima funcție a imaginii, iar unealta citea 4 KB
  după ea; acum se oprește la prima ieșire, iar codul iese identic. Pentru celelalte 11 am recitit din codul 26C62 ce
  argumente citește fiecare funcție la intrare (tools/abi_footprint.py: registre, %al, locuri pe stivă). Ies aceleași
  ca în 26B131, deci rândurile sunt derivate din 26C62 (mpenum-regen/changed-12-verdict.json). Antetele aggspi și
  fmtfamily spun asta.
- Contractul URLRequest.httpBody: tools/vc_regen.py găsește ancorele după relațiile dintre ele. Pe 26B131 reface exact
  contractul, pe x86_64 și pe arm64e; cache-ul arm64e 26B131 l-am scos doar în citire din IPSW-ul din store, în
  b131-arm64e/. Pe 26C62 codul fiecărei ancore e același, deci optional-data-26C62.json are aceleași layout-uri, cu
  adrese, dimensiuni și hash-uri noi. E în lock, iar hao_catalog_gate îl re-dovedește pe cache-ul x86_64 26C62.
  Gate-ul pică doar pe swiftwalk și swiftcall, care așteaptă cryptex-ul.
- Mediul de lucru: env.sh pune toate fișierele temporare și cache-urile în INSTALLER/tmp și INSTALLER/env, inclusiv un
  mktemp propriu (cel din macOS ignoră TMPDIR).
- Providerul async (libhao_async_contract.dylib) nu intră în pachetul 27.3. Cel din 27.2.1 este construit și numit
  pentru 26B131, iar sursa lui nu e aici. Providerul e opțional: docs/async-contract.md spune că fără el execuția
  continuă fără adaptare, deci apelul nu este refuzat. Referința MBP91 S5 nu îl are nici ea, așa că pe 27.3 suntem ca pe
  MacBook, fără regresie.

## Unitățile de interfață 27.3 (21.12.2026)

tools/units_regen.py a mutat cele 1896 de unități 27.2.1 pe cache-ul 26C62 (units-26C62/if). Fiecare unitate merge la
biblioteca de la aceeași cale, sub UUID-ul ei 26C62. Un rând se păstrează doar dacă:
- numele lui nu e exportat în niciunul dintre cache-uri (runtime-ul leagă rândurile după numele exportat, deci rândul e
  inert);
- e un refuz sau un motiv;
- codul x86_64 e același;
- pentru un rând fără dovadă de cod, argumentele citite sunt aceleași.

Rezultat: din 50730 de rânduri, 50656 păstrate și 74 scoase.
- Păstrate: 17492 cu același cod, 382 cu aceleași argumente, 32780 inerte, 2 refuzuri.
- Scoase: 29 cu cod schimbat sub o dovadă de cod, 16 cu argumente schimbate, 29 cu exportul dispărut.

hao_ifunit match: 1894 din 1894 unități numesc o imagine a cache-ului 2FAF0E8B. Raportul complet, cu fiecare rând scos,
este în mpenum-regen/units-26C62-report.json.

Pe drumurile reparațiilor MBP91 s-au scos rânduri în patru biblioteci, toate cu cod schimbat sub dovadă, sau cu export
dispărut la WindowManager:
- SkyLight 12: SLSDisplay*UserAdjustment*, _SLPSEqualProcess;
- CoreWiFi 4: CWFIsCodesignedByApple, CWFNetworkHas2GHzBSSPresence și altele;
- SpotlightIndex 4;
- WindowManager 4 getter-e Swift.

Două biblioteci nu mai există în 26C62:
- MusicUI_Mac (73 de rânduri): Apple a mutat codul în MusicUI.framework, sub alt nume de modul Swift, așa că niciun nume
  vechi nu mai există;
- SiriInstrumentationManifest (2 rânduri, ambele ajutoare IRGen inerte).

Cele 3 biblioteci de thunk-uri sunt purtate neschimbate, pentru că nu depind de cache.

### Rândurile MBP91 recalculate și MusicUI (21.12.2026)

- SkyLight 12, CoreWiFi 4, SpotlightIndex 4: rânduri result-only-v1 (rezultat boolean îngust), scoase pentru că s-a
  schimbat codul. Le-am re-dovedit din codul 26C62, pe ambele felii, cu tools/resultproof.py:
  - arm64e: la fiecare ieșire, w0 vine din cset, mov #0/#1 sau echivalent, fără apel între;
  - x86_64: la fiecare ieșire, octetul de rezultat e scris după ultimul apel;
  - o ramură de coadă sau una indirectă înseamnă refuz.
  Regula e mai strictă decât generatorul original: pe 26B131 confirmă 190 din 487 de dovezi (restul le refuză din prudență, nu le contrazice).
  Toate cele 20 de rânduri trec, așa că sunt puse înapoi în unități. Motivul fiecărui rând spune "re-proved on 26C62"; nu
  inventez un hash de felii.
- Cele 29 de funcții scoase de Apple (inclusiv WindowManager 4) sunt notate ca absente.
- MusicUI_Mac → MusicUI.framework (modulul Swift MusicUI_Mac a devenit MusicUI):
  - 1 rând exportat are același cod sub noul nume și e păstrat;
  - 3 nu au corespondent;
  - 69 sunt inerte în ambele cache-uri.
  Rândurile sunt adăugate în unitatea MusicUI dd085404, iar cele 48 deja existente acolo nu sunt atinse.
- Celelalte 45 de rânduri scoase, cu cod sau argumente schimbate în afara drumurilor MBP91, se recalculează după
  pachetul HAO 27.3.

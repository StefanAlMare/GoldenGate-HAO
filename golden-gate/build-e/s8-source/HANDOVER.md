# [MBP91] GG-HANDOVER-CHATGPT-R8 · Predare MBP91 (de la GG-MBP91-HANDOVER-R2, 10.12.2026 20:45, până la 11.12.2026 18:25)

**R8 = pachetul final unic.** Înlocuiește R7, GG-RECONSTRUIRE-MBP91-R1 și R2 (conținutul lor e aici). Ordinea de citire: `00-INDEX.md`.

**Etichetă:** MBP91 (MacBook Pro 9,1) · **De la:** Claude, dezvoltare Golden Gate · **Către:** ChatGPT, Installer MBP9,1 · **Se citește după:** GG-MBP91-HANDOVER-R2 (zip `GG-MBP91-HANDOVER-R2.zip`) și livrările de surse GG-MBP91-GITHUB-SURSE-R1, R4-DELTA, R5-DELTA (11.12 01:38–02:17, deja la voi).
**CORE2 nu e inclus** (Alex, 11.12 17:19: handover-ul de acum e doar pentru MacBook Pro; Core 2 vine separat).
Toate orele sunt ora României (UTC+2).

**Registre incluse, versiunile curente = starea reconciliată S8** (`MBP91/registry-current/`, regenerate 11.12 18:16 din inventarul măsurat S8; delta în `GG-RECONCILIERE-S8-R1.md`):

| Fișier | SHA-256 original (project-files) | Notă |
|---|---|---|
| GG-PATCH-REGISTRY-R1.json | a95818bc… | 72 de probleme, 68 de rețete (**51 contabilizate**: STACKWORDS r5 trecut la retras), 24 retrase/înlocuite; §0 nou = starea S8 |
| GG-PATCH-REGISTRY-R1.md | 20707593… | |
| GG-HW-PROFILE-APPLE-MacBookPro9,1-R1.json | f4e1725d… | pornire S8; secțiunea separată `modul_wifi_separat` |
| GG-HW-PROFILE-APPLE-MacBookPro9,1-R1.md | a7612846… | |
| GG-MANIFEST-MBP91-R1.json / .md | bb0745e4… / bedcb2d0… | descrie S8 (nu mai K1g/L1) |

Copiile din pachet sunt redactate (calea utilizatorului → `/Users/gg-user` etc., vezi `REDACTIONS.json`), deci hash-ul lor diferă de original; conținutul tehnic e identic. Generatorul și pașii de actualizare (`upd_s4*` … `upd_s6zb`, `gen.py`, `profile.py`, `data.py`) sunt în `MBP91/registry-current/generator/`.

---

## 00. Ce e nou în R8 față de R7
- **Acceptanța S8** (GG-S8-Dupa r3, 17:25–18:07): PASS 43 / FAIL 1; singurul FAIL = ISS-070 (meniurile Finder, problemă veche, nu regresie) → S8 rămâne. Vremea integral PASS; AirDrop iMac → MacBook PASS, MacBook → iMac de reprobat în S9. Detaliu: `GG-RECONCILIERE-S8-R1.md`.
- **Registrele reconciliate** pe o singură stare măsurată S8 (răspuns la Installer §1, §5, §6), incluse aici.
- **Pachetul de reconstruire complet** în `RECONSTRUIRE/` (fostul GG-RECONSTRUIRE-MBP91-R2): surse, construire, probe, instalare, rollback separate; arborele libhao L6 se reface offline și se verifică cu sha256 complet; modulul Wi-Fi separat.

## 0. Pe scurt

- **Starea reală acum:** MBP91 pornește din **S8, snapshot 77A5E856** (instalat 17:10–17:13, `GG_S8_INSTALARE=PASS`) = S7 + **libhao L6 1758a308** (UUID C8A4CAEE). L6 = L1 c3c11435 + **26 GG-HAO-STACKWORDS-L1 r1** (59b5d58f), **fără** garda PLANWORD (22/23) și **fără** LOWLIMIT-LAZY (25). Neatinse: K1h d879e3c6, identitatea r5h 3e5e48fd, OBJC-GAP r1, symptomsd 6acdb231, ingress c79544cf, definiții 26B131-4, Data, Cryptex S4 (adaptorul 4DEF3949). Niciun snapshot șters. Rollback: `GG-SNAPSHOT-S8.command --rollback --approve aaba6be7db` (disc la iMac).
- **S8 acceptat** (vezi §00). **S9 (curățenie: GENRES-BARE 06, copia ARCHIVE-GUARD din identitate; TEXVIEW doar cu probă) în lucru în threadul MacBook, nerulat.** Ordinea lui Alex: ISS-070 → ISS-053/071 → ISS-068 → ISS-069.
- **Închise de la R2:** ISS-060 fundalul dinamic al Vremii (S4, AIR-AMP), ISS-061 mini-harta cu precipitații (S5, K1h), ISS-062 symptomsd (S4, OBJC-GAP), ISS-056 AirDrop iMac → MacBook (S6, STACKWORDS; reconfirmat S7), ISS-020, 023, 042, 054 (deja în R2), ISS-037 sisteme de fișiere (Alex: merg).
- **Deschise:** ISS-070 (meniurile Finder, reparația e L6/S8, în verificare), ISS-053 (findmylocateagent, reparația reală de făcut), ISS-071 (`log stream`, studiat cu 053), ISS-068 (MacBook dublu în AirDrop), ISS-069 (lecția Kepler i16 pe GT 650M), ISS-063 (logd_reporter, de reverificat).
- **Amânate de Alex (11.12 15:15):** USDZ/3D în Preview (ISS-055), SwiftPM (ISS-009), Thunderbolt/display (ISS-044, până e pe SSD). **La voi/proprietar:** EFI (ISS-047), sursele pentru GitHub (ISS-065).

## 1. Cronologie

| Oră | Ce | Rezultat | Dovadă în pachet |
|---|---|---|---|
| 10.12 21:07–21:29 | Curățenie spațiu iMac (cererea din R2, aprobată de Alex) | 2 construcții S3 intermediare șterse (60,0 GB liberi), apoi `GG-R5B/.../work` 28 GB (71,1 GB liberi) | `evidence/GG-ETAPA2/rapoarte/Curatenie-*` |
| 21:25–21:35 | GG-OBJC-GAP r1 pe symptomsd (privat) | PASS: symptomsd 9be3af59 → 6acdb231 (LC_LOAD_DYLIB libGGGap) | `OBJCGAP-Symptomsd-*` |
| 21:39 | GG-S4-Construire | cache S4 72C64D87 + os.dmg 7cf929cb, adaptorul 4DEF3949 (AIR-AMP r1) | `Construire-S4-*` |
| 23:00 | L2-Construire r2 | L2 86be8804 (PLANWORD r1) recalificat | `L2-Construire-20261210-230030.txt` |
| 23:21–23:27 | GG-S4-Calificare | probe păstrate în `keep/` | `S4-calificare-*` |
| 23:57–00:15 | **S4 instalat** (snapshot 79F146C4), pornit 00:20 | `evidence/GG-SNAPSHOT-S4/` | `Instalare-S4-*` |
| 11.12 00:40–00:47 | GG-S4-Dupa + GG-S4-Colect | scriptul: FAIL 2 / PASS 36; registrul: fundal dinamic **acceptat de Alex** („animat și fluid”, ISS-060); symptomsd 0 căderi, `GG_X86_OBJC_GAP ADDED -[CWFNetworkProfile isConnectivityAssistEnabled]` (ISS-062); cele 2 FAIL = sharingd (ISS-056) și un artefact de interogare | `Dupa-S4-*`, `S4-colect-*/ld-gap.txt` |
| 01:21–01:29 | GG-VREME-R5-K1h (privat) + L3 (PLANWORD r2) | K1h d879e3c6 PASS; L3 684ebba5 | `GG-VREME-R5/`, `L3-Construire-*` |
| 01:49–01:54 | **S5 instalat** (852213D1) = S4 + K1h + L3 | | `GG-SNAPSHOT-S5/`, `Instalare-S5-*` |
| 02:04–02:12 | GG-S5-Dupa | scriptul: FAIL 3 / PASS 33; **Vremea acceptată complet** (ISS-061: precipitații în miniatură, harta mare, fundal); AirDrop iMac → MacBook tot cere cod (ISS-056 deschis, PLANWORD r2 n-a reparat) | `Dupa-S5-*`, `S5-diag-*` |
| 02:56–09:48 | GG-L4-Construire, 6 rulări | STACKWORDS r1 → r5 (fiecare rulare a corectat o cauză găsită în rularea anterioară); L4 b1df476d = L1 + PLANWORD + STACKWORDS r5 | `L4-Construire-*`, `patches/libhao/istoric/` |
| 10:37–10:39 | **S6 instalat** (45D942CC) | | `GG-SNAPSHOT-S6/` |
| 10:57–11:23 | GG-S6-Dupa | scriptul FAIL (criteriu); **AirDrop funcțional în ambele sensuri** (Alex; „n” a fost greșeală de tastare) ⇒ **ISS-056 REZOLVAT** de STACKWORDS | `Dupa-S6-*` |
| 11:43 / 12:19 | ISS-053 Sondă + Amprentă (findmylocateagent) | opririle sunt de jetsam (limită memorie), nu doar căderi | `ISS053-*` |
| 12:45 | L5 = L4 + 25 LOWLIMIT-LAZY | 2b148d7e | `L5-Construire-*` |
| 14:07–14:09 | **S7 instalat** (B5383CCA) | | `GG-SNAPSHOT-S7/` |
| 14:23–14:53 | GG-S7-Dupa | AirDrop iMac → MacBook funcțional (fișierul a ajuns), sharingd 0 căderi; **findmylocateagent tot oprit de kernel de 22 de ori ⇒ LOWLIMIT-LAZY n-a funcționat** | `Dupa-S7-*`, `S7-diag-*/lowlimit.txt` |
| 15:08–16:10 | ISS-070 meniurile Finder: Meniuri, Test ×4, Istoric 3 zile | blocajul e o stare rară (azi de 3 ori). Cu 7 s înainte de primul eșec (15:02:18) garda PLANWORD a rescris starea ferestrelor în WindowManager; apoi `canBecomeKeyWindow=NO` pe fereastra meniului. Alex: repetat de ~1000 de ori, nu se mai reproduce, fără alte teste | `ISS070-*` |
| 16:24–16:45 | **GG-L6-Construire** | PASS 45 / FAIL 1 (alarmă falsă: avertisment vechi din ffi_bridge.c, prezent și la L5) / INFO 3; exporturi −9 `_hao_pw_*`, +`_hao_shared_plans_lo/_len`; 0 linii PLANWORD; marcajele PLANWORD/LOWLIMIT absente din binar | `L6-Construire-20261211-162417.txt` |
| 17:07–17:13 | **S8 instalat** (77A5E856) | `GG_S8_INSTALARE=PASS`; întâi scoate ce n-a mers (fără resturi), apoi pune L6 | `GG-SNAPSHOT-S8/`, `Instalare-S8-*` |
| 17:12 | Profilul MBP91 regenerat | Wi-Fi **BCM43602** (PCI 14e4:43ba, subsistem 106b:0133, SimpleBCM 1.2.2), Bluetooth **BCM20703A1** (USB 05ac:8290, firmware v169 c4825) | `registry-current/GG-HW-PROFILE-*` |

Notă: verdictele `GG_Sx_DUPA=FAIL` din scripturi sunt pe criteriile automate; acceptarea fiecărei reparații e în registru, cu motivul fiecărui FAIL (criteriu prea larg, artefact sau problemă încă deschisă).

## 2. Patch-uri libhao (`MBP91/patches/libhao/`)

| Patch | SHA-256 | Stare |
|---|---|---|
| 24-HAO-STACKWORDS-r5 | 0397f8ab… | a reparat ISS-056 (AirDrop); în L4/L5 |
| **26-HAO-STACKWORDS-L1-r1** | 59b5d58f… | **ACTIV în L6/S8**: același cod STACKWORDS r5, aplicat direct pe L1 (fără PLANWORD) |
| RETRAS-in-L6/22-HAO-PLANWORD-GUARD-r1 | 99ebb7c5… | scos în L6: n-a reparat ISS-056; suspect principal ISS-070 |
| RETRAS-in-L6/23-HAO-PLANWORD-GUARD-r2 | c03bcae6… | scos în L6, idem |
| RETRAS-in-L6/25-HAO-LOWLIMIT-LAZY-r1 | 062c4520… | scos în L6: n-a oprit jetsam-ul (ISS-053) |
| istoric/24-HAO-STACKWORDS-r1…r4 | | versiuni intermediare, nu se publică ca active |

Arborele L6: L1 c3c11435 (publicat în R1: R3 c8fca352 + 06–21) + 26 ⇒ arbore 9c35a9bb. Contractul de construire e în `sources/GG-ISS070/L6/` (`mk_l6.py`, `GG-L6-Construire.command`).

## 3. Ce rămâne de închis pe MBP91

| # | Problema | Stare | Pasul următor |
|---|---|---|---|
| 1 | **ISS-070** meniurile Finder se blochează | reparația = L6 (PLANWORD scos), instalată în S8 | GG-S8-Dupa + folosire normală; Alex validează prin folosire, nu prin teste |
| 2 | **S9 curățenie** | pregătit, nerulat | scoate TEXVIEW r1 (K1, n-a reparat fundalul), copia gărzii arhivei din identitate (adaptorul o are deja), GENRES-BARE (06, încercare AirDrop ratată). Separat de S8 ca să se știe ce a stricat ce |
| 3 | **ISS-053** findmylocateagent / WallpaperAgent | LOWLIMIT scos; cauza reală e în cod oaspete HAO pornit din job Swift Concurrency | reparația sistemică în HAO, studiată împreună cu ISS-071 |
| 4 | **ISS-071** `log stream` cade în libhao run_loop | ocolit în teste cu `log show` | același studiu cu ISS-053 (argumentele blocului prin `hao_callback_with_sig`) |
| 5 | **ISS-068** MacBook-ul apare de două ori în AirDrop pe iMac | nicio reparație încercată | după 070 și 053 (ordinea lui Alex: 070 → 053 → 068) |
| 6 | **ISS-069** MPS i16 pe GT 650M (lecția Core 2) | doar consemnat | verificare doar-citire pe GT 650M, după 068 |
| 7 | ISS-063 logd_reporter | 0 căderi pe L2; de reverificat pe L6 | din GG-S8-Dupa |
| 8 | Snapshot de închidere | interzis cât sunt erori urmărite deschise (regula proiectului) | după 070/053/068 |

## 4. Structura pentru GitHub (detaliu în `MBP91/GG-INVENTAR-PATCH-R1-MBP91.md`)

Regula lui Alex (11.12 17:04):
- **A. GG-MBP91-GENERAL r1**: un singur patch pentru tot hardware-ul original al modelului, cu cheie fixă (`MacBookPro9,1`, `Mac-4B7AC7E43945597E`, PCI 8086:0166 + 10de:0fd5), declarat pe matricea de generații: HAO runtime lythka/hao-runtime e0422273 + hao-patcher eb2beab7; HaoExec 0.3.0 + Lilu 1.7.3 (EFI, proprietar); macOS Golden 27.2.1 (26B131), cache dyld 262FA161; OCLP b36abba + PSP 2.0.9. După curățenie: **32 de rețete fără ramura USDZ, 45 cu ea**.
- **B. GG-MBP91-WIFI r1**: modul separat pentru placa adăugată (BCM43602 + BT BCM20703A1, SimpleBCM 1.2.2 compilat pentru Golden), pe aceleași generații și pe cheia plăcii. Partea de driver stă în EFI (proprietar). În HAO nu e nicio rețetă Wi-Fi activă. Iconița Ethernet/Wi-Fi = comportament nativ Apple, fără patch.
- O generație nouă (alt HAO, macOS sau OCLP) înseamnă recalificare și o linie nouă în matrice.
- Patch-urile nefolosite se scot cu prima ocazie; nu se publică ca active variantele retrase, testele, markerii, cache-urile și componentele Apple/OCLP/PSP.

## 5. Decizii strategice și ce poate face ChatGPT

**Stadiul:** suntem aproape de final. **Vezi și §5b, obligatoriu înainte de GitHub.** După S8-Dupa și S9 rămân trei defecte reale (053+071, 068, 069) și decizia pe ramura USDZ. Toate cele vizibile zilnic (Vremea, AirDrop, Safari, camera, Xcode, Finder Rețea) sunt închise.

**Decizii de luat (Alex, cu recomandarea noastră):**
1. **Ramura USDZ (13 patch-uri libhao 08–16, 18–21):** recomandăm scoaterea din libhao într-o L7 de curățenie după ISS-070, păstrată pe GitHub ca serie opțională „HAO-USDZ-CONFORMANCE” (corectă tehnic, fără beneficiu vizibil cât 3D-ul e amânat).
2. **Ordinea finală:** S8-Dupa → S9 curățenie → ISS-053/071 (o singură libhao) → ISS-068 → ISS-069 → snapshot de închidere → pachetul GitHub A + B.
3. **Publicarea:** GitHub e la voi și la proprietar (Claude nu scrie pe GitHub). Pachetul acesta dă patch-urile, contractele de construire, rapoartele și registrele; sursele lipsă din R1 sunt tratate în R4/R5-DELTA.

**Întrebări concrete pentru ChatGPT (ce ne poate ajuta din ce s-a făcut online între timp):**
1. **HAO upstream:** există în lythka/hao-runtime (după e0422273) sau în hao-patcher (după eb2beab7) corecturi pentru: (a) valori din planul HAO care ajung în date Swift ale procesului (ce rezolvăm cu STACKWORDS); (b) căderi în cod oaspete pornit din joburi Swift Concurrency sau din callback-uri XPC (`run_loop` / `hao_callback_with_sig`, ISS-053/071)? Dacă da, commit-ul exact, ca să-l portăm sistemic în loc să reinventăm.
2. **OCLP / PatcherSupportPkg mai noi decât b36abba / 2.0.9:** ceva nou pentru Kepler pe Metal 3802 (amplification, intrinseci `.i16` în MPS, ASTC) sau pentru AirDrop/AWDL pe Broadcom adăugat? Ne interesează doar ce se poate folosi în HAO (adaptările software Build E se fac exclusiv în HAO).
3. **ISS-068 (Mac dublu în AirDrop):** e cunoscut online, pe Mac-uri cu OCLP sau cu placă Wi-Fi schimbată, că un Mac apare și ca persoană și ca computer? Cauza documentată (identitate Continuity/Bluetooth, cont iCloud, `sharingd`)?
4. **SimpleBCM:** există o versiune mai nouă decât 1.2.2 cu schimbări pentru AWDL/AirDrop? (Doar informativ; EFI-ul rămâne la proprietar.)
5. **GitHub:** confirmați că structura A (general MBP91) + B (modul Wi-Fi) cu matricea de generații e cea pe care o publicați, și spuneți ce vă mai lipsește din pachet.

## 5b. OBLIGATORIU pentru ChatGPT: patch-uri aplicate înainte de 06.12.2026

Cerința lui Alex (11.12 17:23): **înainte de orice publicare pe GitHub, ChatGPT verifică dacă există patch-uri aplicate pe MBP91 înainte de 06.12.2026 care nu apar în registrul de patch-uri sau în inventar. Le contabilizează și le atestă, sau le declară retrase.**

**De ce e nevoie:** registrul GG-PATCH-REGISTRY și profilul hardware există din 06.12.2026. Inventarul (`MBP91/GG-INVENTAR-PATCH-R1-MBP91.md`) acoperă patch-urile active din registru de la începutul lui. Ce s-a făcut înainte de 06.12 apare doar dacă a fost trecut ulterior în registru: cele 31 de rețete Build E (`build_e_31_retete`, din Recipe-plan.json 1b827728…), rețetele R3–R5 și familiile canonice din `registru_canonic` (GoldenGate-HAO@f8f10ab6). Orice altă intervenție mai veche, documentată doar în handover-urile de atunci sau făcută direct pe sistem, poate lipsi.

**Ce verificați (surse):**
1. Handover-urile de dinainte și din jurul datei de 06.12: `GG-HANDOVER-20261205/` (seara și ACUMULAT), `GG-HANDOVER-20261206/`, `GG-HANDOVER-20261207/` (R3 studiu și acceptanță, noapte, R4 intrare), `GG-HANDOVER-20261208/` (R4 pregătit și instalat, R5 faza 2, cu arhivele .tar.gz) și `GG-HANDOVER-MBP91-R1/` (09.12: pachetul GitHub R1 și registrul de atunci).
2. Istoricul construirii Build E: `GoldenGate-BuildE-R0/` (R5 Foundation Recipe-plan, R6–R13) și seria GG-E-R7Rx de pe iMac, plus livrările GG-MBP91-SOURCE-CLOSURE-R1, AUDIT-A1 și GITHUB-SURSE-R1/R4/R5-DELTA.
3. **Sistemul instalat comparat cu registrul:** inventarul măsurat al fiecărui snapshot (`MBP91/evidence/GG-SNAPSHOT-S8/GG-S8-inventar-activ-masurat.txt` pentru starea curentă, plus S4–S7) și `GG-MANIFEST-MBP91-R1` față de lista de rețete active din registru. Orice fișier modificat de GG pe System, Cryptex, Preboot sau Data care nu are rețetă în registru e un candidat.
4. Pentru fiecare patch găsit: ce face, unde stă, hash-ul și dovada. Apoi decizia: îl contabilizați (intrare nouă în registru, în patch-ul general A sau în modulul Wi-Fi B) sau îl declarați retras ori înlocuit. Nu se numără componentele Apple/OCLP/PSP, testele, markerii și cache-urile.

**Rezultatul așteptat de la voi:** lista „patch-uri dinainte de 06.12 neînregistrate” (poate fi goală, dar declarată explicit), ca să le trecem în registru înainte de pachetul GitHub.

## 6. Ce conține pachetul

| Folder | Ce e |
|---|---|
| `00-INDEX.md` | ordinea de citire și ce e depășit |
| `GG-RECONCILIERE-S8-R1.md` | delta reconcilierii S8 (acceptanță, clasificare instalat/acceptat/candidat/retras/redundant, symptomsd, Wi-Fi) |
| `MBP91/registry-current/` | registrul, profilul hardware și manifestul reconciliate S8 + generatorul |
| `RECONSTRUIRE/` | pachetul de reconstruire a tuturor patch-urilor active (ghid `RECONSTRUIRE/RECONSTRUIRE.md`, `MANIFEST-ACTIV.md`, `CONTRACTE.md`, `LIPSURI.md`, `PROVENIENTA.tsv`) |
| `MBP91/GG-INVENTAR-PATCH-R1-MBP91.md` | inventarul patch-urilor active, doar partea MBP91, cu structura GitHub și lista de scos |
| `MBP91/patches/libhao/` | patch-urile noi de la R2 (active, retrase, istoric) |
| `MBP91/sources/` | scripturile și kiturile noi: S4–S8 (tranzacții, instalare, după), L3–L6, ISS-053, ISS-070, K1h, AIR-AMP, S4-PLAN, curățenia de spațiu |
| `MBP91/evidence/` | rapoartele de pe iMac: construiri, instalări S4–S8 cu snapshot-urile, verificările de după, diagnostice ISS-053/070 (doar .txt/.json; fără .ips brute) |
| `REDACTIONS.json` | ce s-a redactat și în ce fișiere |
| `SHA256SUMS.txt` | hash pentru fiecare fișier din pachet |

## 7. Ce lipsește

- **Scripturile S9**: în lucru în threadul MacBook-ului, nerulate; nu sunt incluse.
- **Hash-ul fișierului SimpleBCM din EFI**: EFI-ul e al proprietarului; identitatea kextului încărcat e completată (UUID 2F86F97E-E1A6-342A-BA0C-029CE3AC4203).
- **Binarele** (libhao L6, K1h, cache-urile, os.dmg): nu se pun în pachet; amprentele sunt în rapoarte și în registru.
- **Arborele L6 complet**: se reface offline din `RECONSTRUIRE/` (`10-construire/libhao-L6/reface-arbore-L6.sh`). Lista completă a ce nu se poate reface doar din fișiere: `RECONSTRUIRE/LIPSURI.md`.
- Rapoartele .ips brute și jurnalele mari de pe iMac rămân acolo (date personale); listele lor sunt în `*-diag-*/ips-lista.txt`.

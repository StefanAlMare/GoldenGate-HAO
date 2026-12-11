# [MBP91] Contracte de reproducere — ce face fiecare script: construire, probă, instalare, rollback

Scripturile din `10-construire/` sunt originalele care au produs artefactele instalate. Unele au construirea și proba în același fișier; nu le-am rescris (s-ar pierde legătura cu artefactul măsurat), ci marcăm aici exact care pași sunt construire și care sunt probă. Construirea nu scrie niciodată pe țintă; instalarea e doar în `30-instalare-tinta/`; revenirea e doar în `35-rollback/`.

| Artefact | Script | CONSTRUIRE (fără țintă) | PROBĂ (rulează pe MacBook, nu instalează) | Unde se instalează |
|---|---|---|---|---|
| Arbore sursă libhao L6 | `10-construire/libhao-L6/reface-arbore-L6.sh` (r2, public) | tot scriptul: director NOU, refuză destinație existentă, nu șterge nimic, sha256 complet pe toate cele 23 de intrări și pe 7 digest-uri de arbore | — | — |
| libhao L6 binar | `10-construire/libhao-L6/GG-L6-Construire.command` | pașii 0–1 (intrări fixate, arbore + compilare în `~/Developer/GG-L6/priv`, privat) | pașii 2–7 (exporturi față de L5, ERRBOX, GENRES, USDZ, STACKWORDS, jurnal) | `30-instalare-tinta/S8` |
| Identitate r5h | `10-construire/identitate-r5h/GG-S4-Identitate.command` | pas 0 (intrări + antetul r5h) și pas 1 (r5g reprodusă și comparată cu cea instalată, apoi r5h) | verificările de exporturi și UUID-uri admise din pas 1 | `30-instalare-tinta/S4` |
| Adaptor S4 | `10-construire/adaptor-S4/GG-S4-Privat.command` | pas 1 (o comandă clang pe `golden/GG-ETAPA2/adapter-s4`) | verificările statice față de adaptorul S3; pas 2 = ObjC gap (construire) | în Cryptex (mai jos) |
| Cryptex S4 os.dmg | `10-construire/cryptex-S4/GG-S4-Construire.command` | pașii 1–4 (familia de cache, readback, uuidtext, os.dmg sigilat; doar pe iMac) | pasul 3 = verificarea familiei (readback) | `30-instalare-tinta/S4` (`GG-S4-Instalare`) |
| Kepler K1h | `10-construire/kepler-K1h/GG-VREME-R5-K1h.command` | pas 0–1 (pe iMac: K1g refăcut identic, apoi K1h) | pas 2 (pe MacBook, în `~/Developer`, cu GG_KEPLER_DISABLE=1 pentru procesele de probă) | `30-instalare-tinta/S5` |
| Ingress R4 | `10-construire/ingress-R4/GG-R4-K1f-bc.command` | pasul ingress (WSG r2 + ws_bufcoh.c) | restul pașilor (P12/P13) | snapshot R4 (istoric), purtat neschimbat până în S8 |
| Lowerer | `10-construire/lowerer/SRC-01-lowerer-exact/build.sh` | tot (reproducere bit cu bit dovedită) | — | purtat din Build E |
| ObjC gap + symptomsd | `10-construire/objc-gap/*` | construirea libGGX86ObjCGap; `add_load_dylib.py` produce symptomsd LOCAL din originalul Apple | `GG-OBJC-GAP-r1-Symptomsd` (proba) | `30-instalare-tinta/S4` |
| Definiții 26B131-4 | `10-construire/definitii-26B131-4/GG-ORIENT-R2/mkunit.py` | generarea unității fam + payload-r4 | `GG-ORIENT-R2.command` (proba) | `30-instalare-tinta/R4-definitii/GG-SNAPSHOT-R4.command` |
| Date (Data) | `25-date-tinta/*` | — | `--plan` / `--verify` | `--apply` (pe țintă) / `--rollback` |

Probele de acceptanță după fiecare instalare (GG-Sx-Dupa, Calificare, Colect) sunt în `20-probe/`.

## Integritate
- Toți pinii de intrare din scripturile de construire au fost verificați pe pachet: 47/47 identici + 5 pini ai identității și adaptorului.
- Scripturile istorice afișează și compară uneori prefixe de 8 caractere; valorile complete corespunzătoare sunt în `MANIFEST-ACTIV.md` (artefacte) și în `reface-arbore-L6.sh` (intrări și arbori). Un prefix nu e considerat dovadă de integritate; dovada e sha256 complet din `SHA256SUMS.txt`.

## Modificarea binarului Apple symptomsd
Pachetul NU conține symptomsd modificat și nici originalul Apple. Conține doar unealta (`add_load_dylib.py`) și sha256-urile (original 9be3af59…, rezultat 6acdb231…). Aprobarea: vezi `../GG-RECONCILIERE-S8-R1.md` §symptomsd (aprobat ca parte din lista unică S4, rândul B2, și GO-ul lui Alex pentru GG-S4-Instalare; nu există o aprobare separată a modificării binarului; alternativa HAO care păstrează originalul se studiază).

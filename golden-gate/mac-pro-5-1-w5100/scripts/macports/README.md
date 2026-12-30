# MacPorts pe Intel · sursă independentă pentru arhive (r2)

Această variantă este documentată separat. Pe Mac Pro a fost probată doar prima versiune. Verificați rezultatul raportat, deoarece codul de ieșire poate fi zero și la eșec.

Aici pornește singură când apare MacPorts, înainte sau după installer.

## Ce se copiază pe volumul de date al țintei
| Fișier | Unde | Proprietar | Drepturi |
|---|---|---|---|
| (dosar) | `/Library/Application Support/GoldenGate/macports-archives/` | root:wheel | 755 |
| `gg-macports-archives.sh` | în dosarul acela | root:wheel | 755 |
| `gg-macports-archives.tcl` | în dosarul acela | root:wheel | 644 |
| `ro.goldengate.macports-archives.plist` | `/Library/LaunchDaemons/` | root:wheel | 644 |

Sau: `bash gg-macports-archives.sh install /Volumes/TINTA-Data` face copierea. Nu cere internet, nu pornește nimic pe altă rădăcină, iese mereu cu 0 și scrie `GG_MACPORTS_ARCHIVES=INSTALLED` ori `=FAILED`. Fără rădăcină se pune pe sistemul pornit și pornește pe loc.

## Cum lucrează
- `sync` rulează la pornire, la schimbări în `/opt/local` și la 15 minute, apoi iese. Fără MacPorts nu rămâne niciun proces.
- Cu MacPorts complet: alege un port de rețea liber, pornește serviciul sub contul `macports` și scrie blocul în `archive_sites.conf`. Dacă portul e ocupat după o repornire, alege altul și schimbă și blocul.
- MacPorts scos: serviciul iese cu 0 în cel mult un minut și nu mai este repornit; `sync` scoate restul.
- O sursă `macports_archives` pusă de altcineva rămâne neatinsă și se raportează.
- Scoate singur resturile primei variante (r1), pusă pe Mac Pro 5,1.
- `status` arată starea, `remove` scoate tot; `archive_sites.conf` revine identic. Jurnale: `/Library/Logs/GoldenGate/`.

## Probat (Linux, MacPorts 2.12.7 și server oficial adevărate, `launchctl` simulat)
Fără MacPorts; MacPorts apărut după; MacPorts încă incomplet; sync repetat; pachet luat și verificat; port ocupat; sursă străină; MacPorts scos; trecerea de la r1; scoatere; altă rădăcină; rădăcină inexistentă. Verificatorul: TRECE 3/3.

## De văzut pe un Mac
- r2 nu a rulat pe un Mac; numai r1 a rulat (Mac Pro 5,1). De verificat că launchd observă apariția lui `/opt/local` când `/opt` nu exista la pornire. Dacă nu, activarea vine la următorul ciclu de 15 minute.
- macOS poate arăta notificarea obișnuită despre un element nou în fundal.

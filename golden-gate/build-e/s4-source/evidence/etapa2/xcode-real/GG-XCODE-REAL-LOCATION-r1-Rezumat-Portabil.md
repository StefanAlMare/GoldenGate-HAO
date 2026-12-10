# GG-XCODE-REAL-LOCATION r1: un singur Xcode în lista „Aplicații”

Rezumat portabil, valabil pentru orice Mac Golden Gate cu lansatorul Xcode. Prima aplicare a fost pe MBP91, pe 10.12.2026 la 20:21, cu rezultatul PASS 11/0.

Sursa este `GG-ETAPA2/xcode-real/GG-Xcode-Mutare.command` (sha a3b2eb80). Anularea se face cu `GG-Xcode-Mutare-Anulare.command`, care are același conținut.

## Problema

Lista „Aplicații” din Dock (macOS 26/27) arată două intrări Xcode:

- **„Xcode”**: lansatorul Golden Gate, `/Applications/Xcode.app`, cu id-ul `ro.goldengate.xcode-single`. Este intrarea corectă.
- **„Xcode 27.2”**: Xcode-ul real, `/Applications/Xcode-27.2.app`, cu id-ul `com.apple.dt.Xcode`. Lansatorul îl folosește prin proiecția `Xcode-Locations`.

Ce nu funcționează pentru ascunderea lui:

- Flagul `hidden` îl ascunde doar în Finder; lista Aplicații îl ignoră.
- Excluderea din Spotlight („Intimitatea căutărilor”) nu îl scoate din listă (verificat pe MBP91).

**Xcode-ul real nu se șterge.** Fără el nu mai pornesc lansatorul, ⌘B, xcodebuild și uneltele.

## Regula

Xcode-ul real stă în afara folderelor de aplicații, în:

`~/Library/Application Support/GoldenGate/Xcode-Real/Xcode-<versiune>.app`

Dovada că acest loc funcționează: proiecția `~/Library/Application Support/GoldenGate/Xcode-Locations/v1-*/Xcode.app` este tot un pachet `com.apple.dt.Xcode`, înregistrat în LaunchServices, și nu apare în listă. Ce decide afișarea este locul pachetului, nu flagurile lui.

## Ce face comanda

Toate pașii rulează fără sudo, în contul utilizatorului. Nu ating macOS, OCLP, PSP sau EFI.

1. **Verificare.** Comanda se oprește fără să schimbe nimic în oricare dintre aceste cazuri:
   - Xcode, lansatorul, serviciul de build sau xcodebuild rulează;
   - pachetul nu este `com.apple.dt.Xcode`;
   - destinația există deja;
   - pachetul și destinația sunt pe volume diferite;
   - un binar activ conține calea veche.

   Binarele active sunt cele din lansator, din proiecția `v1-*`, din directorul serviciului ⌘B indicat de `~/Library/LaunchAgents/ro.goldengate.xcode-swbservice.plist` și din agenții de login.
2. **Căutarea trimiterilor** la `/Applications/Xcode-27.2.app` în:
   - lansator;
   - `~/Library/Application Support/GoldenGate/Xcode-Locations`;
   - `~/Developer/GoldenGateToolchain`;
   - `~/Library/LaunchAgents`.

   Jurnalele, probele istorice (Sessions, Tests, `*.log`, `*.pcm`) și binarele istorice neactive se lasă neatinse și se raportează ca INFO.
3. **Mutarea** pachetului cu `mv`. Pe același volum este o redenumire instantanee: nimic nu se copiază și nimic nu se șterge.
4. **Reîndreptarea legăturilor simbolice** spre noul loc, cu `ln -sfh`.
   - Pe MBP91 au fost 594: cele 18 din proiecție, iar restul în vizualizările de service ale probelor din GoldenGateToolchain.
   - Fișierele text active care conțin calea primesc o copie `.gg-bak` și calea înlocuită. Pe MBP91 au fost 0.
5. **LaunchServices:** `lsregister -u` pe vechiul loc, apoi `lsregister -f` pe noul loc.
6. **Verificarea de după:**
   - toate legăturile din proiecția `v1-*` se rezolvă;
   - `xcodebuild -version` rulat prin proiecție răspunde „Xcode 27.2”;
   - `/Applications` mai conține un singur Xcode, lansatorul.
7. **Jurnalul de anulare** se scrie în `~/Library/Application Support/GoldenGate/Xcode-Real/mutare-<ora>.tsv`. Are câte o linie pe schimbare:
   - `L <legătură> <ținta veche>` pentru o legătură;
   - `F <fișier> -` pentru un fișier text.

## Anularea

`GG-Xcode-Mutare-Anulare.command` face următoarele:

- verifică starea de după mutare;
- mută pachetul înapoi în `/Applications/Xcode-27.2.app` și pune la loc flagul `hidden`;
- pune înapoi fiecare legătură și fiecare fișier din cel mai recent jurnal;
- reface înregistrarea în LaunchServices;
- verifică legăturile;
- marchează jurnalul ca `.anulat`.

## Acceptanța

1. `GG_XCODE_MUTARE=PASS`.
2. Xcode se deschide din Dock, iar ⌘B pe un proiect Command Line Tool dă „Build Succeeded”. Pe MBP91, înainte de mutare, durata a fost 112,8 s.
3. Lista „Aplicații” din Dock arată un singur Xcode.

## Pe alt Mac

- Numele versiunii poate fi altul (de exemplu `Xcode-27.3.app`). Pe un Mac nou se schimbă doar variabila `OLD`; regula rămâne aceeași.
- Un lansator nou trebuie să caute Xcode-ul real în `Xcode-Real/` și să creeze proiecția cu legături spre acel loc.
- Comanda nu presupune un număr fix de legături. Le numără și le scrie pe toate în jurnal.
- Pe MBP91, `xcode-select` arată spre Command Line Tools și rămâne neatins. xcodebuild din Terminal se rulează cu `DEVELOPER_DIR=<proiecție>/Contents/Developer`.

Starea pe MBP91 este în registru: GG-ISS-064 și GG-XCODE-REAL-LOCATION.

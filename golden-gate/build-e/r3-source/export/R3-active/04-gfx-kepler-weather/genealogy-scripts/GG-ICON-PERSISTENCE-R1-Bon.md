# Bon tehnic GG-ICON-PERSISTENCE-R1 (05.12, ~03:40)

## Dovezile stării defecte (conservate, fără reset)
- `GG-METAL-KEPLER-R1-Rapoarte/Diagnostic-Repornire-20261205-031859.txt` (citire, fără sudo, după restart 02:58).
- Cache-urile defecte rămân pe loc. Rezerva resetului anterior: `/Users/gg-user/GG-K1-cache-icoane-20261205-022043`.

## Prima divergență demonstrabilă
- Prima pornire K1 (01:57): Kepler armat `GG_KEPLER_ARM result=0` în ControlCenter, Finder, SystemUIServer, NotificationCenter etc. (`Proba-K1-20261205-021103.txt`).
- După restart (02:58): același K1 (snapshot 89B73D94, identitate 2de9bb6b, kepler 263f4af8, lowerer 50d01dad, `GG_KEPLER_DISABLE` nesetat) dă `result=6` în ControlCenter, Finder, SystemUIServer, System Settings, NotificationCenter, Dock extra, loginwindow, Siri etc.
- `result=6` = refuzul adăugat în K1 (KeplerHAO.m): „nu arma dacă MTLIGAccelDevice e deja încărcat”. După restart clasa Intel e deja în proces la frontiera grafică, așa că lowererul nu se încarcă (lsof: kepler=1, lowerer=0). Ordinea e variabilă; la prima pornire a fost favorabilă.
- Consecință: ControlCenter are 621 de erori `Compiler failed to build request` și 621 de RenderBox precondition failures după ARM, iar NotificationCenter 177. Icoanele generate în această stare sunt goale și intră în cache.

## Ipoteze
- A (K1 inactiv după restart): **respinsă**. Fișierele, snapshotul și identitatea sunt cele K1, iar admiterea are loc.
- B (K1 prea târziu): **respinsă ca formulare**. ARM vine înaintea primei erori Metal în fiecare proces, deci momentul activării e corect. Kepler refuză, nu întârzie.
- C (artefacte IconServices incompatibile): **consecință, nu cauză**. Cache-ul a fost regenerat la 02:21 cu icoane bune; după restart, procesele fără Kepler au produs din nou icoane goale.
- D (ABI/XPC): fără dovezi noi. iconservicesagent e armat (`result=0`).
- E (regresie Metal distinctă): SecurityAgent are 30 de erori de compilare Metal, fără admitere HAO, și la fel înainte de K1. Se tratează separat.

## Cauză
Defect de proiectare în K1 (refuzul Intel `result=6`), nu în cache, OCLP sau macOS.

## Corecție K1b (doar HAO, doar `libGGKeplerFramebuffer.dylib`)
- `KeplerHAO.m`: refuzul e scos. Înainte de `dlopen` al lowererului se salvează toate metodele MTLIGAccelDevice (instanță și clasă); imediat după se pun înapoi implementările originale și se verifică.
  - O metodă adăugată de lowerer primește implementarea moștenită.
  - Dacă verificarea eșuează: `result=7` și Kepler nu se înregistrează (NVIDIA rămâne ca în g2).
  - Jurnal: `intel_present / intel_restored / intel_added / intel_forward`.
- Neschimbate: identitatea K1 (2de9bb6b), Encoder.m (b28f1da0), lowererul (50d01dad), g2, convertorul R4. Nu se adaugă un adaptor nou.
- Sonda: braț nou `GG_K1_PRELOAD_INTEL=1`, care reproduce ordinea de după restart (driverul Intel încărcat înainte de frontieră).

## Pași
1. **Acum** (MacBook pornit, disc în MacBook): Construire K1b pe iMac + `GG-ICON-PERSISTENCE-R1-Proba-K1b.command`. Nu se scrie nimic.
   - Brațe: g2+Intel, K1+Intel (trebuie să reproducă `result=6`, 0/0), K1b+Intel, K1b, K1b+Intel+kill.
   - `GG_K1B_PROBE=PASS` cere: K1b+Intel 341/417, NVIDIA 4/4, metodele Intel identice cu g2, Binary Archive identic pe ambele GPU, kill switch 0/0, fără clase dublate.
2. Disc în iMac: aplicarea K1b într-un snapshot nou, prin procedura R3, după autorizarea proprietarului. Se înlocuiește doar `libGGKeplerFramebuffer.dylib`. Rollback la K1 (89B73D94), apoi la g2 (8020E1F3).
3. O singură curățare a cache-urilor produse de defect (artefacte create cu Kepler refuzat), apoi **fără resetări**: restart normal, cold boot, relansarea serviciilor, o icoană nouă niciodată pusă în cache. Intel și NVIDIA verificate separat.

## Limite
- Între `dlopen` și restaurare există o fereastră de microsecunde. Un apel Intel concurent din același proces ar putea trece prin implementarea lowererului.
- Oracolul Intel 0/4 e preexistent (și în g2).
- Persistența nu e declarată rezolvată până la proba fizică de după restart și cold boot.

## Actualizare 05.12 ~04:30 — rezultat K1b și delta K1c

**Rezultat K1b (fizic):** armează în toate procesele (result=0), dar după purjarea cache-ului nu se regenerează icoanele aplicațiilor. Nu e problemă de cache.

**Prima divergență demonstrabilă (Diagnostic-Icoane-20261205-040416 + Proba-K1b-20261205-032541):**
- iconservicesagent [412 root, 555 gg-user] armează cu `intel_present=0`, apoi își creează pipeline-urile pe `AppleIntelHD4000GraphicsMTLDriver` (8× RENDER_LEGACY_ENTER), plus renderbox precondition failure ×2.
- Oracolul Intel este 0/4 în toate brațele, inclusiv g2, fără eroare de compilare: HD 4000 compilează framebuffer-fetch și desenează greșit.
- Inițializatorul `_install` al lowererului D (0x2a260, dezasamblat până la `ret`) face doar trei lucruri:
  - `NSClassFromString("MTLIGAccelDevice")`, apoi gardă `objc_sync` + obiect asociat `_deviceHooksKey`;
  - 6× `_hook` pe metodele de creare pipeline (ele înlănțuie encoder/command/buffer hooks, care apelează FBFramebufferFunction);
  - în rest, doar eliberări.
- Dacă Intel nu e încă încărcat, nu instalează nimic, niciodată. K1 refuza, K1b punea înapoi. În ambele cazuri Intel nu era coborât niciodată.

**Cauză:** ordinea plăcilor. Calea Intel a lowererului există doar dacă driverul Intel intră înaintea lowererului. Cine desenează pe Intel după restart (agentul de icoane) primește shader-e necoborâte.

**Delta K1c** (doar `KeplerHAO.m`, biblioteca HAO libGGKeplerFramebuffer):
- dacă `MTLIGAccelDevice` lipsește la armare, încarcă întâi imaginea driverului HD 4000 (aceeași pe care Metal o încarcă la enumerare);
- nu mai restaurează metodele Intel; doar le numără (`intel_hooked` / `intel_added`);
- log: `intel_preloaded=`.

Nu se modifică OCLP/PSP/macOS/EFI, cache-ul partajat, Cryptex, KC sau lowererul D.

**Proba K1c** (`GG-ICON-PERSISTENCE-R1-Proba-K1c.command`): PASS cere pe K1C și K1C_INTEL:
- Intel 4/4;
- NVIDIA 4/4;
- 341/417;
- arhiva identică cu g2 pe ambele GPU;
- kill 0/0;
- fără „implemented in both”.

Brațul K1C_FARA_PRE (preîncărcare oprită) trebuie să rămână Intel 0/4, ca dovadă a cauzei.

**Următorul pas după PASS:** Aplicare K1c (o singură bibliotecă, ca K1b), apoi acceptanța. Nicio resetare manuală.

## Actualizare 05.12 ~04:45 — K1c aplicat (71BD809E), pornire1

**Rezultatul pornirii.**
- Jurnal PASS: 27 de armări, toate cu `intel_present=1` și `intel_hooked=2 intel_added=4`; 0 erori „Compiler failed” în afara SecurityAgent.
- Vizual (owner): icoanele din Configurări și cele ale aplicațiilor deschise din Dock s-au regenerat.
- Lipsesc încă: icoanele din dosarul Aplicații, Dock-ul (doar Calendar apare) și widget-ul Poze.

**Diagnostic-Icoane2-20261205-044119.**
- Agentul utilizatorului (558) desenează pe Intel: 8× `RENDER_LEGACY_ENTER caller=AppleIntelHD4000GraphicsMTLDriver`.
- 6× `UNSUPPORTED_LEGACY` urmate de 6× `renderbox precondition failure`; 2 din fiecare au apărut la deschiderea dosarului Aplicații.

**Comparația cu starea în care toate icoanele au mers (K1, după resetul de la 02:20; Proba-K1-021103).**
- Agentul avea `GG_KEPLER_BIND … texture=NVMTLTexture` ×17 și `LOWERED` ×4, adică desena pe NVIDIA prin encoderul validat.
- Avea tot 4 `precondition failure` de la gardă. Deci perechea gardă → precondition **nu** oprește icoanele (ipoteza arhivei este infirmată de propria noastră dovadă).

**Prima divergență demonstrabilă:** placa agentului. NVIDIA (encoder Kepler validat) = icoane OK. Intel (calea Intel a lowererului D) = icoanele de aplicații lipsesc.
- Oracolul Intel 4/4 acoperă doar shaderele de probă gg_fetch0/1.
- Shaderul real RenderBox `accumulator_color` (fcfa10ca3ge2ja4) nu a fost randat niciodată pe Intel în probe, fiindcă catalogul desenează simbolurile pe dispozitivul implicit NVIDIA.

**Pasul următor:** `GG-ICON-PERSISTENCE-R1-Proba-GPU.command nvidia`, apoi `intel`, apoi `auto`.
- Fiecare rulare setează placa, relansează agentul, deschide dosarul Aplicații și citește din jurnal placa și eșecurile.
- Nu face resetare de cache.
- Este și criteriul de acceptanță „Intel și NVIDIA separat”.

## Actualizare 05.12 ~04:50 — Proba-GPU nvidia (invalidă) și ipoteza C

**Proba-GPU-nvidia-20261205-044628.**
- `gpuswitch` a trecut 2→1 și ecranul era pe GT 650M.
- `kill` (SIGTERM) **nu** a relansat agenții: aceleași pid-uri 420/558, iar 420 avea încărcat doar driverul Intel. Proba NVIDIA este deci **invalidă**: nu dovedește nimic despre NVIDIA. Corectat în comandă: SIGKILL + `launchctl kickstart -k`.
- Totuși, în 60 s de la deschiderea dosarului Aplicații agentul a scris 127 de linii de jurnal și **zero** activitate de randare: niciun RENDER, LOWERED, BIND, precondition sau eșec. Icoanele lipsă au fost servite din cache, nu redesenate.

**Ipoteze.**
- A și B: respinse anterior.
- D (ABI/XPC): fără dovezi.
- E (SecurityAgent): separat.
- **C revine ca ipoteză principală**: artefacte IconServices produse de un build defect. Magazinul de sistem și cache-ul Dock au fost recreate la 03:54, sub K1b, când Intel desena greșit (oracol 0/4) și „nicio icoană nu s-a regenerat”. Intrările goale scrise atunci sunt servite acum sub K1c fără redesenare.
- Coerent cu 02:21: atunci cache-ul a fost regenerat de un renderer funcțional (agentul pe NVIDIA, prin encoderul Kepler) și toate icoanele au apărut.

**Pasul 3 al planului** (o singură curățare a artefactelor build-ului defect, cu dovezile mutate în rezervă): `GG-ICON-PERSISTENCE-R1-Curatare-K1c.command`.
- Readuce gpuswitch=2 (setarea proprietarului).
- Relansează corect agentul, deschide dosarul Aplicații și citește din jurnal placa și eșecurile.
- Discriminare:
  - icoanele apar ⇒ C confirmat, iar calea Intel K1c desenează icoanele reale;
  - icoanele nu apar, cu activitate de randare pe Intel ⇒ defect în calea Intel a lowererului pentru shaderul real (fcfa10ca3ge2ja4).
- După curățare: doar restart, coldboot, relansare și o icoană nouă, fără alte resetări.

## Actualizare 05.12 ~04:53 — ipoteza C confirmată

**Rezultatul curățării** (`Icoane-Curatare-K1c-20261205-045058`):
- Cache-urile scrise de K1b (store de 37 MB) au fost mutate în `/Users/gg-user/GG-K1-cache-icoane-20261205-045058` (dovadă păstrată).
- gpuswitch a fost readus la 2.
- Agentul a fost relansat (pid nou 3745). Desenează pe Intel: 8× `RENDER_LEGACY_ENTER caller=AppleIntelHD4000GraphicsMTLDriver`, 0 compilări eșuate, 0 imagini transparente.
- owner: „s-au regenerat imediat toate, inclusiv în Dock”.

**Concluzie:**
- Calea Intel K1c desenează icoanele reale.
- Perechea gardă arhivă → precondition (4/4) nu blochează icoanele.
- Icoanele lipsă erau artefacte scrise de build-ul defect.

**Acceptanța** (fără resetări): restart → Verificare restart; coldboot → Verificare coldboot; Proba-GPU nvidia + Icoana-noua; Proba-GPU intel + Icoana-noua; Proba-GPU auto.

**Rămase (separate):**
- widget Poze;
- bucla de crash WeatherMenu;
- crash-ul Control Center (suspendat);
- icoana Wi-Fi greșită;
- SecurityAgent (16 erori de compilare, fără admitere HAO);
- EFI schimbat în afara comenzilor noastre (2f5707df → 76a537c0).


## Închidere 05.12 ~05:25

**Acceptanță:**
- Restart normal (`Persistenta-restart-050449`): **PASS**.
- Cold boot (`Persistenta-coldboot-051917`): **PASS**.
- Fără resetări. Cache-urile din 04:51 au fost păstrate.
- owner a confirmat vizual și a închis subiectul.

**Neexecutate:** relansarea serviciilor și testul cu o icoană nouă, separat pe NVIDIA și pe Intel. Comenzile sunt pregătite.

**Handover:** GG-E-Handover-ChatGPT-ICON-PERSISTENCE-20261205.md.

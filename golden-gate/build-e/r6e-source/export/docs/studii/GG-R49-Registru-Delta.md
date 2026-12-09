# [MBP91] Registru: modificări din GG-R49 (08.12.2026, 21:19–21:24, pe 473967BD, libhao d8a7b8c5)

Raport: `GG-MBP91-R49/rapoarte/Raport-R49-20261208-211917.txt`. Crash: Preview 21:23:22 (fișierul atașat de Alex).
Nimic instalat. Probe necontabilizate ca patch-uri.

## Probleme
- **GG-ISS-032 (Preview + USDZ)**: din OBSERVAT în **DOVEDIT, FAIL**.
  - Preview (arm64 sub HAO, hao_self_main) moare cu `abort()` în `hao_bridge_refused` ← `native_step`, pe firul principal, într-un `dispatch_once`, la 12 s după deschiderea cubului USDZ (valid: `usdchecker` dă Success). Registrul r13 indică `USDInitializeConfiguration::AppendUserPluginPaths(std::vector<std::string> const&)` din `/usr/lib/usd/libusd_ms.dylib`, care e nativ x86_64 și există doar în shared cache.
  - Miniaturile Quick Look (`qlmanage -t`) depășesc limita de 60 s pentru ambele fișiere (cubul și cel de sistem, PencilKit).
  - CoreUSDEdit există acum pe disc.
  - CAUZĂ (dovedită din sursa e0422273 + crash): codul ARM apelează API-ul C++ OpenUSD cu `std::string` / containere de `std::string`. Layoutul libc++ diferă între arm64 (alternate) și x86_64 (cxxstr.c), deci HAO refuză apelul prin proiectare și oprește procesul.
  - HAO are deja regula sistemică „o bibliotecă C++ apelată cu nume C++ rulează ca cod guest” (runtime.c `guest_cxx_library`), dar numai pentru biblioteci cu fișier pe disc. Pentru o bibliotecă din cache, comentariul din sursă spune „a cache library: native, as before”. libusd_ms e doar în cache, deci rămâne nativă.
  - Funcția exactă refuzată: GG-R49b, jurnalul com.hao 21:23.
- **GG-ISS-009 (xcodebuild SwiftPM)**: H3 **INFIRMAT**.
  - O copie a lui xcodebuild semnată ad-hoc (fără library validation) a acceptat unitățile din HAO_IF_DIR:
    - X0: 6 unități încărcate, rc=74;
    - X1 (X97D): 73 unități încărcate, rc=74;
    - X2 (set complet fără SkyLight): 107 unități încărcate, rc=74.
  - Toate au 0 respinse și 0 refuzuri.
  - Rezervă: în oglindă apare „No locator class… IDEOSXSupportCore” (încărcarea pluginului macOS a eșuat), absentă din ieșirea completă din 05.12. Citirea automată nu a verificat textul „unableToFind” în X1/X2, ci doar rc=74 identic.
  - Stare: LIMITARE DOCUMENTATĂ. Ocolirile rămân: `swift build` + ld CLT; proiectele `-project`.
  - Pistă nouă, comună cu ISS-020 (⌘B: SWBBuildService arm64 `try!` → SIGILL): inițializarea registrului de platforme/toolchain din Swift Build (SWBCore) sub HAO.
- **GG-ISS-012 / MenuBarAgent**:
  - 0 refuzuri HAO în 24 h (jurnalul com.hao/refusal are 2 linii în total, ambele de la findmylocateagent).
  - 10 rapoarte de crash MenuBarAgent în 7 zile; ControlCenter 6, Dock 57. Data și semnătura vin din GG-R49b.
  - Overlay-ul FN e reparat în R4 (RTL-NARROWRET).
- **GG-ISS-021 (boot loop if/)**: din IPOTEZĂ în **MECANISM DOVEDIT ÎN COD**.
  - O înregistrare THUNK fără SIG, a cărei cheie nu are .thunks încărcat, duce la abort „required generated thunk pair not loaded” (bridge.c 1055). Același refuz a fost observat la rulare în R47 (X97: httpBody → semnal 6).
  - Regulă sistemică pentru instalare: niciun set if/ fără verificarea de închidere thunk (`GG-R49-Recalificare.py`).
- **GG-ISS-030**: patch-ul `07-STUB-BINDER-QUIET-r1.patch` (44704b34) a fost predat firului AirDrop. Se aplică peste R3 full + 06-GENRES-BARE.

## Rețete (candidați)
- **GG-CORE-IF-XCODEBUILD r1 (X97D)**: **RETRAS** ca reparație pentru xcodebuild (H3 infirmat). Recalificarea statică pe R3 a trecut (88/88 valide, închiderea thunk PASS), dar nu repară nimic dovedit, deci nu se instalează.
- **GG-CORE-IF-MENUBARAGENT r1 (U, 6)**: recalificare statică pe R3 PASS. Rămâne STAND-BY: nu repară niciun defect dovedit și nu există refuzuri. Se decide după semnăturile crash-urilor din R49b.
- **Varianta exclusă: GG-CORE-CXX-CACHE-GUEST** (libusd_ms ca cod guest din cache-ul arm64e).
  - libusd_ms are secțiuni `__objc_*` și `__swift5_*` (dyld_info pe iMac), deci e neeligibilă după propria regulă HAO: o a doua copie a claselor ObjC și a tipurilor Swift ar intra în conflict cu cele native.
- **NOU propus, neconstruit: GG-CORE-CXXSTR-VEC r1** (doar libhao).
  - Upstream, conversia `std::string` a HAO (cxxstr.c, tipul de plan Z) folosește o listă scrisă de mână de 29 de funcții: OpenUSD, PB, caulk, CoreLocation. Orice altă funcție C++ nativă cu `std::string` e refuzată, iar procesul se oprește. AppendUserPluginPaths (`std::vector<std::string> const&`) nu e în listă.
  - Reparația sistemică are două părți:
    1. conversia element cu element pentru `std::vector<std::string>` (const&, prin valoare, &), cu aceleași funcții native libc++ ca pentru un singur șir;
    2. un generator propriu, care demanglează toate exporturile C++ ale bibliotecilor native din cache-ul x86_64 de pe MacBook (26B131) și scrie automat tabela pentru fiecare parametru `std::string` sau `vector<std::string>`. Tipurile care conțin șiruri ascunse (VtDictionary, std::map<std::string,…>) rămân refuzate explicit, ca acum.
  - Acoperă toate procesele traduse și toate drumurile de cod spre biblioteci C++ de sistem, nu doar Preview/USDZ.
  - Limită onestă: după AppendUserPluginPaths, Preview poate ajunge la alt apel USD neconvertibil (de exemplu VtDictionary). Proba după construire spune cât de departe ajunge.
- **NOU propus: GG-INSTALL-IF-CLOSURE**. Verificarea de închidere thunk intră în preflight-ul motorului de instalare pentru orice set if/.

# GG-I07 — RT2 Runtime Reconcile v1 | Milestone

[English](MILESTONE.md) · [README original furnizat](README.ro.md) · [Foaie de parcurs](../../../governance/ROADMAP.ro.md)

**2026-12-01 · GG-ARCH-2.1 · milestone de dezvoltare testat la nivel de sursă (nevalidat pentru producție).**

Păstrat din Current Golden cu aprobarea explicită a proprietarului pentru publicare. Arhiva originală: [GoldenGate-GG-I07-RT2-Reconcile-v1.zip](GoldenGate-GG-I07-RT2-Reconcile-v1.zip), 21.805 octeți, SHA-256 `7c73970729913aaa930a7c51b3bc9f2a11625c54c468d583b9f32a1144a66593`. Toate cele opt fișiere sursă/dovezi sunt păstrate și separat, identice octet cu octet; identitățile Git ale fișierelor au fost confruntate înainte de publicare. Arhiva nu conține payload-uri Apple sau jurnale private. Sursa adaptorului este dezvoltare a proiectului; atribuirea HAO upstream lui lythka rămâne conform notificării MIT din repository. Nu se redistribuie implicit binare upstream sau Apple.

### De ce este un milestone

Adaptorul comun stabilește detectarea dinamică a identității țintei, consumul manifestelor cu proveniență verificată, planificarea deltei runtime, pregătirea payload-ului privat direct/invers verificat și reconcilierea selectivă AOT. Separă UUID-urile și hash-urile specifice tranzacției de criteriile permanente de eligibilitate. Este o componentă reutilizabilă a motorului unic installer/update/repair; commitul APFS, verificarea bootului și recuperarea aparțin engine-ului existent.

### Dovezi și limite de acceptare

| Dovadă | Stare |
|:--|:--|
| [tests.log](tests.log) furnizat | 20/20 teste sintetice raportate PASS; nerulate din nou de sesiunea de publicare |
| A→B→B→A→A→B→A | 4,0,4,0,4,4 scrieri în oglinda izolată, conform testelor furnizate |
| B→C | Identități și cont diferite în fixture, fără schimbarea codului |
| Istoric R14.5 → RT1 | Manifeste derivate din bonuri; runtime upstream `3c5826934ab00b204ca90de5a1fdbf27ddb0636a`, Golden 26B131, MBP9,1 |
| Dovezi fizice RT1 anterioare | Probe ARM64/x86_64 raportate, 27 snapshoturi conservate; bonurile sursă sunt sintetizate în [evidence.json](evidence.json), nu au fost rerulate independent |
| AOT | 960 antete generație curentă și 2 anterioare raportate; verificări punctuale Weather/xcrun valide, nu dovadă pentru fiecare executabil cache |
| PSP | 165/166 originale; 166/166 față de referința instalată este o verificare diferită. Nicio modificare PSP nouă prin v1; integritatea stock completă rămâne deschisă |
| Integrare fizică adaptor / rollback efectiv | Nevalidate |

### Următorul pas tehnic

Integrează adaptorul cu engine-ul existent și verificatorul de build/release upstream de încredere. Validează detectarea APFS în macOS și pregătirea artefactelor runtime reale; verifică ținta CPU/cache, consumatorii ABI și toate stub-urile, listele de încredere, unitățile de interfață și cache-urile dependente de revizie. Confirmă reconcilierea dinamică a manifestelor legitime noi și oprirea exclusiv a operațiunii afectate de un conflict real de țintă/integritate/compatibilitate. Testează actualizarea fizică și recuperarea System/Data/Preboot, fără modificări EFI sau OCLP/PSP originale. Protejează Build C și snapshoturile funcționale. Continuă investigațiile CLT/AIR/ASTC independente, cu teste proporționale.

Exemplele istorice nu sunt manifeste release semnate. Revizia sursă exactă a runtime-ului local vechi nu este consemnată. Schema v1 descrie setul de trei/patru binare runtime; nu oferă suport complet pentru seturi de componente sau versiuni OS viitoare arbitrare. Antetul unui cache nu validează executabilul. Adaptorul nu autorizează și nu implementează commitul APFS de producție.

**Foaie de parcurs:** GG-I07 avansează de la deschis la prototip testat la nivel de sursă; GG-I01 primește o componentă candidat, dar nu este închis. Nu se declară installer, OTA nativ sau validare universală hardware.

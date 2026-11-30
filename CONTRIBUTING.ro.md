# Contribuții la Golden Gate — HAO

[English](CONTRIBUTING.md)

**Citește mai întâi:** [AGENTS.ro.md](AGENTS.ro.md), [GG-ARCH-2.0](golden-gate/governance/ARCHITECTURE.ro.md) și [foaia de parcurs](golden-gate/governance/ROADMAP.ro.md) de pe ramura implicită actuală. Regulile de proiect aprobate de proprietar guvernează adaptarea noastră, inclusiv modificări de compatibilitate exclusiv în HAO, intrări OCLP originale imuabile, fără scrieri EFI automate, operațiuni autorizate exclusiv pe destinație și validare independentă. Respectă [protocolul checkpoint](golden-gate/governance/HANDOVER.ro.md) și menține documentația proiectului bilingvă.

Ghidul HAO moștenit și politica de dovezi sunt păstrate în [versiunea engleză](CONTRIBUTING.md). Contractul de arhitectură guvernează adaptarea noastră dacă o instrucțiune veche specifică builderului necesită clarificare; interdicția istorică asupra modificărilor nesigure ale discurilor gazdei nu constituie autorizare de scriere pe destinație.

## Reguli operaționale

Raportează build-ul macOS, hardware-ul și rețeta exactă. Rulează testele unitare și verificarea rețetelor documentate în versiunea fixată a codului; separă testele gazdei, VM și boot-ul fizic. Pentru o corecție în `patches/`, actualizează revizia și jurnalul rețetei, marchează `validated: false` până la dovada cerută și regenerează trackerul conform instrumentelor upstream. Păstrează versiunile, modelele și hash-urile în intrările de configurare, nu în logica generică. Nu publica binare Apple, imagini, kerneluri, cache-uri, jurnale private sau identificatori personali. Nu rula operațiuni APFS distructive pe gazdă; testează în medii izolate și scrie pe o destinație reală numai cu autorizare specifică. Verifică semnarea/integritatea conform rețetei și contractului.

Dovezile trebuie să distingă compilarea de execuție, inventarul MacPorts de testele individuale, compilarea ARM64 pe Intel de execuția nativă Apple Silicon și lansarea Xcode de build-ul interactiv. Consemnează build, model, versiune instrument, arhitecturi, coduri de ieșire, Mach-O și probe runtime. Păstrează atribuirea upstream și licențele.

**Notă de traducere:** această pagină redă regulile operaționale ale proiectului. Detaliile istorice moștenite din ghidul upstream sunt încă păstrate în engleză, nu sunt prezentate ca traducere integrală; se vor traduce fără modificarea sensului tehnic.

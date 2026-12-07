[Înapoi la proiect](../README.ro.md) · [Catalog hardware](hardware-profiles/README.ro.md)

<div align="center">

# GOLDEN GATE — HAO

### Un viitor nou pentru Mac-urile Intel

Versiuni mai noi de macOS pe calculatoare Intel, cu un obiectiv clar: un sistem care să poată evolua în continuare.

**Etapa actuală: Build E / R3 · macOS 27.2.1 · Dezvoltare experimentală**

[**ENGLISH**](PROJECT-JOURNEY.md) &nbsp; | &nbsp; **ROMÂNĂ**

[Ultima realizare](#ultima-realizare) · [Viziunea proiectului](#viziunea-proiectului) · [Evoluția dezvoltării](#evoluția-dezvoltării) · [Galerie](#galerie-foto) · [Documentație tehnică](#documentație-tehnică)

</div>

## Credite și mulțumiri

**[lythka — HAO original](https://github.com/lythka/hao-patcher)** — proiectul original și fundația care au făcut posibilă această cercetare.

**[StefanAlMare — inițiator și proprietar al proiectului](https://github.com/StefanAlMare)** — adaptarea independentă Golden Gate, direcția, deciziile și testarea pe hardware real.

**ChatGPT (OpenAI) — coordonator AI de proiect** · **Claude (Anthropic) — inginer AI de implementare**

Mulțumiri și proiectelor [Dortania / OpenCore Legacy Patcher](https://github.com/dortania/OpenCore-Legacy-Patcher), [Acidanthera / OpenCore](https://github.com/acidanthera/OpenCorePkg) și Codex (OpenAI), care a asistat dezvoltarea anterioară.

**Cercetări independente și inspirație tehnică:** [KGP](https://github.com/kgp-macPro/HAO-X299), [Henrique](https://github.com/henriquejsza/hao-patcher/tree/vostro3520), [Moon Tran](https://github.com/minhnhan-tran/macOS27-HacktinMac), [Trung Kiên](https://github.com/trungkiengrxer/GoldenGateGlassBackport), [Tarek Wasfy](https://github.com/tarekwasfy01/Intel-Hao-Xcode27---Xcode-27-on-Intel-MacOS-26) și [JulioNectar](https://github.com/JulioNectar/Hackintosh-XPS13Plus-IrisXe-Tahoe).

[Runtime HAO original](https://github.com/lythka/hao-runtime) · [Resurse HAO](https://github.com/lythka/hao-assets) · [Creditele detaliate ale cercetării](governance/EXTERNAL-RESEARCH.ro.md) · [Notificări și licențe terțe](../NOTICE.md)

---

<!-- GG:LATEST:START -->
## Ultima realizare

**Primul boot fizic și acceptanță delimitată pe MacBookPro9,1 (2012).** macOS 27.2.1 / 26B131, Intel HD 4000 + NVIDIA GT 650M, HAO e0422273 cu reparațiile Golden Gate reconciliate.

| Funcționează în probele R3 raportate | Rămâne de calificat |
|---|---|
| Pictograme bară, comenzi Control Center | Orientare slidere/icoane, transparențe/flicker NVIDIA |
| Biluțe Dock și Cmd+Tab (16/16) | Straturi hartă mare Vremea, Safari Configurări |
| Fundal animat și mini-hartă Vremea | EFI/FAT/exFAT/NTFS, Wi-Fi auto-join/wake |
| Partajează, previzualizare cameră fără reset | CMIO, apeluri FaceTime, crash sharingd distinct |
| xcrun, LTO ARM64 autentic, Python CLT | Xcode Cmd+B / SwiftPM, al doilea boot și recuperare |
| Actualizare HAO independentă, 958 AOT v10 regenerate | Installer USB / coexistență APFS și OTA nativ |

**51 PASS / 2 FAIL / 4 INFO** (ambele eșecuri atribuite scriptului; rerularea corectată restantă). **16 intervenții locale active**, 3 candidați neinstalați la 16:35; 69 intrări canonice, 17 închideri fizice delimitate, nu procent de compatibilitate. OCLP, PSP, EFI și Cryptex neschimbate în tranzacția R3 raportată.

**Publicarea surselor R3:** exportul verificat este acum în repository: seria HAO originală de cinci patch-uri, modulele, datele de interfață, definițiile, scripturile build/integrare și bonurile anonimizate, corelate cu cele 16 intervenții active. 300/300 hash-uri originale verificate; digest-urile base/core/full coincid offline. Sursa exactă a lowerer-ului și unele dovezi de rebuild/dependențe rămân restante. Nu declarăm installer sau acceptanță fizică nouă.

[Checkpoint R3 complet](build-e/CHECKPOINT-20261207-R3.ro.md) · [Surse originale R3 și dovezi](build-e/r3-source/README.ro.md) · [Ce rămâne deschis](governance/ISSUES.ro.md)

![Registrul R3](images/project/progress-ro.svg)

<!-- GG:LATEST:END -->

<p align="center">
  <a href="images/mbp91/01-golden-gate-desktop-h264.webp"><img src="images/mbp91/01-golden-gate-desktop-h264.webp" width="90%" alt="Golden Gate pe un MacBook Pro real din 2012" /></a>
  <br /><em>Golden Gate pe un Mac Intel real — etapă anterioară de dezvoltare, 20 noiembrie 2026.</em>
</p>

---

## Viziunea proiectului

Proiectul original HAO a deschis o posibilitate remarcabilă: rularea programelor concepute pentru Apple Silicon pe calculatoare Intel. Golden Gate dezvoltă această idee, pornind de la un MacBook Pro din 2012, cu două plăci grafice, Intel și NVIDIA.

Scopul meu nu este doar să pornesc o versiune mai nouă de macOS pe un Mac vechi. Îmi propun să dezvolt o soluție care să mențină calculatorul util pe măsură ce macOS evoluează, păstrând pe cât posibil sistemul original.

### Strategia: păstrarea macOS original, adaptarea HAO

Experimentele anterioare au fost utile, dar au arătat cât de dificile ar putea deveni actualizările dacă reparațiile de compatibilitate ar fi împrăștiate în mai multe componente. Build E urmează o direcție diferită: fișierele originale macOS și OCLP rămân intacte, iar munca de compatibilizare a proiectului este concentrată în HAO. OpenCore rămâne stratul separat de pornire și suport hardware.

De aici vine importanța dezvoltării actuale. Obiectivul este o instalare simplă pe un disc gol, actualizarea independentă a HAO și, în final, actualizarea macOS la versiuni noi, cu păstrarea datelor utilizatorului.

![De la experimentele anterioare la o fundație curată pentru actualizări](images/project/strategy-ro.svg)

[Strategia proiectului, în detaliu](governance/ARCHITECTURE.ro.md)

## Evoluția dezvoltării

![Cele cinci etape principale de dezvoltare Golden Gate](images/project/timeline-ro.svg)

### Build A — Primul desktop

Primul obiectiv a fost pornirea Golden Gate pe un MacBook Pro Intel real. După depășirea blocajelor de pornire și de configurare inițială, calculatorul a ajuns la desktopul macOS și a putut fi repornit.

[Istoricul Build A](ISTORIC-A-B.md)

### Build B — O interfață utilizabilă

Accentul s-a mutat de la simpla pornire a calculatorului către utilizarea lui. Au fost obținute progrese cu ambele plăci grafice, monitoarele externe, Finder, Dock, manipularea ferestrelor și configurările bateriei.

[Detalii Build B](REGISTRU-TEHNIC-B.md)

### Build C — Calculatorul devine un mediu de dezvoltare

Proiectul a atins un nou prag: calculatorul a putut compila programe pentru Intel și Apple Silicon, inclusiv aplicații care conțin ambele versiuni. Au fost testate instrumentele de dezvoltare și MacPorts. Aplicația Vremea și-a recuperat fundalul animat și harta interactivă mare.

[Detalii Build C](build-c/README.ro.md)

### Build D — Înțelegerea problemelor de compatibilitate rămase

Cercetarea s-a concentrat pe grafică, servicii de sistem și compatibilitatea aplicațiilor. Această etapă a produs soluții importante și, la fel de important, a arătat de ce modificarea mai multor straturi ale sistemului nu reprezenta direcția potrivită pe termen lung.

[Istoricul dezvoltării și dosarele tehnice](build-e/CHRONOLOGY.ro.md)

### Build E — O fundație curată pentru actualizările viitoare

Dezvoltarea a fost reluată din componente originale, păstrând experiența și soluțiile demonstrate în build-urile anterioare. Obiectivul este recuperarea funcționalităților de zi cu zi prin HAO, fără preluarea modificărilor asupra fișierelor originale macOS sau OCLP.

**Realizările principale ale Build E**

- **O fundație nouă.** Sistemul a fost reconstruit din componente originale și a fost păstrată o referință independentă pentru testele viitoare.
- **Un desktop funcțional.** Au fost recuperate ecranul de autentificare și desktopul, iar spațiul disponibil pe discul de test a fost extins.
- **Grafică îmbunătățită și pictograme persistente.** Au fost recuperate pictogramele aplicațiilor și simbolurile barei de meniu, cu rezultat confirmat după restart normal și pornire la rece.

- **Control Center și indicator meteo recuperate.** Noul pachet HAO pornește pe MacBook; rezultatele sunt delimitate, fără declararea aplicației Vremea complet reparate.

<!-- GG:MILESTONES:APPEND -->

[Dosarul de dezvoltare Build E](build-e/README.ro.md) · [Istoricul complet al dezvoltării](TECHNICAL-INDEX.ro.md)

---

### 7 decembrie — R3

Actualizare HAO e0422273 cu reparațiile proprii reconciliate; 3E52E2F0 boot și acceptanță fizică delimitată. [Dovezi R3](build-e/CHECKPOINT-20261207-R3.ro.md).

## Galerie foto

Capturi reale de pe MacBook Pro-ul de test, din etape anterioare de dezvoltare, nu ilustrații ale unor funcții viitoare.

<table>
<tr>
<td width="50%" valign="top" align="center">
  <a href="images/mbp91/10-nvidia-gt650m-dual-display.webp"><img src="images/mbp91/10-nvidia-gt650m-dual-display.webp" width="100%" alt="MacBook Pro cu două monitoare active" /></a>
  <br /><strong>Monitor intern și extern</strong><br />Build A/B · Noiembrie 2026
</td>
<td width="50%" valign="top" align="center">
  <a href="images/mbp91/05-intel-hd4000-internal-display.webp"><img src="images/mbp91/05-intel-hd4000-internal-display.webp" width="100%" alt="Grafică Intel pe monitorul intern" /></a>
  <br /><strong>Grafică Intel</strong><br />Build A/B · Noiembrie 2026
</td>
</tr>
<tr>
<td width="50%" valign="top" align="center">
  <a href="images/mbp91/03-wifi-connected.webp"><img src="images/mbp91/03-wifi-connected.webp" width="100%" alt="Rețea wireless pe Mac-ul de test" /></a>
  <br /><strong>Conexiune wireless</strong><br />Build A/B · Noiembrie 2026
</td>
<td width="50%" valign="top" align="center">
  <a href="images/mbp91/11-weather-working-build-c-20261125.webp"><img src="images/mbp91/11-weather-working-build-c-20261125.webp" width="100%" alt="Aplicația Vremea și harta interactivă" /></a>
  <br /><strong>Vremea și hărțile interactive</strong><br />Build C · Noiembrie 2026
</td>
</tr>
</table>

**[Descoperă galeria foto completă](GALLERY.md)**

## Privind spre viitor

Obiectivul imediat este un desktop fluid, stabil și o utilizare normală de zi cu zi. Urmează obiectivul mai amplu: un installer pentru un disc gol, actualizări independente ale compatibilității și o metodă sigură de trecere la versiunile viitoare de macOS, fără pierderea fișierelor personale.

Proiectul este încă experimental. Instalarea pe diferite calculatoare Intel și actualizările native macOS nu sunt încă validate. Rezultatele sunt publicate pe măsură ce sunt demonstrate, nu prezentate anticipat drept funcționalități finalizate.

## Documentație tehnică

Pentru dezvoltatori și cititorii care vor să înțeleagă modul de funcționare, dosarele de inginerie, rezultatele testelor, istoricul dezvoltării și problemele tehnice rămase sunt disponibile separat.

| Explorează | Documentație |
|---|---|
| Dezvoltarea actuală | [Dosar Build E](build-e/README.ro.md) |
| Istoricul ingineriei | [Toate dosarele tehnice și build-urile anterioare](TECHNICAL-INDEX.ro.md) |
| Progresul detaliat | [Registrul tehnic al problemelor și graficul de progres](governance/ISSUES.ro.md) |
| Instalare și actualizări viitoare | [Foaia de parcurs](governance/ROADMAP.ro.md) |
| Surse și atribuire | [Cercetare și credite](governance/EXTERNAL-RESEARCH.ro.md) |

---

<div align="center">

**Golden Gate — construit pe HAO, dezvoltat pentru a evolua.**

Cercetare experimentală independentă, realizată de StefanAlMare. Fără afiliere cu Apple. Nu sunt redistribuite programe Apple proprietare, instalatoare sau imagini de disc.

</div>


---
Prezentarea anterioară completă, conservată: [2026-12-05](https://github.com/StefanAlMare/GoldenGate-HAO/blob/6fdefe056a8e47332669ed74200aba6c1d4d7df4/README.ro.md).

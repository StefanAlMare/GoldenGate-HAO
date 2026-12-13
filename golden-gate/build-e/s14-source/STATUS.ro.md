# MBP9,1 S14 · instalat, acceptanță integrală deschisă

[English](STATUS.md) · [Compilare, integrare și revenire](BUILD.ro.md) · [Dovezi](EVIDENCE.json) · [Manifest instalat](A-registru/GG-MANIFEST-MBP91-R1.json) · [Registru](A-registru/GG-PATCH-REGISTRY-R1.json) · [Profil hardware](A-registru/GG-HW-PROFILE-APPLE-MacBookPro9,1-R1.json)

| Checkpoint | Stare observată |
| --- | --- |
| S12 `3DA267B4` | **Acceptat, 81 PASS / 0 FAIL / 0 NOT_VERIFIED.** L10 `752866dd` cu PATCH-29 SWIFT-ACFUNCS. MacBook-ul a apărut o singură dată în AirDrop pe ambele receptoare ale probei consemnate (ISS-068). |
| S13 `0B3BFE8B` | **Calificare fizică nereușită.** AVC r1 nu a restabilit apelurile reale. Scriptul de după boot s-a oprit înaintea verdictului complet din cauza tratării UTF-8 în Bash 3.2. S13 este ținta imediată de revenire din S14. |
| S14 `60BE1E0E` | **Instalat, acceptanță integrală deschisă**, 44 PASS / 2 FAIL / 0 NOT_VERIFIED. L10, AVC r2 `83589c26`, K1n `a9e66d03` și r5i `68cacc08`. S12 rămâne referința acceptată. |

**FaceTime (ISS-034).** S14 a confirmat imaginea și sunetul în apeluri video FaceTime reale, în ambele sensuri, și sunetul la apelul mobil de probă. Rezultatul privește rutele observate, cu limitarea HEVC din build.

**Întârzierea apelurilor (ISS-076).** Pe ecran s-au măsurat **+15,0 s la FaceTime** și **+30,2 s la mobil** față de telefon. Valorile anterioare consemnate în bon erau +10,7 s și +15,0 s. Ambele verificări S14 au eșuat. Inventarul AOT are 958 de fișiere și s-au consemnat zero refuzuri sandbox. Eșantioanele ulterioare indică lucru nativ la pornire și notificare, fără cadre HAO în eșantionul CPU rar colectat. Sonda de procesor a raportat 3.095 MHz în medie sub sarcina ei pe un nucleu. Timpii la rece și la cald și contribuția lucrului nativ rămân de delimitat.

**Conformanțe Swift (ISS-077).** Analiza statică a cache-ului de referință a numărat 3.946 de imagini și 852.827 de descriptori de conformanță, cu trei referințe de tip nerezolvate. Patru clase din imaginile wireless înlocuite au conformanțe în WiFiSettingsKit din cache. Forțarea globală a tabelei precalculate ar fi greșită pentru ele. Identitatea cache-ului instalat rămâne de confirmat. Reparația și câștigul de performanță rămân nedemonstrate.

Registrul final consemnează **56 de rețete active local, 4 în starea candidat/stand-by și 78 de probleme**. Delta intermediară S14 consemna 55 înainte de includerea AVC r2. Contabilizarea finală este distinctă de acceptanța integrală. Cache-urile AOT sunt în afara numărătorii rețetelor.

**Coroborare istorică S11.** Bonul integral de restart din predarea S14 restricționată a fost verificat față de identitatea consemnată anterior, de 8.796 de octeți. Verdictul general rămâne **19/1/0 FAIL**, iar proba delimitată log stream pentru ISS-071 a trecut după restart. [Extrasul S11](../s11-source/RESTART-READBACK.json)

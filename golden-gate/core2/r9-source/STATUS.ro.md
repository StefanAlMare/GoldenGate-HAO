# Core 2 R9 · C2N-B + R2 pe P5Q

Consultă [starea curentă R348 / R6.28](../r10-source/STATUS.ro.md).

[English](STATUS.md) · [Compilare, integrare și revenire](BUILD.ro.md) · [Registru R318](R318-PUBLIC-STATE.json) · [Profil R6.13](R6.13-PROFILE.json) · [Proveniență](INTAKE.json)

La R9, R2 era referința funcțională instalată, cu snapshotul `5F1B9AA3` și Cryptex `415cc752`, pe Golden `26B131`. Autentificarea și stabilitatea imaginii au fost observate. Acceptanța integrală R2 rămâne deschisă. R6H, C2N-A și C2N-B anterior R2 sunt referințe istorice sau de recuperare.

| Etapă | Rezultat raportat |
| --- | --- |
| C2N-A | Constructorul r4 a trecut după corectarea verificării spațiului, restaurării fișierelor comprimate și verificării directorului părinte. Colecție System `35621c21`, snapshot `31B6E009`. |
| C2N-B | Sursele HAO Golden Gate pentru NVIDIA și asamblarea au trecut porțile etapizate. Snapshot imagine `790E855F`, Cryptex `be2d21b2`. PATCH-042 este instalat. |
| Instalator pe disc virtual | PROBA-171 a calificat restaurarea pe disc virtual cu aranjament P5Q, revenirea octet cu octet și recuperarea din exemplar independent. 10/10 probe negative pe iMac și 30 negative în simulator. |
| Instalare fizică C2N-B și prima pornire | PROBA-174 a restaurat numai partiția Golden autorizată. Derogarea proprietarului din acea intervenție a omis copia fizică R271. Prima autentificare a reușit, cu snapshotul de pornire pre-R2 `881A7438`. SCAN-R1 a fost parțial, iar SCAN-R2 a raportat 502 linii și 64 de rapoarte. |
| R2 | Verificarea s-a oprit fără scriere când Tahoe a montat automat Data. O încercare ulterioară s-a oprit pe Bash 3.2 înainte de selectarea snapshotului. PROBA-185 a raportat 29/29 cu Bash 3.2.39 și Bash 5, cu arbori simulați identici la reluare și instalare curată. PROBA-186 a instalat R2. Revenirea fizică rămâne neverificată. |

PATCH-043 (pâlpâirea), PATCH-044 (Sunet > Intrare/WindowServer), PATCH-045 (Vremea în bară și Control Center) și PATCH-046 (imaginea camerei, inclusiv camera de continuitate) sunt candidați instalați cu observații fizice delimitate. Toate patru rămân în afara numărătorii active până la acceptanța finală. PATCH-013/025/026/028 au fost reactivate. PATCH-033 a rămas inactiv. Propunerea R3 din R318 a rămas neconstruită și neinstalată. Proprietarul a ales ca pas următor actualizarea fundației OCLP/PSP/HAO.

PROBA-188 a numărat rapoartele **de la instalarea R2, inclusiv după reporniri**. Compilator Metal 25, hybridsearchd 12, searchpartyd 3, JetsamEvent Găsire 2, serviciu cameră 2, Vremea 1 și Safari 1. Zero rapoarte pentru symptomsd, corespotlightd, softwareupdated și WindowServer în acest interval. Rămân deschise Safari Configurări, Terminal/compilator Metal, VFX Vremea, hybridsearchd, indicatorul verde după Photo Booth, Găsire, încărcarea sistemului, dublura AirDrop și decodarea jurnalului din cache-ul partajat. Mecanismul indicatorului rămâne o ipoteză. Lucrul la mini-harta R6H a fost abandonat, cu experimentele D7 nerulate.

R318 are **84 poziții de probleme, 41 rânduri de rețete, 5 rânduri de candidați și 137 rânduri de probe**. Cele 21 de marcaje contabilizate din lista istorică descriu acea listă. Secțiunile de liste ale deltei conțin 85 de intrări. [Dovezi structurate](EVIDENCE.json)

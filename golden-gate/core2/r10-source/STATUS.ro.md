# Core 2 R10 · R348 / R6.28

[English](STATUS.md) · [Compilare și revenire](BUILD.ro.md) · [Registru](R348-PUBLIC-STATE.json) · [Profil hardware](R6.28-PROFILE.json) · [Delta R318–R348](DELTA-R318-R348.json) · [Dovezi](EVIDENCE.json)

**Instalat pe P5Q:** C2N-B + R2 cu UPSTREAM-R1 și pașii C2X aplicați. Snapshot de pornire `C57D92A6`, Cryptex `415cc752`, libhao Penryn `09a74d68`, K1v `a6e84d17` și dyld r2 `f9529714`. R9 rămâne referința anterioară documentată. Calificarea integrală R348 și revenirea fizică rămân deschise.

| Etapă | Rezultat și domeniu |
| --- | --- |
| HAO/Penryn | Portat pe `lythka/hao@63b057bd`, revizie instalată `aae5c19d`. Ramura modifică 27 de fișiere (+1.311/−28) față de upstream. Predarea consemnează 896 → 921 de exporturi, fără eliminări. |
| OCLP și PSP | Referința sursă OCLP istorică `b36abba19ce8494ae0e3e036df23b960ed61e56c`; noua referință consemnată în predare este `410815b2`. Delta PSP Kepler are 116 fișiere identice, 17 diferite numai prin semnătură și unul cu cod schimbat. Din PSP 2.0.10 s-a instalat numai fișierul `GeForceAIRPlugin`. Celelalte 133 de fișiere Kepler păstrează octeții din 2.0.9. |
| GG-C2U-06 și -08 | Instalate. Simulare -06 cu 34 PASS / 0 FAIL, primul snapshot `71CF5AEB`. Simulare -08 cu 37/37, snapshot instalat `C57D92A6`. dyld r1 a fost inefectiv și înlocuit cu r2. Indicatorul verde s-a stins în FaceTime și Photo Booth în proba consemnată (ISS-086). |
| K1v / Vremea | Proba ASTC a raportat 10/10 pe un GPU fără ASTC hardware. Două build-uri conservate sunt identice octet cu octet cu cel din kitul instalat. Vremea a pornit fără căderea anterioară în observația proprietarului. Fundalul dinamic, mini-harta și traseul VFX/compilator rămân deschise. |
| MacPorts, Xcode, NTFS | MacPorts 2.12.7, cu 69 de porturi în setul minim copiat. Xcode 27.2 (27B52) a pornit după corecția lansatorului R2. Proba toolchain-ului nativ C/C++/ObjC/Swift a avut 7/0. NTFS R4 a fost instalat cu `ntfs-3g @2026.9.28_0` din MacPorts și macFUSE 5.5.0. Garda a avut 5/0 și citirea/scrierea a fost observată pe volumul testat. |
| Kituri în așteptare | GG-C2U-10, gărzile Metal (44/0 în simulator), și -11 FAT/exFAT (21/0 în simulator) așteaptă calificarea fizică. GG-C2U-12 NTFS R4 este instalat (39/0 în simulator). R1 a eșuat, R2 și R3 au fost retrase fără rulare. Iconițele și mutarea C2X și PATCH-014 rămân în așteptare. |

PATCH-047 r2, 052 și 054 sunt active și confirmate în domeniul probelor. PATCH-048 este instalat, confirmat parțial și rămâne în afara numărătorii active. PATCH-053 este aplicat parțial. PATCH-049…051 sunt candidați neinstalați. Lansatorul R1 a dat un PASS fals prin folosirea intrărilor CLT în locul uneltelor native. Lansarea R2 și calificarea toolchain-ului nativ au dovezi separate.

**Cinci probleme noi.** ISS-087, instalarea accidentală CLT, s-a închis după scoaterea folderului și a chitanțelor. ISS-088 urmărește bibliotecile Metal Kepler pentru Vremea și rămâne deschis. ISS-089 are probă NTFS citire-scriere delimitată, cu FAT/exFAT în așteptare. ISS-090 are probe pentru MacPorts și pornirea Xcode, cu restul integrării Xcode deschis. ISS-091, Elemente de login, așteaptă garda de arhive. Încărcarea sistemului, Găsire, dublura AirDrop, mediaanalysisd și decodarea jurnalului Golden rămân deschise.

Proiecția R348 păstrează **89 de probleme, 44 de rânduri istorice de rețete, 11 rânduri de candidați și 140 de probe**. Cele 22 de marcaje contabilizate descriu lista istorică. [Proveniența arhivei, a kiturilor și a publicării](INTAKE.json)

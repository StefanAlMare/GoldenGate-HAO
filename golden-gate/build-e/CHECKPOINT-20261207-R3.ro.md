# Build E / R3 — checkpoint fizic, 7 decembrie 2026

[Construire pas cu pas](r3-source/BUILD.ro.md) — surse, cerințe, comenzi, rezultate și limite.


[English](CHECKPOINT-20261207-R3.md) · [Build E](README.ro.md) · [Probleme](../governance/ISSUES.ro.md) · [Surse R3](r3-source/README.ro.md)

**MacBookPro9,1 (15-inch Mid-2012), i7-3615QM, HD 4000 + GT 650M / GMUX, macOS 27.2.1 (26B131).**

R3 pornit fizic la 15:40 EET; snapshot raportat **3E52E2F0**. HAO upstream [e0422273](https://github.com/lythka/hao-runtime/commit/e0422273b6c78d35b065c903c2342cb3205b5286) cu reparațiile Golden Gate reconciliate. OCLP, PSP, EFI și Cryptex neschimbate în tranzacția raportată; componentele originale protejate păstrate. Nu este dovada unui sigiliu Apple stock. Referințe de revenire R1 90FEAB55 și BE08ECE5 păstrate.

## Acceptanță

Raport Claude 16:35, test 16:09–16:24: **51 PASS / 2 FAIL / 4 INFO**. FAIL 1: prefix WSG transcris greșit; FAIL 2: WeatherMenu absent când nu este cerut. Scriptul corectat, rerularea neconfirmată. AOT v8: 958 fișiere / 3,6 GB retrase reversibil; AOT v10: **958/958 regenerate**. Performanța stabilizată trebuie măsurată separat după al doilea boot.

| Funcție | Stare | Domeniu acceptat și limite |
|---|---|---|
| Boot și desktop | PASS | Primul boot/login R3; al doilea boot restant. |
| Bară de meniu și Control Center | PASS / scoped | Pictograme vizibile; sliderele testate nu cad; orientarea și reverificarea WeatherMenu la cerere rămân. |
| Dock / Cmd+Tab | PASS | 16/16 comparații procese; biluțe și comutator confirmate. |
| Vremea | PASS / scoped | Fundal animat, mini-hartă și revenire obișnuită; schimbarea stratului încă provoacă crash. |
| Finder Partajează | PASS / scoped | Ținte afișate; crash distinct sharingd rămas. |
| Previzualizare cameră | PASS / scoped | Photo Booth și FaceTime fără reset WindowServer în probe scurte; CMIO și apeluri deschise. |
| Toolchain | PASS / scoped | xcrun, LTO ARM64 autentic (42), C/ObjC și Python CLT; Xcode Cmd+B/SwiftPM restante. |
| Actualizare HAO | PASS / scoped | e0422273 plus reparații păstrate; 958 AOT v10 regenerate; recuperarea integrală deschisă. |
| Descărcări în fundal | PROVISIONAL | Fără crash nsurlsessiond în 43 min; declanșator real și observație mai lungă restante. |

## Ce rămâne

- [ ] Transparențe/flicker NVIDIA și contururi albe (17); GMUX/hot-unplug
- [ ] Descriptor la schimbarea stratului Vremea (27A) și Safari Configurări G5 (44), aprobare Cryptex separată
- [ ] Orientare slidere/icoane (24), reevaluare U (25A)
- [ ] EFI/FAT/exFAT/NTFS (34/34A), Wi-Fi auto-join/wake (31/32)
- [ ] Xcode SwiftPM/X97, Cmd+B, diagnostic Python și ruta opțională Preview
- [ ] CMIO, apeluri FaceTime și crash Swift distinct sharingd
- [ ] Al doilea boot, performanță măsurată, rollback integral, installer USB în grup APFS și cercetare OTA nativ

## Inventar și reproducibilitate

16 intervenții locale active: 14 System HAO, 1 definiții Data, 1 adaptare toolchain Data. Trei candidați neinstalați la 16:35: U, X97 și G5. Exportul executorului de la 18:45 consemnează încă doi candidați neinstalați (RTL și K1f-tg); rezultatul fizic R3 nu se schimbă. Baza upstream și cache-urile generate nu se contabilizează drept patch-uri proprii. Registrul canonic: 69 intrări, 17 închideri fizice delimitate; aceste numere nu sunt un procent de compatibilitate.

[Registrul patch-urilor](../patch-registry/PATCHES.ro.md) · [Profil hardware](../hardware-profiles/apple/MacBookPro9,1.json) · [Disponibilitatea surselor](r3-source/README.ro.md).

Dovada publică sintetizează handoverul executorului și confirmările proprietarului. [Exportul verificat ulterior](r3-source/README.ro.md) include seria originală de cinci patch-uri, sursele modulelor active, [bonul fizic anonimizat](r3-source/export/R3-active/08-integration-GG-I07-R3/Dupa-R3-complet-20261207-160907.txt), rapoarte build și [manifestul surse–dovezi](r3-source/export/SOURCE-MANIFEST.json). Jurnalele brute private rămân excluse; [limitele surselor și rebuild-ului](r3-source/export/MISSING.md) sunt explicite. Nu prezentăm un installer R3 gata de utilizare. Nicio imagine macOS, binare Apple, EFI personală sau credențiale publicate. Păstrează chitanța AOT până la demonstrarea recuperării coerente și autorizarea curățării. GG-ARCH-2.3/E0/§12.

Credit: lythka și HAO; StefanAlMare — adaptare și teste fizice; ChatGPT (OpenAI) — coordonare; Claude (Anthropic) — implementare. Cercetările externe sunt atribuite în [registrul de cercetare](../governance/EXTERNAL-RESEARCH.ro.md). [Checkpoint R1 istoric](CHECKPOINT-20261207.ro.md).

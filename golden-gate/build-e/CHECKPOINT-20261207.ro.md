# Build E — checkpoint fizic și calificare R3

[Construire pas cu pas](r3-source/BUILD.ro.md) — surse, cerințe, comenzi, rezultate și limite.


**7 decembrie 2026, 00:14 EET · MacBookPro9,1 · 26B131**

[English](CHECKPOINT-20261207.md) · [Registrul problemelor](../governance/ISSUES.ro.md) · [Registrul patch-urilor](../patch-registry/PATCHES.ro.md)

Sursa: handover Claude 00:14 și observațiile proprietarului consemnate în el. Raportare, nu audit independent al discului; bonurile brute și registrul privat R1 complet nu sunt publicate.

## Starea fizică

- GG-SNAPSHOT-R1 aplicat la 18:08, 6 decembrie; 90FEAB55 a pornit. BE08ECE5 păstrat ca referință de revenire.
- Runtime dc4bd934 (f3abab48 reconciliat), identitate 0c8c395f, K1c, nouă fișiere if/thunk; protejarea originalelor macOS/OCLP/PSP/EFI raportată. Nu este dovadă de rollback integral System/Data/Preboot.
- Control Center: vechiul crash la comenzi nu mai apare în proba observată, același PID. WeatherMenu și indicator meteo funcționale, confirmate de proprietar. WeatherKit vechiul crash absent în traseul observat; aplicația Vremea rămâne parțială din cauza graficii.
- Corecție a măsurătorilor: scripturile postboot includeau crash-uri istorice din cauza orei de pornire interpretate greșit. Totalurile respective sunt invalide. Nu afirmăm zero crash-uri generale sau stabilitate îndelungată.
- Politica R1 are o neconformitate confirmată în proba diferențială raportată; R2 14/14 privat, încă neinstalat. Calificarea securității și acceptanța LTO autentic sunt restante. Nu se promovează drept release.

## Candidați și direcția următoare

| Modul | Dovadă raportată | Limită |
|---|---|---|
| A2 | MODA-R2 14/14 | neinstalat, combinație și acceptanță reală restante |
| U | 6 unități MenuBarAgent pregătite | overlay FN real nevalidat |
| K1e | ColorRamps + ASTC; P8/P10/P11 PASS privat pe ambele GPU | aplicația reală, mini-harta, heap-uri nevalidate; separă logica Intel de Kepler |
| X97 | R46 PASS privat, 88 unități suplimentare | eroarea SwiftPM reală și bootul cu biblioteci de fundație nevalidate |
| G4/G5 | gardă Metal r4 11/0; Martor2 adaptor comun PASS | acoperire nativă Safari nevalidată; cache Cryptex necesită tranzacție/aprobare separată |
| CPS/AGGSPI/WSG | cauze/piste raportate în analiza ABI și compositor | probe și implementări nefinalizate; păstrează semantica originală și securitatea |

Proprietarul a decis să nu construiască noul snapshot până când reparațiile urmărite sunt dovedite privat. R3 nu este construit; R2 neaplicat. Un pachet HAO modular, nu variante concurente. Nu se duplică garda Metal dacă providerul comun acoperă corect traseul. Contractele comune se califică pe capabilități; nu transforma UUID-ul istoric sau numele aplicației în singura condiție permanentă.

## Probleme noi și corelare

Dock/Cmd+Tab — GG-ISSUE-11 existent, extins. Safari Configurări — 44; FaceTime/WindowServer — 45; Partajează — 46. Separat: WeatherMenu 22A, overlay FN 25A, acceptanță linker 35A, Xcode SwiftPM 36A, identitate 36B, politică de execuție 43A. Orientarea baterie/sunet 24 rămâne deschisă. Indicatorul Ethernet/Wi-Fi 23 închis fără patch; auto-join 31 și wake 32 rămân deschise.

Registrul canonic păstrează toate cele 50 de intrări precedente și adaugă 9 intrări trasabile. 59 total, 9 închideri fizice delimitate, 1 fără patch. Cele 26 de probleme și 12 intervenții active raportate local au domeniu diferit. Indexul public cu 23 familii logice nu este manifest executabil.

## Referință externă

[KGP, 6 decembrie — Maps/RenderBox](https://github.com/kgp-macPro/HAO-X299/blob/3064cdb5db4db3638802d447a990e2459c81da04/docs/DECEMBER-6-MAPS-RENDERBOX.md): activarea prea largă a adaptorului a fost asociată cu regresii Maps pe Radeon VII; restrângerea a recuperat Maps păstrând widgeturile. Referință diferențială, nu dovadă transferabilă direct sau permis de import. [Recovery Intel reproductibil](https://github.com/kgp-macPro/HAO-X299/blob/3064cdb5db4db3638802d447a990e2459c81da04/docs/INTEL-RECOVERY-VM.md): direcție ulterioară pentru GG-I03/I07, fără întreruperea reparațiilor curente.

GG-ARCH-2.3/E0/§12. MacBookPro9,1 rămâne profil în dezvoltare; fără certificare universală/OTA, fără cod extern importat în acest commit.

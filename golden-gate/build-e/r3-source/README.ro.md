# Sursele R3 — disponibilitate și proveniență

[English](README.md) · [Inventar JSON](SOURCE-INVENTORY.json) · [Checkpoint](../CHECKPOINT-20261207-R3.ro.md)

**Publicare parțială; NU un pachet instalabil.** Baza upstream: [e0422273](https://github.com/lythka/hao-runtime/commit/e0422273b6c78d35b065c903c2342cb3205b5286). Handoverul R3 documentează cele 16 intervenții locale active, dar seria originală integrală și sursele modulelor nu au fost recuperate din mediile accesibile. Nu inventăm artefacte și nu promovăm un set incomplet.

Disponibil: [03-AGGSPI-ORDER-r1.reference.patch](03-AGGSPI-ORDER-r1.reference.patch), delta de o linie reconstituită din rândul exact consemnat în handover și sursa upstream citită. Nu este fișierul original al seriei și nu a fost compilată/testată independent în această publicare. Intenția este corectarea ordinii ABI, nu alterarea autorizării. Include notificarea MIT upstream a repository-ului. Nu aplica în producție fără calificarea contractelor și testele native/negative.

| Rețetă | Revizie | Artefact | Prefix raportat | Serie / genealogie | Disponibilitate |
|---|---|---|---|---|---|
| GG-CORE-XCRUN-MAIN | r1 | libhao.dylib | d8a7b8c5 | 01 (with DYLD-IMAGE-VERSIONS) | source export pending |
| GG-CORE-DYLD-IMAGE-VERSIONS | r2 | libhao.dylib | d8a7b8c5 | 01 (with XCRUN-MAIN) | source export pending |
| GG-CORE-ROUTED-DYLD | r2 | libhao.dylib + retained identity | d8a7b8c5 / 0c8c395f | 02 MODA R1+R2 | source and policy review pending |
| GG-CORE-AGGSPI-ORDER | r1 | libhao.dylib | d8a7b8c5 | 03 | reference delta available; original export pending |
| GG-CORE-UNRESOLVED-DATA | r1 | libhao.dylib | d8a7b8c5 | 04 | source export pending |
| GG-CORE-SPAWN-ARMPREF | r1 | libhao.dylib | d8a7b8c5 | 05 | source and policy review pending |
| GG-CORE-IF-SWIFTUI-CC | r1 | 7 interface units + swift.thunks | 9 total if files including WeatherKit | B retained | generator and artifact export pending |
| GG-CORE-IF-WEATHERKIT-STACKPACK | r1 | WeatherKit interface unit | c1d7ccf9 | C retained | generator and artifact export pending |
| GG-I01-HAO-DEFINITIONS | r3 | 26B131-3.haodefs (Data) | 9560842e | includes merged CPS | generator and artifact export pending |
| GG-LEGACY-METAL-ARCHIVE-GUARD | r3 | libhao_identity.dylib | 0c8c395f | retained | source export pending |
| GG-METAL-ABI-INGRESS | scheduler/ingress | libGGMetalABIIngress.dylib | 97dc51c765677741 | with WSG | source export pending |
| GG-WS-CA-DISPLAY-GUARD | r2 | libGGMetalABIIngress.dylib | 97dc51c765677741 | WSG r2 | source export pending |
| GG-KEPLER-ACTIVATION | r1 | libhao_identity.dylib | 0c8c395f | retained | source export pending |
| GG-GFX-FB-LOWERER | r1 | libmetal-framebuffer.dylib | 50d01dad | retained | exact source provenance pending |
| GG-LEGACY-METAL-WEATHER | r2 | libGGKeplerFramebuffer.dylib | c3d4a1cd | K1e, includes framebuffer K1c lineage | source export pending |
| GG-TOOLCHAIN-DATA | r1 | Xcode launcher/managed toolchain (Data) | not independently verified | auxiliary adaptation | source and redistribution review pending |

## Exportul necesar pentru publicarea completă

Recuperează seria originală R3-sursa/SERIES și cele cinci patch-uri exacte; sursele K1e, WSG r2, ingress, identity și lowerer; generatorii de interfețe/definiții; probele sursă, instrucțiunile de build, licențele, bonurile anonimizate și contractele de rollback. Verifică exactitatea și drepturile înainte de admitere. Nu include componente Apple, imagini de disc, date private, EFI sau secrete. U/X97/G5 sunt candidați neinstalați. Prefixele sunt dovezi istorice, nu criterii de eligibilitate.

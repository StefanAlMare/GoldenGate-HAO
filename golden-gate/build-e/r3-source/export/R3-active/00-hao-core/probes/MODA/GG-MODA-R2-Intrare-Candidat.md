# GG-MODA-R2 · cum intră în candidatul comun (06.12.2026; actualizat 07.12)

> **Decizia lui owner din 07.12:**
> - **R3** = doar actualizarea upstream HAO (hao-runtime e0422273, hao-patcher eb2beab7). Nicio reparație Golden Gate nu intră în R3.
> - **Reparațiile de mai jos (A2, U, K1e, D, W, xcodebuild) trec în R4**, după ce se clasifică pe noua bază: UPSTREAM_RESOLVED / RETAIN / ADAPT / RETIRE / NEW_ISSUE.
> - **MODA-R2** e scris peste sursa 680bbd02 (RECON-R1). Pe e0422273 trebuie verificat dacă upstream păstrează DYLD_* la re-execuția rutată, prin LTO și A-SEC pe R3 instalat.
>   - Dacă le pierde, MODA e **ADAPT**: portez R1+R2 pe e0422273 și refac proba privată (14 teste).
>   - Dacă le păstrează, verific regula AMFI (V2/V4 env=NU) direct pe upstream.
> - **Tabelul de mai jos e planul vechi R3**, păstrat ca intrare pentru R4.


## Ce face R2
R2 pornește de la R1 și adaugă **o singură regulă** în etapa 2 a HAO (`routed_dyld_restore`, `main.c`). Variabilele DYLD_* purtate de la părinte se redau programului ARM **doar dacă dyld le-ar păstra nativ** (regula AMFI). Concret, se redau numai dacă sunt îndeplinite toate condițiile:
- programul nu are segmentul `__RESTRICT`;
- nu are flagul `CS_RESTRICT`;
- nu are hardened runtime (`CS_RUNTIME`), sau îl are împreună cu `com.apple.security.cs.allow-dyld-environment-variables`.

Regula se aplică:
- pe fiecare slice arm64 al fișierului;
- citind semnătura cu cititorul unic `hao_codesig_parse` din `libval.c` (R2 adaugă acolo doar `hao_codesig_entitled`, care citește entitlement-urile la fel ca pentru `dlv`).

Ce nu se poate citi, ce e nesemnat sau malformat nu primește variabilele.

R2 nu schimbă:
- identitatea (`libhao_identity` rămâne 0c8c395f);
- lansatorul `/usr/libexec/hao`;
- `libval.c`, `guest_sig.c` și `runtime.c` dincolo de acea funcție;
- încărcarea bibliotecilor (loaderul HAO tot nu citește DYLD_*).

Nu atinge macOS original, OCLP, PSP sau EFI.

## Probă privată, înainte de orice snapshot
`~/Desktop/Golden/GG-MODA-R2/GG-MODA-R2.command`, rulat de pe iMac cu MacBook-ul pornit. Nu instalează nimic.

Condiția de calificare:
- V1, V2, V3b, V4 și V5 identice cu oracolul nativ;
- V3 identic cu nativul sau, dacă HAO refuză programul, notat ca „mai strict, nu mai permisiv”;
- regresia R1 PASS;
- C și ObjC PASS;
- `ld` din CLT păstrează DYLD sub R2.

Ieșirile:
- `sha-R2.txt` (SHA-256 pentru libhao R2);
- `GG-MODA-R1R2-complet.patch` (R1 + R2 față de 680bbd02, pentru patch-ul HAO comun).

## Intrarea în candidatul comun (GG-SNAPSHOT-R3, un singur preflight)
R3 se construiește doar după ce erorile urmărite sunt dovedite privat (decizia lui owner). K1d va fi înlocuit de K1e, iar lista de unități xcodebuild depinde de R46.

Referința de rollback este snapshotul de pornire de atunci (acum 90FEAB55).

| Modul | Fișier pe volumul de sistem | Din → în | Sursa |
|---|---|---|---|
| A2 (MODA-R2) | `/usr/lib/hao/libhao.dylib` | dc4bd934 → `GG_MODA_R2_LIBHAO_SHA256` din `sha-R2.txt` | `Users/gg-user/Developer/GG-MODA-R2/priv/libhao.dylib` (volumul Data) |
| A2 | `/usr/lib/hao/libhao_identity.dylib` | 0c8c395f → 0c8c395f (neschimbat, doar verificat) | — |
| U (SNAPSHOT-R2) | `/usr/lib/hao/if/` | 9 → 15 fișiere (+6 unități MenuBarAgent) | `GG-SNAPSHOT-R2/payload/if/` |
| K (K1d) | `/usr/lib/hao/libGGKeplerFramebuffer.dylib` | 5010f742 → f503128c | `GG-VREME-R1/K1d/` |

| W (garda WindowServer r2, GG-ISSUE-45) | `/usr/lib/hao/libGGMetalABIIngress.dylib` | 85bc6972 → r2 97dc51c765677741 (42.896 B): ingress reconstruit din sursa recuperată, care reproduce 85bc6972 bit cu bit, plus `ws_display_guard.c`. Dependențe identice, fără LC_LOAD_DYLIB nou. r1 (dylib separat) e retrasă. | `/path/to/project-files/GG-FACETIME-R1/GG-WS-CA-DISPLAY-GUARD-R2/GG-WSG-R2-Candidat.md` |

**W (07.12, 01:19 UTC): owner a decis pe card că intră în R3.** Pașii din preflight:
1. Verifică că ingress-ul viu e 85bc6972.
2. Reconstruiește r2 din sursa recuperată (`Golden/GG-FACETIME-R1/provenienta-ingress/Scheduler-HAO-src` + `GG-WS-CA-DISPLAY-GUARD-R2/source/ws_display_guard.c`). Comanda clang e aceeași ca în build.sh, pe baza R4 private-candidate (comanda exactă e în `GG-WSG-R2-Proba.command`, pasul 2). Hash-ul trebuie să iasă identic, 97dc51c765677741.
3. Rulează `codesign --verify --strict`.
4. Verifică că `otool -L` e identic cu ingress-ul instalat.

La apply, înlocuirea e atomică. Rollback-ul folosește preimaginea 85bc6972 (reproductibilă din sursă) sau snapshotul anterior.

Acceptanța după boot:
- jurnalul WindowServer conține „GG_WS_CA_DISPLAY_GUARD INSTALLED r2”;
- GG_E_MTL_SCHEDULER și GG_E_GPU_CACHE apar ca înainte;
- FaceTime și Photo Booth pornesc camera fără reset de ecran.
- după închiderea normală a FaceTime și a Photo Booth nu apare niciun raport nou `com.apple.cmio.registerassistantservice` (GG-ISS-028; nu are componentă separată în pachet).

După instalare se anunță thread-ul FaceTime (sesiunea session_01EqcZVh7E866Eefc9z3N6nb), care face verificarea.

Ingress-ul e boot-critic (WindowServer). Dacă boot-ul regresează, se face rollback înaintea oricărei alte intervenții.

B și C rămân cum sunt (cele 9 fișiere din `if/`, deja în 90FEAB55).

Preflight-ul unic verifică:
1. Starea curentă: libhao dc4bd934, identitatea 0c8c395f, `if/` cu exact cele 9 hash-uri, framebuffer 5010f742. Orice altă stare înseamnă STOP.
2. Fiecare fișier nou, după hash complet: semnătura ad hoc pe ambele slice-uri (unde e cazul), proprietar 0:0, moduri 644/755, fără ACL.
3. Pentru A2: `nm` arată `_hao_codesig_entitled`, iar raportul MODA-R2 are FAIL=0.
4. Pentru U și K: rapoartele lor de calificare (GG-OSD-R3 și P8).
5. Același mecanism tranzacțional ca R1: scriere, updatePreboot, apoi bless cu `--create-snapshot`. Dacă scrierea eșuează înainte de bless, se compensează automat din referință.

Rollback-ul selectiv (`--module A2|U|K`) e posibil, iar rollback-ul complet revine la 90FEAB55. Dacă apare o regresie de boot, întâi se recuperează, înaintea oricărei alte intervenții.

## După boot
`Dupa` și `Crashuri` (cu ora pornirii corectă), apoi `A-SEC` pe sistemul instalat. Așteptat: V1 PASS, V2 PASS (env=NU), V3 ca nativul, V4 PASS (env=NU). Apoi LTO arm64 `GG_LTO 42`.

## Handover R3 (07.12): reguli aplicate aici
- **A2 are prioritate de securitate.** Proba privată a trecut 14/14, dar A2 nu e instalat. Dacă celelalte module întârzie, owner poate alege remedierea separată (un snapshot doar cu A2). Nu se aplică automat.
- **Testele negative sunt obligatorii și după instalare.** V2 și V4 trebuie să dea env=NU, purtătorul pentru alt fișier trebuie ignorat, iar dlopen prin DYLD nu trebuie să fie mai permisiv decât nativ. La fel de obligatoriu e **LTO autentic** pe sistemul instalat (`clang -flto -arch arm64`, rezultatul trebuie să fie `GG_LTO 42`).
- **Limita probei private.** Re-execuția reală (exec rutat prin `/usr/libexec/hao`, cu libhao R2 instalat) nu se poate face privat. Proba a simulat purtătorii legați de fișier, exact ca în R1. Acceptanța fizică: A-SEC și LTO după boot.
- **Ora pornirii în scripturile de după boot** e corectată definitiv în `Dupa`, `Dupa-Reluare` și `Crashuri`, care au acum și o oprire dacă ora citită nu e validă. Aceeași eroare era și în `GG-METAL-KEPLER-R1-Proba` și `GG-METAL-ARCHIVE-R3-Proba-fizica`, corectate și ele. Celelalte scripturi foloseau deja forma ancorată corectă.
- **Se păstrează 90FEAB55 și BE08ECE5.** Un singur preflight și un singur apply scurt, doar după autorizarea lui owner. G5/Cryptex rămâne o tranzacție separată.
- **W (garda WindowServer).** Proveniența ingress-ului a fost recuperată (sursa reproduce 85bc6972), iar r2 e calificată privat. owner a decis includerea în R3 (07.12, 01:19).

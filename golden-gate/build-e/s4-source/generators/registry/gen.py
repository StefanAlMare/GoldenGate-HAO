# -*- coding: utf-8 -*-
import json, sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from data import *
from profile import PROFILE
from canon import *
OUT = sys.argv[1]
recipes = []
for r in R:
    d = dict(r)
    d["fisiere"] = [{"cale":a,"sha256_dupa":b,"inainte":c} for a,b,c in r["fisiere"]]
    d["integrare"] = {"motor":"GG-I01 (rețetă Installer/Update/Repair)","tranzactie":"GG-I07 (preflight unic → apply scurt → updatePreboot + bless --create-snapshot → verificare → rollback la snapshotul de referință)"}
    d["canonic"] = RECIPE_MAP.get(r["id"], "— (fără corespondent)")
    recipes.append(d)
issues = [dict(zip(["id","titlu","simptom","cauza","stare","patch","dovezi"],i)) for i in ISSUES]
for i in issues: i["canonic"] = ISSUE_MAP.get(i["id"], "— (fără corespondent)")
reg = {
 "id":"GG-PATCH-REGISTRY","revizie":"R1","data":"2026-12-09T16:55+02:00",
 "decizie":"GG-HARDWARE-PROFILES / GG-PATCH-REGISTRY (Alex, 06.12.2026)",
 "stare_fizica":{"model":"MacBookPro9,1","snapshot":SNAP,"nota_20261210":"Stare la 10.12 16:52 (măsurată, nu dedusă): pornire din 46BA8228-C855-4F7C-91FB-DCDFA7573076 (K1g, GG-SNAPSHOT-K1g aplicare PASS) = S3 CC484768 + libGGKeplerFramebuffer K1g 275d24e9 în locul K1f-ds4 a2a23150. S3 (GG-S3-Instalare 10.12 13:08–13:27, acceptat GG-S3-Dupa 14:07 PASS 23/0/2): identitatea r5g dccce48d, libhao L1 fbafeff5 (UUID E1F74400, R3 + 06..21), Cryptex S3 os.dmg 5e52428f = cache CFA34DA5 cu adaptorul d76e4be4 / F68F36C2 (GLPIN r5, garda compilatorului r1c, LIVE-LIBSYSTEM r2, DIAG-QUIET r1, admiterea Kepler nativă). Neschimbate față de R6E: ingress c79544cf, OBJC-GAP d8c87c04, lowerer 50d01dad, libhao_swift_compat 0d40a6c4, /usr/libexec/hao d838eee0, if/ 9 unități, definiții 26B131-4 577094c7 (Data), 958 cache-uri AOT. Inventarul măsurat al CC484768: GG-SNAPSHOT-K1g/GG-K1g-inventar-activ-masurat.txt (10.12 14:47Z). Acceptanța K1g în curs (Vremea + GG-K1g-Dupa).","lant_rollback":"46BA8228 (K1g) → CC484768 (S3) → F237AE10 (S2) → 46C43500 (R6C/R6E) → 473967BD (R5B) → 224990E0 → AC9DC9AB → 0EAC206B (R4) → 3E52E2F0 (R3) → 90FEAB55 (R1) → BE08ECE5; K1g: GG-K1g-Instalare --revert; S3: GG-S3-Instalare --revenire-cryptex, apoi GG-SNAPSHOT-S3 --rollback","nota_20261209":"Stare la 09.12 16:52, când Alex a oprit lucrul pe MacBook Pro (handover MBP91 R1): pornire din 46C43500 cu Cryptex R6E (os.dmg a7708f62, cache 65aaf8bc, adaptorul R6C ea40049d / 41549E3B fără _MTLCopyAllDevicesWithObserver), identitatea r5e 208e1ed1, libhao 17cf46cb (R3 + 06 GENRES-BARE), K1f-ds4 a2a23150, OBJC-GAP d8c87c04; pe Data LS-SLICE r1c + r2 + r2b root, garda NTFS r3, hybridsearchd dezactivat. Etapa 2 (adaptor S2 3ad4bd55 / 17B4A9E9, identitatea r5f a0a3a1af) CALIFICATĂ 13:24, Cryptex-ul S2 NECONSTRUIT. Ramura USDZ (08–14) doar în probe, neinstalată. Câmpurile rollback/usr_lib_hao/data/sursa de mai jos descriu R4 (istoric); compoziția curentă completă e în profil (snapshot_pornire, snapshot_rollback).","rollback":"3E52E2F0 (GG-SNAPSHOT-R4 --rollback --approve <token>, disc la iMac), apoi 90FEAB55 (GG-SNAPSHOT-R3 --rollback --approve <token>), apoi BE08ECE5 (f93f0d544e)",
   "usr_lib_hao":["install.json 954 B (668d17cd, neschimbat)","libGGKeplerFramebuffer.dylib (K1f-bc 57b07924 = K1e + TexGuard + BUFCOH; în 3E52E2F0: K1e c3d4a1cd)","libGGMetalABIIngress.dylib (ingress R4 c79544cf = WSG r2 + BUFCOH; în 3E52E2F0: WSG r2 97dc51c7)","libhao.dylib 4.827.840 B (R3 full d8a7b8c5, UUID 62007FA8, e0422273 + seria GG 01–05)","libhao_identity.dylib 95.040 B (0c8c395f, neschimbat)","libhao_swift_compat.dylib 33.648 B","libmetal-framebuffer.dylib 326.752 B (50d01dad)","stub-identities (0381ea87)","trusted-cdhashes (35c64c46)","aot/ (gol)","definitions/ (gol)","if/ 9 fișiere (neschimbate)"],
   "data":["/Library/Application Support/hao/definitions/26B131-4.haodefs 577094c7 (activ din 08.12 00:49; 26B131-3 9560842e și 26B131-2 5254c695 predecesori)","/private/var/db/gg-r4-20261208-004832 (chitanța R4)","/private/var/db/hao: cele 958 de cache-uri AOT v8 mutate în /private/var/db/gg-r3-aot-20261207-153703; v10 regenerat de hao.aot după primul login"],
   "sursa":"GG-SNAPSHOT-R4/rapoarte/Snap-R4--apply-20261208-004832.txt (PASS) + GG-R4-tranzactie.json; anterior GG-SNAPSHOT-R3/rapoarte/Snap-R3--apply-20261207-153659.txt + GG-R3-reconciliere.json","acceptanta_fizica_R4":"prima pornire 08.12 00:52 (Dupa-R4-complet 01:01–01:25): PASS 60 / FAIL 3 corectat (FAIL-urile = instrument/timp, nu R4); proba NVIDIA GG-R4-NV-Dupa 01:31: C PASS; a doua pornire 02:06 (Dupa-R4-scurt 02:12): PASS 36 / FAIL 0 / INFO 1 / NOT_VERIFIED 4; predat Installer 02:25; verdict Installer 02:42: ACCEPTAT în domeniul fizic demonstrat (rezerve deschise 2, 3, 6, 7, 8; Cryptex mare doar mărime + metadate; rollback neexercitat); acceptarea finală a proprietarului rămâne separată"},
 "profil":"GG-APPLE-MacBookPro9,1 R1 (fișier separat)",
 "registru_canonic":{"sursa":CANON_SRC,"regula":"ID-uri locale distincte de cele canonice; numărătorile nu se adună; nu se creează ID-uri canonice aici.","familii_canonice_fara_reteta_locala":[dict(zip(["id","titlu","stare_canonica","echivalent_local"],x)) for x in CANON_ONLY]},
 "probleme":issues, "retete":recipes,
 "retrase_inlocuite":[dict(zip(["ce","stare","urma"],x)) for x in RETRASE],
 "excluse_din_contabilizare":[dict(zip(["ce","motiv"],x)) for x in EXCLUSE],
 "build_e_31_retete":{"sursa":"~/Desktop/Golden/GoldenGate-BuildE-R0/R5-Foundation-20261202-170248-47471/Recipe-plan.json (sha256 1b8277289091f3a3b5cb2a65a08269e509715ea645128755b297796c2f38a7cd)",
   "randuri":[dict(zip(["nr","reteta","etapa","scop","dispozitie_R5","reconciliere_90FEAB55"],x)) for x in BUILD_E_31]}
}
json.dump(reg, open(os.path.join(OUT,"GG-PATCH-REGISTRY-R1.json"),"w"), ensure_ascii=False, indent=1)
PROFILE["corespondenta_canonica"] = PROFILE_CANON
json.dump(PROFILE, open(os.path.join(OUT,"GG-HW-PROFILE-APPLE-MacBookPro9,1-R1.json"),"w"), ensure_ascii=False, indent=1)

def esc(s): return str(s).replace("|","/").replace("\n"," ")
act = [r for r in recipes if r["contabilizat"]]
cand = [r for r in recipes if r["stare"].startswith(("CANDIDAT","STAND-BY"))]
L=[]
A=L.append
A("# GG-PATCH-REGISTRY R1 · registrul problemelor și al patch-urilor (06.12.2026)")
A("")
A("**STARE CURENTĂ (10.12 16:52, măsurată):** "+'Stare la 10.12 16:52 (măsurată, nu dedusă): pornire din 46BA8228-C855-4F7C-91FB-DCDFA7573076 (K1g, GG-SNAPSHOT-K1g aplicare PASS) = S3 CC484768 + libGGKeplerFramebuffer K1g 275d24e9 în locul K1f-ds4 a2a23150. S3 (GG-S3-Instalare 10.12 13:08–13:27, acceptat GG-S3-Dupa 14:07 PASS 23/0/2): identitatea r5g dccce48d, libhao L1 fbafeff5 (UUID E1F74400, R3 + 06..21), Cryptex S3 os.dmg 5e52428f = cache CFA34DA5 cu adaptorul d76e4be4 / F68F36C2 (GLPIN r5, garda compilatorului r1c, LIVE-LIBSYSTEM r2, DIAG-QUIET r1, admiterea Kepler nativă). Neschimbate față de R6E: ingress c79544cf, OBJC-GAP d8c87c04, lowerer 50d01dad, libhao_swift_compat 0d40a6c4, /usr/libexec/hao d838eee0, if/ 9 unități, definiții 26B131-4 577094c7 (Data), 958 cache-uri AOT. Inventarul măsurat al CC484768: GG-SNAPSHOT-K1g/GG-K1g-inventar-activ-masurat.txt (10.12 14:47Z). Acceptanța K1g în curs (Vremea + GG-K1g-Dupa).')
A("")
A("**STARE ANTERIOARĂ (09.12 16:52, handover MBP91 R1; lucrul pe MacBook Pro OPRIT de Alex):** pornire din snapshotul **46C43500** (GG-SNAPSHOT-R5F3r3, 08.12 21:50) cu Cryptex **R6E** (os.dmg a7708f62, cache 65aaf8bc; adaptorul R6C ea40049d fără _MTLCopyAllDevicesWithObserver), identitatea r5e 208e1ed1, libhao 17cf46cb (R3 + 06 GENRES-BARE), K1f-ds4 a2a23150, OBJC-GAP d8c87c04; pe Data LS-SLICE r1c + r2 + r2b root, garda NTFS r3. Etapa 2 calificată (13:24), Cryptex-ul S2 neconstruit; ramura USDZ (patch-urile 08–14) doar în probe. Detaliile la zi sunt în §3 (probleme, primul segment al fiecărei stări) și în profil. Paragraful și §1 de mai jos sunt ISTORICE (starea R3 din 07.12) și nu au fost rescrise.")
A("")
A("Decizia lui Alex din 06.12: fiecare intervenție intră în **ambele** registre. Starea de mai jos e cea fizică a discului MacBook-ului: snapshotul de pornire **3E52E2F0** (GG-SNAPSHOT-R3, aplicat 07.12 15:40, RootTo verificat în raportul apply); referința de rollback rămâne **90FEAB55** (R1, aplicat 06.12 18:08). E citită din rapoartele tranzacției, nu dedusă. Acceptanța fizică după boot: **Dupa-R3-complet 07.12 16:09–16:24, PASS 51 / FAIL 2 / INFO 4**; ambele FAIL sunt erori ale scriptului (sha WSG transcris greșit; WeatherMenu pornit doar la cerere), nu ale sistemului. AOT v10 s-a regenerat automat pentru libhao 62007FA8 (stare stabilizată). A doua pornire (performanța stabilizată, `--scurt`) urmează. Nimic nu a rulat pe MacBook pentru acest registru. Fișierele-mamă, citibile de mașină: `GG-PATCH-REGISTRY-R1.json` și `GG-HW-PROFILE-APPLE-MacBookPro9,1-R1.json`.")
A("")
A("## 1. Pe scurt")
n_sys = sum(1 for r in act if r["strat"].startswith(("NUCLEU HAO","MODUL")) and "Data" not in r["strat"])
A(f"- **Patch-uri GG active: {len(act)}.** {n_sys} pe volumul de sistem, toate sub `/usr/lib/hao`; 1 rețetă HAO pe Data (definițiile GG-I01: în 3E52E2F0 revizia activă e `26B131-3.haodefs` 9560842e, cu reparația Dock; în 90FEAB55 era `26B131-2`); 1 adaptare de toolchain pe Data, în afara HAO (lansatorul Xcode). Din cele {n_sys}: 8 în nucleul HAO comun (XCRUN-MAIN, DYLD-IMAGE-VERSIONS, ROUTED-DYLD r2, AGGSPI-ORDER, UNRESOLVED-DATA, SPAWN-ARMPREF, unitățile Control Center și WeatherKit), 6 în modulele hardware (Kepler: activare, lowerer; Metal legacy: garda archive, ingress, garda WindowServer WSG r2, Vremea K1e). Baza HAO e acum e0422273 (necontabilizată).")
A(f"- **Candidați neinstalați: {len(cand)}:** 6 unități MenuBarAgent (U, stand-by, R4), 88 unități xcodebuild (X97, R46, R4), garda Metal în adaptorul comun G5 (ADAPTER-R1, Martor2 PASS; tranzacție Cryptex separată). Intrate în R3 (3E52E2F0): MODA-R2, AGGSPI, UNRESOLVED-DATA, SPAWN-ARMPREF, K1e, WSG r2, Dock (26B131-3).")
A("- **Necontabilizate:** baza upstream HAO (e0422273 în 3E52E2F0; f3abab48 în 90FEAB55), variantele retrase sau înlocuite (" + str(len(RETRASE)) + " rânduri în §5), testele, markerii, cache-urile, artefactele generate și componentele Apple/OCLP/PSP/EFI (§6).")
A("- **Probleme înregistrate: %d.** Reparate în R3 (3E52E2F0) și ACCEPTATE FIZIC: ISS-002, 007, 008, 013, 025, 026, 029 și baza ISS-031; ISS-027 acceptată provizoriu (reconfirmare la a doua pornire). Reparate anterior, reconfirmate sau păstrate: ISS-001 (LTO reconfirmat), 003 (reconfirmat), 005, 006, 015, 016, 017, 018 (upstream), 019 (xcrun reconfirmat), 020 (Data). În afara R3, pentru R4: ISS-009 și 012 (candidați X97 și U), 024 (G5, Cryptex separat). Deschise fără reparație: 004 (slidere/icoane FN inversate, observat și pe R3), 022, 023, 028 (serviciul camerei, independent de ISS-025), 030, 032, 033 (Vremea, harta mare cu schimbarea stratului), 035 (NVIDIA: pâlpâire la transparențe, PRIORITATE MARE), 036 (sharingd objc_retain(0x2)), 037 (FAT/exFAT/NTFS: montare și blocajul Disk Arbitration, canonic GG-ISSUE-34; studiu GG-FSKIT-R2) cu subproblema 037B (montarea EFI prin ESP Mounter/Hackintool), 038 (butonul „Resetați Control Center” din Setări nu resetează; probă GG-CCRESET-R1), 039 (AirDrop: „Eșuat” și dialog blocat; căderea sharingd din 036, clasificată ca nil-uri x86_64 în rezultatele generice native SharingCore; reparație sistemică propusă GG-CORE-GENRES-BARE r1). Limitare sau ocolire 010, 011, 021; închise fără patch 014 și 038 (comportament nativ Apple; 038 = „Resetați Control Center” funcționează, resetează doar panoul, nu bara de meniu)." % len(issues))
A("- **Export surse R3 (GG-R3-SOURCE-EXPORT-R1, 07.12 18:45, doar citire, nimic schimbat în sistem):** `GoldenGate-E-R3-Source-Export.tar.gz` cu sursele originale ale celor 16 rețete active, separate de candidații R4. AGGSPI: patch-ul original 64ec82fb (GG-AGGSPI-R1.patch) = seria R3 03, byte-identic. Lipsuri: sursa exactă a lowerer-ului 50d01dad (doar pipeline-ul candidat), imaginea libhao R3 d8a7b8c5 și build-ul identității 0c8c395f rămân pe MacBook (~/Developer). Notele per rețetă sunt în JSON.")
A("- **Cele 31 de rețete Build E** (Recipe-plan R5): 4 sunt fundația E0 (kernel/KC, Cryptex, runtime HAO, identități). Niciuna dintre cele 6 cu coliziune PSP nu e aplicată. Două funcții din ele (rampa VFX, framebuffer-ul) sunt refăcute pe ruta HAO. Restul sunt omise, ale proprietarului (EFI) sau nedovedite pe țintă (§7).")
A("")
A("## 2. Registrul problemelor")
A("| ID local | Canonic | Problemă | Cauză (statut) | Stare | Patch | Dovezi |")
A("|---|---|---|---|---|---|---|")
for i in issues: A(f"| {i['id']} | {esc(i['canonic'])} | {esc(i['titlu'])} | {esc(i['cauza'])} | {esc(i['stare'])} | {esc(i['patch'])} | {esc(i['dovezi'])} |")
A("")
A("## 3. Registrul patch-urilor active (contabilizate)")
A("| Rețetă | Familie canonică | Rev | Strat / modul | Stare | Fișiere (sha256 după) | Aplicabilitate | Rollback |")
A("|---|---|---|---|---|---|---|---|")
for r in act:
    f="; ".join(f"`{x['cale']}` {x['sha256_dupa'][:16]}" for x in r["fisiere"][:3]) + (f" (+{len(r['fisiere'])-3})" if len(r["fisiere"])>3 else "")
    A(f"| **{r['id']}** — {esc(r['titlu'])} | {esc(r['canonic'])} | {r['rev']} | {esc(r['strat'])} / {esc(r['modul'])} | {esc(r['stare'])} | {esc(f)} | {esc(r['aplicabilitate'])} | {esc(r['rollback'])} |")
A("")
A("Sursa, dependențele, dovezile, ce înlocuiește fiecare rețetă și notele sunt complete în JSON (`retete[]`). Hash-urile complete ale celor 9 fișiere `if/` sunt acolo, din `payload/if.sha256`.")
A("")
A("## 4. Candidați și stand-by (nu sunt activi)")
A("| Rețetă | Familie canonică | Rev | Stare | Ce schimbă | Dovezi | Intrare |")
A("|---|---|---|---|---|---|---|")
for r in cand:
    f="; ".join(f"`{x['cale']}` → {x['sha256_dupa'][:16]}" for x in r["fisiere"][:2])
    A(f"| **{r['id']}** — {esc(r['titlu'])} | {esc(r['canonic'])} | {r['rev']} | {esc(r['stare'])} | {esc(f)} | {esc(r['dovezi'])} | {esc(r['note'])} |")
A("")
A("Baza upstream (`GG-CORE-HAO-RUNTIME-BASE` f3abab48) e înregistrată ca rețetă de bază. Nu e numărată ca patch GG.")
A("")
A("**R3 planificat (decizia Alex 07.12):** `GG-CORE-HAO-RUNTIME-BASE` **e0422273** (patcher eb2beab7), redefinit de Alex 07.12 11:38 (E1-3): imaginea libhao = e0422273 + reparațiile GG încă necesare + candidații calificați (`GG-R3-UPSTREAM/R3-sursa/SERIES`); identitatea 0c8c395f, `hao`, stub-urile, `if/` și modulele hardware active rămân; K1e, WSG r2, U, X97 doar după calificare punctuală; G5 separat. Studiul: `GG-R3-UPSTREAM/GG-I07-UPSTREAM-RECONCILE-R2-Studiu.md`. Stare: compilat privat 07.12 14:07 (PASS 25/0; core f0b0fdbf, full d8a7b8c5); proba A-SEC privată MODA-R3T PASS 20/0 și calificarea AGGSPI-R3 PASS 12/0 (ramura negativă exersată) pe core și full; NSURL-R2e PASS 14/0 și PYSPAWN-R2t PASS 15/0 pe full ⇒ imaginea instalată = full d8a7b8c5; Dock R3-Dock PASS 14/0 (revizia 26B131-3 = 9560842e); K1e și WSG r2 intră; U și X97 fără verificare de necesitate pe noua bază → R4; G5 separat (Cryptex); tranzacția GG-SNAPSHOT-R3 (9854443c): preflight PASS 07.12 15:25 (958 cache-uri AOT v8 de retras), aplicarea așteaptă aprobarea lui Alex; nimic instalat. Nu e numărat ca patch GG.")
A("")
A("## 5. Retrase / înlocuite (istoric, necontabilizate)")
A("| Ce | Stare | Urmă |"); A("|---|---|---|")
for x in RETRASE: A(f"| {esc(x[0])} | {esc(x[1])} | {esc(x[2])} |")
A("")
A("## 6. Excluse din contabilizare (originale, generate, teste)")
A("| Ce | Motiv |"); A("|---|---|")
for x in EXCLUSE: A(f"| {esc(x[0])} | {esc(x[1])} |")
A("")
A("## 7. Reconcilierea celor 31 de rețete Build E cu 90FEAB55")
A("Sursa: `~/Desktop/Golden/GoldenGate-BuildE-R0/R5-Foundation-20261202-170248-47471/Recipe-plan.json` (sha256 1b827728…). „Fundație E0” = aplicat la asamblare. Dovada e indirectă (E pornește), fiindcă nu există un manifest pe rețetă la boot.")
A("| # | Rețetă | Scop | Dispoziția R5 | Acum (90FEAB55) |"); A("|---|---|---|---|---|")
for x in BUILD_E_31: A(f"| {x[0]} | `{x[1]}` | {x[3]} | {x[4]} | {esc(x[5])} |")
A("")
A("## 8. Cum se înregistrează de acum o intervenție (regula de lucru)")
A("1. **Problema** primește un `GG-ISS-NNN` înainte de prima probă: simptom, cauză cu statut (DOVEDIT/IPOTEZĂ), dovezi.")
A("2. **Reparația** primește `GG-<STRAT>-<NUME> rN`: strat (nucleu HAO comun sau modul hardware), fișiere cu sha256 înainte/după, sursă, dependențe, dovezi, aplicabilitate (model + hardware detectat + build), rollback, ce înlocuiește.")
A("3. **Stări permise:** STUDIU → CANDIDAT (PASS privat) → ACTIV (în snapshotul de pornire) → ÎNLOCUIT / RETRAS. Doar ACTIV se contabilizează.")
A("4. **Instalarea** se face doar prin GG-I07 (preflight unic, apply scurt, snapshot nou, rollback la snapshotul de referință), iar rețeta se descrie în formatul GG-I01. Nu există un motor paralel.")
A("5. Software-ul Build E se adaptează **exclusiv în HAO** (`/usr/lib/hao`, `/usr/libexec/hao`, definiții HAO). EFI e separat și rămâne la proprietar. OCLP, PSP și macOS original nu se ating.")
A("6. La fiecare snapshot nou se actualizează `stare_fizica` din JSON, cu sursa citită (raportul apply). Rețetele care ies devin ÎNLOCUIT, cu snapshotul în care rămân recuperabile.")
A("7. **Reparații sistemice, nu punctuale** (Alex, 06.12 23:08): după fiecare problemă rezolvată punctual se studiază și se consemnează versiunea sistemică (aceeași cauză în alte procese sau rute), iar reparația se face la nivelul care închide toată familia. Exemplu: GG-ISS-024 → garda Metal r4 pentru tot sistemul.")
A("")
A("## 9. Ce lipsește ca registrul să fie complet (de colectat doar prin citire, fără să întrerupem reparațiile)")
A("- SHA-256 complet pentru `libmetal-framebuffer.dylib` și `libhao_swift_compat.dylib`. (install.json 668d17cd, stub-identities 0381ea87, trusted-cdhashes 35c64c46, ingress 97dc51c7 sunt în GG-R3-reconciliere.json.)")
A("- Lowererul instalat are 326.752 B, iar payload-ul K1 din proiect are 319,1 KB: de reconciliat. Sursele native-metal-framebuffer lipsesc (MISSING-EVIDENCE).")
A("- Definițiile de pe Data: în 3E52E2F0 activ e `26B131-3.haodefs` (9560842e); `hao --defs-check` cu libhao R3 instalat se verifică în GG-SNAPSHOT-R3-Dupa.")
A("- Proveniența `KeplerHeapCompat` și `libMTL3802DriverCompat` (le presupun din PSP; neconfirmat).")
A("- Valorile PCI/board-id ale profilului, citite de pe țintă (acum sunt cele publice ale modelului).")
A("- Rețetele Build E #7, #8, #12, #30, #31: dacă efectul lor există pe 90FEAB55.")
A("")
A("## 10. Observații de arhitectură (propuneri, nu schimbări)")
A("- **Nucleul și modulele nu sunt încă separate fizic.** `libhao_identity.dylib` conține nucleul (identitate, MODA) și cod grafic (garda archive, activarea Kepler). La fel, `libGGKeplerFramebuffer` (K1e) conține și adaptarea Intel pentru Vremea. Pe alt Mac (de exemplu HD4000 fără Kepler) modulele nu s-ar putea selecta separat. Propunere: la următorul pachet HAO comun, codul grafic se mută în module încărcate condiționat după GPU-ul detectat, fără să schimbăm ce face acum.")
A("- Unitățile `if/` sunt date ABI legate de UUID: sunt hardware-independente și aparțin nucleului. Selecția lor depinde doar de build-ul macOS.")
A("- **Familia „contract GPU legacy” (propunere GG-LEGACY-GPU-CONTRACT, STUDIU, 06.12 23:58):** ISS-007, ISS-008, ISS-017, ISS-024, adaptorul R4 (descriptor 0x100/0x110) și ISS-025 sunt aceeași cauză: framework-uri macOS 27 (Metal, RenderBox, QuartzCore) cer driverelor GeForce/Intel 2019 un contract mai nou (metode, dimensiuni de structuri, arhive binare, sloturi virtuale). Azi se repară pe apel (gardă archive, adaptor descriptor, rampă VFX). Propunerea: un singur strat în HAO cu o tabelă de contract per driver (UUID) care declară ce lipsește și ce conversie/refuz curat se aplică, activat în toate procesele client GPU (HAO și, prin V3, native). ISS-025 intră doar dacă R5 arată că obiectul vine din ramura aleasă pentru driverul legacy.")
A("- Lansatorul Xcode stă pe Data, în afara HAO. Trebuie decis dacă e excepție documentată (mediu de dezvoltare) sau dacă se mută sub HAO.")
A("")
A("## 11. Corespondența cu registrul canonic (ChatGPT/GitHub)")
A(f"Sursa: `{CANON_SRC}` (ISSUES.json: 59 intrări; PATCHES.json: 23 familii logice). Inventarul local rămâne distinct: numărătorile nu se adună și nu se creează aici ID-uri canonice. Coloanele „Canonic” și „Familie canonică” din §2–§4 dau corespondența pe fiecare rând.")
A("")
A("Familii canonice fără rețetă locală proprie:")
A("| Familie canonică | Titlu | Stare canonică | Echivalent local |"); A("|---|---|---|---|")
for x in CANON_ONLY: A(f"| {x[0]} | {esc(x[1])} | {x[2]} | {esc(x[3])} |")
A("")
A("Diferență de atribuire de lămurit: lowererul `libmetal-framebuffer.dylib` (50d01dad) e la Intel Ivy Bridge în registrul canonic (GG-PATCH-GPU-IVY-FB-001), iar local era trecut la Kepler. Acum e marcat local „DE RECONCILIAT” (GG-GFX-FB-LOWERER).")
open(os.path.join(OUT,"GG-PATCH-REGISTRY-R1.md"),"w").write("\n".join(L)+"\n")

P=PROFILE; L=[]; A=L.append
A("# Profil hardware GG-APPLE-MacBookPro9,1 · R1 (06.12.2026)")
A("")
A(P["selectie"]["regula"]); A("")
A(f"**Chei:** hw.model `{P['selectie']['chei_model']['hw.model']}`, board-id `{P['selectie']['chei_model']['board-id']}`, {P['selectie']['chei_model']['an']}. {P['selectie']['verificare']}")
A(f"**Corespondență canonică:** `{PROFILE_CANON['id_canonic']}` ({PROFILE_CANON['fisier_canonic']}, {CANON_SRC}).")
A(""); A("## Baza software (starea fizică)")
for k,v in P["baza_software"].items(): A(f"- **{k}:** {v}")
A(""); A("## Nucleul HAO comun (independent de hardware)"); A(P["nucleu_hao_comun"]["descriere"])
for c in P["nucleu_hao_comun"]["componente"]: A(f"- {c}")
A(""); A("## Module hardware")
A("| Modul | Familie canonică | Dispozitiv | Detecție | Stare | Rețete | Note |"); A("|---|---|---|---|---|---|---|")
for m in P["module_hardware"]: A(f"| `{m['modul']}` | {esc(PROFILE_CANON['module_canon'].get(m['modul'],'—'))} | {esc(m['dispozitiv'])} | {esc(m['detectie'])} | {esc(m['stare'])} | {esc(', '.join(m['retete']) or '—')} | {esc(m['note'])} |")
A(""); A("## Hackintosh"); A(P["hackintosh"])
open(os.path.join(OUT,"GG-HW-PROFILE-APPLE-MacBookPro9,1-R1.md"),"w").write("\n".join(L)+"\n")
print(len(act), len(cand), len(issues))

import manifest
manifest.build(OUT, recipes)

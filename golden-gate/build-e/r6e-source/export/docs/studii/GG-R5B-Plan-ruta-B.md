# GG-R5B — ruta B: adaptorul G5 în cache-ul Cryptex (în locul ADAPTER-R1 BAC8CC00)

Stare: ÎN LUCRU (08.12 ~17:25). Decizia lui Alex (08.12 17:20): rollback-ul fazei 2, apoi ruta B. MacBook-ul rămâne liber cât se construiește.

## De ce ruta B (dovezi)
- GG-ISS-050: rootul G5 pe disc rulează LÂNGĂ adaptorul din cache → providerul din cache e refuzat → Kepler nu se armează (iconițe/widgeturi goale, Vremea cade). Checkup 17:07.
- Safari 17:17:02: RenderBox → `-[_MTLBinaryArchive initWithOptions:]` original → sliceIDForDevice → abort, cu rootul pe disc. RenderBox își ia dispozitivul prin cele 24 de sloturi de patch din cache → adaptorul din cache. Doar adaptorul din cache e pe drumul nativ.
- Cu G5 în cache există O SINGURĂ instanță (path /usr/lib/hao/libGGMetalABI.dylib, UUID D7513343): identitatea r5c → gg_cache_uuid = varianta 2 → gg_cache_admit → prepare (gardă) → gg_graphics_ready → gg_kepler_admit (exact ca în faza 1 cu BAC8CC00). Procesele native: slot → gg_native_default_device → gg_demand → prepare G5 → garda înainte de RenderBox.

## Lanțul istoric (03.12) — Result.json copiate în Golden/GG-R5B/istoric-r7/
1. R7R4 (GG-E-R7R4-LOCAL-CACHE-BUILD-20261203-194509-66656): producer cc58e60b (upstream dde50c38 + delta locală run_metadata.py/objc_emit.py), host tools locale (objc-writer, swift-conformance-writer), Xcode 26.6 / SDK 26.5, python3.14 (/opt/local).
   `make --system /Volumes/GoldenGate-E-R6 --os /Volumes/FizzB26B131.arm64eSystemCryptex --app /Volumes/AppCryptex --data '/Volumes/GoldenGate-E-R6 - Data' --features feature.json --no-swift-catalog --no-prebuilt-loaders --work … --output … --keep-work --developer-build`
   feature.json: providers {gg-metal-abi: /usr/lib/hao/libGGMetalABI.dylib}, sources → adaptorul (529818a7).
   Intrări Apple: GoldenGate-BuildE-R0/R4-Foundation-20261202-163619-46466/cryptex-cache/in/b9ec002b5e7ead9aab4e8b0b/os.dmg (2f4acd99…, 14.295.236.608 B) + app.dmg (c5a2fca9…).
   A eșuat la asamblare: assemble-cache.py:77 slot_file_offset (bazine de nume goale).
2. R7R4R1: a refolosit etapele (prepare, structural, metadata, global, patch, lookup), a normalizat recipe-ul global (a omis doar bazinele de nume goale, nefolosite) → assembly → conformance → final → family (dyld_shared_cache_x86_64 + .01–.08, 3946 imagini, cache UUID 8b9def43), readback: 24 sloturi patch, adapter_uuid bac8cc00.
3. R7R5: poarta catalogului Swift rc=1 (acceptată: optional_no_new_regression), swift_refs rc=0, diferențial nativ 3945 imagini fără diferențe, reconciliere HAO (IF/definiții/AOT neafectate).
4. R7R5R1: os.dmg nou: imagine brută, newfs_apfs -v FizzB26B131.arm64eSystemCryptex, ditto usr + System din Cryptex-ul Apple, cache-ul înlocuit, compactare (al doilea os.dmg + ditto), apfs_prepare_cryptex (sigilare) → os.dmg f6812d1a (14.772.338.688 B).
5. R7R6: Preboot 6EE3990C…/cryptex1/current/os.dmg + os.clone.dmg ← perechea; chitanța 73a3b1a9.

## De făcut
- [ ] Driver GG-R5B-Construire.command (iMac): clonă locală a producătorului, feature.json → G5 ef4b6ba1, intrări fără discul E (copie read-only a ce citește --system/--data), etapele R7R4 + normalizarea R7R4R1, readback (o singură imagine adaptor, UUID D7513343, 24 sloturi).
- [ ] Ce citește make din --system și --data (FilesystemViews) → comanda de copiere a intrărilor (disc la iMac 20–30 min).
- [ ] Împachetare os.dmg (R7R5R1) + diferențial față de f6812d1a: doar fișierele cache-ului diferă.
- [ ] GG-R5B-Instalare.command: pereche nouă în Preboot, cu rollback la f6812d1a (copia GG-E-R7R5R1-CRYPTEX-RESUME…/cryptex-stage/os.dmg), fără snapshot nou necesar (Cryptex-ul nu e în snapshot).

## Stare 08.12 ~18:05
- Construirea rulează pe iMac: rapoarte/Construire-20261208-174920.txt (pornită 17:49). Intrările de pe MacBook (26B131, dyld 2fc4e0d5) au fost confirmate, iar uneltele gazdă R7R4 refolosite.
- Instalarea e pregătită și pusă pe iMac, nerulată: `GG-R5B-Instalare.command` 9889023d. Se rulează cu MacBook-ul oprit și discul E la iMac, după GG_R5B_CONSTRUIRE=PASS.
  1. Cryptex: `tools/gg_r5b_cryptex.py` a902c4b1 schimbă doar os.dmg și os.clone.dmg. Revine automat la f6812d1a la orice eroare (rc 2 = neatins sau restaurat, rc 3 = nu porni).
  2. Șterge snapshotul 9C25E00B, numai dacă selectat pentru pornire e 224990E0.
  3. K1f-ds4: `GG-SNAPSHOT-R5F3r2.command` c1fb2b14 face preflight, apoi apply cu TOKEN. Referința e 224990E0, rulează doar modulul K și cere ca rootul G5 să lipsească.
  - Revenire: `--revenire-cryptex` pentru Cryptex; pentru K1f-ds4, R5F3r2 `--rollback --approve RTOKEN`.
- Acceptarea după pornire: `GG-R5B-Acceptare.command` 6c393af7, cu o singură parolă SSH.
  - Verifică snapshotul, K1f-ds4, lipsa rootului, UUID-ul cache-ului montat și proba G5.
  - Pune lui Alex 3 întrebări: Safari, iconițe, harta Vremii.
  - Verifică lsof, crash-urile, PREPARED și gărzile.
  - Rulează Xcode R6 a913cb5e: --plan, iar numai la PASS --apply.
- În reconstruirea următoare a cache-ului: GLPIN (G5+GLPIN + r5d; FaceTime → Cmd+Q cu 0 rapoarte cmio, obligatoriu) și NVIDIA GG-METAL-ABI-NATIVE-EXPORTS (ISS-042, Alex 18:02), dacă Alex alege așa.
- ISS-037, garda NTFS (GG-FSKIT-R2/NTFS-GUARD-R3, GG-NTFS-GUARD-R3.command 29aba4b2): doar pe Data, independentă de R5B, fără snapshot. Se rulează separat, după GG_R5B_ACCEPTARE. Nu intră în comenzile R5B (gg-ntfsd nu e atins de firul R5).
- Coada reconstruirii următoare a adaptorului/cache-ului (după acceptarea R5B):
  - GLPIN (G5+GLPIN + r5d); CALIFICAT 08.12 18:23 (GLPIN-R2-20261208-182149 PASS, local iMac 28/28):
    adaptor GG-GLPIN-R1/build/libGGMetalABI-G5-GLPIN.dylib 63db738d…3ed3, UUID ECA7A4A4 (exporturi/dependențe/__interpose identice cu ef4b6ba1);
    identitate GG-G5-R1/r5/build/libhao_identity-r5d.dylib 0bdcef18…f8bb, UUID F14351F5 (admite D7513343 și ECA7A4A4; modulul I în tranzacția HAO, 37017ef0 → 0bdcef18);
    NU intră în R5B (ar cere familie nouă + reîmpachetare + r5d în tranzacție, ~40 min); doar ruta B, niciodată root pe disc.
    Acceptanță: GG-GLPIN-R1-Predare-R5.md (secțiunea 18:20).
  - NATIVE-EXPORTS (ISS-042, decis de Alex 18:04);
  - candidat GG-KEPLER-NATIVE-ADMIT r1 (ISS-023 SecurityAgent: gg_hao_kepler_arm chemată din gg_demand după prepare(); studiu GG-SECAGENT-R1, așteaptă citirea lui Alex și calificarea privată).
  - Toate trei ating adaptorul, deci se construiesc o singură dată, împreună.
- Coada tranșei de sistem următoare (nu e cache; în afara R5B): GG-ISS-046 Spotlight.
  - Componenta 1, GG-HAO-X86-OBJC-GAP r0 (/usr/lib/hao/libGGX86ObjCGap.dylib). Calea de încărcare așteaptă alegerea lui Alex în firul Spotlight. Dacă se alege LC_LOAD_DYLIB în daemonii Apple, asta înseamnă modificarea unor binare Apple și trebuie aprobată explicit.
  - Componenta 2, GG-LAUNCHD-ASONLY-OFF r0 (launchctl disable hybridsearchd), pe Data.
- NATIVE-EXPORTS predat 18:08 (GG-ISS042-R1/GG-ISS042-R1-Predare-R5.md, tools/gg_iss042_exports.py):
  - Etapa vine după swift_conformance.regenerate și rescrie doar trie-ul Metal (aceeași mărime, 46.648 B).
  - readback întoarce allowed_ranges; de integrat în gg_r5b_readback la reconstruirea GLPIN.
  - MTLCopyAllDevicesWithObserver intră numai cu învelișul GLPIN (adapter-GLPIN-la-ISS042.diff).

## 08.12 18:28 — împachetarea a doua: FAIL la citirea înapoi (unealta, nu imaginea)
- Construire-20261208-181652 (reluare): os.dmg construit și sigilat, citirea înapoi: 8168 intrări comparate identice, 2 „diferențe”:
  dyld_shared_cache_x86_64.07 și .08 „doar în imaginea nouă”. Cauza: familia construită are .01–.08 (ca familia instalată
  R7R4R1, perechea f6812d1a), baza Apple .01–.06; readback() trata un fișier al familiei absent din bază ca străin.
- Reparat: gg_r5b_pack.py 15fde3a9 → a44a9219 (subcache-urile noi: mod/proprietar = cache-ul principal al bazei, ca fold.replace_cache;
  octet cu octet = familia; fișierele vechi ale familiei bazei care nu mai sunt în familie pot lipsi). Test sintetic 8/8 PASS.
  Construire a3853185 (pin nou). Familia run-20261208-174920 refolosită (readback PASS, neschimbată).
- Instalare-20261208-183506: STOP la pasul 0 (construirea nu e PASS), nimic atins.
- Comanda dată lui Alex 18:40: Construire --reia && Instalare (instalarea pornește doar la PASS).

## 08.12 18:54–19:13 — INSTALAT (GG_R5B_INSTALARE=PASS_CU_REZERVA: 9C25E00B-neșters)
- Construire-20261208-184102: GG_R5B_CONSTRUIRE=PASS os.dmg=1c47f2ca48e186f8728a8e9a32b38f24411748b9754dec8a392037c4d08ecb83 (14772338688 B), 13 min.
- Instalare-20261208-185451: Cryptex PASS (Preboot 6EE3990C…/cryptex1/current, citit înapoi); 9C25E00B refuzat de diskutil
  (-69460: volumul nu e cel pornit); R5F3r2 preflight PASS 19:10 (TOKEN 636aeb2d5f, RTOKEN b0c766e79d), apply PASS 19:13:
  snapshot nou 473967BD-BDA4-4371-87A2-6AD346A704DA; K1f-ds4 + Spotlight (restricted pus la loc pe ambii daemoni).
- GG-R5B-Acceptare f61088e8 → 4bbb46ef: pas 8 nou = ștergerea 9C25E00B pe MacBook pornit (sudo o dată, doar dacă a pornit
  din 473967BD; volumul rezolvat după UUID 588E99C8 și verificat; lanțul + snapshotul nou verificate după).
- Revenire: Cryptex → GG-R5B-Instalare.command --revenire-cryptex; K1f-ds4 + Spotlight → GG-SNAPSHOT-R5F3r2 --rollback --approve b0c766e79d.
- Registrul și profilul actualizate (ISS-024/033/046/050, G5, CPUGUARD, rec nou GG-HAO-X86-OBJC-GAP; SNAP = 473967BD).

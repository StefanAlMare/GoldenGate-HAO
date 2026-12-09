# GG-SECAGENT-R1 · Studiu GG-ISS-023 (SecurityAgent: erori de compilare Metal)

08.12.2026, doar citire. Nimic construit, nimic instalat. macOS, OCLP, PSP, EFI, Cryptex și HAO neatinse.

## 1. Ce e dovedit (din dovezile existente, pe iMac)

| Dovadă | Sursa |
|---|---|
| În pornirea de azi 03:39, SecurityAgent (pid 405 la login, pid 4528 la 04:02) a trimis **51** cereri `MTLBuildFunctions - pipeline` și a primit **0** `Compilation SUCCESS`. Toate cu „upgrade pass forced to use air version 2.0”. În aceeași pornire, loginwindow 24/25 reușite, WindowServer 9/9, aplicațiile terțe reușite. | Golden/GG-OCCPLIST-R1/rapoarte/OCCPLIST-R2-20261208-041714/rap/b_mtl_tot.txt, b_tipuri.txt, a_pe_aplicatie.txt (SecurityAgent lipsește din lista reușitelor) |
| În SecurityAgent rulează adaptorul comun din cache: `GG_E_R4_ABI PREPARED`, `RENDER_LEGACY_ENTER caller=GeForceMTLDriver`, `RENDER_CONVERTED … native=0x110 legacy=0x100`, `COLOR_CONVERTED`. Deci randează pe GT 650M, iar descriptorul e convertit corect. | OCCPLIST-R1-20261208-040659/rap/g_hao.txt; GG-R5/rapoarte/checkup-20261208-170703/mb/tmp/gg-ck-log1 |
| În SecurityAgent **nu există** `GG_KEPLER_ARM` / `GG_E_KEPLER ADMISSION` (05.12: „SecurityAgent nu apare în admiterile Kepler”, 16 și apoi 30 de „Compiler failed to build request” + 16 „renderbox precondition failure”). | GG-METAL-KEPLER-R1/GG-E-Handover-ChatGPT-K1-20261205.md §6; GG-ICON-PERSISTENCE-R1-Bon.md ipoteza E |
| Armarea Kepler există **doar** în libhao_identity (`gg_kepler_activation.h`, apelată din `gg_graphics_admit` după admiterea convertorului). Procesele native nu încarcă libhao. | GG-METAL-KEPLER-R1-Candidat/source/gg_kepler_activation.h, native_bundle_identity.gg.c:52–96; registrul GG-ISS-042 |
| Fără lowerer, driverul NVIDIA respinge shaderele RenderBox: `CompilerError Code=2 "Unhandled metadata type: air.render_target"` (oracolul K1: 0/4 fără Kepler, 4/4 cu Kepler). | GG-E-Handover-ChatGPT-K1-20261205.md §4 |
| Crash-urile SecurityAgent din 03.12 (9 .ips, înainte de K1 și înainte de adaptorul R4) sunt alt defect, deja acoperit: excepție aruncată din GeForceMTLDriver în `createVertexStageAndLinkPipeline…` (familia GG-ISS-042, descriptor 0x100/0x110). Azi nu mai apar. | Golden/GoldenGate-E-FirstBoot-Offline-20261203-152902-63564/report/native-reports/…/SecurityAgent-2026-12-03-05*.ips |

## 2. Cauza (DOVEDITĂ de GG-SECAGENT-R1-Citire, 08.12 18:10)

SecurityAgent este un proces **nativ** x86_64 (nu trece prin HAO). Adaptorul comun ajunge în el prin sloturile Metal din cache, deci descriptorul e convertit, dar **armarea Kepler nu ajunge**: ea stă doar în identitatea HAO. Shaderele RenderBox ale dialogului de autentificare cer pe GT 650M funcții cu `air.render_target`, pe care driverul GeForce nu le înțelege fără lowerer ⇒ „Compiler failed to build request” ⇒ „renderbox precondition failure”.

Nu e un defect al SecurityAgent și nici al compilatorului Apple. Este **același gol de activare** ca la GG-ISS-024 (garda de arhive, Safari) și GG-ISS-042 (adaptorul în procese native din afara cache-ului): un modul HAO pus doar pe drumul HAO, deși procesul afectat e nativ. Legătura cu Build E #17 `metal-compiler-compat` (HOLD_PSP_COLLISION) **nu e necesară**: reparația nu atinge compilatorul.

Efect vizibil probabil: elementele desenate de RenderBox în dialogurile de parolă (SecurityAgent) lipsesc sau sunt goale pe NVIDIA. De întrebat pe Alex dacă a observat ceva; nu e nevoie de un test separat.

## 3. Ce confirmă citirea GG-SECAGENT-R1-Citire (MacBook, doar citire)

- binarul SecurityAgent: arhitecturi și semnătură (nativ x86_64 sau universal ⇒ nu trece prin HAO);
- ultimele 12 ore: erorile SecurityAgent (normalizate), numărul de „Compiler failed”, „precondition failure”, `GG_KEPLER_ARM`, `PREPARED`, `air.render_target`;
- răspunsurile compilatorului pentru SecurityAgent (BEGIN/SUCCESS/erori);
- controlul pe proces: Kepler armat / „Compiler failed” (loginwindow = proces HAO martor).

Confirmat dacă: 0 `GG_KEPLER_ARM` și > 0 „Compiler failed” în SecurityAgent, iar procesele cu Kepler armat au 0 „Compiler failed”.

## 3b. Rezultatul citirii (SECAGENT-R1-20261208-181004, MacBook, doar citire)
- SecurityAgent: universal x86_64 + arm64e, platformă ⇒ rulează nativ, fără HAO (libhao 0 linii).
- 12 ore, 4 instanțe (câte una la fiecare login, ~30 s fiecare): 90 Compilation BEGIN, **0 SUCCESS**, 90 „Compiler failed to build request”, 90 „renderbox precondition failure”, 10 „image provider timed out”. **GG_KEPLER_ARM = 0**, PREPARED = 4 (adaptorul din cache rulează).
- După pornirea curentă (17:26): tot 16 eșecuri ⇒ defect permanent, nu legat de faza 2 R5.
- Control: procesele HAO au Kepler armat. **Safari: kepler = 0, 484 „Compiler failed”** ⇒ golul e al tuturor proceselor native, nu doar al SecurityAgent.
- Crash-uri SecurityAgent: doar cele 9 din 03.12 (familia ISS-042, nu mai apar).
- Efect: dialogul de login/parolă desenat de SecurityAgent rămâne fără elementele RenderBox pe NVIDIA; autentificarea funcționează.

## 4. Reparația sistemică propusă: GG-KEPLER-NATIVE-ADMIT r1 (STUDIU, neconstruită)

**Unde:** în adaptorul comun `libGGMetalABI` (stratul HAO, /usr/lib/hao, în cache), în poarta `gg_demand` din `native_demand.c`, care rulează în orice proces (HAO sau nativ) la prima cerere de dispozitiv Metal, **înainte** de enumerarea dispozitivelor (condiția dovedită de K1: Kepler trebuie înregistrat înainte de prima enumerare).

**Ce face:** după `prepare()` al adaptorului și înainte de `original()`, aceeași admitere ca în identitate: deschide `libGGKeplerFramebuffer.dylib` din directorul adaptorului (/usr/lib/hao), cu aceleași verificări de fișier (root, fără scriere pentru grup/alții), și cheamă `gg_hao_kepler_arm(dir)`. `GG_KEPLER_DISABLE` rămâne kill switch.

**De ce e sigur cu procesele HAO:** `gg_hao_kepler_arm` e deja idempotentă (CAS pe `ggArmState`; al doilea apel întoarce 0 fără să refacă nimic), iar `dlopen` pe aceeași cale dă aceeași imagine. Ordinea rămâne cea din identitate (convertor → gardă → Kepler → prima enumerare), deci nu repetă greșeala GG-ISS-050 (două instanțe / ordine schimbată).

**Ce acoperă:** toate procesele native care își iau dispozitivul prin sloturile din cache: SecurityAgent, Safari și serviciile de interfață native (QuickLookUIService, openAndSavePanelService, ViewBridgeAuxiliary etc.). Împreună cu GG-METAL-ABI-NATIVE-EXPORTS (GG-ISS-042) ar acoperi și aplicațiile terțe din afara cache-ului.

**Riscuri de calificat (lărgește activarea, lecția KGP Maps):**
1. `gg_hao_kepler_arm` preîncarcă driverul Intel (RTLD_GLOBAL) dacă lipsește și instalează TexGuard + BUFCOH în toate procesele armate. În procesele native asta e nou. De verificat că nu schimbă nimic pe HD4000 și nici în procesele care nu folosesc NVIDIA.
2. Procese native cu library validation strictă (de verificat că `/usr/lib/hao/libGGKeplerFramebuffer.dylib` se încarcă; WindowServer încarcă deja ingress-ul din /usr/lib/hao, deci ruta e plauzibilă).
3. Nu se atinge WindowServer în afara a ceea ce face deja ingress-ul.

**Calificare privată propusă (fără instalare):** program de test nativ x86_64 (fără HAO) care, înaintea primei enumerări, deschide o copie privată a libGGKeplerFramebuffer K1f-bc și cheamă `gg_hao_kepler_arm`, apoi rulează oracolul K1 (pipeline-uri cu `air.render_target`) pe GT 650M și HD4000: așteptat 0/4 fără armare, 4/4 cu armare pe NVIDIA, Intel neschimbat, plus idempotența (al doilea apel). Rulează numai după calificările în curs ale lui Alex.

**Integrare:** modifică adaptorul ⇒ cere reconstruirea cache-ului (Cryptex) ⇒ intră în **următoarea construire a adaptorului** (după ruta B R5 aflată acum în lucru, nu în ea), cu aprobarea explicită a lui Alex și lista exactă. Ruta B nu se oprește pentru asta.

## 5. Neschimbat / exclus
- Compilatorul Metal (MTLCompilerService, libIGIL, 3802), driverele PSP, OCLP, EFI, fișierele Apple ale SecurityAgent: neatinse și nepropuse.
- Build E #17 `metal-compiler-compat`: rămâne HOLD; nu e cauza.

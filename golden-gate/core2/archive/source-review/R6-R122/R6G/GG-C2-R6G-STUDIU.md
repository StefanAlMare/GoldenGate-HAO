# [CORE2] Studiu: S3 de pe MBP91 adus pe Core 2 (R6G) · 10.12.2026 14:25

Lecție din MBP91, folosită doar ca intrare citită. Nu copiez fișiere MBP în arborele CORE2. Familia de cache S3 este doar intrare, la fel cum R6E a fost intrarea pentru R6F.

## Ce conține S3 pe MBP (instalat 10.12 13:27, acceptat 23 PASS / 0 FAIL)
1. **Cache (Cryptex):**
   - GG-LEGACY-GL-TSD-GUARD r5 în libSystem.B, pentru cameră (MBP ISS-028/043, la noi ISS-048, aceeași cădere `_pthread_tsd_cleanup`);
   - GG-METAL-COMPILER-GUARD r1c pe MTLCompiler 32023/32024, pentru Vremea (MBP ISS-052, la noi ISS-050, aceeași familie: MTLCompilerService cade în GeForceAIRPlugin);
   - GG-LIVE-LIBSYSTEM r2: pe Golden, libsystem_kernel/platform/pthread se încarcă tot din afara cache-ului (GG-C2-62);
   - DIAG-QUIET r1;
   - adaptorul S3 F68F36C2.
2. **Identitatea HAO r5g** `dccce48d`: admite adaptorul S3. Pe Core 2 rulează acum r5e `208e1ed1`.
3. **libhao L1** `fbafeff5` = R3 + 06..21. Între ele, 17 ERRBOX-XI (familia searchpartyd/findmylocateagent, MBP ISS-053) și 18–21 (OBJC/DSC/dlsym).

## Compatibilitate cu Core 2 (verificat pe iMac, doar citire)
- **Etapa JSC-AVX (PATCH-028) pe familia S3:** `gg_jscavx check` dă „original” la ambele locuri și „semnături OK” (rc 0). Se aplică fără nicio schimbare.
- **Adaptorul S3 și identitatea r5g:** doar instrucțiuni SSE4.1 (pinsrb/pextrb/ptest/pcmpeqq, toate existente pe Q9300). Fără SSE4.2, POPCNT sau AVX, același tipar ca r5e, care rulează acum.
- **Armarea Kepler din adaptor (`gg_hao_kepler_arm`):** există deja în R6E, iar biblioteca noastră r3 f407c800 o exportă.
- **libhao L1 NU merge pe Core 2 așa cum e.** E compilat pe profilul Ivy: popcnt ×3, pcmpgtq ×47 (SSE4.2). libhao-ul nostru Penryn `feac00cb` are 0. Trebuie construit C2-L1: arborele Penryn (C2-05, `-march=penryn`) + patch-urile 08..21 ale L1, apoi scanarea `gg_c2_isa_boundary`.

## Planul R6G (artefacte proprii CORE2)
1. **C2-L1:** libhao Penryn + 08..21. Construcție și scanare ISA pe iMac, apoi calificare privată pe P5Q (fără instalare), după testele L1.
2. **R6G:** familia S3 (readback PASS) + etapa JSC-AVX, împachetare GG-R5B sigilată, verificată la citire. Plus fișierul de șiruri al jurnalului pentru cache-ul nou.
3. **Instalare din Tahoe, o tranzacție:**
   - identitate r5g + libhao C2-L1, cu snapshot nou și verificarea GG-C2-20;
   - Cryptex R6G;
   - revenire la R6F + r5e + libhao feac00cb.
4. **Verificare în Golden:** Vremea, Photo Booth, căderile de la pornire (MTLCompilerService, cmio, searchpartyd, findmylocateagent).

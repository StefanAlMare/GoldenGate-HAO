# MBP9,1 — predare surse R1 (11 decembrie 2026)

[English](README.md) · [Inventar verificat](INTAKE.json) · [Registru central](../SOURCE-CLOSURE.json)

**Arhivă:** `GG-MBP91-GITHUB-SURSE-R1.zip`, SHA-256 `d1af5bad0e5da831dbd96b60c310587a5c4d3ab47bb278eb57a976e4033e2fc5`. 122/122 checksum-uri și toate cele 120 de rânduri materiale din manifest verificate. Celelalte trei fișiere sunt README, manifest și lista checksum primite. Toate cele 120 de materiale au dispoziție explicită: 100 reprezentări publice (obiecte existente exacte, surse/metadate noi, delte și variante redactate reconciliate), 20 jurnale brute de disc păstrate privat. Inventarul local original nu se redistribuie.

| Categorie | Material reconciliat și limită |
|---|---|
| SRC-01 | Toate cele 68 de conținuturi framebuffer istorice există deja ca obiecte Git exacte; [metadatele step10](SRC-01-lowerer-candidati/step10-build.json) identifică 898cab41, nu binarul instalat 50d01dad. |
| SRC-03 | [Șablon launchd extras](SRC-03-ntfs/com.goldengate.ntfsd.plist) și [contract compilare](SRC-03-ntfs/compilare-gg-ntfsd.sh.txt); sursa deja publicată. Plist-ul citit efectiv și versiunea portului rămân distincte. |
| SRC-04 | Bonurile istorice Swift Build și Build C deja reprezentate; redactările căilor reconciliate; identitatea grupului APFS din Build C mascată mai strict în arborele curent. Proveniența instalată 78bee270, intrările integrale și bonurile Build C rămân deschise. |
| SRC-05 | [Wrapper Login ABI R4](SRC-05-cryptex-abi/GoldenGate-E-Login-ABI-R4.command.txt); nouă extrase din sursele încorporate verificate, patru publicate și cinci reutilizate. [Audit jurnal R7R6](SRC-05-cryptex-abi/R7R6-JOURNAL-AUDIT.json): 20/28 jurnale brute primite, 28 rc=0 consemnate, gate upstream rc=1, boot_ready=false. |
| SRC-07 | [Reproducere surse istorice RT4–RT4.4](installer-rt4/REPLAY.json): o bază + patru delte, cinci identități verificate. Variantele Snapshot excluse de expeditor pentru date personale încorporate. Nu constituie admitere installer universal/update. |
| SRC-08 | Scriptul istoric WeatherKit este deja public; copia primită diferă doar prin UUID-ul runtime binar mascat. Nu este generatorul original. |

## Contract compilare/linkare recuperat — Login ABI R4

Funcția istorică `build_route` scrie nouă surse proprii încorporate, verifică converterul/profilul, generează profilul WindowServer din UUID-ul binarului local descoperit și folosește xcrun clang/SDK cu `-arch x86_64 -mmacosx-version-min=13.0 -O2 -Wall -Wextra -Werror`. [Stub-ul](SRC-05-cryptex-abi/Login-ABI-R4-surse/skylight_stub.c) este exact `void SLXServer(void){}`. Construiește dylib link-only cu install name original SkyLight, semnează ad hoc și folosește exclusiv pentru linkare. Nu instalează stub-ul. Wrapper-ul leagă converterul ABI cu `-lobjc`; ingress cu `gate4.c`, `trampoline.s`, stub-ul link-only, converterul ABI, `-Wl,-not_for_dyld_shared_cache`, Metal și Foundation. Sursa și build scriptul ingress cache/scheduler ulterior există deja; vezi corespondențele inventarului. Contractul comun integral și bonurile originale nu sunt astfel demonstrate.

## Reconstituie textul surselor istorice RT4

```sh
python3 golden-gate/source-closure/recovery-20261211-mbp91-r1/installer-rt4/replay_rt4.py "$HOME/GG-RT4-source-replay"
```

Reconstruiește exclusiv fișiere text; verifică fiecare digest și păstrează baza comună o singură dată. Sursele istorice au placeholder-e și gărzi specifice buildului, nu criterii de eligibilitate viitoare. Nu le executa asupra unui sistem real. Fără compilare macOS sau probă fizică nouă.

**Predare ulterioară:** [Audit R1 extins](../recovery-20261211-mbp91-r1-delta/README.ro.md) identifică 78bee270 drept prefix digest binar și verifică cele cinci surse istorice lowerer. Lista anterioară de recuperare este istorică.

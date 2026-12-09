# R6E — arhivă de surse și verificare

[English](README.md) · [Checkpoint fizic](../CHECKPOINT-20261209-R6E.ro.md) · [Afirmații și dovezi](EVIDENCE.ro.md) · [Cercetare](RESEARCH.ro.md) · [Ghid de reconstruire](BUILD.ro.md)

**MacBookPro9,1 · 26B131 · checkpoint 9 decembrie 2026, 16:52 EET.** Predarea integrală de fișiere text `GG-HANDOVER-MBP91-R1-github.zip` este conservată prin fișiere individuale navigabile. Arhivă de cercetare și surse, **nu installer sau pachet gata de aplicare**.

## Integritate și proveniență

- SHA-256 ZIP primit: `7d5d3eacbb1c797f24319f34d475cb191abd4a559bdbe0ef67eabfb97a680871`; 1.581.951 octeți; 333 fișiere. Verificate independent toate cele 332 intrări din manifest și 237 rânduri de proveniență.
- Toate cele 333 fișiere primite sunt reprezentate în [export](export/). Lista originală este păstrată ca [SHA256SUMS.received](export/SHA256SUMS.received). În 35 de fișiere s-au mascat suplimentar nume private de gazde; [SHA256SUMS](export/SHA256SUMS) acoperă cele 333 fișiere rezultate. [Inventarul publicării](PUBLICATION-INTEGRITY.json) consemnează amprentele primite și publicate, dimensiunile și obiectele Git pentru toate cele 334 fișiere ale exportului, inclusiv lista nouă.
- Toate cele 56 scripturi shell și 29 fișiere Python au trecut verificările de sintaxă. Niciun script operațional istoric nu a fost executat. Bonurile și README-urile istorice își păstrează limba originală și afirmațiile depășite, ca dovezi.
- [Verificare independentă offline a patch-urilor sursă](SOURCE-PATCH-VERIFICATION.txt): arhiva HAO și arborele R3 verificate; R3+06 aplicat curat; candidatul 07 și ramura AirDrop reproduc manifestele pe fișiere; digesturile arborilor USDZ și r7 corespund prefixelor raportate. Fără afirmație de compilare macOS ori test fizic independent.

## Materiale disponibile

| Zonă | Surse și bonuri |
|---|---|
| Starea instalată raportată | [Inventar reconciliat](INSTALLED-STATE.json), [handover original](export/docs/GG-MBP91-Handover-ChatGPT-20261209-R1.md) |
| Fundația HAO originală | [Upstream și exportul R3](../r3-source/README.ro.md), [seria](export/libhao/serie-R3/SERIES) |
| Delta runtime instalată | [06-GENRES-BARE](export/libhao/instalat/06-GENRES-BARE-r1.patch), [manifest sursă reconstruit](R6E-RUNTIME-SOURCE.manifest) |
| Grafică și provider | [Adaptor instalat](export/adapter/R6C-instalat/), [unelte cache R6E](export/tools/r6/), [bonuri construire/instalare](export/reports/r6/) |
| Spotlight | [Sursă](export/adapter/objc-gap/gg_x86_objc_gap.c), [studiu](export/docs/studii/GG-HAO-X86-OBJC-GAP-Predare-R5.md), [scripturi](export/scripts/spotlight/) |
| Xcode și NTFS | [Unelte Xcode](export/tools/xcode/), [bonuri Xcode](export/reports/xcode/), [sursă și gardă NTFS](export/data/ntfs-guard-r3/) |
| Candidat cameră | [Sursa S2](export/adapter/S2-calificat/), [calificare](export/reports/etapa2/) |
| Cercetare neinstalată | [AirDrop](export/libhao/ramura-airdrop/), [USDZ 08–14](export/libhao/ramura-usdz/), [bonuri USDZ](export/reports/usdz/), [variante retrase](export/libhao/retrase/) |
| Istoric tehnic | [Studii](export/docs/studii/), [teste](export/tests/), [scripturi istorice](export/scripts/), [registru/profil executor original](export/registry/) |

## Reutilizare și lipsuri

Folosește verificarea surselor și [ghidul](BUILD.ro.md) într-un checkout izolat. Manifestul primit `registry/GG-MANIFEST-MBP91-R1.json` descrie încă snapshotul vechi R1; este păstrat ca dovadă istorică, nu manifestul instalat actual. Folosește inventarul reconciliat și bonurile. Numărătoarea locală de 55 probleme/24 intervenții nu este numărătoarea familiilor logice canonice.

Sursa completă a framebufferului activ K1f-ds4 (DSGUARD/CPUGUARD), proveniența exactă a compilării lowererului, delta identității r5f, producerul R7R4 și intrările, generatorul definițiilor, arborele Swift Build și restanțele din [inventarul completării surselor](../../source-closure/README.ro.md) nu sunt integral furnizate. Exporturile anterioare și sursele upstream exacte rămân disponibile. Nu declarăm reconstruirea octet cu octet a tuturor binarelor instalate. S2, USDZ și ERRBOX nu sunt reparații instalate.

Software-ul Apple original, imaginile donatoare, EFI personal, jurnalele mari private și binarele proprietare sunt excluse; nu distribuim credențiale. Licențele și notificările rămân specifice componentelor. Scripturile istorice conțin identități de tranzacție și valori locale înlocuite: nu le executa neschimbate pe un disc real. [Licențe și distribuire](../../LEGAL.ro.md).

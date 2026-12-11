# MBP9,1 — etapele istorice 2–4, corespondențe integrale de sursă

[English](README.md) · [Predare și bonuri](INTAKE.json) · [Etapa A](../INDEX.md)

Arhivele originale Step 2–4 au fost recuperate din arhiva Tahoe. CRC-urile tuturor celor 55 de membri au fost verificate. Cele zece fișiere finale de integrare există byte cu byte în [commitul istoric 0b3d86ab](https://github.com/StefanAlMare/GoldenGate-HAO/commit/0b3d86aba06b3c0d85fc9436f4395194664e75fe), al cărui părinte este revizia HAO originală 6bd75aab112d1078acd8e75180eb510672461365. Nu se copiază peste arborele upstream actual. Variantele intermediare JSON ale țintei Step 2 și Step 3, precum și constructorul Step 4 original sunt acum arhivate aici, exact cum au fost primite. Se păstrează licențele HAO MIT și OCLP BSD-4-Clause (vezi [LICENSE](../../../LICENSE), [NOTICE](../../../NOTICE.md) și [notificarea istorică OCLP](https://github.com/StefanAlMare/GoldenGate-HAO/blob/0b3d86aba06b3c0d85fc9436f4395194664e75fe/tools/oclp-hardware/LICENSE.txt)). Nu redistribuim EFI/configurația generată, binare Apple, inventare private brute și loguri.

## Verificarea/reproducerea arborelui de surse dintr-un checkout curat

Pe Mac, cu Git și Python 3, din rădăcina repository-ului GoldenGate-HAO actual:

```sh
python3 golden-gate/etape-a/steps-2-4-recovered/verify.py
```

Utilitarul citește obiectele Git istorice și cele trei fișiere recuperate, verifică amprentele și parsează JSON-urile țintei și constructorul Python, fără a-l executa. Dacă acel commit nu este disponibil local, descarcă revizia exactă din același repository: `git fetch origin 0b3d86aba06b3c0d85fc9436f4395194664e75fe`. Este o verificare de integritate a sursei, nu test de compilare sau boot.

Pentru investigarea constructorului hardware original Step 3, creează un worktree istoric izolat (nu suprapune fișierele peste checkout-ul actual):

```sh
git worktree add --detach /tmp/gg-mbp91-historical 0b3d86aba06b3c0d85fc9436f4395194664e75fe
cd /tmp/gg-mbp91-historical
python3.14 -I tools/oclp-hardware/make --help
python3.14 -I pipeline/patches.py check
```

Bonul original de construire hardware folosea `tools/oclp-hardware/make build --profile tools/oclp-hardware/profiles/mbp91.json --psp-root ... --psp-archive ... --rsr-repair ... --out ...`. Furnizează propriile intrări OCLP/PSP verificate, nemodificate și conform licențelor originale. Arhiva PSP era Universal-Binaries-2.0.5.dmg. Referința OCLP este fd83bda09bdebc6d128287f5c599b5e0d679b8de; bonul Step 4 identifică Python 3.12.14 x86_64 și OpenCore 1.0.5. Constructorul Step 4 original documentează reconstrucția surselor fixate, wheel lock, selecția hardware și construcția EFI. Acesta așteaptă checkout-ul/artefactele anterioare Step 3 și nu este admis pentru execuție directă pe release-ul sau ținta actuală. Istoric: planificator Step 2 blocat, artefact hardware Step 3 construit, EFI de bază Step 4 trecut ocvalidate; aceste etape nu demonstrează imagine completă sau boot fizic.

Rămân deschise reconstrucția independentă a artefactului hardware/EFI și contractul complet al intrărilor locale generate Step 3. Fără instalare EFI automată. Nu copia EFI istoric pe hardware.

## Checkout recuperat și delta exactă de integrare

[Audit checkout](CHECKOUT-AUDIT.json) verifică digestul indexului Git arhivat și toate cele 2.104 intrări stage-0 (cale/mod/blob) față de HAO original `6bd75aab`. Toate căile urmărite sunt prezente. Trei fișiere urmărite diferă ca dimensiune; au fost identificați opt candidați sursă suplimentari în afara metadatelor Git, înregistrărilor locale și store-ului generat. Conținutul a zece candidați concordă exact cu integrarea istorică `0b3d86a`. Candidatul rămas, [profilul detectării inițiale](initial-detection-mbp91.json), este păstrat ca observație inițială necalificată: nu detectase încă Kepler/Wi-Fi și nu înlocuiește ținta ulterioară. Modificările de aceeași dimensiune ale celorlalte fișiere urmărite nu au fost excluse independent. Fără admitere nouă în installer.

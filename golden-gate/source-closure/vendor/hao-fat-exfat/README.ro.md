# Montarea FAT/exFAT prin drivere native — rețeta originală HAO

[English — documentul original upstream](https://github.com/lythka/hao-patcher/blob/eb2beab7d468c1d9b96c7e028fb09da503cbbec5/patches/golden-gate-fat-kext-mount/README.md) · [Completarea surselor](../../README.ro.md)

Autor: lythka. Revizie: `eb2beab7d468c1d9b96c7e028fb09da503cbbec5`. [Sursa originală](https://github.com/lythka/hao-patcher/tree/eb2beab7d468c1d9b96c7e028fb09da503cbbec5/patches/golden-gate-fat-kext-mount) · [MIT](LICENSE).

Disk Arbitration folosește driverele kernel `msdosfs.kext` și `exfat.kext` în loc de FSKit/LiveFS. Rețeta declară trei fișiere de configurare pe Data: două override-uri FeatureFlags și preferința `DAMountMethod=kext`. Nu modifică driverele Apple și nu rezolvă montarea NTFS nativă.

[Declarația originală](https://github.com/lythka/hao-patcher/blob/eb2beab7d468c1d9b96c7e028fb09da503cbbec5/patches/golden-gate-fat-kext-mount/patch.json), [fișierele exacte](https://github.com/lythka/hao-patcher/tree/eb2beab7d468c1d9b96c7e028fb09da503cbbec5/patches/golden-gate-fat-kext-mount/src/), [testele originale](https://github.com/lythka/hao-patcher/blob/eb2beab7d468c1d9b96c7e028fb09da503cbbec5/patches/golden-gate-fat-kext-mount/tests/test_recipe.py) și [dovada fizică R3/R4](../../../build-e/r4-source/evidence/F-R1--verifica-20261207-204338.txt) sunt distincte. Folosirea rețetei rămâne condiționată de hardware, build, verificări și autorizare. Această copie este destinată studiului și testării sursei, nu activării automate.

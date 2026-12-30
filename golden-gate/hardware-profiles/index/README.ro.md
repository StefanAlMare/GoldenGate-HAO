# Inventarul hardware Intel pentru Installer și Repair

[English](README.md) · [Profiluri hardware](../README.ro.md) · [Indice](index.json) · [Surse fixate](pins.json) · [Dovezi](external.json)

**23 decembrie 2026 · GG-I01 / GG-I07 · numai citire.** Catalogul oferă chei de căutare și dovezi pentru utilizare ulterioară. Nu creează medii de instalare și nu autorizează aplicarea patch-urilor. Motorul rămâne neschimbat, fără promovări noi sau activare automată. [E3](../../installer/e3-source/STATUS.ro.md) a ajuns la desktop în VM cu intervenții. Rezultatul fizic S26 aparține unui singur MacBookPro9,1 pe 26B131.

## Cum se citește inventarul

Porniți din [CATALOG.json](../CATALOG.json). Cele nouă fișiere de profil rămân sursele de referință. Configurația [MacPro5,1 cu W5100](../apple/MacPro5,1-2xE5645-W5100.json) folosește modelul existent, cu procesorul și placa reală din profil. Ambele programe pot folosi aceeași trimitere `inventory` către [index.json](index.json). Căile profilurilor pornesc din hardware-profiles, iar numele modulelor din directorul curent. Verificați fiecare SHA-256 înainte de utilizare. Opriți verificarea la fișiere lipsă, scheme necunoscute sau identități ambigue.

- [apple.json](apple.json) preia 121 de modele Intel din [tabelul istoric HAO pentru 25G332](https://github.com/lythka/hao/blob/63b057bdd84307c0dba9582d0945977cafe4d1f2/release/host-tools/oclp-hardware/models.json) și le asociază cu înregistrările și cele 16 variante din OCLP la `bc165017`. Cele trei VM sunt separate. Cele 137 de înregistrări Apple au 135 de identificatori de placă distincți. iMac4,2 și iMac5,2 au un identificator comun, iar MacPro4,1 și MacPro5,1 altul. iMac9,1 are patru variante de placă. Câmpurile descriu configurațiile implicite din sursă. Verificați separat procesorul, grafica, GMUX și adaptoarele radio reale.
- Pentru un Mac autentic, `apple_keys` cere simultan modelul fizic și identificatorul plăcii. O pereche necunoscută nu produce nicio selecție. Nu substituiți MacBookPro9,2. Pentru Hackintosh sunt necesare placa reală, capabilitățile CPU, subsistemul și clasa PCI, topologia USB și a afișajelor. Un SMBIOS simulat nu identifică un Mac. Păstrați rapoartele incomplete în `observations`.
- [pci.json](pci.json) asociază 1.034 de perechi furnizor/dispozitiv cu toate cele 1.055 de poziții din 42 de liste. Fiecare pereche de valori indică lista OCLP și poziția numerotată de la 1. Se păstrează aparițiile repetate. O potrivire nu confirmă funcționarea driverului.
- [recipes.json](recipes.json) descrie 66 de rețete schema 3 și 14 definiții de pachete din HAO original. Stările originale sunt 55 tested, 3 experimental și 8 dev. Generatorul apelează [recipe_digest](https://github.com/lythka/hao/blob/63b057bdd84307c0dba9582d0945977cafe4d1f2/release/patches.py) și verifică părțile serializate. Starea și textul probei nu intră în calcul.

## Ce confirmă probele

Toate cele 34 de înregistrări `proven_on` din 27 de rețete se referă la MacBookPro9,2. Trei amprente coincid cu rețeta din revizia fixată, toate pentru 26B131 cu donor 25G342. Celelalte 31 de înregistrări sunt istorice. Am reverificat cele trei rezultate cu `shasum -a 256` pe aceleași părți furnizate de HAO. Aceste verificări confirmă numai identitatea sursei.

| Rețetă | Rândul probei | SHA-256 |
|---|---:|---|
| [golden-gate-metal-argbuf](https://github.com/lythka/hao/blob/63b057bdd84307c0dba9582d0945977cafe4d1f2/patches/metal/golden-gate-metal-argbuf.patch.json) | 2 | `20bc0cc1663f01fc66bc8a6709b30c17eb69c3192094a80fc1e185af8d46392f` |
| [golden-gate-metal-libraries](https://github.com/lythka/hao/blob/63b057bdd84307c0dba9582d0945977cafe4d1f2/patches/metal/golden-gate-metal-libraries.patch.json) | 3 | `138750f2401499ccc20353e7205b4b27c9fa360a84d96c747432a1685a4e47a6` |
| [metalold-selectors](https://github.com/lythka/hao/blob/63b057bdd84307c0dba9582d0945977cafe4d1f2/patches/metal/metalold-selectors.patch.json) | 2 | `207c045dfe4db386da3faf3fbca53b1ee3364778eab22e4d3ee58fe44fe7a561` |

## Dovezi externe și admitere

[external.json](external.json) consemnează autorii, fișierele studiate, reviziile exacte, sesizările și limitele. Sesizările se pot modifica. Am integrat numai dovezi și date de identificare. Cele trei propuneri necesită verificarea drepturilor pentru fiecare fișier, adaptare izolată, probe pe configurația și versiunea vizate, revenire și acordul proprietarului.

- [johndairy/hao-patcher-extended](https://github.com/johndairy/hao-patcher-extended/tree/10bdae5c86d9b40b894c8106e9e673b60e822d8a) și [hao#100](https://github.com/lythka/hao/issues/100) descriu OpenGL pe MacBookPro8,2 cu o singură placă video selectată. Persistă probleme la luminozitate și la glisoare. [hao#105](https://github.com/lythka/hao/pull/105) propune selectarea modelului. [hao#107](https://github.com/lythka/hao/pull/107) se bazează pe aceasta. Codul pentru Hello și alegerea limbii nu dovedește rezolvarea blocajului final din configurarea E3.
- [hao#101](https://github.com/lythka/hao/issues/101) a folosit alt model pe MacBookAir5,1 și a raportat probleme cu aplicațiile ARM cu interfață grafică și AirDrop. [hao#108](https://github.com/lythka/hao/issues/108) semnalează un panic după repaus, cu o cauză neconfirmată. [hao#109](https://github.com/lythka/hao/issues/109) descrie un ThinkPad X230 înainte de instalare.
- [Litemint09/HowTo-Hao-Patcher](https://github.com/Litemint09/HowTo-Hao-Patcher/tree/f27091f4681fe59669c3660a634413e88b5fa9e6) raportează pornire lentă pe Broadwell. [Litemint09/HaoPatcher-HP-Prodesk-400-G3-Mini](https://github.com/Litemint09/HaoPatcher-HP-Prodesk-400-G3-Mini/tree/d056d06687281f3ef8f39d206e777b67e335d74e) descrie un desktop ProDesk după reparații. Păstrați [hao#110](https://github.com/lythka/hao/issues/110) și [hao#111](https://github.com/lythka/hao/issues/111) ca sesizări separate privind interfața. Ghidul nu acordă drepturi de reutilizare a codului, iar titularul drepturilor HP este incomplet.
- [kgp-macPro/HAO-X299](https://github.com/kgp-macPro/HAO-X299/tree/1a3e56473c0d376e1532e6cde5538d14648dcb4b) și [kgp-macPro/HAO-Graphics-Stacks](https://github.com/kgp-macPro/HAO-Graphics-Stacks/tree/f2c9d39d53f6144a702a6939142f0e6beb2ecc50) disting rezultatul X299 Radeon VII, raportul Z790 RX 6800 XT și variantele GPU netestate. [minhnhan-tran/macOS27-HacktinMac](https://github.com/minhnhan-tran/macOS27-HacktinMac/tree/a9659189f3fd526b933ed2420c25eaf67d763acd) folosește un PC cu SMBIOS MacPro7,1. [henriquejsza/hao-patcher](https://github.com/henriquejsza/hao-patcher/tree/3b2e3400f0b0d6f8a7d8a2c901b8da24bf4cfc4c) raportează un desktop experimental Vostro. Nu includem drivere Apple modificate, binare auxiliare, EFI personale sau suprapuneri de sistem.
- [cook0001/OpenCore-Patcher-GoldenGate](https://github.com/cook0001/OpenCore-Patcher-GoldenGate/tree/55fd122b9a99e8950d74ef0cd8648aa840d23c0a) descrie un experiment OCLP independent pe MacPro6,1. Probele FirePro și rezultatele KVM rămân în afara HAO.

## Reproducere și actualizare

Folosiți Git și Python 3.14 fără privilegii, din rădăcina depozitului. Primul test verifică local fișierele publicate. Rețeaua este necesară numai pentru obținerea depozitelor originale și verificarea etichetei. Se poate folosi o oglindă verificată anterior. Păstrați copia HAO curată, inclusiv fișierele ignorate, fără submodule populate. Generatorul verifică arborii și fișierele fixate înainte de a rula calculul HAO. Tabelele OCLP sunt analizate sintactic. Identitatea runtime se verifică fără compilare.

```sh
set -eu
IDX="$PWD/golden-gate/hardware-profiles/index"
python3 -I -B "$IDX/test_index.py" -v
W=$(mktemp -d /tmp/gg-i01.XXXXXXXX) || exit 1
git clone --no-checkout https://github.com/lythka/hao.git "$W/hao"
git -C "$W/hao" -c core.autocrlf=false checkout --detach 63b057bdd84307c0dba9582d0945977cafe4d1f2
git clone --no-checkout https://github.com/lythka/hao-runtime.git "$W/runtime"
git clone --filter=blob:none --no-checkout https://github.com/dortania/OpenCore-Legacy-Patcher.git "$W/oclp"
git -C "$W/oclp" -c core.autocrlf=false checkout bc1650174849c0ff09a462b8bf1e997524d27d13 -- \
  LICENSE.txt opencore_legacy_patcher/constants.py \
  opencore_legacy_patcher/datasets/pci_data.py \
  opencore_legacy_patcher/datasets/smbios_data.py \
  opencore_legacy_patcher/detections/device_probe.py
test "$(git ls-remote https://github.com/dortania/PatcherSupportPkg.git refs/tags/2.0.12 | cut -f1)" = 9c788bb8b46702bec3ac0f5d9078dfabf0364c04
python3 -I -B "$IDX/generate.py" --hao "$W/hao" --runtime "$W/runtime" --oclp "$W/oclp"
```

O rulare fără schimbări afișează patru amprente concordante și nu scrie fișiere. Opriți-vă la orice eroare. Pentru actualizare, pe o ramură de evaluare separată, reverificați sursele și drepturile, actualizați împreună [pins.json](pins.json), dovezile, numerele așteptate și testele, apoi repetați ultima comandă cu `--write`. Examinați cele patru fișiere JSON, rulați testele și repetați fără `--write`. Păstrați probele și versiunile anterioare. Pentru revenire, citiți împreună toate fișierele din commitul verificat anterior. Sistemul nu necesită restaurare.

Tabelul pentru donorul 25G332, [intrările E3](../../installer/e3-source/EVIDENCE.json) cu OCLP `feef30bf` / PSP 2.0.11 și [OCLP bc165017](https://github.com/dortania/OpenCore-Legacy-Patcher/tree/bc1650174849c0ff09a462b8bf1e997524d27d13) / [PSP 2.0.12](https://github.com/dortania/PatcherSupportPkg/tree/9c788bb8b46702bec3ac0f5d9078dfabf0364c04) au domenii distincte. Reverificați separat Wi-Fi nativ și adaptoarele terțe după [567d4361](https://github.com/dortania/OpenCore-Legacy-Patcher/commit/567d4361dcb220806b72b0bbddc291dd3214785f). Seturile de patch-uri și calificările nu se transferă automat.

[HAO MIT](../../../LICENSE) · [Runtime MIT](https://github.com/lythka/hao-runtime/blob/d25585f7d4ad1215953fc0ee2fe9876c339e5944/LICENSE) · [Atribuiri](../../../NOTICE.md) · [Date derivate OCLP și condiții BSD-4-Clause](OCLP-LICENSE.txt) · [Drepturi PSP, numai referință](https://github.com/dortania/PatcherSupportPkg/blob/9c788bb8b46702bec3ac0f5d9078dfabf0364c04/LICENSE.txt)

This product includes software developed by Dortania and OpenCore Legacy Patcher contributors.

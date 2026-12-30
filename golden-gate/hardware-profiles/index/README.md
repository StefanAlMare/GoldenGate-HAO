# Intel hardware inventory for Installer and Repair

[Română](README.ro.md) · [Hardware profiles](../README.md) · [Index](index.json) · [Source pins](pins.json) · [Evidence](external.json)

**23 December 2026 · GG-I01 / GG-I07 · read only.** This catalog supplies lookup keys and evidence for future use. It cannot build media or authorize a patch. No engine changes, new promotions or automatic activation. [E3](../../installer/e3-source/STATUS.md) reached a VM desktop with interventions. The physical S26 result belongs to one MacBookPro9,1 on 26B131.

## Read the inventory

Start with [CATALOG.json](../CATALOG.json). Its nine profile files remain authoritative. The [MacPro5,1 with W5100](../apple/MacPro5,1-2xE5645-W5100.json) uses the existing model key and records its actual processors and graphics card in the profile. Both consumers can follow the same `inventory` link to [index.json](index.json). Resolve profile paths from hardware-profiles and module names from this directory. Check each SHA-256 before use. Reject missing files, unfamiliar schemas and ambiguous identities.

- [apple.json](apple.json) takes 121 Intel keys from [HAO's historical 25G332 table](https://github.com/lythka/hao/blob/63b057bdd84307c0dba9582d0945977cafe4d1f2/release/host-tools/oclp-hardware/models.json) and joins the exact keys and 16 variants to OCLP at `bc165017`. Three VM entries are separate. The 137 Apple entries have 135 distinct board IDs. iMac4,2 and iMac5,2 share one, MacPro4,1 and MacPro5,1 another. iMac9,1 has four board variants. The fields describe upstream defaults. Check actual CPU, GPU, GMUX and radios separately.
- For a genuine Mac, `apple_keys` needs the physical model and board ID together. An unknown pair returns no selection. Never substitute MacBookPro9,2. A Hackintosh needs the real board, CPU features, PCI subsystem and class, USB and display topology. Its spoofed SMBIOS cannot identify a Mac. Keep incomplete reports under `observations`.
- [pci.json](pci.json) maps 1,034 vendor/device pairs to every one of 1,055 positions in 42 lists. Each tuple names the original OCLP list and one-based position. Repeated IDs retain all occurrences. A match does not establish a working driver.
- [recipes.json](recipes.json) describes 66 schema 3 recipes and 14 pack definitions pinned to original HAO. Raw statuses are 55 tested, 3 experimental and 8 dev. The generator calls [recipe_digest](https://github.com/lythka/hao/blob/63b057bdd84307c0dba9582d0945977cafe4d1f2/release/patches.py) and checks the framed digest parts. Status and proof text are outside this calculation.

## What the proof rows establish

The 34 `proven_on` rows across 27 recipes all name MacBookPro9,2. Three recorded digests match the pinned recipe, all for 26B131 with donor 25G342. The other 31 rows are historical. The three matches were cross-checked with `shasum -a 256` over the same upstream parts. These checks cover source identity only.

| Recipe | Proof row | SHA-256 |
|---|---:|---|
| [golden-gate-metal-argbuf](https://github.com/lythka/hao/blob/63b057bdd84307c0dba9582d0945977cafe4d1f2/patches/metal/golden-gate-metal-argbuf.patch.json) | 2 | `20bc0cc1663f01fc66bc8a6709b30c17eb69c3192094a80fc1e185af8d46392f` |
| [golden-gate-metal-libraries](https://github.com/lythka/hao/blob/63b057bdd84307c0dba9582d0945977cafe4d1f2/patches/metal/golden-gate-metal-libraries.patch.json) | 3 | `138750f2401499ccc20353e7205b4b27c9fa360a84d96c747432a1685a4e47a6` |
| [metalold-selectors](https://github.com/lythka/hao/blob/63b057bdd84307c0dba9582d0945977cafe4d1f2/patches/metal/metalold-selectors.patch.json) | 2 | `207c045dfe4db386da3faf3fbca53b1ee3364778eab22e4d3ee58fe44fe7a561` |

## External evidence and admission

[external.json](external.json) records authors, reviewed files, immutable repository revisions, issue links and limits. Issue reports can change. Only evidence and lookup data were integrated. The three candidate topics still need rights checks for each file, adaptation in isolation, hardware and build-specific tests, rollback and owner approval.

- [johndairy/hao-patcher-extended](https://github.com/johndairy/hao-patcher-extended/tree/10bdae5c86d9b40b894c8106e9e673b60e822d8a) and [hao#100](https://github.com/lythka/hao/issues/100) describe MacBookPro8,2 OpenGL with one GPU selected. Brightness and slider faults remain. [hao#105](https://github.com/lythka/hao/pull/105) proposes model routing. [hao#107](https://github.com/lythka/hao/pull/107) builds on it. Its Hello and language hooks give no proof for E3’s final Setup stall.
- [hao#101](https://github.com/lythka/hao/issues/101) used another model on MacBookAir5,1 and reported ARM GUI and AirDrop issues. [hao#108](https://github.com/lythka/hao/issues/108) reports a sleep panic with no confirmed cause. [hao#109](https://github.com/lythka/hao/issues/109) is a ThinkPad X230 pre-install report.
- [Litemint09/HowTo-Hao-Patcher](https://github.com/Litemint09/HowTo-Hao-Patcher/tree/f27091f4681fe59669c3660a634413e88b5fa9e6) reports a slow Broadwell boot. [Litemint09/HaoPatcher-HP-Prodesk-400-G3-Mini](https://github.com/Litemint09/HaoPatcher-HP-Prodesk-400-G3-Mini/tree/d056d06687281f3ef8f39d206e777b67e335d74e) describes a ProDesk desktop after repairs. Keep [hao#110](https://github.com/lythka/hao/issues/110) and [hao#111](https://github.com/lythka/hao/issues/111) as separate reports of UI issues. The guide lacks a code grant and the HP copyright field is incomplete.
- [kgp-macPro/HAO-X299](https://github.com/kgp-macPro/HAO-X299/tree/1a3e56473c0d376e1532e6cde5538d14648dcb4b) and [kgp-macPro/HAO-Graphics-Stacks](https://github.com/kgp-macPro/HAO-Graphics-Stacks/tree/f2c9d39d53f6144a702a6939142f0e6beb2ecc50) distinguish X299 Radeon VII results, the Z790 RX 6800 XT report and untested GPU candidates. [minhnhan-tran/macOS27-HacktinMac](https://github.com/minhnhan-tran/macOS27-HacktinMac/tree/a9659189f3fd526b933ed2420c25eaf67d763acd) uses a PC with MacPro7,1 SMBIOS. [henriquejsza/hao-patcher](https://github.com/henriquejsza/hao-patcher/tree/3b2e3400f0b0d6f8a7d8a2c901b8da24bf4cfc4c) reports an experimental Vostro desktop. No modified Apple drivers, helper binaries, personal EFI or overlays are included.
- [cook0001/OpenCore-Patcher-GoldenGate](https://github.com/cook0001/OpenCore-Patcher-GoldenGate/tree/55fd122b9a99e8950d74ef0cd8648aa840d23c0a) describes an independent OCLP experiment on MacPro6,1. Its FirePro checks and KVM results remain outside HAO.

## Reproduce and update

Use Git and Python 3.14 as an unprivileged user from the repository root. The first command checks the published files offline. Network access is needed only to obtain original repositories and verify the tag. A preverified mirror works too. Keep HAO clean, including ignored files, with no submodules populated. The generator verifies pinned trees and files before running HAO’s digest code. OCLP tables are parsed as syntax. Runtime identity is checked without a build.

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

An unchanged run prints four matching digests and writes nothing. Stop on any error. To update in a separate review branch, audit the original sources and rights again, update [pins.json](pins.json), the evidence and expected counts and tests together, then repeat the last command with `--write`. Review the four JSON changes, run the tests and repeat without `--write`. Preserve historical evidence and previous releases. To recover, read the prior verified catalog commit as a unit. No system restoration is involved.

The 25G332 donor table, [E3 inputs](../../installer/e3-source/EVIDENCE.json) at OCLP `feef30bf` / PSP 2.0.11 and [OCLP bc165017](https://github.com/dortania/OpenCore-Legacy-Patcher/tree/bc1650174849c0ff09a462b8bf1e997524d27d13) / [PSP 2.0.12](https://github.com/dortania/PatcherSupportPkg/tree/9c788bb8b46702bec3ac0f5d9078dfabf0364c04) have distinct scopes. Recheck native and third-party Wi-Fi separately after [567d4361](https://github.com/dortania/OpenCore-Legacy-Patcher/commit/567d4361dcb220806b72b0bbddc291dd3214785f). No patch set or qualification carries across automatically.

[HAO MIT](../../../LICENSE) · [Runtime MIT](https://github.com/lythka/hao-runtime/blob/d25585f7d4ad1215953fc0ee2fe9876c339e5944/LICENSE) · [Notices](../../../NOTICE.md) · [OCLP derived data and BSD-4-Clause terms](OCLP-LICENSE.txt) · [PSP rights, reference only](https://github.com/dortania/PatcherSupportPkg/blob/9c788bb8b46702bec3ac0f5d9078dfabf0364c04/LICENSE.txt)

This product includes software developed by Dortania and OpenCore Legacy Patcher contributors.

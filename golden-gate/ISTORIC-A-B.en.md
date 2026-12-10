# Golden Gate on MacBookPro9,1 — history of variants A and B

[How to build the sources](BUILD-GUIDE.md) — this stage is a historical reference; a complete build kit is not demonstrated.


[Română — original record](ISTORIC-A-B.md) · [Project homepage](../README.md) · [Current checkpoint](build-e/CHECKPOINT-20261208-R4.md)

**Continuation:** [Build C technical chronology, 20–23 November 2026](build-c/CHRONOLOGY.md), including CLT, HAO, APFS, Xcode, Clang and MacPorts. This dossier records only the historical A/B stages.

Between 17 and 20 November 2026, Golden Gate 27.2.1 (26B131) progressed from a MacBookPro9,1 profile to first setup on a USB SSD, desktop and login after restart. On B, Finder, Dock, window dragging and opening Battery settings were physically confirmed repaired. The hardware was a 15-inch Mid 2012 MacBook Pro with Intel HD 4000, NVIDIA GeForce GT 650M and GMUX.

Original HAO: **lythka**. Local port and hardware validation: **[StefanAlMare](https://github.com/StefanAlMare)**. Tools, local adaptations and probes: **Codex (OpenAI)**. Boot and compatibility drivers also used OpenCore Legacy Patcher.

## 17–18 November — constructing Image A

| Steps | Work | Verification |
|---|---|---|
| 2–4 | Derived the 9,1 profile from HAO. Added Ivy Bridge, Kepler, Metal 3802, audio and Wi-Fi hardware selection; generated EFI. | Builder selected the profile; A had 38 hardware operations. Basic EFI passed `ocvalidate`. |
| 5–8 | Prepared Apple 26B131 and Tahoe 25G342 donors. Required runtime archive unavailable; built x86_64 runtime and HaoExec locally, then prepared boot package. | Host runtime tests passed. Packaging checked 963 executables, including `launchd` and `xpcproxy`. External call-description units and optional async provider were missing. |
| 9–11 | Prepared Metal libraries, Setup Assistant hello shader, display/network compatibility components, KDK and kernel collections. | Build products and collection membership checked. GT650M rendering measured later on the MacBook. |
| 12–13 | Assembled 80 GiB image and wrote to external USB SSD. | Read back all 85,899,345,920 bytes; SHA-256 matched image. GPT structures relocated, APFS expanded and EFI checked. |

Builder: `hao-patcher` at `6bd75aab`, locally adapted for 9,1. Both variants used runtime built from `1547dcb4`; the Intel binary loaded at boot was identified in MacBook stacks. [HAO Patcher](https://github.com/lythka/hao-patcher/commit/6bd75aab112d1078acd8e75180eb510672461365) · [HAO Runtime](https://github.com/lythka/hao-runtime/commit/1547dcb4e19a2ab0843086e3288223f998507a4c)

## 19 November — three first-setup trials on A

| Boot | Observed on MacBook |
|---|---|
| Reference | Progress stopped near 60%. WindowServer processed events. NTFS appeared open, exFAT closed. The 512 MiB temporary Setup RAM disk remained unpartitioned in 146 reads. |
| NTFS excluded from automount | NTFS appeared closed, exFAT open. RAM disk remained unpartitioned in another 146 reads. Capture retains device states; that boot's configuration file is absent. |
| NTFS and exFAT excluded | With individual `ro,noauto` rules for both internal volumes, operator saw Setup Assistant, completed setup, reached desktop and logged in after restart. |

During both blocked boots DiskImages2 waited for Disk Arbitration; `diskarbitrationd` waited in `LiveFSMountClient`, and an `fskitd` thread was in a mount call. Stacks do not identify the volume. The cumulative exclusion enabled first setup on this Mac.

The internal screen was identified on Intel HD 4000. A Metal probe explicitly selected GT650M, filled a 4×4 surface and read all 16 pixels correctly. Operator confirmed Wi-Fi, Bluetooth, sound, USB, keyboard, trackpad and brightness/volume keys.

## Image B — changes

B retained both GPU drivers but removed the two Tahoe 25G229 Kepler ImageIO and CMPhoto overrides. Hardware operations fell from 38 to 36; cache preparation entries from 12 to 10. B was verified, assembled with Preboot/EFI and customized with the two automount rules. The following repairs were applied later to the B SSD.

| Artifact at verification | SHA-256 |
|---|---|
| A before APFS expansion | `52a930a84a37b3fdd3443636426503c716e723f7c781332d605f964ad3922f35` |
| B after assembly | `35eeb62d4558ac7e094d40841e8964778001fe0cf499bce1c760a9cb5cb1c465` |
| B after adding two rules | `0294ea6d7f7560cdff96f1df877aab926ea17c51b67d9ed550eec74dcdd8757c` |

## 20 November — repairs physically confirmed on B

| Component | Local change and physical outcome |
|---|---|
| Finder / IconServices | Four Applications-folder icon requests each logged 73 Foundation 4097 errors. The Apple agent containing native Intel code from Tahoe 25G422 reduced all four to zero. Finder responded after relaunch. Agent installed on snapshot; operator confirmed responsive Finder from login after reboot. |
| Dock | SkyLight call description corrected mouse-button state. All six false pressed indications disappeared and returned on withdrawal. After restart operator confirmed labels, magnification and hidden Dock auto-reveal. |
| Window dragging | Cumulative SkyLight unit retained Dock correction and added Option-state reading. After installation and restart windows dragged normally without unwanted tiling. |
| Battery settings | PowerPreferences crashed when opened. Foundation description corrected DateComponents argument passing. After restart pane opened, options and both period selectors worked; process stayed active for the 30-second test. |

## Open at the B checkpoint

- **NTFS/exFAT:** read-only mount requests timed out. With `ro,auto` for both volumes, reboot reached login but both remained unmounted. Components were identified; exFAT FSKit extension started and recognized a resource. Redacted log IDs prevent associating every message with a specific volume; reading a file from either was not confirmed.
- **Menu bar and Dock:** Wi-Fi/Bluetooth click areas worked but native glyphs invisible; speaker visible. Temporary AppKit item showed Wi-Fi/Bluetooth. Control Center opening produced two crashes at `swift_setAtWritableKeyPath`. Dock running dot could disappear while application ran. Weather crashed at launch and its menu-bar icon was missing.
- **Battery display:** System Information and pmset read the battery. PowerLog had 31 valid 95–100% readings and 10 hourly intervals of active display. 24-hour chart varied when changing foreground windows, even on Intel. Ten-day display showed two usage bars. Menu icon incomplete.
- **External display:** direct Mini DisplayPort–HDMI hot-plug/unplug and Intel/NVIDIA switching confirmed. HDMI through Thunderbolt hub worked when connected at startup; unplugging blacked out both displays and required power-off. NVIDIA transparency and outline artifacts observed. Other Intel Macs/Hackintoshes require separate validation.

## Source records

| Material | Source |
|---|---|
| First setup and initial captures | [Stage 1](STAGE-1.md) |
| Original 9,1 builder adaptation | [Image A builder](https://github.com/StefanAlMare/GoldenGate-MBP91/tree/0b3d86aba06b3c0d85fc9436f4395194664e75fe) |
| Hardware preparation and B desktop recipe | [B builder sources](https://github.com/StefanAlMare/GoldenGate-MBP91/blob/2a00ef190a10a2a51e069fbeb3a2f691ba387873/docs/mbp91-b-constructor.md) (original record) |
| A/B comparison, graphics probes and icons after login | [Original Romanian technical record](https://github.com/StefanAlMare/GoldenGate-MBP91/blob/6ba34ef2f16e9442783ee9fbb724366673465670/docs/mbp91-kepler-imaging-test.ro.md) |
| Framebuffer/GPU selection probe | [Source and instructions](../patches/golden-gate-metal-framebuffer/build/README.md) |
| Repair results, negative probes and 29 report hashes | [B repair ledger](REGISTRU-TEHNIC-B.en.md) |
| Finder, Dock, windows, Battery and volume probes | [A/B probe guide](PROBE-A-B.en.md) |
| Original build, step by step | [Construction archive](etape-a/INDEX.en.md) |

Historical findings are not authorization to modify original Apple components under the current Build E strategy.

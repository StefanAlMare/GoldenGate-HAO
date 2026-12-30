<div align="center">

<img src="golden-gate/images/project/hero-en.svg" width="1200" alt="Golden Gate — HAO" />

**macOS 27 on Intel computers** · An independent project built on [HAO by lythka](https://github.com/lythka/hao) · **[Română](README.ro.md)**

[USB installer](#installer) · [MacBook Pro 15″](#mbp) · [Mac Pro 5,1](#mp51) · [ASUS P5Q](#core) · [ASUS P8Z77-V](#pc-asus) · [Contributors](#contributors) · [Usage rights](#usage)

</div>

**Golden Gate brings recent versions of macOS to Intel computers without official support.** We test everyday tasks on real hardware, from making a video call to saving a file on a Windows drive.

<a name="installer"></a>

## 01 · USB installer

🟢 **From USB to the desktop.** On 26 December 2026 the [ASUS P8Z77-V](#pc-asus) became the first computer to reach the desktop using our USB installer. We installed macOS Golden Gate 27.3 (26C62) on a 256 GB external SSD with some manual intervention.

🟢 **Our second computer installed from USB.** On 29 December 2026 we installed Golden Gate 27.3 on the internal SSD of a [Mac Pro 5,1](#mp51) with two Xeon processors without AVX. Following the [ASUS P8Z77-V](#pc-asus), this is the first genuine Mac we installed using our USB drive. Both installations required manual steps.

🟡 **Install and upgrade from the same USB drive.** We’re building one tool that selects fixes based on the computer’s hardware. The catalog also includes configurations reported by the community, with no guarantee of compatibility. In a virtual machine, we tested reinstalling the same version and recovering after an interruption.

🟡 **Upgrading from USB.** We’re close to our first upgrade test from 27.3 to 27.3.1 while preserving user data. We expect to run it in late December 2026 or the first few days of January 2027. We’ll release a public alpha when it’s ready.

> **Do not use the installer on a physical drive.** The version we tested is private. We still need to verify unattended installation, startup disk selection and system recovery.

[Installation photos](golden-gate/ivy-bridge-rx580/GALLERY.md#asus-01) · [Test results](golden-gate/installer/README.md) · [Installer timeline](golden-gate/installer/CHRONOLOGY.md)

<a name="development"></a>

## 02 · Tested computers

### Genuine Macs

<a name="mbp"></a>

<h4><a href="golden-gate/build-e/s26-source/README.md"><img src="golden-gate/images/project/system-mbp91.svg" width="1000" alt="MacBook Pro 15″ · MacBookPro9,1" /></a></h4>

<table>
<tr>
<td width="34%" align="center" valign="top"><a href="golden-gate/images/mbp91/01-golden-gate-desktop-h264.webp"><img src="golden-gate/images/mbp91/01-golden-gate-desktop-h264.webp" width="100%" alt="Desktop · H.264" /></a><br/><sub>Desktop · H.264</sub></td>
<td width="33%" align="center" valign="top"><a href="golden-gate/images/mbp91/05-intel-hd4000-internal-display.webp"><img src="golden-gate/images/mbp91/05-intel-hd4000-internal-display.webp" width="100%" alt="Intel HD 4000 · built-in display" /></a><br/><sub>Intel HD 4000 · built-in display</sub></td>
<td width="33%" align="center" valign="top"><a href="golden-gate/images/mbp91/10-nvidia-gt650m-dual-display.webp"><img src="golden-gate/images/mbp91/10-nvidia-gt650m-dual-display.webp" width="100%" alt="GT 650M · two displays" /></a><br/><sub>GT 650M · two displays</sub></td>
</tr>
</table>

**Apple · Mid 2012** · Core i7-3615QM · Intel HD 4000 and GeForce GT 650M · Internal SATA drive<br/>
**macOS 27.2.1 (26B131)** · HAO L18 · OCLP 3.0.0 · PSP 2.0.9

🟢 **Reference Mac.** All 41 final S26 checks passed. We confirmed Metal graphics, Wi-Fi, Xcode, AirDrop transfers in both directions and FaceTime video calls.

<a name="mbp-next"></a>AMFI remained disabled. A USB installation and an upgrade on this Mac still need separate tests.

[11 screenshots from November](golden-gate/GALLERY.md) · [S26 evidence](golden-gate/build-e/s26-source/EVIDENCE.json) · [Hardware](golden-gate/hardware-profiles/apple/MacBookPro9,1.md) · [S26 results](golden-gate/build-e/s26-source/README.md) · [History](golden-gate/build-e/s26-source/HISTORY.md) · [Patches](golden-gate/build-e/s26-source/PATCHES.md) · [Build guide](golden-gate/build-e/s26-source/BUILD.md)

<a name="mp51"></a>

<h4><a href="golden-gate/mac-pro-5-1-w5100/README.md"><img src="golden-gate/images/project/system-macpro51.svg" width="1000" alt="Mac Pro 5,1 · FirePro W5100" /></a></h4>

<table>
<tr>
<td width="34%" align="center" valign="top"><a href="golden-gate/images/macpro51/01-MacPro51-Golden-Gate.png"><img src="golden-gate/images/macpro51/01-MacPro51-Golden-Gate.png" width="100%" alt="Mac Pro · Golden Gate 27.3" /></a><br/><sub>Mac Pro · Golden Gate 27.3</sub></td>
<td width="33%" align="center" valign="top"><a href="golden-gate/images/macpro51/03-MacPro51-FirePro-Metal.png"><img src="golden-gate/images/macpro51/03-MacPro51-FirePro-Metal.png" width="100%" alt="FirePro W5100 · Metal" /></a><br/><sub>FirePro W5100 · Metal</sub></td>
<td width="33%" align="center" valign="top"><a href="golden-gate/images/macpro51/04-MacPro51-Weather-144Hz.png"><img src="golden-gate/images/macpro51/04-MacPro51-Weather-144Hz.png" width="100%" alt="Weather · 144 Hz" /></a><br/><sub>Weather · 144 Hz</sub></td>
</tr>
</table>

**Apple** · 2 × Xeon E5645 at 2.40 GHz · 16 GB · FirePro W5100 4 GB · 121 GB Apple SSD<br/>
**macOS 27.3 (26C62)** · OpenCore · HAO · OCLP

🟢 **Confirmed in daily use.** The owner reports that this Mac runs as well as it does on Tahoe. We confirmed flicker-free Metal graphics, Weather, USB, Wi-Fi, Bluetooth, Messages, FaceTime audio, AirDrop and Apple Watch unlock.

After restarting the Mac, we ran `swift test` on the installed system. Both tests passed, one with XCTest and one with Swift Testing. Find My still stops occasionally. The camera, microphone and upgrade have not been tested.

[5 screenshots](golden-gate/images/macpro51/README.md) · [Hardware and results](golden-gate/mac-pro-5-1-w5100/README.md) · [USB installation](golden-gate/mac-pro-5-1-w5100/INSTALL.md) · [9 repairs](golden-gate/mac-pro-5-1-w5100/REPAIRS.md) · [Evidence](golden-gate/mac-pro-5-1-w5100/EVIDENCE.json) · [Register](golden-gate/mac-pro-5-1-w5100/REGISTRY-DELTA.json) · [Build guide](golden-gate/mac-pro-5-1-w5100/BUILD.md)

### Hackintosh systems

<a name="core"></a>

<h4><a href="golden-gate/core2/r11-source/STATUS.md"><img src="golden-gate/images/project/system-p5q.svg" width="1000" alt="ASUS P5Q · Core 2 Quad" /></a></h4>

<table>
<tr>
<td width="50%" align="center" valign="top"><a href="golden-gate/images/core2/core2-first-desktop-20261209-185259.webp"><img src="golden-gate/images/core2/core2-first-desktop-20261209-185259.webp" width="100%" alt="ASUS P5Q · First desktop · 9 December 2026" /></a></td>
<td width="50%" valign="top"><strong>First desktop · 9 December 2026</strong><br/><br/>The screenshot shows the Q9300, GTX 780 Ti and Golden Gate 27.2.1. OpenCore presents the computer as a MacPro7,1.<br/><br/><a href="golden-gate/core2/evidence/README.md">What the screenshot shows</a><br/><a href="golden-gate/core2/evidence/SCREENSHOT-20261209-185259.json">Provenance and SHA-256</a></td>
</tr>
</table>

**Intel P45** · Core 2 Quad Q9300 · 8 GB DDR2 · GeForce GTX 780 Ti · Shares a drive with Tahoe<br/>
**macOS 27.2.1 (26B131)** · HAO Penryn · OCLP 3.0.0 · PSP 2.0.9 with [GeForceAIRPlugin from 2.0.10](golden-gate/core2/r10-source/STATUS.md)

🟡 **Partially working.** We confirmed desktop access, Wi-Fi, the USB camera and read/write access to an NTFS drive. R8 was the last confirmed boot.

<a name="core-next"></a>We reinstalled R9. We still need to check startup with this version, receiving files over AirDrop and USB 1.1 accessories.

[R11 evidence](golden-gate/core2/r11-source/EVIDENCE.json) · [Hardware](golden-gate/core2/PROFILE.json) · [Disk layout](golden-gate/core2/INSTALLATION-LAYOUT.md) · [Tests and limits](golden-gate/core2/r11-source/STATUS.md) · [History](golden-gate/core2/CHRONOLOGY.md) · [Build guide](golden-gate/core2/r11-source/BUILD.md)

<a name="pc-asus"></a>

<h4><a href="golden-gate/ivy-bridge-rx580/README.md"><img src="golden-gate/images/project/system-p8z77-v.svg" width="1000" alt="ASUS P8Z77-V · Ivy Bridge" /></a></h4>

<table>
<tr>
<td width="34%" align="center" valign="top"><a href="golden-gate/ivy-bridge-rx580/GALLERY.md#asus-05"><img src="golden-gate/images/p8z77-v/05-Setup-Assistant.jpg" width="100%" alt="macOS setup" /></a><br/><sub>macOS setup</sub></td>
<td width="33%" align="center" valign="top"><a href="golden-gate/ivy-bridge-rx580/GALLERY.md#asus-08"><img src="golden-gate/images/p8z77-v/ASUS-02-Wi-Fi.webp" width="100%" alt="Weather and Wi-Fi" /></a><br/><sub>Weather and Wi-Fi</sub></td>
<td width="33%" align="center" valign="top"><a href="golden-gate/ivy-bridge-rx580/GALLERY.md#asus-11"><img src="golden-gate/images/p8z77-v/ASUS-05-Hardware.webp" width="100%" alt="Radeon RX 580 · 144 Hz" /></a><br/><sub>Radeon RX 580 · 144 Hz</sub></td>
</tr>
</table>

**Intel Z77** · Core i7-3770K · 16 GB DDR3 · Radeon RX 580 8 GB · 256 GB external USB SSD<br/>
**macOS 27.3 (26C62)** · HAO 63b057bd · OCLP 3.0.0 · [OCLP specifies PSP 2.0.12](https://github.com/dortania/OpenCore-Legacy-Patcher/blob/bc1650174849c0ff09a462b8bf1e997524d27d13/opencore_legacy_patcher/constants.py)

🟢 **Working desktop after six repairs.** Metal acceleration gives a stable picture at 144 Hz. USB 2, Wi-Fi, Bluetooth, Safari, Chrome and Xcode work. Messages and FaceTime stay signed in. Apple Watch unlocks the PC after it wakes from sleep.

This PC has no camera. Video calls and upgrades remain untested. The installed mount adapter needs to be replaced.

[6 photos and 5 screenshots](golden-gate/ivy-bridge-rx580/GALLERY.md) · [Hardware and results](golden-gate/ivy-bridge-rx580/README.md) · [Repairs](golden-gate/ivy-bridge-rx580/REPAIRS.md) · [Evidence](golden-gate/ivy-bridge-rx580/EVIDENCE.json) · [Build guide](golden-gate/ivy-bridge-rx580/BUILD.md)

---

<a name="construieste"></a>

**Documentation** · [Hardware catalog](golden-gate/hardware-profiles/README.md) · [Sources and evidence](golden-gate/TECHNICAL-INDEX.md) · [Build guide](golden-gate/BUILD-GUIDE.md) · [Mac gallery](golden-gate/GALLERY.md) · [History](golden-gate/PROJECT-JOURNEY.md)

<sub>OCLP = OpenCore Legacy Patcher · PSP = PatcherSupportPkg. The versions identify the reference sources for each computer.</sub>

<details>
<summary>Test history and numbered records</summary>

🟢 Confirmed in the test · 🟡 Under review · 🔴 Unresolved · 🔵 Source or separate test · ⚪ Historical or deferred

We adapt HAO to each computer and are developing a shared method for installation, updates and repair. Our installer design requires original OCLP and PSP releases. We document changes to individual macOS components on the test system.

[USB installer](#installer) · [Mac and Hackintosh development](#development) · [Guides and sources](#construieste)

**28 December 2026** · [Golden Gate 27.3 (26C62) on the ASUS P8Z77-V](#pc-asus). The MacBook Pro remains on 27.2.1 (26B131).

The MacBook Pro uses its internal drive. The Core 2 shares a drive with Tahoe. The ASUS P8Z77-V boots from the external SSD.

[Guides and sources](#construieste) · [Next MacBook Pro test](#mbp-next) · [What’s left on Core 2](#core-next)

<details>
<summary>USB installer · Earlier tests</summary>

**Yes, on one test PC.** We reached the desktop from USB after manual intervention. The installer used is private.

**Do not use the installer on a physical drive.** We still need to verify installation without manual fixes, startup disk selection and system recovery.

[Installer timeline](golden-gate/installer/CHRONOLOGY.md) · [What we tested in E3](golden-gate/installer/e3-source/STATUS.md) · [Build and verification](golden-gate/installer/e3-source/BUILD.md) · [Hardware catalog](golden-gate/hardware-profiles/index/README.md)

**From the first tests to a virtual USB installation**

<table>
<tr>
<td width="50%" valign="top"><a name="installer-001"></a><strong>Choosing the right disk</strong> <sub>· 001 · R4.1</sub><br/><strong>🔵 Source or separate test</strong><br/><br/>We simulated two systems sharing one drive. The installer identified the volumes belonging to the selected system and rejected operations that would affect the others.<br/><br/><sub><a href="golden-gate/installer/r4.1-source/STATUS.md">Source tests</a> · <a href="golden-gate/installer/r4.1-source/BUILD.md">Build guide</a></sub></td>
<td width="50%" valign="top"><a name="installer-002"></a><strong>Preparing the disk on the host</strong> <sub>· 002 · R4.1-D</sub><br/><strong>⚪ Historical or deferred</strong><br/><br/>In the first trial we prepared the virtual disk on the host computer. We finished the installation in Recovery and reached the desktop.<br/><br/><sub><a href="golden-gate/installer/r4.1-d-vm/STATUS.md">Earlier test</a> · <a href="golden-gate/installer/r4.1-d-vm/EVIDENCE.json">Evidence</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="installer-003"></a><strong>Preparing the USB stick</strong> <sub>· 003 · E2</sub><br/><strong>🔵 Source or separate test</strong><br/><br/>The code prepares separate images for the system and apps. We couldn’t verify that the virtual trial used an original, matching pair of OCLP and PSP releases.<br/><br/><sub><a href="golden-gate/installer/e2-source/BUILD.md">Build and test</a> · <a href="golden-gate/installer/e2-source/STATUS.md">E2 results</a></sub></td>
<td width="50%" valign="top"><a name="installer-004"></a><strong>Installing from virtual USB</strong> <sub>· 004 · E2 · alpha.914</sub><br/><strong>🟢 Confirmed in the test</strong><br/><br/>We booted from the virtual stick using OpenCore. In Recovery we chose Golden Gate and installed macOS 27.2.1 on an entire blank virtual disk.<br/><br/><sub><a href="golden-gate/installer/e2-source/STATUS.md">E2 results</a> · <a href="golden-gate/installer/e2-source/EVIDENCE.json">Evidence</a></sub></td>
</tr>
</table>

**First startup, recovery and disk safety**

<table>
<tr>
<td width="50%" valign="top"><a name="installer-005"></a><strong>First startup and setup</strong> <sub>· 005 · E2 · alpha.914</sub><br/><strong>🔴 Unresolved</strong><br/><br/>We needed a separate copy of OpenCore to start the installed system. Setup stalled at Liquid Glass. After a manual restart we could sign in and reach the desktop.<br/><br/><sub><a href="golden-gate/installer/e2-source/STATUS.md">E2 results</a> · <a href="golden-gate/installer/e2-source/EVIDENCE.json">Evidence</a></sub></td>
<td width="50%" valign="top"><a name="installer-006"></a><strong>Recovering the system</strong> <sub>· 006 · E2 · alpha.914</sub><br/><strong>🔴 Unresolved</strong><br/><br/>We opened Recovery on the virtual disk and returned to the login screen. Its reinstall option offers macOS Tahoe. Golden Gate recovery still depends on the installer stick.<br/><br/><sub><a href="golden-gate/installer/e2-source/STATUS.md">E2 results</a> · <a href="golden-gate/installer/e2-source/EVIDENCE.json">Evidence</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="installer-007"></a><strong>Protecting other drives</strong> <sub>· 007 · E3</sub><br/><strong>🟡 Under review</strong><br/><br/>An earlier tool unmounted volumes outside the test. The two simulations that failed in E2 now pass in E3. We still need to verify protection on physical drives.<br/><br/><sub><a href="golden-gate/installer/e2-source/tests/ownership_test.go">Safety test</a> · <a href="golden-gate/installer/e3-source/STATUS.md">E3 results</a></sub></td>
<td width="50%" valign="top"><a name="installer-008"></a><strong>Checking the plan</strong> <sub>· 008 · E3</sub><br/><strong>🔵 Source or separate test</strong><br/><br/>In E3 the installer requires an accepted plan before writing. We’re checking whether the confirmation message covers every change it can make.<br/><br/><sub><a href="golden-gate/installer/e3-source/sources/e2-to-e3.patch">E3 source</a> · <a href="golden-gate/installer/e3-source/EVIDENCE.json">Evidence</a></sub></td>
</tr>
</table>

**What each computer needs**

<table>
<tr>
<td width="50%" valign="top"><a name="installer-009"></a><strong>15-inch MacBook Pro</strong> <sub>· 009</sub><br/><strong>🟡 Under review</strong><br/><br/>The simulated plan includes both Intel and NVIDIA graphics. We still need to verify what Recovery detects on the Mac and how the installer selects components for both GPUs.<br/><br/><sub><a href="golden-gate/hardware-profiles/apple/MacBookPro9,1.md">Hardware profile</a> · <a href="golden-gate/installer/e2-source/EVIDENCE.json">Evidence</a></sub></td>
<td width="50%" valign="top"><a name="installer-010"></a><strong>Core 2 Hackintosh</strong> <sub>· 010</sub><br/><strong>🔵 Source or separate test</strong><br/><br/>In simulation the installer identified the ASUS P5Q and rejected the plan. The processor lacks instructions required by the standard HAO runtime. The Core 2 version needs its own installer test.<br/><br/><sub><a href="golden-gate/installer/r4.1-source/STATUS.md">Source tests</a> · <a href="golden-gate/installer/e2-source/EVIDENCE.json">Evidence</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="installer-011"></a><strong>Startup files</strong> <sub>· 011 · E3</sub><br/><strong>🟡 Under review</strong><br/><br/>On macOS 27.3 we still need to build the shared library cache on the target computer and adapt two fixes for the user interface.<br/><br/><sub><a href="golden-gate/installer/e3-source/STATUS.md">What remains to verify</a> · <a href="golden-gate/installer/e3-source/REGISTRY-DELTA.json">Evidence</a></sub></td>
<td width="50%" valign="top"><a name="installer-012"></a><strong>Physical USB</strong> <sub>· 012</sub><br/><strong>🟢 Confirmed on ASUS.</strong><br/><br/>We installed onto an external SSD. Unattended installation and upgrades remain untested.<br/><br/><sub><a href="golden-gate/ivy-bridge-rx580/README.md">ASUS P8Z77-V</a> · <a href="golden-gate/ivy-bridge-rx580/EVIDENCE.json">Evidence</a></sub></td>
</tr>
</table>

**Installing alongside another system, updates and upgrades**

<table>
<tr>
<td width="50%" valign="top"><a name="installer-013"></a><strong>Dedicated partition</strong> <sub>· 013</sub><br/><strong>⚪ Historical or deferred</strong><br/><br/>On Core 2 we installed Golden Gate alongside Tahoe using a different method. We’ll test whether the USB installer can use just the selected partition with its own APFS container.<br/><br/><sub><a href="golden-gate/core2/INSTALLATION-LAYOUT.md">Core 2 test</a> · <a href="golden-gate/installer/README.md">Installer design</a></sub></td>
<td width="50%" valign="top"><a name="installer-014"></a><strong>Shared APFS container</strong> <sub>· 014</sub><br/><strong>⚪ Historical or deferred</strong><br/><br/>We’ll test installation into a new volume group alongside an existing system. We’ll check that the original system still boots and its data stays intact.<br/><br/><sub><a href="golden-gate/installer/README.md">Installer design</a> · <a href="golden-gate/governance/ARCHITECTURE.md">Architecture</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="installer-015"></a><strong>Updating Golden Gate</strong> <sub>· 015</sub><br/><strong>⚪ Historical or deferred</strong><br/><br/>The macOS version stays the same. We’ll check that apps, accounts, documents and settings survive the update and a return to the previous version.<br/><br/><sub><a href="golden-gate/installer/README.md">Installer design</a> · <a href="golden-gate/governance/ROADMAP.md">Test plan</a></sub></td>
<td width="50%" valign="top"><a name="installer-016"></a><strong>Upgrading macOS</strong> <sub>· 016</sub><br/><strong>⚪ Historical or deferred</strong><br/><br/>We’ll test a newer version of macOS on the same drive, starting with a separate copy of the data. The built-in Software Update feature needs its own test.<br/><br/><sub><a href="golden-gate/installer/README.md">Installer design</a> · <a href="golden-gate/governance/ROADMAP.md">Test plan</a></sub></td>
</tr>
</table>

**macOS 27.3 in a virtual machine and the hardware catalog**

<table>
<tr>
<td width="50%" valign="top"><a name="installer-017"></a><strong>Installation from Recovery</strong> <sub>· 017 · E3</sub><br/><strong>🟡 Under review</strong><br/><br/>We selected Golden Gate in Recovery. To complete the installation, we manually added libffi, a library missing from the installation environment.<br/><br/><sub><a href="golden-gate/installer/e3-source/docs/E7-915-LISTA.md">Recovery trial</a> · <a href="golden-gate/installer/e3-source/BUILD.md">Build and verification</a></sub></td>
<td width="50%" valign="top"><a name="installer-018"></a><strong>The last setup screen</strong> <sub>· 018 · E3</sub><br/><strong>🔴 Unresolved</strong><br/><br/>Apple’s Setup Assistant created the account, then stalled on the final screen. We reached the desktop after trial repairs and a manual restart.<br/><br/><sub><a href="golden-gate/installer/e3-source/STATUS.md">E3 results</a> · <a href="golden-gate/installer/e3-source/EVIDENCE.json">Evidence</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="installer-019"></a><strong>Startup disk selection</strong> <sub>· 019 · E3</sub><br/><strong>🔴 Unresolved</strong><br/><br/>The installer can change the startup disk even when the confirmation message says the selection will stay the same. We found this discrepancy in the code.<br/><br/><sub><a href="golden-gate/installer/e3-source/sources/e2-to-e3.patch">E3 source</a> · <a href="golden-gate/installer/e3-source/REGISTRY-DELTA.json">Evidence</a></sub></td>
<td width="50%" valign="top"><a name="installer-020"></a><strong>Identifying the computer</strong> <sub>· 020 · E3</sub><br/><strong>🔵 Source or separate test</strong><br/><br/>The catalog distinguishes 121 Intel Mac models and 16 additional variants. It applies no changes automatically. Each configuration needs its own tests.<br/><br/><sub><a href="golden-gate/hardware-profiles/index/README.md">Hardware catalog</a> · <a href="golden-gate/hardware-profiles/index/index.json">Data and checks</a></sub></td>
</tr>
</table>

</details>

<details>
<summary>MacBook Pro · All 69 patches</summary>

**MacBookPro9,1 · macOS Golden 27.2.1 (26B131) · HAO L18 (e0422273) · OCLP 3.0.0 (b36abba) · PSP 2.0.9**

We closed the S26 investigation with 69 active patches on the internal SATA installation.

**Next step** · Once the installer is complete, we will test updating this Mac to the next version of macOS.

[Full history](golden-gate/build-e/s26-source/HISTORY.md) · [Build and verify](golden-gate/build-e/s26-source/BUILD.md) · [Sources and evidence](golden-gate/build-e/s26-source/PATCHES.md)

<details>
<summary><strong>01–24 · Launching Xcode tools → Metal feature translation</strong></summary>

<table>
<tr>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p01">Launching Xcode tools</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Lets xcrun start Xcode tools on Intel.</td>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p02">Library versions</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Reports the versions of libraries loaded by dyld to apps that request them.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p03">DYLD environment variables</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Applies the native build tools’ DYLD rules to translated processes.</td>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p04">Share menu</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Corrects the argument order so the shortcut menu can display sharing options.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p05">Missing optional classes</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Returns a null value for classes missing on Intel so background downloads can continue.</td>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p06">Starting ARM programs</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Routes ARM launch requests through HAO for tools such as Python and system diagnostics.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p07">Camera in FaceTime and Photo Booth</a></strong><br/><sub>HAO · Metal ingress</sub><br/><br/>Protects WindowServer when the camera starts so the display stays active.</td>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p08">Metal archives for other GPUs</a></strong><br/><sub>Cryptex · Metal adapter in the dyld cache</sub><br/><br/>Lets Dock and Safari reject an archive built for another GPU without quitting.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p09">Control Center</a></strong><br/><sub>HAO · definitions on the Data volume</sub><br/><br/>Provides the interface descriptions for sliders and function keys.</td>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p10">Opening Weather</a></strong><br/><sub>HAO · definitions on the Data volume</sub><br/><br/>Describes the WeatherKit data layout the app needs at launch.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p11">Interface direction</a></strong><br/><sub>HAO · definitions on the Data volume</sub><br/><br/>Corrects reversed sliders and misplaced menu bar icons.</td>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p12">Swift asynchronous results</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Converts generic results used by AirDrop and the sharing service.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p13">Empty Swift errors</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Preserves a null error value across ARM and Intel calls made by AirDrop.</td>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p14">Dock interface definitions</a></strong><br/><sub>HAO · definitions on the Data volume</sub><br/><br/>Connects Dock and SkyLight to the interface definitions prepared for this macOS build.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p15">Metal calls from translated apps</a></strong><br/><sub>HAO · Metal ingress</sub><br/><br/>Adapts graphics requests for the Intel HD 4000 and NVIDIA GT 650M drivers.</td>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p16">Weather animations</a></strong><br/><sub>HAO · K1 graphics module</sub><br/><br/>Prepares textures and weather effects for the MacBook’s two GPUs.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p17">Texture creation</a></strong><br/><sub>HAO · K1 graphics module</sub><br/><br/>Converts unsupported texture requests into a form the older drivers can create.</td>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p18">OpenGL and OpenCL drivers</a></strong><br/><sub>Cryptex · Metal adapter in the dyld cache</sub><br/><br/>Prevents calls to the graphics driver’s cleanup routines after the driver has been unloaded.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p19">Depth and stencil buffers</a></strong><br/><sub>HAO · K1 graphics module</sub><br/><br/>Combines two rendering formats so the GPU can draw the Weather map.</td>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p20">CPU access to textures</a></strong><br/><sub>HAO · K1 graphics module</sub><br/><br/>Uses the GPU for transfers when the CPU cannot read or write a texture directly.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p21">Spotlight search</a></strong><br/><sub>Cryptex S5 · dyld cache</sub><br/><br/>Handles a missing Objective-C value on Intel so the search service can keep running.</td>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p22">Graphics memory synchronization</a></strong><br/><sub>HAO · K1 and Metal ingress</sub><br/><br/>Keeps the CPU and discrete GPU copies of graphics data in sync.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p23">NVIDIA acceleration in translated apps</a></strong><br/><sub>HAO · identity and K1</sub><br/><br/>Lets processes running through HAO use Metal on the GT 650M.</td>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p24">Metal feature translation</a></strong><br/><sub>HAO · Metal lowerer</sub><br/><br/>Converts newer Metal operations into instructions the older drivers understand.</td>
</tr>
</table>

</details>

<details>
<summary><strong>25–48 · ARM-only Xcode apps → ASTC textures</strong></summary>

<table>
<tr>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p25">ARM-only Xcode apps</a></strong><br/><sub>Data · Xcode apps</sub><br/><br/>Adds an Intel launch component so Finder can open the affected apps.</td>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p26">FAT32 and exFAT mounting</a></strong><br/><sub>Data · mount settings</sub><br/><br/>Selects the compatible system driver for FAT and exFAT drives and partitions.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p27">NTFS and BOOTCAMP volumes</a></strong><br/><sub>Data · NTFS service and ntfs-3g</sub><br/><br/>Uses ntfs-3g and keeps a volume read-only when Windows has cached pending changes.</td>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p28">Metal in native Intel apps</a></strong><br/><sub>Cryptex · Metal adapter in the dyld cache</sub><br/><br/>Exposes the functions Safari and other Intel apps use to find the GPUs.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p29">NVIDIA in native processes</a></strong><br/><sub>Cryptex · Metal adapter in the dyld cache</sub><br/><br/>Lets Safari and login services use the GT 650M directly.</td>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p30">Optional import logging</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Suppresses repetitive messages for symbols that are optional by design.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p31">C++ strings and vectors</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Converts strings and vectors when ARM apps call Intel libraries.</td>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p32">C++ type identity</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Lets exceptions and dynamic casts recognize a shared type across libraries.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p33">Swift data layouts</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Corrects how Swift types are initialized to prevent startup hangs.</td>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p34">3D model previews</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Keeps OpenUSD components together under HAO. Some USDZ files remain unsupported.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p35">Reading Objective-C classes</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Uses the runtime’s address mask to locate class data correctly.</td>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p36">Library load notifications</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Sends one notification for each ARM library tracked through dyld.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p37">Objective-C class order</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Prepares classes in each group of libraries in the order macOS expects.</td>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p38">Thread-local variables</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Initializes each thread’s local data for ARM system libraries.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p39">Dynamic library placement</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Places libraries requested by ARM code where dyld expects them.</td>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p40">Symbol lookup</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Searches dependent libraries in the order used by dyld.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p41">Reading ARM instructions</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Recognizes pointer authentication instructions while processing cached selectors.</td>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p42">Objective-C selectors across ARM and Intel</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Translates only selector arguments, preserving the numeric values used by logd_reporter.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p43">Objective-C methods without type information</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Inherits the existing method’s types when an app omits a type description.</td>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p44">Metal compiler errors</a></strong><br/><sub>Cryptex · Metal adapter in the dyld cache</sub><br/><br/>Returns a compilation error so the calling app can keep running.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p45">System services for the graphics adapter</a></strong><br/><sub>Cryptex · Metal adapter in the dyld cache</sub><br/><br/>Uses the threads and data initialized by the process that loaded the graphics adapter.</td>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p46">Metal adapter messages</a></strong><br/><sub>Cryptex · Metal adapter in the dyld cache</sub><br/><br/>Sends diagnostics to the log and keeps Terminal output clear.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p47">Texture views</a></strong><br/><sub>HAO · K1 graphics module</sub><br/><br/>Adapts the five-argument texture view operation for older GPUs.</td>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p48">ASTC textures</a></strong><br/><sub>HAO · K1 graphics module</sub><br/><br/>Decodes ASTC textures for GPUs that lack native support.</td>
</tr>
</table>

</details>

<details>
<summary><strong>49–69 · Finder menus → Wi-Fi compatibility</strong></summary>

<table>
<tr>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p49">Finder menus</a></strong><br/><sub>HAO · K1 graphics module</sub><br/><br/>Closes an orphaned menu so Finder can accept input again.</td>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p50">NVIDIA texture coordinates</a></strong><br/><sub>HAO · K1 graphics module</sub><br/><br/>Adapts shaders that use 16-bit coordinates for the GT 650M.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p51">Stack arguments</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Transfers arguments that do not fit in CPU registers between ARM and Intel.</td>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p52">Main thread stack</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Preserves the stack for tools such as log stream that keep running after the main function returns.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p53">User session services</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Lets system processes locate the signed-in user’s AirDrop and Rapport services.</td>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p54">Swift distributed actors</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Makes Swift functions available for device pairing and AirDrop transfers.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p55">FaceTime video negotiation</a></strong><br/><sub>Cryptex S5 · AVConference in the dyld cache</sub><br/><br/>Lets a call proceed when the Mac cannot decode one of the proposed video streams.</td>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p56">Weather visual effects</a></strong><br/><sub>Cryptex · Metal adapter in the dyld cache</sub><br/><br/>Adapts effects that use shader amplification for the Intel HD 4000 and GT 650M.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p57">Precompiled code checks</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Checks an AOT code block on first execution, avoiding repeated checks when copying it.</td>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p58">Memory for translated code</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Limits memory reserved for translated code in processes with tight memory budgets.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p59">Protected exception handling</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Routes exceptions to the native handlers expected by protected processes.</td>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p60">Precompiled code index</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Stores the index in the AOT file so startup can reuse it.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p61">OpenUSD memory use</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Releases temporary tables when the 3D library finishes using them.</td>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p62">Separate caches for each app</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Gives each copy of VoiceOver Utility its own AOT files even when their identifiers match.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p63">Loading an AOT cache</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Uses the actual memory cost to decide whether a cache can be loaded.</td>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p64">Unlocking with Apple Watch</a></strong><br/><sub>HAO · libhao_identity</sub><br/><br/>Adapts AppleKeyStore calls used to unlock the Mac from the watch.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p65">App name and location</a></strong><br/><sub>HAO · libhao_identity</sub><br/><br/>Lets apps launched through HAO find their own name and location in CoreFoundation.</td>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p66">Writing code pages</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Completes and checks each page before execution to prevent crashes in the Find My service.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p67">ARM cache tables</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Reduces the memory each translated process uses for ARM library tables.</td>
<td width="50%" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p68">Metal archives in the graphics module</a></strong><br/><sub>HAO · K1 graphics module</sub><br/><br/>Lets K1 report an incompatible archive without terminating the process that opened it.</td>
</tr>
<tr>
<td colspan="2" valign="top"><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p69">Wi-Fi compatibility</a></strong><br/><sub>Cryptex S5 · dyld cache</sub><br/><br/>Handles a missing Intel function used by the network service and Wi-Fi settings.</td>
</tr>
</table>

</details>

</details>

<details>
<summary>ASUS P5Q · Timeline, records and open issues</summary>

**ASUS P5Q · Penryn · NVIDIA GeForce GTX 780 Ti**

**Wi-Fi and camera.** We connected the computer to [Wi-Fi](#core-037). The USB camera produced a picture and its green light turned off after we closed FaceTime and Photo Booth.

**Weather and external drives.** The small Weather map updates. We read and wrote files on the Windows drive in our test (NTFS). The FAT and exFAT drives we tested also worked.

**Last confirmed startup.** The computer started after we went back to R8 and restored the previous USB port configuration. Two things changed, so we cannot tell which made the difference. We reinstalled R9 and still need to check it after startup.

**For developers.** A minimal MacPorts setup works. Using Xcode and its build tools on Core 2 took extra steps.

[Results](golden-gate/core2/r11-source/STATUS.md) · [Build and recovery](golden-gate/core2/r11-source/BUILD.md) · [Tests and limits](golden-gate/core2/r11-source/EVIDENCE.json) · [Earlier tests and camera](golden-gate/core2/r10-source/STATUS.md) · [Core 2 timeline](golden-gate/core2/CHRONOLOGY.md)

**Development timeline**

<table>
<tr>
<td width="50%" valign="top"><sub>08–09.12.2026 · P1–P9</sub><br/><strong>Testing the processor</strong><br/>We checked which operations the older processor supports. All 58 tests passed in Tahoe.<br/><br/><a href="golden-gate/core2/CHRONOLOGY.md">Timeline and evidence</a></td>
<td width="50%" valign="top"><sub>09.12.2026 · E0</sub><br/><strong>First Core 2 startup</strong><br/>We reached the desktop, tested USB 2 and kept the existing Tahoe installation.<br/><br/><a href="golden-gate/core2/INSTALLATION-LAYOUT.md">Timeline and evidence</a></td>
</tr>
<tr>
<td width="50%" valign="top"><sub>09–10.12.2026 · R4–R6</sub><br/><strong>Wi-Fi, Safari and drives</strong><br/>We connected to Wi-Fi, tested Safari and wrote files to a Windows drive.<br/><br/><a href="golden-gate/core2/archive/source-review/R6-R122/README.md">Timeline and evidence</a></td>
<td width="50%" valign="top"><sub>10–11.12.2026 · R6G / R6H-S4</sub><br/><strong>First Swift programs</strong><br/>We checked whether sample programs could be built and run in a separate test environment.<br/><br/><a href="golden-gate/core2/r6h-source/STATUS.md">Timeline and evidence</a></td>
</tr>
<tr>
<td width="50%" valign="top"><sub>11.12.2026 · K1j / AWDL</sub><br/><strong>Nearby devices</strong><br/>Apple’s direct wireless connection became available again. File transfers require a separate test.<br/><br/><a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Timeline and evidence</a></td>
<td width="50%" valign="top"><sub>12.12.2026 · R255–R271</sub><br/><strong>The small Weather map</strong><br/>We ended the first series of experiments and continued with a fresh installation.<br/><br/><a href="golden-gate/core2/r6h-source/STATUS.md">Timeline and evidence</a></td>
</tr>
<tr>
<td width="50%" valign="top"><sub>12–13.12.2026 · C2N-A / B</sub><br/><strong>An installation for NVIDIA graphics</strong><br/>After the virtual test, we signed in on the physical computer for the first time.<br/><br/><a href="golden-gate/core2/r9-source/STATUS.md">Timeline and evidence</a></td>
<td width="50%" valign="top"><sub>13.12.2026 · R2</sub><br/><strong>Desktop and camera</strong><br/>We checked the desktop, Control Center and the camera picture.<br/><br/><a href="golden-gate/core2/r9-source/STATUS.md">Timeline and evidence</a></td>
</tr>
<tr>
<td width="50%" valign="top"><sub>14.12.2026 · R348</sub><br/><strong>The camera light</strong><br/>The green light turns off when the app using the camera closes.<br/><br/><a href="golden-gate/core2/r10-source/STATUS.md">Timeline and evidence</a></td>
<td width="50%" valign="top"><sub>14.12.2026 · R348</sub><br/><strong>Developer tools</strong><br/>Xcode 27.2 opened. All seven separate tool checks passed.<br/><br/><a href="golden-gate/core2/r10-source/STATUS.md">Timeline and evidence</a></td>
</tr>
<tr>
<td width="50%" valign="top"><sub>15.12.2026 · R8</sub><br/><strong>The Weather map updates</strong><br/>We saw the small map update. The computer restarted normally in the Windows drive test.<br/><br/><a href="golden-gate/core2/r11-source/STATUS.md">Results and limits</a></td>
<td width="50%" valign="top"><sub>15.12.2026 · R9</sub><br/><strong>Checking the new installation</strong><br/>We reinstalled R9 at 21:15 local time. R8 remains the confirmed version until the post-startup check.<br/><br/><a href="golden-gate/core2/r11-source/STATUS.md">Results and limits</a></td>
</tr>
</table>

**Issues and fixes over time**

Open a group to see what happened and what we tested. Numbers identify issues in the project register. Earlier results apply to the stage shown.

Only entries with public material appear here. We have kept the original numbers, including gaps in the sequence.

<details>
<summary><strong>001–023 · 23 records</strong></summary>



<table>
<tr>
<td width="50%" valign="top"><a name="core-001"></a><strong>Starting up on a Core 2 processor</strong> <sub>· 001</sub><br/><strong>🟢 Closed</strong><br/><br/>The Penryn CPU profile accepts actual capabilities without claiming absent AVX, SSE4.2 or POPCNT; P1 passed on Q9300.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="core-002"></a><strong>Instructions newer than the processor</strong> <sub>· 002</sub><br/><strong>🟢 Closed</strong><br/><br/>ISA guard and routing to a compatible implementation; P2/P3 hardware qualification.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-003"></a><strong>Calculation compatibility on Core 2</strong> <sub>· 003</sub><br/><strong>🟢 Closed</strong><br/><br/>Emitter respects the CPU profile and avoids SSE4.2; optimized lowering is tracked in 019.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="core-004"></a><strong>Concurrent memory access</strong> <sub>· 004</sub><br/><strong>🟢 Closed</strong><br/><br/>Register pairs use CMPXCHG16B and atomicity tests; P1/P2 qualification.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-005"></a><strong>Reusing code built for this processor</strong> <sub>· 005</sub><br/><strong>🟢 Closed</strong><br/><br/>Incompatible caches are rejected; the CPU-profile-dependent format is documented.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="core-006"></a><strong>Minimum processor requirements</strong> <sub>· 006</sub><br/><strong>🟢 Closed</strong><br/><br/>Penryn compilation and ISA validation enabled runtime execution on Q9300.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-007"></a><strong>Components that run directly on Intel</strong> <sub>· 007</sub><br/><strong>🟢 Closed</strong><br/><br/>Inventory separated compatible components from libhao requiring adaptation; P9 qualified the runtime.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="core-008"></a><strong>Building apps for Intel</strong> <sub>· 008</sub><br/><strong>⚪ Closed / historical stage</strong><br/><br/>SDK 26.5 laboratory shim; not a universal release SDK.<br/><br/><sub><a href="golden-gate/core2/BUILD.md">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-009"></a><strong>Temporary files after testing</strong> <sub>· 009</sub><br/><strong>🟢 Closed</strong><br/><br/>Controlled cleanup of the probe&#x27;s own reports passed R2; not a system patch.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="core-010"></a><strong>Adapting graphics to GeForce GTX 780 Ti</strong> <sub>· 010</sub><br/><strong>⚪ Lab · no visible symptom</strong><br/><br/>General R4 qualification is incomplete; retain only separately demonstrated functions, including AIR-I16.<br/><br/><sub><a href="golden-gate/core2/r6h-source/STATUS.md">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-011"></a><strong>Choosing a compatible version of Tahoe</strong> <sub>· 011</sub><br/><strong>⚪ Closed / historical stage</strong><br/><br/>Assembly decision fixed donor 25G342; the working P5Q Tahoe remains separate.<br/><br/><sub><a href="golden-gate/core2/INSTALLATION-LAYOUT.md">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="core-012"></a><strong>Loading the system at startup</strong> <sub>· 012</sub><br/><strong>⚪ Lab · no visible symptom</strong><br/><br/>MouSSE/telemetrap cases are not fully qualified; no new visible symptom in R265.<br/><br/><sub><a href="golden-gate/core2/INSTALLATION-LAYOUT.md">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-013"></a><strong>Reading protected memory</strong> <sub>· 013</sub><br/><strong>🟢 Closed</strong><br/><br/>Fault recovery handles page reads; P2 checked interpreter and JIT.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="core-014"></a><strong>Repeated reads from protected memory</strong> <sub>· 014</sub><br/><strong>🟢 Closed</strong><br/><br/>Latent P1 defect reproduced and fixed in P2, with a Q9300 witness.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-015"></a><strong>Reliable memory reads</strong> <sub>· 015</sub><br/><strong>⚪ Lab · no visible symptom</strong><br/><br/>Statistics and remapping cases documented; additional laboratory qualification, not a visible defect.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="core-016"></a><strong>Speed of memory operations</strong> <sub>· 016</sub><br/><strong>🟢 Closed</strong><br/><br/>Optimized compatible emission; fib 90.7 → 23.6 ms and copying 239 → 95 ms in P8.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-017"></a><strong>Detecting processor features</strong> <sub>· 017</sub><br/><strong>🟢 Closed</strong><br/><br/>Rule centralized in the emitter; P3 reported zero unguarded emissions in tests.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="core-018"></a><strong>Tests for older Intel processors</strong> <sub>· 018</sub><br/><strong>⚪ Closed / historical stage</strong><br/><br/>Penryn witness checks intended CRC32C fallback behavior; P5 accepted.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-019"></a><strong>Speed of parallel calculations</strong> <sub>· 019</sub><br/><strong>🟢 Closed</strong><br/><br/>Compatible SSE2 comparisons reduce interpreter routes from 56,824 to 1,028 in P8.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="core-020"></a><strong>Crash reports produced by tests</strong> <sub>· 020</sub><br/><strong>⚪ Closed / historical stage</strong><br/><br/>Intentional fatal post-fork test handled in collector; P4 requires zero owned leftovers.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-021"></a><strong>When test results are recorded</strong> <sub>· 021</sub><br/><strong>🟢 Closed</strong><br/><br/>Diagnostic switch is read with startup options; P5 checked the contract.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="core-022"></a><strong>Sharing data between components</strong> <sub>· 022</sub><br/><strong>🟢 Closed</strong><br/><br/>Interface distinguishes the Penryn profile to prevent incompatible linking; P5 qualification.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-023"></a><strong>Locating temporary files</strong> <sub>· 023</sub><br/><strong>⚪ Closed / historical stage</strong><br/><br/>Path normalization recovered the P5 AOT policy test.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
<td width="50%"></td>
</tr>
</table>


</details>


<details>
<summary><strong>024–047 · 24 records</strong></summary>



<table>
<tr>
<td width="50%" valign="top"><a name="core-024"></a><strong>Apps that start with special permissions</strong> <sub>· 024</sub><br/><strong>⚪ Lab · no visible symptom</strong><br/><br/>Laboratory failure also observed on Ivy reference; not automatically attributed to Penryn.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="core-025"></a><strong>Compatibility with Objective-C apps</strong> <sub>· 025</sub><br/><strong>⚪ Lab · no visible symptom</strong><br/><br/>blocks2 corrected via varsniff; weak-library test remains.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-026"></a><strong>Comparison with iMac results</strong> <sub>· 026</sub><br/><strong>🟢 Closed</strong><br/><br/>varsniff recognizes the VEX prologue; P6 was reassessed as passed on Q9300.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="core-027"></a><strong>Speed of working memory access</strong> <sub>· 027</sub><br/><strong>⚪ Lab · no visible symptom</strong><br/><br/>Optional optimization without weakening atomicity; only if real applications justify investigation.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-028"></a><strong>Adapting to an older Intel generation</strong> <sub>· 028</sub><br/><strong>🟢 Closed</strong><br/><br/>Penryn profile integrated and P9 reached 58/58 under Tahoe; not full Golden qualification.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="core-029"></a><strong>Files required from Tahoe</strong> <sub>· 029</sub><br/><strong>⚪ Closed / historical stage</strong><br/><br/>E0 assembly uses documented donor and KDK; external dependencies are obtained through authorized sources.<br/><br/><sub><a href="golden-gate/core2/INSTALLATION-LAYOUT.md">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-030"></a><strong>Choosing Golden or Tahoe at startup</strong> <sub>· 030</sub><br/><strong>⚪ Closed / historical stage</strong><br/><br/>Same-disk topology and boot via the same OpenCore are confirmed; EFI remains owner-controlled.<br/><br/><sub><a href="golden-gate/core2/INSTALLATION-LAYOUT.md">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="core-031"></a><strong>Decompressing files on Core 2</strong> <sub>· 031</sub><br/><strong>⚪ Lab · no visible symptom</strong><br/><br/>Loading under the Golden kernel remains to be qualified; no preventive intervention.<br/><br/><sub><a href="golden-gate/core2/INSTALLATION-LAYOUT.md">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-032"></a><strong>Recognising the startup configuration</strong> <sub>· 032</sub><br/><strong>🟢 Closed</strong><br/><br/>Checks use the same readback format; audit mechanism, not an EFI modification.<br/><br/><sub><a href="golden-gate/core2/INSTALLATION-LAYOUT.md">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="core-033"></a><strong>Starting up with USB 2 devices connected</strong> <sub>· 033</sub><br/><strong>🟢 Closed</strong><br/><br/>Owner-applied OpenCore DMA allocation correction; USB 2 confirmed on P5Q.<br/><br/><sub><a href="golden-gate/core2/INSTALLATION-LAYOUT.md">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-034"></a><strong>Opening apps from a standard account</strong> <sub>· 034</sub><br/><strong>🟢 Closed</strong><br/><br/>Directory permissions corrected; access errors did not recur in the boot test.<br/><br/><sub><a href="golden-gate/core2/CHRONOLOGY.md">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="core-035"></a><strong>Starting the graphical desktop</strong> <sub>· 035</sub><br/><strong>🟢 Closed</strong><br/><br/>Metal ingress and carrier reconciled; layouts signature absent in the boot test.<br/><br/><sub><a href="golden-gate/core2/CHRONOLOGY.md">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-036"></a><strong>Freeze before sign-in</strong> <sub>· 036</sub><br/><strong>🟢 Closed</strong><br/><br/>Classic Metal scheduler recovered login; graphics qualification is separate.<br/><br/><sub><a href="golden-gate/core2/CHRONOLOGY.md">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="core-037"></a><strong>Connecting to Wi-Fi</strong> <sub>· 037</sub><br/><strong>🟢 Closed</strong><br/><br/>Connection recovered with SimpleBCM (laobamac); restricted implementation is not redistributed.<br/><br/><sub><a href="golden-gate/core2/CHRONOLOGY.md">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-038"></a><strong>Access to Windows disks and USB sticks</strong> <sub>· 038</sub><br/><strong>🟢 Confirmed in testing</strong><br/><br/>We could read and write the NTFS volume in recent tests. FAT and exFAT worked as well. See 089.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.md">Results</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r10-source/STATUS.md">History</a></sub></td>
<td width="50%" valign="top"><a name="core-039"></a><strong>Running web pages with JavaScript</strong> <sub>· 039</sub><br/><strong>🟡 Scoped R2 confirmation</strong><br/><br/>The Penryn adaptation respects actual CPU capabilities. Reinstalled in R2: zero softwareupdated reports in the observed window; complete JIT-tier qualification remains open (084).<br/><br/><sub><a href="golden-gate/core2/r9-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r9-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r9-source/R318-PUBLIC-STATE.json">Register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-040"></a><strong>Find My and background services</strong> <sub>· 040</sub><br/><strong>🔴 Open</strong><br/><br/>CoreWiFi and CoreSpotlight show favourable scoped R2 results. hybridsearchd and searchpartyd still crash; Find My remains under investigation at 060.<br/><br/><sub><a href="golden-gate/core2/r9-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r9-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r9-source/R318-PUBLIC-STATE.json">Register</a></sub></td>
<td width="50%" valign="top"><a name="core-041"></a><strong>Safari settings</strong> <sub>· 041</sub><br/><strong>⚪ Earlier result</strong><br/><br/>In R10, Safari quit when opening settings. See 080 for details.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.md">Results</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r10-source/STATUS.md">History</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-042"></a><strong>Opening Terminal</strong> <sub>· 042</sub><br/><strong>⚪ Earlier result</strong><br/><br/>Terminal could hang at startup in R10. See also the graphics test in 085.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.md">Results</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r10-source/STATUS.md">History</a></sub></td>
<td width="50%" valign="top"><a name="core-043"></a><strong>Installing developer tools</strong> <sub>· 043</sub><br/><strong>🟡 Scoped R10 recovery</strong><br/><br/>Minimal MacPorts and native tools are installed again; Xcode 27.2 launches. Full Xcode integration remains in progress (090).<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r10-source/R348-PUBLIC-STATE.json">Register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-044"></a><strong>Apps written for Apple silicon</strong> <sub>· 044</sub><br/><strong>🟢 Closed</strong><br/><br/>Launch layer recovered in the accepted scope; unauthorized root cases remain separate.<br/><br/><sub><a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="core-045"></a><strong>Starting the compiler on Intel</strong> <sub>· 045</sub><br/><strong>⚪ Earlier result</strong><br/><br/>Seven standalone build checks passed in R10. See 090 for the later Xcode workflow.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.md">Results</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r10-source/STATUS.md">History</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-046"></a><strong>Missing file messages at app launch</strong> <sub>· 046</sub><br/><strong>🟡 Repair reinstalled</strong><br/><br/>PATCH-013 was reinstalled in R2. Post-install readback for this symptom remains open (076).<br/><br/><sub><a href="golden-gate/core2/r9-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r9-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r9-source/R318-PUBLIC-STATE.json">Register</a></sub></td>
<td width="50%" valign="top"><a name="core-047"></a><strong>Opening OpenCore Configurator</strong> <sub>· 047</sub><br/><strong>🟢 Closed</strong><br/><br/>Navigation confirmed after JSC correction and shader reuse; initial JIT workaround retired.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R6-R122/README.md">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
</tr>
</table>


</details>


<details>
<summary><strong>048–071 · 22 records</strong></summary>



<table>
<tr>
<td width="50%" valign="top"><a name="core-048"></a><strong>Detecting a USB camera</strong> <sub>· 048</sub><br/><strong>🟡 Picture confirmed</strong><br/><br/>R2 restored USB and Continuity Camera picture. R10 confirms the green indicator clears in FaceTime and Photo Booth (086). Full build acceptance remains open.<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r10-source/R348-PUBLIC-STATE.json">Register</a></sub></td>
<td width="50%" valign="top"><a name="core-049"></a><strong>Apps that open at sign-in</strong> <sub>· 049</sub><br/><strong>⚪ Earlier result</strong><br/><br/>In R10, the window closed when choosing apps to start automatically. See also 091.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.md">Results</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r10-source/STATUS.md">History</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-050"></a><strong>Graphics compiler stability</strong> <sub>· 050</sub><br/><strong>🔴 Open</strong><br/><br/>The PSP serializer update did not resolve the existing crashes. Compatibility work is prepared and root-cause investigation continues (085, 088).<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r10-source/R348-PUBLIC-STATE.json">Register</a></sub></td>
<td width="50%" valign="top"><a name="core-051"></a><strong>Menu bar click delay</strong> <sub>· 051</sub><br/><strong>⚪ On hold / decision</strong><br/><br/>Attributed to AppleMonitorCenter; owner chose no patch.<br/><br/><sub><a href="golden-gate/core2/CHRONOLOGY.md">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-052"></a><strong>The MacPorts installation account</strong> <sub>· 052</sub><br/><strong>🟢 Confirmed in R10</strong><br/><br/>The minimal MacPorts 2.12.7 environment was restored, including its service account and 69 ports in the copied set. Python, pip, git and zstd checks are recorded in the handover.<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r10-source/R348-PUBLIC-STATE.json">Register</a></sub></td>
<td width="50%" valign="top"><a name="core-053"></a><strong>Opening Xcode</strong> <sub>· 053</sub><br/><strong>🟢 Launch confirmed in R10</strong><br/><br/>After the R2 launcher correction, Xcode 27.2 launched on P5Q. Full application qualification remains separate (090).<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r10-source/R348-PUBLIC-STATE.json">Register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-054"></a><strong>Loading pages in Safari</strong> <sub>· 054</sub><br/><strong>🟡 Confirmation pending</strong><br/><br/>Real precompilation and pipeline reuse recovered navigation; residual GPU and page-title verification.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R6-R122/README.md">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="core-055"></a><strong>Two Xcode icons in the Dock</strong> <sub>· 055</sub><br/><strong>🟡 Pending</strong><br/><br/>Reversible relocation on the previous build is historical. In the new C2X, icon correction and Xcode-Real relocation await execution and visual confirmation.<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r10-source/R348-PUBLIC-STATE.json">Register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-056"></a><strong>Receiving files with AirDrop</strong> <sub>· 056</sub><br/><strong>⚪ Merged / superseded</strong><br/><br/>Merged into AirDrop investigation 068; does not claim RX/TX transfers are validated.<br/><br/><sub><a href="golden-gate/core2/r6h-source/STATUS.md">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="core-057"></a><strong>3D models in Preview</strong> <sub>· 057</sub><br/><strong>⚪ On hold / decision</strong><br/><br/>Accepted Placement Heap limitation; no Preview-specific emulation.<br/><br/><sub><a href="golden-gate/core2/r6h-source/STATUS.md">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-058"></a><strong>Drawing the map in Weather</strong> <sub>· 058</sub><br/><strong>⚪ Merged / superseded</strong><br/><br/>Superseded by issue 061; not counted as a separate repair.<br/><br/><sub><a href="golden-gate/core2/r6h-source/STATUS.md">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="core-059"></a><strong>Starting Bluetooth</strong> <sub>· 059</sub><br/><strong>🔴 Open</strong><br/><br/>The pre-R2 readback found AWDL active but limitations in the third-party Bluetooth module. Diagnosis and AirDrop transfers remain separate.<br/><br/><sub><a href="golden-gate/core2/r9-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r9-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r9-source/R318-PUBLIC-STATE.json">Register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-060"></a><strong>Find My reliability</strong> <sub>· 060</sub><br/><strong>🔴 Open</strong><br/><br/>The location service needs a fresh check on R9. We have no post-startup result yet.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.md">Results</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r9-source/STATUS.md">History</a></sub></td>
<td width="50%" valign="top"><a name="core-061"></a><strong>The precipitation map in Weather</strong> <sub>· 061</sub><br/><strong>🟢 Confirmed in testing</strong><br/><br/>On the NVIDIA GTX 780 Ti the small Weather map started updating after the graphics data was synchronized.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.md">Results</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r11-source/sources/src/CpuGuard-z.m">Details</a> · <a href="golden-gate/core2/r10-source/STATUS.md">History</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-062"></a><strong>Graphics resets while analysing photos</strong> <sub>· 062</sub><br/><strong>🟡 Under observation</strong><br/><br/>Historical cause remains documented. No GPU resets were observed on C2N-B + R2 since installation; longer-term qualification remains open.<br/><br/><sub><a href="golden-gate/core2/r9-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r9-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r9-source/R318-PUBLIC-STATE.json">Register</a></sub></td>
<td width="50%" valign="top"><a name="core-063"></a><strong>Resources used to prepare graphics</strong> <sub>· 063</sub><br/><strong>🔴 Open</strong><br/><br/>Crashes and resource consumption are separate issues. Compiler remedies must be qualified before measuring load and compilation time again.<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r10-source/R348-PUBLIC-STATE.json">Register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-064"></a><strong>Device discovery after restarting Wi-Fi</strong> <sub>· 064</sub><br/><strong>⚪ Historical repair</strong><br/><br/>The AWDL guard worked on the earlier build. On C2N-B, pre-R2 readback found AWDL active and a peer; the guard was not reinstalled. Transfers are not implicitly qualified.<br/><br/><sub><a href="golden-gate/core2/r9-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r9-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r9-source/R318-PUBLIC-STATE.json">Register</a></sub></td>
<td width="50%" valign="top"><a name="core-065"></a><strong>Bluetooth identity in the Apple Account</strong> <sub>· 065</sub><br/><strong>🟢 Closed</strong><br/><br/>Identity association reported recovered; duplicate discovery remains in 068.<br/><br/><sub><a href="golden-gate/core2/r6h-source/STATUS.md">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-066"></a><strong>Finding Apple devices over Bluetooth</strong> <sub>· 066</sub><br/><strong>⚪ On hold / decision</strong><br/><br/>Third-party Bluetooth module limitation documented; hardware decision belongs to owner. Do not generalize to all transfers.<br/><br/><sub><a href="golden-gate/core2/r6h-source/STATUS.md">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="core-067"></a><strong>USB 1.1 devices</strong> <sub>· 067</sub><br/><strong>🔴 Open</strong><br/><br/>USB 1.1 devices remain an open issue on this computer.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.md">Results</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Evidence</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-068"></a><strong>Duplicate devices in AirDrop</strong> <sub>· 068</sub><br/><strong>🔴 Open</strong><br/><br/>We still need to check whether the computer appears twice in AirDrop and whether it can receive files.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.md">Results</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r9-source/STATUS.md">History</a></sub></td>
<td width="50%" valign="top"><a name="core-071"></a><strong>Starting up after system updates</strong> <sub>· 071</sub><br/><strong>⚪ On hold / decision</strong><br/><br/>DYN demonstrated boot but was withdrawn; E0 remains active by owner decision.<br/><br/><sub><a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
</tr>
</table>


</details>


<details open>
<summary><strong>072–086 · 15 entries</strong></summary>

<table>
<tr>
<td width="50%" valign="top"><a name="core-072"></a><strong>Using NVIDIA graphics without an Intel GPU</strong> <sub>· 072</sub><br/><strong>🟢 Build installed</strong><br/><br/>The NVIDIA-focused C2N-B foundation is retained. The updated HAO runtime was ported to Penryn and installed; laboratory results do not imply full acceptance.<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r10-source/BUNDLES.json">Sources</a> · <a href="golden-gate/core2/r10-source/R348-PUBLIC-STATE.json">Register</a></sub></td>
<td width="50%" valign="top"><a name="core-073"></a><strong>Display flicker</strong> <sub>· 073</sub><br/><strong>🟡 R2 hardware result · candidate</strong><br/><br/>BUFCOH-N preserves buffer coherence; flicker cleared in the owner's test. PATCH-043 remains an installed candidate.<br/><br/><sub><a href="golden-gate/core2/r9-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r9-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r9-source/sources/c2n/07-trecerea-R2/kit-20261213-181253/surse/BufCoherence.m">Source / details</a> · <a href="golden-gate/core2/r9-source/R318-PUBLIC-STATE.json">Register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-074"></a><strong>Choosing a microphone</strong> <sub>· 074</sub><br/><strong>🟡 R2 hardware result · candidate</strong><br/><br/>The ingress display guard restored access to Sound Input settings without a WindowServer crash. PATCH-044 remains a candidate.<br/><br/><sub><a href="golden-gate/core2/r9-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r9-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r9-source/sources/c2n/07-trecerea-R2/GG-C2N-06-CONSTRUIRE.command">Source / details</a> · <a href="golden-gate/core2/r9-source/R318-PUBLIC-STATE.json">Register</a></sub></td>
<td width="50%" valign="top"><a name="core-075"></a><strong>Weather in the menu bar</strong> <sub>· 075</sub><br/><strong>🟡 R2 hardware result · candidate</strong><br/><br/>Nine HAO interface units were restored. Menu bar Weather and Control Center work in the R2 test; PATCH-045 awaits full acceptance.<br/><br/><sub><a href="golden-gate/core2/r9-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r9-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r9-source/sources/c2n/07-trecerea-R2/GG-C2N-06-CONSTRUIRE.command">Source / details</a> · <a href="golden-gate/core2/r9-source/R318-PUBLIC-STATE.json">Register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-076"></a><strong>Files reported as missing</strong> <sub>· 076</sub><br/><strong>🟡 Installed · readback pending</strong><br/><br/>The lookup-path repair was reinstalled. Its specific outcome needs post-boot verification; it is separate from the Terminal stall (085).<br/><br/><sub><a href="golden-gate/core2/r9-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r9-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r9-source/R318-PUBLIC-STATE.json">Register</a></sub></td>
<td width="50%" valign="top"><a name="core-077"></a><strong>USB camera and iPhone camera</strong> <sub>· 077</sub><br/><strong>🟡 Picture confirmed · candidate</strong><br/><br/>USB and iPhone camera picture was restored in R2. The green-indicator issue was resolved in the R10 test (086); PATCH-046 remains an installed candidate in the earlier register.<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r10-source/R348-PUBLIC-STATE.json">Register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-078"></a><strong>System activity after sign-in</strong> <sub>· 078</sub><br/><strong>🔴 Open</strong><br/><br/>High load after login declined, but indexing, service crashes and memory use need to be separated through comparable measurements.<br/><br/><sub><a href="golden-gate/core2/r9-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r9-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r9-source/R318-PUBLIC-STATE.json">Register</a></sub></td>
<td width="50%" valign="top"><a name="core-079"></a><strong>Opening Weather</strong> <sub>· 079</sub><br/><strong>🟢 Confirmed in testing</strong><br/><br/>Weather opens and its small map updates. The animated background requires a separate check.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.md">Results</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r11-source/sources/src/KeplerHAO-za.m">Details</a> · <a href="golden-gate/core2/r10-source/STATUS.md">History</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-080"></a><strong>Opening Safari settings</strong> <sub>· 080</sub><br/><strong>⚪ Earlier result</strong><br/><br/>In R10 we traced how Safari reads graphics data when opening settings. A separate public test is needed to confirm current behaviour.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.md">Results</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r10-source/STATUS.md">History</a></sub></td>
<td width="50%" valign="top"><a name="core-081"></a><strong>Devices visible in AirDrop</strong> <sub>· 081</sub><br/><strong>🔴 Open</strong><br/><br/>The computer detected nearby services, but we did not see the expected Apple Bluetooth announcements. Receiving files still needs testing.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.md">Results</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r9-source/STATUS.md">History</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-082"></a><strong>Repeated restarts of the network service</strong> <sub>· 082</sub><br/><strong>🟡 Favourable R2 observation</strong><br/><br/>CoreWiFi compatibility was reinstalled. No symptomsd reports during the observed post-R2 window; broader qualification remains open.<br/><br/><sub><a href="golden-gate/core2/r9-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r9-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r9-source/R318-PUBLIC-STATE.json">Register</a></sub></td>
<td width="50%" valign="top"><a name="core-083"></a><strong>Indexing files for search</strong> <sub>· 083</sub><br/><strong>🟡 Favourable R2 observation</strong><br/><br/>CoreSpotlight compatibility was reinstalled. Zero corespotlightd reports during the observed post-install window.<br/><br/><sub><a href="golden-gate/core2/r9-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r9-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r9-source/R318-PUBLIC-STATE.json">Register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-084"></a><strong>Web pages on a Core 2 processor</strong> <sub>· 084</sub><br/><strong>🟡 Favourable R2 observation</strong><br/><br/>The non-AVX JIT repair was reinstalled. Zero softwareupdated reports in the observed window; this does not certify every JIT tier.<br/><br/><sub><a href="golden-gate/core2/r9-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r9-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r9-source/R318-PUBLIC-STATE.json">Register</a></sub></td>
<td width="50%" valign="top"><a name="core-085"></a><strong>Terminal and graphics preparation</strong> <sub>· 085</sub><br/><strong>⚪ Earlier result</strong><br/><br/>Graphics preparation sometimes failed in R10. Launching Terminal and displaying its window correctly require separate tests.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.md">Results</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r10-source/STATUS.md">History</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-086"></a><strong>Green light after closing Photo Booth</strong> <sub>· 086</sub><br/><strong>🟢 Closed in test scope</strong><br/><br/>Loaded-library lifetime compatibility was corrected. The owner confirmed normal indicator shutdown after FaceTime and Photo Booth, without masking the privacy indicator.<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r10-source/R348-PUBLIC-STATE.json">Register</a></sub></td>
<td width="50%"></td>
</tr>
</table>

</details>


<details>
<summary><strong>087–104 · 11 entries · Latest results</strong></summary>

<table>
<tr>
<td width="50%" valign="top"><a name="core-087"></a><strong>Installing Apple’s developer tools</strong> <sub>· 087</sub><br/><strong>🟢 Remediated</strong><br/><br/>Development commands inadvertently triggered CLT installation. The folder and receipts were removed in a controlled manner. The subsequently authorized C2X tools are distinct.<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r10-source/R348-PUBLIC-STATE.json">Register</a></sub></td>
<td width="50%" valign="top"><a name="core-088"></a><strong>Weather graphics</strong> <sub>· 088</sub><br/><strong>🟡 Under review</strong><br/><br/>We confirmed that the small map updates. We still need to check the rest of the Weather graphics.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.md">Results</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r11-source/sources/src/KeplerHAO-za.m">Details</a> · <a href="golden-gate/core2/r10-source/STATUS.md">History</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-089"></a><strong>Reading and writing external drives</strong> <sub>· 089</sub><br/><strong>🟢 Confirmed in testing</strong><br/><br/>We read and wrote the Windows volume in our test. FAT and exFAT worked too. A clean install of the NTFS component and independent recovery still need testing.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.md">Results</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r11-source/sources/ntfs/CONSTRUIRE.txt">Details</a> · <a href="golden-gate/core2/r10-source/STATUS.md">History</a></sub></td>
<td width="50%" valign="top"><a name="core-090"></a><strong>Xcode and MacPorts on Core 2</strong> <sub>· 090</sub><br/><strong>🟡 Under review</strong><br/><br/>We use a minimal MacPorts setup. Xcode and its tools worked with extra steps. Starting Xcode directly as on the MacBook Pro still needs testing.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.md">Results</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r10-source/STATUS.md">History</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-091"></a><strong>Login item settings</strong> <sub>· 091</sub><br/><strong>⚪ Earlier result</strong><br/><br/>In R10, a change to how this window opens awaited a hardware test. A separate public result is needed for the current version.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.md">Results</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r10-source/STATUS.md">History</a></sub></td>
<td width="50%" valign="top"><a name="core-093"></a><strong>The full-size Weather map</strong> <sub>· 093</sub><br/><strong>🔵 Documented in source</strong><br/><br/>The code handles graphics requests rejected by the card when opening the large map. The small map has its own test.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.md">Results</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r11-source/sources/src/KeplerHAO-za.m">Details</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-096"></a><strong>Repeated attempts to prepare graphics</strong> <sub>· 096</sub><br/><strong>🔵 Documented in source</strong><br/><br/>The code excludes some graphics operations from advance preparation. The impact on each app still needs measuring.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.md">Results</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r11-source/sources/src/Encoder-y.m">Details</a></sub></td>
<td width="50%" valign="top"><a name="core-097"></a><strong>Finding files with Spotlight</strong> <sub>· 097</sub><br/><strong>🟢 Confirmed in testing</strong><br/><br/>In the R8 test, the indexing service kept running. We recorded no exceptions of the type under investigation during that period.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.md">Results</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Evidence</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-098"></a><strong>Restarting with a Windows disk connected</strong> <sub>· 098</sub><br/><strong>🟢 Confirmed in testing</strong><br/><br/>The computer restarted normally in the test with version r5 of the NTFS drive service.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.md">Results</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r11-source/sources/ntfs/gg-ntfsd.c">Details</a></sub></td>
<td width="50%" valign="top"><a name="core-100"></a><strong>Time to open an app for the first time</strong> <sub>· 100</sub><br/><strong>🟡 Measurement</strong><br/><br/>We have a tool for measuring the delay. We have yet to confirm any speed improvement.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.md">Results</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r11-source/sources/src/gg_arh.m">Details</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-104"></a><strong>Getting the computer to start again</strong> <sub>· 104</sub><br/><strong>🟢 R8 startup confirmed</strong><br/><br/>The computer started again after we restored R8 and the previous USB settings. The exact cause is still unknown. R9 awaits a post-startup check.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.md">Results</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Evidence</a></sub></td>
<td width="50%"></td>
</tr>
</table>

</details>

**What still needs work on Core 2**

<table>
<tr>
<td width="50%" valign="top"><strong>Startup with the new version</strong><br/>We need to confirm which version is running after restart and whether the features tested on R8 still work.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.md">View results</a> · <a href="#user-content-core-104">Issue details</a></sub></td>
<td width="50%" valign="top"><strong>Receiving files with AirDrop</strong><br/>We need to check whether the device appears only once and whether it receives a complete file.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.md">View results</a> · <a href="#user-content-core-068">Issue details</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><strong>Older USB accessories</strong><br/>Some accessories use USB 1.1. Making them work on this motherboard is still an open issue.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.md">View results</a> · <a href="#user-content-core-067">Issue details</a></sub></td>
<td width="50%" valign="top"><strong>Starting Xcode without extra steps</strong><br/>We need to check whether Xcode can also use its own tools directly on this computer.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.md">View results</a> · <a href="#user-content-core-090">Issue details</a></sub></td>
</tr>
</table>

We are also tracking [Find My](#user-content-core-060), [Bluetooth](#user-content-core-081) and [Weather graphics](#user-content-core-088).

</details>

<details>
<summary>Guides and early screenshots</summary>

Start with the [build guide](golden-gate/BUILD-GUIDE.md), then choose the computer. Each guide explains what you can build from public sources and what is missing for a complete installation. The project does not distribute a ready-to-install macOS image.

<table>
<tr>
<td width="50%" valign="top"><strong>MacBook Pro · S26</strong><br/><a href="golden-gate/build-e/s26-source/README.md">Investigation results</a><br/><a href="golden-gate/build-e/s26-source/BUILD.md">Build, verification and recovery</a><br/><a href="golden-gate/build-e/s26-source/PATCHES.md">Sources for all 69 patches</a> · <a href="golden-gate/build-e/s26-source/EVIDENCE.json">Evidence</a><br/><br/><a href="golden-gate/build-e/s26-source/HISTORY.md">Full history and test limits</a></td>
<td width="50%" valign="top"><strong>Core 2 · R11</strong><br/><a href="golden-gate/core2/r11-source/BUILD.md">Build, verification and recovery</a><br/><a href="golden-gate/core2/r11-source/STATUS.md">Results</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r11-source/INTAKE.json">Source files</a><br/><br/><a href="golden-gate/core2/CHRONOLOGY.md">Earlier stages</a> · <a href="golden-gate/core2/r10-source/BUNDLES.json">R10 source files</a></td>
</tr>
<tr>
<td width="50%" valign="top"><strong>Installation, updates and repair</strong><br/><a href="golden-gate/installer/e3-source/BUILD.md">E3 build guide</a><br/><a href="golden-gate/installer/e3-source/STATUS.md">E3 virtual test</a> · <a href="golden-gate/installer/e3-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/hardware-profiles/index/README.md">Hardware catalog</a><br/><br/><a href="golden-gate/installer/e2-source/STATUS.md">E2 virtual test</a> · <a href="golden-gate/installer/r4.1-source/BUILD.md">R4.1 sources</a> · <a href="golden-gate/installer/r4.1-d-vm/STATUS.md">Earlier virtual test</a><br/><a href="golden-gate/installer/README.md">How the installer works</a></td>
<td width="50%" valign="top"><strong>What is still missing</strong><br/><a href="golden-gate/source-closure/ACTIVE-BASELINES.md">Tested versions</a><br/><a href="golden-gate/source-closure/SOURCE-CLOSURE.json">Missing sources and pending checks</a><br/><br/><a href="golden-gate/governance/ARCHITECTURE.md">Project strategy</a></td>
</tr>
</table>

**Gallery and history**

[Full gallery](golden-gate/GALLERY.md) · [Project journey](golden-gate/PROJECT-JOURNEY.md)

**Sources and tools**

We also use [macFUSE](https://github.com/macfuse/macfuse), [NTFS-3G](https://github.com/tuxera/ntfs-3g), [MacPorts](https://github.com/macports) and [Swift Build](https://github.com/swiftlang/swift-build).

[Acidanthera](https://github.com/acidanthera) · OpenCore, Lilu, MacKernelSDK. [SimpleBCM](https://github.com/laobamac/SimpleBCM) and [SimpleHDA](https://github.com/laobamac/SimpleHDA) are projects by laobamac.

[Detailed history](golden-gate/HISTORICAL-OVERVIEW.md) · [Full page before reorganization](https://github.com/StefanAlMare/GoldenGate-HAO/blob/933d8a75c95e966c86b59540c4c37a5fcdec5d77/README.md) · [Full page with the ASUS gallery](https://github.com/StefanAlMare/GoldenGate-HAO/blob/593ae3d189a7d2b49e9f928e38308e5063d157de/README.md)

</details>

</details>

<a name="usage"></a>

## Usage rights

**Free for personal use.** You may study, build, install, use and adapt the code on your personal computers without asking for permission.

**Commercial use or monetization requires prior written permission from [StefanAlMare](https://github.com/StefanAlMare).** This includes paid installations and services, resale and integration into applications that earn revenue through advertising, subscriptions or other payments.

These terms cover new original code and updates by StefanAlMare released under the [Golden Gate licence 1.0](LICENSE-GOLDEN-GATE.md). HAO and code already released under [MIT](LICENSE) also allow commercial use under their respective terms. Third-party licences remain in force.

[Request permission](golden-gate/USE-AND-SHARING.md#permission) · [Sharing and artwork](golden-gate/USE-AND-SHARING.md) · [Which licence applies](golden-gate/LEGAL.md) · [Notices](NOTICE.md)

<a name="contributors"></a>

## Contributors

| Contribuitor | Role and contribution | Project / source |
|:--|:--|:--|
| **[lythka](https://github.com/lythka)** | Author of HAO, the foundation of Golden Gate | [HAO Patcher](https://github.com/lythka/hao) · [HAO Runtime](https://github.com/lythka/hao-runtime) |
| **[StefanAlMare](https://github.com/StefanAlMare)** | Golden Gate creator, project owner, strategy and physical hardware validation | [Official site](https://github.com/StefanAlMare) |
| **[ChatGPT · OpenAI](https://openai.com)** | AI project coordination, architecture, technical research, audit and documentation | [Official site](https://openai.com) |
| **[Claude · Anthropic](https://www.anthropic.com)** | AI implementation engineer, diagnostics, code and qualification | [Official site](https://www.anthropic.com) |
| **[Codex · OpenAI](https://openai.com)** | Implementation, verification and GitHub publishing | [Official site](https://openai.com) |

### Research and technical contributions

We thank the following authors for their research, diagnoses and tools. The [contribution register](golden-gate/governance/EXTERNAL-RESEARCH.md) distinguishes work we used from material we consulted for comparison.

| Contribuitor | Role and contribution | Project / source |
|:--|:--|:--|
| **[KGP](https://github.com/kgp-macPro)** | X299 and Radeon research. Identified the cause of the [Apple Watch unlock issue](golden-gate/ivy-bridge-rx580/REPAIRS.md#pc-6). | [HAO-X299](https://github.com/kgp-macPro/HAO-X299) |
| **[Moon Tran / moony-agent](https://github.com/minhnhan-tran)** | Hackintosh, Swift ABI and [an independent diagnosis for R3](golden-gate/build-e/r3-source/export/LICENSES/ATTRIBUTION.md). | [macOS27-HacktinMac](https://github.com/minhnhan-tran/macOS27-HacktinMac) |
| **[Henrique](https://github.com/henriquejsza)** | Intel Iris Xe and Dell Vostro research | [Vostro 3520](https://github.com/henriquejsza/hao-patcher/tree/vostro3520) |
| **[Trung Kiên](https://github.com/trungkiengrxer)** | Graphics and Liquid Glass research | [GoldenGateGlassBackport](https://github.com/trungkiengrxer/GoldenGateGlassBackport) |
| **[Tarek Wasfy](https://github.com/tarekwasfy01)** | Intel Xcode compatibility research | [Intel HAO Xcode](https://github.com/tarekwasfy01/Intel-Hao-Xcode27---Xcode-27-on-Intel-MacOS-26) |
| **[JulioNectar](https://github.com/JulioNectar)** | Intel Iris Xe and Hackintosh research | [XPS13 Plus](https://github.com/JulioNectar/Hackintosh-XPS13Plus-IrisXe-Tahoe) |
| **[cook0001](https://github.com/cook0001)** | Native Intel Golden Gate and Recovery research | [OpenCore-Patcher-GoldenGate](https://github.com/cook0001/OpenCore-Patcher-GoldenGate) |
| **[laobamac](https://github.com/laobamac)** | Broadcom Wi-Fi and native audio research | [Rights and sources](golden-gate/ivy-bridge-rx580/RIGHTS.md) |

### Core projects

**[Dortania](https://github.com/dortania/OpenCore-Legacy-Patcher)** · **[OpenCore](https://github.com/acidanthera/OpenCorePkg)**

See the [technical inventory](golden-gate/ivy-bridge-rx580/DEPENDENCIES.json), [hardware catalogue](golden-gate/hardware-profiles/index/external.json) and [licence notices](NOTICE.md) for versions and rights. Acknowledging a project does not imply its authors endorse Golden Gate.

<sub>This product includes software developed by Dortania and OpenCore Legacy Patcher contributors.</sub>

The [OpenAI Europe Terms of Use](https://openai.com/policies/eu-terms-of-use/) and [Anthropic Consumer Terms](https://www.anthropic.com/legal/consumer-terms) apply to AI services. Software licences remain separate.

---
<div align="center">
<strong>Golden Gate — built on HAO, developed to evolve.</strong><br/>
<sub>Independent experimental research. Not affiliated with Apple. No proprietary Apple software, macOS images, EFI configurations or SimpleBCM implementation are distributed.</sub>
</div>

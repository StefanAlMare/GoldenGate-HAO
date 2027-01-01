<div align="center">

<img src="golden-gate/images/project/hero-en.svg" width="1200" alt="Golden Gate — HAO" />

**macOS 27 on Intel computers** · An independent project built on [HAO by lythka](https://github.com/lythka/hao) · **[Română](README.ro.md)**

[USB Installer & Upgrader](#installer) · [MacBook Pro 15″](#mbp) · [Mac Pro 5,1](#mp51) · [ASUS P5Q](#core) · [ASUS P8Z77-V](#pc-asus) · [History](#user-content-history) · [Contributors](#contributors) · [Usage rights](#usage)

</div>

**Golden Gate brings recent versions of macOS to Intel computers without official support.** We test everyday tasks on real hardware, from making a video call to saving a file on a Windows drive.

<a name="installer"></a>

## 01 · USB Installer & Upgrader · Tested on real hardware

<a href="golden-gate/ivy-bridge-rx580/UPGRADE.md"><img src="golden-gate/images/project/upgrade-2731-en.svg" width="1000" alt="Successful upgrade · Golden Gate 27.3 → 27.3.1 · ASUS P8Z77-V · Data preserved" /></a>

🟢 **Our first USB upgrade.** On 31 December we chose **Upgrade** on the same 256 GB external SSD where we had installed Golden Gate five days earlier. Our USB installer took the [ASUS P8Z77-V](#pc-asus) from **27.3 (26C62) to 27.3.1 (26C91)** and kept the existing APFS Data volume with the user’s files.

<a href="golden-gate/ivy-bridge-rx580/GALLERY.md#asus-16"><img src="golden-gate/images/p8z77-v/16-Desktop-26C91.png" width="1000" alt="ASUS P8Z77-V · Golden Gate 27.3.1 (26C91) · RX 580 · 144 Hz" /></a>

<sub>After the upgrade · ASUS P8Z77-V · 26C91 · RX 580 · Metal 2 · 144 Hz · <a href="golden-gate/ivy-bridge-rx580/GALLERY.md#asus-11">Before, on 27.3</a> · <a href="golden-gate/ivy-bridge-rx580/GALLERY.md#asus-17">Xcode build in 17.5 s</a> · <a href="golden-gate/ivy-bridge-rx580/GALLERY.md#asus-19">AirDrop</a></sub>

<table>
<tr>
<td width="34%" align="center" valign="top"><a href="golden-gate/ivy-bridge-rx580/GALLERY.md#asus-12"><img src="golden-gate/images/p8z77-v/12-Upgrade.jpg" width="100%" alt="Choosing Upgrade" /></a><br/><sub>Choosing Upgrade</sub></td>
<td width="33%" align="center" valign="top"><a href="golden-gate/ivy-bridge-rx580/GALLERY.md#asus-13"><img src="golden-gate/images/p8z77-v/13-Data.jpg" width="100%" alt="Keeping the Data volume" /></a><br/><sub>Keeping the Data volume</sub></td>
<td width="33%" align="center" valign="top"><a href="golden-gate/ivy-bridge-rx580/GALLERY.md#asus-14"><img src="golden-gate/images/p8z77-v/14-Finished.jpg" width="100%" alt="33 of 33 · Complete" /></a><br/><sub>33 of 33 · Complete</sub></td>
</tr>
</table>

🟢 **From a black screen to a successful Xcode build.** On first boot, macOS was running, but the Metal compiler kept crashing before the desktop appeared. We fixed the cause in a shared component of our HAO integration. On 1 January 2027 we applied the repair separately with the SSD connected to a Mac Pro. Back on the ASUS, the desktop appeared and Xcode completed a build. The Logitech C930e camera, Weather and MacPorts worked too. [Results after the final restart](#user-content-installer-030)

🟢 **Two installations and one upgrade, all with manual steps.** We installed 27.3 on the ASUS on 26 December. On 29 December we installed the same version on the internal SSD of a [Mac Pro 5,1](#mp51) with two Xeon processors without AVX. It was the first genuine Mac we installed from our USB drive.

🟡 **Before the first public alpha** we plan to upgrade the [MacBook Pro 9,1](#mbp), the [Mac Pro 5,1](#mp51) and the [ASUS P5Q](#core), a Core 2 Hackintosh without AVX. If those tests succeed and the safety checks are complete, we’ll release the alpha. [How the app will work](#user-content-installer-028)

> **Do not use the installer on a physical drive.** The version we tested is private. **UPGRADE in versions 917 and 918 can erase user data.** We still need to verify unattended installation, startup disk selection and full recovery on physical hardware.

[Upgrade report](golden-gate/ivy-bridge-rx580/UPGRADE.md) · [4 photos and 4 screenshots](golden-gate/ivy-bridge-rx580/GALLERY.md#asus-12) · [ASUS P8Z77-V installation](golden-gate/ivy-bridge-rx580/GALLERY.md#asus-01) · [Mac Pro installation](golden-gate/mac-pro-5-1-w5100/INSTALL.md) · [Test results](golden-gate/installer/README.md) · [Timeline](golden-gate/installer/CHRONOLOGY.md) · [Records 001–030](#user-content-history-usb)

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

<a name="mbp-next"></a>During testing we disabled AMFI and Authenticated Root and reduced SIP protection. A USB installation and an upgrade on this Mac still need separate tests. [Upgrade plan](#user-content-installer-027)

[11 screenshots from November](golden-gate/GALLERY.md) · [S26 evidence](golden-gate/build-e/s26-source/EVIDENCE.json) · [Hardware](golden-gate/hardware-profiles/apple/MacBookPro9,1.md) · [S26 results](golden-gate/build-e/s26-source/README.md) · [History](golden-gate/build-e/s26-source/HISTORY.md) · [Patches](golden-gate/build-e/s26-source/PATCHES.md) · [Build guide](golden-gate/build-e/s26-source/BUILD.md) · [Records 01–69](#user-content-history-mbp)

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
**macOS 27.3 (26C62)** · OpenCore · HAO · OCLP 3.0.0 · [OCLP specifies PSP 2.0.12](https://github.com/dortania/OpenCore-Legacy-Patcher/blob/bc1650174849c0ff09a462b8bf1e997524d27d13/opencore_legacy_patcher/constants.py)

🟢 **Confirmed in daily use.** The owner reports that this Mac runs as well as it does on Tahoe. We confirmed flicker-free Metal graphics, Weather, USB, Wi-Fi, Bluetooth, Messages, FaceTime audio, AirDrop and Apple Watch unlock.

After restarting the Mac, we ran `swift test` on the installed system. Both tests passed, one with XCTest and one with Swift Testing. Find My still stops occasionally. The camera, microphone and upgrade have not been tested. [Upgrade plan](#user-content-installer-027)

[5 screenshots](golden-gate/images/macpro51/README.md) · [Hardware and results](golden-gate/mac-pro-5-1-w5100/README.md) · [USB installation](golden-gate/mac-pro-5-1-w5100/INSTALL.md) · [9 repairs](golden-gate/mac-pro-5-1-w5100/REPAIRS.md) · [Evidence](golden-gate/mac-pro-5-1-w5100/EVIDENCE.json) · [Register](golden-gate/mac-pro-5-1-w5100/REGISTRY-DELTA.json) · [Build guide](golden-gate/mac-pro-5-1-w5100/BUILD.md) · [Hardware profile](golden-gate/hardware-profiles/apple/MacPro5,1-2xE5645-W5100.json) · [Records MP-1–MP-9 and MP-W1](#user-content-history-mp51)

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

<a name="core-next"></a>We reinstalled R9. We still need to check startup with this version, receiving files over AirDrop and USB 1.1 accessories. [Upgrade plan](#user-content-installer-027)

[R11 evidence](golden-gate/core2/r11-source/EVIDENCE.json) · [Hardware](golden-gate/core2/PROFILE.json) · [Disk layout](golden-gate/core2/INSTALLATION-LAYOUT.md) · [Tests and limits](golden-gate/core2/r11-source/STATUS.md) · [History](golden-gate/core2/CHRONOLOGY.md) · [Build guide](golden-gate/core2/r11-source/BUILD.md) · [102 public records](#user-content-history-p5q)

<a name="pc-asus"></a>

<h4><a href="golden-gate/ivy-bridge-rx580/README.md"><img src="golden-gate/images/project/system-p8z77-v.svg" width="1000" alt="ASUS P8Z77-V · Ivy Bridge" /></a></h4>

<sub>Installation and desktop on 27.3 · <a href="golden-gate/ivy-bridge-rx580/GALLERY.md#asus-12">Photos of the upgrade to 27.3.1</a></sub>

<table>
<tr>
<td width="34%" align="center" valign="top"><a href="golden-gate/ivy-bridge-rx580/GALLERY.md#asus-05"><img src="golden-gate/images/p8z77-v/05-Setup-Assistant.jpg" width="100%" alt="macOS setup" /></a><br/><sub>macOS setup</sub></td>
<td width="33%" align="center" valign="top"><a href="golden-gate/ivy-bridge-rx580/GALLERY.md#asus-08"><img src="golden-gate/images/p8z77-v/ASUS-02-Wi-Fi.webp" width="100%" alt="Weather and Wi-Fi" /></a><br/><sub>Weather and Wi-Fi</sub></td>
<td width="33%" align="center" valign="top"><a href="golden-gate/ivy-bridge-rx580/GALLERY.md#asus-11"><img src="golden-gate/images/p8z77-v/ASUS-05-Hardware.webp" width="100%" alt="Radeon RX 580 · 144 Hz" /></a><br/><sub>Radeon RX 580 · 144 Hz</sub></td>
</tr>
</table>

**Intel Z77** · Core i7-3770K · 16 GB DDR3 · Radeon RX 580 8 GB · 256 GB external USB SSD<br/>
**macOS 27.3.1 (26C91)** · HAO · OCLP 3.0.0 · [OCLP specifies PSP 2.0.12](https://github.com/dortania/OpenCore-Legacy-Patcher/blob/bc1650174849c0ff09a462b8bf1e997524d27d13/opencore_legacy_patcher/constants.py)

🟢 **ASUS P8Z77-V · Testing completed for 27.3.1 on 1 January 2027.** After the final restart, the owner played 4K YouTube videos in Safari and Firefox at the same time, with Messages and Xcode open. He built a project and confirmed Apple Watch unlock. Testing on this PC will resume with the next macOS upgrade.

**Ten repairs across two versions.** Six on 27.3 and [four more on 27.3.1](#user-content-pc-7). The [Firefox fix](#user-content-pc-8) reduces protection across the system. [AirDrop confirmed an outgoing transfer](golden-gate/ivy-bridge-rx580/GALLERY.md#asus-19). Receiving on the ASUS and FaceTime video calls still need testing.

**On 27.3** we checked Metal at 144 Hz, USB 2, Wi-Fi, Bluetooth, Safari, Chrome, sign-in to Messages and FaceTime, and Apple Watch unlock after wake. **Do not use the withdrawn PC-4 mount adapter.** We installed the Mac Pro replacement on 27.3.1. Mounting at cold boot still needs testing.

[Upgrade and repairs](golden-gate/ivy-bridge-rx580/UPGRADE.md) · [10 photos and 9 screenshots](golden-gate/ivy-bridge-rx580/GALLERY.md) · [Hardware and results](golden-gate/ivy-bridge-rx580/README.md) · [Repairs](golden-gate/ivy-bridge-rx580/REPAIRS.md) · [Evidence for both versions](golden-gate/ivy-bridge-rx580/EVIDENCE.json) · [27.3 and 27.3.1 build guide](golden-gate/ivy-bridge-rx580/BUILD.md) · [Register](golden-gate/ivy-bridge-rx580/REGISTRY-DELTA.json) · [Hardware profile](golden-gate/hardware-profiles/hackintosh/ASUS-Z77-i7-3770K-RX580.json) · [Records PC-1–PC-10](#user-content-history-p8z77)

---

<a name="construieste"></a>

**Documentation** · [Hardware catalog](golden-gate/hardware-profiles/README.md) · [Sources and evidence](golden-gate/TECHNICAL-INDEX.md) · [Build guide](golden-gate/BUILD-GUIDE.md) · [Galleries · 4 computers](#user-content-galleries) · [Project history](golden-gate/PROJECT-JOURNEY.md) · [Guides by computer](#user-content-guides)

<sub>OCLP = OpenCore Legacy Patcher · PSP = PatcherSupportPkg. The versions identify the reference sources for each computer.</sub>

<a name="history"></a>

<details>
<summary>Test history and numbered records</summary>

🟢 Confirmed in the test · 🟡 Under review · 🔴 Unresolved · 🔵 Source or separate test · ⚪ Historical or deferred

We track USB installation, updates to Golden Gate components and macOS upgrades separately. A repair confirmed on one computer gives us a starting point for others. Each result applies to the version, operation and hardware tested.

[Installer and upgrades](#user-content-history-usb) · [MacBook Pro](#user-content-history-mbp) · [Mac Pro 5,1](#user-content-history-mp51) · [ASUS P5Q](#user-content-history-p5q) · [ASUS P8Z77-V](#user-content-history-p8z77) · [Guides and galleries](#user-content-guides)

**1 January 2027 · Four computers, two USB installations and one assisted upgrade.**

**27.2.1 (26B131)** · We moved the development system from USB to the internal SATA drive on the [MacBook Pro](#mbp). We installed Golden Gate alongside Tahoe on the [ASUS P5Q](#core) using a different method. R8 remains the last confirmed boot.

**27.3 (26C62)** · We used our USB installer to reach the desktop on the [ASUS P8Z77-V](#pc-asus) with an external SSD, then on the [Mac Pro 5,1](#mp51) with its internal SSD. Both installations required manual steps.

**27.3.1 (26C91)** · We went from the [virtual machine test](#user-content-installer-023) to the [ASUS P8Z77-V upgrade](#user-content-installer-025). The data stayed on the same volume. The [1 January repair](#user-content-installer-026) restored the desktop. The [final check](#user-content-installer-030) concluded testing on this PC for 27.3.1.

[Pending on MacBook Pro](#user-content-mbp-next) · [Pending on the P5Q](#user-content-core-next) · [System upgrade](#user-content-installer-016) · [ASUS result](golden-gate/ivy-bridge-rx580/UPGRADE.md) · [Next computers](#user-content-installer-027)

<details>
<summary>USB installation and upgrades · Two installations and the first physical upgrade · 001–030</summary>

<a name="history-usb"></a>

**Installing from USB.** We first succeeded on a Hackintosh with AVX, then on a genuine Mac without AVX. Records 001–020 cover the early stages and what we learned later. [Records 021–024](#user-content-installer-021) cover the tests of 26–30 December. [Records 025–028](#user-content-installer-025) connect the upgrade, the display repair and the next tests. [Records 029–030](#user-content-installer-029) cover USB startup and the final check on the ASUS.

**Do not use the private installer on a physical drive.** Unattended installation, startup disk selection and full recovery on physical hardware still need verification. [Data loss warning](#installer).

[27.3 → 27.3.1 report](golden-gate/ivy-bridge-rx580/UPGRADE.md) · [Current status](golden-gate/installer/README.md) · [Installer timeline](golden-gate/installer/CHRONOLOGY.md) · [What we tested in E3](golden-gate/installer/e3-source/STATUS.md) · [Build and verification](golden-gate/installer/e3-source/BUILD.md) · [Hardware catalog](golden-gate/hardware-profiles/index/README.md)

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

**First startup, recovery and disk safety in E2 and E3**

<table>
<tr>
<td width="50%" valign="top"><a name="installer-005"></a><strong>First startup and setup</strong> <sub>· 005 · E2 · alpha.914</sub><br/><strong>⚪ E2 result</strong><br/><br/>In E2 we used a separate copy of OpenCore. After setup stalled at Liquid Glass we restarted manually and reached the desktop. In E3 setup stalled on its last screen.<br/><br/><sub><a href="golden-gate/installer/e2-source/STATUS.md">E2 results</a> · <a href="golden-gate/installer/e2-source/EVIDENCE.json">Evidence</a> · <a href="#user-content-installer-018">018</a></sub></td>
<td width="50%" valign="top"><a name="installer-006"></a><strong>Recovering the system</strong> <sub>· 006 · E2 · alpha.914</sub><br/><strong>⚪ Recovery in E2</strong><br/><br/>Recovery on the virtual disk brought us back to login but offered to reinstall Tahoe. Later we tested recovery after an interruption in a VM. Full recovery from the drive remains open.<br/><br/><sub><a href="golden-gate/installer/e2-source/STATUS.md">E2 results</a> · <a href="golden-gate/installer/e2-source/EVIDENCE.json">Evidence</a> · <a href="#user-content-installer-023">023</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="installer-007"></a><strong>Protecting other drives</strong> <sub>· 007 · E3</sub><br/><strong>🟡 Under review</strong><br/><br/>An earlier tool unmounted volumes outside the test. The two simulations that failed in E2 now pass in E3. We still need to verify protection on physical drives.<br/><br/><sub><a href="golden-gate/installer/e2-source/tests/ownership_test.go">Safety test</a> · <a href="golden-gate/installer/e3-source/STATUS.md">E3 results</a></sub></td>
<td width="50%" valign="top"><a name="installer-008"></a><strong>Checking the plan</strong> <sub>· 008 · E3</sub><br/><strong>🔵 Source or separate test</strong><br/><br/>In E3 the installer requires an accepted plan before writing. We’re checking whether the confirmation message covers every change it can make.<br/><br/><sub><a href="golden-gate/installer/e3-source/sources/e2-to-e3.patch">E3 source</a> · <a href="golden-gate/installer/e3-source/EVIDENCE.json">Evidence</a> · <a href="#user-content-installer-019">019</a> · <a href="#user-content-installer-025">025</a></sub></td>
</tr>
</table>

**What each computer needs**

<table>
<tr>
<td width="50%" valign="top"><a name="installer-009"></a><strong>15-inch MacBook Pro</strong> <sub>· 009</sub><br/><strong>🟡 Under review</strong><br/><br/>The simulated plan includes both Intel and NVIDIA graphics. We still need to verify what Recovery detects on the Mac and how the installer selects components for both GPUs.<br/><br/><sub><a href="golden-gate/hardware-profiles/apple/MacBookPro9,1.md">Hardware profile</a> · <a href="golden-gate/installer/e2-source/EVIDENCE.json">Evidence</a> · <a href="#user-content-history-mbp">SATA result</a> · <a href="#user-content-installer-027">027</a></sub></td>
<td width="50%" valign="top"><a name="installer-010"></a><strong>Core 2 Hackintosh</strong> <sub>· 010</sub><br/><strong>🔵 Source or separate test</strong><br/><br/>In simulation the installer identified the ASUS P5Q and rejected the plan. The processor lacks instructions required by the standard HAO runtime. The Core 2 version needs its own installer test.<br/><br/><sub><a href="golden-gate/installer/r4.1-source/STATUS.md">Source tests</a> · <a href="golden-gate/installer/e2-source/EVIDENCE.json">Evidence</a> · <a href="#user-content-history-p5q">P5Q result</a> · <a href="#user-content-installer-027">027</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="installer-011"></a><strong>Startup files</strong> <sub>· 011 · E3</sub><br/><strong>🟡 Results on two systems</strong><br/><br/>In E3, building the shared library cache on the target and adapting two graphics fixes were still pending. We later rebuilt the cache on both 27.3 systems. We used different mount adapters. The ASUS now has the newer adapter on 27.3.1.<br/><br/><sub><a href="golden-gate/installer/e3-source/STATUS.md">What remains to verify</a> · <a href="golden-gate/installer/e3-source/REGISTRY-DELTA.json">Evidence</a> · <a href="#user-content-pc-4">PC-4</a> · <a href="#user-content-mp-7">MP-7</a></sub></td>
<td width="50%" valign="top"><a name="installer-012"></a><strong>Physical USB</strong> <sub>· 012</sub><br/><strong>🟢 Two assisted installations</strong><br/><br/>The ASUS P8Z77-V booted from its external SSD and the Mac Pro 5,1 from its internal SSD. We used the USB drive to install both systems.<br/><br/><sub><a href="golden-gate/ivy-bridge-rx580/README.md">ASUS P8Z77-V</a> · <a href="golden-gate/ivy-bridge-rx580/EVIDENCE.json">Evidence</a> · <a href="golden-gate/mac-pro-5-1-w5100/INSTALL.md">Mac Pro 5,1</a> · <a href="#user-content-installer-021">021</a> · <a href="#user-content-installer-024">024</a> · <a href="#user-content-installer-025">025</a></sub></td>
</tr>
</table>

**Installing alongside another system, updates and upgrades**

<table>
<tr>
<td width="50%" valign="top"><a name="installer-013"></a><strong>Dedicated partition</strong> <sub>· 013</sub><br/><strong>⚪ Historical or deferred</strong><br/><br/>On Core 2 we installed Golden Gate alongside Tahoe using a different method. We’ll test whether the USB installer can use just the selected partition with its own APFS container.<br/><br/><sub><a href="golden-gate/core2/INSTALLATION-LAYOUT.md">Core 2 test</a> · <a href="golden-gate/installer/README.md">Installer design</a> · <a href="#user-content-history-p5q">ASUS P5Q</a> · <a href="#user-content-installer-028">028</a></sub></td>
<td width="50%" valign="top"><a name="installer-014"></a><strong>Shared APFS container</strong> <sub>· 014</sub><br/><strong>⚪ Historical or deferred</strong><br/><br/>We’ll test installation into a new volume group alongside an existing system. We’ll check that the original system still boots and its data stays intact.<br/><br/><sub><a href="golden-gate/installer/README.md">Installer design</a> · <a href="golden-gate/governance/ARCHITECTURE.md">Architecture</a> · <a href="#user-content-installer-028">028</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="installer-015"></a><strong>Updating Golden Gate</strong> <sub>· 015</sub><br/><strong>🟡 Under review</strong><br/><br/>A Golden Gate component update keeps the macOS version unchanged. Checking apps, accounts, files and settings after an update and rollback is separate from the reinstall test.<br/><br/><sub><a href="golden-gate/installer/README.md">Installer design</a> · <a href="golden-gate/governance/ROADMAP.md">Test plan</a> · <a href="#user-content-installer-023">023</a></sub></td>
<td width="50%" valign="top"><a name="installer-016"></a><strong>Upgrading macOS</strong> <sub>· 016</sub><br/><strong>🟢 First test on the ASUS</strong><br/><br/>The USB upgrade to 27.3.1 preserved the Data volume. Restoring the display took a separate repair. Full recovery after a completed upgrade and Apple’s built-in Software Update still need testing.<br/><br/><sub><a href="golden-gate/installer/README.md">Installer</a> · <a href="golden-gate/governance/ROADMAP.md">Plan</a> · <a href="#user-content-installer">Warning</a> · <a href="#user-content-installer-025">025</a> · <a href="#user-content-installer-026">026</a> · <a href="#user-content-installer-030">030</a></sub></td>
</tr>
</table>

**macOS 27.3 in a virtual machine and the hardware catalog**

<table>
<tr>
<td width="50%" valign="top"><a name="installer-017"></a><strong>Installation from Recovery</strong> <sub>· 017 · E3</sub><br/><strong>⚪ E3 result</strong><br/><br/>We selected Golden Gate in Recovery. To complete the virtual installation we added the missing libffi library by hand. The Mac Pro required different steps in Terminal.<br/><br/><sub><a href="golden-gate/installer/e3-source/docs/E7-915-LISTA.md">Recovery trial</a> · <a href="golden-gate/installer/e3-source/BUILD.md">Build and verification</a> · <a href="#user-content-installer-024">024</a></sub></td>
<td width="50%" valign="top"><a name="installer-018"></a><strong>The last setup screen</strong> <sub>· 018 · E3</sub><br/><strong>🔴 Stalled in E3</strong><br/><br/>Setup Assistant created the account, then stalled on the last screen. Trial repairs and a manual restart got us to the desktop. Both physical installs required intervention.<br/><br/><sub><a href="golden-gate/installer/e3-source/STATUS.md">E3 results</a> · <a href="golden-gate/installer/e3-source/EVIDENCE.json">Evidence</a> · <a href="#user-content-installer-012">012</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="installer-019"></a><strong>Startup disk selection</strong> <sub>· 019 · E3</sub><br/><strong>🔴 Selection still unverified</strong><br/><br/>The E3 code could change the startup disk even when the confirmation said it would keep the selection. Booting both computers did not test that choice.<br/><br/><sub><a href="golden-gate/installer/e3-source/sources/e2-to-e3.patch">E3 source</a> · <a href="golden-gate/installer/e3-source/REGISTRY-DELTA.json">Evidence</a> · <a href="#user-content-installer-008">008</a></sub></td>
<td width="50%" valign="top"><a name="installer-020"></a><strong>Identifying the computer</strong> <sub>· 020</sub><br/><strong>🔵 Source or separate test</strong><br/><br/>The catalog covers 121 Intel Mac models and 16 additional variants. Nine physical profiles describe specific configurations, including the P8Z77-V and Mac Pro 5,1. Automatic activation is off.<br/><br/><sub><a href="golden-gate/hardware-profiles/index/README.md">Hardware catalog</a> · <a href="golden-gate/hardware-profiles/index/index.json">Data and checks</a> · <a href="golden-gate/hardware-profiles/CATALOG.json">Profiles</a></sub></td>
</tr>
</table>

**26–30 December 2026 · From the virtual machine to two SSDs**

<table>
<tr>
<td width="50%" valign="top"><a name="installer-021"></a><strong>26–28 December · First desktop after USB installation</strong> <sub>· 021</sub><br/><strong>🟢 ASUS P8Z77-V · 27.3</strong><br/><br/>We installed on a 256 GB external SSD. After setup we repaired USB 2, graphics and Apple services. We checked Apple Watch unlock after waking the PC.<br/><br/><sub><a href="#user-content-history-p8z77">Six repairs</a> · <a href="golden-gate/ivy-bridge-rx580/GALLERY.md#asus-01">Photos</a> · <a href="golden-gate/ivy-bridge-rx580/EVIDENCE.json">Evidence</a> · <a href="#user-content-installer-025">025</a></sub></td>
<td width="50%" valign="top"><a name="installer-022"></a><strong>29 December · One installer</strong> <sub>· 022</sub><br/><strong>🟡 In development</strong><br/><br/>We are developing one USB installer for genuine Macs and Hackintoshes, with and without AVX. Actual hardware determines the repairs. The catalog includes hardware reported by HAO contributors. Each report covers only the configuration tested.<br/><br/><sub><a href="golden-gate/installer/README.md">Approach</a> · <a href="#user-content-installer-009">009</a> · <a href="#user-content-installer-010">010</a> · <a href="#user-content-installer-020">020</a> · <a href="#user-content-installer-028">028</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="installer-023"></a><strong>29–31 December · Virtual machine tests</strong> <sub>· 023</sub><br/><strong>🟢 Reinstall, recovery and upgrade</strong><br/><br/>We reinstalled the same version and checked recovery after interruption. We then upgraded from 27.3 to 27.3.1 with test data. Full recovery on real hardware remains untested.<br/><br/><sub><a href="golden-gate/installer/CHRONOLOGY.md">Timeline</a> · <a href="#user-content-installer-006">006</a> · <a href="#user-content-installer-015">015</a> · <a href="#user-content-installer-016">016</a> · <a href="#user-content-installer-025">025</a></sub></td>
<td width="50%" valign="top"><a name="installer-024"></a><strong>29–30 December · First genuine Mac</strong> <sub>· 024</sub><br/><strong>🟢 Mac Pro 5,1 · 27.3</strong><br/><br/>We used Terminal in Recovery and the owner’s EFI to install from USB onto the 121 GB internal Apple SSD. After restart, XCTest and Swift Testing passed on the installed system.<br/><br/><sub><a href="golden-gate/mac-pro-5-1-w5100/INSTALL.md">Installation steps</a> · <a href="#user-content-history-mp51">Nine repairs</a> · <a href="#user-content-mp-9">MP-9</a> · <a href="#user-content-installer-027">027</a></sub></td>
</tr>
</table>

**31 December 2026 – 1 January 2027 · Our first macOS upgrade on real hardware and what comes next**

<table>
<tr>
<td width="50%" valign="top"><a name="installer-025"></a><strong>31 December · The same SSD</strong> <sub>· 025</sub><br/><strong>🟢 27.3 → 27.3.1 · Data preserved</strong><br/><br/>After four interrupted attempts, we completed the upgrade on the existing APFS volume group. Each time an attempt stopped, the previous system stayed in place or was restored. The screen stayed black on the first 27.3.1 boot.<br/><br/><sub><a href="golden-gate/ivy-bridge-rx580/UPGRADE.md">Report</a> · <a href="golden-gate/ivy-bridge-rx580/GALLERY.md#asus-12">Photos</a> · <a href="#user-content-installer-021">021</a> · <a href="#user-content-installer-026">026</a></sub></td>
<td width="50%" valign="top"><a name="installer-026"></a><strong>1 January · Display restored</strong> <sub>· 026</sub><br/><strong>🟢 ASUS desktop · 26C91</strong><br/><br/>We corrected how a shared part of our HAO integration called system services. The error could affect other Metal GPUs. We confirmed the repair on the RX 580. The Mac Pro display issue had different symptoms.<br/><br/><sub><a href="golden-gate/ivy-bridge-rx580/UPGRADE.md">Result</a> · <a href="#user-content-mbp-45">MacBook Pro precedent · 45</a> · <a href="#user-content-mp-w1">MP-W1</a> · <a href="golden-gate/ivy-bridge-rx580/GALLERY.md#asus-16">Desktop 26C91</a> · <a href="#user-content-pc-7">PC-7</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="installer-027"></a><strong>Next three systems</strong> <sub>· 027</sub><br/><strong>🟡 Planned upgrades</strong><br/><br/>Two genuine Macs and a Hackintosh are next. The MacBook Pro has two GPUs. The Mac Pro and the ASUS P5Q have processors without AVX. Confirming the R9 boot on the P5Q remains a separate task.<br/><br/><sub><a href="#user-content-history-mbp">MacBook Pro</a> · <a href="#user-content-history-mp51">Mac Pro</a> · <a href="#user-content-history-p5q">P5Q</a> · <a href="#user-content-installer-022">022</a></sub></td>
<td width="50%" valign="top"><a name="installer-028"></a><strong>One app</strong> <sub>· 028</sub><br/><strong>🟡 Plans for the alpha and beyond</strong><br/><br/>Choose the version and options, create a USB drive, then boot from it to install or upgrade. We plan to add repairs and feedback to the same app. Later we want to let you boot the installer from a partition or an APFS volume without an external USB drive.<br/><br/><sub><a href="golden-gate/installer/README.md">Design</a> · <a href="#user-content-installer-003">003</a> · <a href="#user-content-installer-013">013</a> · <a href="#user-content-installer-014">014</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="installer-029"></a><strong>Booting the USB drive with the PC’s EFI</strong> <sub>· 029</sub><br/><strong>🟢 Confirmed on the ASUS</strong><br/><br/>Two Golden Gate extensions also loaded in the Tahoe-based installer. After the owner restricted them to kernel version 27 and later, the installer booted.<br/><br/><sub><a href="golden-gate/ivy-bridge-rx580/EFI/README.md">EFI example</a> · <a href="#user-content-pc-1">PC-1</a> · <a href="#user-content-installer-025">025</a></sub></td>
<td width="50%" valign="top"><a name="installer-030"></a><strong>1 January · After the final restart</strong> <sub>· 030</sub><br/><strong>🟢 27.3.1 · Final check complete</strong><br/><br/>After the upgrade we fixed the display, Firefox, cache access and an Xcode service. At 19:07 the owner confirmed the result on the ASUS. These repairs were separate from the USB upgrade.<br/><br/><sub><a href="#user-content-installer-026">026</a> · <a href="#user-content-pc-7">PC-7–PC-10</a> · <a href="golden-gate/ivy-bridge-rx580/UPGRADE.md">Report</a> · <a href="golden-gate/ivy-bridge-rx580/EVIDENCE.json">Evidence</a></sub></td>
</tr>
</table>

</details>

<details>
<summary>15-inch MacBook Pro · From USB to SATA · 69 interventions</summary>

<a name="history-mbp"></a>

**MacBookPro9,1 · macOS Golden 27.2.1 (26B131) · HAO L18 (e0422273) · OCLP 3.0.0 (b36abba) · PSP 2.0.9**

**S23 → S24** · We moved the development system from USB to internal SATA. In S24 we restored the network diagnostics service and explicitly recorded the Wi-Fi fix. The count rose from 68 to 69.

**20 December · S25 → Cryptex S5** · We restored Spotlight and video call services. Three changes moved into the cache and we restored the original Build E version of CoreWiFi.

**21 December · S26** · We confirmed FaceTime and VoiceOver Utility. All 42 post-boot and 41 closing checks passed. The two sets overlap. We closed the investigation on this Mac.

**The 69 interventions** · 55 in HAO, 11 in Cryptex and 3 on the Data volume. There are 68 distinct identifiers. [08](#user-content-mbp-08) and [68](#user-content-mbp-68) protect different components that open Metal archives.

**Connection to the installer** · Moving the system to SATA and testing both GPUs informed the [plan for this Mac](#user-content-installer-009). A clean installation, component update, macOS upgrade and physical recovery each need separate tests. [Next stage](#user-content-installer-027)

[Full history](golden-gate/build-e/s26-source/HISTORY.md) · [Build and verify](golden-gate/build-e/s26-source/BUILD.md) · [Sources and evidence](golden-gate/build-e/s26-source/PATCHES.md) · [S26 register](golden-gate/build-e/s26-source/REGISTRY.json) · [MacBook Pro](#user-content-mbp) · [Find My · earlier observation](golden-gate/build-e/s26-source/HISTORY.md#mbp-053)

<details>
<summary><strong>01–24 · Launching Xcode tools → Metal feature translation</strong></summary>

<table>
<tr>
<td width="50%" valign="top"><a name="mbp-01"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p01">Launching Xcode tools</a></strong> <sub>· 01</sub><br/><sub>HAO · libhao</sub><br/><br/>Lets xcrun start Xcode tools on Intel.<br/><br/><sub>See also <a href="#user-content-core-090">ASUS P5Q</a> · <a href="#user-content-mp-9">MP-9</a></sub></td>
<td width="50%" valign="top"><a name="mbp-02"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p02">Library versions</a></strong> <sub>· 02</sub><br/><sub>HAO · libhao</sub><br/><br/>Reports the versions of libraries loaded by dyld to apps that request them.</td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-03"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p03">DYLD environment variables</a></strong> <sub>· 03</sub><br/><sub>HAO · libhao</sub><br/><br/>Applies the native build tools’ DYLD rules to translated processes.</td>
<td width="50%" valign="top"><a name="mbp-04"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p04">Share menu</a></strong> <sub>· 04</sub><br/><sub>HAO · libhao</sub><br/><br/>Corrects the argument order so the shortcut menu can display sharing options.</td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-05"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p05">Missing optional classes</a></strong> <sub>· 05</sub><br/><sub>HAO · libhao</sub><br/><br/>Returns a null value for classes missing on Intel so background downloads can continue.</td>
<td width="50%" valign="top"><a name="mbp-06"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p06">Starting ARM programs</a></strong> <sub>· 06</sub><br/><sub>HAO · libhao</sub><br/><br/>Routes ARM launch requests through HAO for tools such as Python and system diagnostics.</td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-07"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p07">Camera in FaceTime and Photo Booth</a></strong> <sub>· 07</sub><br/><sub>HAO · Metal ingress</sub><br/><br/>Protects WindowServer when the camera starts so the display stays active.</td>
<td width="50%" valign="top"><a name="mbp-08"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p08">Metal archives for other GPUs</a></strong> <sub>· 08</sub><br/><sub>Cryptex · Metal adapter in the dyld cache</sub><br/><br/>Lets Dock and Safari reject an archive built for another GPU without quitting.</td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-09"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p09">Control Center</a></strong> <sub>· 09</sub><br/><sub>HAO · definitions on the Data volume</sub><br/><br/>Provides the interface descriptions for sliders and function keys.</td>
<td width="50%" valign="top"><a name="mbp-10"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p10">Opening Weather</a></strong> <sub>· 10</sub><br/><sub>HAO · definitions on the Data volume</sub><br/><br/>Describes the WeatherKit data layout the app needs at launch.</td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-11"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p11">Interface direction</a></strong> <sub>· 11</sub><br/><sub>HAO · definitions on the Data volume</sub><br/><br/>Corrects reversed sliders and misplaced menu bar icons.</td>
<td width="50%" valign="top"><a name="mbp-12"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p12">Swift asynchronous results</a></strong> <sub>· 12</sub><br/><sub>HAO · libhao</sub><br/><br/>Converts generic results used by AirDrop and the sharing service.</td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-13"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p13">Empty Swift errors</a></strong> <sub>· 13</sub><br/><sub>HAO · libhao</sub><br/><br/>Preserves a null error value across ARM and Intel calls made by AirDrop.</td>
<td width="50%" valign="top"><a name="mbp-14"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p14">Dock interface definitions</a></strong> <sub>· 14</sub><br/><sub>HAO · definitions on the Data volume</sub><br/><br/>Connects Dock and SkyLight to the interface definitions prepared for this macOS build.</td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-15"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p15">Metal calls from translated apps</a></strong> <sub>· 15</sub><br/><sub>HAO · Metal ingress</sub><br/><br/>Adapts graphics requests for the Intel HD 4000 and NVIDIA GT 650M drivers.</td>
<td width="50%" valign="top"><a name="mbp-16"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p16">Weather animations</a></strong> <sub>· 16</sub><br/><sub>HAO · K1 graphics module</sub><br/><br/>Prepares textures and weather effects for the MacBook’s two GPUs.</td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-17"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p17">Texture creation</a></strong> <sub>· 17</sub><br/><sub>HAO · K1 graphics module</sub><br/><br/>Converts unsupported texture requests into a form the older drivers can create.</td>
<td width="50%" valign="top"><a name="mbp-18"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p18">OpenGL and OpenCL drivers</a></strong> <sub>· 18</sub><br/><sub>Cryptex · Metal adapter in the dyld cache</sub><br/><br/>Prevents calls to the graphics driver’s cleanup routines after the driver has been unloaded.</td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-19"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p19">Depth and stencil buffers</a></strong> <sub>· 19</sub><br/><sub>HAO · K1 graphics module</sub><br/><br/>Combines two rendering formats so the GPU can draw the Weather map.</td>
<td width="50%" valign="top"><a name="mbp-20"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p20">CPU access to textures</a></strong> <sub>· 20</sub><br/><sub>HAO · K1 graphics module</sub><br/><br/>Uses the GPU for transfers when the CPU cannot read or write a texture directly.</td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-21"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p21">Spotlight search</a></strong> <sub>· 21</sub><br/><sub>Cryptex S5 · dyld cache</sub><br/><br/>Handles a missing Objective-C value on Intel so the search service can keep running.</td>
<td width="50%" valign="top"><a name="mbp-22"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p22">Graphics memory synchronization</a></strong> <sub>· 22</sub><br/><sub>HAO · K1 and Metal ingress</sub><br/><br/>Keeps the CPU and discrete GPU copies of graphics data in sync.</td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-23"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p23">NVIDIA acceleration in translated apps</a></strong> <sub>· 23</sub><br/><sub>HAO · identity and K1</sub><br/><br/>Lets processes running through HAO use Metal on the GT 650M.</td>
<td width="50%" valign="top"><a name="mbp-24"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p24">Metal feature translation</a></strong> <sub>· 24</sub><br/><sub>HAO · Metal lowerer</sub><br/><br/>Converts newer Metal operations into instructions the older drivers understand.</td>
</tr>
</table>

</details>

<details>
<summary><strong>25–48 · ARM-only Xcode apps → ASTC textures</strong></summary>

<table>
<tr>
<td width="50%" valign="top"><a name="mbp-25"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p25">ARM-only Xcode apps</a></strong> <sub>· 25</sub><br/><sub>Data · Xcode apps</sub><br/><br/>Adds an Intel launch component so Finder can open the affected apps.</td>
<td width="50%" valign="top"><a name="mbp-26"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p26">FAT32 and exFAT mounting</a></strong> <sub>· 26</sub><br/><sub>Data · mount settings</sub><br/><br/>Selects the compatible system driver for FAT and exFAT drives and partitions.</td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-27"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p27">NTFS and BOOTCAMP volumes</a></strong> <sub>· 27</sub><br/><sub>Data · NTFS service and ntfs-3g</sub><br/><br/>Uses ntfs-3g and keeps a volume read-only when Windows has cached pending changes.<br/><br/><sub>See also <a href="#user-content-core-089">089</a> · <a href="#user-content-mp-7">MP-7</a></sub></td>
<td width="50%" valign="top"><a name="mbp-28"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p28">Metal in native Intel apps</a></strong> <sub>· 28</sub><br/><sub>Cryptex · Metal adapter in the dyld cache</sub><br/><br/>Exposes the functions Safari and other Intel apps use to find the GPUs.</td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-29"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p29">NVIDIA in native processes</a></strong> <sub>· 29</sub><br/><sub>Cryptex · Metal adapter in the dyld cache</sub><br/><br/>Lets Safari and login services use the GT 650M directly.</td>
<td width="50%" valign="top"><a name="mbp-30"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p30">Optional import logging</a></strong> <sub>· 30</sub><br/><sub>HAO · libhao</sub><br/><br/>Suppresses repetitive messages for symbols that are optional by design.</td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-31"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p31">C++ strings and vectors</a></strong> <sub>· 31</sub><br/><sub>HAO · libhao</sub><br/><br/>Converts strings and vectors when ARM apps call Intel libraries.</td>
<td width="50%" valign="top"><a name="mbp-32"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p32">C++ type identity</a></strong> <sub>· 32</sub><br/><sub>HAO · libhao</sub><br/><br/>Lets exceptions and dynamic casts recognize a shared type across libraries.</td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-33"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p33">Swift data layouts</a></strong> <sub>· 33</sub><br/><sub>HAO · libhao</sub><br/><br/>Corrects how Swift types are initialized to prevent startup hangs.</td>
<td width="50%" valign="top"><a name="mbp-34"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p34">3D model previews</a></strong> <sub>· 34</sub><br/><sub>HAO · libhao</sub><br/><br/>Keeps OpenUSD components together under HAO. Some USDZ files remain unsupported.</td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-35"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p35">Reading Objective-C classes</a></strong> <sub>· 35</sub><br/><sub>HAO · libhao</sub><br/><br/>Uses the runtime’s address mask to locate class data correctly.</td>
<td width="50%" valign="top"><a name="mbp-36"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p36">Library load notifications</a></strong> <sub>· 36</sub><br/><sub>HAO · libhao</sub><br/><br/>Sends one notification for each ARM library tracked through dyld.</td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-37"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p37">Objective-C class order</a></strong> <sub>· 37</sub><br/><sub>HAO · libhao</sub><br/><br/>Prepares classes in each group of libraries in the order macOS expects.</td>
<td width="50%" valign="top"><a name="mbp-38"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p38">Thread-local variables</a></strong> <sub>· 38</sub><br/><sub>HAO · libhao</sub><br/><br/>Initializes each thread’s local data for ARM system libraries.</td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-39"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p39">Dynamic library placement</a></strong> <sub>· 39</sub><br/><sub>HAO · libhao</sub><br/><br/>Places libraries requested by ARM code where dyld expects them.</td>
<td width="50%" valign="top"><a name="mbp-40"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p40">Symbol lookup</a></strong> <sub>· 40</sub><br/><sub>HAO · libhao</sub><br/><br/>Searches dependent libraries in the order used by dyld.</td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-41"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p41">Reading ARM instructions</a></strong> <sub>· 41</sub><br/><sub>HAO · libhao</sub><br/><br/>Recognizes pointer authentication instructions while processing cached selectors.</td>
<td width="50%" valign="top"><a name="mbp-42"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p42">Objective-C selectors across ARM and Intel</a></strong> <sub>· 42</sub><br/><sub>HAO · libhao</sub><br/><br/>Translates only selector arguments, preserving the numeric values used by logd_reporter.</td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-43"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p43">Objective-C methods without type information</a></strong> <sub>· 43</sub><br/><sub>HAO · libhao</sub><br/><br/>Inherits the existing method’s types when an app omits a type description.</td>
<td width="50%" valign="top"><a name="mbp-44"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p44">Metal compiler errors</a></strong> <sub>· 44</sub><br/><sub>Cryptex · Metal adapter in the dyld cache</sub><br/><br/>Returns a compilation error so the calling app can keep running.</td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-45"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p45">System services for the graphics adapter</a></strong> <sub>· 45</sub><br/><sub>Cryptex · Metal adapter in the dyld cache</sub><br/><br/>Uses the threads and data initialized by the process that loaded the graphics adapter.<br/><br/><sub><a href="#user-content-installer-026">Related failure on ASUS · 026</a> · <a href="#user-content-pc-7">PC-7</a></sub></td>
<td width="50%" valign="top"><a name="mbp-46"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p46">Metal adapter messages</a></strong> <sub>· 46</sub><br/><sub>Cryptex · Metal adapter in the dyld cache</sub><br/><br/>Sends diagnostics to the log and keeps Terminal output clear.</td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-47"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p47">Texture views</a></strong> <sub>· 47</sub><br/><sub>HAO · K1 graphics module</sub><br/><br/>Adapts the five-argument texture view operation for older GPUs.</td>
<td width="50%" valign="top"><a name="mbp-48"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p48">ASTC textures</a></strong> <sub>· 48</sub><br/><sub>HAO · K1 graphics module</sub><br/><br/>Decodes ASTC textures for GPUs that lack native support.</td>
</tr>
</table>

</details>

<details>
<summary><strong>49–69 · Finder menus → Wi-Fi compatibility</strong></summary>

<table>
<tr>
<td width="50%" valign="top"><a name="mbp-49"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p49">Finder menus</a></strong> <sub>· 49</sub><br/><sub>HAO · K1 graphics module</sub><br/><br/>Closes an orphaned menu so Finder can accept input again.</td>
<td width="50%" valign="top"><a name="mbp-50"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p50">NVIDIA texture coordinates</a></strong> <sub>· 50</sub><br/><sub>HAO · K1 graphics module</sub><br/><br/>Adapts shaders that use 16-bit coordinates for the GT 650M.</td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-51"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p51">Stack arguments</a></strong> <sub>· 51</sub><br/><sub>HAO · libhao</sub><br/><br/>Transfers arguments that do not fit in CPU registers between ARM and Intel.</td>
<td width="50%" valign="top"><a name="mbp-52"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p52">Main thread stack</a></strong> <sub>· 52</sub><br/><sub>HAO · libhao</sub><br/><br/>Preserves the stack for tools such as log stream that keep running after the main function returns.</td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-53"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p53">User session services</a></strong> <sub>· 53</sub><br/><sub>HAO · libhao</sub><br/><br/>Lets system processes locate the signed-in user’s AirDrop and Rapport services.</td>
<td width="50%" valign="top"><a name="mbp-54"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p54">Swift distributed actors</a></strong> <sub>· 54</sub><br/><sub>HAO · libhao</sub><br/><br/>Makes Swift functions available for device pairing and AirDrop transfers.</td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-55"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p55">FaceTime video negotiation</a></strong> <sub>· 55</sub><br/><sub>Cryptex S5 · AVConference in the dyld cache</sub><br/><br/>Lets a call proceed when the Mac cannot decode one of the proposed video streams.</td>
<td width="50%" valign="top"><a name="mbp-56"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p56">Weather visual effects</a></strong> <sub>· 56</sub><br/><sub>Cryptex · Metal adapter in the dyld cache</sub><br/><br/>Adapts effects that use shader amplification for the Intel HD 4000 and GT 650M.<br/><br/><sub>See also <a href="#user-content-core-088">088</a> · <a href="#user-content-mp-3">MP-3</a> · <a href="#user-content-pc-3">PC-3</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-57"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p57">Precompiled code checks</a></strong> <sub>· 57</sub><br/><sub>HAO · libhao</sub><br/><br/>Checks an AOT code block on first execution, avoiding repeated checks when copying it.</td>
<td width="50%" valign="top"><a name="mbp-58"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p58">Memory for translated code</a></strong> <sub>· 58</sub><br/><sub>HAO · libhao</sub><br/><br/>Limits memory reserved for translated code in processes with tight memory budgets.</td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-59"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p59">Protected exception handling</a></strong> <sub>· 59</sub><br/><sub>HAO · libhao</sub><br/><br/>Routes exceptions to the native handlers expected by protected processes.</td>
<td width="50%" valign="top"><a name="mbp-60"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p60">Precompiled code index</a></strong> <sub>· 60</sub><br/><sub>HAO · libhao</sub><br/><br/>Stores the index in the AOT file so startup can reuse it.</td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-61"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p61">OpenUSD memory use</a></strong> <sub>· 61</sub><br/><sub>HAO · libhao</sub><br/><br/>Releases temporary tables when the 3D library finishes using them.</td>
<td width="50%" valign="top"><a name="mbp-62"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p62">Separate caches for each app</a></strong> <sub>· 62</sub><br/><sub>HAO · libhao</sub><br/><br/>Gives each copy of VoiceOver Utility its own AOT files even when their identifiers match.</td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-63"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p63">Loading an AOT cache</a></strong> <sub>· 63</sub><br/><sub>HAO · libhao</sub><br/><br/>Uses the actual memory cost to decide whether a cache can be loaded.</td>
<td width="50%" valign="top"><a name="mbp-64"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p64">Unlocking with Apple Watch</a></strong> <sub>· 64</sub><br/><sub>HAO · libhao_identity</sub><br/><br/>Adapts AppleKeyStore calls used to unlock the Mac from the watch.<br/><br/><sub>See also <a href="#user-content-pc-6">PC-6</a> · <a href="#user-content-mp-8">MP-8</a> · <a href="#user-content-core-103">103</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-65"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p65">App name and location</a></strong> <sub>· 65</sub><br/><sub>HAO · libhao_identity</sub><br/><br/>Lets apps launched through HAO find their own name and location in CoreFoundation.</td>
<td width="50%" valign="top"><a name="mbp-66"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p66">Writing code pages</a></strong> <sub>· 66</sub><br/><sub>HAO · libhao</sub><br/><br/>Completes and checks each page before execution to prevent crashes in the Find My service.</td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-67"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p67">ARM cache tables</a></strong> <sub>· 67</sub><br/><sub>HAO · libhao</sub><br/><br/>Reduces the memory each translated process uses for ARM library tables.</td>
<td width="50%" valign="top"><a name="mbp-68"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p68">Metal archives in the graphics module</a></strong> <sub>· 68</sub><br/><sub>HAO · K1 graphics module</sub><br/><br/>Lets K1 report an incompatible archive without terminating the process that opened it.</td>
</tr>
<tr>
<td colspan="2" valign="top"><a name="mbp-69"></a><strong><a href="golden-gate/build-e/s26-source/PATCHES.md#p69">Wi-Fi compatibility</a></strong> <sub>· 69</sub><br/><sub>Cryptex S5 · dyld cache</sub><br/><br/>Handles a missing Intel function used by the network service and Wi-Fi settings.<br/><br/><sub>See also <a href="#user-content-core-082">082</a></sub></td>
</tr>
</table>

</details>

</details>

<details>
<summary>Mac Pro 5,1 · Second USB installation · 9 repairs and one workaround</summary>

<a name="history-mp51"></a>

**29 December · 27.3 (26C62)** · Version 917 rejected this Mac without AVX. We used 918 to install on the internal SSD. After installation the screen stayed black until we repaired graphics for the FirePro W5100.

**30 December · Accepted for everyday use.** The owner closed work on 27.3 for this Mac. All nine repairs were confirmed within the tests performed. Weather was the only repair we tested by removing it and applying it again.

[Overview](#user-content-mp51) · [USB record 024](#user-content-installer-024) · [Hardware and results](golden-gate/mac-pro-5-1-w5100/README.md) · [Register](golden-gate/mac-pro-5-1-w5100/REGISTRY-DELTA.json) · [Build and limits](golden-gate/mac-pro-5-1-w5100/BUILD.md) · [Gallery](golden-gate/images/macpro51/README.md)

<table>
<tr>
<td width="50%" valign="top"><a name="mp-1"></a><strong>Black screen at the desktop</strong> <sub>· MP-1</sub><br/><strong>🟢 Confirmed in testing</strong><br/><br/>We supplied the Metal response expected by the Monterey AMD driver. The desktop appeared on the FirePro W5100.<br/><br/><sub><a href="golden-gate/mac-pro-5-1-w5100/REPAIRS.md#1-black-screen-with-the-monterey-graphics-driver">Details and sources</a> · <a href="golden-gate/mac-pro-5-1-w5100/EVIDENCE.json">Evidence</a> · <a href="#user-content-mp-2">MP-2</a></sub></td>
<td width="50%" valign="top"><a name="mp-2"></a><strong>Screen flicker</strong> <sub>· MP-2</sub><br/><strong>🟢 Confirmed in testing</strong><br/><br/>We restored Apple’s RenderBox library and synchronized access to graphics data. The owner confirmed a stable picture.<br/><br/><sub><a href="golden-gate/mac-pro-5-1-w5100/REPAIRS.md#2-flicker">Details and sources</a> · <a href="golden-gate/mac-pro-5-1-w5100/EVIDENCE.json">Evidence</a> · <a href="#user-content-pc-3">PC-3</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mp-3"></a><strong>Weather map</strong> <sub>· MP-3</sub><br/><strong>🟢 Confirmed in testing</strong><br/><br/>We decode ASTC 8×8 textures before sending them to the card. The map opens again. We track the small and full-size maps separately on the GTX 780 Ti.<br/><br/><sub><a href="golden-gate/mac-pro-5-1-w5100/REPAIRS.md#3-weather">Details and sources</a> · <a href="golden-gate/mac-pro-5-1-w5100/EVIDENCE.json">Evidence</a> · <a href="#user-content-core-061">061</a> · <a href="#user-content-core-093">093</a></sub></td>
<td width="50%" valign="top"><a name="mp-4"></a><strong>Starting the USB controllers</strong> <sub>· MP-4</sub><br/><strong>🟢 Confirmed in testing</strong><br/><br/>We kept controller lists below 4 GB. The USB 2 and USB 1.1 controllers started. The same fix helped USB 2 on the P8Z77-V.<br/><br/><sub><a href="golden-gate/mac-pro-5-1-w5100/REPAIRS.md#4-usb-2-and-usb-11-controllers">Details and sources</a> · <a href="golden-gate/mac-pro-5-1-w5100/EVIDENCE.json">Evidence</a> · <a href="#user-content-pc-2">PC-2</a> · <a href="#user-content-mp-5">MP-5</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mp-5"></a><strong>USB 1.1 and Bluetooth</strong> <sub>· MP-5</sub><br/><strong>🟢 Confirmed in testing</strong><br/><br/>After MP-4 we also kept transfer buffers below 4 GB. Bluetooth worked. Large transfers remain untested and USB 1.1 is still open on the P5Q.<br/><br/><sub><a href="golden-gate/mac-pro-5-1-w5100/REPAIRS.md#5-usb-11-transfers-and-bluetooth">Details and sources</a> · <a href="golden-gate/mac-pro-5-1-w5100/EVIDENCE.json">Evidence</a> · <a href="#user-content-mp-4">MP-4</a> · <a href="#user-content-core-067">067</a></sub></td>
<td width="50%" valign="top"><a name="mp-6"></a><strong>Web pages and Sandbox</strong> <sub>· MP-6</sub><br/><strong>🟢 Confirmed in testing</strong><br/><br/>Adapting the profiles let Safari, Chrome and Firefox load pages. Rules the Tahoe component does not recognize remain unenforced, reducing protection.<br/><br/><sub><a href="golden-gate/mac-pro-5-1-w5100/REPAIRS.md#6-sandbox-profiles">Details and sources</a> · <a href="golden-gate/mac-pro-5-1-w5100/EVIDENCE.json">Evidence</a> · <a href="#user-content-pc-1">PC-1</a> · <a href="#user-content-pc-8">Firefox on the ASUS · PC-8</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mp-7"></a><strong>System libraries and drives</strong> <sub>· MP-7</sub><br/><strong>🟢 Confirmed in testing</strong><br/><br/>We rebuilt the Cryptex cache for processors without AVX. The newer adapter passes the caller’s actual identity. NTFS and exFAT drives mounted. This adapter is now installed on the ASUS. Mounting at cold boot still needs testing.<br/><br/><sub><a href="golden-gate/mac-pro-5-1-w5100/REPAIRS.md#7-rebuilt-cryptex">Details and sources</a> · <a href="golden-gate/mac-pro-5-1-w5100/EVIDENCE.json">Evidence</a> · <a href="#user-content-pc-4">PC-4</a> · <a href="#user-content-installer-011">011</a></sub></td>
<td width="50%" valign="top"><a name="mp-8"></a><strong>Messages, FaceTime and Apple Watch</strong> <sub>· MP-8</sub><br/><strong>🟢 Confirmed in testing</strong><br/><br/>After the HAO fixes, Messages and FaceTime stayed signed in. We confirmed calls with sound, AirDrop and Watch unlock. KGP identified the cause of the unlock issue.<br/><br/><sub><a href="golden-gate/mac-pro-5-1-w5100/REPAIRS.md#8-hao-runtime-messages-facetime-xcode-apple-watch">Details and sources</a> · <a href="golden-gate/mac-pro-5-1-w5100/EVIDENCE.json">Evidence</a> · <a href="#user-content-pc-5">PC-5</a> · <a href="#user-content-pc-6">PC-6</a> · <a href="#user-content-core-103">103</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mp-9"></a><strong>XCTest and Swift Testing after restart</strong> <sub>· MP-9</sub><br/><strong>🟢 Confirmed in testing</strong><br/><br/>After the isolated run we ran swift test on the installed system. Both tests passed together with exit code 0. The test covers launch via posix_spawn. The separate build host check remains at 20/21.<br/><br/><sub><a href="golden-gate/mac-pro-5-1-w5100/REPAIRS.md#9-swift-test">Details and sources</a> · <a href="golden-gate/mac-pro-5-1-w5100/EVIDENCE.json">Evidence</a> · <a href="golden-gate/mac-pro-5-1-w5100/BUILD.md">Host check</a></sub></td>
<td width="50%" valign="top"><a name="mp-w1"></a><strong>Picture at startup</strong> <sub>· MP-W1</sub><br/><strong>🟡 Workaround</strong><br/><br/>A local service restarts Apple’s display service if it stops. The cause is unknown. This workaround stays on this Mac, outside the installer and the nine repairs.<br/><br/><sub><a href="golden-gate/mac-pro-5-1-w5100/REPAIRS.md#mp-w1--workaround-for-the-picture-at-start">Details and sources</a> · <a href="golden-gate/mac-pro-5-1-w5100/EVIDENCE.json">Evidence</a> · <a href="golden-gate/mac-pro-5-1-w5100/README.md">Limits</a> · <a href="#user-content-installer-026">Separate ASUS case · 026</a></sub></td>
</tr>
</table>

**Limits** · Find My stopped twice, 71 seconds apart. The cause remains unknown. We also track the [MacBook Pro observation](golden-gate/build-e/s26-source/HISTORY.md#mbp-053), the [P5Q case](#user-content-core-060) and the [ASUS P8Z77-V observation](#user-content-asus-limits). RadeonSensor is disabled. This Mac has no camera or microphone. The [installation procedure](golden-gate/mac-pro-5-1-w5100/INSTALL.md) is documented. [Upgrading this Mac](#user-content-installer-027) still needs testing.

</details>

<details>
<summary>ASUS P5Q · Timeline, 102 public records and open issues</summary>

<a name="history-p5q"></a>

**ASUS P5Q · Q9300 Penryn · GeForce GTX 780 Ti · 27.2.1 (26B131)**

**Wi-Fi and camera.** We connected the computer to [Wi-Fi](#user-content-core-037). The USB camera produced a picture and its green light turned off after we closed FaceTime and Photo Booth. [Record 086](#user-content-core-086)

**Weather and external drives.** The owner confirmed that the [full-size map](#user-content-core-093) returned and later that the [small map](#user-content-core-061) updated. We read and wrote files on the [NTFS drive](#user-content-core-089) and confirmed that the FAT and exFAT drives worked.

**Last confirmed startup.** The computer started after we went back to R8 and restored the previous USB port configuration. Two things changed, so we cannot tell which made the difference. We reinstalled R9 and still need to check it after startup.

**For developers.** A minimal MacPorts setup works. Using Xcode and its build tools on Core 2 took extra steps.

**Connection to the installer** · We kept Tahoe on the same drive and used a [separate partition](#user-content-installer-013). The Penryn processor needs [its own HAO runtime](#user-content-installer-010). The Mac Pro test without AVX does not establish support for this P5Q.

[Results](golden-gate/core2/r11-source/STATUS.md) · [Build and recovery](golden-gate/core2/r11-source/BUILD.md) · [Tests and limits](golden-gate/core2/r11-source/EVIDENCE.json) · [Earlier tests and camera](golden-gate/core2/r10-source/STATUS.md) · [Core 2 timeline](golden-gate/core2/CHRONOLOGY.md) · [Additional records](golden-gate/core2/r11-source/R434-ISSUE-CARDS.json) · [ASUS P5Q](#user-content-core) · [Upgrade plan](#user-content-installer-027)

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

The 102 records keep the numbers in the public evidence. The sequence jumps from 068 to 071. The proposed repairs in R9 have their own numbering.

<details>
<summary><strong>001–023 · 23 records</strong></summary>



<table>
<tr>
<td width="50%" valign="top"><a name="core-001"></a><strong>Starting up on a Core 2 processor</strong> <sub>· 001</sub><br/><strong>🟢 Closed</strong><br/><br/>The Penryn CPU profile accepts actual capabilities without claiming absent AVX, SSE4.2 or POPCNT; P1 passed on Q9300.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R4-closure-r2/09-Registru/GG-C2-PATCH-REGISTRY.json">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a> · <a href="#user-content-core-102">102</a></sub></td>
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
<td width="50%" valign="top"><a name="core-030"></a><strong>Choosing Golden or Tahoe at startup</strong> <sub>· 030</sub><br/><strong>⚪ Closed / historical stage</strong><br/><br/>Same-disk topology and boot via the same OpenCore are confirmed; EFI remains owner-controlled.<br/><br/><sub><a href="golden-gate/core2/INSTALLATION-LAYOUT.md">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a> · <a href="#user-content-core-104">104</a> · <a href="#user-content-installer-013">013</a></sub></td>
<td width="50%" valign="top"><a name="core-031"></a><strong>Decompressing files on Core 2</strong> <sub>· 031</sub><br/><strong>⚪ Lab · no visible symptom</strong><br/><br/>Loading under the Golden kernel remains to be qualified; no preventive intervention.<br/><br/><sub><a href="golden-gate/core2/INSTALLATION-LAYOUT.md">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-032"></a><strong>Recognising the startup configuration</strong> <sub>· 032</sub><br/><strong>🟢 Closed</strong><br/><br/>Checks use the same readback format; audit mechanism, not an EFI modification.<br/><br/><sub><a href="golden-gate/core2/INSTALLATION-LAYOUT.md">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="core-033"></a><strong>Starting up with USB 2 devices connected</strong> <sub>· 033</sub><br/><strong>🟢 Closed</strong><br/><br/>Owner-applied OpenCore DMA allocation correction; USB 2 confirmed on P5Q.<br/><br/><sub><a href="golden-gate/core2/INSTALLATION-LAYOUT.md">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a> · <a href="#user-content-core-067">067</a> · <a href="#user-content-pc-2">PC-2</a></sub></td>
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
<td width="50%" valign="top"><a name="core-038"></a><strong>Access to Windows disks and USB sticks</strong> <sub>· 038</sub><br/><strong>🟢 Confirmed in testing</strong><br/><br/>We could read and write the NTFS volume in recent tests. FAT and exFAT worked as well. See 089.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.md">Results</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r10-source/STATUS.md">History</a> · <a href="#user-content-core-089">089</a> · <a href="#user-content-core-098">098</a></sub></td>
<td width="50%" valign="top"><a name="core-039"></a><strong>Running web pages with JavaScript</strong> <sub>· 039</sub><br/><strong>🟡 Scoped R2 confirmation</strong><br/><br/>The Penryn adaptation respects actual CPU capabilities. Reinstalled in R2: zero softwareupdated reports in the observed window; complete JIT-tier qualification remains open (084).<br/><br/><sub><a href="golden-gate/core2/r9-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r9-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r9-source/R318-PUBLIC-STATE.json">Register</a> · <a href="#user-content-core-084">084</a> · <a href="#user-content-core-101">101</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-040"></a><strong>Find My and background services</strong> <sub>· 040</sub><br/><strong>🔴 Open</strong><br/><br/>CoreWiFi and CoreSpotlight show favourable scoped R2 results. hybridsearchd and searchpartyd still crash; Find My remains under investigation at 060.<br/><br/><sub><a href="golden-gate/core2/r9-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r9-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r9-source/R318-PUBLIC-STATE.json">Register</a> · <a href="#user-content-core-060">060</a> · <a href="#user-content-core-082">082</a> · <a href="#user-content-core-083">083</a></sub></td>
<td width="50%" valign="top"><a name="core-041"></a><strong>Safari settings</strong> <sub>· 041</sub><br/><strong>⚪ Earlier result</strong><br/><br/>In R10, Safari quit when opening settings. See 080 for details.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.md">Results</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r10-source/STATUS.md">History</a> · <a href="#user-content-core-080">080</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-042"></a><strong>Opening Terminal</strong> <sub>· 042</sub><br/><strong>⚪ Earlier result</strong><br/><br/>Terminal could hang at startup in R10. See also the graphics test in 085.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.md">Results</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r10-source/STATUS.md">History</a> · <a href="#user-content-core-085">085</a></sub></td>
<td width="50%" valign="top"><a name="core-043"></a><strong>Installing developer tools</strong> <sub>· 043</sub><br/><strong>🟡 Scoped R10 recovery</strong><br/><br/>Minimal MacPorts and native tools are installed again; Xcode 27.2 launches. Full Xcode integration remains in progress (090).<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r10-source/R348-PUBLIC-STATE.json">Register</a> · <a href="#user-content-core-090">090</a> · <a href="#user-content-core-095">095</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-044"></a><strong>Apps written for Apple silicon</strong> <sub>· 044</sub><br/><strong>🟢 Closed</strong><br/><br/>Launch layer recovered in the accepted scope; unauthorized root cases remain separate.<br/><br/><sub><a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="core-045"></a><strong>Starting the compiler on Intel</strong> <sub>· 045</sub><br/><strong>⚪ Earlier result</strong><br/><br/>Seven standalone build checks passed in R10. See 090 for the later Xcode workflow.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.md">Results</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r10-source/STATUS.md">History</a> · <a href="#user-content-core-090">090</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-046"></a><strong>Missing file messages at app launch</strong> <sub>· 046</sub><br/><strong>🟡 Repair reinstalled</strong><br/><br/>PATCH-013 was reinstalled in R2. Post-install readback for this symptom remains open (076).<br/><br/><sub><a href="golden-gate/core2/r9-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r9-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r9-source/R318-PUBLIC-STATE.json">Register</a> · <a href="#user-content-core-076">076</a></sub></td>
<td width="50%" valign="top"><a name="core-047"></a><strong>Opening OpenCore Configurator</strong> <sub>· 047</sub><br/><strong>🟢 Closed</strong><br/><br/>Navigation confirmed after JSC correction and shader reuse; initial JIT workaround retired.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R6-R122/README.md">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
</tr>
</table>


</details>


<details>
<summary><strong>048–071 · 22 records</strong></summary>



<table>
<tr>
<td width="50%" valign="top"><a name="core-048"></a><strong>Detecting a USB camera</strong> <sub>· 048</sub><br/><strong>🟡 Picture confirmed</strong><br/><br/>R2 restored USB and Continuity Camera picture. R10 confirms the green indicator clears in FaceTime and Photo Booth (086). Full build acceptance remains open.<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r10-source/R348-PUBLIC-STATE.json">Register</a> · <a href="#user-content-core-077">077</a> · <a href="#user-content-core-086">086</a></sub></td>
<td width="50%" valign="top"><a name="core-049"></a><strong>Apps that open at sign-in</strong> <sub>· 049</sub><br/><strong>⚪ Earlier result</strong><br/><br/>In R10, the window closed when choosing apps to start automatically. See also 091.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.md">Results</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r10-source/STATUS.md">History</a> · <a href="#user-content-core-091">091</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-050"></a><strong>Graphics compiler stability</strong> <sub>· 050</sub><br/><strong>🔴 Open</strong><br/><br/>The PSP serializer update did not resolve the existing crashes. Compatibility work is prepared and root-cause investigation continues (085, 088).<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r10-source/R348-PUBLIC-STATE.json">Register</a> · <a href="#user-content-core-085">085</a> · <a href="#user-content-core-088">088</a> · <a href="#user-content-core-092">092</a></sub></td>
<td width="50%" valign="top"><a name="core-051"></a><strong>Menu bar click delay</strong> <sub>· 051</sub><br/><strong>⚪ On hold / decision</strong><br/><br/>Attributed to AppleMonitorCenter; owner chose no patch.<br/><br/><sub><a href="golden-gate/core2/CHRONOLOGY.md">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-052"></a><strong>The MacPorts installation account</strong> <sub>· 052</sub><br/><strong>🟢 Confirmed in R10</strong><br/><br/>The minimal MacPorts 2.12.7 environment was restored, including its service account and 69 ports in the copied set. Python, pip, git and zstd checks are recorded in the handover.<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r10-source/R348-PUBLIC-STATE.json">Register</a></sub></td>
<td width="50%" valign="top"><a name="core-053"></a><strong>Opening Xcode</strong> <sub>· 053</sub><br/><strong>🟢 Launch confirmed in R10</strong><br/><br/>After the R2 launcher correction, Xcode 27.2 launched on P5Q. Full application qualification remains separate (090).<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r10-source/R348-PUBLIC-STATE.json">Register</a> · <a href="#user-content-core-090">090</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-054"></a><strong>Loading pages in Safari</strong> <sub>· 054</sub><br/><strong>🟡 Confirmation pending</strong><br/><br/>Real precompilation and pipeline reuse recovered navigation; residual GPU and page-title verification.<br/><br/><sub><a href="golden-gate/core2/archive/source-review/R6-R122/README.md">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="core-055"></a><strong>Two Xcode icons in the Dock</strong> <sub>· 055</sub><br/><strong>🟡 Pending</strong><br/><br/>Reversible relocation on the previous build is historical. In the new C2X, icon correction and Xcode-Real relocation await execution and visual confirmation.<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r10-source/R348-PUBLIC-STATE.json">Register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-056"></a><strong>Receiving files with AirDrop</strong> <sub>· 056</sub><br/><strong>⚪ Merged / superseded</strong><br/><br/>Merged into AirDrop investigation 068; does not claim RX/TX transfers are validated.<br/><br/><sub><a href="golden-gate/core2/r6h-source/STATUS.md">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a> · <a href="#user-content-core-068">068</a></sub></td>
<td width="50%" valign="top"><a name="core-057"></a><strong>3D models in Preview</strong> <sub>· 057</sub><br/><strong>⚪ On hold / decision</strong><br/><br/>Accepted Placement Heap limitation; no Preview-specific emulation.<br/><br/><sub><a href="golden-gate/core2/r6h-source/STATUS.md">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-058"></a><strong>Drawing the map in Weather</strong> <sub>· 058</sub><br/><strong>⚪ Merged / superseded</strong><br/><br/>Superseded by issue 061; not counted as a separate repair.<br/><br/><sub><a href="golden-gate/core2/r6h-source/STATUS.md">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a> · <a href="#user-content-core-061">061</a> · <a href="#user-content-core-093">093</a></sub></td>
<td width="50%" valign="top"><a name="core-059"></a><strong>Starting Bluetooth</strong> <sub>· 059</sub><br/><strong>🔴 Open</strong><br/><br/>The pre-R2 readback found AWDL active but limitations in the third-party Bluetooth module. Diagnosis and AirDrop transfers remain separate.<br/><br/><sub><a href="golden-gate/core2/r9-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r9-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r9-source/R318-PUBLIC-STATE.json">Register</a> · <a href="#user-content-core-081">081</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-060"></a><strong>Find My reliability</strong> <sub>· 060</sub><br/><strong>🔴 Open</strong><br/><br/>The location service needs a fresh check on R9. We have no post-startup result yet.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.md">Results</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r9-source/STATUS.md">History</a> · <a href="#user-content-core-104">104</a></sub></td>
<td width="50%" valign="top"><a name="core-061"></a><strong>The precipitation map in Weather</strong> <sub>· 061</sub><br/><strong>🟢 Confirmed in testing</strong><br/><br/>On the NVIDIA GTX 780 Ti the small Weather map started updating after the graphics data was synchronized.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.md">Results</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r11-source/sources/src/CpuGuard-z.m">Details</a> · <a href="golden-gate/core2/r10-source/STATUS.md">History</a> · <a href="#user-content-core-088">088</a> · <a href="#user-content-core-093">093</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-062"></a><strong>Graphics resets while analysing photos</strong> <sub>· 062</sub><br/><strong>🟡 Under observation</strong><br/><br/>Historical cause remains documented. No GPU resets were observed on C2N-B + R2 since installation; longer-term qualification remains open.<br/><br/><sub><a href="golden-gate/core2/r9-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r9-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r9-source/R318-PUBLIC-STATE.json">Register</a></sub></td>
<td width="50%" valign="top"><a name="core-063"></a><strong>Resources used to prepare graphics</strong> <sub>· 063</sub><br/><strong>🔴 Open</strong><br/><br/>Crashes and resource consumption are separate issues. Compiler remedies must be qualified before measuring load and compilation time again.<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r10-source/R348-PUBLIC-STATE.json">Register</a> · <a href="#user-content-core-096">096</a> · <a href="#user-content-core-100">100</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-064"></a><strong>Device discovery after restarting Wi-Fi</strong> <sub>· 064</sub><br/><strong>⚪ Historical repair</strong><br/><br/>The AWDL guard worked on the earlier build. On C2N-B, pre-R2 readback found AWDL active and a peer; the guard was not reinstalled. Transfers are not implicitly qualified.<br/><br/><sub><a href="golden-gate/core2/r9-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r9-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r9-source/R318-PUBLIC-STATE.json">Register</a> · <a href="#user-content-core-068">068</a></sub></td>
<td width="50%" valign="top"><a name="core-065"></a><strong>Bluetooth identity in the Apple Account</strong> <sub>· 065</sub><br/><strong>🟢 Closed</strong><br/><br/>Identity association reported recovered; duplicate discovery remains in 068.<br/><br/><sub><a href="golden-gate/core2/r6h-source/STATUS.md">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a> · <a href="#user-content-core-068">068</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-066"></a><strong>Finding Apple devices over Bluetooth</strong> <sub>· 066</sub><br/><strong>⚪ On hold / decision</strong><br/><br/>Third-party Bluetooth module limitation documented; hardware decision belongs to owner. Do not generalize to all transfers.<br/><br/><sub><a href="golden-gate/core2/r6h-source/STATUS.md">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a> · <a href="#user-content-core-081">081</a></sub></td>
<td width="50%" valign="top"><a name="core-067"></a><strong>USB 1.1 devices</strong> <sub>· 067</sub><br/><strong>🔴 Open</strong><br/><br/>USB 1.1 devices remain an open issue on this computer.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.md">Results</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Evidence</a> · <a href="#user-content-mp-4">MP-4</a> · <a href="#user-content-mp-5">MP-5</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-068"></a><strong>Duplicate devices in AirDrop</strong> <sub>· 068</sub><br/><strong>🔴 Open</strong><br/><br/>We still need to check whether the computer appears twice in AirDrop and whether it can receive files.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.md">Results</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r9-source/STATUS.md">History</a> · <a href="#user-content-core-081">081</a> · <a href="#user-content-core-104">104</a> · <a href="#user-content-mbp">MacBook Pro</a></sub></td>
<td width="50%" valign="top"><a name="core-071"></a><strong>Starting up after system updates</strong> <sub>· 071</sub><br/><strong>⚪ On hold / decision</strong><br/><br/>DYN demonstrated boot but was withdrawn; E0 remains active by owner decision.<br/><br/><sub><a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Technical dossier</a> · <a href="golden-gate/core2/r6h-source/R255-PUBLIC-STATE.json">Public register</a> · <a href="#user-content-core-104">104</a></sub></td>
</tr>
</table>


</details>


<details>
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
<td width="50%" valign="top"><a name="core-077"></a><strong>USB camera and iPhone camera</strong> <sub>· 077</sub><br/><strong>🟡 Picture confirmed · candidate</strong><br/><br/>USB and iPhone camera picture was restored in R2. The green-indicator issue was resolved in the R10 test (086); PATCH-046 remains an installed candidate in the earlier register.<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r10-source/R348-PUBLIC-STATE.json">Register</a> · <a href="#user-content-core-086">086</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-078"></a><strong>System activity after sign-in</strong> <sub>· 078</sub><br/><strong>🔴 Open</strong><br/><br/>High load after login declined, but indexing, service crashes and memory use need to be separated through comparable measurements.<br/><br/><sub><a href="golden-gate/core2/r9-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r9-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r9-source/R318-PUBLIC-STATE.json">Register</a> · <a href="#user-content-core-097">097</a></sub></td>
<td width="50%" valign="top"><a name="core-079"></a><strong>Opening Weather</strong> <sub>· 079</sub><br/><strong>🟢 Confirmed in testing</strong><br/><br/>Weather opens and its small map updates. The animated background requires a separate check.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.md">Results</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r11-source/sources/src/KeplerHAO-za.m">Details</a> · <a href="golden-gate/core2/r10-source/STATUS.md">History</a> · <a href="#user-content-core-061">061</a> · <a href="#user-content-core-088">088</a> · <a href="#user-content-core-093">093</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-080"></a><strong>Opening Safari settings</strong> <sub>· 080</sub><br/><strong>⚪ Earlier result</strong><br/><br/>In R10 we traced how Safari reads graphics data when opening settings. A separate public test is needed to confirm current behaviour.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.md">Results</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r10-source/STATUS.md">History</a></sub></td>
<td width="50%" valign="top"><a name="core-081"></a><strong>Devices visible in AirDrop</strong> <sub>· 081</sub><br/><strong>🔴 Open</strong><br/><br/>The computer detected nearby services, but we did not see the expected Apple Bluetooth announcements. Receiving files still needs testing.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.md">Results</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r9-source/STATUS.md">History</a> · <a href="#user-content-core-068">068</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-082"></a><strong>Repeated restarts of the network service</strong> <sub>· 082</sub><br/><strong>🟡 Favourable R2 observation</strong><br/><br/>CoreWiFi compatibility was reinstalled. No symptomsd reports during the observed post-R2 window; broader qualification remains open.<br/><br/><sub><a href="golden-gate/core2/r9-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r9-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r9-source/R318-PUBLIC-STATE.json">Register</a></sub></td>
<td width="50%" valign="top"><a name="core-083"></a><strong>Indexing files for search</strong> <sub>· 083</sub><br/><strong>🟡 Favourable R2 observation</strong><br/><br/>CoreSpotlight compatibility was reinstalled. Zero corespotlightd reports during the observed post-install window.<br/><br/><sub><a href="golden-gate/core2/r9-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r9-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r9-source/R318-PUBLIC-STATE.json">Register</a> · <a href="#user-content-core-097">097</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-084"></a><strong>Web pages on a Core 2 processor</strong> <sub>· 084</sub><br/><strong>🟡 Favourable R2 observation</strong><br/><br/>The non-AVX JIT repair was reinstalled. Zero softwareupdated reports in the observed window; this does not certify every JIT tier.<br/><br/><sub><a href="golden-gate/core2/r9-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r9-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r9-source/R318-PUBLIC-STATE.json">Register</a></sub></td>
<td width="50%" valign="top"><a name="core-085"></a><strong>Terminal and graphics preparation</strong> <sub>· 085</sub><br/><strong>⚪ Earlier result</strong><br/><br/>Graphics preparation sometimes failed in R10. Launching Terminal and displaying its window correctly require separate tests.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.md">Results</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r10-source/STATUS.md">History</a> · <a href="#user-content-core-092">092</a> · <a href="#user-content-core-100">100</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-086"></a><strong>Green light after closing Photo Booth</strong> <sub>· 086</sub><br/><strong>🟢 Closed in test scope</strong><br/><br/>Loaded-library lifetime compatibility was corrected. The owner confirmed normal indicator shutdown after FaceTime and Photo Booth, without masking the privacy indicator.<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r10-source/R348-PUBLIC-STATE.json">Register</a></sub></td>
<td width="50%"></td>
</tr>
</table>

</details>


<details open>
<summary><strong>087–104 · 18 records · Latest results</strong></summary>

<table>
<tr>
<td width="50%" valign="top"><a name="core-087"></a><strong>Installing Apple’s developer tools</strong> <sub>· 087</sub><br/><strong>🟢 Remediated</strong><br/><br/>Development commands inadvertently triggered CLT installation. The folder and receipts were removed in a controlled manner. The subsequently authorized C2X tools are distinct.<br/><br/><sub><a href="golden-gate/core2/r10-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/core2/r10-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r10-source/R348-PUBLIC-STATE.json">Register</a> · <a href="#user-content-core-095">095</a></sub></td>
<td width="50%" valign="top"><a name="core-088"></a><strong>Weather graphics</strong> <sub>· 088</sub><br/><strong>🟡 Under review</strong><br/><br/>We confirmed that the small map updates. We still need to check the rest of the Weather graphics.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.md">Results</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r11-source/sources/src/KeplerHAO-za.m">Details</a> · <a href="golden-gate/core2/r10-source/STATUS.md">History</a> · <a href="#user-content-core-061">061</a> · <a href="#user-content-core-093">093</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-089"></a><strong>Reading and writing external drives</strong> <sub>· 089</sub><br/><strong>🟢 Confirmed in testing</strong><br/><br/>We read and wrote the Windows volume in our test. FAT and exFAT worked too. A clean install of the NTFS component and independent recovery still need testing.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.md">Results</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r11-source/sources/ntfs/CONSTRUIRE.txt">Details</a> · <a href="golden-gate/core2/r10-source/STATUS.md">History</a> · <a href="#user-content-core-098">098</a> · <a href="#user-content-mp-7">MP-7</a></sub></td>
<td width="50%" valign="top"><a name="core-090"></a><strong>Xcode and MacPorts on Core 2</strong> <sub>· 090</sub><br/><strong>🟡 Under review</strong><br/><br/>We use a minimal MacPorts setup. Xcode and its tools worked with extra steps. Starting Xcode directly as on the MacBook Pro still needs testing.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.md">Results</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r10-source/STATUS.md">History</a> · <a href="#user-content-core-095">095</a> · <a href="#user-content-mbp-01">MacBook Pro</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-091"></a><strong>Login item settings</strong> <sub>· 091</sub><br/><strong>⚪ Earlier result</strong><br/><br/>In R10, a change to how this window opens awaited a hardware test. A separate public result is needed for the current version.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.md">Results</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r10-source/STATUS.md">History</a></sub></td>
<td width="50%" valign="top"><a name="core-092"></a><strong>CoreAnimation crashes</strong> <sub>· 092</sub><br/><strong>🟡 Under review</strong><br/><br/>We observed crashes with the earlier Metal compiler guard. Revision r3 is ready. Its effect on this computer still needs checking.<br/><br/><sub><a href="golden-gate/core2/r11-source/R434-ISSUE-CARDS.json">R434 register</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Evidence</a> · <a href="#user-content-core-050">050</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-093"></a><strong>The full-size Weather map</strong> <sub>· 093</sub><br/><strong>🟢 Observed in R4b</strong><br/><br/>The owner confirmed that the full-size map returned. The small map updates and weather effects have separate tests.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.md">Results</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r11-source/sources/src/KeplerHAO-za.m">Details</a> · <a href="golden-gate/core2/r11-source/R434-ISSUE-CARDS.json">R434 register</a> · <a href="#user-content-core-061">061</a> · <a href="#user-content-core-088">088</a> · <a href="#user-content-mp-3">MP-3</a></sub></td>
<td width="50%" valign="top"><a name="core-094"></a><strong>Unreadable cache messages</strong> <sub>· 094</sub><br/><strong>🟡 Under review</strong><br/><br/>Messages from the shared library cache were unreadable. We recorded the R3 fix and still need to confirm the result.<br/><br/><sub><a href="golden-gate/core2/r11-source/R434-ISSUE-CARDS.json">R434 register</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r11-source/STATUS.md">Status</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-095"></a><strong>Building with Apple’s Intel tools</strong> <sub>· 095</sub><br/><strong>🟢 Scoped lmdb build</strong><br/><br/>The native Intel command line tools built lmdb. A full update still needs separate verification.<br/><br/><sub><a href="golden-gate/core2/r11-source/R434-ISSUE-CARDS.json">R434 register</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Evidence</a> · <a href="#user-content-core-087">087</a> · <a href="#user-content-core-090">090</a></sub></td>
<td width="50%" valign="top"><a name="core-096"></a><strong>Repeated attempts to prepare graphics</strong> <sub>· 096</sub><br/><strong>🟢 Quarantine observed in R6</strong><br/><br/>In R6 the system quarantined graphics captures that failed repeatedly. The effect on launch time still needs measuring.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.md">Results</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r11-source/sources/src/Encoder-y.m">Details</a> · <a href="golden-gate/core2/r11-source/R434-ISSUE-CARDS.json">R434 register</a> · <a href="#user-content-core-100">100</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-097"></a><strong>Finding files with Spotlight</strong> <sub>· 097</sub><br/><strong>🟢 Confirmed in testing</strong><br/><br/>In the R8 test, the indexing service kept running. We recorded no exceptions of the type under investigation during that period.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.md">Results</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Evidence</a> · <a href="#user-content-core-083">083</a></sub></td>
<td width="50%" valign="top"><a name="core-098"></a><strong>Restarting with a Windows disk connected</strong> <sub>· 098</sub><br/><strong>🟢 Confirmed in testing</strong><br/><br/>The computer restarted normally in the test with version r5 of the NTFS drive service.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.md">Results</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r11-source/sources/ntfs/gg-ntfsd.c">Details</a> · <a href="#user-content-core-089">089</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-099"></a><strong>Overlapping mounts</strong> <sub>· 099</sub><br/><strong>🟡 Under review</strong><br/><br/>We observed overlapping mounts in R6. Their cause remains unknown.<br/><br/><sub><a href="golden-gate/core2/r11-source/R434-ISSUE-CARDS.json">R434 register</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Evidence</a> · <a href="#user-content-core-089">089</a></sub></td>
<td width="50%" valign="top"><a name="core-100"></a><strong>Time to open an app for the first time</strong> <sub>· 100</sub><br/><strong>🟡 Under review</strong><br/><br/>Preparing shaders can delay the first launch of an app. We documented how to measure it. A speed improvement remains unconfirmed.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.md">Results</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r11-source/sources/src/gg_arh.m">Details</a> · <a href="golden-gate/core2/r11-source/R434-ISSUE-CARDS.json">R434 register</a> · <a href="#user-content-core-096">096</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-101"></a><strong>JavaScriptCore assertion</strong> <sub>· 101</sub><br/><strong>🟡 Under review</strong><br/><br/>An internal assertion failed in native JavaScriptCore. The cause remains unknown.<br/><br/><sub><a href="golden-gate/core2/r11-source/R434-ISSUE-CARDS.json">R434 register</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Evidence</a> · <a href="#user-content-core-039">039</a> · <a href="#user-content-core-084">084</a></sub></td>
<td width="50%" valign="top"><a name="core-102"></a><strong>AVX and FMA instructions</strong> <sub>· 102</sub><br/><strong>⚪ Hardware limitation</strong><br/><br/>The Q9300 lacks these instructions. We closed the investigation as a processor limitation.<br/><br/><sub><a href="golden-gate/core2/r11-source/R434-ISSUE-CARDS.json">R434 register</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Evidence</a> · <a href="#user-content-core-001">001</a> · <a href="#user-content-installer-010">010</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="core-103"></a><strong>Apple Watch unlock</strong> <sub>· 103</sub><br/><strong>🟡 Under review</strong><br/><br/>The proposed fix needs checking after R9 boots. Unlock worked on the P8Z77-V and Mac Pro. It remains unconfirmed on this P5Q.<br/><br/><sub><a href="golden-gate/core2/r11-source/R434-ISSUE-CARDS.json">R434 register</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Evidence</a> · <a href="#user-content-core-104">104</a> · <a href="#user-content-pc-6">PC-6</a> · <a href="#user-content-mp-8">MP-8</a></sub></td>
<td width="50%" valign="top"><a name="core-104"></a><strong>Getting the computer to start again</strong> <sub>· 104</sub><br/><strong>🟢 R8 startup confirmed</strong><br/><br/>The computer started again after we restored R8 and the previous USB settings. The exact cause is still unknown. R9 awaits a post-startup check.<br/><br/><sub><a href="golden-gate/core2/r11-source/STATUS.md">Results</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Evidence</a> · <a href="#user-content-core-103">103</a></sub></td>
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

We are also tracking [Find My](#user-content-core-060), [Bluetooth](#user-content-core-081), [Weather effects](#user-content-core-088) and [Apple Watch unlock](#user-content-core-103). Proposed R9 fixes still need checking on this configuration.

</details>

<details>
<summary>ASUS P8Z77-V · USB install and upgrade · 6 repairs on 27.3 and 4 on 27.3.1</summary>

<a name="history-p8z77"></a>

**26 December · 27.3 (26C62)** · We booted the installer from USB, selected a separate 256 GB external SSD and reached the desktop through OpenCore and Setup Assistant. We restored USB 2 and checked Wi-Fi reconnection.

**27–28 December** · We stabilized the RX 580 display, checked apps and unlocked the computer with Apple Watch after wake. On another Intel Mac we rebuilt two executables and four libraries. All six matched the installed files.

**31 December – 1 January · 27.3.1 (26C91)** · The [USB upgrade](#user-content-installer-025) preserved the Data volume. We temporarily attached the SSD to the Mac Pro for the [display repair](#user-content-installer-026). We verified the desktop back on the ASUS with the same RX 580. The [Xcode history](golden-gate/ivy-bridge-rx580/GALLERY.md#asus-17) shows a run from 27 December and the successful build on 1 January.

**1 January · Final check** · At 18:17 the owner confirmed the OpenCore graphical menu and Firefox. At 19:07, after the HAO update and restart, he confirmed [the applications working together](#user-content-installer-030). The missing OpenCore theme file was restored separately.

[Overview](#user-content-pc-asus) · [USB record 021](#user-content-installer-021) · [Hardware and results](golden-gate/ivy-bridge-rx580/README.md) · [Register](golden-gate/ivy-bridge-rx580/REGISTRY-DELTA.json) · [Build and limits](golden-gate/ivy-bridge-rx580/BUILD.md) · [Gallery](golden-gate/ivy-bridge-rx580/GALLERY.md) · [27.3.1 report](golden-gate/ivy-bridge-rx580/UPGRADE.md)

**27.3 · The six original repairs**

<table>
<tr>
<td width="50%" valign="top"><a name="pc-1"></a><strong>Kernel extensions and OpenCore</strong> <sub>· PC-1</sub><br/><strong>🟢 Confirmed in testing</strong><br/><br/>We adapted Sandbox profiles and checked page loading in Safari. Unknown rules remain unenforced. Standalone launch of an ARM-only program is still untested.<br/><br/><sub><a href="golden-gate/ivy-bridge-rx580/REPAIRS.md#pc-1">Details and sources</a> · <a href="golden-gate/ivy-bridge-rx580/EVIDENCE.json">Evidence</a> · <a href="#user-content-mp-6">MP-6</a> · <a href="#user-content-installer-029">029</a></sub></td>
<td width="50%" valign="top"><a name="pc-2"></a><strong>USB 2 on both controllers</strong> <sub>· PC-2</sub><br/><strong>🟢 Confirmed in testing</strong><br/><br/>We kept transfer lists below 4 GB. Both USB 2 controllers worked. USB 1.1 on the Mac Pro also needed a second repair.<br/><br/><sub><a href="golden-gate/ivy-bridge-rx580/REPAIRS.md#pc-2">Details and sources</a> · <a href="golden-gate/ivy-bridge-rx580/EVIDENCE.json">Evidence</a> · <a href="#user-content-mp-4">MP-4</a> · <a href="#user-content-mp-5">MP-5</a> · <a href="#user-content-core-033">033</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="pc-3"></a><strong>Metal and Weather on the RX 580</strong> <sub>· PC-3</sub><br/><strong>🟢 Confirmed in testing</strong><br/><br/>After the graphics fixes and cache rebuild the display stayed stable at 144 Hz. Icons and the Weather wind map returned.<br/><br/><sub><a href="golden-gate/ivy-bridge-rx580/REPAIRS.md#pc-3">Details and sources</a> · <a href="golden-gate/ivy-bridge-rx580/EVIDENCE.json">Evidence</a> · <a href="#user-content-pc-4">PC-4</a> · <a href="#user-content-mp-2">MP-2</a> · <a href="#user-content-mp-3">MP-3</a> · <a href="#user-content-pc-7">PC-7</a></sub></td>
<td width="50%" valign="top"><a name="pc-4"></a><strong>Cryptex and drive mounting</strong> <sub>· PC-4</sub><br/><strong>🔴 Adapter withdrawn</strong><br/><br/>On 27.3, rebuilding the cache together with PC-3 stopped graphics crashes. The old adapter used a fixed identity. Do not use it. We installed its replacement on 27.3.1. Mounting at cold boot still needs testing.<br/><br/><sub><a href="golden-gate/ivy-bridge-rx580/REPAIRS.md#pc-4">Details and sources</a> · <a href="golden-gate/ivy-bridge-rx580/EVIDENCE.json">Evidence</a> · <a href="#user-content-mp-7">MP-7</a> · <a href="#user-content-installer-011">011</a> · <a href="golden-gate/ivy-bridge-rx580/UPGRADE.md">27.3.1</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="pc-5"></a><strong>Messages, FaceTime and Xcode</strong> <sub>· PC-5</sub><br/><strong>🟢 Confirmed in testing</strong><br/><br/>HAO identifies system functions by role. Messages and FaceTime stayed signed in. Xcode, Swift tools and MacPorts worked. We did not test video calls.<br/><br/><sub><a href="golden-gate/ivy-bridge-rx580/REPAIRS.md#pc-5">Details and sources</a> · <a href="golden-gate/ivy-bridge-rx580/EVIDENCE.json">Evidence</a> · <a href="#user-content-mp-8">MP-8</a> · <a href="#user-content-mp-9">MP-9</a> · <a href="#user-content-pc-10">PC-10</a></sub></td>
<td width="50%" valign="top"><a name="pc-6"></a><strong>Unlock after wake</strong> <sub>· PC-6</sub><br/><strong>🟢 Confirmed in testing</strong><br/><br/>We adapted the Apple Watch unlock request following KGP’s diagnosis. We checked sleep, wake and unlock together. The P5Q result is still pending.<br/><br/><sub><a href="golden-gate/ivy-bridge-rx580/REPAIRS.md#pc-6">Details and sources</a> · <a href="golden-gate/ivy-bridge-rx580/EVIDENCE.json">Evidence</a> · <a href="#user-content-mp-8">MP-8</a> · <a href="#user-content-core-103">103</a></sub></td>
</tr>
</table>

**27.3.1 · Four repairs after the upgrade**

<table>
<tr>
<td width="50%" valign="top"><a name="pc-7"></a><strong>Black screen after the upgrade</strong> <sub>· PC-7</sub><br/><strong>🟢 Display restored</strong><br/><br/>Five Cryptex components now ask the kernel directly about file access. The Metal compiler could run again and the desktop returned on the RX 580.<br/><br/><sub><a href="golden-gate/ivy-bridge-rx580/REPAIRS.md#pc-7">Details and sources</a> · <a href="#user-content-pc-3">PC-3</a> · <a href="#user-content-installer-026">026</a> · <a href="#user-content-mbp-45">MacBook Pro · 45</a></sub></td>
<td width="50%" valign="top"><a name="pc-8"></a><strong>Firefox</strong> <sub>· PC-8</sub><br/><strong>🟢 Pages load</strong><br/><br/>Firefox opened but could not even load its settings. The owner confirmed the fix twice. <strong>The boot argument disables process control port protection system-wide.</strong><br/><br/><sub><a href="golden-gate/ivy-bridge-rx580/REPAIRS.md#pc-8">Details and sources</a> · <a href="golden-gate/ivy-bridge-rx580/EFI/README.md">EFI example</a> · <a href="golden-gate/ivy-bridge-rx580/EVIDENCE.json">Evidence</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="pc-9"></a><strong>Translation caches</strong> <sub>· PC-9</sub><br/><strong>🟢 967 rebuilt without errors</strong><br/><br/>HAO stores the caches in a folder the affected sandboxed apps can read. The log showed no denied reads in the first 15 minutes. Startup speed was not measured.<br/><br/><sub><a href="golden-gate/ivy-bridge-rx580/REPAIRS.md#pc-9">Details and sources</a> · <a href="golden-gate/ivy-bridge-rx580/EVIDENCE.json">Evidence</a> · <a href="#user-content-mbp-60">MacBook Pro · 60</a></sub></td>
<td width="50%" valign="top"><a name="pc-10"></a><strong>Xcode’s window service</strong> <sub>· PC-10</sub><br/><strong>🟢 Project rebuilt</strong><br/><br/>Builds already worked. HAO now supplies the correct folder when ExternalViewService starts. The log showed no further crashes of that service after restart.<br/><br/><sub><a href="golden-gate/ivy-bridge-rx580/REPAIRS.md#pc-10">Details and sources</a> · <a href="golden-gate/ivy-bridge-rx580/EVIDENCE.json">Evidence</a> · <a href="#user-content-pc-5">PC-5</a></sub></td>
</tr>
</table>

**What we can reproduce** · On another Intel Mac we rebuilt [two executables and four libraries for 27.3](golden-gate/ivy-bridge-rx580/VERIFICATION.json) and [six libraries for 27.3.1](golden-gate/ivy-bridge-rx580/VERIFICATION-27.3.1.json). Each file matched the SHA-256 recorded on the ASUS for that version. The old PC-4 adapter remains withdrawn. The [public sources](golden-gate/ivy-bridge-rx580/BUILD.md#27-3-1) cover the repairs. The installer and the full Cryptex build process remain private.

<a name="asus-limits"></a>

**Limits on 27.3.1** · WindowServer stopped once while using Universal Control and the session restarted. The Find My agent was no longer running when checked. We could not determine why it stopped on this PC. [See the limits and untested features](golden-gate/ivy-bridge-rx580/README.md). Unattended installation and upgrade, as well as full recovery after an upgrade, still need testing.

</details>

<details>
<summary>Guides, sources and images for all four computers</summary>

<a name="guides"></a>

Start with the [build guide](golden-gate/BUILD-GUIDE.md), then choose the computer. Each guide explains what you can build from public sources and what is missing for a complete installation. The project does not distribute a ready-to-install macOS image.

<table>
<tr>
<td width="50%" valign="top"><strong>MacBook Pro · S26</strong><br/><a href="golden-gate/build-e/s26-source/README.md">Investigation results</a><br/><a href="golden-gate/build-e/s26-source/BUILD.md">Build, verification and recovery</a><br/><a href="golden-gate/build-e/s26-source/PATCHES.md">Sources for all 69 patches</a> · <a href="golden-gate/build-e/s26-source/EVIDENCE.json">Evidence</a><br/><br/><a href="golden-gate/build-e/s26-source/HISTORY.md">Full history and test limits</a> · <a href="golden-gate/GALLERY.md">Gallery</a></td>
<td width="50%" valign="top"><strong>Mac Pro 5,1 · 27.3</strong><br/><a href="golden-gate/mac-pro-5-1-w5100/README.md">Hardware and results</a><br/><a href="golden-gate/mac-pro-5-1-w5100/BUILD.md">Build and verification</a><br/><a href="golden-gate/mac-pro-5-1-w5100/REPAIRS.md">Repairs</a> · <a href="golden-gate/mac-pro-5-1-w5100/EVIDENCE.json">Evidence</a> · <a href="golden-gate/mac-pro-5-1-w5100/REGISTRY-DELTA.json">Register</a><br/><br/><a href="golden-gate/mac-pro-5-1-w5100/INSTALL.md">Assisted installation</a> · <a href="golden-gate/images/macpro51/README.md">Gallery</a><br/><a href="golden-gate/mac-pro-5-1-w5100/EFI/README.md">EFI example</a> · <a href="golden-gate/mac-pro-5-1-w5100/RIGHTS.md">Rights</a></td>
</tr>
<tr>
<td width="50%" valign="top"><strong>ASUS P5Q · R11</strong><br/><a href="golden-gate/core2/r11-source/BUILD.md">Build, verification and recovery</a><br/><a href="golden-gate/core2/r11-source/STATUS.md">Results</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r11-source/INTAKE.json">Source files</a><br/><br/><a href="golden-gate/core2/CHRONOLOGY.md">Earlier stages</a> · <a href="golden-gate/core2/r10-source/BUNDLES.json">R10 source files</a> · <a href="golden-gate/core2/evidence/README.md">First screenshot</a></td>
<td width="50%" valign="top"><strong>ASUS P8Z77-V · 27.3 → 27.3.1</strong><br/><a href="golden-gate/ivy-bridge-rx580/UPGRADE.md">Upgrade and display repair</a><br/><a href="golden-gate/ivy-bridge-rx580/README.md">Hardware and results</a><br/><a href="golden-gate/ivy-bridge-rx580/BUILD.md">Build and verification</a><br/><a href="golden-gate/ivy-bridge-rx580/REPAIRS.md">Repairs</a> · <a href="golden-gate/ivy-bridge-rx580/EVIDENCE.json">Evidence</a> · <a href="golden-gate/ivy-bridge-rx580/REGISTRY-DELTA.json">Register</a><br/><br/><a href="golden-gate/ivy-bridge-rx580/VERIFICATION.json">27.3 rebuild</a> · <a href="golden-gate/ivy-bridge-rx580/VERIFICATION-27.3.1.json">27.3.1 rebuild</a> · <a href="golden-gate/ivy-bridge-rx580/GALLERY.md">Gallery</a><br/><a href="golden-gate/ivy-bridge-rx580/EFI/README.md">EFI example</a> · <a href="golden-gate/ivy-bridge-rx580/RIGHTS.md">Rights</a></td>
</tr>
<tr>
<td width="50%" valign="top"><strong>Install, update, upgrade and repair</strong><br/><a href="golden-gate/ivy-bridge-rx580/UPGRADE.md">USB · 27.3 → 27.3.1</a> · <a href="golden-gate/ivy-bridge-rx580/GALLERY.md#asus-12">Photos</a><br/><a href="golden-gate/installer/CHRONOLOGY.md">Timeline</a> · <a href="#user-content-history-usb">Records 001–030</a><br/><a href="golden-gate/ivy-bridge-rx580/README.md">ASUS P8Z77-V</a> · <a href="golden-gate/mac-pro-5-1-w5100/INSTALL.md">Mac Pro 5,1</a><br/><br/><a href="golden-gate/installer/e3-source/BUILD.md">E3 build guide</a><br/><a href="golden-gate/installer/e3-source/STATUS.md">E3 virtual test</a> · <a href="golden-gate/installer/e3-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/hardware-profiles/index/README.md">Hardware catalog</a><br/><br/><a href="golden-gate/installer/e2-source/STATUS.md">E2 virtual test</a> · <a href="golden-gate/installer/r4.1-source/BUILD.md">R4.1 sources</a> · <a href="golden-gate/installer/r4.1-d-vm/STATUS.md">Earlier virtual test</a><br/><a href="golden-gate/installer/README.md">How the installer works</a></td>
<td width="50%" valign="top"><strong>What is still missing</strong><br/><a href="golden-gate/source-closure/ACTIVE-BASELINES.md">Tested versions</a><br/><a href="golden-gate/source-closure/SOURCE-CLOSURE.json">Missing sources and pending checks</a><br/><br/><a href="golden-gate/governance/ARCHITECTURE.md">Project strategy</a><br/><a href="golden-gate/TECHNICAL-INDEX.md">Technical index</a> · <a href="golden-gate/hardware-profiles/CATALOG.json">Profiles</a></td>
</tr>
</table>

<a name="galleries"></a>

**Galleries and history**

[MacBook Pro · 11 screenshots from November](golden-gate/GALLERY.md) · [Mac Pro · 5 screenshots](golden-gate/images/macpro51/README.md) · [ASUS P5Q · first desktop](golden-gate/core2/evidence/README.md) · [ASUS P8Z77-V · 10 photos and 9 screenshots](golden-gate/ivy-bridge-rx580/GALLERY.md) · [Jump to upgrade](golden-gate/ivy-bridge-rx580/GALLERY.md#asus-12) · [Desktop 27.3.1](golden-gate/ivy-bridge-rx580/GALLERY.md#asus-16)

[Project history](golden-gate/PROJECT-JOURNEY.md) · [Installer timeline](golden-gate/installer/CHRONOLOGY.md) · [Back to records](#user-content-history)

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

| Contributor | Role and contribution | Project / source |
|:--|:--|:--|
| **[lythka](https://github.com/lythka)** | Author of HAO, the foundation of Golden Gate | [HAO Patcher](https://github.com/lythka/hao) · [HAO Runtime](https://github.com/lythka/hao-runtime) |
| **[StefanAlMare](https://github.com/StefanAlMare)** | Golden Gate creator, project owner, strategy and physical hardware validation | [Official site](https://github.com/StefanAlMare) |
| **[ChatGPT · OpenAI](https://openai.com)** | AI project coordination, architecture, technical research, audit and documentation | [Official site](https://openai.com) |
| **[Claude · Anthropic](https://www.anthropic.com)** | AI implementation engineer, diagnostics, code and qualification | [Official site](https://www.anthropic.com) |
| **[Codex · OpenAI](https://openai.com)** | Implementation, verification and GitHub publishing | [Official site](https://openai.com) |

### Research and technical contributions

We thank the following authors for their research, diagnoses and tools. The [contribution register](golden-gate/governance/EXTERNAL-RESEARCH.md) distinguishes work we used from material we consulted for comparison.

| Contributor | Role and contribution | Project / source |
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
<sub>Independent experimental research. Not affiliated with Apple. No proprietary Apple software, macOS images, personal EFI configurations or SimpleBCM implementation are distributed.</sub>
</div>

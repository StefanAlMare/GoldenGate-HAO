<div align="center">


<img src="golden-gate/images/project/hero-en.svg" width="1200" alt="Golden Gate — HAO" />


**Golden Gate is an independent project built on [HAO by lythka](https://github.com/lythka/hao).**


[Română](README.ro.md) · [Source code & evidence](golden-gate/TECHNICAL-INDEX.md) · [Hardware catalog](golden-gate/hardware-profiles/README.md) · [Build guide](golden-gate/BUILD-GUIDE.md)

</div>


## macOS for Apple silicon on Intel computers

**Golden Gate brings recent versions of macOS to Intel computers without official support.** We test everyday tasks on real hardware, from making a video call to saving a file on a Windows drive.

We adapt HAO to each computer and are developing a shared method for installation, updates and repair. Our installer design requires original OCLP and PSP releases. We document changes to individual macOS components on the test system.

[USB installer](#installer) · [Mac and Hackintosh development](#development) · [Guides and sources](#construieste)

**20 December 2026** · Golden 27.2.1 (26B131). Results come from several stages. Each test covers the task and computer described.

🟢 Confirmed in the test · 🟡 Under review · 🔴 Unresolved · 🔵 Source or separate test · ⚪ Historical or deferred

---

<a name="installer"></a>

## USB installer, updates and upgrades

### Can I install Golden Gate from a USB stick?

**So far, only in a virtual machine on a blank disk.** The first startup required a separate copy of OpenCore. We reached the desktop after a manual restart.

**Do not use this version on a physical drive.** Two safety tests failed. The source is available for review. We don’t yet offer an image ready to install on a Mac or Hackintosh.

[Installer timeline](golden-gate/installer/CHRONOLOGY.md) · [What we tested](golden-gate/installer/e2-source/STATUS.md) · [Build and verification](golden-gate/installer/e2-source/BUILD.md)

### From the first tests to a virtual USB installation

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

### First startup, recovery and disk safety

<table>
<tr>
<td width="50%" valign="top"><a name="installer-005"></a><strong>First startup and setup</strong> <sub>· 005 · E2 · alpha.914</sub><br/><strong>🔴 Unresolved</strong><br/><br/>We needed a separate copy of OpenCore to start the installed system. Setup stalled at Liquid Glass. After a manual restart we could sign in and reach the desktop.<br/><br/><sub><a href="golden-gate/installer/e2-source/STATUS.md">E2 results</a> · <a href="golden-gate/installer/e2-source/EVIDENCE.json">Evidence</a></sub></td>
<td width="50%" valign="top"><a name="installer-006"></a><strong>Recovering the system</strong> <sub>· 006 · E2 · alpha.914</sub><br/><strong>🔴 Unresolved</strong><br/><br/>We opened Recovery on the virtual disk and returned to the login screen. Its reinstall option offers macOS Tahoe. Golden Gate recovery still depends on the installer stick.<br/><br/><sub><a href="golden-gate/installer/e2-source/STATUS.md">E2 results</a> · <a href="golden-gate/installer/e2-source/EVIDENCE.json">Evidence</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="installer-007"></a><strong>Protecting other drives</strong> <sub>· 007</sub><br/><strong>🔴 Unresolved</strong><br/><br/>An earlier tool unmounted real volumes outside the test. In two simulations the installer asked to detach a drive without confirming that it belonged to the test.<br/><br/><sub><a href="golden-gate/installer/e2-source/tests/ownership_test.go">Safety test</a> · <a href="golden-gate/installer/e2-source/STATUS.md">E2 results</a></sub></td>
<td width="50%" valign="top"><a name="installer-008"></a><strong>Checking the plan</strong> <sub>· 008</sub><br/><strong>🟡 Under review</strong><br/><br/>We can compare the configuration with the approved plan. We still need to ensure that installation stops before the first write if a file or the selected drive changes.<br/><br/><sub><a href="golden-gate/installer/e2-source/STATUS.md">E2 results</a> · <a href="golden-gate/installer/r4.1-source/STATUS.md">Source tests</a></sub></td>
</tr>
</table>

### What each computer needs

<table>
<tr>
<td width="50%" valign="top"><a name="installer-009"></a><strong>15-inch MacBook Pro</strong> <sub>· 009</sub><br/><strong>🟡 Under review</strong><br/><br/>The simulated plan includes both Intel and NVIDIA graphics. We still need to verify what Recovery detects on the Mac and how the installer selects components for both GPUs.<br/><br/><sub><a href="golden-gate/hardware-profiles/apple/MacBookPro9,1.md">Hardware profile</a> · <a href="golden-gate/installer/e2-source/EVIDENCE.json">Evidence</a></sub></td>
<td width="50%" valign="top"><a name="installer-010"></a><strong>Core 2 Hackintosh</strong> <sub>· 010</sub><br/><strong>🔵 Source or separate test</strong><br/><br/>In simulation the installer identified the ASUS P5Q and rejected the plan. The processor lacks instructions required by the standard HAO runtime. The Core 2 version needs its own installer test.<br/><br/><sub><a href="golden-gate/installer/r4.1-source/STATUS.md">Source tests</a> · <a href="golden-gate/installer/e2-source/EVIDENCE.json">Evidence</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="installer-011"></a><strong>Startup files</strong> <sub>· 011</sub><br/><strong>🟡 Under review</strong><br/><br/>Each computer needs its own startup files and shared library cache. We’ll compare two independent builds for the same configuration.<br/><br/><sub><a href="golden-gate/installer/e2-source/BUILD.md">Build and test</a> · <a href="golden-gate/build-e/s4-source/BUILD.md">Earlier build</a></sub></td>
<td width="50%" valign="top"><a name="installer-012"></a><strong>Physical USB and a blank drive</strong> <sub>· 012</sub><br/><strong>🔴 Unresolved</strong><br/><br/>This test is on hold until we can protect the other drives. On a separate blank drive we’ll check that the display and keyboard work from Recovery through to the desktop.<br/><br/><sub><a href="golden-gate/installer/e2-source/STATUS.md">E2 results</a> · <a href="golden-gate/governance/ROADMAP.md">Test plan</a></sub></td>
</tr>
</table>

### Installing alongside another system, updates and upgrades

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

---

<a name="development"></a>

## Development on genuine Macs and Hackintosh systems

We moved the MacBook Pro system to its internal drive. On the Hackintosh, Golden Gate shares a drive with macOS Tahoe. The results below come from development on these two computers. The USB installer trial took place separately in a virtual machine.

<table>
<tr>
<td width="50%" valign="top"><strong>15-inch MacBook Pro from 2012</strong><br/><sub>Apple · Intel HD 4000 · GeForce GT 650M</sub><br/><br/><strong>Video calls and file transfers</strong><br/>Both callers could see and hear each other in FaceTime. We sent and received files with AirDrop. Incoming calls still take time to appear.<br/><br/><a href="#mbp">Explore MacBook Pro tests →</a></td>
<td width="50%" valign="top"><strong>Core 2 Quad Q9300</strong><br/><sub>Hackintosh · ASUS P5Q · GeForce GTX 780 Ti</sub><br/><br/><strong>Wi-Fi, maps and Windows drives</strong><br/>Wi-Fi worked. The small map in Weather updated. We read and wrote files on the Windows drive we tested. AirDrop reception still needs testing.<br/><br/><a href="#core">Explore Core 2 tests →</a></td>
</tr>
</table>

[Guides and sources](#construieste) · [What’s left on MacBook Pro](#mbp-next) · [What’s left on Core 2](#core-next)

---


<a name="mbp"></a>


## 2012 MacBook Pro

**MacBookPro9,1 · Intel HD 4000 · NVIDIA GeForce GT 650M · GMUX**

**Graphics and apps.** We tested accelerated graphics on both graphics processors. We worked with files in Finder and saw maps and animated backgrounds in Weather.

**Calls and files.** The MacBook appeared once in AirDrop and transferred files both ways. FaceTime video and audio worked, but the incoming call took 15 seconds to appear in the 13 December test. A mobile call took 30.2 seconds.

**Development.** Xcode opens directly and uses its own build service. We built and ran a Swift program. We can select the tools in Terminal. Xcode still rejects the same change in its settings window.

**The MacBook Pro boots from its internal SATA drive.** We moved the existing installation and checked how it behaved after a restart. All 17 S24 checks passed. The original Apple-signed `symptomsd` network service is running again. The owner also confirmed that the Mac shuts down normally.

**Test limits.** CoreWiFi remains modified. AMFI was disabled across the entire test Mac. This configuration is experimental. A clean install and a return to the previous version on this Mac still need testing.

[Hardware profile](golden-gate/hardware-profiles/apple/MacBookPro9,1.md) · [Results](golden-gate/build-e/s23-source/README.md) · [Build and recovery](golden-gate/build-e/s23-source/BUILD.md) · [Tests and limits](golden-gate/build-e/s23-source/EVIDENCE.json) · [Recipe register](golden-gate/build-e/s23-source/REGISTRY.json) · [Calls and AirDrop](golden-gate/build-e/s14-source/STATUS.md)

### Development timeline

<table>
<tr>
<td width="50%" valign="top"><sub>18–20.11.2026 · Build A</sub><br/><strong>First startup</strong><br/>We completed setup and reached the desktop on the MacBook Pro.<br/><br/><a href="golden-gate/ISTORIC-A-B.en.md">Timeline and evidence</a></td>
<td width="50%" valign="top"><sub>18–20.11.2026 · Build B</sub><br/><strong>Windows, icons and battery</strong><br/>We tested Finder, the Dock, the battery and both graphics processors.<br/><br/><a href="golden-gate/REGISTRU-TEHNIC-B.en.md">Timeline and evidence</a></td>
</tr>
<tr>
<td width="50%" valign="top"><sub>21–25.11.2026 · Build C</sub><br/><strong>Apps and developer tools</strong><br/>We tested Xcode, MacPorts and the full-size Weather map.<br/><br/><a href="golden-gate/build-c/README.md">Timeline and evidence</a></td>
<td width="50%" valign="top"><sub>30.11–01.12.2026 · Build D</sub><br/><strong>Graphics on the NVIDIA card</strong><br/>We explored how an older graphics card could display newer effects.<br/><br/><a href="golden-gate/build-e/CHRONOLOGY.md">Timeline and evidence</a></td>
</tr>
<tr>
<td width="50%" valign="top"><sub>02–10.12.2026 · Build E · E0–S4</sub><br/><strong>Icons return</strong><br/>We restored icons and Control Center after a clean installation.<br/><br/><a href="golden-gate/build-e/CHRONOLOGY.md">Timeline and evidence</a></td>
<td width="50%" valign="top"><sub>11–12.12.2026 · S5–S11</sub><br/><strong>Desktop after restart</strong><br/>S10 passed 68 tests. In S11 we checked the live log again after restarting.<br/><br/><a href="golden-gate/build-e/s11-source/STATUS.md">Timeline and evidence</a></td>
</tr>
<tr>
<td width="50%" valign="top"><sub>13.12.2026 · S12</sub><br/><strong>AirDrop both ways</strong><br/>We removed the duplicate device and tested sending and receiving files.<br/><br/><a href="golden-gate/build-e/s14-source/STATUS.md">Timeline and evidence</a></td>
<td width="50%" valign="top"><sub>13.12.2026 · S13–S14</sub><br/><strong>Video and audio calls</strong><br/>After an unsuccessful S13 test, calls worked in S14. The delay remained.<br/><br/><a href="golden-gate/build-e/s14-source/STATUS.md">Timeline and evidence</a></td>
</tr>
<tr>
<td width="50%" valign="top"><sub>15.12.2026 · S17–S18</sub><br/><strong>Preparing apps</strong><br/>S17 passed 38 tests and S18 passed 44. Each copy of VoiceOver Utility can use its own prepared data.<br/><br/><a href="golden-gate/build-e/s19-source/STATUS.md">Results and limits</a></td>
<td width="50%" valign="top"><sub>15.12.2026 · S19 · Xcode</sub><br/><strong>Xcode and a Swift program</strong><br/>All 52 S19 checks passed, along with 18 Xcode startup checks and 22 checks for tool selection in Terminal.<br/><br/><a href="golden-gate/build-e/s19-source/STATUS.md">Results and limits</a></td>
</tr>
<tr>
<td width="50%" valign="top"><sub>17–19.12.2026 · S20–S22</sub><br/><strong>Spotlight and Find My</strong><br/>We withdrew the change that failed in S20. In S21, Spotlight passed the second test with Safari closed. In S22, the Find My memory issue remained under observation.<br/><br/><a href="golden-gate/build-e/s23-source/README.md">Results</a> · <a href="golden-gate/build-e/s23-source/EVIDENCE.json">Evidence</a></td>
<td width="50%" valign="top"><sub>19–20.12.2026 · S23–S24</sub><br/><strong>Moving to the internal drive</strong><br/>S23 passed 20 SATA checks, including its 13 version checks. S24 passed 39 integrity checks. Another 17 Preboot entries remained unread.<br/><br/><a href="golden-gate/build-e/s23-source/README.md">Results</a> · <a href="golden-gate/build-e/s23-source/EVIDENCE.json">Evidence</a></td>
</tr>
</table>

### Issues and fixes over time

Open a group to see what happened and what we tested. Numbers identify issues in the project register. Earlier results apply to the stage shown.

<details>
<summary><strong>001–024 · 24 records</strong></summary>



<table>
<tr>
<td width="50%" valign="top"><a name="mbp-001"></a><strong>Building apps</strong> <sub>· 001</sub><br/><strong>🟢 Closed</strong><br/><br/>Routed-process DYLD policy was reconciled; genuine ARM64 LTO passed the R3 hardware test.<br/><br/><sub><a href="golden-gate/build-c/TOOLCHAIN-EVIDENCE.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-002"></a><strong>Opening apps made for Apple silicon</strong> <sub>· 002</sub><br/><strong>🟢 Closed</strong><br/><br/>ROUTED-DYLD r2 restored native behavior in scoped security tests.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261207-R3.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-003"></a><strong>Control Center</strong> <sub>· 003</sub><br/><strong>🟢 Closed</strong><br/><br/>SwiftUI ABI definitions reconcile ARM and Intel Optional representations; controls worked in the tests.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261207-R3.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-004"></a><strong>Reversed sliders and icons</strong> <sub>· 004</sub><br/><strong>🟢 Closed</strong><br/><br/>SkyLight narrow-return extension corrects RTL direction; hardware acceptance on 8 December, register later reconciled.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261208-R4.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-005"></a><strong>Weather in the menu bar</strong> <sub>· 005</sub><br/><strong>🟢 Closed</strong><br/><br/>WeatherKit STACKPACK definitions correct narrow ARM stack arguments; menu access was confirmed.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261207-R3.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-006"></a><strong>Opening Weather</strong> <sub>· 006</sub><br/><strong>🟢 Closed</strong><br/><br/>The same STACKPACK family corrects the ABI boundary; the app launches and remains usable.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261207-R3.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-007"></a><strong>Weather animations</strong> <sub>· 007</sub><br/><strong>🟢 Closed</strong><br/><br/>Legacy Metal Weather contract adaptation recovered the background; the later regression is tracked separately in 060.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261207-R3.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-008"></a><strong>The small map in Weather</strong> <sub>· 008</sub><br/><strong>🟢 Closed</strong><br/><br/>Metal Weather adaptation recovered the thumbnail in R3; precipitation is tracked separately in 061.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261207-R3.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-009"></a><strong>Resolving project dependencies in Xcode</strong> <sub>· 009</sub><br/><strong>🟢 Confirmed in testing</strong><br/><br/>Xcode found the packages required by the test project. The xcodebuild command completed without an error.<br/><br/><sub><a href="golden-gate/build-e/s19-source/STATUS.md">Results</a> · <a href="golden-gate/build-e/s19-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/build-e/s19-source/sources/07-xcode-normal/GG-XCODE-NORMAL-Proba.command">Details</a></sub></td>
<td width="50%" valign="top"><a name="mbp-010"></a><strong>How apps find their own files</strong> <sub>· 010</sub><br/><strong>🟢 Confirmed in testing</strong><br/><br/>The S19 fix lets the app identify its own files. The Swift compiler found the libraries in Xcode.<br/><br/><sub><a href="golden-gate/build-e/s19-source/STATUS.md">Results</a> · <a href="golden-gate/build-e/s19-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/build-e/s19-source/sources/04-identitate-r5k-CF-IDENTITY-r3/src/native_bundle_identity-r5k.gg.c">Details</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-011"></a><strong>Building and running a Swift program</strong> <sub>· 011</sub><br/><strong>🟢 Confirmed in testing</strong><br/><br/>Swift Package Manager built a program for the Intel processor. The program ran on the MacBook Pro.<br/><br/><sub><a href="golden-gate/build-e/s19-source/STATUS.md">Results</a> · <a href="golden-gate/build-e/s19-source/EVIDENCE.json">Evidence</a></sub></td>
<td width="50%" valign="top"><a name="mbp-012"></a><strong>On-screen feedback for Fn keys</strong> <sub>· 012</sub><br/><strong>⚪ Closed without patch</strong><br/><br/>Behavior was verified with Control Center; no separate MenuBarAgent patch is needed.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261208-R4.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-013"></a><strong>Dots under open apps in the Dock</strong> <sub>· 013</sub><br/><strong>🟢 Closed</strong><br/><br/>Correcting the SkyLight Boolean return recovered running indicators and Cmd+Tab in hardware tests.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261207-R3.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-014"></a><strong>The network icon with and without Ethernet</strong> <sub>· 014</sub><br/><strong>⚪ Closed without patch</strong><br/><br/>The primary-Ethernet interface behavior is native; the owner chose no patch.<br/><br/><sub><a href="golden-gate/build-e/s8-source/MBP91/registry-current/GG-PATCH-REGISTRY-R1.json">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-015"></a><strong>Blank icons after a restart</strong> <sub>· 015</sub><br/><strong>🟢 Closed</strong><br/><br/>K1c reconciled Intel/Kepler initialization and lowering; restart and cold boot were confirmed.<br/><br/><sub><a href="golden-gate/build-e/ICON-PERSISTENCE-K1c.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-016"></a><strong>Graphics acceleration on the NVIDIA card</strong> <sub>· 016</sub><br/><strong>🟢 Closed</strong><br/><br/>Identity-driven Kepler lowering and framebuffer activation passed attachment/glyph tests.<br/><br/><sub><a href="golden-gate/build-e/ICON-PERSISTENCE-K1c.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-017"></a><strong>Reusing prepared graphics effects</strong> <sub>· 017</sub><br/><strong>🟢 Closed</strong><br/><br/>A compatibility guard handles the sliceIDForDevice contract on legacy GPUs; scoped verification.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261207-R3.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-018"></a><strong>Menu responsiveness</strong> <sub>· 018</sub><br/><strong>⚪ Closed / historical stage</strong><br/><br/>Upstream Swift metadata memoization reduced latency; redundant local patches were retired.<br/><br/><sub><a href="golden-gate/build-e/s8-source/MBP91/registry-current/GG-PATCH-REGISTRY-R1.json">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-019"></a><strong>Finding developer tools</strong> <sub>· 019</sub><br/><strong>🟢 Closed</strong><br/><br/>Typed xcrun and dyld_get_image_versions boundaries were adapted in the runtime.<br/><br/><sub><a href="golden-gate/build-c/TOOLCHAIN-EVIDENCE.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-020"></a><strong>Opening projects in Xcode</strong> <sub>· 020</sub><br/><strong>🟢 Confirmed in testing</strong><br/><br/>Xcode now starts directly and uses its own Swift Build service. Tool selection in the settings window remains open in 083.<br/><br/><sub><a href="golden-gate/build-e/s19-source/STATUS.md">Results</a> · <a href="golden-gate/build-e/s19-source/EVIDENCE.json">Evidence</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-021"></a><strong>Repeated restarts during startup</strong> <sub>· 021</sub><br/><strong>⚪ Accepted limitation</strong><br/><br/>Missing thunk pairs cause aborts; only the required minimal IF set is installed.<br/><br/><sub><a href="golden-gate/build-e/s8-source/MBP91/registry-current/GG-PATCH-REGISTRY-R1.json">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-022"></a><strong>Icons in Finder</strong> <sub>· 022</sub><br/><strong>🟢 Closed</strong><br/><br/>HAOIF definitions correct the narrow root-identity return; the agent listener worked in the verified scope.<br/><br/><sub><a href="golden-gate/build-e/ICON-PERSISTENCE-K1c.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-023"></a><strong>Authentication prompts</strong> <sub>· 023</sub><br/><strong>🟡 Under observation</strong><br/><br/>The password dialog works; a new specific Metal compilation was not observed in the test window.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261210-S3-K1g.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-024"></a><strong>Opening Safari settings</strong> <sub>· 024</sub><br/><strong>🟢 Closed</strong><br/><br/>The correct cached Metal provider (R5B) removed the crash; Safari Settings hardware test accepted.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261209-R6E.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
</tr>
</table>


</details>


<details>
<summary><strong>025–048 · 25 records</strong></summary>



<table>
<tr>
<td width="50%" valign="top"><a name="mbp-025"></a><strong>The display when the camera starts</strong> <sub>· 025</sub><br/><strong>🟢 Closed</strong><br/><br/>The QuartzCore/WindowServer guard addresses the filter boundary; Photo Booth and FaceTime were tested.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261207-R3.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-026"></a><strong>Options in the Share menu</strong> <sub>· 026</sub><br/><strong>🟢 Closed</strong><br/><br/>AGGSPI-ORDER corrects native-boundary ordering; the Share menu recovered on hardware.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261207-R3.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-027"></a><strong>Background transfers</strong> <sub>· 027</sub><br/><strong>🟢 Closed</strong><br/><br/>A common unresolved-import rule also covers lazy binding; the second boot confirmed scoped stability.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261208-R4.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-028"></a><strong>Camera reliability</strong> <sub>· 028</sub><br/><strong>🟢 Confirmed by the owner</strong><br/><br/>The camera worked in video tests after the S3 fix. The owner confirmed it was usable.<br/><br/><sub><a href="golden-gate/build-e/s23-source/README.md">Results</a> · <a href="golden-gate/build-e/s23-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/build-e/s14-source/STATUS.md">History</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-029"></a><strong>Starting Python with Apple’s tools</strong> <sub>· 029</sub><br/><strong>🟢 Closed</strong><br/><br/>Launch policy and architecture preference were corrected; CLT Python worked in the S3 inventory.<br/><br/><sub><a href="golden-gate/build-c/TOOLCHAIN-EVIDENCE.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-030"></a><strong>Diagnosing Python startup errors</strong> <sub>· 030</sub><br/><strong>🟢 Closed</strong><br/><br/>The S3 inventory no longer shows the prior messages; no uninstalled candidate is separately promoted.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261210-S3-K1g.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-031"></a><strong>Updating the compatibility software</strong> <sub>· 031</sub><br/><strong>🟢 Closed</strong><br/><br/>The e0422273 base was integrated with local deltas retained and accepted on R3 hardware.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261207-R3.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-032"></a><strong>Previewing 3D models</strong> <sub>· 032</sub><br/><strong>⚪ Accepted limitation</strong><br/><br/>L1 repaired the HAO loading boundary; the GT 650M Placement Heap limit remains.<br/><br/><sub><a href="golden-gate/build-e/s8-source/STATUS.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-033"></a><strong>Switching weather map layers</strong> <sub>· 033</sub><br/><strong>🟢 Closed</strong><br/><br/>Texture and depth/stencil guards enabled layer switching and returning from the large map.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261209-R6E.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-034"></a><strong>Picture and sound in FaceTime</strong> <sub>· 034</sub><br/><strong>🟢 Confirmed in real calls</strong><br/><br/>S14: picture and sound in both directions, plus mobile-call audio. Video negotiation compatibility preserves observed quality; HEVC is not qualified, and call delay remains at 076.<br/><br/><sub><a href="golden-gate/build-e/s14-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/build-e/s14-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/build-e/s14-source/D-garda-AVC-S13/sursa/r2">Source / details</a> · <a href="golden-gate/build-e/s14-source/A-registru/GG-PATCH-REGISTRY-R1.json">Register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-035"></a><strong>Flicker in transparent areas</strong> <sub>· 035</sub><br/><strong>🟢 Closed</strong><br/><br/>The owner confirmed that the flicker has stopped on the GeForce GT 650M.<br/><br/><sub><a href="golden-gate/build-e/s23-source/README.md">Results</a> · <a href="golden-gate/build-e/s23-source/EVIDENCE.json">Evidence</a></sub></td>
<td width="50%" valign="top"><a name="mbp-036"></a><strong>Sharing files between devices</strong> <sub>· 036</sub><br/><strong>🟢 Closed</strong><br/><br/>Swift-boundary corrections were integrated progressively; S10 two-way transfers provide the functional witness.<br/><br/><sub><a href="golden-gate/build-e/s10-source/STATUS.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-037"></a><strong>Using disks and USB sticks</strong> <sub>· 037</sub><br/><strong>🟢 Closed</strong><br/><br/>FAT/exFAT native-driver routing and NTFS guard; read/write accepted without claiming every layout.<br/><br/><sub><a href="golden-gate/build-e/s8-source/GG-RECONCILIERE-S8-R1.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-037b"></a><strong>Accessing the startup partition</strong> <sub>· 037B</sub><br/><strong>🟢 Closed</strong><br/><br/>FAT filesystem routing recovered mounting in the hardware test; does not authorize EFI writes.<br/><br/><sub><a href="golden-gate/build-e/s8-source/GG-RECONCILIERE-S8-R1.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-038"></a><strong>Resetting Control Center</strong> <sub>· 038</sub><br/><strong>⚪ Closed without patch</strong><br/><br/>XPC verification confirmed native panel reset, not menu-bar icon reset.<br/><br/><sub><a href="golden-gate/build-e/s8-source/MBP91/registry-current/GG-PATCH-REGISTRY-R1.json">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-039"></a><strong>Sending files with AirDrop</strong> <sub>· 039</sub><br/><strong>🟢 Closed</strong><br/><br/>ABI and runtime corrections enabled transfer; both S10 directions had matching digests.<br/><br/><sub><a href="golden-gate/build-e/s10-source/STATUS.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-040"></a><strong>Using Windows disks</strong> <sub>· 040</sub><br/><strong>🟢 Closed</strong><br/><br/>BOOTCAMP read-write mounting is confirmed through authorized macFUSE/ntfs-3g integration; not universal AuxKC support.<br/><br/><sub><a href="golden-gate/build-e/s8-source/GG-RECONCILIERE-S8-R1.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-041"></a><strong>Checks before installation</strong> <sub>· 041</sub><br/><strong>🟡 Follow-up needed</strong><br/><br/>We check the selected drive and recovery options before installation. Cleanup of temporary directories still needs verification.<br/><br/><sub><a href="golden-gate/build-e/s23-source/README.md">Results</a> · <a href="golden-gate/build-e/s23-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/installer/README.md">Installation</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-042"></a><strong>Graphics processing on GeForce</strong> <sub>· 042</sub><br/><strong>🟡 Under observation</strong><br/><br/>The layouts signature did not recur in the monitored interval; reopen only on regression.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261210-S3-K1g.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-043"></a><strong>Green camera light</strong> <sub>· 043</sub><br/><strong>🟢 Confirmed by the owner</strong><br/><br/>The owner confirmed that the green light goes out after the app using the camera closes.<br/><br/><sub><a href="golden-gate/build-e/s23-source/README.md">Results</a> · <a href="golden-gate/build-e/s23-source/EVIDENCE.json">Evidence</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-044"></a><strong>External display through a Thunderbolt hub</strong> <sub>· 044</sub><br/><strong>⚪ Deferred</strong><br/><br/>Direct adapter works; hub deferred until after SSD migration.<br/><br/><sub><a href="golden-gate/build-e/s8-source/MBP91/registry-current/GG-PATCH-REGISTRY-R1.json">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-045"></a><strong>How long apps take to open the first time</strong> <sub>· 045</sub><br/><strong>⚪ Earlier result</strong><br/><br/>S14 tests showed no clear improvement in launch times. Monitoring of Swift apps has ended. Incoming call delays are measured separately.<br/><br/><sub><a href="golden-gate/build-e/s23-source/README.md">Results</a> · <a href="golden-gate/build-e/s23-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/build-e/s14-source/STATUS.md">History</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-046"></a><strong>Finding files with Spotlight</strong> <sub>· 046</sub><br/><strong>⚪ Accepted limitation</strong><br/><br/>Native ObjC boundary was completed; hybridsearchd remains disabled by operational decision.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261209-R6E.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-047"></a><strong>Checking startup settings</strong> <sub>· 047</sub><br/><strong>⚪ Handled separately</strong><br/><br/>Provenance verification belongs to the owner and coordinator; no agent EFI modification.<br/><br/><sub><a href="golden-gate/governance/ARCHITECTURE.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-048"></a><strong>Overlapping desktop icons</strong> <sub>· 048</sub><br/><strong>⚪ Closed without patch</strong><br/><br/>Finder behavior handled without a patch; manual workaround documented, not automated.<br/><br/><sub><a href="golden-gate/build-e/s8-source/MBP91/registry-current/GG-PATCH-REGISTRY-R1.json">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%"></td>
</tr>
</table>


</details>


<details>
<summary><strong>049–072 · 24 records</strong></summary>



<table>
<tr>
<td width="50%" valign="top"><a name="mbp-049"></a><strong>Prohibition symbol on Xcode tools</strong> <sub>· 049</sub><br/><strong>🟢 Closed</strong><br/><br/>LaunchServices association and launcher slices recovered icons in the tested scope.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261209-R6E.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-050"></a><strong>Icons, widgets and Safari after an update</strong> <sub>· 050</sub><br/><strong>🟢 Closed</strong><br/><br/>Duplicate on-disk provider was retired; the single R5B cached route recovered the interface.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261209-R6E.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-051"></a><strong>Desktop wallpaper and camera</strong> <sub>· 051</sub><br/><strong>🟢 Closed</strong><br/><br/>R6E removed problematic WithObserver redirects; wallpaper and camera were confirmed.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261209-R6E.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-052"></a><strong>Repeated failures while preparing graphics</strong> <sub>· 052</sub><br/><strong>🟢 Closed</strong><br/><br/>Compiler guard accepted since S3; S9/S10 recorded no crashes in the tested window.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261210-S3-K1g.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-053"></a><strong>Find My in the background</strong> <sub>· 053</sub><br/><strong>🟡 Monitoring</strong><br/><br/>In S22, the Find My service could still exceed its memory limit. We are watching for further stops during everyday use.<br/><br/><sub><a href="golden-gate/build-e/s23-source/README.md">Results</a> · <a href="golden-gate/build-e/s23-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/build-e/s19-source/EVIDENCE.json">History</a></sub></td>
<td width="50%" valign="top"><a name="mbp-054"></a><strong>Network computers in Finder</strong> <sub>· 054</sub><br/><strong>🟢 Closed</strong><br/><br/>Network reappeared and was confirmed on hardware; no dedicated patch.<br/><br/><sub><a href="golden-gate/build-e/s8-source/STATUS.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-055"></a><strong>3D files in Preview</strong> <sub>· 055</sub><br/><strong>🔴 Known limitation</strong><br/><br/>We withdrew the change for USDZ files. Positioning 3D objects in Preview remains a problem.<br/><br/><sub><a href="golden-gate/build-e/s23-source/README.md">Results</a> · <a href="golden-gate/build-e/s23-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/build-e/s19-source/EVIDENCE.json">History</a></sub></td>
<td width="50%" valign="top"><a name="mbp-056"></a><strong>Receiving files with AirDrop</strong> <sub>· 056</sub><br/><strong>🟢 Closed</strong><br/><br/>Swift and runtime corrections retained; receive and send passed in S10.<br/><br/><sub><a href="golden-gate/build-e/s10-source/STATUS.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-057"></a><strong>Readable diagnostic messages</strong> <sub>· 057</sub><br/><strong>🔴 Partially resolved</strong><br/><br/>At the S11 restart, adapter messages were readable, but the general log had 551 unreadable messages out of 269,970. This is separate from the successful log stream check (071).<br/><br/><sub><a href="golden-gate/build-e/s14-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/build-e/s14-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/build-e/s11-source/RESTART-READBACK.json">Source / details</a> · <a href="golden-gate/build-e/s14-source/A-registru/GG-PATCH-REGISTRY-R1.json">Register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-058"></a><strong>Graphics messages in Terminal</strong> <sub>· 058</sub><br/><strong>🟢 Closed</strong><br/><br/>DIAG-QUIET separates diagnostics from normal output; S3 integration accepted.<br/><br/><sub><a href="golden-gate/build-e/CHECKPOINT-20261210-S3-K1g.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-059"></a><strong>Approving remote commands</strong> <sub>· 059</sub><br/><strong>⚪ Engineering rule</strong><br/><br/>Scripts use the established authorization route; workflow rule, no HAO patch.<br/><br/><sub><a href="golden-gate/build-e/s8-source/MBP91/registry-current/GG-PATCH-REGISTRY-R1.json">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-060"></a><strong>Animated background in Weather</strong> <sub>· 060</sub><br/><strong>🟢 Confirmed by the owner</strong><br/><br/>We restored the animation in S4. The owner confirmed that Weather displays its animated background.<br/><br/><sub><a href="golden-gate/build-e/s23-source/README.md">Results</a> · <a href="golden-gate/build-e/s23-source/EVIDENCE.json">Evidence</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-061"></a><strong>Precipitation on the small map</strong> <sub>· 061</sub><br/><strong>🟢 Confirmed by the owner</strong><br/><br/>After the S5 graphics change, the small map in Weather displays precipitation again on this Mac.<br/><br/><sub><a href="golden-gate/build-e/s23-source/README.md">Results</a> · <a href="golden-gate/build-e/s23-source/EVIDENCE.json">Evidence</a></sub></td>
<td width="50%" valign="top"><a name="mbp-062"></a><strong>Network service stability</strong> <sub>· 062</sub><br/><strong>🟢 Confirmed in S24</strong><br/><br/>CoreWiFi loads a helper for the missing function. The original Apple-signed symptomsd service runs again. Wi-Fi reconnection after wake still needs testing.<br/><br/><sub><a href="golden-gate/build-e/s23-source/README.md">Results</a> · <a href="golden-gate/build-e/s23-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/build-e/s23-source/sources/wifi/gg_cwf_gap.c">Code</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-063"></a><strong>Error reporting reliability</strong> <sub>· 063</sub><br/><strong>🟡 Under observation</strong><br/><br/>The S11 receipt recorded one crash since installation and zero after restart. S12 reported no crashes in its test window. Root cause and longer-term behaviour remain to be checked.<br/><br/><sub><a href="golden-gate/build-e/s14-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/build-e/s14-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/build-e/s11-source/RESTART-READBACK.json">Source / details</a> · <a href="golden-gate/build-e/s14-source/A-registru/GG-PATCH-REGISTRY-R1.json">Register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-064"></a><strong>Xcode appeared twice in the Dock</strong> <sub>· 064</sub><br/><strong>⚪ Earlier result</strong><br/><br/>The previous fix for the duplicate icon has been retired. Xcode now opens from its usual location.<br/><br/><sub><a href="golden-gate/build-e/s19-source/STATUS.md">Results</a> · <a href="golden-gate/build-e/s19-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/build-e/s8-source/STATUS.md">History</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-065"></a><strong>Files needed to repeat the tests</strong> <sub>· 065</sub><br/><strong>⚪ Handled separately</strong><br/><br/>SOURCE-CLOSURE is the single register; recovery belongs to the coordinator and Current Golden.<br/><br/><sub><a href="golden-gate/source-closure/SOURCE-CLOSURE.json">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-066"></a><strong>The MacBook restarted at shutdown</strong> <sub>· 066</sub><br/><strong>🟢 Closed by the owner</strong><br/><br/>The owner confirmed normal shutdown after adjusting the EFI configuration. The exact cause was not independently established. The S11 input-device observation remains in the history.<br/><br/><sub><a href="golden-gate/build-e/s23-source/README.md">Results</a> · <a href="golden-gate/build-e/s23-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/build-e/s11-source/RESTART-READBACK.json">History</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-067"></a><strong>Reliability of Swift apps</strong> <sub>· 067</sub><br/><strong>🟢 Closed</strong><br/><br/>L6 reconciliation and S8 testing closed the symptom in scope; retain useful guards.<br/><br/><sub><a href="golden-gate/build-e/s8-source/STATUS.md">Technical dossier</a> · <a href="golden-gate/build-e/s10-source/REGISTRY.json">Public register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-068"></a><strong>Duplicate devices in AirDrop</strong> <sub>· 068</sub><br/><strong>🟢 Closed in S12</strong><br/><br/>SWIFT-ACFUNCS completes HAO's registration of Swift accessible functions. The MacBook appeared once on both iMac and iPhone; files transferred in both directions matched their digests.<br/><br/><sub><a href="golden-gate/build-e/s14-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/build-e/s14-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/build-e/s14-source/C-L10-S12/sursa-L10/29-HAO-SWIFT-ACFUNCS-r1.patch">Source / details</a> · <a href="golden-gate/build-e/s14-source/A-registru/GG-PATCH-REGISTRY-R1.json">Register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-069"></a><strong>Graphics calculations on GeForce GT 650M</strong> <sub>· 069</sub><br/><strong>🟢 Confirmed in S12</strong><br/><br/>The AIR-I16 adaptation from Core2 research again passed the MPS checks on both GPUs: 10/10; six functions legalized, zero refusals.<br/><br/><sub><a href="golden-gate/build-e/s14-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/build-e/s14-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/build-e/s10-source/src/AirI16.mm">Source / details</a> · <a href="golden-gate/build-e/s14-source/A-registru/GG-PATCH-REGISTRY-R1.json">Register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-070"></a><strong>Finder menus</strong> <sub>· 070</sub><br/><strong>⚪ Monitoring ended</strong><br/><br/>The menu safeguard did not need to intervene during the S19 test. The owner ended monitoring.<br/><br/><sub><a href="golden-gate/build-e/s23-source/README.md">Results</a> · <a href="golden-gate/build-e/s23-source/EVIDENCE.json">Evidence</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-071"></a><strong>Viewing live system logs</strong> <sub>· 071</sub><br/><strong>🟢 Closed in test scope</strong><br/><br/>MAINSTACK-KEEP: log stream ran for 12 seconds after the S11 restart (1,807 timestamped messages) and again in S12. Full log decoding is a separate issue (057).<br/><br/><sub><a href="golden-gate/build-e/s14-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/build-e/s14-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/build-e/s11-source/RESTART-READBACK.json">Source / details</a> · <a href="golden-gate/build-e/s14-source/A-registru/GG-PATCH-REGISTRY-R1.json">Register</a></sub></td>
<td width="50%" valign="top"><a name="mbp-072"></a><strong>Starting up after updates</strong> <sub>· 072</sub><br/><strong>🔴 Open</strong><br/><br/>After an update, the startup configuration must match the installed system version. This still needs testing on this Mac.<br/><br/><sub><a href="golden-gate/build-e/s19-source/STATUS.md">Results</a> · <a href="golden-gate/build-e/s19-source/EVIDENCE.json">Evidence</a></sub></td>
</tr>
</table>


</details>


<details>
<summary><strong>073–085 · 13 entries · Latest results</strong></summary>

<table>
<tr>
<td width="50%" valign="top"><a name="mbp-073"></a><strong>Precompiled application code</strong> <sub>· 073</sub><br/><strong>🟢 Manifest verified</strong><br/><br/>We checked all 2,875 entries in the AOT manifest. The publication review did not reread each file on the Mac.<br/><br/><sub><a href="golden-gate/build-e/s23-source/README.md">Results</a> · <a href="golden-gate/build-e/s23-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/build-e/s19-source/EVIDENCE.json">History</a></sub></td>
<td width="50%" valign="top"><a name="mbp-074"></a><strong>App access to system features</strong> <sub>· 074</sub><br/><strong>🔴 Research</strong><br/><br/>The Tahoe compatibility layer differs from Golden's. Effects on services and apps remain under investigation while preserving normal authorization and isolation.<br/><br/><sub><a href="golden-gate/build-e/s14-source/STATUS.md">Result and explanation</a> · <a href="golden-gate/build-e/s14-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/build-e/s14-source/A-registru/GG-PATCH-REGISTRY-R1.json">Register</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-075"></a><strong>Unlocking with Apple Watch</strong> <sub>· 075</sub><br/><strong>⚪ No public confirmation</strong><br/><br/>The code includes an adaptation. Unlocking this Mac with the watch has no public confirmation test.<br/><br/><sub><a href="golden-gate/build-e/s19-source/STATUS.md">Results</a> · <a href="golden-gate/build-e/s19-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/build-e/s19-source/sources/04-identitate-r5k-CF-IDENTITY-r3/src/native_bundle_identity-r5k.gg.c">Details</a> · <a href="golden-gate/build-e/s14-source/STATUS.md">History</a></sub></td>
<td width="50%" valign="top"><a name="mbp-076"></a><strong>Incoming call delay</strong> <sub>· 076</sub><br/><strong>🟡 Retest pending</strong><br/><br/>In S14, FaceTime calls appeared after 15 seconds and mobile calls after 30.2 seconds. We still need to measure these delays on internal SATA.<br/><br/><sub><a href="golden-gate/build-e/s23-source/README.md">Results</a> · <a href="golden-gate/build-e/s23-source/EVIDENCE.json">Evidence</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-077"></a><strong>Response times in Swift apps</strong> <sub>· 077</sub><br/><strong>⚪ Monitoring ended</strong><br/><br/>The owner ended monitoring. We have not established a link to delayed incoming calls.<br/><br/><sub><a href="golden-gate/build-e/s23-source/README.md">Results</a> · <a href="golden-gate/build-e/s23-source/EVIDENCE.json">Evidence</a></sub></td>
<td width="50%" valign="top"><a name="mbp-078"></a><strong>Messages in iCloud</strong> <sub>· 078</sub><br/><strong>🔴 Open</strong><br/><br/>Deletion syncing across devices still needs testing. No link to the client identity issue in Settings has been demonstrated.<br/><br/><sub><a href="golden-gate/build-e/s23-source/README.md">Results</a> · <a href="golden-gate/build-e/s23-source/EVIDENCE.json">Evidence</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-079"></a><strong>Reading older graphics files</strong> <sub>· 079</sub><br/><strong>🔵 Documented in source</strong><br/><br/>The test code checks for a safeguard used when reading Metal graphics archives. Each app still needs its own functional test.<br/><br/><sub><a href="golden-gate/build-e/s19-source/STATUS.md">Results</a> · <a href="golden-gate/build-e/s19-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/build-e/s19-source/sources/05-tranzactii-S17-S18-S19/S18/dupa/mkdupa18.py">Details</a></sub></td>
<td width="50%" valign="top"><a name="mbp-080"></a><strong>Two copies of VoiceOver Utility</strong> <sub>· 080</sub><br/><strong>🟢 Confirmed in S19</strong><br/><br/>The two copies used separate files in S19. A further check of mapped filenames was deferred.<br/><br/><sub><a href="golden-gate/build-e/s23-source/README.md">Results</a> · <a href="golden-gate/build-e/s23-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/build-e/s19-source/EVIDENCE.json">History</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-081"></a><strong>Xcode opens directly</strong> <sub>· 081</sub><br/><strong>🟢 Confirmed in testing</strong><br/><br/>All 18 checks passed with the original app and its own build service. The old launcher and helper service were archived.<br/><br/><sub><a href="golden-gate/build-e/s19-source/STATUS.md">Results</a> · <a href="golden-gate/build-e/s19-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/build-e/s19-source/sources/07-xcode-normal/GG-XCODE-NORMAL-Proba.command">Details</a></sub></td>
<td width="50%" valign="top"><a name="mbp-082"></a><strong>Choosing Xcode tools in Terminal</strong> <sub>· 082</sub><br/><strong>🟢 Confirmed in testing</strong><br/><br/>All 22 checks of command-line selection and the selected tools passed. Choosing tools in the Xcode window is a separate test.<br/><br/><sub><a href="golden-gate/build-e/s19-source/STATUS.md">Results</a> · <a href="golden-gate/build-e/s19-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/build-e/s19-source/sources/07-xcode-normal/locations/GG-XCODE-Locations-Proba.command">Details</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-083"></a><strong>Switching versions in Xcode settings</strong> <sub>· 083</sub><br/><strong>🔴 Open</strong><br/><br/>In Settings → Locations, the service rejects the change when checking the signature of the requesting program. Selection in Terminal works.<br/><br/><sub><a href="golden-gate/build-e/s19-source/STATUS.md">Results</a> · <a href="golden-gate/build-e/s19-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/build-e/s19-source/sources/07-xcode-normal/locations/GG-XCODE-Locations-Diag.command">Details</a></sub></td>
<td width="50%" valign="top"><a name="mbp-084"></a><strong>Spotlight</strong> <sub>· 084</sub><br/><strong>🟢 Confirmed in the S21 test</strong><br/><br/>The indexing service passed the second test with Safari closed. Operation with Safari open requires a separate test.<br/><br/><sub><a href="golden-gate/build-e/s23-source/README.md">Results</a> · <a href="golden-gate/build-e/s23-source/EVIDENCE.json">Evidence</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><a name="mbp-085"></a><strong>Application security</strong> <sub>· 085</sub><br/><strong>🔴 Open</strong><br/><br/>AMFI is disabled system-wide on the test MacBook. We do not recommend this configuration for everyday use.<br/><br/><sub><a href="golden-gate/build-e/s23-source/README.md">Results</a> · <a href="golden-gate/build-e/s23-source/EVIDENCE.json">Evidence</a></sub></td>
<td width="50%"></td>
</tr>
</table>

</details>


<a name="mbp-next"></a>

### What still needs work on MacBook Pro

<table>
<tr>
<td width="50%" valign="top"><strong>Incoming calls appear late</strong><br/>The system now runs on internal SATA. We still need to measure how long it takes incoming calls to appear.<br/><br/><sub><a href="golden-gate/build-e/s23-source/README.md">View results</a> · <a href="#user-content-mbp-076">Issue details</a></sub></td>
<td width="50%" valign="top"><strong>Find My reliability</strong><br/>We are checking whether memory use causes the location service to stop during everyday use.<br/><br/><sub><a href="golden-gate/build-e/s23-source/README.md">View results</a> · <a href="#user-content-mbp-053">Issue details</a></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><strong>Message syncing</strong><br/>We need to check whether deleting a message on one device removes it from the other devices connected to iCloud.<br/><br/><sub><a href="golden-gate/build-e/s23-source/README.md">View results</a> · <a href="#user-content-mbp-078">Issue details</a></sub></td>
<td width="50%" valign="top"><strong>Choosing tools in Xcode</strong><br/>The settings window rejects the change during an app signature check. We can make the selection in Terminal.<br/><br/><sub><a href="golden-gate/build-e/s23-source/README.md">View results</a> · <a href="#user-content-mbp-083">Issue details</a></sub></td>
</tr>
</table>

We are also tracking [application security](#user-content-mbp-085), [startup after updates](#user-content-mbp-072) and [3D files in Preview](#user-content-mbp-055).

---


<a name="core"></a>


## Core 2 Quad Q9300 — Hackintosh

**ASUS P5Q · Penryn · NVIDIA GeForce GTX 780 Ti**

**Wi-Fi and camera.** We connected the computer to [Wi-Fi](#user-content-core-037). The USB camera produced a picture and its green light turned off after we closed FaceTime and Photo Booth.

**Weather and external drives.** The small Weather map updates. We read and wrote files on the Windows drive in our test (NTFS). The FAT and exFAT drives we tested also worked.

**Last confirmed startup.** The computer started after we went back to R8 and restored the previous USB port configuration. Two things changed, so we cannot tell which made the difference. We reinstalled R9 and still need to check it after startup.

**For developers.** A minimal MacPorts setup works. Using Xcode and its build tools on Core 2 took extra steps.

[Results](golden-gate/core2/r11-source/STATUS.md) · [Build and recovery](golden-gate/core2/r11-source/BUILD.md) · [Tests and limits](golden-gate/core2/r11-source/EVIDENCE.json) · [Earlier tests and camera](golden-gate/core2/r10-source/STATUS.md) · [Core 2 timeline](golden-gate/core2/CHRONOLOGY.md)

### Development timeline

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

### Issues and fixes over time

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


<a name="core-next"></a>

### What still needs work on Core 2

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

---
<a name="construieste"></a>

## Source files, guides and recovery

Start with the [build guide](golden-gate/BUILD-GUIDE.md), then choose the computer. Each guide explains what you can build from public sources and what is missing for a complete installation. The project does not distribute a ready-to-install macOS image.

<table>
<tr>
<td width="50%" valign="top"><strong>MacBook Pro · S24</strong><br/><a href="golden-gate/build-e/s23-source/BUILD.md">Build, verification and recovery</a><br/><a href="golden-gate/build-e/s23-source/README.md">Results</a> · <a href="golden-gate/build-e/s23-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/build-e/s23-source/SOURCES.json">Source files</a><br/><br/>We reconstructed the source code. With the tools we tested, the main library failed to build and the identity library differed from the one on the Mac.<br/><br/><a href="golden-gate/build-e/CHRONOLOGY.md">Earlier stages</a> · <a href="golden-gate/build-e/s14-source/A-registru/GG-MANIFEST-MBP91-R1.json">S14 archive</a></td>
<td width="50%" valign="top"><strong>Core 2 · R11</strong><br/><a href="golden-gate/core2/r11-source/BUILD.md">Build, verification and recovery</a><br/><a href="golden-gate/core2/r11-source/STATUS.md">Results</a> · <a href="golden-gate/core2/r11-source/EVIDENCE.json">Evidence</a> · <a href="golden-gate/core2/r11-source/INTAKE.json">Source files</a><br/><br/><a href="golden-gate/core2/CHRONOLOGY.md">Earlier stages</a> · <a href="golden-gate/core2/r10-source/BUNDLES.json">R10 source files</a></td>
</tr>
<tr>
<td width="50%" valign="top"><strong>Installation, updates and repair</strong><br/><a href="golden-gate/installer/e2-source/BUILD.md">E2 build and verification guide</a><br/><a href="golden-gate/installer/e2-source/STATUS.md">Virtual USB test</a> · <a href="golden-gate/installer/e2-source/EVIDENCE.json">Evidence</a><br/><br/><a href="golden-gate/installer/r4.1-source/BUILD.md">R4.1 sources</a> · <a href="golden-gate/installer/r4.1-d-vm/STATUS.md">Earlier virtual test</a><br/><a href="golden-gate/installer/README.md">How the installer works</a></td>
<td width="50%" valign="top"><strong>What is still missing</strong><br/><a href="golden-gate/source-closure/ACTIVE-BASELINES.md">Tested versions</a><br/><a href="golden-gate/source-closure/SOURCE-CLOSURE.json">Missing sources and pending checks</a><br/><br/><a href="golden-gate/governance/ARCHITECTURE.md">Project strategy</a></td>
</tr>
</table>

## Gallery and history

<table>
<tr>
<td width="50%" valign="top"><a href="golden-gate/images/mbp91/01-golden-gate-desktop-h264.webp"><img src="golden-gate/images/mbp91/01-golden-gate-desktop-h264.webp" width="100%" alt="MacBook Pro desktop" /></a><br/><strong>MacBookPro9,1</strong><br/><sub>Authentic development capture</sub></td>
<td width="50%" valign="top"><a href="golden-gate/images/core2/core2-first-desktop-20261209-185259.webp"><img src="golden-gate/images/core2/core2-first-desktop-20261209-185259.webp" width="100%" alt="Core 2 desktop" /></a><br/><strong>Core 2 Q9300</strong><br/><sub>First authentic capture, 9 December</sub></td>
</tr>
</table>


[Full gallery](golden-gate/GALLERY.md) · [Project journey](golden-gate/PROJECT-JOURNEY.md)


## The people behind Golden Gate

| Contributor | Role and contribution | Project / source |
|:--|:--|:--|
| **[lythka](https://github.com/lythka)** | Original HAO author and foundation | [HAO Patcher](https://github.com/lythka/hao) · [HAO Runtime](https://github.com/lythka/hao-runtime) |
| **[StefanAlMare](https://github.com/StefanAlMare)** | Golden Gate creator, project owner, strategy and physical hardware validation | [Official site](https://github.com/StefanAlMare) |
| **[ChatGPT · OpenAI](https://openai.com)** | AI project coordination, architecture, technical research, audit and documentation | [Official site](https://openai.com) |
| **[Claude · Anthropic](https://www.anthropic.com)** | AI implementation engineer, diagnostics, code and qualification | [Official site](https://www.anthropic.com) |
| **[Codex · OpenAI](https://openai.com)** | Earlier implementation and engineering assistance | [Official site](https://openai.com) |

### Independent researchers and technical contributions

| Contributor | Role and contribution | Project / source |
|:--|:--|:--|
| **[KGP](https://github.com/kgp-macPro)** | X299, Radeon graphics and compatibility research | [HAO-X299](https://github.com/kgp-macPro/HAO-X299) |
| **[Moon Tran / moony-agent](https://github.com/minhnhan-tran)** | Hackintosh, Swift ABI and system integration research | [macOS27-HacktinMac](https://github.com/minhnhan-tran/macOS27-HacktinMac) |
| **[Henrique](https://github.com/henriquejsza)** | Intel Iris Xe and Dell Vostro research | [Vostro 3520](https://github.com/henriquejsza/hao-patcher/tree/vostro3520) |
| **[Trung Kiên](https://github.com/trungkiengrxer)** | Graphics and Liquid Glass research | [GoldenGateGlassBackport](https://github.com/trungkiengrxer/GoldenGateGlassBackport) |
| **[Tarek Wasfy](https://github.com/tarekwasfy01)** | Intel Xcode compatibility research | [Intel HAO Xcode](https://github.com/tarekwasfy01/Intel-Hao-Xcode27---Xcode-27-on-Intel-MacOS-26) |
| **[JulioNectar](https://github.com/JulioNectar)** | Intel Iris Xe and Hackintosh research | [XPS13 Plus](https://github.com/JulioNectar/Hackintosh-XPS13Plus-IrisXe-Tahoe) |
| **[cook0001](https://github.com/cook0001)** | Native Intel Golden Gate and Recovery research | [OpenCore-Patcher-GoldenGate](https://github.com/cook0001/OpenCore-Patcher-GoldenGate) |
| **[laobamac](https://github.com/laobamac)** | Broadcom Wi-Fi and native audio research | [SimpleBCM](https://github.com/laobamac/SimpleBCM) · [SimpleHDA](https://github.com/laobamac/SimpleHDA) |

Attribution distinguishes original work, adopted contributions and research references; it does not imply code adoption, endorsement or qualification on our hardware.

### Open-source foundations and dependencies

| Author / project | Material |
|:--|:--|
| [Dortania](https://github.com/dortania/OpenCore-Legacy-Patcher) | OpenCore Legacy Patcher |
| [Acidanthera](https://github.com/acidanthera) | OpenCore / Lilu / MacKernelSDK |
| [macFUSE](https://github.com/macfuse/macfuse) | macFUSE |
| [NTFS-3G](https://github.com/tuxera/ntfs-3g) | NTFS-3G |
| [MacPorts](https://github.com/macports) | MacPorts |
| [Swift Build](https://github.com/swiftlang/swift-build) | Swift Build |

[Detailed research credits](golden-gate/governance/EXTERNAL-RESEARCH.md) · [Licences and notices](golden-gate/LEGAL.md)

## Use, sharing and commercial permissions

Golden Gate encourages personal use, education, independent research and the sharing of technical knowledge. For original Golden Gate materials expressly designated non-commercial, resale, commercial redistribution and incorporation into commercial products require prior written permission from [StefanAlMare](https://github.com/StefanAlMare). Rights already granted under MIT and other applicable licences remain unchanged.

[Use and sharing policy](golden-gate/USE-AND-SHARING.md) · [MIT](LICENSE) · [Notices](NOTICE.md)

AI-assisted development is subject to the applicable service terms: [OpenAI Europe Terms of Use](https://openai.com/policies/eu-terms-of-use/) and [Anthropic Consumer Terms](https://www.anthropic.com/legal/consumer-terms). These terms do not replace software licences.

---
<div align="center">
<strong>Golden Gate — built on HAO, developed to evolve.</strong><br/>
<sub>Independent experimental research. Not affiliated with Apple. No proprietary Apple software, macOS images, EFI configurations or SimpleBCM implementation are distributed.</sub>
</div>

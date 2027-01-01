# ASUS P8Z77-V · Golden Gate 27.3 → 27.3.1

[Back to ASUS](../../README.md#pc-asus) · [Română](GALLERY.ro.md) · [Hardware](README.md) · [Repairs](REPAIRS.md) · [Evidence](EVIDENCE.json) · [Upgrade report](UPGRADE.md)

Photos 01–06 show the USB installation on 26 December. Screenshots 07–11 show the 27.3 desktop on 28 December. Photos 12–15 document the upgrade and the first boot with a working display. Screenshots 16–19 show the system after the repair. Both operations required manual steps.

[Installation](#asus-01) · [Desktop](#asus-07) · [Graphics and hardware](#asus-11) · [Upgrade 27.3 → 27.3.1](#asus-12) · [Desktop 27.3.1](#asus-16) · [Xcode](#asus-17) · [Camera](#asus-18) · [AirDrop](#asus-19)

## 26 December 2026 · Installation from USB

<a name="asus-01"></a>

**01** · The macOS Golden Gate installer on the ASUS P8Z77-V.

<a href="../images/p8z77-v/01-Golden-Gate-installer.jpg"><img src="../images/p8z77-v/01-Golden-Gate-installer.jpg" width="1000" alt="The macOS Golden Gate installer on the ASUS P8Z77-V." /></a>

<a name="asus-02"></a>

**02** · The installer is running from USB. We selected the 256 GB external SSD as the destination.

<a href="../images/p8z77-v/02-USB-installer-and-target.jpg"><img src="../images/p8z77-v/02-USB-installer-and-target.jpg" width="1000" alt="The installer is running from USB. We selected the 256 GB external SSD as the destination." /></a>

<a name="asus-03"></a>

**03** · The installer reports that it has finished installing macOS 27 on the selected drive.

<a href="../images/p8z77-v/03-Installation-complete.jpg"><img src="../images/p8z77-v/03-Installation-complete.jpg" width="1000" alt="The installer reports that it has finished installing macOS 27 on the selected drive." /></a>

<a name="asus-04"></a>

**04** · After restarting we selected the macOS volume in OpenCore.

<a href="../images/p8z77-v/04-OpenCore-macOS.jpg"><img src="../images/p8z77-v/04-OpenCore-macOS.jpg" width="1000" alt="After restarting we selected the macOS volume in OpenCore." /></a>

<a name="asus-05"></a>

**05** · Setup Assistant displays the welcome screen.

<a href="../images/p8z77-v/05-Setup-Assistant.jpg"><img src="../images/p8z77-v/05-Setup-Assistant.jpg" width="1000" alt="Setup Assistant displays the welcome screen." /></a>

<a name="asus-06"></a>

**06** · First desktop. macOS reports Golden Gate 27.3, a Radeon RX 580 and 16 GB DDR3. OpenCore presents the PC as an iMac Pro.

<a href="../images/p8z77-v/06-Golden-Gate-desktop.jpg"><img src="../images/p8z77-v/06-Golden-Gate-desktop.jpg" width="1000" alt="First desktop. macOS reports Golden Gate 27.3, a Radeon RX 580 and 16 GB DDR3. OpenCore presents the PC as an iMac Pro." /></a>

## 28 December 2026 · Desktop after repairs

<a name="asus-07"></a>

**07** · Golden Gate 27.3 and the Weather app on the desktop.

<a href="../images/p8z77-v/ASUS-01-Golden-Gate.webp"><img src="../images/p8z77-v/ASUS-01-Golden-Gate.webp" width="1000" alt="Golden Gate 27.3 and the Weather app on the desktop." /></a>

<a name="asus-08"></a>

**08** · The Weather wind map and the Wi-Fi and Bluetooth controls.

<a href="../images/p8z77-v/ASUS-02-Wi-Fi.webp"><img src="../images/p8z77-v/ASUS-02-Wi-Fi.webp" width="1000" alt="The Weather wind map and the Wi-Fi and Bluetooth controls." /></a>

<a name="asus-09"></a>

**09** · Xcode shows a Swift project and a successful build.

<a href="../images/p8z77-v/ASUS-03-Xcode.webp"><img src="../images/p8z77-v/ASUS-03-Xcode.webp" width="1000" alt="Xcode shows a Swift project and a successful build." /></a>

<a name="asus-10"></a>

**10** · Safari and Chrome display two YouTube pages side by side.

<a href="../images/p8z77-v/ASUS-04-Safari-Chrome.webp"><img src="../images/p8z77-v/ASUS-04-Safari-Chrome.webp" width="1000" alt="Safari and Chrome display two YouTube pages side by side." /></a>

<a name="asus-11"></a>

**11** · Core i7-3770K, 16 GB RAM and macOS 27.3 (26C62). The system reports an 8 GB Radeon RX 580, Metal 2 and 1920 × 1080 at 144 Hz.

<a href="../images/p8z77-v/ASUS-05-Hardware.webp"><img src="../images/p8z77-v/ASUS-05-Hardware.webp" width="1000" alt="Core i7-3770K, 16 GB RAM and macOS 27.3 (26C62). The system reports an 8 GB Radeon RX 580, Metal 2 and 1920 × 1080 at 144 Hz." /></a>

## 31 December 2026 – 1 January 2027 · USB upgrade on the same SSD

We selected these four photographs from the test sessions to show the stages of the upgrade. The [report](UPGRADE.md) explains what happened at startup and how we restored the display on 1 January.

<a name="asus-12"></a>

**12** · We chose Upgrade on the 256 GB USB SSD. The confirmation screen lists what will change and what will stay in place.

<a href="../images/p8z77-v/12-Upgrade.jpg"><img src="../images/p8z77-v/12-Upgrade.jpg" width="1000" alt="Choosing Upgrade" /></a>

<a name="asus-13"></a>

**13** · During the upgrade the installer reports progress as it preserves entries on the Data volume.

<a href="../images/p8z77-v/13-Data.jpg"><img src="../images/p8z77-v/13-Data.jpg" width="1000" alt="Keeping the Data volume" /></a>

<a name="asus-14"></a>

**14** · The installer reached step 33 of 33 and recorded the upgrade as complete. The first boot and the display repair came later.

<a href="../images/p8z77-v/14-Finished.jpg"><img src="../images/p8z77-v/14-Finished.jpg" width="1000" alt="33 of 33 · Complete" /></a>

<a name="asus-15"></a>

**15** · After restart, macOS displayed “Software Update Complete” in Romanian. This screen identifies macOS 27 Golden Gate.

<a href="../images/p8z77-v/15-macOS-Confirmation.jpg"><img src="../images/p8z77-v/15-macOS-Confirmation.jpg" width="1000" alt="macOS confirmation" /></a>

## 1 January 2027 · Desktop after the upgrade and repair

<a name="asus-16"></a>

**16** · On the same ASUS, Terminal shows macOS 27.3.1 (26C91). System Information reports an 8 GB Radeon RX 580, Metal 2 and 1920 × 1080 at 144 Hz. The PC has a Core i7-3770K and 16 GB of DDR3 memory. OpenCore presents it as an iMac Pro. [Compare with 27.3](#asus-11)

<a href="../images/p8z77-v/16-Desktop-26C91.png"><img src="../images/p8z77-v/16-Desktop-26C91.png" width="1000" alt="ASUS P8Z77-V · Golden Gate 27.3.1 (26C91) · RX 580 · 144 Hz" /></a>

<a name="asus-17"></a>

**17** · The MyTool history shows a run on 27 December 2026 and a successful build at 16:06 on 1 January 2027. Xcode finished in 17.5 seconds and reported no issues. [Xcode on 27.3](#asus-09)

<a href="../images/p8z77-v/17-Xcode.png"><img src="../images/p8z77-v/17-Xcode.png" width="752" alt="Xcode · Successful build in 17.5 s" /></a>

<a name="asus-18"></a>

**18** · Weather shows the forecast for Los Angeles. Photo Booth displays a live camera image. We masked the person’s face. A FaceTime call still needs testing.

<a href="../images/p8z77-v/18-Weather-Photo-Booth.png"><img src="../images/p8z77-v/18-Weather-Photo-Booth.png" width="1000" alt="Weather and Photo Booth" /></a>

<a name="asus-19"></a>

**19** · AirDrop shows “Trimis” (Sent) on the ASUS. This documents an outgoing transfer. Receiving on this PC still needs a separate test.

<a href="../images/p8z77-v/19-AirDrop.png"><img src="../images/p8z77-v/19-AirDrop.png" width="360" alt="AirDrop · Sent" /></a>

We cropped and resized photos 12–15 for the web. We masked the drive identifier in photo 12. We removed metadata from screenshots 16–19 and used only crops and opaque masks, leaving the other pixels unchanged.

[Photos on InsanelyMac](https://www.insanelymac.com/forum/topic/363611-from-usb-to-the-desktop-%E2%80%94-my-first-old-school-installation-of-macos-golden-gate-273-on-an-intel-pc/?do=findComment&comment=2858321) · [Screenshots on InsanelyMac](https://www.insanelymac.com/forum/topic/363611-from-usb-to-the-desktop-%E2%80%94-my-first-old-school-installation-of-macos-golden-gate-273-on-an-intel-pc/?do=findComment&comment=2858436) · [Back to ASUS](../../README.md#pc-asus)

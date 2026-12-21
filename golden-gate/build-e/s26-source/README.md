# MacBookPro9,1 · Golden Gate Build E · S26

[English / Română](README.ro.md) · [GitHub](../../../README.md#mbp) · [JSON](EVIDENCE.json)

On 21 December 2026 the owner accepted S26 and closed the investigation on the 15-inch Mid 2012 MacBook Pro. This Mac has a Core i7-3615QM, Intel HD 4000, NVIDIA GeForce GT 650M and GMUX. The internal SATA installation came from the development system moved from USB.

**Scope.** The reported physical checks cover one computer. AMFI remained disabled system-wide, SIP was reduced and Authenticated Root was disabled. Clean installation, update and physical recovery require separate tests. The [USB installer](../../installer/e2-source/STATUS.md) has its own qualification.

## What changed after S24

S25 restored Apple’s Spotlight and video call services. On 20 December, Cryptex S5 took over three compatibility changes. CoreWiFi returned to its original Build E version. All four services under review were reported with Apple signatures. These checks do not certify every file in macOS.

In S26, L18 translates only selector arguments at the Objective-C boundary and separates the two VoiceOver Utility caches. logd_reporter passed six test modes. The owner confirmed FaceTime and VoiceOver Utility.

| Reported check | Passed | Failed | Unverified |
|---|---:|---:|---:|
| S25 | 24 | 0 | 0 |
| Cryptex S5 · 20.12 | 26 | 0 | 0 |
| S26 · post-boot | 42 | 0 | 0 |
| S26 · closure | 41 | 0 | 0 |

The test sets overlap. Read each on its own. [Evidence](EVIDENCE.json) separates reported results from source checks. Raw physical logs remain private. The [history](HISTORY.md) preserves the 86 earlier cards, observations 086 and 087, unsuccessful attempts and accepted limits.

## Versions and provenance

Of the 69 interventions, 55 belong to HAO, 11 to Cryptex and 3 to Data. Two Metal archive guards serve distinct consumers. The 69 records have 68 identifiers. A record is not an independent installation step.

[lythka / hao-runtime](https://github.com/lythka/hao-runtime/tree/e0422273b6c78d35b065c903c2342cb3205b5286) · [OCLP · 3.0.0](https://github.com/dortania/OpenCore-Legacy-Patcher/blob/b36abba19ce8494ae0e3e036df23b960ed61e56c/opencore_legacy_patcher/constants.py) · [PatcherSupportPkg 2.0.9](https://github.com/dortania/PatcherSupportPkg/releases/tag/2.0.9) · [HAO MIT](../r3-source/export/LICENSES/hao-runtime-e0422273.LICENSE) · [NOTICE](../../../NOTICE.md)

OCLP and PSP versions correspond to the reported Build E source revision. EFI remains owner-controlled. StefanAlMare led the project and physical testing. Claude supported the MBP9,1 implementation. ChatGPT supported the source review and documentation. Third-party notices and licences remain in force.

## 15-inch MacBook Pro (2012) · Investigation complete

**MacBookPro9,1 · macOS Golden 27.2.1 (26B131) · HAO L18 (e0422273) · OCLP 3.0.0 (b36abba) · PSP 2.0.9**

### 69 active patches

[Full history](HISTORY.md) · [Build and verify](BUILD.md) · [Sources and evidence](PATCHES.md)

<details>
<summary><strong>01–24 · Launching Xcode tools → Metal feature translation</strong></summary>

<table>
<tr>
<td width="50%" valign="top"><strong><a href="PATCHES.md#p01">Launching Xcode tools</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Lets xcrun start Xcode tools on Intel.</td>
<td width="50%" valign="top"><strong><a href="PATCHES.md#p02">Library versions</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Reports the versions of libraries loaded by dyld to apps that request them.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="PATCHES.md#p03">DYLD environment variables</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Applies the native build tools’ DYLD rules to translated processes.</td>
<td width="50%" valign="top"><strong><a href="PATCHES.md#p04">Share menu</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Corrects the argument order so the shortcut menu can display sharing options.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="PATCHES.md#p05">Missing optional classes</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Returns a null value for classes missing on Intel so background downloads can continue.</td>
<td width="50%" valign="top"><strong><a href="PATCHES.md#p06">Starting ARM programs</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Routes ARM launch requests through HAO for tools such as Python and system diagnostics.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="PATCHES.md#p07">Camera in FaceTime and Photo Booth</a></strong><br/><sub>HAO · Metal ingress</sub><br/><br/>Protects WindowServer when the camera starts so the display stays active.</td>
<td width="50%" valign="top"><strong><a href="PATCHES.md#p08">Metal archives for other GPUs</a></strong><br/><sub>Cryptex · Metal adapter in the dyld cache</sub><br/><br/>Lets Dock and Safari reject an archive built for another GPU without quitting.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="PATCHES.md#p09">Control Center</a></strong><br/><sub>HAO · definitions on the Data volume</sub><br/><br/>Provides the interface descriptions for sliders and function keys.</td>
<td width="50%" valign="top"><strong><a href="PATCHES.md#p10">Opening Weather</a></strong><br/><sub>HAO · definitions on the Data volume</sub><br/><br/>Describes the WeatherKit data layout the app needs at launch.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="PATCHES.md#p11">Interface direction</a></strong><br/><sub>HAO · definitions on the Data volume</sub><br/><br/>Corrects reversed sliders and misplaced menu bar icons.</td>
<td width="50%" valign="top"><strong><a href="PATCHES.md#p12">Swift asynchronous results</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Converts generic results used by AirDrop and the sharing service.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="PATCHES.md#p13">Empty Swift errors</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Preserves a null error value across ARM and Intel calls made by AirDrop.</td>
<td width="50%" valign="top"><strong><a href="PATCHES.md#p14">Dock interface definitions</a></strong><br/><sub>HAO · definitions on the Data volume</sub><br/><br/>Connects Dock and SkyLight to the interface definitions prepared for this macOS build.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="PATCHES.md#p15">Metal calls from translated apps</a></strong><br/><sub>HAO · Metal ingress</sub><br/><br/>Adapts graphics requests for the Intel HD 4000 and NVIDIA GT 650M drivers.</td>
<td width="50%" valign="top"><strong><a href="PATCHES.md#p16">Weather animations</a></strong><br/><sub>HAO · K1 graphics module</sub><br/><br/>Prepares textures and weather effects for the MacBook’s two GPUs.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="PATCHES.md#p17">Texture creation</a></strong><br/><sub>HAO · K1 graphics module</sub><br/><br/>Converts unsupported texture requests into a form the older drivers can create.</td>
<td width="50%" valign="top"><strong><a href="PATCHES.md#p18">OpenGL and OpenCL drivers</a></strong><br/><sub>Cryptex · Metal adapter in the dyld cache</sub><br/><br/>Prevents calls to the graphics driver’s cleanup routines after the driver has been unloaded.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="PATCHES.md#p19">Depth and stencil buffers</a></strong><br/><sub>HAO · K1 graphics module</sub><br/><br/>Combines two rendering formats so the GPU can draw the Weather map.</td>
<td width="50%" valign="top"><strong><a href="PATCHES.md#p20">CPU access to textures</a></strong><br/><sub>HAO · K1 graphics module</sub><br/><br/>Uses the GPU for transfers when the CPU cannot read or write a texture directly.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="PATCHES.md#p21">Spotlight search</a></strong><br/><sub>Cryptex S5 · dyld cache</sub><br/><br/>Handles a missing Objective-C value on Intel so the search service can keep running.</td>
<td width="50%" valign="top"><strong><a href="PATCHES.md#p22">Graphics memory synchronization</a></strong><br/><sub>HAO · K1 and Metal ingress</sub><br/><br/>Keeps the CPU and discrete GPU copies of graphics data in sync.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="PATCHES.md#p23">NVIDIA acceleration in translated apps</a></strong><br/><sub>HAO · identity and K1</sub><br/><br/>Lets processes running through HAO use Metal on the GT 650M.</td>
<td width="50%" valign="top"><strong><a href="PATCHES.md#p24">Metal feature translation</a></strong><br/><sub>HAO · Metal lowerer</sub><br/><br/>Converts newer Metal operations into instructions the older drivers understand.</td>
</tr>
</table>

</details>

<details>
<summary><strong>25–48 · ARM-only Xcode apps → ASTC textures</strong></summary>

<table>
<tr>
<td width="50%" valign="top"><strong><a href="PATCHES.md#p25">ARM-only Xcode apps</a></strong><br/><sub>Data · Xcode apps</sub><br/><br/>Adds an Intel launch component so Finder can open the affected apps.</td>
<td width="50%" valign="top"><strong><a href="PATCHES.md#p26">FAT32 and exFAT mounting</a></strong><br/><sub>Data · mount settings</sub><br/><br/>Selects the compatible system driver for FAT and exFAT drives and partitions.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="PATCHES.md#p27">NTFS and BOOTCAMP volumes</a></strong><br/><sub>Data · NTFS service and ntfs-3g</sub><br/><br/>Uses ntfs-3g and keeps a volume read-only when Windows has cached pending changes.</td>
<td width="50%" valign="top"><strong><a href="PATCHES.md#p28">Metal in native Intel apps</a></strong><br/><sub>Cryptex · Metal adapter in the dyld cache</sub><br/><br/>Exposes the functions Safari and other Intel apps use to find the GPUs.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="PATCHES.md#p29">NVIDIA in native processes</a></strong><br/><sub>Cryptex · Metal adapter in the dyld cache</sub><br/><br/>Lets Safari and login services use the GT 650M directly.</td>
<td width="50%" valign="top"><strong><a href="PATCHES.md#p30">Optional import logging</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Suppresses repetitive messages for symbols that are optional by design.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="PATCHES.md#p31">C++ strings and vectors</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Converts strings and vectors when ARM apps call Intel libraries.</td>
<td width="50%" valign="top"><strong><a href="PATCHES.md#p32">C++ type identity</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Lets exceptions and dynamic casts recognize a shared type across libraries.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="PATCHES.md#p33">Swift data layouts</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Corrects how Swift types are initialized to prevent startup hangs.</td>
<td width="50%" valign="top"><strong><a href="PATCHES.md#p34">3D model previews</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Keeps OpenUSD components together under HAO. Some USDZ files remain unsupported.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="PATCHES.md#p35">Reading Objective-C classes</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Uses the runtime’s address mask to locate class data correctly.</td>
<td width="50%" valign="top"><strong><a href="PATCHES.md#p36">Library load notifications</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Sends one notification for each ARM library tracked through dyld.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="PATCHES.md#p37">Objective-C class order</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Prepares classes in each group of libraries in the order macOS expects.</td>
<td width="50%" valign="top"><strong><a href="PATCHES.md#p38">Thread-local variables</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Initializes each thread’s local data for ARM system libraries.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="PATCHES.md#p39">Dynamic library placement</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Places libraries requested by ARM code where dyld expects them.</td>
<td width="50%" valign="top"><strong><a href="PATCHES.md#p40">Symbol lookup</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Searches dependent libraries in the order used by dyld.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="PATCHES.md#p41">Reading ARM instructions</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Recognizes pointer authentication instructions while processing cached selectors.</td>
<td width="50%" valign="top"><strong><a href="PATCHES.md#p42">Objective-C selectors across ARM and Intel</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Translates only selector arguments, preserving the numeric values used by logd_reporter.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="PATCHES.md#p43">Objective-C methods without type information</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Inherits the existing method’s types when an app omits a type description.</td>
<td width="50%" valign="top"><strong><a href="PATCHES.md#p44">Metal compiler errors</a></strong><br/><sub>Cryptex · Metal adapter in the dyld cache</sub><br/><br/>Returns a compilation error so the calling app can keep running.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="PATCHES.md#p45">System services for the graphics adapter</a></strong><br/><sub>Cryptex · Metal adapter in the dyld cache</sub><br/><br/>Uses the threads and data initialized by the process that loaded the graphics adapter.</td>
<td width="50%" valign="top"><strong><a href="PATCHES.md#p46">Metal adapter messages</a></strong><br/><sub>Cryptex · Metal adapter in the dyld cache</sub><br/><br/>Sends diagnostics to the log and keeps Terminal output clear.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="PATCHES.md#p47">Texture views</a></strong><br/><sub>HAO · K1 graphics module</sub><br/><br/>Adapts the five-argument texture view operation for older GPUs.</td>
<td width="50%" valign="top"><strong><a href="PATCHES.md#p48">ASTC textures</a></strong><br/><sub>HAO · K1 graphics module</sub><br/><br/>Decodes ASTC textures for GPUs that lack native support.</td>
</tr>
</table>

</details>

<details>
<summary><strong>49–69 · Finder menus → Wi-Fi compatibility</strong></summary>

<table>
<tr>
<td width="50%" valign="top"><strong><a href="PATCHES.md#p49">Finder menus</a></strong><br/><sub>HAO · K1 graphics module</sub><br/><br/>Closes an orphaned menu so Finder can accept input again.</td>
<td width="50%" valign="top"><strong><a href="PATCHES.md#p50">NVIDIA texture coordinates</a></strong><br/><sub>HAO · K1 graphics module</sub><br/><br/>Adapts shaders that use 16-bit coordinates for the GT 650M.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="PATCHES.md#p51">Stack arguments</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Transfers arguments that do not fit in CPU registers between ARM and Intel.</td>
<td width="50%" valign="top"><strong><a href="PATCHES.md#p52">Main thread stack</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Preserves the stack for tools such as log stream that keep running after the main function returns.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="PATCHES.md#p53">User session services</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Lets system processes locate the signed-in user’s AirDrop and Rapport services.</td>
<td width="50%" valign="top"><strong><a href="PATCHES.md#p54">Swift distributed actors</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Makes Swift functions available for device pairing and AirDrop transfers.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="PATCHES.md#p55">FaceTime video negotiation</a></strong><br/><sub>Cryptex S5 · AVConference in the dyld cache</sub><br/><br/>Lets a call proceed when the Mac cannot decode one of the proposed video streams.</td>
<td width="50%" valign="top"><strong><a href="PATCHES.md#p56">Weather visual effects</a></strong><br/><sub>Cryptex · Metal adapter in the dyld cache</sub><br/><br/>Adapts effects that use shader amplification for the Intel HD 4000 and GT 650M.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="PATCHES.md#p57">Precompiled code checks</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Checks an AOT code block on first execution, avoiding repeated checks when copying it.</td>
<td width="50%" valign="top"><strong><a href="PATCHES.md#p58">Memory for translated code</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Limits memory reserved for translated code in processes with tight memory budgets.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="PATCHES.md#p59">Protected exception handling</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Routes exceptions to the native handlers expected by protected processes.</td>
<td width="50%" valign="top"><strong><a href="PATCHES.md#p60">Precompiled code index</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Stores the index in the AOT file so startup can reuse it.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="PATCHES.md#p61">OpenUSD memory use</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Releases temporary tables when the 3D library finishes using them.</td>
<td width="50%" valign="top"><strong><a href="PATCHES.md#p62">Separate caches for each app</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Gives each copy of VoiceOver Utility its own AOT files even when their identifiers match.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="PATCHES.md#p63">Loading an AOT cache</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Uses the actual memory cost to decide whether a cache can be loaded.</td>
<td width="50%" valign="top"><strong><a href="PATCHES.md#p64">Unlocking with Apple Watch</a></strong><br/><sub>HAO · libhao_identity</sub><br/><br/>Adapts AppleKeyStore calls used to unlock the Mac from the watch.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="PATCHES.md#p65">App name and location</a></strong><br/><sub>HAO · libhao_identity</sub><br/><br/>Lets apps launched through HAO find their own name and location in CoreFoundation.</td>
<td width="50%" valign="top"><strong><a href="PATCHES.md#p66">Writing code pages</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Completes and checks each page before execution to prevent crashes in the Find My service.</td>
</tr>
<tr>
<td width="50%" valign="top"><strong><a href="PATCHES.md#p67">ARM cache tables</a></strong><br/><sub>HAO · libhao</sub><br/><br/>Reduces the memory each translated process uses for ARM library tables.</td>
<td width="50%" valign="top"><strong><a href="PATCHES.md#p68">Metal archives in the graphics module</a></strong><br/><sub>HAO · K1 graphics module</sub><br/><br/>Lets K1 report an incompatible archive without terminating the process that opened it.</td>
</tr>
<tr>
<td colspan="2" valign="top"><strong><a href="PATCHES.md#p69">Wi-Fi compatibility</a></strong><br/><sub>Cryptex S5 · dyld cache</sub><br/><br/>Handles a missing Intel function used by the network service and Wi-Fi settings.</td>
</tr>
</table>

</details>

<a name="mbp-next"></a>

**Next step** · Once the installer is complete, we will test updating this Mac to the next version of macOS.

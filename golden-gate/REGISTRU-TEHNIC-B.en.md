# Golden B — intervention and evidence ledger

[How to build the sources](BUILD-GUIDE.md) — this stage is a historical reference; a complete build kit is not demonstrated.


[Română — original record](REGISTRU-TEHNIC-B.md) · [A/B history](ISTORIC-A-B.en.md) · [Current checkpoint](build-e/CHECKPOINT-20261208-R4.md)

**MacBookPro9,1 · Golden Gate 27.2.1 (26B131) · 19–20 November 2026.** The A/B history records construction, SSD and three boots. This ledger identifies installed B files, withdrawn experiments and evidence for decisions. Report SHA-256 values identify the original text records, not independent downloads. Screen observations are separately attributed.

Original HAO: **lythka**. Local port and physical tests: **[StefanAlMare](https://github.com/StefanAlMare)**. Implementation assistance: **Codex (OpenAI)**.

## Builder inputs

| Item | Result and scope | SHA-256 (original record) |
|---|---|---|
| B builder | Local commit `2a00ef190a10a2a51e069fbeb3a2f691ba387873` combines 36-operation profile, 10-entry cache list and desktop recipe revision 2. Subsequent SSD operations have separate receipts. | — |
| Hardware profile | ImageIO and CMPhoto override removal at `21fae1f97bd796af44cfa707e916d32781968cff`. Result package SHA-256 | `f3c22a45c1b6350fc743b6d4df4af1b5fadbac3da195ea683eedf9d4692e83a4` |
| Cache and kit | B list SHA-256; verified 36,077-entry kit manifest SHA-256, respectively: | `6d0c221c778b41048bcf9caceb9aaa0929fa48421404c4b2d391c99468b46f4c` · `fb07b7b93fa70396e5ed322d7309a7fb1b5c48f0ef6a8a859bc1b5c46ae41a0a` |
| Runtime and EFI | x86_64 libhao.dylib built from `1547dcb4` SHA-256; raw B EFI partition SHA-256, respectively: | `11760e88422c301f2d99f32581902c4e891e7819110aab0565e65e14f34a1a45` · `42409d2a85dc78786278e685cbca54848304943198dea74833a6df63ce3e62ab` |

## Finder and IconServices

| Item | Result and scope | SHA-256 (original record) |
|---|---|---|
| B account inventory | Of 668 reference-manifest names, 16 corresponded to nonempty files. User index missing. Inventory checked names/existence. | `666bd8b0ca94b7828cc99032dd21ce788752827855a4f96b8859d16ff1775221` |
| Temporary cache import from A | A's 720,896-byte index had 456 resolvable records, yet generation failed. Import to B left 97 Foundation 4097 errors before and after. Reversal verified. | `b12f2fe0fbbc2ed954d8f59c3adbcf2b21bbebbe6d207a3c2a7da560ae9fb7f0` |
| Intel and HAO clients | Same requests reproduced 4097 in native Intel Ruby without libhao and osascript with libhao. Control XPC service correctly answered x86_64 and ARM-through-HAO clients. | `5c2a2eee2914cfdf3d95043341462bb1ff910a8f9f51b5ad1bc6ba315ec475c7` · `1e7271b473ffc767ad946c47d1cac86d447cc7911908c151dab7c0dc34a86ac1` |
| Apple Intel agent Tahoe 25G422 in session | Four Applications requests went from 73 errors each to zero; Finder, System Settings and Activity Monitor requests answered. Existing blocked Finder recovered after relaunch. Probe repeated after reboot with window repair. | `705b6be514163fd14f3398eb976199653b82313f9931a4d1ca01ca46fdf89675` · `e6141edd14d1c20156b60aaebf18aae665e4135e394db088aa5ef5dcb44e3e97` |
| Agent on snapshot | Receipt `hao-20261120-144841` records one write. Operator confirmed responsive Finder after restart and login. | `c35bc125328b64be24fb628d97dbe7460e8c0b0b7a8531e835759dc8acd230ca` |

| File or input | SHA-256 |
|---|---|
| Recovered A index used for comparison | `fe6be8430620640f462def2224a9738b8965be2229dfe05179bad69d22ca68c0` |
| Golden agent with HAO wrapper before replacement | `cf1e92d68dcc75d290ad6ea693d04fc0d7a96d5b4be8d1ded6228751fa55bf82` |
| Native Intel Apple agent, signature verified | `0c34b609f914b0f1e1e263268528e04715ce59d4de34770cba3af1d40d752de8` |
| Desktop input rev 1, agent and 155 B SkyLight unit | `725eac8c823cf3c910d34c4350b56310ed65d7aeca2410c983e3d4873b85c0a6` |
| Desktop input rev 2, agent and cumulative 255 B unit | `59eb5b9895a988a4ac472be21e511d900a47219961f782a09c01e7132447b9fd` |

## Dock, Option and Foundation

| Item | Result and scope | SHA-256 (original record) |
|---|---|---|
| Dock diagnostic | Magnification and hiding configured, verified 48/128 pt preferences. ARM probe reported six false mouse-button pressed readings. One-byte return description reduced errors to zero; withdrawing restored six. | `46d6899efe48d5ab2d662c597cb9eafad036b251fa5a6f6a1f3c6e103fe1bf78` · `742349398396b74b79134e9b4e748dbf7ee3492c5332a107566d0efa54d0ab9c` |
| Dock application | Dry run followed by receipt `hao-20261120-135221` for CGSInputButtonState and SLSInputButtonState unit. Labels, magnification and auto-reveal confirmed after restart. | `105bc4a4d1668b5a6d19be1470e4edf81847f95e3695ede0e07c7c0b968dd339` · `5799c94a8d154f9f7bb8f60529cd20d447b622c240c630561c96a36e7805027d` |
| Window dragging | ARM probe returned six incorrect readings for released Option. Cumulative unit corrected CGSInputModifierKeyState and SLSInputModifierKeyState while keeping both Dock descriptions. Receipt `hao-20261120-141809`; physical normal dragging confirmed after restart. | `29e0f8b4c9a4f47c7f1c9bf4f78ee94a0493e8fc97b0f0fea41b5cee839775d9` |
| Battery diagnostic | Two PowerPreferences crashes at PowerPreferences+0x54e14 with Charts in stack. DateComponents(hour: 0) produced a date on Intel, nil in ARM-through-HAO. | `46d6899efe48d5ab2d662c597cb9eafad036b251fa5a6f6a1f3c6e103fe1bf78` · `af99285d9ac2b0b62beccddca86e56282416ad6925cb2609ac58efc764f61f30` |
| Battery application | Foundation correction for Swift initializer arguments applied on snapshot, receipt `hao-20261120-155230`. Post-restart file, ARM result and 30 s process continuity verified. First history filter failed on UTF-8. | `c0965f6634bfb2cefb110f1298a281c993bad9e804b743aa4c43b73de2583da2` · `60e3c17684afb419bea117f8fde4f2cf3bc0912bc8dc936b71d7f5a7f0ef7b56` |

| Installed HAO unit | SHA-256 |
|---|---|
| Dock SkyLight, 155 B | `a0bb9d28b8c3b030cbebd2b995d4470269e7c3955ff208b2f7fc5a1ded520a1f` |
| Dock and Option SkyLight, 255 B | `cd2a77b0e61af60abd4c23e860809aad0af4837dc81886a600831379c2546b3f` |
| Foundation Calendar, 408 B | `1a1220644804cd8b9ea448d9a55421dcd3742b8542862fc54c48d2c11541d48d` |

## Battery graphs, icons and Control Center

| Item | Result and scope | SHA-256 (original record) |
|---|---|---|
| Battery history | Corrected filter read 96 level intervals and 24 active-display intervals. Four warnings concerned response keys without corresponding request configuration. | `68cc27ffc9a5aceebfb4434ce6a8e87b7630854a2f6b57c519ab3d9e7240924d` |
| PowerLog | 24 h: 31 valid 95–100% levels, ten 300–3,600 s durations. Ten days: two positive active-display durations and zero positive consumption values. | `83873cd2c0c377de1bb5574874d8d65e6e2a6d3e4f02fc5481b409295f58ccee` |
| Live menu-bar reading | Both displays GT650M; Wi-Fi and Bluetooth menus opened. During 25 s filter found no relevant graphics/compiler-service messages; earlier captures contained graphics errors. | `5e589929d4bf67affd12bd7b03d3f3a6d73ff03c251950a4c30d005260108e6b` · `2c05f076a60bb4e4a696d617a737763fd3958f21014bbfe44723c214cb84a4c5` |
| AppKit symbols | Native Intel and HAO processes produced identical Wi-Fi/Bluetooth/speaker masks. Temporary AppKit item showed four phases, including black Wi-Fi on white. Native speaker visible; Wi-Fi/Bluetooth click areas empty. Making bar opaque did not restore glyphs. | `6931375e10908958edd76da442e713caea4f8239b3b5f15d7ab6e2622a3fcc08` · `8a6b4bcb306e289c575a4c080400f2cc1e5e19d070608780befb77f83ea79d53` |
| Control Center button | Two reports confirm SIGSEGV at swift_setAtWritableKeyPath + 28. ControlCenter relaunched while PowerPreferences and WindowServer continued. None of each stack's 495 frames contained the return address targeted by upstream 256dd30; effect on this Mac unproven. | `46bae5ca8e286e928bbcbd8ef48d581ef1366301861c3c7c29e999b34f5fe719` · `9b5e3d642ae950daa3aacf568f31c0f4df00c86590d83b21ac02a993bf6a6c1a` |

Operator photos add two observations not measured by the reports: 24-hour display chart sometimes showed ten bars in two groups and changed when alternating Finder/System Settings, even on Intel HD 4000. Menu battery symbol was pale and incomplete although pane said fully charged. Foundation correction remains validated for opening the extension.

## NTFS and exFAT on 20 November

| Item | Result and scope | SHA-256 (original record) |
|---|---|---|
| Initial request for both volumes | Probe timed out after identifying NTFS; later inventory found both unmounted. | `64b455404e0717e67acafa256c9c9736673dc1fd8b499c74bd59612c9904837e` · `82251974b7b1210f310eb017e896b70fc951ba7d8357b1b6e2fd035807c69273` |
| Components before retry | NTFS UserFS identified; exFAT UserFS, declared kext and executable FSKit extension identified. Both LiveFiles libraries in Intel dyld cache. Each volume had ro,noauto. | `ca1a1e2a9afe20ebe7bfc9405d93984d8ee626bbf5722e9049415644a9d87506` |
| Separate exFAT request | Read-only mount timed out after 75 s. | `9cd46fe3e31fa4fe079471349541597726c6886c0590fcd6291e37018ed21b57` |
| After ro,auto and restart | Reached login; inventory verified both rules and both volumes unmounted. | `aa5014ed53ba809c80d190026a4c4101cfe051e305bd323509b7b3a8b7b6e6ea` |
| Boot log | Rules changed 109 s before boot. Disk Arbitration selected FSKit probing for exFAT; extension launched, recognized resources and completed check. Client configuration message and redacted identifiers do not prove any specific volume mounted. | `fee57b8ef993dcc2b8fd0fcd6f5bcf13b799e10e166206b2e720a25a502d6e25` |

At B, actual file reads on both formats, native Wi-Fi/Bluetooth and Weather icons, running indicators in Dock, battery charts and Thunderbolt HDMI unplug remained open. Direct Mini DisplayPort–HDMI worked on reconnect. Operator observed Find My transparency artifacts with displays on NVIDIA. These are historical findings; consult the current checkpoint for later repairs.

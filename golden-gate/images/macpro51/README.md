# Mac Pro 5,1 · 5 screenshots

[Home](../../../README.md#mp51) · [Mac Pro 5,1](../../mac-pro-5-1-w5100/README.md) · [USB installation](../../mac-pro-5-1-w5100/INSTALL.md) · [Română](README.ro.md)

**30 December 2026 · macOS Golden Gate 27.3 (26C62)**

This is the first genuine Mac and the second computer on which we installed Golden Gate using the project’s USB drive. The installation required manual steps in Recovery. These screenshots show the installed system.

Select any image to open the full-resolution PNG. Personal details have been masked. The visible pixels have been preserved without resizing.

## 01 · Mac Pro · Golden Gate 27.3

System Settings shows two six-core Xeon processors, 16 GB of DDR3 memory at 1333 MHz and a graphics card with 4 GB of video memory. The system runs on a 121 GB internal Apple SSD.

[![Mac Pro · Golden Gate 27.3](01-MacPro51-Golden-Gate.png)](01-MacPro51-Golden-Gate.png)

## 02 · Two Xeon processors without AVX

Terminal identifies the `MacPro5,1`, build `26C62` and two Intel Xeon E5645 processors at 2.40 GHz. Together they provide 12 physical cores and 24 threads. AVX is absent from the reported CPU features.

[![Two Xeon processors without AVX](02-MacPro51-Xeon.png)](02-MacPro51-Xeon.png)

## 03 · FirePro W5100 · Metal

System Information reports Metal support, 4 GB of video memory and a display running at 1920 × 1080 and 144 Hz. OpenCore presents this card as `1002:665c`. Its physical ID is `1002:6649`.

[![FirePro W5100 · Metal](03-MacPro51-FirePro-Metal.png)](03-MacPro51-FirePro-Metal.png)

## 04 · Weather · 144 Hz

Weather displays the wind map alongside the display settings for 1080p at 144 Hz. [Repair MP-3](../../mac-pro-5-1-w5100/REPAIRS.md) explains how the map textures are displayed.

[![Weather · 144 Hz](04-MacPro51-Weather-144Hz.png)](04-MacPro51-Weather-144Hz.png)

## 05 · Xcode 27.2 · Swift project

Xcode 27.2 (27B52) is selected for Command Line Tools. The owner reports a successful build and a separate debugging issue. The screenshot is cropped above the console. The [post-restart `swift test` result](../../mac-pro-5-1-w5100/EVIDENCE.json) is documented separately.

[![Xcode 27.2 · Swift project](05-MacPro51-Xcode.png)](05-MacPro51-Xcode.png)

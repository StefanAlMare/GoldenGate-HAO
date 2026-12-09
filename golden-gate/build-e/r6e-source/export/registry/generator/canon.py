# -*- coding: utf-8 -*-
# Corespondențe cu registrul canonic ChatGPT/GitHub (StefanAlMare/GoldenGate-HAO @ f8f10ab6,
# golden-gate/governance/ISSUES.json: 59 intrări; golden-gate/patch-registry/PATCHES.json: 23 familii).
# Regula (handover R3 §8): ID-urile locale rămân locale; NU se creează ID-uri canonice noi aici; numărătorile nu se adună.
CANON_SRC = "github.com/StefanAlMare/GoldenGate-HAO@f8f10ab640b20120825ba9dcad5addd2b947cc1f"
ISSUE_MAP = {
 "GG-ISS-001": "GG-ISSUE-35A (+35)", "GG-ISS-002": "GG-ISSUE-43A (+43)", "GG-ISS-003": "GG-ISSUE-25",
 "GG-ISS-004": "GG-ISSUE-24", "GG-ISS-005": "GG-ISSUE-22A", "GG-ISS-006": "GG-ISSUE-26",
 "GG-ISS-007": "GG-ISSUE-27", "GG-ISS-008": "GG-ISSUE-28", "GG-ISS-009": "GG-ISSUE-36A",
 "GG-ISS-010": "GG-ISSUE-36B", "GG-ISS-011": "GG-ISSUE-35", "GG-ISS-012": "GG-ISSUE-25A",
 "GG-ISS-013": "GG-ISSUE-11", "GG-ISS-014": "GG-ISSUE-23", "GG-ISS-015": "GG-ISSUE-07",
 "GG-ISS-016": "GG-ISSUE-14A (+14)", "GG-ISS-017": "GG-ISSUE-16A (+16)", "GG-ISS-018": "GG-ISSUE-21",
 "GG-ISS-019": "GG-ISSUE-35", "GG-ISS-020": "GG-ISSUE-36", "GG-ISS-021": "— (fără ID propriu; legat de GG-ISSUE-20)",
 "GG-ISS-022": "GG-ISSUE-07A / GG-ISSUE-08 (de confirmat)", "GG-ISS-023": "GG-ISSUE-02A",
 "GG-ISS-024": "GG-ISSUE-44", "GG-ISS-025": "GG-ISSUE-45", "GG-ISS-026": "GG-ISSUE-46",
 "GG-ISS-027": "— (fără corespondent canonic încă)", "GG-ISS-035": "GG-ISSUE-17",
}
ISSUE_MAP["GG-ISS-037"] = "GG-ISSUE-34"   # FAT/exFAT/NTFS (GG-FSKIT-DA-RECONCILE-R2, 07.12)
ISSUE_MAP["GG-ISS-037B"] = "GG-ISSUE-34 (subproblema EFI)"
RECIPE_MAP = {
 "GG-CORE-HAO-RUNTIME-BASE": "— (bază upstream f3abab48, nu e familie)",
 "GG-CORE-XCRUN-MAIN": "GG-PATCH-CORE-XCRUN-001",
 "GG-CORE-DYLD-IMAGE-VERSIONS": "GG-PATCH-CORE-DYLD-001",
 "GG-CORE-ROUTED-DYLD": "GG-PATCH-CORE-REEXEC-001",
 "GG-CORE-IF-SWIFTUI-CC": "GG-PATCH-SWIFT-INTERFACE-001",
 "GG-CORE-IF-WEATHERKIT-STACKPACK": "GG-PATCH-SWIFT-STACKPACK-001",
 "GG-CORE-IF-MENUBARAGENT": "GG-PATCH-SWIFT-OSD-001",
 "GG-CORE-IF-XCODEBUILD": "GG-PATCH-SWIFT-XCODE-001",
 "GG-I01-HAO-DEFINITIONS": "GG-PATCH-SWIFT-CALENDAR-001 + GG-PATCH-UI-INPUT-001 + GG-PATCH-UI-INPUT-002 (toate RECONCILE_REQUIRED)",
 "GG-LEGACY-METAL-ARCHIVE-GUARD": "GG-PATCH-GFX-ARCHIVE-001",
 "GG-METAL-ABI-INGRESS": "GG-PATCH-GFX-ABI-001",
 "GG-LEGACY-METAL-WEATHER": "GG-PATCH-GFX-COLORRAMPS-001 + GG-PATCH-GFX-ASTC-001",
 "GG-KEPLER-ACTIVATION": "GG-PATCH-GPU-KEPLER-FB-001",
 "GG-KEPLER-FRAMEBUFFER": "GG-PATCH-GPU-KEPLER-FB-001",
 "GG-GFX-FB-LOWERER": "GG-PATCH-GPU-IVY-FB-001 (canonic: Intel; local: încărcat de K1 — de reconciliat)",
 "GG-WS-CA-DISPLAY-GUARD": "GG-PATCH-GFX-WSG-001",
 "GG-TOOLCHAIN-DATA": "— (auxiliary_adaptation: Xcode launcher and toolchain projection on Data)",
 "GG-CORE-AGGSPI-ORDER": "GG-PATCH-CORE-AGGSPI-001",
}
# familii canonice fără rețetă locală proprie
CANON_ONLY = [
 ("GG-PATCH-UI-BOOL-001","ABI Boolean îngust IconServices","RECONCILE_REQUIRED","Local: GG-ICON-XPC-R4 (istoric, Data); nu e în /usr/lib/hao pe 90FEAB55. De verificat dacă definiția e încă admisă."),
 ("GG-PATCH-NET-COREWIFI-001","Candidat CoreWiFi","RECONCILE_REQUIRED","Local: Build E #2 (carrier CoreWiFi în userspace) / #3 (omis); HAOWiFiBridge dezactivat. Fără rețetă activă în HAO."),
 ("GG-PATCH-GFX-AIR-MINIMAP-001","Experiment AIR / mini-hartă","HISTORICAL_REFERENCE","Local: „variantele Miniatura C” în §5 (abandonat; cauza reală ASTC 212)."),
 ("GG-PATCH-CORE-EXECIDENT-001","Identitate executabil rutat","STUDY","Local: GG-ISS-010 (limitare documentată, fără rețetă)."),
 ("GG-PATCH-UI-CPS-001","ABI egalitate procese Dock (_CPSEqualProcess)","STUDY","Local: GG-ISS-013 (studiu Dock, fără rețetă)."),
 ("GG-PATCH-CORE-AGGSPI-001","Ordine semnături native generate (aggspi)","STUDY","Local: GG-ISS-026, propus GG-CORE-AGGSPI-ORDER r1 (fără rețetă încă)."),
]
PROFILE_CANON = {"id_canonic": "GG-APPLE-MBP91", "fisier_canonic": "golden-gate/hardware-profiles/apple/MacBookPro9,1.json",
 "module_canon": {"gpu-intel-hd4000": "graphics.intel.ivy_bridge (GG-PATCH-GPU-IVY-FB-001)",
   "gpu-nvidia-kepler": "graphics.nvidia.kepler (GG-PATCH-GPU-KEPLER-FB-001)",
   "gfx-legacy-metal": "graphics.common (GFX-ABI-001, GFX-ARCHIVE-001, COLORRAMPS-001, ASTC-001, WSG-001)",
   "wifi-bcm4331": "wifi.broadcom (NET-COREWIFI-001, RECONCILE_REQUIRED)",
   "gmux": "— (GG-ISSUE-18 PARTIAL, fără familie)"}}

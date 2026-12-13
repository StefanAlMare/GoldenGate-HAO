# -*- coding: utf-8 -*-
# Manifest R1, regenerat 11.12 18:30 pe starea MĂSURATĂ S8 77A5E856 (reconcilierea GG-MBP91-S8-S9-ACTION-R1 §1). Varianta K1g 46BA8228 (10.12) e istoric.
# Sursa: inventarul MĂSURAT al CC484768 (GG-SNAPSHOT-K1g/GG-K1g-inventar-activ-masurat.txt, 10.12 14:47Z, citit de motor de pe discul E)
#        + raportul de aplicare K1g (Snap-K1g--apply-20261210-164938: un singur fișier scris, diferența completă ALTELE 0).
# Manifestul vechi pe 90FEAB55 e păstrat ca istoric în manifest_90FEAB55_istoric.py.
import json, os
from canon import RECIPE_MAP, CANON_SRC
SNAPSHOT = "60BE1E0E-F680-436B-AFED-B491EA9ACEEF"
L6 = "GG-CORE-HAO-RUNTIME-BASE e0422273 + R3 01–05 (XCRUN-MAIN r1, DYLD-IMAGE-VERSIONS r2, ROUTED-DYLD r2, AGGSPI-ORDER r1, UNRESOLVED-DATA r1, SPAWN-ARMPREF r1) + GENRES-BARE r1 (06, NECESAR: GG-L7-Construire 11.12) + STUB-BINDER-QUIET r1 (07) + CXXSTR-VEC (08) + CXX-TYPEINFO (09) + USD-GUEST r4 (10) + SWIFT-LAYOUT-STATE (11) + OBJC-DATA-MASK (12) + DYLD-IMAGE-NOTIFY (13) + OBJC-BATCH-PREPARE (14) + DSC-TLV-TEMPLATE r2 (15) + GUEST-DLOPEN-PLACEMENT r2 (16) + ERRBOX-XI (17) + GUEST-DLSYM-DEPENDENTS (18) + DSC-A64-PAC-DECODE (19) + OBJC-SEL-BOUNDARY (20) + OBJC-IMP-EMPTY-TYPES (21) + STACKWORDS-L1 r1 (26) + MAINSTACK-KEEP r1 (27, necontabilizat) + XPC-USERSESSION r2 (28, necontabilizat) + SWIFT-ACFUNCS r1 (29)"
IF_SRC = "hao-if-497f126 (selecție R34–R36); hash-uri neschimbate din 90FEAB55"
INSTALAT = [
 # cale, marime, sha256, reteta locala, provenienta, introdus in snapshot
 ("/usr/libexec/hao", 9504, "d838eee06c923edbd3324c2569c726928dd29b0d128573a4ceaa3154b1ca5dbb", "GG-CORE-HAO-RUNTIME-BASE", "upstream hao-runtime (lansator neschimbat din Build E)", "Build E"),
 ("/usr/lib/hao/libhao.dylib", 4877152, "752866dd6884ae1005d9a7643127b3ab5053f2de4f7f3a83c35c0197e2e052e7", L6, "L10, UUID 0B960629-8BE2-3460-8C17-19E2DEC3E8D9 = L9 666f6f2a + 29; fără 22/23, 24, 25; GG-L10-Construire 13.12 01:00 (bon L10-Construire-20261213-010011)", "S12 3DA267B4"),
 ("/usr/lib/hao/libhao_identity.dylib", 60928, "68cacc08964f66864432efb15fd21125a5664f84af0cfda10059d49a84e1ea32", "GG-HAO-IDENTITY-ADMIT r5i (revizie de identitate) + GG-CORE-ROUTED-DYLD + GG-KEPLER-ACTIVATION r1 (copia ARCHIVE-GUARD r3 scoasă)", "r5i, UUID BFB081AD (GG-S9-Identitate r2)", "S9 C717523B"),
 ("/usr/lib/hao/libhao_swift_compat.dylib", 33648, "0d40a6c4ad52dc988d44d3c13876ea26d720c47da4574244dc770bf811a0bfb4", "GG-CORE-HAO-RUNTIME-BASE", "upstream (sursă neschimbată)", "Build E"),
 ("/usr/lib/hao/libGGKeplerFramebuffer.dylib", 309312, "a9e66d03e495d7615e69c308544c03ff3bc62c03607486d414b8dec5befa4865", "GG-KEPLER-ACTIVATION r1 + GG-LEGACY-METAL-WEATHER r2 (K1e) + GG-LEGACY-METAL-TEXGUARD r1 + GG-LEGACY-METAL-DSGUARD r3 + GG-LEGACY-METAL-CPUGUARD r2 + GG-LEGACY-METAL-BUFCOH r1 + GG-LEGACY-METAL-ASTC r3 + GG-LEGACY-METAL-TEXVIEW r1 + GG-HAO-MENUGUARD r1 + GG-KEPLER-AIR-I16 r1", "K1n, UUID ACA15A8C (înainte K1m a03a3876 în S9)", "S10 84C69357"),
 ("/usr/lib/hao/libGGAVCGuard.dylib", 42752, "83589c2603617a0f19304c3b629fb83f7db7749d0908dffae23e1be24934d171", "GG-HAO-AVC-GROUPGUARD r2", "UUID 00A9B8D4-A5E2-304A-A3A0-99AA68280700, compatibilitate 1.0.0, sursa 512c2e68 (înainte r1 3ca93b44 în S13)", "S14 60BE1E0E"),
 ("/usr/libexec/avconferenced (binar Apple)", 247664, "0761d37396ec4c447b17e3337e670004d37106f7e100b950ee9cc0368b87bc36", "GG-HAO-AVC-GROUPGUARD (încărcarea prin LC_LOAD_DYLIB doar în felia x86_64)", "original 3c6e0c08 (247728 B); semnătură ad hoc; NU se publică", "S13 0B3BFE8B"),
 ("/usr/lib/hao/aot (958 cache-uri AOT)", 3862394407, "manifest 791127abc2814cab5ba2c95b4efe965ab00f2198b540eb81a7965d1777fc6a12", "— (cache-uri generate, necontabilizate; GG-HAO-AOT-SISTEM r1)", "generația libhao 0b960629; root:wheel 644; copie a celor din Data", "S14 60BE1E0E"),
 ("/usr/lib/hao/libmetal-framebuffer.dylib", 326752, "50d01dadc4be156fc109619c913acb5031f0d39a5e42cb4b90a488e0ddf34c7b", "GG-GFX-FB-LOWERER r1", "„lowerer D”; proveniența exactă a build-ului DESCHISĂ (SRC-01)", "Build E"),
 ("/usr/lib/hao/libGGMetalABIIngress.dylib", 81936, "c79544cf09074d2bfcfc50bd21d9f7d2eaa4f0d7f7f3906e1882703172e6e701", "GG-METAL-ABI-INGRESS + GG-WS-CA-DISPLAY-GUARD r2 + GG-LEGACY-METAL-BUFCOH r1", "ingress R4 (WSG r2 + ws_bufcoh.c)", "0EAC206B (R4)"),
 ("/usr/lib/hao/libGGX86ObjCGap.dylib", 32848, "e047a436ef162c13d9b6a9f1b4e2b08f460b179e4ebf6d7e5e21ed97ed2599fd", "GG-HAO-X86-OBJC-GAP r1", "UUID A6AE09F3; alias /usr/lib/hao/libGGGap.dylib = legătură simbolică", "S4 79F146C4"),
 ("/usr/libexec/symptomsd (binar Apple, felia x86_64 de la hao-embed)", None, "6acdb231595c2061adb3878fd0490faa4681deea1d303dfa90f03c37441f76d0", "GG-HAO-X86-OBJC-GAP r1 (încărcarea prin LC_LOAD_DYLIB doar în felia x86_64)", "original 9be3af59; aprobare = GO S4 (lista R2 B2), nu separată; NU se publică", "S4 79F146C4"),
 ("/usr/lib/hao/stub-identities", 167571, "0381ea87f1109845a9ae3e48be8ae398742a1081f69af99933537e91422c0c3f", "— (artefact generat)", "necontabilizat", "Build E"),
 ("/usr/lib/hao/trusted-cdhashes", 152757, "35c64c465537c73fbd9ec6fdd3b0ed04505531b27fd3a97b842094b8a72b6350", "— (artefact generat)", "necontabilizat", "Build E"),
 ("/usr/lib/hao/install.json", 954, "668d17cd5328cbfeb4d95469c210258cbb8062dd3cc77dc09f8d98293b5fea67", "— (registru de instalare)", "necontabilizat", "Build E"),
 ("/usr/lib/hao/if/0ce597f8a4db3f90a7248147a168bd48", 16423, "62820710be17de9720ac14ae123edd7f6ea1bdc58e1162f62b57e0e2a815819a", "GG-CORE-IF-SWIFTUI-CC r1", IF_SRC, "90FEAB55"),
 ("/usr/lib/hao/if/3825ddec72013b968fe9ab77c58742cf", 77259, "6b44bd768c101bd05d669c2642e434cf8cba620d0bdb4afef36522a07eab63b2", "GG-CORE-IF-SWIFTUI-CC r1", IF_SRC, "90FEAB55"),
 ("/usr/lib/hao/if/49108603ba403392aba48e7815296603", 68099, "5b92e3a3373a3fede98b171e01a7c0a6569bb4a0fb6f0734b43ffe705f0a1875", "GG-CORE-IF-SWIFTUI-CC r1", IF_SRC, "90FEAB55"),
 ("/usr/lib/hao/if/54f671eeb22d3f02930c2cc027116e14", 222119, "c0b2cc8db6845973d4807a830493a96cb7ef3dfde8ce310550ee5bdbe9828e81", "GG-CORE-IF-SWIFTUI-CC r1", IF_SRC, "90FEAB55"),
 ("/usr/lib/hao/if/710e7a8a45ae3a1ead5fbaac223c3dee", 12677, "1761838cc0b3ddf1884f21d4716510fd09902cfd749dc35fee203c5159720b1a", "GG-CORE-IF-SWIFTUI-CC r1", IF_SRC, "90FEAB55"),
 ("/usr/lib/hao/if/a56d71461c963bb99fe47fa8b6a66c69", 1880, "50bad45f0647f19e77ea3d5c95592acc656c3f9a3c98900f1e0ffd4a8df5851d", "GG-CORE-IF-SWIFTUI-CC r1", IF_SRC, "90FEAB55"),
 ("/usr/lib/hao/if/e6ffda98360b399e801cfb42cba208d6", 4799, "1848ef4ed10a402e3328d9d3407d9f3094951f8a35eb84bb1731ff3f4d34d1be", "GG-CORE-IF-SWIFTUI-CC r1", IF_SRC, "90FEAB55"),
 ("/usr/lib/hao/if/swift.thunks", 131520, "de64ffaaa10d1de075bcd8960f3b61c98e0caa7ab4119eb8cabde84d8ae58e76", "GG-CORE-IF-SWIFTUI-CC r1", IF_SRC + " (semnat ad hoc x86_64 + arm64e)", "90FEAB55"),
 ("/usr/lib/hao/if/e87ba82e89d6375fa93b64bde904a68d", 2800, "c1d7ccf983d239d054af26138a8052ea27670717a16af0755b023b5ff0ec9572", "GG-CORE-IF-WEATHERKIT-STACKPACK r1", "GoldenGate-D-WeatherKit.py (Build D)", "90FEAB55"),
 ("/Library/Application Support/hao/definitions/26B131-4.haodefs (Data, activă)", None, "577094c7008fdd429da77a6952b00655cb2acfcb1cbed6c0f14077163e101e36", "GG-I01-HAO-DEFINITIONS r4 + GG-UI-RTL-NARROWRET r1", "GG-ORIENT-R2 / GG-SNAPSHOT-R4", "Data, 0EAC206B (R4)"),
 ("/Library/Application Support/hao/definitions/26B131-3.haodefs (Data, predecesor)", None, "9560842e132c516cab270c17540f289b64e0e36984241c1db9dda0942468b9a7", "— (predecesor păstrat)", "necontabilizat", "Data, 3E52E2F0 (R3)"),
 ("/Library/Application Support/hao/definitions/26B131-2.haodefs (Data, predecesor)", None, "5254c695585fdfd3f78adcc9ba90e94f48e2e50e4cb64e768ac4a97808110ddc", "— (predecesor păstrat)", "necontabilizat", "Data, 90FEAB55"),
 ("/Library/Application Support/hao/definitions/26B131-1.haodefs (Data, predecesor)", None, "b73a054f65a83a6585aa02184fbd989137cf598b533b5e8f78cd9a9e993bc769", "— (predecesor păstrat)", "necontabilizat", "Data, 04.12"),
]
CRYPTEX = [
 ("Preboot/…/cryptex os.dmg (+ os.clone.dmg)", 14772338688, "7cf929cb32590363c9b71cf1b93b07f4dc2f4d4c85e3ec2636389cfd07d002a9", "GG-S3-EXPORTS r2 (unealtă) + adaptorul S4", "GG-S4-Construire; cache x86_64 72C64D87; neatins de S5–S8", "S4 79F146C4"),
 ("adaptorul din cache /usr/lib/hao/libGGMetalABI.dylib (doar în cache-ul Cryptex)", 133712, "6fb542f64670210f50acfe7621fe878200fce26fa86ee6da754cacdb69dc4a92", "GG-LEGACY-METAL-ARCHIVE-GUARD G5-adapter-r1 + GG-LEGACY-GL-TSD-PIN r5 + GG-METAL-COMPILER-GUARD r1c + GG-LIVE-LIBSYSTEM r2 + GG-METAL-ABI-DIAG-QUIET r1 + GG-KEPLER-NATIVE-ADMIT r1 + GG-METAL-ABI-NATIVE-EXPORTS r1 + GG-LEGACY-METAL-AIR-AMPLIFICATION r1", "UUID 4DEF3949-BEF5-3069-9BE1-4CAF83C95737 (GG-S4-Privat); copia de pe rădăcină absentă (S8-Dupa pas 0)", "S4 79F146C4"),
]
DATA_CHITANTE = ["/private/var/db/gg-fskit-f-r1", "/private/var/db/gg-ntfs-guard-r3", "/private/var/db/gg-r3-aot-20261207-153703", "/private/var/db/gg-r4-20261208-004832", "/private/var/db/hao: 958 cache-uri AOT, generația L10 0b960629 (sursa copiei din /usr/lib/hao/aot; generate, necontabilizate; se șterg doar cu GO după acceptarea S14)"]
CANDIDATI = [
 ("/usr/lib/hao/libGGMetalABI.dylib (cache)", "—", "GG-METAL-LOWPOWER-ROUTE r1", "test unitar; neconstruit în cache", "adapter (R6C) — nu în S3"),
 ("/usr/lib/hao/if/ +6", "vezi GG-SNAPSHOT-R2/payload/if.sha256", "GG-CORE-IF-MENUBARAGENT r1 (modul U)", "STAND-BY", "GG-SNAPSHOT-R2/payload/if"),
 ("adaptorul din cache", "—", "GG-ADAPTER-NO-TLV r1", "PROPUS, neconstruit", "—"),
]
def build(out, recipes):
    def canon(r):
        if not r or r.startswith("—"): return "— (necontabilizat)"
        return " + ".join(sorted({RECIPE_MAP.get(x.strip().split(" r")[0].split(" (")[0].strip(), "—") for x in r.split(" + ")}))
    rows=[{"cale":c,"marime_B":m,"sha256":h,"reteta_locala":r,"familie_canonica":canon(r),"provenienta":p,"introdus_in":s} for c,m,h,r,p,s in INSTALAT]
    crx=[{"cale":c,"marime_B":m,"sha256":h,"reteta_locala":r,"familie_canonica":canon(r),"provenienta":p,"introdus_in":s} for c,m,h,r,p,s in CRYPTEX]
    cands=[{"cale":c,"sha256":h,"reteta_locala":r,"dovezi":d,"sursa":s} for c,h,r,d,s in CANDIDATI]
    man={"id":"GG-MANIFEST-MBP91","revizie":"R1 (regenerat 13.12 21:40 pe S14 60BE1E0E = S13 + garda AVC r2 + /usr/lib/hao/aot; S13 = S12 + garda r1 + avconferenced 0761d373; S12 = S11 + libhao L10; S11 = S10 + libhao L9; S10 = S9 + K1n; înainte 11.12 21:15 pe S9 C717523B)","snapshot":SNAPSHOT,
         "snapshot_referinta_rollback":"0B3BFE8B (S13; GG-S14-Instalare --revenire, RTOKEN REDACTED) → 3DA267B4 (S12, referința acceptată; RTOKEN REDACTED) → 41290CA7 (S11; RTOKEN REDACTED) → 84C69357 (S10) → C717523B (S9) → 77A5E856 (S8) → …",
         "sursa":"GG-SNAPSHOT-S14/GG-S14-inventar-activ-masurat.txt (0B3BFE8B, 13.12 16:44Z) + GG-S14-tranzactie.json (garda 3ca93b44 → 83589c26; /usr/lib/hao/aot = 958 fișiere, manifest 791127ab) + GG-S13-tranzactie.json (avconferenced 3c6e0c08 → 0761d373) + GG-S12-tranzactie.json (libhao 666f6f2a → 752866dd) + GG-S14-Dupa pas 0",
         "registru_canonic":CANON_SRC,"instalat_sistem_si_data":rows,"cryptex":crx,"chitante_data":DATA_CHITANTE,"candidati_neinstalati":cands,
         "nota":"Manifest de inventar, nu de instalare. Cryptex-ul e verificat prin SHA-256 la scriere (S3); după aceea doar prin mărime+mtime. EFI nu e citit (al proprietarului)."}
    json.dump(man, open(os.path.join(out,"GG-MANIFEST-MBP91-R1.json"),"w"), ensure_ascii=False, indent=1)
    L=["# GG-MANIFEST-MBP91 R1 · fișierele GG/HAO active pe S14 60BE1E0E (libhao L10, K1n, identitate r5i, garda AVC r2, AOT în sistem), regenerat 13.12.2026 21:40","",
       "Sursa: inventarul măsurat S14 (GG-S14-inventar-activ-masurat.txt, conținutul S13 0B3BFE8B la 13.12 16:44Z) + tranzacțiile S12, S13, S14 (GG-S1x-tranzactie.json) + GG-S14-Dupa pas 0. S14 e instalat, NEACCEPTAT ca întreg (GG-S14-Dupa 44/2/0, cele 2 FAIL = GG-ISS-076); referința acceptată e S12 3DA267B4. Manifest de inventar, nu de instalare. Variantele S9 (11.12), K1g (10.12) și 90FEAB55 (07.12) sunt istoric.","",
       "Rollback: 60BE1E0E → 0B3BFE8B (S13) → 3DA267B4 (S12, referința acceptată) → 41290CA7 (S11) → 84C69357 (S10) → C717523B (S9) → 77A5E856 (S8) → … → BE08ECE5.","",
       "## Volumul de sistem și Data","| Cale | Mărime | SHA-256 | Rețete locale | Familie canonică | Proveniență | Introdus în |","|---|---|---|---|---|---|---|"]
    for r in rows+[None]+crx:
        if r is None: L+=["","## Cryptex (Preboot)","| Cale | Mărime | SHA-256 | Rețete locale | Familie canonică | Proveniență | Introdus în |","|---|---|---|---|---|---|---|"]; continue
        m = f"{r['marime_B']:,}".replace(",",".") if r["marime_B"] else "—"
        L.append(f"| `{r['cale']}` | {m} | `{r['sha256']}` | {r['reteta_locala']} | {r['familie_canonica']} | {r['provenienta']} | {r['introdus_in']} |")
    L+=["","## Chitanțe și date generate pe Data"]+[f"- `{x}`" for x in DATA_CHITANTE]
    L+=["","## Candidați (neinstalați)","| Cale | SHA-256 | Rețetă | Dovezi | Sursă |","|---|---|---|---|---|"]
    for c in cands: L.append(f"| `{c['cale']}` | `{c['sha256']}` | {c['reteta_locala']} | {c['dovezi']} | {c['sursa']} |")
    open(os.path.join(out,"GG-MANIFEST-MBP91-R1.md"),"w").write("\n".join(L)+"\n")

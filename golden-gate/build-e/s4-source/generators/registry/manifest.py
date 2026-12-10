# -*- coding: utf-8 -*-
# Manifest R1, regenerat 10.12 (P0, handover GG-MBP91-SOURCE-CLOSURE-R1) pe configurația REALĂ: snapshotul de pornire 46BA8228 (K1g) = S3 CC484768 + K1g.
# Sursa: inventarul MĂSURAT al CC484768 (GG-SNAPSHOT-K1g/GG-K1g-inventar-activ-masurat.txt, 10.12 14:47Z, citit de motor de pe discul E)
#        + raportul de aplicare K1g (Snap-K1g--apply-20261210-164938: un singur fișier scris, diferența completă ALTELE 0).
# Manifestul vechi pe 90FEAB55 e păstrat ca istoric în manifest_90FEAB55_istoric.py.
import json, os
from canon import RECIPE_MAP, CANON_SRC
SNAPSHOT = "46BA8228-C855-4F7C-91FB-DCDFA7573076"
L1 = "GG-CORE-HAO-RUNTIME-BASE e0422273 + XCRUN-MAIN r1 + DYLD-IMAGE-VERSIONS r2 + ROUTED-DYLD r2 + AGGSPI-ORDER r1 + UNRESOLVED-DATA r1 + SPAWN-ARMPREF r1 (R3 01–05) + GENRES-BARE r1 (06) + STUB-BINDER-QUIET r1 (07) + CXXSTR-VEC (08) + CXX-TYPEINFO (09) + USD-GUEST r4 (10) + SWIFT-LAYOUT-STATE (11) + OBJC-DATA-MASK (12) + DYLD-IMAGE-NOTIFY (13) + OBJC-BATCH-PREPARE (14) + DSC-TLV-TEMPLATE r2 (15) + GUEST-DLOPEN-PLACEMENT r2 (16) + ERRBOX-XI r1 (17) + GUEST-DLSYM-DEPENDENTS (18) + DSC-A64-PAC-DECODE (19) + OBJC-SEL-BOUNDARY (20) + OBJC-IMP-EMPTY-TYPES (21)"
IF_SRC = "hao-if-497f126 (selecție R34–R36); hash-uri neschimbate din 90FEAB55"
INSTALAT = [
 # cale, marime, sha256, reteta locala, provenienta, introdus in snapshot
 ("/usr/libexec/hao", 9504, "d838eee06c923edbd3324c2569c726928dd29b0d128573a4ceaa3154b1ca5dbb", "GG-CORE-HAO-RUNTIME-BASE", "upstream hao-runtime (lansator neschimbat din Build E)", "Build E"),
 ("/usr/lib/hao/libhao.dylib", 4861280, "fbafeff519f3d2ef6b3f75645bdc040cfd09e90d48cfe76d37760953f739d603", L1, "L1, UUID E1F74400-F2CF-3577-A396-C5C3E499BB8E; arbore c3c11435 (build/L1-candidat.txt); construit pe MacBook ca libhao F din GG-USDZ-R15-Martor", "CC484768 (S3)"),
 ("/usr/lib/hao/libhao_identity.dylib", 95344, "dccce48dbcfa9f47131fe855e9527d53a3d6d067320b0a86f90074d950cc2290", "GG-HAO-IDENTITY-ADMIT r5g (revizie de identitate) + GG-CORE-ROUTED-DYLD + GG-LEGACY-METAL-ARCHIVE-GUARD r3 + GG-KEPLER-ACTIVATION r1", "r5g = r5f a0a3a1af + antetul gg_cache_provider.h (diff r5f→r5g); construit de GG-S3-Adaptor pasul 0b", "CC484768 (S3)"),
 ("/usr/lib/hao/libhao_swift_compat.dylib", 33648, "0d40a6c4ad52dc988d44d3c13876ea26d720c47da4574244dc770bf811a0bfb4", "GG-CORE-HAO-RUNTIME-BASE", "upstream (sursă neschimbată)", "Build E"),
 ("/usr/lib/hao/libGGKeplerFramebuffer.dylib", 210064, "275d24e9d99f77f0fd3aa8840146db85dc21ff23552c3d2c9a49d3607c538278", "GG-KEPLER-ACTIVATION r1 + GG-LEGACY-METAL-WEATHER r2 (K1e) + GG-LEGACY-METAL-TEXGUARD r1 + GG-LEGACY-METAL-BUFCOH r1 + GG-LEGACY-METAL-DSGUARD r3 + GG-LEGACY-METAL-CPUGUARD r1 + GG-LEGACY-METAL-TEXVIEW r1 + GG-LEGACY-METAL-ASTC r2", "K1g, UUID D95F5B19-2AD7-3E56-8AA4-F9FBE849123D; construit pe iMac de GG-VREME-R4-K1g.command (intrări fixate prin SHA-256; refăcut K1f-ds4 a2a23150 identic)", "46BA8228 (K1g)"),
 ("/usr/lib/hao/libmetal-framebuffer.dylib", 326752, "50d01dadc4be156fc109619c913acb5031f0d39a5e42cb4b90a488e0ddf34c7b", "GG-GFX-FB-LOWERER r1", "„lowerer D”; proveniența exactă a build-ului DESCHISĂ (SRC-01)", "Build E"),
 ("/usr/lib/hao/libGGMetalABIIngress.dylib", 81936, "c79544cf09074d2bfcfc50bd21d9f7d2eaa4f0d7f7f3906e1882703172e6e701", "GG-METAL-ABI-INGRESS + GG-WS-CA-DISPLAY-GUARD r2 + GG-LEGACY-METAL-BUFCOH r1", "ingress R4 (WSG r2 + ws_bufcoh.c)", "0EAC206B (R4)"),
 ("/usr/lib/hao/libGGX86ObjCGap.dylib", 32576, "d8c87c048f8f6df96f8e5b9ee3cebdfb5c9efbf0bd99992d3d42d9e0a84b1ae6", "GG-HAO-X86-OBJC-GAP r0", "UUID FF10E822", "473967BD (R5B)"),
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
 ("Preboot/…/cryptex os.dmg (+ os.clone.dmg)", 14772338688, "5e52428f3f472ef4c363e22e9d5705b41f4c05f16d1743f2df376e6331ed661b", "GG-S3-EXPORTS r2 (unealtă) + adaptorul S3", "GG-S3-Construire r2, run-s3-20261210-120349 (cache CFA34DA5); scris de GG-S3-Instalare și verificat prin citire înapoi; în tranzacțiile ulterioare doar mărime+mtime", "CC484768 (S3)"),
 ("adaptorul din cache /usr/lib/hao/libGGMetalABI.dylib (doar în cache-ul Cryptex)", 114352, "d76e4be48ca1f947894807460df1f60e1e8986a08ff81c92474bb34d4b90261f", "GG-LEGACY-METAL-ARCHIVE-GUARD G5-adapter-r1 + GG-LEGACY-GL-TSD-PIN r5 + GG-METAL-COMPILER-GUARD r1c + GG-LIVE-LIBSYSTEM r2 + GG-METAL-ABI-DIAG-QUIET r1 + GG-KEPLER-NATIVE-ADMIT r1 + GG-METAL-ABI-NATIVE-EXPORTS r1", "UUID F68F36C2-ACB3-3658-AFA3-A01B652A2BDA; GG-S3-Adaptor 10.12 12:02 PASS; rootul de pe disc absent (o singură instanță)", "CC484768 (S3)"),
]
DATA_CHITANTE = ["/private/var/db/gg-fskit-f-r1", "/private/var/db/gg-ntfs-guard-r3", "/private/var/db/gg-r3-aot-20261207-153703", "/private/var/db/gg-r4-20261208-004832", "/private/var/db/hao: 958 cache-uri AOT (generate, necontabilizate)"]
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
    man={"id":"GG-MANIFEST-MBP91","revizie":"R1 (regenerat 10.12 pe configurația reală; înlocuiește varianta 90FEAB55 din 07.12)","snapshot":SNAPSHOT,
         "snapshot_referinta_rollback":"CC484768-DCE5-4D4C-873D-14E4EA254383 (S3); apoi F237AE10 (S2), 46C43500, 473967BD, 224990E0, AC9DC9AB, 0EAC206B, 3E52E2F0, 90FEAB55, BE08ECE5",
         "sursa":"inventar măsurat CC484768 (GG-SNAPSHOT-K1g, 10.12 14:47Z) + aplicarea K1g 16:49–16:52 (un fișier, ALTELE 0)",
         "registru_canonic":CANON_SRC,"instalat_sistem_si_data":rows,"cryptex":crx,"chitante_data":DATA_CHITANTE,"candidati_neinstalati":cands,
         "nota":"Manifest de inventar, nu de instalare. Cryptex-ul e verificat prin SHA-256 la scriere (S3); după aceea doar prin mărime+mtime. EFI nu e citit (al proprietarului)."}
    json.dump(man, open(os.path.join(out,"GG-MANIFEST-MBP91-R1.json"),"w"), ensure_ascii=False, indent=1)
    L=["# GG-MANIFEST-MBP91 R1 · fișierele GG/HAO active pe 46BA8228 (K1g peste S3), regenerat 10.12.2026","",
       "Sursa: inventarul măsurat al snapshotului S3 CC484768 (citit de motorul K1g de pe discul E, 10.12 14:47Z) plus aplicarea K1g (un singur fișier schimbat, diferența completă ALTELE 0). Manifest de inventar, nu de instalare. Varianta veche, pe 90FEAB55, e istorică.","",
       "Rollback: 46BA8228 → CC484768 (S3) → F237AE10 (S2) → 46C43500 → 473967BD → 224990E0 → AC9DC9AB → 0EAC206B → 3E52E2F0 → 90FEAB55 → BE08ECE5.","",
       "## Volumul de sistem și Data","| Cale | Mărime | SHA-256 | Rețete locale | Familie canonică | Proveniență | Introdus în |","|---|---|---|---|---|---|---|"]
    for r in rows+[None]+crx:
        if r is None: L+=["","## Cryptex (Preboot)","| Cale | Mărime | SHA-256 | Rețete locale | Familie canonică | Proveniență | Introdus în |","|---|---|---|---|---|---|---|"]; continue
        m = f"{r['marime_B']:,}".replace(",",".") if r["marime_B"] else "—"
        L.append(f"| `{r['cale']}` | {m} | `{r['sha256']}` | {r['reteta_locala']} | {r['familie_canonica']} | {r['provenienta']} | {r['introdus_in']} |")
    L+=["","## Chitanțe și date generate pe Data"]+[f"- `{x}`" for x in DATA_CHITANTE]
    L+=["","## Candidați (neinstalați)","| Cale | SHA-256 | Rețetă | Dovezi | Sursă |","|---|---|---|---|---|"]
    for c in cands: L.append(f"| `{c['cale']}` | `{c['sha256']}` | {c['reteta_locala']} | {c['dovezi']} | {c['sursa']} |")
    open(os.path.join(out,"GG-MANIFEST-MBP91-R1.md"),"w").write("\n".join(L)+"\n")

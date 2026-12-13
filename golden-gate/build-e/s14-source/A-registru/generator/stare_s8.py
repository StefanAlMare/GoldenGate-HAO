# -*- coding: utf-8 -*-
# stare_s8.py — 13.12 21:30 (upd_s9z66): SINGURA stare curentă măsurată = S14 60BE1E0E (înainte, 12.12 01:35: S10 84C69357) (fișierul își păstrează numele; înainte S9 C717523B, S8 18:30; erată semnalată de firul de handover) (reconcilierea cerută de GG-MBP91-S8-S9-ACTION-R1 §1).
# Sursa: GG-SNAPSHOT-S8/GG-S8-inventar-activ-masurat.txt (B5383CCA = S7, citit 15:07Z de motor) + GG-S8-tranzactie.json
#        (singurul modul schimbat: libhao 2b148d7e → 1758a308) + GG-S8-Dupa r3 pas 0 (re-măsurat pe sistemul pornit, 17:25, toate PASS).
SNAP_S8 = "60BE1E0E-F680-436B-AFED-B491EA9ACEEF"   # S14 (13.12 18:57); S13 = 0B3BFE8B, S12 = 3DA267B4, S11 = 41290CA7, S10 = 84C69357
REF_S8 = "0B3BFE8B-BA2A-483B-9D04-17C16886CD20 (S13, ținta revenirii imediate); referința ACCEPTATĂ: S12 3DA267B4-0905-4FF0-8D53-01AF23D44D0F (proprietar, 13.12 02:25, card de decizie)"
ACCEPTANTA_S8 = ("GG-S14-Dupa r1 feed1f14, 13.12 19:07–19:22 (rapoarte/Dupa-S14-20261213-190743.txt): PASS 44 / FAIL 2 / NOT_VERIFIED 0. "
  "Cele 2 FAIL = GG-ISS-076 (apelul apare pe ecran la +15.0 s FaceTime și +30.2 s mobil; comenzile 29–32 arată că nu e de la cache-uri și nici de la HAO: pornirea la rece a aplicației de apel, cod nativ, plus lanțul notificării). "
  "GG-ISS-034 REZOLVAT: FaceTime video în ambele sensuri, cu sunet; garda r2 INSTALLED 1 / REFUSED 0. /usr/lib/hao/aot = 958 cache-uri = manifestul 791127ab; 0 refuzuri sandbox (Data, FaceTime, Telefon, /usr/lib/hao). "
  "S14 NU e acceptat ca întreg: referința acceptată rămâne S12 3DA267B4 (GG-S12-Dupa 81/0/0, GG-ISS-068 rezolvat). Fără snapshot de închidere: erorile urmărite nu sunt închise.")
ROLLBACK_S8 = "GG-S14-Instalare --revenire (RTOKEN REDACTED) → conținutul S13 0B3BFE8B → GG-S13-Instalare --revenire (RTOKEN REDACTED) → S12 3DA267B4 → GG-S12-Instalare --revenire (RTOKEN REDACTED) → S11 41290CA7 → S10 84C69357 (RTOKEN REDACTED) → …"

# (cale, mărime B sau None, sha256 complet, rețete purtate, notă)
MASURAT = [
 ("/usr/lib/hao/libhao.dylib", 4877152, "752866dd6884ae1005d9a7643127b3ab5053f2de4f7f3a83c35c0197e2e052e7",
  "R3 01–05 + 06 GENRES-BARE + 07 STUB-BINDER-QUIET + 08–16, 18–21 (ramura USDZ) + 17 ERRBOX-XI + 26 STACKWORDS-L1 + 27 MAINSTACK-KEEP r1 + 28 XPC-USERSESSION r2 + 29 SWIFT-ACFUNCS r1",
  "L10, UUID 0B960629-8BE2-3460-8C17-19E2DEC3E8D9; din S12 (înainte L9 666f6f2a în S11, L6 1758a308 în S8–S10); fără 22/23 PLANWORD, 24 STACKWORDS r1–r5, 25 LOWLIMIT"),
 ("/usr/lib/hao/libGGAVCGuard.dylib", 42752, "83589c2603617a0f19304c3b629fb83f7db7749d0908dffae23e1be24934d171",
  "HAO-AVC-GROUPGUARD r2", "UUID 00A9B8D4-A5E2-304A-A3A0-99AA68280700, compatibilitate 1.0.0, sursa 512c2e68; din S14 (înainte r1 3ca93b44 în S13)"),
 ("/usr/libexec/avconferenced", 247664, "0761d37396ec4c447b17e3337e670004d37106f7e100b950ee9cc0368b87bc36", "HAO-AVC-GROUPGUARD (încărcarea)",
  "binar Apple: GG a adăugat LC_LOAD_DYLIB /usr/lib/hao/libGGAVCGuard.dylib DOAR în felia x86_64 (felia arm64e neatinsă), semnătură ad hoc; original 3c6e0c08 (247728 B); din S13; NU se publică"),
 ("/usr/lib/hao/aot (958 cache-uri AOT)", 3862394407, "manifest 791127abc2814cab5ba2c95b4efe965ab00f2198b540eb81a7965d1777fc6a12", "HAO-AOT-SISTEM r1 (necontabilizat: cache-uri)",
  "generația libhao 0b960629; root:wheel 644, fără flags/ACL/xattr; din S14; copia din Data /private/var/db/hao (sursa) rămâne până la acceptarea S14"),
 ("/usr/lib/hao/libhao_identity.dylib", 60928, "68cacc08964f66864432efb15fd21125a5664f84af0cfda10059d49a84e1ea32",
  "HAO-IDENTITY-ADMIT r5i (revizie, necontabilizată) + ROUTED-DYLD + KEPLER-ACTIVATION r1 (fără copia ARCHIVE-GUARD r3)", "r5i, UUID BFB081AD; S9 (înainte r5h 3e5e48fd)"),
 ("/usr/lib/hao/libGGKeplerFramebuffer.dylib", 309312, "a9e66d03e495d7615e69c308544c03ff3bc62c03607486d414b8dec5befa4865",
  "KEPLER-ACTIVATION r1 + LEGACY-METAL-WEATHER r2 + TEXGUARD r1 + DSGUARD r3 + CPUGUARD r2 + BUFCOH r1 + ASTC r3 + TEXVIEW r1 + HAO-MENUGUARD r1 + KEPLER-AIR-I16 r1", "K1n, UUID ACA15A8C; S10 (înainte K1m a03a3876 în S9, K1h d879e3c6 în S5..S8)"),
 ("/usr/lib/hao/libGGMetalABIIngress.dylib", 81936, "c79544cf09074d2bfcfc50bd21d9f7d2eaa4f0d7f7f3906e1882703172e6e701",
  "METAL-ABI-INGRESS + WS-CA-DISPLAY-GUARD r2 + BUFCOH r1", "ingress R4"),
 ("/usr/lib/hao/libmetal-framebuffer.dylib", 326752, "50d01dadc4be156fc109619c913acb5031f0d39a5e42cb4b90a488e0ddf34c7b", "GFX-FB-LOWERER r1", "reprodus bit cu bit"),
 ("/usr/lib/hao/libGGX86ObjCGap.dylib", 32848, "e047a436ef162c13d9b6a9f1b4e2b08f460b179e4ebf6d7e5e21ed97ed2599fd", "HAO-X86-OBJC-GAP r1", "UUID A6AE09F3; alias /usr/lib/hao/libGGGap.dylib (legătură simbolică)"),
 ("/usr/libexec/symptomsd", None, "6acdb231595c2061adb3878fd0490faa4681deea1d303dfa90f03c37441f76d0", "HAO-X86-OBJC-GAP r1 (încărcarea)",
  "binar Apple cu felia x86_64 adăugată de hao-embed; GG a adăugat LC_LOAD_DYLIB /usr/lib/hao/libGGGap.dylib DOAR în felia x86_64 (felia arm64e Apple neatinsă); original 9be3af59; NU se publică"),
 ("/usr/lib/hao/if/ (9 unități)", None, "62820710… 6b44bd76… 5b92e3a3… c0b2cc8d… 1761838c… 50bad45f… 1848ef4e… c1d7ccf9… swift.thunks de64ffaa… (complete în manifest)", "IF-SWIFTUI-CC r1 + IF-WEATHERKIT-STACKPACK r1", ""),
 ("Data: /Library/Application Support/hao/definitions/26B131-4.haodefs", None, "577094c7008fdd429da77a6952b00655cb2acfcb1cbed6c0f14077163e101e36", "I01-HAO-DEFINITIONS r4 + UI-RTL-NARROWRET r1", "26B131-1..3 predecesori necontabilizați"),
 ("Preboot: Cryptex os.dmg (cache x86_64 72C64D87)", 14772338688, "7cf929cb32590363c9b71cf1b93b07f4dc2f4d4c85e3ec2636389cfd07d002a9", "conține adaptorul S4", "neatins din S4"),
 ("Cryptex: /usr/lib/hao/libGGMetalABI.dylib (adaptor S4, doar în cache)", 133712, "6fb542f64670210f50acfe7621fe878200fce26fa86ee6da754cacdb69dc4a92",
  "ARCHIVE-GUARD G5-adapter-r1 + GL-TSD-PIN r5 + METAL-COMPILER-GUARD r1c + LIVE-LIBSYSTEM r2 + METAL-ABI-DIAG-QUIET r1 + KEPLER-NATIVE-ADMIT r1 + METAL-ABI-NATIVE-EXPORTS r1 + AIR-AMPLIFICATION r1", "UUID 4DEF3949-BEF5-3069-9BE1-4CAF83C95737; copia de pe rădăcină absentă (verificat S8-Dupa pas 0)"),
 ("Data: toolchain, Xcode real, LS-SLICE, FAT/NTFS", None, "— (configurații și proiecții)", "TOOLCHAIN-DATA r2 + XCODE-REAL-LOCATION r1 + HAO-ARM64-LS-SLICE r1c+r2+r2b + DATA-FAT-KEXT-MOUNT r1 + DATA-NTFS-DA-GUARD r3", "aplicate pe Data, neatinse de S5–S8"),
 ("neschimbate de GG (upstream/generate)", None, "/usr/libexec/hao d838eee06c923edbd3324c2569c726928dd29b0d128573a4ceaa3154b1ca5dbb; libhao_swift_compat 0d40a6c4ad52dc988d44d3c13876ea26d720c47da4574244dc770bf811a0bfb4; install.json 668d17cd5328cbfeb4d95469c210258cbb8062dd3cc77dc09f8d98293b5fea67; stub-identities 0381ea87f1109845a9ae3e48be8ae398742a1081f69af99933537e91422c0c3f; trusted-cdhashes 35c64c465537c73fbd9ec6fdd3b0ed04505531b27fd3a97b842094b8a72b6350", "— (necontabilizate)", "AOT: 958 cache-uri în Data, generația L10 0b960629 (sursa copiei din /usr/lib/hao/aot; necontabilizate)"),
]
# Clasele: INSTALAT+ACCEPTAT FIZIC / INSTALAT, REDUNDANT (de scos S9) / INSTALAT, FOLOSIT (S9 condiționat) / RETRAS / CANDIDAT.
L6 = "libhao L10 752866dd"
ACC = "INSTALAT + ACCEPTAT FIZIC"
CLASA = {
 "GG-CORE-XCRUN-MAIN": (ACC, L6, "R3 01"), "GG-CORE-DYLD-IMAGE-VERSIONS": (ACC, L6, "R3 01"),
 "GG-CORE-ROUTED-DYLD": (ACC, L6+" + identitatea r5i", "R3 02"), "GG-CORE-AGGSPI-ORDER": (ACC, L6, "R3 03"),
 "GG-CORE-UNRESOLVED-DATA": (ACC, L6, "R3 04"), "GG-CORE-SPAWN-ARMPREF": (ACC, L6, "R3 05"),
 "GG-CORE-GENRES-BARE": ("INSTALAT, NECESAR", L6, "patch 06; GG-L7-Construire 11.12 19:22: fără 06 GENRES ≠ nativ (semnal 11), L7 respins, rămâne în S9"),
 "GG-CORE-STUB-BINDER-QUIET": (ACC, L6, "07"), "GG-CORE-ERRBOX-XI": (ACC, L6, "17"),
 "GG-CORE-CXXSTR-VEC": (ACC, L6, "08, ramura USDZ (decizie de retragere DESCHISĂ)"), "GG-CORE-CXX-TYPEINFO": (ACC, L6, "09, ramura USDZ"),
 "GG-CORE-USD-GUEST": (ACC, L6, "10, ramura USDZ"), "GG-CORE-SWIFT-LAYOUT-STATE": (ACC, L6, "11, ramura USDZ"),
 "GG-CORE-OBJC-DATA-MASK": (ACC, L6, "12, ramura USDZ (corecție ObjC sistemică)"), "GG-CORE-DYLD-IMAGE-NOTIFY": (ACC, L6, "13, ramura USDZ"),
 "GG-CORE-OBJC-BATCH-PREPARE": (ACC, L6, "14, ramura USDZ (ObjC sistemic)"), "GG-CORE-DSC-TLV-TEMPLATE": (ACC, L6, "15 r2, ramura USDZ (TLV sistemic)"),
 "GG-CORE-GUEST-DLOPEN-PLACEMENT": (ACC, L6, "16 r2, ramura USDZ (dlopen sistemic)"), "GG-CORE-GUEST-DLSYM-DEPENDENTS": (ACC, L6, "18, ramura USDZ (dlsym sistemic)"),
 "GG-CORE-DSC-A64-PAC-DECODE": (ACC, L6, "19, ramura USDZ (PAC sistemic)"), "GG-CORE-OBJC-SEL-BOUNDARY": (ACC, L6, "20, ramura USDZ"),
 "GG-CORE-OBJC-IMP-EMPTY-TYPES": (ACC, L6, "21, ramura USDZ"),
 "GG-HAO-STACKWORDS-L1": (ACC, L6, "26; acceptat în S8 (AirDrop iMac→MacBook SHA identic, 0 căderi sharingd)"),
 "GG-HAO-STACKWORDS": ("RETRAS", "nu mai e pe disc din S8", "patch 24 r5, înlocuit de STACKWORDS-L1 (26) în L6; rămâne recuperabil în S6/S7"),
 "GG-HAO-PLANWORD-GUARD": ("RETRAS", "nu mai e pe disc din S8", "22/23; NU se reintroduce"),
 "GG-HAO-LOWLIMIT-LAZY": ("RETRAS", "nu mai e pe disc din S8 (era în S7, libhao 2b148d7e)", "25; nu a reparat ISS-053; NU se reintroduce"),
 "GG-LEGACY-METAL-ARCHIVE-GUARD r3": ("RETRAS", "nu mai e pe disc din S9 (era în identitatea r5h 3e5e48fd)", "copia din identitate scoasă în S9; Dupa-S9: 0 linii GG_E_R5I_ARCHIVE, garda adaptorului activă (38 linii)"),
 "GG-HAO-MENUGUARD": (ACC, "K1m a03a3876", "r1; ISS-070; acceptat Dupa-S9 52/0/0 (1 intervenție reală, Weather)"),
 "GG-KEPLER-AIR-I16": (ACC, "K1n a9e66d03", "r1; GG-ISS-069 închis (GG-S10-Dupa 68/0/0; GG-S12-Dupa: armat 43, legalizate 6, refuzate 0)"),
 "GG-HAO-SWIFT-ACFUNCS": (ACC, L6, "29 r1; S12 acceptat (GG-S12-Dupa 81/0/0; GG-ISS-068 rezolvat)"),
 "GG-HAO-AVC-GROUPGUARD": ("INSTALAT, ACCEPTAT ÎN APELURI REALE (S14 neacceptat ca întreg)", "libGGAVCGuard 83589c26 + avconferenced 0761d373", "r2; GG-ISS-034 rezolvat: FaceTime video în ambele sensuri (comanda 28)"),
 "GG-LEGACY-METAL-ARCHIVE-GUARD G5-adapter-r1": (ACC, "adaptor S4 6fb542f6 (Cryptex 7cf929cb)", "garda efectivă"),
 "GG-KEPLER-ACTIVATION": (ACC, "identitatea r5h + K1m a03a3876", ""),
 "GG-LEGACY-METAL-WEATHER": (ACC, "K1m a03a3876", "K1e"), "GG-LEGACY-METAL-TEXGUARD": (ACC, "K1m a03a3876", ""),
 "GG-LEGACY-METAL-DSGUARD": (ACC, "K1m a03a3876", ""), "GG-LEGACY-METAL-CPUGUARD": (ACC, "K1m a03a3876", "r2"),
 "GG-LEGACY-METAL-ASTC": (ACC, "K1m a03a3876", "r3"),
 "GG-LEGACY-METAL-TEXVIEW": ("INSTALAT, FOLOSIT (S9 doar cu proba Vremii)", "K1m a03a3876", "S9: 6 vederi generice făcute în Weather, 0 refuzate (S8: 12); scoaterea doar dacă hărțile rămân corecte fără el"),
 "GG-LEGACY-METAL-BUFCOH": (ACC, "K1m a03a3876 + ingress c79544cf", ""),
 "GG-METAL-ABI-INGRESS": (ACC, "ingress c79544cf", ""), "GG-WS-CA-DISPLAY-GUARD": (ACC, "ingress c79544cf", "r2"),
 "GG-GFX-FB-LOWERER": (ACC, "lowerer 50d01dad", ""),
 "GG-HAO-X86-OBJC-GAP": (ACC, "libGGX86ObjCGap e047a436 + symptomsd 6acdb231 + legătura libGGGap", "modificarea symptomsd: vezi §symptomsd (aprobare prin GO-ul S4, nu separată)"),
 "GG-CORE-IF-SWIFTUI-CC": (ACC, "if/ 8 unități", ""), "GG-CORE-IF-WEATHERKIT-STACKPACK": (ACC, "if/ 1 unitate", ""),
 "GG-I01-HAO-DEFINITIONS": (ACC, "Data 26B131-4 577094c7", "r4"), "GG-UI-RTL-NARROWRET": (ACC, "Data 26B131-4 577094c7", ""),
 "GG-LEGACY-GL-TSD-PIN": (ACC, "adaptor S4 6fb542f6", "r5"),
 "GG-METAL-ABI-NATIVE-EXPORTS": (ACC, "adaptor S4 6fb542f6", ""), "GG-KEPLER-NATIVE-ADMIT": (ACC, "adaptor S4 6fb542f6", ""),
 "GG-METAL-COMPILER-GUARD": (ACC, "adaptor S4 6fb542f6", "r1c"), "GG-LIVE-LIBSYSTEM": (ACC, "adaptor S4 6fb542f6", "r2"),
 "GG-METAL-ABI-DIAG-QUIET": (ACC, "adaptor S4 6fb542f6", ""), "GG-LEGACY-METAL-AIR-AMPLIFICATION": (ACC, "adaptor S4 6fb542f6", ""),
 "GG-TOOLCHAIN-DATA": (ACC, "Data", "r2; ⌘B confirmat de proprietar 10.12 20:32 (GG-S4-Lista-Unica-R2 rândul 37)"),
 "GG-HAO-ARM64-LS-SLICE": (ACC, "Data", "r1c + r2 + r2b root"),
 "GG-DATA-FAT-KEXT-MOUNT": (ACC, "Data", "FAT32/exFAT prin kext; înregistrare adăugată 11.12"),
 "GG-DATA-NTFS-DA-GUARD": (ACC, "Data", "r3; acceptat fizic de proprietar 11.12 18:36"), "GG-XCODE-REAL-LOCATION": (ACC, "Data", ""),
}
SYMPTOMSD = ("symptomsd (GG-MBP91-S8-S9-ACTION-R1 §5): modificarea = LC_LOAD_DYLIB /usr/lib/hao/libGGGap.dylib adăugat DOAR în felia x86_64 (felia adăugată de hao-embed; felia arm64e a lui Apple neatinsă), "
  "semnătură ad hoc cu entitlements/flags păstrate; original 9be3af59 → 6acdb231. Aprobarea găsită: GG-S4-Lista-Unica-R2.md (10.12 20:40) rândul B2 „OBJC-GAP r1 încărcat și în symptomsd” + tranzacția S4 cu modulul S symptomsd, "
  "instalată prin GO-ul lui proprietar (rularea GG-S4-Instalare 10.12 23:57). NU există o aprobare separată, explicită, pentru modificarea binarului symptomsd; mecanismul era cel aprobat pentru Spotlight (rețeta 12). "
  "Stare: păstrat (funcțional: 0 căderi symptomsd din S4). Alternativa HAO care păstrează binarul neschimbat: încărcarea libGGX86ObjCGap de către HAO la pornirea procesului (listă de preîncărcare în HAO, după identitatea procesului), "
  "de studiat ca înlocuire reversibilă; până atunci nu se retrage. Binarul modificat nu se publică.")
WIFI = ("Modul separat de pachetul general MBP9,1: placa adăugată BCM43602 (PCI 14e4:43ba rev 01, subsistem 106b:0133) cu SimpleBCM 1.2.2 (kext încărcat: UUID 2F86F97E-E1A6-342A-BA0C-029CE3AC4203, mărime 0xcc6000; "
  "AirPortSHA256 0b6cf936e594d1372960a60c8f17b6cbf68e3535a191574bd91498da49713775) + Bluetooth asociat BCM20703A1 (USB 05ac:8290, fw v169 c4825). Implementarea e în EFI (al proprietarului): "
  "nu e rețetă HAO, nu se contabilizează ca patch GG, EFI nu se citește și nu se modifică. Identitatea fișierului kext din EFI: doar proprietarul o poate citi.")

CHECKPOINT_C1 = ('12.12 22:35 CHECKPOINT RECUPERABIL C1 (mandatul de coordonare al proiectantului-șef, proprietar 22:03; nu se transmite către Current Golden). Starea fizică: MacBook pornit din S11 41290CA7-AA27-416A-A77B-EAB55C3806CB (GG-S11-Instalare r2 416f6bf5, 12.12 16:47), NEACCEPTAT: GG-S11-Dupa r2 4f6a1a82 PASS 74 / FAIL 5 (4 = GG-ISS-068; 1 = transferul MacBook → iMac, reluat cu PASS în GG-S11-Restart r2), GG-S11-Restart r2 aee38bec PASS 19 / FAIL 1 (GG-ISS-057, propus închis fără patch); libhao L9 666f6f2a, K1n a9e66d03, identitatea r5i 68cacc08, Cryptex S4 72C64D87. Referința acceptată rămâne S10 84C69357 (mai sus); revenirea S11 → S10: GG-S11-Instalare --revenire (snapshot nou cu conținutul S10). Fișierele checkpointului, pe iMac: GG-MBP91-CHECKPOINT/GG-MBP91-CHECKPOINT-C1.md (delta tehnică, retenție, contribuții, reluare), C1-manifest-reluare.tsv r2 (sursele active, intrările construcției L9, bonurile și rapoartele zilei, cu SHA-256), verifica-C1.command (doar citire), handover/ (registrul și profilul redactate). Deschise: GG-ISS-068 P0 (al doilea serviciu AirDrop Rapport fără identitate; urmează sonda 12, doar citire), GG-ISS-053 și GG-ISS-073 P2 (după acceptarea S11, doar în HAO), GG-ISS-072, GG-ISS-074 documentat. Fără snapshot de închidere: erorile urmărite nu sunt închise.')

VERIFICARE_C1 = '12.12 23:41 (VM, doar citire) după fereastra de mentenanță: C1-manifest-reluare.tsv r2 (43f7b513): 1 443 / 1 445 identice; 2 lipsă = BaseSystem-x86_64.dmg 25G342 și IPSW 27.2.1, eliberate în C1 §B.2 și arhivate de Curent Codex (GO proiectant-șef 23:43: „conservate în arhivă”); nu sunt necesare etapei active, nu se restaurează. Spațiu liber 251,0 GiB (proiectant-șef: 250,92 GiB).'

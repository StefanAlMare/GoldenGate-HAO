# GG-MANIFEST-MBP91 R1 · fișierele GG/HAO active pe 90FEAB55 (07.12.2026)

Rollback: BE08ECE5 (token REDACTED_APPROVAL). Corespondențe canonice: `github.com/StefanAlMare/GoldenGate-HAO@f8f10ab640b20120825ba9dcad5addd2b947cc1f`. Manifest de inventar, nu de instalare.

## Instalat
| Cale | Mărime | SHA-256 | Rețetă locală | Familie canonică | Proveniență | Introdus în |
|---|---|---|---|---|---|---|
| `/usr/libexec/hao` | 9.504 | `d838eee06c923edbd3324c2569c726928dd29b0d128573a4ceaa3154b1ca5dbb` | GG-CORE-HAO-RUNTIME-BASE | — (bază upstream f3abab48, nu e familie) | lythka/hao-runtime (identic 5277488/497f126/f3abab48; R29 recompilat = identic) | Build E R0/R2 |
| `/usr/lib/hao/libhao.dylib` | 4.715.040 | `dc4bd9346b939bfd2a8fe329475144d1d89b2049b142a7f8143426c443ffd0a2` | GG-CORE-HAO-RUNTIME-BASE + GG-CORE-XCRUN-MAIN r1 + GG-CORE-DYLD-IMAGE-VERSIONS r2 + GG-CORE-ROUTED-DYLD r1 | GG-PATCH-CORE-DYLD-001 + GG-PATCH-CORE-REEXEC-001 + GG-PATCH-CORE-XCRUN-001 + — (bază upstream f3abab48, nu e familie) | f3abab48 + gg-local-on-f3abab48.diff + GG-MODA-R1.patch; construit pe MacBook ~/Developer/GG-MODA-R1/priv | 90FEAB55 |
| `/usr/lib/hao/libhao_identity.dylib` | 95.040 | `0c8c395f7f5b69c27c98b67d60a9a81d9177ef90232ac7ac738a666b9e10ea85` | GG-CORE-ROUTED-DYLD r1 + GG-LEGACY-METAL-ARCHIVE-GUARD r3 + GG-KEPLER-ACTIVATION r1 | GG-PATCH-CORE-REEXEC-001 + GG-PATCH-GFX-ARCHIVE-001 + GG-PATCH-GPU-KEPLER-FB-001 | upstream f3abab48 process_identity.c/oslog.c + native_bundle_identity.gg.c (îmbinare 3 căi b71492d7…) + MODA-R1 | 90FEAB55 |
| `/usr/lib/hao/libhao_swift_compat.dylib` | 33.648 | `DE COLECTAT` | GG-CORE-HAO-RUNTIME-BASE | — (bază upstream f3abab48, nu e familie) | upstream (sursă neschimbată 5277488→f3abab48) | Build E |
| `/usr/lib/hao/libGGKeplerFramebuffer.dylib` | 92.080 | `5010f7426be5405fd3adc54cd4b499c928ca990d4b9963b57db906a36e308248` | GG-KEPLER-FRAMEBUFFER r3 (K1c) | GG-PATCH-GPU-KEPLER-FB-001 | GG-METAL-KEPLER-R1/kepler + K1b/K1c; refăcut reproductibil pe iMac (bon VREME §15) | 71BD809E |
| `/usr/lib/hao/libmetal-framebuffer.dylib` | 326.752 | `50d01dadc4be156fc109619c913acb5031f0d39a5e42cb4b90a488e0ddf34c7b` | GG-GFX-FB-LOWERER r1 | GG-PATCH-GPU-IVY-FB-001 (canonic: Intel; local: încărcat de K1 — de reconciliat) | „lowerer D”; payload K1 din proiect are 319,1 KB → DE RECONCILIAT; surse native-metal-framebuffer lipsă | 89B73D94 |
| `/usr/lib/hao/libGGMetalABIIngress.dylib` | 41.952 | `DE COLECTAT` | GG-METAL-ABI-INGRESS r? | GG-PATCH-GFX-ABI-001 | familia GoldenGate-E-HAO-Metal-R5/R7R1 (4 versiuni locale) — revizia instalată DE RECUPERAT înainte de orice modificare (handover R3 §5) | Build E (înainte de 8020E1F3) |
| `/usr/lib/hao/stub-identities` | 167.571 | `DE COLECTAT` | — (artefact generat) | — (necontabilizat) | generat de hao-stub/libhao_identity; necontabilizat | Build E |
| `/usr/lib/hao/trusted-cdhashes` | 152.757 | `DE COLECTAT` | — (artefact generat) | — (necontabilizat) | generat; necontabilizat | Build E |
| `/usr/lib/hao/install.json` | 954 | `DE COLECTAT` | — (registru de instalare) | — (necontabilizat) | generat; necontabilizat | Build E |
| `/usr/lib/hao/if/0ce597f8a4db3f90a7248147a168bd48` | — | `62820710be17de9720ac14ae123edd7f6ea1bdc58e1162f62b57e0e2a815819a` | GG-CORE-IF-SWIFTUI-CC r1 | GG-PATCH-SWIFT-INTERFACE-001 | hao-if-497f126 (756160d6…), selecție R34–R36 | 90FEAB55 |
| `/usr/lib/hao/if/3825ddec72013b968fe9ab77c58742cf` | — | `6b44bd768c101bd05d669c2642e434cf8cba620d0bdb4afef36522a07eab63b2` | GG-CORE-IF-SWIFTUI-CC r1 | GG-PATCH-SWIFT-INTERFACE-001 | idem | 90FEAB55 |
| `/usr/lib/hao/if/49108603ba403392aba48e7815296603` | — | `5b92e3a3373a3fede98b171e01a7c0a6569bb4a0fb6f0734b43ffe705f0a1875` | GG-CORE-IF-SWIFTUI-CC r1 | GG-PATCH-SWIFT-INTERFACE-001 | idem | 90FEAB55 |
| `/usr/lib/hao/if/54f671eeb22d3f02930c2cc027116e14` | — | `c0b2cc8db6845973d4807a830493a96cb7ef3dfde8ce310550ee5bdbe9828e81` | GG-CORE-IF-SWIFTUI-CC r1 | GG-PATCH-SWIFT-INTERFACE-001 | idem | 90FEAB55 |
| `/usr/lib/hao/if/710e7a8a45ae3a1ead5fbaac223c3dee` | — | `1761838cc0b3ddf1884f21d4716510fd09902cfd749dc35fee203c5159720b1a` | GG-CORE-IF-SWIFTUI-CC r1 | GG-PATCH-SWIFT-INTERFACE-001 | idem | 90FEAB55 |
| `/usr/lib/hao/if/a56d71461c963bb99fe47fa8b6a66c69` | — | `50bad45f0647f19e77ea3d5c95592acc656c3f9a3c98900f1e0ffd4a8df5851d` | GG-CORE-IF-SWIFTUI-CC r1 | GG-PATCH-SWIFT-INTERFACE-001 | idem | 90FEAB55 |
| `/usr/lib/hao/if/e6ffda98360b399e801cfb42cba208d6` | — | `1848ef4ed10a402e3328d9d3407d9f3094951f8a35eb84bb1731ff3f4d34d1be` | GG-CORE-IF-SWIFTUI-CC r1 | GG-PATCH-SWIFT-INTERFACE-001 | idem | 90FEAB55 |
| `/usr/lib/hao/if/swift.thunks` | — | `de64ffaaa10d1de075bcd8960f3b61c98e0caa7ab4119eb8cabde84d8ae58e76` | GG-CORE-IF-SWIFTUI-CC r1 | GG-PATCH-SWIFT-INTERFACE-001 | idem (semnat ad hoc x86_64 + arm64e) | 90FEAB55 |
| `/usr/lib/hao/if/e87ba82e89d6375fa93b64bde904a68d` | 2.800 | `c1d7ccf983d239d054af26138a8052ea27670717a16af0755b023b5ff0ec9572` | GG-CORE-IF-WEATHERKIT-STACKPACK r1 | GG-PATCH-SWIFT-STACKPACK-001 | GoldenGate-D-WeatherKit.py (Build D) | 90FEAB55 |
| `/Library/Application Support/hao/definitions/26B131-1.haodefs (Data)` | 1.072 | `b73a054f65a83a6585aa02184fbd989137cf598b533b5e8f78cd9a9e993bc769` | GG-I01-HAO-DEFINITIONS r2 | GG-PATCH-SWIFT-CALENDAR-001 + GG-PATCH-UI-INPUT-001 + GG-PATCH-UI-INPUT-002 (toate RECONCILE_REQUIRED) | GG-E-HAO-Reparatie-Cumulativa-R2.command (ae1d648b…) | Data, 04.12 — prezența pe 90FEAB55 NEVERIFICATĂ |

## Candidați pregătiți (neinstalați)
| Cale | SHA-256 | Rețetă | Familie canonică | Dovezi | Sursă |
|---|---|---|---|---|---|
| `/usr/lib/hao/libhao.dylib` | `08026b68f401a7ae3ed92ddb32766f5ee663e5986ddead15d1a7ea1a82484293` | GG-CORE-ROUTED-DYLD r2 (MODA-R2) | GG-PATCH-CORE-REEXEC-001 | MODA-R2 PASS 14/0 | ~/Developer/GG-MODA-R2/priv (MacBook Data); GG-MODA-R1R2-complet.patch |
| `/usr/lib/hao/libGGKeplerFramebuffer.dylib` | `c3d4a1cdadd842d33ad6c0921f9067e03b3b27f6e91b856da87beb320496a643` | GG-LEGACY-METAL-WEATHER r2 (K1e) | GG-PATCH-GFX-COLORRAMPS-001 + GG-PATCH-GFX-ASTC-001 | P8, P10, P11 PASS | ~/Desktop/Golden/GG-VREME-R1/K1e (SHA256SUMS.txt) |
| `/usr/lib/hao/if/ +6` | `vezi GG-SNAPSHOT-R2/payload/if.sha256` | GG-CORE-IF-MENUBARAGENT r1 (modul U) | GG-PATCH-SWIFT-OSD-001 | OSD-R1..R3 | GG-SNAPSHOT-R2/payload/if |
| `/usr/lib/hao/if/ +88` | `vezi GG-R45/units-xcodebuild.txt (UUID); hash-urile din hao-if-497f126` | GG-CORE-IF-XCODEBUILD r1 | GG-PATCH-SWIFT-XCODE-001 | R45, R46 (X97) — boot și rezolvarea reală nedovedite | GG-SWIFT-CC-R5/GG-R32/hao-if-497f126.tar.gz |

## De colectat (doar citire)
- `/usr/lib/hao/libhao_swift_compat.dylib`
- `/usr/lib/hao/libGGMetalABIIngress.dylib`
- `/usr/lib/hao/stub-identities`
- `/usr/lib/hao/trusted-cdhashes`
- `/usr/lib/hao/install.json`
- `/Library/Application Support/hao/definitions/26B131-1.haodefs (Data)`

# GG-E — Traseul efectiv al matricei de build 15/15 (06.12.2026)

Rezultat: GG_MATRICE_DONE, PASS=15 FAIL=0 (C, C++17, ObjC/Foundation, Swift/Foundation, AppKit app × Intel, ARM64, Universal2).
Raport: ~/Desktop/GG-Rapoarte-Toolchain/Build-Matrice-E-R1-20261206-000641.txt (iMac). Director de lucru pe MacBook: ~/Developer/GG-Build-Matrice/20261206-000647.
Script: GG-BUILD-Matrice-E-R1.sh. Rulat prin ssh din iMac, job nohup pe MacBook.

## Mediu (în momentul matricei)
- MacBookPro9,1, macOS 27.2.1 build 26B131, Build E, pornit pe snapshotul 5B8CB9B7 (rollback de referință 7DAB76B9).
- Runtime HAO: /usr/lib/hao/libhao.dylib b480a2081e35f3f3 (hao-runtime 5277488 + gg-xcrun-r1-patches + adaptor xcrun_main). Launcher /usr/libexec/hao.
- Xcode 27.2 (27B52), /Applications/Xcode-27.2.app, SDK MacOSX27.2.sdk. DEVELOPER_DIR setat spre Xcode-27.2.app/Contents/Developer (xcode-select rămâne pe CommandLineTools).
- MacPorts python3.14 (/opt/local/bin) pentru scripturile de probă.

## Traseul de compilare (rețeta Work3 din Build C, kit extras din GoldenGate-C-to-D-Toolchain-v3-Local.py, SHA kit 8c2de7917340f643978c1cd79506071fce7646249e9d5803f45c45c8f92274b8)
1. `/usr/libexec/hao -- Xcode-27.2.app/Contents/Developer/usr/bin/xcodebuild -project <proiect>.xcodeproj -scheme … -destination platform=macOS,id=D3D69EC2-0000-0000-0000-000000000000 (My Mac) ARCHS=<x86_64|arm64|x86_64 arm64> ONLY_ACTIVE_ARCH=NO …`
2. Serviciul Swift Build 6.4.2 (swift-6.4.2-RELEASE, compilat nativ x86_64) prin SWBBUILDSERVICE_PATH și XCBBUILDSERVICE_PATH: ~/Developer/GoldenGateToolchain/Proba-SwiftBuild-Intel-4f0vg0uo/Din-surse/SwiftBuild-Surse-r9d7hkub/Proba-2/ServiceBuild/x86_64-apple-macosx/debug/SWBBuildServiceBundle. Procesul nativ a fost observat la fiecare build.
3. Compilatoare: clang, clang++, swiftc din XcodeDefault.xctoolchain (arm64, rulează prin HAO).
4. Linker: Apple ld din CLT (sha256 07d3d026b2241a7758cd5735d5c65b99a2868a5950a713e27f040b82d97d684e) prin wrapperele private link-driver/ld din directorul Unelte al fiecărui build (mod `validated-apple-linker`).
5. Verificare: BUILD SUCCEEDED, arhitecturile reale (lipo) = cele cerute, procesul serviciului nativ observat, produsul executat (slice-ul x86_64 nativ; ARM64 prin HAO), AppKit doar compilat și verificat (neexecutat).

## Nu acoperă
SwiftPM (`swift build`, `xcodebuild` pe pachet Swift), Command-B din GUI, release builds. Acestea rămân deschise.

## Dependențe a căror modificare cere rerulare
libhao.dylib, serviciul Swift Build din ~/Developer/GoldenGateToolchain, linkerul CLT, Xcode-27.2.app. Fără schimbări în ele, matricea nu se repetă.

#!/bin/bash
# Pe Mac-ul de pe care se da comanda (are Xcode-ul cu care a fost facut HAO): construieste libhao_identity cu GG-CORE-PLUGIN-HOST-ARM r1. libhao nu se schimba, deci cache-urile raman bune.
#   construieste.sh DOSAR_KIT DOSAR_LUCRU SUMA_INSTALATA     Rezultatul: DOSAR_LUCRU/nou/libhao_identity.dylib si programele de proba
# Intai face din nou biblioteca de acum, nemodificata: trebuie sa iasa exact cea instalata pe calculatorul tinta.
set -u; export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C; umask 022; unset TEST_SWITCHES MAPPED_AOT_TRIAL SURVEY VALUE_PROFILE B MACOS_MIN HAO_LIBDIR
K="$1"; W="$2"; V="$3"; stop() { echo "OPRIT la construire: $*"; echo GG_CONSTRUIT=FAIL; exit 1; }
sha() { shasum -a 256 "$1" | cut -d' ' -f1; }; I=build/libhao_identity.dylib
mkdir -p "$W/s" "$W/nou" "$W/p" "$W/tmp" && tar -xpf "$K/sursa-78c9dd31.tar.gz" -C "$W/s" && cd "$W/s" || stop "sursa nu se desface"; export TMPDIR="$W/tmp"
make $I > "$W/baza.log" 2>&1 || { tail -5 "$W/baza.log"; stop "biblioteca de acum nu se construieste"; }
[ "$(sha $I)" = "$V" ] || stop "sursa nu da biblioteca instalata pe Mac-ul tinta ($(sha $I | cut -c1-16) fata de $(echo "$V" | cut -c1-16))"
cp $I "$W/baza.dylib"; echo "  sursa si uneltele dau exact biblioteca instalata: DA"
cp "$K/plugin_host.inc" src/ && patch -s -p1 < "$K/GG-PLUGIN-HOST-r1-26c62.patch" && touch src/process_identity.c || stop "completarea nu se aplica"
rm -f $I   # make-ul lui Apple compara orele la secunda: fara asta, biblioteca facuta in aceeasi secunda pare gata
make $I > "$W/nou.log" 2>&1 || { grep -E 'error' "$W/nou.log" | head -8; stop "biblioteca completata nu se compileaza"; }
grep -E 'warning' "$W/nou.log" | grep -v deprecated | head -5; ! cmp -s "$W/baza.dylib" $I || stop "completarea nu a schimbat biblioteca"
codesign --verify --strict $I && cp $I "$W/nou/" || stop "semnatura bibliotecii noi nu e buna"
cd "$W/p" || stop "dosarul de proba"
# porneste: program ARM care porneste alt program cu posix_spawnp, ca SwiftPM.   cine: program universal care spune ce felie a pornit.
printf '#include <spawn.h>\n#include <stdio.h>\n#include <sys/wait.h>\nextern char **environ;\nint main(int c,char **v){pid_t p;int s;(void)c;int r=posix_spawnp(&p,v[1],0,0,v+1,environ);if(r){printf("spawn %%d\\n",r);return 99;}waitpid(p,&s,0);return WIFEXITED(s)?WEXITSTATUS(s):98;}\n' > porneste.c
printf '#include <stdio.h>\n#include <stdlib.h>\n#include <string.h>\nint main(int c,char **v){(void)c;puts(sizeof(void*)==8 &&\n#ifdef __arm64__\n1?"ARM":"?"\n#else\n1?"INTEL":"?"\n#endif\n);char *d=getenv("DYLD_FRAMEWORK_PATH");printf("%%s %%s\\n",strrchr(v[0],47)?strrchr(v[0],47)+1:v[0],d?"cu_drum":"fara_drum");return 0;}\n' > cine.c
printf '#import <XCTest/XCTest.h>\n@interface GGT : XCTestCase\n@end\n@implementation GGT\n- (void)testA { XCTAssertEqual(40+2, 42); }\n@end\n' > t.m
PD="$(xcrun --sdk macosx --show-sdk-platform-path)/Developer"; C="xcrun --sdk macosx clang -mmacosx-version-min=14.0"
$C -arch arm64 porneste.c -o porneste && $C -arch arm64 -arch x86_64 cine.c -o cine && codesign -f -s - porneste cine 2>/dev/null || stop "programele de proba nu se compileaza"
for a in arm64 x86_64; do mkdir -p $a/t.xctest/Contents/MacOS
  printf '<?xml version="1.0" encoding="UTF-8"?><plist version="1.0"><dict><key>CFBundleExecutable</key><string>t</string><key>CFBundleIdentifier</key><string>gg.t</string><key>CFBundlePackageType</key><string>BNDL</string></dict></plist>' > $a/t.xctest/Contents/Info.plist
  $C -arch $a -bundle -fobjc-arc -F"$PD/Library/Frameworks" -L"$PD/usr/lib" -framework XCTest -framework Foundation t.m -o $a/t.xctest/Contents/MacOS/t && codesign -f -s - $a/t.xctest 2>/dev/null || stop "pachetul de proba nu se compileaza"; done
echo "  biblioteca noua: $(sha "$W/nou/libhao_identity.dylib" | cut -c1-16)"; echo GG_CONSTRUIT=PASS

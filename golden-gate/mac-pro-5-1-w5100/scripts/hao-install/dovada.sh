#!/bin/bash
# Pe Mac-ul tinta, fara root, fara nicio scriere in sistem: HAO-ul instalat si cel nou, pornite separat, apoi "swift test" intreg cu cel nou.
set -u; export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C; A="$(cd "$(dirname "$0")" && pwd -P)"; RAU=0; L=/usr/lib/hao
mkdir -p "$A/acum" && cp /usr/libexec/hao $L/libhao.dylib $L/libhao_identity.dylib "$A/acum/" && cp /usr/libexec/hao $L/libhao.dylib "$A/nou/" && chmod 755 "$A"/acum/* "$A"/nou/* || { echo GG_DOVADA=FAIL; exit 1; }
real() { perl -MCwd=realpath -e 'print realpath($ARGV[0])' "$1"; }
PD="$(xcrun --sdk macosx --show-sdk-platform-path)/Developer"; X=$(xcrun --sdk macosx --find xctest)
rul() { local s=$1 p w r; shift; "$@" > "$A/o.txt" 2>&1 </dev/null & p=$!; ( sleep $s; kill -9 $p ) >/dev/null 2>&1 & w=$!; wait $p; r=$?; pkill -P $w 2>/dev/null; kill $w 2>/dev/null; wait $w 2>/dev/null; return $r; }
# HAO PROGRAM_ARM ARGUMENTE: programul ARM pornit cu HAO-ul dat, cu drumurile lui Xcode, ca din "swift test"
cu() { local h="$1" q; q=$(real "$2"); shift 2; HAO_ROUTED_PATH="$q" HAO_ROUTED_ARGV0="$q" HAO_ROUTED_DYLD_0="DYLD_FRAMEWORK_PATH=$PD/Library/Frameworks" HAO_ROUTED_DYLD_1="DYLD_LIBRARY_PATH=$PD/usr/lib" rul 120 "$h" "$q" "$@"; }
vezi() { if [ "$2" = "$3" ]; then echo "  $1: BUN"; else RAU=1; echo "  $1: RAU"; tail -8 "$A/o.txt" | cut -c1-400; fi; }
P="$A/p"; T="Executed 1 test, with 0 failures"; are() { grep -q "$T" "$A/o.txt" && echo da || echo nu; }; fel() { grep -v '^hao' "$A/o.txt" | tr '\n' ' ' | sed 's/ $//'; }
cu "$A/acum/hao" "$P/porneste" "$X" "$P/arm64/t.xctest"; vezi "HAO-ul instalat nu ruleaza testele ARM (defectul)" "$(are)" nu
cu "$A/nou/hao" "$P/porneste" "$X" "$P/arm64/t.xctest"; r=$?; vezi "HAO-ul nou le ruleaza" "$(are) $r" "da 0"
cu "$A/nou/hao" "$P/porneste" "$X" "$P/x86_64/t.xctest"; r=$?; vezi "testele Intel merg ca inainte" "$(are) $r" "da 0"
cu "$A/nou/hao" "$P/porneste" "$P/cine" "$P/arm64/t.xctest"; vezi "program universal, pachet numai ARM: porneste ARM" "$(fel)" "ARM cine cu_drum"
cu "$A/nou/hao" "$P/porneste" "$P/cine" "$P/x86_64/t.xctest"; vezi "program universal, pachet Intel: ramane Intel" "$(fel)" "INTEL cine cu_drum"
cu "$A/nou/hao" "$P/porneste" "$P/cine"; vezi "program universal, fara pachet: ramane Intel" "$(fel)" "INTEL cine cu_drum"
[ $RAU = 0 ] || { echo GG_DOVADA=FAIL; exit 1; }
echo "  acum swift test intreg cu HAO-ul nou, separat de sistem (5-10 minute)"
S=$(xcrun --sdk macosx --find swift-test); q=$(real "$S"); . "$A/pachet.sh"; pachet "$A/k" || { echo GG_DOVADA=FAIL; exit 1; }
cd "$A/k" && export TMPDIR="$A/tmp" SDKROOT="$(xcrun --sdk macosx --show-sdk-path)"; # exact ca pornirea din nucleu: "hao -- program", cu numele swift-test (acelasi fisier serveste si swift-package, dupa nume)
OBJC_DISABLE_TAG_OBFUSCATION=YES HAO_ROUTED_PATH="$q" HAO_ROUTED_ARGV0="$S" rul 1500 "$A/nou/hao" -- "$S" --cache-path "$A/cache"; r=$?
judeca "$A/o.txt" $r && echo GG_DOVADA=PASS || echo GG_DOVADA=FAIL

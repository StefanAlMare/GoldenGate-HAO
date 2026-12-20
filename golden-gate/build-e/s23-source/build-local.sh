#!/bin/bash
# Compile only fresh research outputs produced by replay.py, never install or load them.
set -euo pipefail
[[ $# -ge 1 && $# -le 2 ]] || { echo "usage: bash build-local.sh REPLAY_OUTPUT [runtime|identity|both]" >&2; exit 2; }
cd "$1"
[[ -d L17/src && -f identity/src/native_bundle_identity.gg.c ]]
part=${2:-both}
[[ "$part" =~ ^(runtime|identity|both)$ ]] || exit 2
unset TEST_SWITCHES SURVEY MAPPED_AOT_TRIAL HAO_EXTRA_MK VALUE_PROFILE
sdk=$(xcrun --sdk macosx --show-sdk-path)
xcrun --sdk macosx --show-sdk-version
xcrun clang --version
if [[ $part != identity ]]; then (
    cd L17
    [[ ! -e build ]]
    make -j4 CC="xcrun --sdk macosx clang" MACOS_MIN=27.0 \
      'REPRO=-ffile-prefix-map="$(CURDIR)"=.' 'OSO=-Wl,-oso_prefix,"$(CURDIR)/"' build/libhao.dylib
    codesign --verify --strict build/libhao.dylib
    shasum -a 256 build/libhao.dylib
); fi
if [[ $part != runtime ]]; then (
    cd identity
    mkdir obj
    flags=(-arch x86_64 -isysroot "$sdk" -mmacosx-version-min=27.0 -march=x86-64-v2 -O2
        -Wall -Wextra -Wno-unused-parameter -Wno-missing-field-initializers -I ../L17/include -I src)
    for name in process_identity oslog native_bundle_identity.gg; do
        xcrun clang "${flags[@]}" -c "src/$name.c" -o "obj/$name.o"
    done
    xcrun clang "${flags[@]}" -dynamiclib -install_name @rpath/libhao_identity.dylib \
        -Wl,-not_for_dyld_shared_cache obj/process_identity.o obj/oslog.o obj/native_bundle_identity.gg.o \
        -lobjc -framework IOKit -Wl,-U,_hao_cli_routed_start_version -o libhao_identity.dylib
    codesign -s - -f libhao_identity.dylib
    codesign --verify --strict libhao_identity.dylib
    shasum -a 256 libhao_identity.dylib
); fi

#!/bin/bash
# CORE2 C2-04: builds the P5 kit (AOT on Penryn) from a Penryn build directory.
#   gg_c2_kit_p5.sh BUILD_DIR IVY_BUILD_DIR KIT_DIR
# BUILD_DIR: C2-03/build/macos-26.0 (release; the probe) or C2-03/build-test/macos-26.0 (iMac self-test).
# The caches are made here with BUILD_DIR's hao, so their generator is the kit's libhao.
set -eu
B=$(cd "$1" && pwd); IVY=$(cd "$2" && pwd); K=$3
G=$(cd "$(dirname "$0")/.." && pwd); R=$G/../C2-02/hao-runtime-penryn
export SDKROOT=/Applications/Xcode.app/Contents/Developer/Platforms/MacOSX.platform/Developer/SDKs/MacOSX26.5.sdk
CF=(-arch x86_64 -mmacosx-version-min=26.0 -march=penryn -include "$G/../C2-01/shim/gg_c2_sdk26_shim.h" -std=gnu11 -DHAO_PROFILE_PENRYN -I"$R/include" -mcx16)
rm -rf "$K"; mkdir -p "$K/p5" "$K/guest" "$K/caches/base" "$K/caches/host" "$K/caches/ivy"
cp "$B/hao" "$B/libhao.dylib" "$B/libhao_identity.dylib" "$B/libhao_swift_compat.dylib" "$K/p5/"
clang "${CF[@]}" -O1 -o "$K/p5/test_jitlock" "$R/tests/host/jitlock.c" -L"$B" -lhao -Wl,-rpath,@executable_path
clang "${CF[@]}" -O1 -o "$K/p5/gg_c2_policy" "$G/probe-src/gg_c2_policy_lab.c" "$B/libhaocore.a"
clang "${CF[@]}" -O2 -I"$R/src" -o "$K/p5/gg_c2_cpu_profile" "$G/probe-src/gg_c2_cpu_profile_lab.c" "$B/stubs_oracle.o" "$B/libhaocore.a"
cp "$G/../C2-02/kit/guest/gg_c2_guest_smoke" "$G/../C2-02/kit/guest/gg_c2_guest_atomic16" "$G/probe-src/gg_c2_guest_ro16" "$K/guest/"
for f in "$K"/p5/*; do   # no path of this machine: libraries beside the executable
  for r in $(otool -l "$f" | awk '/cmd LC_RPATH/{getline; getline; print $2}'); do
    case $r in @executable_path|@loader_path) ;; *) install_name_tool -delete_rpath "$r" "$f" 2>/dev/null ;; esac
  done
  case $f in *.dylib) ;; *) otool -l "$f" | grep -q "path @executable_path" || install_name_tool -add_rpath @executable_path "$f" 2>/dev/null || true ;; esac
  codesign -s - -f "$f" 2>/dev/null
done
chmod 700 "$K/caches"/*
for g in "$K"/guest/*; do
  "$K/p5/hao" --aot --cpu=baseline --cache "$K/caches/base" "$g" >/dev/null
  env -u HAO_CPU_FEATURES "$K/p5/hao" --aot --cache "$K/caches/host" "$g" >/dev/null
  "$IVY/hao" --aot --cache "$K/caches/ivy" "$g" >/dev/null
done
chmod 600 "$K"/caches/*/*.aot
( cd "$K" && find . -type f ! -name MANIFEST.sha256 | sed 's|^\./||' | sort | xargs shasum -a 256 > MANIFEST.sha256 )
otool -l "$K/p5/hao" "$K/p5/test_jitlock" | grep -A2 LC_RPATH | grep " path " | sort | uniq -c
ls -l "$K"/caches/*/ | grep -c "\.aot"

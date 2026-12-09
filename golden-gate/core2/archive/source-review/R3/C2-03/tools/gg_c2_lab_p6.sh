#!/bin/bash
# CORE2 P6 lab: Objective-C and Swift guests (upstream tests/guest and tests/objc sources) built for arm64e.
# No Apple silicon here, so the reference is the Ivy (default) profile on this iMac: upstream e0422273 plus
# the varsniff fix 730f6a4 (C2-03/build-ref), because the iMac loads the x86_64h dyld cache, whose variadic
# methods save XMM registers with VEX moves the upstream decoder missed (GG-C2-ISS-026). The Penryn runtime
# (TEST_SWITCHES build, HAO_CPU_FEATURES=0) must print the same stdout and exit status under the JIT, --interp
# and an AOT cache, with nothing unguarded. On an x86_64h host it needs 730f6a4 too (GG_C2_PEN=...).
#   [GG_C2_REF=hao] [GG_C2_PEN=hao] gg_c2_lab_p6.sh build|run|all
set -u
G2=$(cd "$(dirname "$0")/.." && pwd); R=$G2/../C2-02/hao-runtime-penryn; TG=$R/tests/guest; TO=$R/tests/objc
LAB=$G2/build/lab6; G=$LAB/g
IVY=${GG_C2_REF:-$G2/build-ref/macos-26.0/hao}; PEN=${GG_C2_PEN:-$G2/build-test/macos-26.0/hao}
export SDKROOT=/Applications/Xcode.app/Contents/Developer/Platforms/MacOSX.platform/Developer/SDKs/MacOSX26.5.sdk
TGT=26.0
X86="-Xarch_x86_64 -march=penryn"
sign() { codesign -s - -f "$@" 2>/dev/null; }
build() {
  rm -rf "$G"; mkdir -p "$G"; cd "$G" || exit 1
  : > PROGRAMS.tsv
  add() { printf '%s\t%s\t%s\t%s\n' "$1" "$2" "${3:--}" "${4:--}" >> PROGRAMS.tsv; }   # name binary env args
  # --- Swift
  swiftc -O -target arm64e-apple-macos$TGT -o keypath "$TG/keypath.swift" && sign keypath && add keypath keypath
  for o in O Onone; do
    clang -arch arm64e -mmacosx-version-min=$TGT -O1 -dynamiclib -install_name @rpath/libdyncastlate.dylib -o libdyncastlate.dylib "$TG/dyncast-late.c" 2>/dev/null
    swiftc -$o -parse-as-library -target arm64e-apple-macos$TGT -o dyncast-$o "$TG/dyncast.swift" && sign dyncast-$o && add dyncast-$o dyncast-$o
    swiftc -$o -parse-as-library -target arm64e-apple-macos$TGT -o asyncnil-$o "$TG/asyncnil.swift" && sign asyncnil-$o && add asyncnil-$o asyncnil-$o
  done
  rm -f libdyncastlate.dylib
  LS="-Xfrontend -enable-layout-string-value-witnesses -Xfrontend -enable-layout-string-value-witnesses-instantiation"
  swiftc -O $LS -target arm64e-apple-macos$TGT -o swiftmeta "$TG/swiftmeta.swift" && sign swiftmeta && add swiftmeta swiftmeta
  swiftc -O -target arm64e-apple-macos$TGT -o f16desc "$TG/float16-description.swift" && sign f16desc && add f16desc f16desc
  for s in "$TG"/async-[0-9]*.swift; do
    t=$(basename "$s" .swift); lf=()
    lib=$(sed -n 's/.*hao-lib: \([^ ]*\.swift\).*/\1/p' "$s" | head -1)
    if [ -n "$lib" ]; then
      mod=$(basename "$lib" .swift)
      if [ ! -f lib$mod.dylib ]; then
        for a in x86_64 arm64e; do
          xc=(); [ $a = x86_64 ] && xc=(-target-cpu penryn)
          swiftc -target $a-apple-macos$TGT ${xc[@]+"${xc[@]}"} -Onone -parse-as-library -emit-library -module-name "$mod" \
            -emit-module -emit-module-path "$mod.$a/$mod.swiftmodule" -Xlinker -install_name -Xlinker "@rpath/lib$mod.dylib" \
            -o "lib$mod.$a.dylib" "$TG/$lib" || continue 2
        done
        lipo -create -output lib$mod.dylib lib$mod.x86_64.dylib lib$mod.arm64e.dylib && rm -f lib$mod.x86_64.dylib lib$mod.arm64e.dylib && sign lib$mod.dylib
      fi
      lf=(-I "$mod.arm64e" -L . -l"$mod" -Xlinker -rpath -Xlinker @executable_path)
    fi
    swiftc -target arm64e-apple-macos$TGT -Onone ${lf[@]+"${lf[@]}"} -o "$t" "$s" 2>"$t.build.log" && sign "$t" && add "$t" "$t" HAO_NATIVE_APP_LIBS=1 || echo "build $t failed: $(grep -m1 error "$t.build.log")"
    rm -f "$t.build.log"
  done
  rm -rf ./*.x86_64 ./*.arm64e 2>/dev/null; find . -name '*.swiftmodule' -prune -exec rm -rf {} + 2>/dev/null; rm -rf ./*.arm64e ./*.x86_64
  # --- Objective-C
  # objcmeta with its weakly linked library present. Upstream's other case (the library missing, a superclass
  # from it) aborts with "Attempt to use unknown class" under the upstream Ivy runtime on this iMac too: left out.
  clang -arch arm64e -arch x86_64 $X86 -mmacosx-version-min=$TGT -dynamiclib -O1 -framework Foundation -install_name @rpath/libomabsent.dylib -o libomabsent.dylib "$TO/objcabsent.m" && sign libomabsent.dylib
  clang -arch arm64e -mmacosx-version-min=$TGT -O1 -fno-objc-arc -I"$TO" -framework Foundation -Wl,-weak_library,libomabsent.dylib -Wl,-rpath,@executable_path -o objcmeta "$TO/objcmeta.m" && sign objcmeta && add objcmeta objcmeta
  clang -arch arm64e -mmacosx-version-min=$TGT -dynamiclib -O1 -fno-objc-arc -framework Foundation -install_name @rpath/libomproto.dylib -o libomproto.dylib "$TO/objcprotolib.m" && sign libomproto.dylib
  clang -arch arm64e -mmacosx-version-min=$TGT -O1 -fno-objc-arc -framework Foundation -Wl,-rpath,@executable_path -o objcproto "$TO/objcproto.m" libomproto.dylib && sign objcproto && add objcproto objcproto
  clang -arch arm64e -mmacosx-version-min=$TGT -O1 -o noswift "$TO/noswift.c" && sign noswift && add noswift noswift
  clang -arch x86_64 -arch arm64e $X86 -mmacosx-version-min=$TGT -O1 -fobjc-arc -dynamiclib -framework Foundation -install_name @rpath/libobjcimphelper.dylib -o libobjcimphelper.dylib "$TG/objcimphelper.m" && sign libobjcimphelper.dylib
  clang -arch arm64e -mmacosx-version-min=$TGT -O1 -fobjc-arc -I"$TG" -framework Foundation -L. -lobjcimphelper -Wl,-rpath,@executable_path -o objcimp "$TG/objcimp.m" && sign objcimp
  for sec in getimp method methodfor replace gated nilfirst exchange block blocksig; do add objcimp-$sec objcimp HAO_NATIVE_APP_LIBS=1 $sec; done
  clang -arch x86_64 -arch arm64e $X86 -mmacosx-version-min=$TGT -dynamiclib -O1 -fblocks -I"$TG" -install_name @rpath/libblockhelper.dylib -o libblockhelper.dylib "$TG/blockhelper.c" && sign libblockhelper.dylib
  clang -arch arm64e -mmacosx-version-min=$TGT -O1 -fobjc-arc -I"$TG" -framework Foundation -L. -lblockhelper -Wl,-rpath,@executable_path -o blocks2 "$TG/blocks2.m" && sign blocks2 && for k in 1 2 3 4 6; do add blocks2-t$k blocks2 HAO_NATIVE_APP_LIBS=1 $k; done
  clang -arch arm64e -mmacosx-version-min=$TGT -O1 -o blocks "$TG/blocks.c" && sign blocks && add blocks blocks
  clang -arch x86_64 -arch arm64e $X86 -mmacosx-version-min=$TGT -dynamiclib -O1 -fobjc-arc -I"$TG" -framework Foundation -install_name @rpath/libbfhelper.dylib -o libbfhelper.dylib "$TG/bfhelper.m" && sign libbfhelper.dylib
  clang -arch arm64e -mmacosx-version-min=$TGT -O1 -fobjc-arc -I"$TG" -framework Foundation -L. -lbfhelper -Wl,-rpath,@executable_path -o bitfields "$TG/bitfields.m" && sign bitfields && add bitfields bitfields HAO_NATIVE_APP_LIBS=1
  # blocks2 section 5 segfaults (objc_opt_respondsToSelector) under the upstream Ivy runtime on this iMac too: left out
  echo "programs: $(wc -l < PROGRAMS.tsv)"
}
runone() {  # out-prefix hao-and-mode... : program from the current PROGRAMS.tsv line ($nm $bin $env $args)
  local o=$1; shift
  local e=(); [ "$env" != - ] && e=($env); local a=(); [ "$args" != - ] && a=($args)
  ( cd "$G" && env ${e[@]+"${e[@]}"} HAO_GG_C2_STATS=1 "$@" "./$bin" ${a[@]+"${a[@]}"} >"$o.raw" 2>"$o.err"; echo $? >"$o.rc" )
  sed -E 's/0x[0-9a-f]{8,}/0xADDR/g' "$o.raw" >"$o.out"   # heap and image addresses differ from run to run
}
run() {
  local W=$LAB/w; rm -rf "$W"; mkdir -p "$W/aot"; chmod 700 "$W/aot"
  while IFS=$'\t' read -r nm bin env args; do
    [ -f "$W/aot/.$bin" ] || { HAO_CPU_FEATURES=0 "$PEN" --aot --cache "$W/aot" "$G/$bin" >/dev/null 2>&1; touch "$W/aot/.$bin"; }
    runone "$W/$nm.ref" env HAO_NO_AOT=1 "$IVY"
    runone "$W/$nm.ref2" env HAO_NO_AOT=1 "$IVY"
    runone "$W/$nm.jit" env HAO_NO_AOT=1 HAO_CPU_FEATURES=0 "$PEN"
    runone "$W/$nm.interp" env HAO_NO_AOT=1 HAO_CPU_FEATURES=0 "$PEN" --interp
    runone "$W/$nm.aot" env HAO_CACHE="$W/aot" HAO_VERBOSE=1 HAO_CPU_FEATURES=0 "$PEN"
    r=$(cat "$W/$nm.ref.rc"); st=""
    stable=SAME; { cmp -s "$W/$nm.ref.out" "$W/$nm.ref2.out" && [ "$(cat "$W/$nm.ref2.rc")" = "$r" ]; } || stable=UNSTABLE
    for m in jit interp aot; do
      if [ "$(cat "$W/$nm.$m.rc")" = "$r" ] && cmp -s "$W/$nm.ref.out" "$W/$nm.$m.out"; then st="$st $m=SAME"; else st="$st $m=DIFF"; fi
    done
    grep -q "AOT cache .* loaded" "$W/$nm.aot.err" || st="$st (aot-not-loaded)"
    ung=$(cat "$W/$nm".{jit,interp,aot}.err | grep -o 'emit_unguarded=[0-9]*' | sort -u | tr '\n' ' ')
    dec=$(grep -o 'jit_declined=[0-9]*' "$W/$nm.jit.err" | head -1)
    printf '%-26s rc=%-3s lines=%-6s ref:%s%s | %s %s\n' "$nm" "$r" "$(wc -l < "$W/$nm.ref.out" | tr -d ' ')" "$stable" "$st" "$ung" "$dec"
  done < "$G/PROGRAMS.tsv"
}
case ${1:-all} in build) build ;; run) run ;; all) build && run ;; esac

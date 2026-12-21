#!/bin/bash
# MBP91 - compileaza garda r4 (varianta de cache + varianta de proba) si ruleaza testul de logica. Doar pe Mac Pro, fara cache, fara instalare.
# Folosire: gg_s5_test.sh IESIRE R3_DYLIB
set -u; S="$(cd "$(dirname "$0")" && pwd)"; O="$1"; R3="$2"; PY=/opt/local/bin/python3.14; mkdir -p "$O" || exit 1
n=0; ok(){ echo "PASS  $*"; }; ko(){ echo "FAIL  $*"; n=$((n+1)); }
CF=(-arch x86_64 -mmacosx-version-min=13.0 -O2 -Wall -Wextra -Werror -fvisibility=hidden -dynamiclib -install_name /usr/lib/hao/libGGAVCGuard.dylib -Wl,-not_for_dyld_shared_cache -Wl,-reproducible)
for k in a b; do mkdir -p "$O/$k"; cp "$S/gg_avc_groupguard_cache.c" "$S/live_libsystem.h" "$O/$k/"; (cd "$O/$k" && xcrun clang "${CF[@]}" gg_avc_groupguard_cache.c -lobjc -o libGGAVCGuard.dylib && codesign -f -s - -i ro.goldengate.avcguard --timestamp=none libGGAVCGuard.dylib 2>/dev/null) || ko "compilare $k"; done
L="$O/a/libGGAVCGuard.dylib"
cmp -s "$L" "$O/b/libGGAVCGuard.dylib" && ok "doua compilari identice: $(shasum -a 256 "$L" | cut -c1-64)" || ko "compilarile difera"
echo "INFO  $(dwarfdump --uuid "$L" | awk '{print $2}')  $(stat -f %z "$L") B"
[ "$(nm -gU "$L" | awk '{print $3}' | sort | tr '\n' ' ')" = "_gg_avc_cache_neg _gg_avc_cache_setup " ] && ok "exporta exact cele doua functii" || ko "exporturi: $(nm -gU "$L")"
[ "$(otool -L "$L" | tail -n +3 | awk '{print $1}' | sort | tr '\n' ' ')" = "/usr/lib/libSystem.B.dylib /usr/lib/libobjc.A.dylib " ] && ok "dependente: doar libobjc si libSystem" || ko "dependente: $(otool -L "$L")"
B=$(otool -l "$L" | awk '$1=="sectname"{print $2}' | grep -E '^(__thread_|__mod_init|__init_off|__objc_|__interpose|__cfstring)' | tr '\n' ' '); [ -z "$B" ] && ok "fara constructor, __thread, entitati Objective-C sau interpunere" || ko "sectiuni nepermise: $B"
(cd "$O/a" && xcrun clang "${CF[@]}" -DGG_AVC_TEST gg_avc_groupguard_cache.c -lobjc -o ../proba.dylib) || ko "varianta de proba"
mkdir -p "$O/bin"; (cd "$S" && xcrun clang -arch x86_64 -O1 -w -o "$O/bin/avconferenced" gg_s5_test.c -framework Foundation -lobjc) || { ko "testul nu se compileaza"; echo "GG_S5_TEST=FAIL $n"; exit 1; }
T="$O/bin/avconferenced"
for m in sim refuz-conv refuz-tip refuz-accesoriu refuz-proces real; do echo "== $m"; "$T" $m "$O/proba.dylib" "$PY" "$S/gg_s5_salt.py" > "$O/$m.txt" 2>&1; r=$?; cat "$O/$m.txt"; [ $r = 0 ] || ko "$m (cod $r)"; done
echo "== comparatie r3 / r4"; "$T" rand-r3 "$R3" > "$O/rand-r3.txt" 2>"$O/rand-r3.err" & p=$!; "$T" rand-r4 "$O/proba.dylib" "$PY" "$S/gg_s5_salt.py" > "$O/rand-r4.brut" 2>&1; q=$?; wait $p; [ $? = 0 ] && [ $q = 0 ] || ko "negocierile aleatoare nu au rulat"
sed '1,/^--$/d' "$O/rand-r4.brut" > "$O/rand-r4.txt"
[ "$(wc -l < "$O/rand-r3.txt" | tr -d ' ')" = 20000 ] && cmp -s "$O/rand-r3.txt" "$O/rand-r4.txt" && ok "20000 de negocieri aleatoare: r3 si r4 dau rezultate identice ($(tail -1 "$O/rand-r3.txt" | awk '{print $NF}') grupuri omise)" || ko "r3 si r4 difera"
[ $n = 0 ] && echo "GG_S5_TEST=PASS" || echo "GG_S5_TEST=FAIL $n"

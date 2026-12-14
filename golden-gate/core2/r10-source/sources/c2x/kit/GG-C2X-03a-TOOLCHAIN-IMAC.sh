#!/bin/bash
# GG-C2X-03a (= GG-C2-72, portat pe C2N-B: known_hosts C2N-B, rapoarte C2X, SDK-ul curent al CLT-ului iMac) · CORE2 · toolchain Intel nativ, admitere izolată · rulat pe iMac, cu P5Q pornit în GOLDEN. Fără sudo, ~10–15 min.
# CLT-ul de pe Golden e doar arm64 și rulează tradus prin HAO (GG-C2-68: Swift >900 s). Aici: copia CLT 26.6 a iMac-ului (universală, deja calificată
# pe iMac; feliile x86_64 clang/swift-frontend/ld fără SSE4.2/POPCNT) în ~/Developer/GG-C2-TC pe Golden, folosită doar prin căi explicite.
# Fără xcode-select, fără scrieri în /Library sau /Applications, CLT-ul Golden neatins. Fiecare comandă: timeout pe tot grupul de procese, ieșire nebufferată.
# Etapa A (C, C++, ObjC) trebuie să treacă înainte de etapa B (Swift). La FAIL copia se șterge; la PASS rămâne ca toolchain izolat.
set -u; T=gg-user@192.0.2.10; R=$(cd "$(dirname "$0")/.." && pwd)/rapoarte; st=$(date +%Y%m%d-%H%M%S); mkdir -p "$R"; OUT=$R/toolchain72-$st.txt
CLT=/Library/Developer/CommandLineTools
CP=${GG_CP:-$(mktemp -u /tmp/gg-c2x-ssh.XXXXXX)}; O=(-o ConnectTimeout=60 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=30m -o ServerAliveInterval=30 -o UpdateHostKeys=no -o UserKnownHostsFile=$HOME/.ssh/known_hosts_gg_c2nb_p5q -o StrictHostKeyChecking=accept-new)
fin(){ [[ -n ${GG_CP:-} ]] && return; ssh "${O[@]}" -O exit $T >/dev/null 2>&1; rm -f "$CP"; }; trap fin EXIT
exec > >(tee "$OUT") 2>&1
echo "[$(date +%T)] conectare la Golden (parola contului)"
v=$(ssh "${O[@]}" $T 'sw_vers -buildVersion') || { echo 'OPRIT: conectarea.'; echo GG_C2_72=FAIL; exit 1; }
[[ $v == 26B131 ]] || { echo 'OPRIT: P5Q nu e în Golden.'; echo GG_C2_72=FAIL; exit 1; }
CV=$(pkgutil --pkg-info=com.apple.pkg.CLTools_Executables | awk '/version/{print $2}'); CS=$(shasum -a 256 "$CLT/usr/bin/clang" | cut -c1-16); SS=$(shasum -a 256 "$CLT/usr/bin/swift-frontend" | cut -c1-16)
echo "[$(date +%T)] trimit CLT $CV de pe iMac (usr + SDK-ul curent, ~1,5 GB) în ~/Developer/GG-C2-TC"
ssh "${O[@]}" $T 'test -x ~/Developer/GG-C2-TC/CommandLineTools/usr/bin/clang && shasum -a 256 ~/Developer/GG-C2-TC/CommandLineTools/usr/bin/clang | cut -c1-16' | grep -qx "$CS" && echo "  copia există deja" || {
  ssh "${O[@]}" $T 'rm -rf ~/Developer/GG-C2-TC.part && mkdir -p ~/Developer/GG-C2-TC.part'
  SDKT=$(readlink /Library/Developer/CommandLineTools/SDKs/MacOSX.sdk); tar -C /Library/Developer -cf - CommandLineTools/usr CommandLineTools/Library/Developer "CommandLineTools/SDKs/${SDKT:-MacOSX.sdk}" CommandLineTools/SDKs/MacOSX.sdk 2>/dev/null \
    | ssh "${O[@]}" $T 'tar -C ~/Developer/GG-C2-TC.part -xf - && rm -rf ~/Developer/GG-C2-TC && mv ~/Developer/GG-C2-TC.part ~/Developer/GG-C2-TC' || { echo 'OPRIT: transferul.'; ssh "${O[@]}" $T 'rm -rf ~/Developer/GG-C2-TC.part'; echo GG_C2_72=FAIL; exit 1; }; }
echo "[$(date +%T)] admitere pe Golden"
ssh "${O[@]}" $T "CS=$CS SS=$SS bash -s" <<'G' 2>&1 | grep --line-buffered -v '^dyld'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
TC=~/Developer/GG-C2-TC/CommandLineTools; SDK=$TC/SDKs/MacOSX.sdk; W=$(mktemp -d ~/Developer/gg-c2-72.XXXXXX); r=$W/.ref; touch "$r"
XS0=$(xcode-select -p 2>/dev/null)
to(){ perl -e '$t=shift; $p=fork; if(!$p){setpgrp(0,0); exec @ARGV} $SIG{ALRM}=sub{kill -9,$p; exit 124}; alarm $t; waitpid $p,0; exit($?>>8)' "$@"; }
P=0; F=0; ok(){ echo "  PASS  $*"; P=$((P+1)); }; ko(){ echo "  FAIL  $*"; F=$((F+1)); }
tm(){ local s=$(perl -MTime::HiRes=time -e 'printf "%.1f",time'); to "$@"; local rc=$?; D=$(perl -MTime::HiRes=time -e "printf '%.1f',time-$s"); return $rc; }
cr(){ find ~/Library/Logs/DiagnosticReports /Library/Logs/DiagnosticReports -maxdepth 1 -name '*.ips' -newer "$r" 2>/dev/null | sed -E 's|.*/||' | grep -E '^(clang|ld|swift|swift-frontend|swift-driver|hello|cxx|objc)' | tr '\n' ' '; }
end(){ echo "  rapoarte noi de cădere ale uneltelor: ${1:-0}"; [[ $(xcode-select -p 2>/dev/null) == "$XS0" ]] && echo "  xcode-select neschimbat: $XS0"; rm -rf "${W:?}"
  echo "=== rezultat: PASS=$P FAIL=$F"; if (( F == 0 )); then echo "toolchain izolat păstrat: ~/Developer/GG-C2-TC (căi explicite, fără setări globale)"; echo GG_C2_72=PASS
  else rm -rf ~/Developer/GG-C2-TC; echo "copia toolchain ștearsă (zero urme)"; echo GG_C2_72=FAIL; fi; exit 0; }
echo "=== copia: clang $(shasum -a 256 $TC/usr/bin/clang | cut -c1-16) (iMac $CS) · swift-frontend $(shasum -a 256 $TC/usr/bin/swift-frontend | cut -c1-16) (iMac $SS)"
[[ $(shasum -a 256 $TC/usr/bin/clang | cut -c1-16) == "$CS" && $(shasum -a 256 $TC/usr/bin/swift-frontend | cut -c1-16) == "$SS" ]] && ok "copia identică cu iMac-ul" || { ko "copia diferă"; end; }
echo "   felii: $(lipo -archs $TC/usr/bin/clang) (rulează felia x86_64 nativ)"
echo "=== A. C, C++, ObjC (fiecare cu limită pe grupul de procese)"
tm 60 $TC/usr/bin/clang --version > $W/v.txt 2>&1 && ok "clang --version în ${D}s: $(head -1 $W/v.txt)" || { ko "clang --version (rc=$?, ${D}s)"; end "$(cr)"; }
printf '#include <stdio.h>\nint main(void){puts("c-ok");return 0;}\n' > $W/c.c
printf '#include <iostream>\n#include <vector>\nint main(){std::vector<int> v{1,2,3}; std::cout<<"cxx-ok "<<v.size()<<std::endl;}\n' > $W/x.cpp
printf '#import <Foundation/Foundation.h>\nint main(void){@autoreleasepool{NSLog(@"%%@",[@"objc-ok" uppercaseString]);}return 0;}\n' > $W/o.m
for t in "C:c.c:clang::c-ok" "C++:x.cpp:clang++::cxx-ok 3" "ObjC:o.m:clang:-framework Foundation:OBJC-OK"; do IFS=: read -r n s c fl e <<< "$t"
  tm 180 $TC/usr/bin/$c -arch x86_64 -isysroot $SDK -O2 $fl $W/$s -o $W/$n.bin > $W/b.txt 2>&1; rc=$?
  if (( rc == 0 )) && [[ $($W/$n.bin 2>&1 | tail -1) == *"$e"* ]]; then ok "$n: compilat și rulat în ${D}s"; else ko "$n: rc=$rc în ${D}s $(tail -2 $W/b.txt | tr '\n' ' ')"; fi; done
c=$(cr); [[ -z $c ]] || ko "căderi ale uneltelor: $c"
(( F == 0 )) || { echo "etapa A a picat: Swift nu se testează"; end "$c"; }
echo "=== B. Swift (admis după A)"
tm 120 $TC/usr/bin/swiftc --version > $W/sv.txt 2>&1 && ok "swiftc --version în ${D}s: $(head -1 $W/sv.txt)" || { ko "swiftc --version (rc=$?, ${D}s)"; end "$(cr)"; }
printf 'struct P { let n: String }\nlet a = [3,1,2].sorted().map { "\\($0)" }.joined(separator: ",")\nprint("swift-ok", P(n: a).n)\n' > $W/h.swift
tm 600 $TC/usr/bin/swiftc -sdk $SDK -target x86_64-apple-macos26.0 -O $W/h.swift -o $W/h.bin > $W/sb.txt 2>&1; rc=$?
if (( rc == 0 )) && [[ $($W/h.bin 2>&1) == "swift-ok 1,2,3" ]]; then ok "Swift: compilat și rulat în ${D}s"; else ko "Swift: rc=$rc în ${D}s $(tail -3 $W/sb.txt | tr '\n' ' ')"; fi
c=$(cr); [[ -z $c ]] || ko "căderi ale uneltelor: $c"
end "$c"
G
echo "raport: $OUT"

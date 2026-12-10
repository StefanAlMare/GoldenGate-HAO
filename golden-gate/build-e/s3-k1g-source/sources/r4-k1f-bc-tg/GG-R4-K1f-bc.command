#!/bin/bash
# GG-R4-K1f-bc — construiește pachetul R4 combinat OFFLINE pe iMac și îl probează PRIVAT pe MacBook (P13c).
#   Nimic instalat, nimic modificat în sistem, nicio parolă. WindowServer, macOS, OCLP, PSP, EFI, Cryptex: neatinse.
# Ce se construiește (un singur motor, un singur modul sursă în două imagini HAO):
#   K1f-bc  = K1f-tg (K1e c3d4a1cd + TexGuard.m, calificat ca 2e6543bc) + BufCoherence.m (GG-R4 BUFCOH r1, f7029790, prag 256 KiB,
#             GG-ISS-035) + 2 rânduri în KeplerHAO.m (declarația și apelul gg_bufcoh_install după garda de texturi).
#             Un fișier: /usr/lib/hao/libGGKeplerFramebuffer.dylib (procesele HAO armate).
#   Ingress R4 = WSG r2 (97dc51c7, instalat în 3E52E2F0; surse neschimbate) + ws_bufcoh.c (constructor DOAR în WindowServer
#             53B401F5, sincron, fără fire) + același BufCoherence.m. Un fișier: /usr/lib/hao/libGGMetalABIIngress.dylib.
#   O singură instalare pe proces: dacă modulul e deja armat de o imagine încărcată înainte, a doua deleagă (simbolul exportat).
#   pas 0 (≤30 s)  verificări: MacBook liber, Xcode/SDK, toate sursele cu sha-urile lor
#   pas 1 (≤3 min, iMac) construire: K1e și K1f-tg refăcute (reproductibilitate), K1f-bc; ingress r2 refăcut, ingress R4;
#                  verificări binare (exporturi, dependențe, constructori, importuri fără fire); tgtest, k1etest
#   pas 2 (≤12 min, MacBook) P13c: garda de texturi + regresia K1e cu K1f-bc; fixture-ul calificat P12 (p12.m/nv7.m/nv11.m,
#                  NESCHIMBATE) cu modulul din K1f-bc, din ingress-ul R4 și din amândouă în același proces
# Rezultat păstrat: ~/Desktop/Golden/GG-R4/K1f-bc/build/ (2 biblioteci + SHA256SUMS.txt). ZERO LEFTOVERS pe MacBook și în /tmp.
set -u
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
G="$HOME/Desktop/Golden"; D="$G/GG-R4"; S="$D/K1f-bc"; T="$D/K1f-tg"; TARGET="${1:-<user>@<lan-ip>}"; mkdir -p "$D/rapoarte"
C="$G/GG-METAL-KEPLER-R1-Candidat"; E="$G/GG-VREME-R1/K1e"
R2="$G/GG-FACETIME-R1/GG-WS-CA-DISPLAY-GUARD-R2/work-20261207-031621/r2"
BASIS="$G/GoldenGate-E-Login-ABI-R4-20261203-032612-61126/private-candidate"
STAMP=$(date +%Y%m%d-%H%M%S); OUT="$D/rapoarte/Raport-R4-K1f-bc-$STAMP.txt"; EV="$D/rapoarte/Dovezi-R4-K1f-bc-$STAMP.tgz"
CP="/tmp/gg-r4bc-%C"
SSH=(ssh -o ConnectTimeout=30 -o ServerAliveInterval=30 -o ServerAliveCountMax=40 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=30m "$TARGET")
L=$(mktemp -d /tmp/gg-r4bc.XXXXXX); trap 'rm -rf "$L"' EXIT
sha() { shasum -a 256 "$1" | awk '{print $1}'; }
initc() { otool -l "$1" | perl -ne '$s=$1 if /sectname (__mod_init_func|__init_offsets)/; if($s && /^\s+size (0x[0-9a-f]+)/){ $n+=hex($1)/($s eq "__init_offsets"?4:8); $s="" } END{print $n+0}'; }
read -r -d '' REMOTE <<'EOF'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
W="$HOME/Developer/GG-R4-BC"
echo "VIATA_BC $(date '+%F %T') pid $$"
cd "$W" || { echo "STOP: nu pot intra în $W"; echo GG_BC_REMOTE_END; exit 1; }
exec > >(while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done) 2>&1
t(){ perl -e 'my $s=shift; my $p=fork; if(!$p){setpgrp(0,0); exec @ARGV or exit 127} $SIG{ALRM}=sub{kill "KILL",-$p; exit 124}; alarm $s; waitpid $p,0; my $r=$?; exit(($r & 127) ? 128+($r & 127) : $r>>8)' "$@"; }
sig(){ case $1 in 124) echo "TIMEOUT";; 13[0-9]|14[0-9]) echo "semnal $(( $1-128 ))";; *) echo "rc=$1";; esac; }
fin(){ mkdir -p dovezi; cp -f *.out *.err out-*.txt err-*.txt build-*.err dovezi/ 2>/dev/null
  t 60 tar czf /tmp/gg-r4-bc-dovezi.tgz -C "$W" dovezi 2>/dev/null && echo "dovezi: $(du -k /tmp/gg-r4-bc-dovezi.tgz | cut -f1) KB"
  cd "$HOME"; rm -rf "$W"; echo GG_BC_REMOTE_END; exit 0; }
touch "$W/t0"; S0=$(date '+%F %T')
K="$W/libGGKeplerFramebuffer.dylib"; I="$W/libGGMetalABIIngress.dylib"
echo "=== pas 2: pe MacBook (≤12 min, automat)"
echo "sistem: $(sw_vers -productVersion) ($(sw_vers -buildVersion)); instalat acum: K1 $(shasum -a 256 /usr/lib/hao/libGGKeplerFramebuffer.dylib 2>/dev/null | cut -c1-12), ingress $(shasum -a 256 /usr/lib/hao/libGGMetalABIIngress.dylib 2>/dev/null | cut -c1-12)"
echo "probate (neinstalate): K1f-bc $(shasum -a 256 "$K" | cut -c1-12), ingress R4 $(shasum -a 256 "$I" | cut -c1-12)"
[ -x tgtest ] && [ -x tgtestc ] && [ -x k1etest ] && [ -f "$K" ] && [ -f "$I" ] && [ -f p12.m ] && [ -f bcshim.c ] || { echo "STOP: lipsesc fișierele probei"; fin; }
echo "--- 2a: garda de texturi cu K1f-bc (≤120 s; așteptat ca P13b: 21 PASS, singurul FAIL = randarea NVIDIA, limita programului de probă)"
s=$(date +%s); t 120 ./tgtest "$K" > tg.out 2> tg.err; r=$?
echo "programul: $(sig $r) în $(( $(date +%s)-s )) s"
grep -a -E '^TGT (PASS|FAIL|REZULTAT)' tg.out | sed 's/^TGT //' | cut -c1-200
echo "--- 2a': același tgtest, legat și de Cocoa/QuartzCore (ca p12, care desenează pe NVIDIA): încercare de a închide limita probei"
s=$(date +%s); t 120 ./tgtestc "$K" > tgc.out 2> tgc.err; r=$?
echo "programul: $(sig $r) în $(( $(date +%s)-s )) s"
grep -a -E '^TGT (FAIL|REZULTAT)|atașamente convertite' tgc.out | sed 's/^TGT //' | cut -c1-200
echo "--- 2b: regresia K1e cu K1f-bc (≤60 s)"
s=$(date +%s); t 60 ./k1etest "$K" > k1e.out 2> k1e.err; r=$?
echo "programul: $(sig $r) în $(( $(date +%s)-s )) s"
grep -a '^K1E REZULTAT' k1e.out | sed 's/^K1E /  /' | cut -c1-200
grep -a -i -E 'unrecognized|exception|abort|failed assertion' k1e.err | head -3 | cut -c1-200 | sed 's/^/  stderr: /'
echo "--- 2c: fixture-ul P12 NESCHIMBAT, legat de biblioteci prin bcshim.c (construit pe MacBook, ca în P12; ≤3 min)"
t 85 xcrun clang -c -fobjc-arc -O1 -Wno-deprecated-declarations -Wno-arc-performSelector-leaks -Dmain=nv7_main -o nv7.o nv7.m 2> build-nv7.err
t 85 xcrun clang -c -fobjc-arc -O1 -Wno-deprecated-declarations -Dmain=nv11_main -o nv11.o nv11.m 2> build-nv11.err
t 85 xcrun clang -c -fobjc-arc -O1 -Wno-deprecated-declarations -Wno-arc-performSelector-leaks -o p12.o p12.m 2> build-p12.err
t 85 xcrun clang -c -O2 -Wall -Wextra -o bcshim.o bcshim.c 2> build-shim.err
t 85 xcrun clang -o p12s p12.o nv7.o nv11.o bcshim.o -framework Cocoa -framework Foundation -framework Metal -framework QuartzCore -framework IOSurface -framework ImageIO -framework CoreServices -framework CoreGraphics 2> build-link.err
[ -x p12s ] || { echo "STOP: construirea fixture-ului a eșuat:"; for e in build-*.err; do [ -s "$e" ] && grep -a -E 'error|undefined' "$e" | head -4 | cut -c1-200 | sed 's/^/    /'; done; fin; }
x=$(nm -gU p12s 2>/dev/null | grep -c gg_bufcoh); echo "  fixture OK; simboluri gg_bufcoh exportate de executabil: $x (așteptat 0: modulul nu le poate confunda)"
mkdir -p dovezi/cadre
run(){ local tag=$1; shift; t 120 env "$@" > out-$tag.txt 2> err-$tag.txt; local rc=$?; grep -a -E '^(DEV|REZULTAT|NU |MODUL|BUFCOH|SHIM)' out-$tag.txt | cut -c1-300 | sed 's/^/  /'; [ $rc = 0 ] || echo "  ieșire $tag: $(sig $rc); stderr: $(grep -av '^GG_' err-$tag.txt | tail -2 | tr '\n' ' ' | cut -c1-200)"; return 0; }
pxdiff(){ perl -e 'local $/; open A,"<",$ARGV[0] or die "lipsește $ARGV[0]\n"; binmode A; my $a=<A>; open B,"<",$ARGV[1] or die "lipsește $ARGV[1]\n"; binmode B; my $b=<B>;
  die "mărimi diferite\n" if length $a != length $b; my ($n,$m)=(0,0); my $p=length($a)/4;
  for my $i (0..$p-1){ next if substr($a,$i*4,4) eq substr($b,$i*4,4); my $d=0; for my $c (0..3){ my $x=abs(ord(substr($a,$i*4+$c,1))-ord(substr($b,$i*4+$c,1))); $d=$x if $x>$d } $n++; $m=$d if $d>$m }
  print "$n din $p pixeli diferă, diferență maximă $m\n"' "$1" "$2" 2>&1; }
echo "--- 2d: modulul din K1f-bc, cu garda de texturi armată în același proces (GG_BC_TG=1)"
run k1-nv-MW GG_BC_LIB="$K" GG_BC_TG=1 ./p12s --modul race nvidia MW 3000 8 0
run k2-nv-lung GG_BC_LIB="$K" GG_BC_TG=1 ./p12s --modul race nvidia MW 10000 8 0
echo "  A/B: același test cu modulul oprit (GG_BUFCOH_DISABLE=1): defectul trebuie să reapară"
run k3-nv-MW-oprit GG_BUFCOH_DISABLE=1 GG_BC_LIB="$K" ./p12s --modul race nvidia MW 3000 8 0
run k4-in-MW GG_BC_LIB="$K" GG_BC_TG=1 ./p12s --modul race intel MW 3000 8 0
run k5-nv-nocopy GG_BC_LIB="$K" ./p12s --modul nocopy nvidia
run k6-nv-sticla GG_BC_LIB="$K" GG_BC_TG=1 ./p12s --modul scena nvidia dovezi/cadre nv-sticla
run k7-in-sticla GG_BC_LIB="$K" GG_BC_TG=1 ./p12s --modul scena intel dovezi/cadre in-sticla
echo "  sticla NVIDIA (cu modul) față de Intel (cu modul): $(pxdiff dovezi/cadre/nv-sticla-cadre.raw dovezi/cadre/in-sticla-cadre.raw)"
echo "--- 2e: modulul din ingress-ul R4 (constructorul trebuie să tacă în afara WindowServer; jurnal unificat)"
run i1-nv-MW GG_BC_LIB="$I" ./p12s --modul race nvidia MW 3000 8 0
run i2-in-MW GG_BC_LIB="$I" ./p12s --modul race intel MW 3000 8 0
echo "--- 2f: amândouă în același proces, ingress-ul încărcat înainte (ca în WindowServer): o singură instalare"
run d1-nv-MW GG_BC_PRE="$I" GG_BC_LIB="$K" GG_BC_TG=1 ./p12s --modul race nvidia MW 3000 8 0
echo "--- 2g: jurnalul unificat al probei (GG_BUFCOH, GG_E_R4_NATIVE, GG_TEXGUARD; ≤60 s)"
t 55 log show --start "$S0" --style compact --predicate '(process == "p12s" OR process == "tgtest" OR process == "tgtestc") AND (eventMessage CONTAINS "GG_BUFCOH" OR eventMessage CONTAINS "GG_E_R4_NATIVE" OR eventMessage CONTAINS "GG_TEXGUARD" OR eventMessage CONTAINS "GG_WS_CA_DISPLAY_GUARD")' > jurnal.out 2>&1
sed -E 's/^[0-9-]+ [0-9:.]+ +[A-Za-z]+ +//; s/\[[0-9]+:[0-9a-f]+\]//; s/arg=[0-9]+/arg=N/' jurnal.out | grep -a 'GG_' | cut -c1-170 | sort | uniq -c | sort -rn | head -14 | sed 's/^/  /'
echo "  rânduri GG_BUFCOH armed în stderr (o instalare pe proces): $(grep -a -h -c 'GG_BUFCOH armed' err-*.txt | paste -sd+ - | bc 2>/dev/null) în $(ls err-*.txt | wc -l | tr -d ' ') procese (oprit: 1 „disabled”)"
cat err-*.txt 2>/dev/null | grep -a 'GG_BUFCOH' | sed -E 's/^GG_E_KEPLER //; s/arg=[0-9]+/arg=N/' | sort | uniq -c | sort -rn | head -12 | cut -c1-170 | sed 's/^/  stderr: /'
sleep 3; ips=$(find "$HOME/Library/Logs/DiagnosticReports" -maxdepth 1 \( -name 'tgtest*' -o -name 'k1etest-*' -o -name 'p12s-*' \) -newer "$W/t0" 2>/dev/null)
if [ -n "$ips" ]; then mkdir -p dovezi; for f in $ips; do cp "$f" dovezi/; rm -f "$f"; echo "  raport de crash al probei (copiat în dovezi, șters din DiagnosticReports): $(basename "$f")"; done; else echo "  niciun raport de crash al programelor de probă"; fi
echo "=== concluzie pe MacBook"
echo "  garda de texturi (K1f-bc): $(grep -a '^TGT REZULTAT' tg.out | sed 's/^TGT REZULTAT //'); cu Cocoa: $(grep -a '^TGT REZULTAT' tgc.out | sed 's/^TGT REZULTAT //'); regresia K1e: $(grep -a '^K1E REZULTAT' k1e.out | sed 's/^K1E REZULTAT //')"
for f in out-*.txt; do tg=${f#out-}; tg=${tg%.txt}; l=$(grep -a '^REZULTAT' "$f" | tail -1 | cut -c1-200); c=$(grep -a '^BUFCOH contoare' "$f" | sed 's/^BUFCOH contoare: //' | cut -c1-150); h=$(grep -a '^SHIM stare' "$f" | sed 's/^SHIM //' | cut -c1-140)
  echo "  $tg: ${l:-FĂRĂ REZULTAT} | $c | $h"; done
fin
EOF
{
echo "GG_R4_K1F_BC start $(date '+%F %T')"
echo "=== pas 0: verificări (≤30 s)"
echo "[$(date +%T)] verific MacBook-ul prin SSH"
busy=$("${SSH[@]}" 'pgrep -f "Developer/GG-(R3[0-9]b?|R4[0-9]b?|R4-K1F|R4-BC|VREME-P[0-9]+|NVFLICKER-P[0-9]+|SNAP-DUPA|NSURL|PYSPAWN|AGGSPI|MODA|R3-DOCK|DOCK-R|A-SEC|ORIENT)" | tr "\n" " "' 2>/dev/null) || { echo "STOP: MacBook-ul nu răspunde prin SSH"; exit 1; }
[ -z "${busy// /}" ] || { echo "STOP: pe MacBook rulează deja o probă (pid $busy); las-o să termine"; exit 1; }
xcode-select -p >/dev/null 2>&1 || { echo "STOP: pe iMac nu e selectat Xcode/CLT (nu instalez nimic)"; exit 1; }
cc=$(xcrun --find clang 2>/dev/null); nmx=$(xcrun --find nm 2>/dev/null); sdk=/Applications/Xcode.app/Contents/Developer/Platforms/MacOSX.platform/Developer/SDKs/MacOSX26.5.sdk
[ -d "$sdk" ] || sdk=$(xcrun --sdk macosx --show-sdk-path 2>/dev/null)
sdki=$(xcrun --sdk macosx --show-sdk-path 2>/dev/null)
[ -x "$cc" ] && [ -x "$nmx" ] && [ -d "$sdk" ] && [ -d "$sdki" ] || { echo "STOP: lipsește clang, nm sau SDK-ul pe iMac"; exit 1; }
echo "[$(date +%T)] iMac: $("$cc" --version | head -1); K1: $(basename "$sdk"); ingress (rețeta r2): $(basename "$sdki")"
ok=1
for w in "$C/kepler/Encoder.m b28f1da09b911dcd7a4b173c825e1281510dd98f947420221cc45a5d94c987c9" "$C/kepler/kepler_log.h 7275a0b5385f2db3fb350565e3f38fe89e0bea6db1957e9175bdebc9d2ab5f08" \
         "$C/kepler/frontend.h 3c16f895e158e75f4aa1e8b2547214b13094c5e853556479def5cb3219a5553f" \
         "$E/WeatherRamp.m a51040008a806b69df52b7187d218a835f7f674e135f2424553733865c74f251" "$E/WeatherASTC.m d9f2ae0ff16378d1b9d1e41d1ccffd1e8a65bab866c015e4a9a3df24776a3ab2" \
         "$E/KeplerHAO.m 3fa000cfc4e3f169e377b4c001492630a6c3cda04baac0ea33b790cd9bbf0b54" "$E/gg_at.h 05e9af793b58f478af0536e8783db72bf46f4954518a45a398c42dc6f8714ef0" \
         "$T/TexGuard.m bca114e42b4d3c59c28c61ee2e472b92fa421c143e9e7a89d3c113d24d41c24d" "$T/KeplerHAO.m 58b2be9ebc91c7b8aa8e255a031d48c0c12cd6e438ca322331737c79f51c5ed1" \
         "$T/tgtest.m 0e549181b3b7a16466cb7b570e73ab171e232eebc8da98663e70bbb62e162263" "$T/k1etest.m e115b689396428be44e78fd44946286db9936f920b1cf37a42509c68b6ec2729" \
         "$S/BufCoherence.m f70297905b240e020d93de2f3bea592ce3fa267c1d1458f63bb53859bfe202fd" "$S/KeplerHAO.m a06d0514eec9bb16f56b5bf265fd039069a7ca0fc28b4ccf5d5453d4cba26fec" \
         "$S/bc_k1f.h b779349edcbc72493a165c551ec27a37cdeca014b15216a2bd8af5e7bb7e6723" "$S/bcshim.c 73b5918340b2f938022132d1ae47d25f58ee60a4ba20fe3b4c8bc7083276a3d7" \
         "$S/p12.m 11bcd7d93b1087c47c09d9a7e8f46b1f011a4b01b4c845c31880265ee037f706" "$S/nv7.m ac2c683ba38ae1525b69df64d231806b06bb34da06e6b4d4e43e097009412521" \
         "$S/nv11.m e29320e0464e3592ea28ce9af3cda49115b629c7c55b0d11df0c090e4031de2f" \
         "$S/ingress/ws_bufcoh.c c3db2bb422b07526ac64ed1545407c03cacab5af4be5ae11d69a145c232af86e" "$S/ingress/bc_ingress.h ddd46be18c0d3cdc9003082acc2ec9066318f780bcd83011d2da29e1ee60e51b" \
         "$R2/source/gate4.c a4ab19ee6f709959738f5c9be2c9fd46fc26e8e48750357a7b462bf65d9ea104" "$R2/source/cache_namespace.c d371f8a7b85d7da8104cbba8acd7b00c73a802018897f2476a745cd29fb05f1f" \
         "$R2/source/ws_display_guard.c ee7715ee346936af42d210d34807908b31c0d3dc5d1757fb346013660f6927cf" "$R2/source/trampoline.s 72b3cc863961b4da707b9f94dee59a54af886ddd8b3b69157ff255246cb929bb" \
         "$R2/source/diag.h c531c3b362d28427795d30fa1a785702c9fbc58d18baec250627e9fae4027805" "$R2/source/gg_ws_profile.h 7ec6c56d1c1b3a8dc331373d301ec792a2a85e6b0b5270b2a549fef53c9ae04d" \
         "$R2/source/retry.h ce2daf8c597a63c30434b33eb2aaf29af7759f2098ec04a9a382464d1ee8f9a8" "$R2/source/scheduler.h 7b3be147cb0cf36e271f06845ea4661003d14a61c940a7c858933420b52fd1fd" \
         "$R2/libGGMetalABIIngress.dylib 97dc51c7656777410677623df5f522b9ffed086b2a8f4abe043751b12e5c4ebe"; do
  set -- $w; [ -f "$1" ] && [ "$(sha "$1")" = "$2" ] && echo "neschimbat: ${1#$G/} ${2:0:8}" || { echo "STOP: $1 lipsește sau diferă"; ok=0; }
done
for f in SkyLight.link-only.dylib libGGMetalABI.dylib; do [ -f "$BASIS/$f" ] && echo "bază ingress: $f $(sha "$BASIS/$f" | cut -c1-8)" || { echo "STOP: lipsește $BASIS/$f"; ok=0; }; done
[ $ok = 1 ] || exit 1
dk=$(diff "$T/KeplerHAO.m" "$S/KeplerHAO.m"); na=$(printf '%s\n' "$dk" | grep -c '^>'); nd=$(printf '%s\n' "$dk" | grep -c '^<')
[ "$na" = 2 ] && [ "$nd" = 0 ] && echo "KeplerHAO.m K1f-bc = K1f-tg + 2 rânduri (declarația și apelul gg_bufcoh_install), nimic șters" || { echo "STOP: KeplerHAO.m K1f-bc nu e K1f-tg + 2 rânduri"; exit 1; }
echo "=== pas 1: construire pe iMac (≤3 min)"
KF=(-arch x86_64 -isysroot "$sdk" -mmacosx-version-min=15.0 -O2 -fobjc-arc -fblocks -Wno-deprecated-declarations)
MF=(-arch x86_64 -isysroot "$sdk" -mmacosx-version-min=15.0 -O2 -fno-objc-arc -fblocks -Wno-deprecated-declarations)
EF=(-include "$C/kepler/kepler_log.h" -DFBState=GGK1FBState -DFBFramebufferFunction=GGFramebufferFunction -DFBFramebufferVertexFunction=GGFramebufferVertexFunction -I "$C/kepler")
cb() { perl -e 'alarm 60; exec @ARGV' "$cc" "$@" >> "$L/cc.log" 2>&1; }
mkdir -p "$L/k1e" "$L/tg" "$L/bc"
cb "${KF[@]}" "${EF[@]}" -c "$C/kepler/Encoder.m" -o "$L/encoder.o" && cb "${KF[@]}" -c "$E/KeplerHAO.m" -o "$L/kh-k1e.o" && \
cb "${MF[@]}" -Wall -Wextra -Wno-unused-parameter -c "$E/WeatherRamp.m" -o "$L/wr.o" && \
cb "${MF[@]}" -Wall -Wextra -Wno-unused-parameter -Wno-unguarded-availability-new -I "$E" -c "$E/WeatherASTC.m" -o "$L/astc.o" && \
cb "${KF[@]}" -dynamiclib -install_name /usr/lib/hao/libGGKeplerFramebuffer.dylib "$L/encoder.o" "$L/kh-k1e.o" "$L/wr.o" "$L/astc.o" -framework Foundation -framework Metal -lobjc -o "$L/k1e/libGGKeplerFramebuffer.dylib" || { echo "STOP: K1e nu se reconstruiește:"; grep -E 'error' "$L/cc.log" | tail -10 | cut -c1-200; exit 1; }
codesign --force --sign - "$L/k1e/libGGKeplerFramebuffer.dylib" >/dev/null 2>&1
k1e=$(sha "$L/k1e/libGGKeplerFramebuffer.dylib")
[ "$k1e" = c3d4a1cdadd842d33ad6c0921f9067e03b3b27f6e91b856da87beb320496a643 ] && echo "[$(date +%T)] K1e refăcut = c3d4a1cdadd8 (identic cu cel instalat)" || echo "[$(date +%T)] ATENȚIE: K1e refăcut = ${k1e:0:12}, nu c3d4a1cdadd8 (toolchain diferit?)"
cb "${KF[@]}" -c "$T/KeplerHAO.m" -o "$L/kh-tg.o" && cb "${MF[@]}" -Wall -Wextra -Wno-unused-parameter -c "$T/TexGuard.m" -o "$L/tgd.o" && \
cb "${KF[@]}" -dynamiclib -install_name /usr/lib/hao/libGGKeplerFramebuffer.dylib "$L/encoder.o" "$L/kh-tg.o" "$L/wr.o" "$L/astc.o" "$L/tgd.o" -framework Foundation -framework Metal -lobjc -o "$L/tg/libGGKeplerFramebuffer.dylib" || { echo "STOP: K1f-tg nu se reconstruiește"; exit 1; }
codesign --force --sign - "$L/tg/libGGKeplerFramebuffer.dylib" >/dev/null 2>&1
k1t=$(sha "$L/tg/libGGKeplerFramebuffer.dylib")
[ "$k1t" = 2e6543bc90ed92a3118fd723406eb15b0948f614b99f2ee514ad8c17c81103ec ] && echo "[$(date +%T)] K1f-tg refăcut = 2e6543bc90ed (identic cu cel calificat în P13/P13b)" || echo "[$(date +%T)] ATENȚIE: K1f-tg refăcut = ${k1t:0:12}, nu 2e6543bc90ed"
cb "${KF[@]}" -c "$S/KeplerHAO.m" -o "$L/kh-bc.o" && \
cb "${MF[@]}" -Wall -Wextra -Wno-unused-parameter -include "$S/bc_k1f.h" -c "$S/BufCoherence.m" -o "$L/bcm.o" && \
cb "${KF[@]}" -dynamiclib -install_name /usr/lib/hao/libGGKeplerFramebuffer.dylib "$L/encoder.o" "$L/kh-bc.o" "$L/wr.o" "$L/astc.o" "$L/tgd.o" "$L/bcm.o" -framework Foundation -framework Metal -lobjc -o "$L/bc/libGGKeplerFramebuffer.dylib" || { echo "STOP: K1f-bc nu se construiește:"; grep -E 'error|warning' "$L/cc.log" | tail -15 | cut -c1-220; exit 1; }
codesign --force --sign - "$L/bc/libGGKeplerFramebuffer.dylib" >/dev/null 2>&1 && codesign --verify --strict "$L/bc/libGGKeplerFramebuffer.dylib" >/dev/null 2>&1 || { echo "STOP: codesign K1f-bc"; exit 1; }
k1b=$(sha "$L/bc/libGGKeplerFramebuffer.dylib")
echo "[$(date +%T)] K1f-bc construit: ${k1b:0:12} ($(stat -f %z "$L/bc/libGGKeplerFramebuffer.dylib") octeți); avertismente BufCoherence.m: $(grep -c 'BufCoherence.m.*warning:' "$L/cc.log")"
grep -E 'BufCoherence.m.*(warning|error)' "$L/cc.log" | head -5 | cut -c1-200 | sed 's/^/  /'
ex1=$("$nmx" -gU "$L/tg/libGGKeplerFramebuffer.dylib" | awk '{print $3}' | grep -E '^_gg_' | sort | tr '\n' ' ')
ex2=$("$nmx" -gU "$L/bc/libGGKeplerFramebuffer.dylib" | awk '{print $3}' | grep -E '^_gg_' | sort | tr '\n' ' ')
nx=$(comm -13 <(printf '%s\n' $ex1) <(printf '%s\n' $ex2) | tr '\n' ' '); echo "K1f-bc: exporturi noi față de K1f-tg: $nx"
[ "$nx" = "_gg_bufcoh_install _gg_bufcoh_state _gg_bufcoh_stats " ] || { echo "STOP: exporturile noi nu sunt exact cele 3 ale modulului"; exit 1; }
[ -z "$(comm -23 <(printf '%s\n' $ex1) <(printf '%s\n' $ex2))" ] || { echo "STOP: K1f-bc a pierdut exporturi ale K1f-tg"; exit 1; }
ci=$(initc "$L/bc/libGGKeplerFramebuffer.dylib"); echo "K1f-bc: constructori statici: $ci (așteptat 0)"; [ "$ci" = 0 ] || { echo "STOP: K1f-bc are constructori"; exit 1; }
d1=$(otool -L "$L/tg/libGGKeplerFramebuffer.dylib" | tail -n +2 | awk '{print $1}'); d2=$(otool -L "$L/bc/libGGKeplerFramebuffer.dylib" | tail -n +2 | awk '{print $1}')
[ "$d1" = "$d2" ] && echo "K1f-bc: dependențe = K1f-tg = K1e ($(printf '%s\n' "$d2" | wc -l | tr -d ' ') biblioteci)" || { echo "STOP: K1f-bc are alte dependențe decât K1f-tg"; exit 1; }
echo "--- ingress (rețeta WSG r2: SDK implicit, macOS 13.0, aceleași legături)"
CFI=(-arch x86_64 -isysroot "$sdki" -mmacosx-version-min=13.0)
LINKI=("$BASIS/SkyLight.link-only.dylib" "$BASIS/libGGMetalABI.dylib" -Wl,-not_for_dyld_shared_cache -Wl,-needed_framework,Metal -Wl,-needed_framework,Foundation)
mkdir -p "$L/r2" "$L/r4"; cp -R "$R2/source" "$L/r2/"; cp -R "$R2/source" "$L/r4/"; cp "$S/ingress/ws_bufcoh.c" "$S/ingress/bc_ingress.h" "$L/r4/source/"; cp "$S/BufCoherence.m" "$L/r4/"
( cd "$L/r2" && perl -e 'alarm 60; exec @ARGV' "$cc" "${CFI[@]}" -O2 -Wall -Wextra -Werror -fvisibility=hidden -dynamiclib -install_name /usr/lib/hao/libGGMetalABIIngress.dylib \
   source/gate4.c source/cache_namespace.c source/ws_display_guard.c source/trampoline.s "${LINKI[@]}" -o libGGMetalABIIngress.dylib >> "$L/cc-i.log" 2>&1 && \
   codesign --force --sign - --timestamp=none libGGMetalABIIngress.dylib >/dev/null 2>&1 ) || { echo "STOP: ingress r2 nu se reconstruiește:"; tail -6 "$L/cc-i.log" | cut -c1-200; exit 1; }
i2=$(sha "$L/r2/libGGMetalABIIngress.dylib")
[ "$i2" = 97dc51c7656777410677623df5f522b9ffed086b2a8f4abe043751b12e5c4ebe ] && echo "[$(date +%T)] ingress r2 refăcut = 97dc51c76567 (identic cu cel instalat în 3E52E2F0)" || echo "[$(date +%T)] ATENȚIE: ingress r2 refăcut = ${i2:0:12}, nu 97dc51c76567 (toolchain diferit?)"
( cd "$L/r4" && perl -e 'alarm 60; exec @ARGV' "$cc" "${CFI[@]}" -O2 -fno-objc-arc -fblocks -fvisibility=hidden -Wall -Wextra -Wno-unused-parameter -Wno-deprecated-declarations \
   -include source/bc_ingress.h -c BufCoherence.m -o bc.o >> "$L/cc-i.log" 2>&1 && \
   perl -e 'alarm 60; exec @ARGV' "$cc" "${CFI[@]}" -O2 -Wall -Wextra -Werror -fvisibility=hidden -dynamiclib -install_name /usr/lib/hao/libGGMetalABIIngress.dylib \
   source/gate4.c source/cache_namespace.c source/ws_display_guard.c source/ws_bufcoh.c bc.o source/trampoline.s "${LINKI[@]}" -lobjc -o libGGMetalABIIngress.dylib >> "$L/cc-i.log" 2>&1 && \
   codesign --force --sign - --timestamp=none libGGMetalABIIngress.dylib >/dev/null 2>&1 && codesign --verify --strict libGGMetalABIIngress.dylib >/dev/null 2>&1 ) \
   || { echo "STOP: ingress R4 nu se construiește:"; grep -E 'error|warning' "$L/cc-i.log" | tail -10 | cut -c1-220; exit 1; }
i4=$(sha "$L/r4/libGGMetalABIIngress.dylib")
echo "[$(date +%T)] ingress R4 construit: ${i4:0:12} ($(stat -f %z "$L/r4/libGGMetalABIIngress.dylib") octeți), semnătură OK; avertismente BufCoherence.m: $(grep -c 'BufCoherence.m.*warning:' "$L/cc-i.log")"
grep -E 'BufCoherence.m.*(warning|error)' "$L/cc-i.log" | head -5 | cut -c1-200 | sed 's/^/  /'
dd=$(diff <(otool -L "$R2/libGGMetalABIIngress.dylib" | tail -n +2 | awk '{print $1}') <(otool -L "$L/r4/libGGMetalABIIngress.dylib" | tail -n +2 | awk '{print $1}') | grep '^[<>]' | tr '\n' ' ')
echo "ingress R4: dependențe față de r2: ${dd:-identice}"
case "$dd" in ""|"> /usr/lib/libobjc.A.dylib ") ;; *) echo "STOP: ingress R4 are alte dependențe noi decât libobjc (deja încărcată în WindowServer)"; exit 1;; esac
e2=$("$nmx" -gU "$R2/libGGMetalABIIngress.dylib" | awk '{print $3}' | sort | tr '\n' ' '); e4=$("$nmx" -gU "$L/r4/libGGMetalABIIngress.dylib" | awk '{print $3}' | sort | tr '\n' ' ')
nx=$(comm -13 <(printf '%s\n' $e2) <(printf '%s\n' $e4) | grep -E '^_gg_' | tr '\n' ' '); echo "ingress R4: exporturi gg_ noi față de r2: $nx"
ox=$(comm -13 <(printf '%s\n' $e2) <(printf '%s\n' $e4) | grep -vE '^_gg_|^$' | tr '\n' ' '); [ -n "$ox" ] && echo "ingress R4: alte exporturi noi (informativ): $ox"
[ "$nx" = "_gg_bufcoh_install _gg_bufcoh_state _gg_bufcoh_stats " ] || { echo "STOP: exporturile noi ale ingress-ului nu sunt exact cele 3 ale modulului"; exit 1; }
[ -z "$(comm -23 <(printf '%s\n' $e2) <(printf '%s\n' $e4))" ] || { echo "STOP: ingress R4 a pierdut exporturi ale r2"; exit 1; }
c2=$(initc "$R2/libGGMetalABIIngress.dylib"); c4=$(initc "$L/r4/libGGMetalABIIngress.dylib"); echo "ingress R4: constructori statici r2=$c2, R4=$c4 (așteptat r2+1: ws_bufcoh)"
[ "$c4" = "$((c2+1))" ] || { echo "STOP: numărul de constructori nu e r2+1"; exit 1; }
echo "ingress R4: importuri noi față de r2: $(comm -13 <("$nmx" -u "$R2/libGGMetalABIIngress.dylib" | sort) <("$nmx" -u "$L/r4/libGGMetalABIIngress.dylib" | sort) | tr '\n' ' ' | cut -c1-900)"
"$nmx" -u "$L/r4/libGGMetalABIIngress.dylib" | grep -E 'dispatch|pthread_create' && { echo "STOP: ingress R4 importă fire/dispatch"; exit 1; } || echo "ingress R4: fără dispatch/pthread_create (selecția planificatorului clasic rămâne pe firul principal)"
echo "--- programele de probă"
perl -e 'alarm 60; exec @ARGV' "$cc" "${MF[@]}" -Wall -Wno-unguarded-availability-new "$T/tgtest.m" -framework Foundation -framework Metal -o "$L/tgtest" >> "$L/cc.log" 2>&1 || { echo "STOP: tgtest nu se construiește"; exit 1; }
perl -e 'alarm 60; exec @ARGV' "$cc" "${MF[@]}" -Wall -Wno-unguarded-availability-new "$T/tgtest.m" -framework Foundation -framework Metal -framework Cocoa -framework QuartzCore -o "$L/tgtestc" >> "$L/cc.log" 2>&1 || { echo "STOP: tgtestc nu se construiește"; exit 1; }
perl -e 'alarm 60; exec @ARGV' "$cc" -arch x86_64 -isysroot "$sdk" -mmacosx-version-min=15.0 -O1 -fno-objc-arc -Wall -Wno-deprecated-declarations -Wno-unguarded-availability-new "$T/k1etest.m" -I "$E" -framework Foundation -framework Metal -o "$L/k1etest" >> "$L/cc.log" 2>&1 || { echo "STOP: k1etest nu se construiește"; exit 1; }
codesign --force --sign - "$L/tgtest" >/dev/null 2>&1; codesign --force --sign - "$L/tgtestc" >/dev/null 2>&1; codesign --force --sign - "$L/k1etest" >/dev/null 2>&1
mkdir -p "$S/build/ingress"; cp -f "$L/bc/libGGKeplerFramebuffer.dylib" "$S/build/"; cp -f "$L/r4/libGGMetalABIIngress.dylib" "$S/build/ingress/"
( cd "$S" && shasum -a 256 build/libGGKeplerFramebuffer.dylib build/ingress/libGGMetalABIIngress.dylib BufCoherence.m KeplerHAO.m bc_k1f.h ingress/ws_bufcoh.c ingress/bc_ingress.h > build/SHA256SUMS.txt
  { echo "baza K1: K1f-tg 2e6543bc90ed92a3118fd723406eb15b0948f614b99f2ee514ad8c17c81103ec (calificat P13/P13b) peste K1e c3d4a1cdadd842d33ad6c0921f9067e03b3b27f6e91b856da87beb320496a643 (instalat în 3E52E2F0; rollback)"
    echo "baza ingress: WSG r2 97dc51c7656777410677623df5f522b9ffed086b2a8f4abe043751b12e5c4ebe (instalat în 3E52E2F0; rollback); surse $R2/source + ws_bufcoh.c + BufCoherence.m"; } >> build/SHA256SUMS.txt )
echo "[$(date +%T)] păstrat pentru R4: $S/build (K1f-bc + ingress R4 + SHA256SUMS.txt); nimic instalat"
"${SSH[@]}" 'rm -rf "$HOME/Developer/GG-R4-BC" /tmp/gg-r4-bc.txt /tmp/gg-r4-bc-dovezi.tgz; mkdir -p "$HOME/Developer/GG-R4-BC"' 2>&1
scp -q -o ControlPath="$CP" "$L/bc/libGGKeplerFramebuffer.dylib" "$L/r4/libGGMetalABIIngress.dylib" "$L/tgtest" "$L/tgtestc" "$L/k1etest" "$S/p12.m" "$S/nv7.m" "$S/nv11.m" "$S/bcshim.c" "$TARGET:Developer/GG-R4-BC/" || { echo "STOP: copierea a eșuat"; "${SSH[@]}" 'rm -rf "$HOME/Developer/GG-R4-BC"'; exit 1; }
st=$(printf '%s' "$REMOTE" | "${SSH[@]}" 'cat > "$HOME/Developer/GG-R4-BC/bc.sh"; nohup bash "$HOME/Developer/GG-R4-BC/bc.sh" > /tmp/gg-r4-bc.txt 2>&1 & echo "@@PID $!"' 2>&1)
RP=$(printf '%s\n' "$st" | sed -n 's/^@@PID \([0-9][0-9]*\)$/\1/p' | tail -1)
[ -n "$RP" ] || { echo "STOP: pornirea pe MacBook a eșuat: $st"; exit 1; }
echo "[$(date +%T)] pornit pe MacBook (pid $RP); aștept prima linie (maximum 30 s)"
ok=0; for i in 1 2 3 4 5 6; do sleep 5; "${SSH[@]}" 'grep -q "^VIATA_BC" /tmp/gg-r4-bc.txt 2>/dev/null' && { ok=1; break; }; done
if [ $ok = 0 ]; then
  echo "STOP: testul de viață a eșuat (fără prima linie în 30 s). Stare:"
  "${SSH[@]}" "ps -o pid,etime,stat,command -p $RP 2>&1 | cut -c1-200; head -c 600 /tmp/gg-r4-bc.txt; kill -9 $RP 2>/dev/null; rm -rf \$HOME/Developer/GG-R4-BC /tmp/gg-r4-bc.txt" 2>&1 | sed 's/^/    /'
  ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1; echo "GG_R4_K1F_BC_END (eșuat la testul de viață)"; exit 1
fi
echo "[$(date +%T)] test de viață trecut"
n=0; fin=0; t0=$(date +%s); last=$t0; lp=$t0; fail=0; pas="(început)"
PULS='ps -axo pid=,ppid=,etime=,pcpu=,comm= | awk -v r='"$RP"' '"'"'{pp[$1]=$2; l[$1]=$0} END{for(p in pp){q=p; n=0; while(q!="" && q!=r && n<50){q=pp[q]; n++} if(q==r && p!=r) print l[p]}}'"'"' | awk '"'"'$5 !~ /(bash|sh|sleep|perl|ps|awk|date|sed|grep|tr|cut|wc|cat|tee)$/ {c=$5; sub(/.*\//,"",c); printf "%s %s %s%%; ", c, $3, $4}'"'"'; echo; uptime | sed "s/.*load averages*: *//"'
for i in $(seq 1 170); do
  sleep 5
  chunk=$("${SSH[@]}" "f=/tmp/gg-r4-bc.txt; c=\$(wc -l < \$f 2>/dev/null | tr -d ' '); c=\${c:-0}; [ \$c -gt $n ] && sed -n \"$((n+1)),\${c}p\" \$f; echo \"@@C \$c\"; kill -0 $RP 2>/dev/null && echo '@@VIU 1' || echo '@@VIU 0'" 2>/dev/null) || { fail=$((fail+1)); [ $fail -ge 6 ] && echo "[$(date +%T)] ATENȚIE: SSH nu răspunde de $((fail*5)) s"; continue; }
  fail=0
  c=$(printf '%s\n' "$chunk" | sed -n 's/^@@C \([0-9][0-9]*\)$/\1/p' | tail -1); [ -n "$c" ] || continue
  new=$(printf '%s\n' "$chunk" | grep -v '^@@' | grep -v '^$'); [ -n "$new" ] && { printf '%s\n' "$new"; pas=$(printf '%s\n' "$new" | tail -1 | sed 's/^\[[0-9:]*\] *//' | cut -c1-90); }
  [ "$c" -gt "$n" ] && { n=$c; last=$(date +%s); lp=$last; }
  printf '%s\n' "$chunk" | grep -q GG_BC_REMOTE_END && { fin=1; break; }
  if printf '%s\n' "$chunk" | grep -q '^@@VIU 0'; then
    sleep 2; rest=$("${SSH[@]}" "sed -n '$((n+1)),\$p' /tmp/gg-r4-bc.txt" 2>/dev/null); [ -n "$rest" ] && printf '%s\n' "$rest"
    printf '%s\n' "$rest" | grep -q GG_BC_REMOTE_END && { fin=1; break; }
    echo "[$(date +%T)] STOP: procesul de pe MacBook (pid $RP) nu mai există și n-a ajuns la final"; break
  fi
  now=$(date +%s)
  if [ $((now-last)) -ge 30 ] && [ $((now-lp)) -ge 30 ]; then lp=$now
    pl=$("${SSH[@]}" "$PULS" 2>/dev/null); act=$(printf '%s\n' "$pl" | sed -n 1p); ld=$(printf '%s\n' "$pl" | sed -n 2p)
    echo "[$(date +%T)] (puls) $(( (now-last)/60 ))m$(( (now-last)%60 ))s fără linii noi, total $(( (now-t0)/60 )) min | pas: $pas | activ: ${act:-nimic în afară de script} | load: ${ld:-?}"
  fi
done
[ $fin = 1 ] || echo "ATENȚIE: proba n-a terminat normal; ieșirea rămâne pe MacBook în /tmp/gg-r4-bc.txt"
scp -q -o ControlPath="$CP" "$TARGET:/tmp/gg-r4-bc-dovezi.tgz" "$EV" 2>/dev/null && echo "[$(date +%T)] dovezi copiate: $EV" || echo "[$(date +%T)] dovezi: nimic de copiat"
[ $fin = 1 ] && "${SSH[@]}" 'rm -f /tmp/gg-r4-bc.txt /tmp/gg-r4-bc-dovezi.tgz; ls -d "$HOME/Developer/GG-R4-BC" /tmp/gg-r4-bc.txt /tmp/gg-r4-bc-dovezi.tgz 2>/dev/null || echo "curățare MacBook: ZERO LEFTOVERS"' 2>&1
ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1
echo "GG_R4_K1F_BC_END $(date '+%F %T')"
} 2>&1 | tee "$OUT"
echo; echo "Raport: $OUT"; echo "Spune-mi „Gata”."

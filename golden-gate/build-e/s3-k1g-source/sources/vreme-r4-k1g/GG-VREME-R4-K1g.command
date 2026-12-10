#!/bin/bash
# GG-VREME-R4-K1g — construiește K1g = K1f-ds4 a2a23150 + GG-LEGACY-METAL-TEXVIEW r1 (K1g-a) + GG-LEGACY-METAL-ASTC r2 (K1g-b) OFFLINE pe iMac
#   și îl verifică AUTOMAT pe MacBook (proba privată): regresia completă a K1f-ds4 (garda de texturi, K1e, matricea DSGUARD,
#   CPUGUARD, fixture-ul P12) cu K1g în locul lui, plus k1gtest (ASTC pe toate drumurile și vederile cu 5 argumente, ambele GPU).
#   Nimic instalat, nimic modificat în sistem, nicio parolă de sudo. WindowServer, macOS, OCLP, PSP, EFI, Cryptex: neatinse.
# Ce se schimbă față de K1f-ds4 (un singur fișier: /usr/lib/hao/libGGKeplerFramebuffer.dylib, la instalare, separat):
#   WeatherRamp.m  K1g-a: vederile …slices:swizzle: pentru toate formatele/tipurile (identitate → vederea nativă cu 4 argumente),
#                  swizzle neidentitate restrâns (nil) dar jurnalizat; modul 2 = sistemic (toate procesele armate)
#   WeatherASTC.m  K1g-b: cârlige pe clasele reale, blit pe toate encoderele, texturi din MTLBuffer/MTLHeap, MTLIO jurnalizat,
#                  o linie „path=” pe drum; jurnal propriu (gg_k1g_log, fără stderr în afara GG_DIAG_STDERR=1)
#   KeplerHAO.m    1 rând: gg_hao_weather_ramp_install(2) în loc de (0)
#   pas 0 (≤30 s)  verificări: MacBook liber, Xcode/SDK, toate sursele cu sha-urile lor
#   pas 1 (≤3 min, iMac) construire: K1e, K1f-tg, K1f-bc, K1f-ds4 refăcute (reproductibilitate, K1f-ds4 = a2a23150 instalat), K1g;
#                  verificări binare (exporturi noi = exact _gg_hao_k1g_astc_stats și _gg_hao_texview_stats, niciun export pierdut,
#                  0 constructori, aceleași dependențe); tgtest, k1etest, k1gtest
#   pas 2 (≤16 min, MacBook) regresia K1f-ds4 cu K1g + k1gtest pe ambele GPU (GG_DIAG_STDERR=1)
# Rezultat păstrat: ~/Desktop/Golden/GG-VREME-R4/K1g/build/ (biblioteca + SHA256SUMS.txt). ZERO LEFTOVERS pe MacBook și în /tmp.
# Linia finală: GG_VREME_R4_VERDICT=PASS sha=… uuid=… | FAIL motiv=…
# r2 (10.12 16:10): izolarea probei. După S2/S3, adaptorul din cache (GG-KEPLER-NATIVE-ADMIT, GG-ISS-023) armează K1f-ds4-ul INSTALAT
#   în orice proces care cere un device Metal, deci și în programele de probă: rularea 15:50 a avut două biblioteci Kepler în același
#   proces („Class GGK1FBState is implemented in both /usr/lib/hao/… and …/GG-R4-K1G/…”), cârligele K1f-ds4 peste cele probate
#   (k1gtest și k1etest: „NEEMULAT”; garda de texturi: controlul nu mai cade). Acum toate programele de probă rulează cu
#   GG_KEPLER_DISABLE=1 (comutatorul de oprire al admiterii; biblioteca probată nu îl citește și se armează singură, ca în R3),
#   iar concluzia numără procesele în care K-ul instalat apare totuși lângă cel probat: trebuie 0, altfel verdict FAIL (contaminare).
# r3 (10.12 16:20): verdictul gărzii de texturi acceptă și 22/0. Rularea r2 16:08 a trecut tot (izolare 0, DSGUARD 29/2/0, CPUGUARD 14/0,
#   k1gtest PASS, K1e PASS), iar garda de texturi a dat PASS 22/0 în loc de 21/1: randarea NVIDIA, care în R3 (08.12) se oprea în
#   MTLCompiler createVertexStageAndLinkPipeline (limita probei), trece acum pentru că S3 a pus garda compilatorului (GG-COMPILER-GUARD)
#   în adaptor. Se acceptă: 22/0 în ambele variante (după S3) sau vechiul 21/1 cu singurul FAIL = randarea NVIDIA. Altceva = FAIL.
set -u
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
G="$HOME/Desktop/Golden"; D="$G/GG-R4"; S="$D/K1f-bc"; T="$D/K1f-tg"; DS="$G/GG-VREME-R2/DSGUARD"; CG="$G/GG-VREME-R3/CPUGUARD"; K4="$G/GG-VREME-R4/K1g"; TARGET="${1:-}"; mkdir -p "$G/GG-VREME-R2/rapoarte"
C="$G/GG-METAL-KEPLER-R1-Candidat"; E="$G/GG-VREME-R1/K1e"
R2="$G/GG-FACETIME-R1/GG-WS-CA-DISPLAY-GUARD-R2/work-20261207-031621/r2"
BASIS="$G/GoldenGate-E-Login-ABI-R4-20261203-032612-61126/private-candidate"
STAMP=$(date +%Y%m%d-%H%M%S); OUT="$G/GG-VREME-R4/rapoarte/Raport-VREME-R4-K1g-$STAMP.txt"; EV="$G/GG-VREME-R4/rapoarte/Dovezi-VREME-R4-K1g-$STAMP.tgz"; mkdir -p "$G/GG-VREME-R4/rapoarte"
CP="/tmp/gg-r4k1g-%C"
. "$G/GG-RETEA/gg-macbook.sh" || { echo "STOP: lipsește GG-RETEA/gg-macbook.sh"; exit 1; }
mkssh(){ SSH=(ssh -o ConnectTimeout=30 -o ServerAliveInterval=30 -o ServerAliveCountMax=40 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=30m "${GG_MB_SSHID[@]}" "$TARGET"); }
L=$(mktemp -d /tmp/gg-r4k1g.XXXXXX); trap 'rm -rf "$L"' EXIT
sha() { shasum -a 256 "$1" | awk '{print $1}'; }
initc() { otool -l "$1" | perl -ne '$s=$1 if /sectname (__mod_init_func|__init_offsets)/; if($s && /^\s+size (0x[0-9a-f]+)/){ $n+=hex($1)/($s eq "__init_offsets"?4:8); $s="" } END{print $n+0}'; }
read -r -d '' REMOTE <<'EOF'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
export GG_KEPLER_DISABLE=1   # r2: K1f-ds4-ul instalat nu se armează în programele de probă (doar biblioteca probată, ca în R3)
W="$HOME/Developer/GG-R4-K1G"
echo "VIATA_DS $(date '+%F %T') pid $$"
cd "$W" || { echo "STOP: nu pot intra în $W"; echo GG_DS_REMOTE_END; exit 1; }
exec > >(while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done) 2>&1
t(){ perl -e 'my $s=shift; my $p=fork; if(!$p){setpgrp(0,0); exec @ARGV or exit 127} $SIG{ALRM}=sub{kill "KILL",-$p; exit 124}; alarm $s; waitpid $p,0; my $r=$?; exit(($r & 127) ? 128+($r & 127) : $r>>8)' "$@"; }
sig(){ case $1 in 124) echo "TIMEOUT";; 13[0-9]|14[0-9]) echo "semnal $(( $1-128 ))";; *) echo "rc=$1";; esac; }
fin(){ mkdir -p dovezi; cp -f *.out *.err out-*.txt err-*.txt build-*.err dovezi/ 2>/dev/null; find "$HOME/Library/Logs/DiagnosticReports" -maxdepth 1 \( -name 'dsprobe*' -o -name 'cpuprobe*' \) -newer "$W/t0" -exec mv {} dovezi/ \; 2>/dev/null
  t 60 tar czf /tmp/gg-r4-k1g-dovezi.tgz -C "$W" dovezi 2>/dev/null && echo "dovezi: $(du -k /tmp/gg-r4-k1g-dovezi.tgz | cut -f1) KB"
  cd "$HOME"; rm -rf "$W"; echo GG_DS_REMOTE_END; exit 0; }
touch "$W/t0"; S0=$(date '+%F %T')
K="$W/libGGKeplerFramebuffer.dylib"; I="/usr/lib/hao/libGGMetalABIIngress.dylib"   # ingress-ul R4 instalat, neschimbat
echo "=== pas 2: pe MacBook (≤12 min, automat)"
echo "izolare: GG_KEPLER_DISABLE=1 pentru toate programele de probă (K1f-ds4-ul instalat nu se încarcă lângă biblioteca probată)"
echo "sistem: $(sw_vers -productVersion) ($(sw_vers -buildVersion)); instalat acum: K1 $(shasum -a 256 /usr/lib/hao/libGGKeplerFramebuffer.dylib 2>/dev/null | cut -c1-12), ingress $(shasum -a 256 /usr/lib/hao/libGGMetalABIIngress.dylib 2>/dev/null | cut -c1-12)"
echo "probat (neinstalat): K1g $(shasum -a 256 "$K" | cut -c1-12); ingress instalat folosit în 2e/2f: $(shasum -a 256 "$I" | cut -c1-12)"
[ -x tgtest ] && [ -x tgtestc ] && [ -x k1etest ] && [ -x k1gtest ] && [ -f "$K" ] && [ -f "$I" ] && [ -f p12.m ] && [ -f bcshim.c ] || { echo "STOP: lipsesc fișierele probei"; fin; }
echo "--- 2a: garda de texturi cu K1g (≤120 s; așteptat ca P13b: 21 PASS, singurul FAIL = randarea NVIDIA, limita programului de probă)"
s=$(date +%s); t 120 ./tgtest "$K" > tg.out 2> tg.err; r=$?
echo "programul: $(sig $r) în $(( $(date +%s)-s )) s"
grep -a -E '^TGT (PASS|FAIL|REZULTAT)' tg.out | sed 's/^TGT //' | cut -c1-200
echo "--- 2a': același tgtest, legat și de Cocoa/QuartzCore (ca p12, care desenează pe NVIDIA): încercare de a închide limita probei"
s=$(date +%s); t 120 ./tgtestc "$K" > tgc.out 2> tgc.err; r=$?
echo "programul: $(sig $r) în $(( $(date +%s)-s )) s"
grep -a -E '^TGT (FAIL|REZULTAT)|atașamente convertite' tgc.out | sed 's/^TGT //' | cut -c1-200
echo "--- 2b: regresia K1e cu K1g (≤60 s; poarta veche 0 → 3, forțat 1 → 2)"
s=$(date +%s); t 60 ./k1etest "$K" > k1e.out 2> k1e.err; r=$?
echo "programul: $(sig $r) în $(( $(date +%s)-s )) s"
grep -a '^K1E REZULTAT' k1e.out | sed 's/^K1E /  /' | cut -c1-200
grep -a -i -E 'unrecognized|exception|abort|failed assertion' k1e.err | head -3 | cut -c1-200 | sed 's/^/  stderr: /'
echo "--- 2b': matricea DSGUARD cu garda INTEGRATĂ în K1g (armat prin gg_hao_kepler_arm, care armează acum și K1g sistemic; fiecare caz ≤40 s)"
t 90 xcrun clang -fobjc-arc -O1 -Wall -o dsprobe dsprobe.m -framework Foundation -framework Metal 2> build-dsprobe.err
DSP=0; DSF=0; DSL=0
dsrun(){ local tag=$1 exp=$2; shift 2; t 40 env "$@" > ds-$tag.out 2> ds-$tag.err; local rc=$?; local ok=0
  local res=$(grep -a '^DS REZ' ds-$tag.out | tail -1 | sed 's/^DS REZ //')
  if [ "$exp" = abort ]; then [ $rc = 134 ] && grep -a -q 'must match' ds-$tag.err && ok=1; elif [ "$exp" = lim ]; then [ $rc = 5 ] && case "$res" in LIMIT*) ok=2;; esac; else [ $rc = 0 ] && case "$res" in PASS*) ok=1;; esac; fi
  case $ok in 1) DSP=$((DSP+1)); lab=PASS;; 2) DSL=$((DSL+1)); lab=LIMITĂ;; *) DSF=$((DSF+1)); lab=FAIL;; esac
  echo "  $lab  ds-$tag: $(sig $rc); ${res:-$(grep -a -h -o 'must match' ds-$tag.err | head -1)}"
  grep -a -E '^DS (DESEN|STAT după desen|F )' ds-$tag.out | sed 's/^/        /' | cut -c1-200; }
if [ -x dsprobe ]; then
  for g in intel nvidia; do
    dsrun ctl-$g abort GG_DS_K1F=1 GG_DS_K1F_PATH="$K" GG_DSGUARD_DISABLE=1 ./dsprobe $g ctl
    for c in pipe comb msaa msaac load loadm par neatins f_life f_reuse f_only; do dsrun $c-$g ok GG_DS_K1F=1 GG_DS_K1F_PATH="$K" ./dsprobe $g $c; done
  done
  dsrun f_mixed-intel ok GG_DS_K1F=1 GG_DS_K1F_PATH="$K" ./dsprobe intel f_mixed
  dsrun f_mixed-nvidia lim GG_DS_K1F=1 GG_DS_K1F_PATH="$K" ./dsprobe nvidia f_mixed
  for c in f_life f_reuse load loadm; do dsrun $c-intel-fortat ok GG_DS_K1F=1 GG_DS_K1F_PATH="$K" GG_DSGUARD_PASS_FORCE=1 ./dsprobe intel $c; done
  dsrun f_mixed-intel-fortat lim GG_DS_K1F=1 GG_DS_K1F_PATH="$K" GG_DSGUARD_PASS_FORCE=1 ./dsprobe intel f_mixed
  echo "  jurnalul r3: $(cat ds-*.err | grep -a -o -E 'GG_DSGUARD (pass_native|pass_store) class=[A-Za-z]+' | sort | uniq -c | tr '\n' ';' | tr -s ' ')"
  echo "  armarea în K1f-ds4: $(grep -a -h 'GG_DSGUARD armed' ds-pipe-intel.err | head -1 | cut -c1-160)"
  echo "  DSGUARD integrat: PASS $DSP / LIMITĂ $DSL / FAIL $DSF (așteptat 29/2/0; LIMITĂ = f_mixed doar acolo unde umbra rămâne: NVIDIA și Intel forțat; f_mixed pe Intel nativ trebuie PASS; ctl = garda oprită prin GG_DSGUARD_DISABLE=1, trebuie să cadă ca Vremea)"
else echo "  FAIL: dsprobe nu s-a construit: $(head -3 build-dsprobe.err | tr '\n' ' ' | cut -c1-200)"; DSF=1; fi
echo "--- 2b'': CPUGUARD r1 integrat în K1g (armat prin gg_hao_kepler_arm; fiecare caz ≤40 s). ctl_* = garda oprită, informativ"
t 90 xcrun clang -fobjc-arc -O1 -Wall -o cpuprobe cpuprobe.m -framework Foundation -framework Metal 2> build-cpuprobe.err
CGP=0; CGF=0
cgrun(){ local tag=$1 exp=$2; shift 2; t 40 env "$@" > cg-$tag.out 2> cg-$tag.err; local rc=$?
  local res=$(grep -a '^CG REZ' cg-$tag.out | tail -1 | sed 's/^CG REZ //')
  if [ "$exp" = info ]; then echo "  INFO  cg-$tag: $(sig $rc); ${res:-a căzut (cum cade Vremea fără gardă)}"
  else if [ $rc = 0 ] && [ "${res%% *}" = PASS ]; then CGP=$((CGP+1)); lab=PASS; else CGF=$((CGF+1)); lab=FAIL; fi; echo "  $lab  cg-$tag: $(sig $rc); ${res:-fără rezultat}"; fi
  grep -a -E '^CG (STAT|priv|getBytes|volatile|normal|stare)|date exacte|DIFERIT' cg-$tag.out | sed 's/^/        /' | cut -c1-200
  grep -a -h -E 'GG_CPUGUARD (staged|skip|hooked|armed)' cg-$tag.err | sort -u | head -4 | sed 's/^/        /' | cut -c1-200; }
if [ -x cpuprobe ]; then
  for g in intel nvidia; do
    cgrun ctl_priv-$g info GG_CG_K1F_PATH="$K" GG_CPUGUARD_DISABLE=1 ./cpuprobe $g ctl_priv
    cgrun ctl_empty-$g info GG_CG_K1F_PATH="$K" GG_CPUGUARD_DISABLE=1 ./cpuprobe $g ctl_empty
    for c in priv4 priv6 privr8 privget empty volatile normal; do cgrun $c-$g ok GG_CG_K1F_PATH="$K" ./cpuprobe $g $c; done
  done
  sleep 3; for f in $(find "$HOME/Library/Logs/DiagnosticReports" -maxdepth 1 -name 'cpuprobe*' -newer "$W/t0" 2>/dev/null); do
    echo "  crash de control $(basename "$f"): $(grep -a -o -E 'CpuSwizzleBlt|replaceRegion[^ ]*|EXC_BAD_ACCESS|KERN_INVALID_ADDRESS at 0x[0-9a-f]+|no mapping for user data (write|read)' "$f" | sort -u | tr '\n' ' ' | cut -c1-200)"; done
  echo "  GPU probate: $(grep -a -h '^CG GPU' cg-priv4-*.out 2>/dev/null | sort -u | tr '\n' ';')"
  echo "  CPUGUARD integrat: PASS $CGP / FAIL $CGF (așteptat 14/0)"
else echo "  FAIL: cpuprobe nu s-a construit: $(head -3 build-cpuprobe.err | tr '\n' ' ' | cut -c1-200)"; CGF=1; fi
echo "--- 2h: K1g — k1gtest pe ambele GPU (ASTC pe toate drumurile, vederile cu 5 argumente; GG_DIAG_STDERR=1; ≤90 s)"
s=$(date +%s); t 90 env GG_DIAG_STDERR=1 ./k1gtest "$K" > k1g.out 2> k1g.err; r=$?
echo "programul: $(sig $r) în $(( $(date +%s)-s )) s"
grep -a '^K1G' k1g.out | sed 's/^K1G /  /' | cut -c1-220
echo "  drumurile ASTC văzute (o linie pe drum): $(grep -a -o 'GG_WEATHER_ASTC path=[a-z_0-9]*' k1g.err | sed 's/GG_WEATHER_ASTC path=//' | sort -u | tr '\n' ' ')"
echo "  clase reale: $(grep -a -o 'real_class class=[A-Za-z0-9_]* own_hooks=[0-9]*' k1g.err | sort -u | tr '\n' ';' | cut -c1-300)"
echo "  encodere blit cârligate: $(grep -a -o 'blit_hooks class=[A-Za-z0-9_]*' k1g.err | sort -u | sed 's/blit_hooks class=//' | tr '\n' ' ')"
echo "  vederi K1g-a: $(grep -a -c 'GG_TEXVIEW view' k1g.err) jurnalizate, refuzuri swizzle: $(grep -a -c 'GG_TEXVIEW refused' k1g.err)"
grep -a -i -E 'unrecognized|exception|abort|failed assertion' k1g.err | head -3 | cut -c1-200 | sed 's/^/  stderr: /'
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
t 55 log show --start "$S0" --style compact --predicate '(process == "p12s" OR process == "tgtest" OR process == "tgtestc" OR process == "k1gtest") AND (eventMessage CONTAINS "GG_BUFCOH" OR eventMessage CONTAINS "GG_E_R4_NATIVE" OR eventMessage CONTAINS "GG_TEXGUARD" OR eventMessage CONTAINS "GG_WS_CA_DISPLAY_GUARD")' > jurnal.out 2>&1
sed -E 's/^[0-9-]+ [0-9:.]+ +[A-Za-z]+ +//; s/\[[0-9]+:[0-9a-f]+\]//; s/arg=[0-9]+/arg=N/' jurnal.out | grep -a 'GG_' | cut -c1-170 | sort | uniq -c | sort -rn | head -14 | sed 's/^/  /'
echo "  rânduri GG_BUFCOH armed în stderr (o instalare pe proces): $(grep -a -h -c 'GG_BUFCOH armed' err-*.txt | paste -sd+ - | bc 2>/dev/null) în $(ls err-*.txt | wc -l | tr -d ' ') procese (oprit: 1 „disabled”)"
cat err-*.txt 2>/dev/null | grep -a 'GG_BUFCOH' | sed -E 's/^GG_E_KEPLER //; s/arg=[0-9]+/arg=N/' | sort | uniq -c | sort -rn | head -12 | cut -c1-170 | sed 's/^/  stderr: /'
sleep 3; ips=$(find "$HOME/Library/Logs/DiagnosticReports" -maxdepth 1 \( -name 'tgtest*' -o -name 'k1etest-*' -o -name 'k1gtest-*' -o -name 'p12s-*' \) -newer "$W/t0" 2>/dev/null)
if [ -n "$ips" ]; then mkdir -p dovezi; for f in $ips; do cp "$f" dovezi/; rm -f "$f"; echo "  raport de crash al probei (copiat în dovezi, șters din DiagnosticReports): $(basename "$f")"; done; else echo "  niciun raport de crash al programelor de probă"; fi
echo "=== concluzie pe MacBook"
nc=$(grep -a -l -E 'is implemented in both /usr/lib/hao/libGGKeplerFramebuffer|GG_E_KEPLER_NATIVE ADMISSION armed=1' *.err err-*.txt 2>/dev/null | wc -l | tr -d ' ')
nd=$(grep -a -l 'GG_E_KEPLER_NATIVE DISABLED' *.err err-*.txt 2>/dev/null | wc -l | tr -d ' ')
echo "  izolare: procese cu K-ul instalat încărcat lângă cel probat: $nc (așteptat 0); admitere oprită de GG_KEPLER_DISABLE în $nd procese"
echo "  DSGUARD integrat: PASS ${DSP:-?} / LIMITĂ ${DSL:-?} / FAIL ${DSF:-?} (așteptat 29/2/0)"
echo "  CPUGUARD integrat: PASS ${CGP:-?} / FAIL ${CGF:-?} (așteptat 14/0)"
echo "  K1g (k1gtest): $(grep -a '^K1G REZULTAT' k1g.out | sed 's/^K1G REZULTAT //')"
echo "  garda de texturi (K1g): $(grep -a '^TGT REZULTAT' tg.out | sed 's/^TGT REZULTAT //'); cu Cocoa: $(grep -a '^TGT REZULTAT' tgc.out | sed 's/^TGT REZULTAT //'); regresia K1e: $(grep -a '^K1E REZULTAT' k1e.out | sed 's/^K1E REZULTAT //')"
for f in out-*.txt; do tg=${f#out-}; tg=${tg%.txt}; l=$(grep -a '^REZULTAT' "$f" | tail -1 | cut -c1-200); c=$(grep -a '^BUFCOH contoare' "$f" | sed 's/^BUFCOH contoare: //' | cut -c1-150); h=$(grep -a '^SHIM stare' "$f" | sed 's/^SHIM //' | cut -c1-140)
  echo "  $tg: ${l:-FĂRĂ REZULTAT} | $c | $h"; done
fin
EOF
{
echo "GG_VREME_R4_K1G start $(date '+%F %T')"
echo "=== pas 0: verificări (≤30 s)"
gg_mb_gaseste "$TARGET" || { echo "STOP: MacBook-ul nu e găsit în rețea"; echo "GG_VREME_R4_K1G_END (MacBook negăsit)"; exit 1; }
TARGET=$GG_MB_TINTA; mkssh
echo "[$(date +%T)] verific MacBook-ul prin SSH ($TARGET)"
busy=$("${SSH[@]}" 'pgrep -f "Developer/GG-(R3[0-9]b?|R4[0-9]b?|R4-K1F|R4-K1G|R4-BC|R2-DS|VREME-R2|R4-NVD|VREME-P[0-9]+|NVFLICKER-P[0-9]+|SNAP-DUPA|NSURL|PYSPAWN|AGGSPI|MODA|R3-DOCK|DOCK-R|A-SEC|ORIENT)" | tr "\n" " "' 2>/dev/null) || { echo "STOP: MacBook-ul nu răspunde prin SSH"; exit 1; }
gg_mb_noteaza "$("${SSH[@]}" 'scutil --get LocalHostName' 2>/dev/null)"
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
         "$CG/K1f-ds4/DSGuard.m 42b99d7b87c54e483be3442b6e2ebdad54fae6ad1eeaee8f845091481f2e6463" "$CG/K1f-ds4/KeplerHAO.m cea43af5eef59bb8dcabed6cbc2590055f5763c0cda4199e403c8b444f7901d6" "$CG/K1f-ds4/CpuGuard.m 7f50fa2fd71d063659e768b1b1ee35979b23a05ec5be2e624d45ebb5582dd934" "$CG/cpuprobe.m d20168c029ae263e3040dd4c9408f070d18b0d2d70aaa2b751ecf064f5d2879e" \
         "$DS/dsprobe.m d44213e5d52ed8c4f0b8b7cff5aabf6d4378ab5e3b216769ad363ce84086ac7e" "$DS/focus.inc 435ae82e3d2ff5b7a4226a1d7f0e77aafd8557ede1de18c345ea9328548e1c8a" \
         "$K4/WeatherRamp.m 9bd04032e239672aa001fc5da016ffdcca185c4cb582c101eaa6a408e7201a1c" "$K4/WeatherASTC.m 83a279dbab1165ef2be190e293759abfed90352432ac81711ac5c93b2f237467" \
         "$K4/KeplerHAO.m 5a062c14a12efa2524140072d5b1482e2f22b2ca9b306bb67b9386d1a323d316" "$K4/k1gtest.m 001272e86183d7eb1cdb6abe7ae9193773c5cf21b2df7c8bc076754e16ce8449"; do
  set -- $w; [ -f "$1" ] && [ "$(sha "$1")" = "$2" ] && echo "neschimbat: ${1#$G/} ${2:0:8}" || { echo "STOP: $1 lipsește sau diferă"; ok=0; }
done
[ $ok = 1 ] || exit 1
dk=$(diff "$T/KeplerHAO.m" "$S/KeplerHAO.m"); na=$(printf '%s\n' "$dk" | grep -c '^>'); nd=$(printf '%s\n' "$dk" | grep -c '^<')
[ "$na" = 2 ] && [ "$nd" = 0 ] && echo "KeplerHAO.m K1f-bc = K1f-tg + 2 rânduri (declarația și apelul gg_bufcoh_install), nimic șters" || { echo "STOP: KeplerHAO.m K1f-bc nu e K1f-tg + 2 rânduri"; exit 1; }
dk=$(diff "$S/KeplerHAO.m" "$CG/K1f-ds4/KeplerHAO.m"); na=$(printf '%s\n' "$dk" | grep -c '^>'); nd=$(printf '%s\n' "$dk" | grep -c '^<')
[ "$na" = 4 ] && [ "$nd" = 0 ] && echo "KeplerHAO.m K1f-ds4 = K1f-bc + 4 rânduri (declarațiile și apelurile gg_hao_dsguard_install și gg_hao_cpuguard_install), nimic șters" || { echo "STOP: KeplerHAO.m K1f-ds4 nu e K1f-bc + 4 rânduri"; exit 1; }
cmp -s "$CG/K1f-ds4/DSGuard.m" "$DS/K1f-ds3/DSGuard.m" && echo "DSGuard.m K1f-ds4 = r3 din K1f-ds3 (identic)" || { echo "STOP: DSGuard.m diferă de r3"; exit 1; }
dk=$(diff "$CG/K1f-ds4/KeplerHAO.m" "$K4/KeplerHAO.m"); na=$(printf '%s\n' "$dk" | grep -c '^>'); nd=$(printf '%s\n' "$dk" | grep -c '^<')
[ "$na" = 1 ] && [ "$nd" = 1 ] && printf '%s\n' "$dk" | grep -q '^> .*gg_hao_weather_ramp_install(2)' && echo "KeplerHAO.m K1g = K1f-ds4 cu 1 rând schimbat (gg_hao_weather_ramp_install(2), sistemic)" || { echo "STOP: KeplerHAO.m K1g nu e K1f-ds4 + 1 rând"; exit 1; }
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
[ "$k1b" = 57b07924b3696b8d7afbf7ed1548223a0bfb3cc70c9067e4bbb1fef7c343ad18 ] && echo "[$(date +%T)] K1f-bc refăcut = 57b07924b369 (identic cu cel instalat în 0EAC206B)" || echo "[$(date +%T)] ATENȚIE: K1f-bc refăcut = ${k1b:0:12}, nu 57b07924b369 (toolchain diferit?)"
echo "--- K1f-ds4 = K1f-bc + DSGuard.m"
mkdir -p "$L/ds"
cb "${KF[@]}" -c "$CG/K1f-ds4/KeplerHAO.m" -o "$L/kh-ds.o" && \
cb "${MF[@]}" -Wall -Wextra -Wno-unused-parameter -c "$CG/K1f-ds4/DSGuard.m" -o "$L/dsg.o" && \
cb "${MF[@]}" -Wall -Wextra -Wno-unused-parameter -c "$CG/K1f-ds4/CpuGuard.m" -o "$L/cpg.o" && \
cb "${KF[@]}" -dynamiclib -install_name /usr/lib/hao/libGGKeplerFramebuffer.dylib "$L/encoder.o" "$L/kh-ds.o" "$L/wr.o" "$L/astc.o" "$L/tgd.o" "$L/bcm.o" "$L/dsg.o" "$L/cpg.o" -framework Foundation -framework Metal -lobjc -o "$L/ds/libGGKeplerFramebuffer.dylib" || { echo "STOP: K1f-ds4 nu se construiește:"; grep -E 'error|warning' "$L/cc.log" | tail -15 | cut -c1-220; exit 1; }
codesign --force --sign - "$L/ds/libGGKeplerFramebuffer.dylib" >/dev/null 2>&1 && codesign --verify --strict "$L/ds/libGGKeplerFramebuffer.dylib" >/dev/null 2>&1 || { echo "STOP: codesign K1f-ds4"; exit 1; }
k1d=$(sha "$L/ds/libGGKeplerFramebuffer.dylib")
echo "[$(date +%T)] K1f-ds4 construit: $k1d ($(stat -f %z "$L/ds/libGGKeplerFramebuffer.dylib") octeți); avertismente DSGuard.m: $(grep -c 'DSGuard.m.*warning:' "$L/cc.log"), CpuGuard.m: $(grep -c 'CpuGuard.m.*warning:' "$L/cc.log")"
grep -E '(DSGuard|CpuGuard).m.*(warning|error)' "$L/cc.log" | head -5 | cut -c1-200 | sed 's/^/  /'
ex3=$("$nmx" -gU "$L/ds/libGGKeplerFramebuffer.dylib" | awk '{print $3}' | grep -E '^_gg_' | sort | tr '\n' ' ')
nx=$(comm -13 <(printf '%s\n' $ex2) <(printf '%s\n' $ex3) | tr '\n' ' '); echo "K1f-ds4: exporturi noi față de K1f-bc: $nx"
[ "$nx" = "_gg_hao_cpuguard_install _gg_hao_cpuguard_state _gg_hao_cpuguard_stats _gg_hao_dsguard_install _gg_hao_dsguard_pass_stats _gg_hao_dsguard_state _gg_hao_dsguard_stats " ] || { echo "STOP: exporturile noi nu sunt exact cele 4 DSGUARD + 3 CPUGUARD"; exit 1; }
[ -z "$(comm -23 <(printf '%s\n' $ex2) <(printf '%s\n' $ex3))" ] || { echo "STOP: K1f-ds4 a pierdut exporturi ale K1f-bc"; exit 1; }
ci=$(initc "$L/ds/libGGKeplerFramebuffer.dylib"); echo "K1f-ds4: constructori statici: $ci (așteptat 0)"; [ "$ci" = 0 ] || { echo "STOP: K1f-ds4 are constructori"; exit 1; }
d3=$(otool -L "$L/ds/libGGKeplerFramebuffer.dylib" | tail -n +2 | awk '{print $1}')
[ "$d2" = "$d3" ] && echo "K1f-ds4: dependențe = K1f-bc ($(printf '%s\n' "$d3" | wc -l | tr -d ' ') biblioteci)" || { echo "STOP: K1f-ds4 are alte dependențe decât K1f-bc"; exit 1; }
[ "$k1d" = a2a23150e68be6b5da6a4986cbd38239960feb257431671e8327a518ff617c40 ] && echo "[$(date +%T)] K1f-ds4 refăcut = a2a23150e68b (identic cu cel instalat)" || echo "[$(date +%T)] ATENȚIE: K1f-ds4 refăcut = ${k1d:0:12}, nu a2a23150e68b (toolchain diferit?)"
echo "--- K1g = K1f-ds4 + K1g-a (WeatherRamp.m) + K1g-b (WeatherASTC.m) + 1 rând în KeplerHAO.m"
mkdir -p "$L/k1g" "$L/k1g2"
cb "${KF[@]}" -c "$K4/KeplerHAO.m" -o "$L/kh-k1g.o" && \
cb "${MF[@]}" -Wall -Wextra -Wno-unused-parameter -c "$K4/WeatherRamp.m" -o "$L/wr-k1g.o" && \
cb "${MF[@]}" -Wall -Wextra -Wno-unused-parameter -Wno-unguarded-availability-new -I "$E" -c "$K4/WeatherASTC.m" -o "$L/astc-k1g.o" && \
cb "${KF[@]}" -dynamiclib -install_name /usr/lib/hao/libGGKeplerFramebuffer.dylib "$L/encoder.o" "$L/kh-k1g.o" "$L/wr-k1g.o" "$L/astc-k1g.o" "$L/tgd.o" "$L/bcm.o" "$L/dsg.o" "$L/cpg.o" -framework Foundation -framework Metal -lobjc -o "$L/k1g/libGGKeplerFramebuffer.dylib" || { echo "STOP: K1g nu se construiește:"; grep -E 'error|warning' "$L/cc.log" | tail -15 | cut -c1-220; exit 1; }
codesign --force --sign - "$L/k1g/libGGKeplerFramebuffer.dylib" >/dev/null 2>&1 && codesign --verify --strict "$L/k1g/libGGKeplerFramebuffer.dylib" >/dev/null 2>&1 || { echo "STOP: codesign K1g"; exit 1; }
k1g=$(sha "$L/k1g/libGGKeplerFramebuffer.dylib")
echo "[$(date +%T)] K1g construit: $k1g ($(stat -f %z "$L/k1g/libGGKeplerFramebuffer.dylib") octeți); avertismente WeatherRamp.m: $(grep -c 'WeatherRamp.m.*warning:' "$L/cc.log"), WeatherASTC.m: $(grep -c 'WeatherASTC.m.*warning:' "$L/cc.log")"
grep -E '(WeatherRamp|WeatherASTC).m.*(warning|error)' "$L/cc.log" | grep "$K4" | head -6 | cut -c1-220 | sed 's/^/  /'
cb "${KF[@]}" -dynamiclib -install_name /usr/lib/hao/libGGKeplerFramebuffer.dylib "$L/encoder.o" "$L/kh-k1g.o" "$L/wr-k1g.o" "$L/astc-k1g.o" "$L/tgd.o" "$L/bcm.o" "$L/dsg.o" "$L/cpg.o" -framework Foundation -framework Metal -lobjc -o "$L/k1g2/libGGKeplerFramebuffer.dylib" && codesign --force --sign - "$L/k1g2/libGGKeplerFramebuffer.dylib" >/dev/null 2>&1
[ "$(sha "$L/k1g2/libGGKeplerFramebuffer.dylib")" = "$k1g" ] && echo "K1g refăcut identic (aceleași obiecte, a doua legare)" || echo "ATENȚIE: K1g nu se reface identic la a doua legare"
ex4=$("$nmx" -gU "$L/k1g/libGGKeplerFramebuffer.dylib" | awk '{print $3}' | grep -E '^_gg_' | sort | tr '\n' ' ')
nx=$(comm -13 <(printf '%s\n' $ex3) <(printf '%s\n' $ex4) | tr '\n' ' '); echo "K1g: exporturi noi față de K1f-ds4: $nx"
[ "$nx" = "_gg_hao_k1g_astc_stats _gg_hao_texview_stats " ] || { echo "STOP: exporturile noi nu sunt exact cele 2 ale K1g"; exit 1; }
[ -z "$(comm -23 <(printf '%s\n' $ex3) <(printf '%s\n' $ex4))" ] || { echo "STOP: K1g a pierdut exporturi ale K1f-ds4"; exit 1; }
ci=$(initc "$L/k1g/libGGKeplerFramebuffer.dylib"); echo "K1g: constructori statici: $ci (așteptat 0)"; [ "$ci" = 0 ] || { echo "STOP: K1g are constructori"; exit 1; }
d4=$(otool -L "$L/k1g/libGGKeplerFramebuffer.dylib" | tail -n +2 | awk '{print $1}')
[ "$d3" = "$d4" ] && echo "K1g: dependențe = K1f-ds4 ($(printf '%s\n' "$d4" | wc -l | tr -d ' ') biblioteci)" || { echo "STOP: K1g are alte dependențe decât K1f-ds4"; exit 1; }
echo "--- programele de probă"
perl -e 'alarm 60; exec @ARGV' "$cc" "${MF[@]}" -Wall -Wno-unguarded-availability-new "$T/tgtest.m" -framework Foundation -framework Metal -o "$L/tgtest" >> "$L/cc.log" 2>&1 || { echo "STOP: tgtest nu se construiește"; exit 1; }
perl -e 'alarm 60; exec @ARGV' "$cc" "${MF[@]}" -Wall -Wno-unguarded-availability-new "$T/tgtest.m" -framework Foundation -framework Metal -framework Cocoa -framework QuartzCore -o "$L/tgtestc" >> "$L/cc.log" 2>&1 || { echo "STOP: tgtestc nu se construiește"; exit 1; }
perl -e 'alarm 60; exec @ARGV' "$cc" -arch x86_64 -isysroot "$sdk" -mmacosx-version-min=15.0 -O1 -fno-objc-arc -Wall -Wno-deprecated-declarations -Wno-unguarded-availability-new "$T/k1etest.m" -I "$E" -framework Foundation -framework Metal -o "$L/k1etest" >> "$L/cc.log" 2>&1 || { echo "STOP: k1etest nu se construiește"; exit 1; }
perl -e 'alarm 60; exec @ARGV' "$cc" -arch x86_64 -isysroot "$sdk" -mmacosx-version-min=15.0 -O1 -fno-objc-arc -fobjc-exceptions -Wall -Wno-deprecated-declarations -Wno-unguarded-availability-new "$K4/k1gtest.m" -I "$E" -framework Foundation -framework Metal -o "$L/k1gtest" >> "$L/cc.log" 2>&1 || { echo "STOP: k1gtest nu se construiește:"; grep -E 'k1gtest.m.*error' "$L/cc.log" | head -8 | cut -c1-220; exit 1; }
codesign --force --sign - "$L/tgtest" >/dev/null 2>&1; codesign --force --sign - "$L/tgtestc" >/dev/null 2>&1; codesign --force --sign - "$L/k1etest" >/dev/null 2>&1; codesign --force --sign - "$L/k1gtest" >/dev/null 2>&1
mkdir -p "$K4/build"; cp -f "$L/k1g/libGGKeplerFramebuffer.dylib" "$K4/build/"
( cd "$K4" && shasum -a 256 build/libGGKeplerFramebuffer.dylib WeatherRamp.m WeatherASTC.m KeplerHAO.m k1gtest.m > build/SHA256SUMS.txt
  echo "baza: K1f-ds4 a2a23150e68be6b5da6a4986cbd38239960feb257431671e8327a518ff617c40 (instalat; rollback); refăcut aici = $k1d" >> build/SHA256SUMS.txt )
echo "[$(date +%T)] păstrat: $K4/build (K1g + SHA256SUMS.txt); K1f-ds4/build neatins; nimic instalat"
"${SSH[@]}" 'rm -rf "$HOME/Developer/GG-R4-K1G" /tmp/gg-r4-k1g.txt /tmp/gg-r4-k1g-dovezi.tgz; mkdir -p "$HOME/Developer/GG-R4-K1G"' 2>&1
scp -q -o ControlPath="$CP" "${GG_MB_SSHID[@]}" "$L/k1g/libGGKeplerFramebuffer.dylib" "$DS/dsprobe.m" "$DS/focus.inc" "$CG/cpuprobe.m" "$L/tgtest" "$L/tgtestc" "$L/k1etest" "$L/k1gtest" "$S/p12.m" "$S/nv7.m" "$S/nv11.m" "$S/bcshim.c" "$TARGET:Developer/GG-R4-K1G/" || { echo "STOP: copierea a eșuat"; "${SSH[@]}" 'rm -rf "$HOME/Developer/GG-R4-K1G"'; exit 1; }
st=$(printf '%s' "$REMOTE" | "${SSH[@]}" 'cat > "$HOME/Developer/GG-R4-K1G/bc.sh"; nohup bash "$HOME/Developer/GG-R4-K1G/bc.sh" > /tmp/gg-r4-k1g.txt 2>&1 & echo "@@PID $!"' 2>&1)
RP=$(printf '%s\n' "$st" | sed -n 's/^@@PID \([0-9][0-9]*\)$/\1/p' | tail -1)
[ -n "$RP" ] || { echo "STOP: pornirea pe MacBook a eșuat: $st"; exit 1; }
echo "[$(date +%T)] pornit pe MacBook (pid $RP); aștept prima linie (maximum 30 s)"
ok=0; for i in 1 2 3 4 5 6; do sleep 5; "${SSH[@]}" 'grep -q "^VIATA_DS" /tmp/gg-r4-k1g.txt 2>/dev/null' && { ok=1; break; }; done
if [ $ok = 0 ]; then
  echo "STOP: testul de viață a eșuat (fără prima linie în 30 s). Stare:"
  "${SSH[@]}" "ps -o pid,etime,stat,command -p $RP 2>&1 | cut -c1-200; head -c 600 /tmp/gg-r4-k1g.txt; kill -9 $RP 2>/dev/null; rm -rf \$HOME/Developer/GG-R4-K1G /tmp/gg-r4-k1g.txt" 2>&1 | sed 's/^/    /'
  ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1; echo "GG_VREME_R4_K1G_END (eșuat la testul de viață)"; exit 1
fi
echo "[$(date +%T)] test de viață trecut"
n=0; fin=0; t0=$(date +%s); last=$t0; lp=$t0; fail=0; pas="(început)"
PULS='ps -axo pid=,ppid=,etime=,pcpu=,comm= | awk -v r='"$RP"' '"'"'{pp[$1]=$2; l[$1]=$0} END{for(p in pp){q=p; n=0; while(q!="" && q!=r && n<50){q=pp[q]; n++} if(q==r && p!=r) print l[p]}}'"'"' | awk '"'"'$5 !~ /(bash|sh|sleep|perl|ps|awk|date|sed|grep|tr|cut|wc|cat|tee)$/ {c=$5; sub(/.*\//,"",c); printf "%s %s %s%%; ", c, $3, $4}'"'"'; echo; uptime | sed "s/.*load averages*: *//"'
for i in $(seq 1 200); do
  sleep 5
  chunk=$("${SSH[@]}" "f=/tmp/gg-r4-k1g.txt; c=\$(wc -l < \$f 2>/dev/null | tr -d ' '); c=\${c:-0}; [ \$c -gt $n ] && sed -n \"$((n+1)),\${c}p\" \$f; echo \"@@C \$c\"; kill -0 $RP 2>/dev/null && echo '@@VIU 1' || echo '@@VIU 0'" 2>/dev/null) || { fail=$((fail+1)); [ $fail -ge 6 ] && echo "[$(date +%T)] ATENȚIE: SSH nu răspunde de $((fail*5)) s"; continue; }
  fail=0
  c=$(printf '%s\n' "$chunk" | sed -n 's/^@@C \([0-9][0-9]*\)$/\1/p' | tail -1); [ -n "$c" ] || continue
  new=$(printf '%s\n' "$chunk" | grep -v '^@@' | grep -v '^$'); [ -n "$new" ] && { printf '%s\n' "$new"; pas=$(printf '%s\n' "$new" | tail -1 | sed 's/^\[[0-9:]*\] *//' | cut -c1-90); }
  [ "$c" -gt "$n" ] && { n=$c; last=$(date +%s); lp=$last; }
  printf '%s\n' "$chunk" | grep -q GG_DS_REMOTE_END && { fin=1; break; }
  if printf '%s\n' "$chunk" | grep -q '^@@VIU 0'; then
    sleep 2; rest=$("${SSH[@]}" "sed -n '$((n+1)),\$p' /tmp/gg-r4-k1g.txt" 2>/dev/null); [ -n "$rest" ] && printf '%s\n' "$rest"
    printf '%s\n' "$rest" | grep -q GG_DS_REMOTE_END && { fin=1; break; }
    echo "[$(date +%T)] STOP: procesul de pe MacBook (pid $RP) nu mai există și n-a ajuns la final"; break
  fi
  now=$(date +%s)
  if [ $((now-last)) -ge 30 ] && [ $((now-lp)) -ge 30 ]; then lp=$now
    pl=$("${SSH[@]}" "$PULS" 2>/dev/null); act=$(printf '%s\n' "$pl" | sed -n 1p); ld=$(printf '%s\n' "$pl" | sed -n 2p)
    echo "[$(date +%T)] (puls) $(( (now-last)/60 ))m$(( (now-last)%60 ))s fără linii noi, total $(( (now-t0)/60 )) min | pas: $pas | activ: ${act:-nimic în afară de script} | load: ${ld:-?}"
  fi
done
[ $fin = 1 ] || echo "ATENȚIE: proba n-a terminat normal; ieșirea rămâne pe MacBook în /tmp/gg-r4-k1g.txt"
scp -q -o ControlPath="$CP" "${GG_MB_SSHID[@]}" "$TARGET:/tmp/gg-r4-k1g-dovezi.tgz" "$EV" 2>/dev/null && echo "[$(date +%T)] dovezi copiate: $EV" || echo "[$(date +%T)] dovezi: nimic de copiat"
[ $fin = 1 ] && "${SSH[@]}" 'rm -f /tmp/gg-r4-k1g.txt /tmp/gg-r4-k1g-dovezi.tgz; ls -d "$HOME/Developer/GG-R4-K1G" /tmp/gg-r4-k1g.txt /tmp/gg-r4-k1g-dovezi.tgz 2>/dev/null || echo "curățare MacBook: ZERO LEFTOVERS"' 2>&1
ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1
echo "GG_VREME_R4_K1G_END $(date '+%F %T')"
} 2>&1 | tee "$OUT"
# ---- verdictul, citit automat de instalarea K1g (o singură linie, la final)
KB="$K4/build/libGGKeplerFramebuffer.dylib"; r=""
grep -a -q 'STOP:' "$OUT" && r="${r}STOP,"
grep -a -q 'GG_DS_REMOTE_END' "$OUT" && grep -a -q 'ZERO LEFTOVERS' "$OUT" || r="${r}proba_MacBook_neterminata,"
grep -a 'DSGUARD integrat: PASS' "$OUT" | tail -1 | grep -q 'PASS 29 / LIMITĂ 2 / FAIL 0 ' || r="${r}DSGUARD,"
grep -a 'CPUGUARD integrat: PASS' "$OUT" | tail -1 | grep -q 'PASS 14 / FAIL 0 ' || r="${r}CPUGUARD,"
tl=$(grep -a 'garda de texturi (K1g):' "$OUT" | tail -1)
grep -a '  K1g (k1gtest): ' "$OUT" | tail -1 | grep -q 'K1g (k1gtest): PASS' || r="${r}K1G,"
grep -a -q 'K1g refăcut identic' "$OUT" || r="${r}K1g_nereproductibil,"
grep -a -q 'izolare: procese cu K-ul instalat încărcat lângă cel probat: 0 (așteptat 0)' "$OUT" || r="${r}proba_contaminata,"
case "$tl" in *": PASS (PASS=22 FAIL=0); cu Cocoa: PASS (PASS=22 FAIL=0);"*) ;;   # r3: după S3 (garda compilatorului), randarea NVIDIA trece
  *": FAIL (PASS=21 FAIL=1); cu Cocoa:"*) grep -a -q 'FAIL NVIDIA GeForce GT 650M: atașamente convertite' "$OUT" || r="${r}TEXGUARD_alt_FAIL,";; *) r="${r}TEXGUARD,";; esac
case "$tl" in *"regresia K1e: PASS"*) ;; *) r="${r}K1e,";; esac
grep -a -q 'CG GPU Intel HD Graphics 4000 (MTLIGAccelDevice)' "$OUT" || r="${r}fara_Intel_HD4000,"
[ -f "$KB" ] || r="${r}fara_binar,"
if [ -z "$r" ]; then
  ks=$(shasum -a 256 "$KB" | awk '{print $1}'); ku=$(otool -l "$KB" | awk '$1=="uuid"{print $2; exit}'); kz=$(stat -f %z "$KB")
  grep -q "^$ks  build/libGGKeplerFramebuffer.dylib" "$K4/build/SHA256SUMS.txt" || r="${r}SHA256SUMS,"
fi
if [ -z "$r" ]; then VL="GG_VREME_R4_VERDICT=PASS sha=$ks uuid=$ku size=$kz path=$KB"; RC=0
else VL="GG_VREME_R4_VERDICT=FAIL motiv=${r%,}"; RC=1; fi
echo "$VL" | tee -a "$OUT"
echo; echo "Raport: $OUT"
exit $RC

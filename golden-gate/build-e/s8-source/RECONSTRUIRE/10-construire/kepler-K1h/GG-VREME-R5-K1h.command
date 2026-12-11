#!/bin/bash
# GG-VREME-R5-K1h — construiește K1h = K1g 275d24e9 (instalat în S4) + GG-LEGACY-METAL-ASTC r3 (formatul logic) + CPUGUARD r2 (scrieri
#   CPU în ținte multisample, masca radar a Vremii) OFFLINE pe iMac și îl verifică AUTOMAT pe MacBook (proba privată). Nimic instalat,
#   nimic modificat în sistem, nicio parolă de sudo. WindowServer, macOS, OCLP, PSP, EFI, Cryptex: neatinse.
# De ce (S4-colect 11.12 00:47 + upstream lythka/hao-patcher b65768bf, 76bab155): dalele de precipitații sosesc (ktx_8x8_ldr, 512×512),
#   dar WeatherMaps încarcă dala doar dacă texture.pixelFormat == 212, iar textura emulată de K1g răspundea 70 → toate dalele aruncate;
#   masca radar (4× MSAA Stencil8) scrisă din CPU nu ajungea în țintă (blitul r1 nu e valid pentru multisample).
# Ce se schimbă față de K1g (un singur fișier la instalare, separat: /usr/lib/hao/libGGKeplerFramebuffer.dylib):
#   WeatherASTC.m  r3: -pixelFormat al texturilor/vederilor emulate = 212/194 pentru aplicație, RGBA8 pentru stiva Metal
#                  (comutator de probă GG_ASTC_REPORT_RGBA8=1); exporturi noi _gg_hao_k1h_astc_stats, _gg_hao_k1h_astc_formats
#   CpuGuard.m     r2: replaceRegion/getBytes pe ORICE textură multisample: Stencil8 prin pase pe biți, culoare printr-un desen,
#                  getBytes din umbra CPU (comutator de probă GG_CPUGUARD_MS_DISABLE=1); export nou _gg_hao_cpuguard_ms_stats
#   restul surselor K1g neschimbate (WeatherRamp.m, KeplerHAO.m, TexGuard, BufCoherence, DSGuard, Encoder)
#   pas 0 (≤30 s)  verificări: MacBook liber, Xcode/SDK, toate sursele cu sha-urile lor
#   pas 1 (≤3 min, iMac) construire: K1g refăcut (reproductibilitate față de 275d24e9 instalat), K1h; verificări binare (exporturi
#                  noi = exact cele 3, niciun export pierdut, 0 constructori, aceleași dependențe, a doua legare identică)
#   pas 2 (≤12 min, MacBook) garda de texturi, K1e, matricea DSGUARD (29/2/0), CPUGUARD r1 (14/0), k1gtest cu comportamentul K1g
#                  (comutatorul GG_ASTC_REPORT_RGBA8=1), k1htest complet pe ambele GPU și k1htest de control (GG_DIAG_STDERR=1)
# Rezultat păstrat: ~/Desktop/Golden/GG-VREME-R5/K1h/build/ (biblioteca + SHA256SUMS.txt). ZERO LEFTOVERS pe MacBook și în /tmp.
# Linia finală: GG_VREME_R5_VERDICT=PASS sha=… uuid=… | FAIL motiv=…
# r2 (11.12 01:30): rularea 01:21 a trecut tot (DSGUARD 29/2/0, CPUGUARD 14/0, k1gtest PASS, k1htest PASS pe ambele GPU, controlul
#   PASS), în afară de 2 linii din tgtest: „ASTC 8×8 (K1e) înlănțuit cu garda → creată fmt 212”. tgtest (scris pentru K1f) cere ca
#   programul de probă — un apelant din afara stivei Metal — să vadă 70; K1h îi răspunde intenționat 212 (exact reparația), iar
#   k1htest arată că driverul are în continuare 70 și că dala e corectă. Deci tgtest rulează acum, ca k1gtest, cu comportamentul K1g
#   (GG_ASTC_REPORT_RGBA8=1); formatul logic rămâne probat de k1htest. Nimic altceva schimbat.
set -u
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
G="$HOME/Desktop/Golden"; D="$G/GG-R4"; S="$D/K1f-bc"; T="$D/K1f-tg"; DS="$G/GG-VREME-R2/DSGUARD"; CG="$G/GG-VREME-R3/CPUGUARD"; K4="$G/GG-VREME-R4/K1g"; K5="$G/GG-VREME-R5/K1h"; TARGET="${1:-}"
C="$G/GG-METAL-KEPLER-R1-Candidat"; E="$G/GG-VREME-R1/K1e"
STAMP=$(date +%Y%m%d-%H%M%S); OUT="$G/GG-VREME-R5/rapoarte/Raport-VREME-R5-K1h-$STAMP.txt"; EV="$G/GG-VREME-R5/rapoarte/Dovezi-VREME-R5-K1h-$STAMP.tgz"; mkdir -p "$G/GG-VREME-R5/rapoarte"
CP="/tmp/gg-r5k1h-%C"
. "$G/GG-RETEA/gg-macbook.sh" || { echo "STOP: lipsește GG-RETEA/gg-macbook.sh"; exit 1; }
mkssh(){ SSH=(ssh -o ConnectTimeout=30 -o ServerAliveInterval=30 -o ServerAliveCountMax=40 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=30m "${GG_MB_SSHID[@]}" "$TARGET"); }
L=$(mktemp -d /tmp/gg-r5k1h.XXXXXX); trap 'rm -rf "$L"' EXIT
sha() { shasum -a 256 "$1" | awk '{print $1}'; }
initc() { otool -l "$1" | perl -ne '$s=$1 if /sectname (__mod_init_func|__init_offsets)/; if($s && /^\s+size (0x[0-9a-f]+)/){ $n+=hex($1)/($s eq "__init_offsets"?4:8); $s="" } END{print $n+0}'; }
read -r -d '' REMOTE <<'EOF'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
export GG_KEPLER_DISABLE=1   # r2: K1f-ds4-ul instalat nu se armează în programele de probă (doar biblioteca probată, ca în R3)
W="$HOME/Developer/GG-R5-K1H"
echo "VIATA_DS $(date '+%F %T') pid $$"
cd "$W" || { echo "STOP: nu pot intra în $W"; echo GG_DS_REMOTE_END; exit 1; }
exec > >(while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done) 2>&1
t(){ perl -e 'my $s=shift; my $p=fork; if(!$p){setpgrp(0,0); exec @ARGV or exit 127} $SIG{ALRM}=sub{kill "KILL",-$p; exit 124}; alarm $s; waitpid $p,0; my $r=$?; exit(($r & 127) ? 128+($r & 127) : $r>>8)' "$@"; }
sig(){ case $1 in 124) echo "TIMEOUT";; 13[0-9]|14[0-9]) echo "semnal $(( $1-128 ))";; *) echo "rc=$1";; esac; }
fin(){ mkdir -p dovezi; cp -f *.out *.err out-*.txt err-*.txt build-*.err dovezi/ 2>/dev/null; find "$HOME/Library/Logs/DiagnosticReports" -maxdepth 1 \( -name 'dsprobe*' -o -name 'cpuprobe*' -o -name 'k1htest*' -o -name 'k1gtest*' -o -name 'tgtest*' -o -name 'k1etest*' \) -newer "$W/t0" -exec mv {} dovezi/ \; 2>/dev/null
  t 60 tar czf /tmp/gg-r5-k1h-dovezi.tgz -C "$W" dovezi 2>/dev/null && echo "dovezi: $(du -k /tmp/gg-r5-k1h-dovezi.tgz | cut -f1) KB"
  cd "$HOME"; rm -rf "$W"; echo GG_DS_REMOTE_END; exit 0; }
touch "$W/t0"; S0=$(date '+%F %T')
K="$W/libGGKeplerFramebuffer.dylib"
echo "=== pas 2: pe MacBook (≤12 min, automat)"
echo "izolare: GG_KEPLER_DISABLE=1 pentru toate programele de probă (K1g-ul instalat nu se încarcă lângă biblioteca probată)"
echo "sistem: $(sw_vers -productVersion) ($(sw_vers -buildVersion)); instalat acum: K1 $(shasum -a 256 /usr/lib/hao/libGGKeplerFramebuffer.dylib 2>/dev/null | cut -c1-12)"
echo "probat (neinstalat): K1h $(shasum -a 256 "$K" | cut -c1-12)"
[ -x tgtest ] && [ -x k1etest ] && [ -x k1gtest ] && [ -x k1htest ] && [ -f "$K" ] && [ -f dsprobe.m ] && [ -f cpuprobe.m ] || { echo "STOP: lipsesc fișierele probei"; fin; }
echo "--- 2a: garda de texturi cu K1h, comportamentul K1g (GG_ASTC_REPORT_RGBA8=1; ≤120 s; așteptat 22/0, sau 21/1 cu singurul FAIL = randarea NVIDIA)"
s=$(date +%s); t 120 env GG_ASTC_REPORT_RGBA8=1 ./tgtest "$K" > tg.out 2> tg.err; r=$?
echo "programul: $(sig $r) în $(( $(date +%s)-s )) s"
grep -a -E '^TGT (PASS|FAIL|REZULTAT)' tg.out | sed 's/^TGT //' | cut -c1-200
echo "--- 2b: regresia K1e cu K1h (≤60 s)"
s=$(date +%s); t 60 ./k1etest "$K" > k1e.out 2> k1e.err; r=$?
echo "programul: $(sig $r) în $(( $(date +%s)-s )) s"
grep -a '^K1E REZULTAT' k1e.out | sed 's/^K1E /  /' | cut -c1-200
grep -a -i -E 'unrecognized|exception|abort|failed assertion' k1e.err | head -3 | cut -c1-200 | sed 's/^/  stderr: /'
echo "--- 2b': matricea DSGUARD cu garda INTEGRATĂ în K1h (armat prin gg_hao_kepler_arm; fiecare caz ≤40 s)"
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
  echo "  armarea în K1h: $(grep -a -h 'GG_DSGUARD armed' ds-pipe-intel.err | head -1 | cut -c1-160)"
  echo "  DSGUARD integrat: PASS $DSP / LIMITĂ $DSL / FAIL $DSF (așteptat 29/2/0; LIMITĂ = f_mixed doar acolo unde umbra rămâne: NVIDIA și Intel forțat; f_mixed pe Intel nativ trebuie PASS; ctl = garda oprită prin GG_DSGUARD_DISABLE=1, trebuie să cadă ca Vremea)"
else echo "  FAIL: dsprobe nu s-a construit: $(head -3 build-dsprobe.err | tr '\n' ' ' | cut -c1-200)"; DSF=1; fi
echo "--- 2b'': CPUGUARD r1 (căile non-multisample) integrat în K1h (armat prin gg_hao_kepler_arm; fiecare caz ≤40 s). ctl_* = garda oprită, informativ"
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
echo "--- 2e: k1gtest cu comportamentul K1g (GG_ASTC_REPORT_RGBA8=1: formatul logic oprit, restul K1h activ; ≤90 s)"
s=$(date +%s); t 90 env GG_DIAG_STDERR=1 GG_ASTC_REPORT_RGBA8=1 ./k1gtest "$K" > k1g.out 2> k1g.err; r=$?
echo "programul: $(sig $r) în $(( $(date +%s)-s )) s"
grep -a -E '^K1G (REZULTAT|  FAIL)' k1g.out | sed 's/^K1G /  /' | cut -c1-220
grep -a -i -E 'unrecognized|exception|abort|failed assertion' k1g.err | head -3 | cut -c1-200 | sed 's/^/  stderr: /'
echo "--- 2f: K1h — k1htest complet pe ambele GPU (formatul logic, masca radar MSAA, culoare MSAA; GG_DIAG_STDERR=1; ≤150 s)"
s=$(date +%s); t 150 env GG_DIAG_STDERR=1 ./k1htest "$K" full > k1h.out 2> k1h.err; r=$?
echo "programul: $(sig $r) în $(( $(date +%s)-s )) s"
grep -a '^K1H' k1h.out | sed 's/^K1H /  /' | cut -c1-220
echo "  jurnal K1h: $(grep -a -o -E 'k1h_logical_format=[a-zA-Z_()0-9]+|stack_images=[0-9]+|GG_WEATHER_ASTC path=logical_format|logical_format=[0-9]+ caller=[A-Za-z0-9_.+-]+|GG_CPUGUARD (armed r2|ms_[a-z_]+)' k1h.err | sort | uniq -c | tr '\n' ';' | tr -s ' ' | cut -c1-600)"
grep -a -i -E 'unrecognized|exception|abort|failed assertion|ms_library_failed|ms_pipeline_failed|ms_object_failed' k1h.err | head -4 | cut -c1-220 | sed 's/^/  stderr: /'
echo "--- 2g: K1h — k1htest de control (GG_ASTC_REPORT_RGBA8=1: defectul Vremii trebuie să reapară; ≤60 s)"
s=$(date +%s); t 60 env GG_DIAG_STDERR=1 GG_ASTC_REPORT_RGBA8=1 ./k1htest "$K" kill > k1hk.out 2> k1hk.err; r=$?
echo "programul: $(sig $r) în $(( $(date +%s)-s )) s"
grep -a -E '^K1H (REZULTAT|  (PASS|FAIL|INFO))' k1hk.out | sed 's/^K1H /  /' | cut -c1-220
sleep 3; ips=$(find "$HOME/Library/Logs/DiagnosticReports" -maxdepth 1 \( -name 'tgtest*' -o -name 'k1etest-*' -o -name 'k1gtest-*' -o -name 'k1htest-*' -o -name 'dsprobe*' -o -name 'cpuprobe*' \) -newer "$W/t0" 2>/dev/null)
if [ -n "$ips" ]; then mkdir -p dovezi; for f in $ips; do cp "$f" dovezi/; echo "  raport de crash al probei (copiat în dovezi): $(basename "$f") $(grep -a -o -E '"(exception|type)" *: *"[A-Z_]+"' "$f" | head -2 | tr '\n' ' ')"; done; else echo "  niciun raport de crash al programelor de probă"; fi
echo "=== concluzie pe MacBook"
nc=$(grep -a -l -E 'is implemented in both /usr/lib/hao/libGGKeplerFramebuffer|GG_E_KEPLER_NATIVE ADMISSION armed=1' *.err 2>/dev/null | wc -l | tr -d ' ')
echo "  izolare: procese cu K-ul instalat încărcat lângă cel probat: $nc (așteptat 0)"
echo "  DSGUARD integrat: PASS ${DSP:-?} / LIMITĂ ${DSL:-?} / FAIL ${DSF:-?} (așteptat 29/2/0)"
echo "  CPUGUARD integrat: PASS ${CGP:-?} / FAIL ${CGF:-?} (așteptat 14/0)"
echo "  garda de texturi (K1h): $(grep -a '^TGT REZULTAT' tg.out | sed 's/^TGT REZULTAT //'); regresia K1e: $(grep -a '^K1E REZULTAT' k1e.out | sed 's/^K1E REZULTAT //')"
echo "  K1g (k1gtest, comportament K1g): $(grep -a '^K1G REZULTAT' k1g.out | sed 's/^K1G REZULTAT //')"
echo "  K1h (k1htest complet): $(grep -a '^K1H REZULTAT' k1h.out | sed 's/^K1H REZULTAT //')"
echo "  K1h (k1htest control): $(grep -a '^K1H REZULTAT' k1hk.out | sed 's/^K1H REZULTAT //')"
fin
EOF
{
echo "GG_VREME_R5_K1H start $(date '+%F %T')"
echo "=== pas 0: verificări (≤30 s)"
gg_mb_gaseste "$TARGET" || { echo "STOP: MacBook-ul nu e găsit în rețea"; echo "GG_VREME_R5_K1H_END (MacBook negăsit)"; exit 1; }
TARGET=$GG_MB_TINTA; mkssh
echo "[$(date +%T)] verific MacBook-ul prin SSH ($TARGET)"
busy=$("${SSH[@]}" 'pgrep -f "Developer/GG-(R3[0-9]b?|R4[0-9]b?|R4-K1F|R4-K1G|R5-K1H|R4-BC|R2-DS|VREME-R2|R4-NVD|VREME-P[0-9]+|NVFLICKER-P[0-9]+|SNAP-DUPA|NSURL|PYSPAWN|AGGSPI|MODA|R3-DOCK|DOCK-R|A-SEC|ORIENT)" | tr "\n" " "' 2>/dev/null) || { echo "STOP: MacBook-ul nu răspunde prin SSH"; exit 1; }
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
         "$C/kepler/frontend.h 3c16f895e158e75f4aa1e8b2547214b13094c5e853556479def5cb3219a5553f" "$E/gg_at.h 05e9af793b58f478af0536e8783db72bf46f4954518a45a398c42dc6f8714ef0" \
         "$T/TexGuard.m bca114e42b4d3c59c28c61ee2e472b92fa421c143e9e7a89d3c113d24d41c24d" "$T/tgtest.m 0e549181b3b7a16466cb7b570e73ab171e232eebc8da98663e70bbb62e162263" \
         "$T/k1etest.m e115b689396428be44e78fd44946286db9936f920b1cf37a42509c68b6ec2729" \
         "$S/BufCoherence.m f70297905b240e020d93de2f3bea592ce3fa267c1d1458f63bb53859bfe202fd" "$S/bc_k1f.h b779349edcbc72493a165c551ec27a37cdeca014b15216a2bd8af5e7bb7e6723" \
         "$CG/K1f-ds4/DSGuard.m 42b99d7b87c54e483be3442b6e2ebdad54fae6ad1eeaee8f845091481f2e6463" "$CG/K1f-ds4/CpuGuard.m 7f50fa2fd71d063659e768b1b1ee35979b23a05ec5be2e624d45ebb5582dd934" "$CG/cpuprobe.m d20168c029ae263e3040dd4c9408f070d18b0d2d70aaa2b751ecf064f5d2879e" \
         "$DS/dsprobe.m d44213e5d52ed8c4f0b8b7cff5aabf6d4378ab5e3b216769ad363ce84086ac7e" "$DS/focus.inc 435ae82e3d2ff5b7a4226a1d7f0e77aafd8557ede1de18c345ea9328548e1c8a" \
         "$K4/WeatherRamp.m 9bd04032e239672aa001fc5da016ffdcca185c4cb582c101eaa6a408e7201a1c" "$K4/WeatherASTC.m 83a279dbab1165ef2be190e293759abfed90352432ac81711ac5c93b2f237467" \
         "$K4/KeplerHAO.m 5a062c14a12efa2524140072d5b1482e2f22b2ca9b306bb67b9386d1a323d316" "$K4/k1gtest.m 001272e86183d7eb1cdb6abe7ae9193773c5cf21b2df7c8bc076754e16ce8449" \
         "$K5/WeatherASTC.m b0ccd97f9c31f1a02fb86387da15cfd1f799593dc1159412d82f802587c91955" "$K5/CpuGuard.m 94ca898f0eb7fada78463c765d0aee89294f37c6056af761bcfd9c1f91fdd637" "$K5/k1htest.m 3b6eb2dd311af218f238a44f4529446adacc9158551abb35be3852b62ed2dcd1"; do
  set -- $w; [ -f "$1" ] && [ "$(sha "$1")" = "$2" ] && echo "neschimbat: ${1#$G/} ${2:0:8}" || { echo "STOP: $1 lipsește sau diferă"; ok=0; }
done
[ $ok = 1 ] || exit 1
echo "=== pas 1: construire pe iMac (≤3 min)"
KF=(-arch x86_64 -isysroot "$sdk" -mmacosx-version-min=15.0 -O2 -fobjc-arc -fblocks -Wno-deprecated-declarations)
MF=(-arch x86_64 -isysroot "$sdk" -mmacosx-version-min=15.0 -O2 -fno-objc-arc -fblocks -Wno-deprecated-declarations)
EF=(-include "$C/kepler/kepler_log.h" -DFBState=GGK1FBState -DFBFramebufferFunction=GGFramebufferFunction -DFBFramebufferVertexFunction=GGFramebufferVertexFunction -I "$C/kepler")
cb() { perl -e 'alarm 60; exec @ARGV' "$cc" "$@" >> "$L/cc.log" 2>&1; }
LK() { cb "${KF[@]}" -dynamiclib -install_name /usr/lib/hao/libGGKeplerFramebuffer.dylib "$L/encoder.o" "$L/kh-k1g.o" "$L/wr-k1g.o" "$1" "$L/tgd.o" "$L/bcm.o" "$L/dsg.o" "$2" -framework Foundation -framework Metal -lobjc -o "$3" && codesign --force --sign - "$3" >/dev/null 2>&1 && codesign --verify --strict "$3" >/dev/null 2>&1; }
mkdir -p "$L/k1g" "$L/k1h" "$L/k1h2"
cb "${KF[@]}" "${EF[@]}" -c "$C/kepler/Encoder.m" -o "$L/encoder.o" && cb "${KF[@]}" -c "$K4/KeplerHAO.m" -o "$L/kh-k1g.o" && \
cb "${MF[@]}" -Wall -Wextra -Wno-unused-parameter -c "$K4/WeatherRamp.m" -o "$L/wr-k1g.o" && \
cb "${MF[@]}" -Wall -Wextra -Wno-unused-parameter -Wno-unguarded-availability-new -I "$E" -c "$K4/WeatherASTC.m" -o "$L/astc-k1g.o" && \
cb "${MF[@]}" -Wall -Wextra -Wno-unused-parameter -c "$T/TexGuard.m" -o "$L/tgd.o" && \
cb "${MF[@]}" -Wall -Wextra -Wno-unused-parameter -include "$S/bc_k1f.h" -c "$S/BufCoherence.m" -o "$L/bcm.o" && \
cb "${MF[@]}" -Wall -Wextra -Wno-unused-parameter -c "$CG/K1f-ds4/DSGuard.m" -o "$L/dsg.o" && \
cb "${MF[@]}" -Wall -Wextra -Wno-unused-parameter -c "$CG/K1f-ds4/CpuGuard.m" -o "$L/cpg-k1g.o" && \
LK "$L/astc-k1g.o" "$L/cpg-k1g.o" "$L/k1g/libGGKeplerFramebuffer.dylib" || { echo "STOP: K1g nu se reconstruiește:"; grep -E 'error' "$L/cc.log" | tail -10 | cut -c1-200; exit 1; }
k1g=$(sha "$L/k1g/libGGKeplerFramebuffer.dylib")
[ "$k1g" = 275d24e9d99f77f0fd3aa8840146db85dc21ff23552c3d2c9a49d3607c538278 ] && echo "[$(date +%T)] K1g refăcut = 275d24e9d99f (identic cu cel instalat în S4)" || echo "[$(date +%T)] ATENȚIE: K1g refăcut = ${k1g:0:12}, nu 275d24e9d99f (toolchain diferit?)"
echo "--- K1h = K1g + WeatherASTC.m r3 + CpuGuard.m r2"
cb "${MF[@]}" -Wall -Wextra -Wno-unused-parameter -Wno-unguarded-availability-new -I "$E" -c "$K5/WeatherASTC.m" -o "$L/astc-k1h.o" && \
cb "${MF[@]}" -Wall -Wextra -Wno-unused-parameter -c "$K5/CpuGuard.m" -o "$L/cpg-k1h.o" && \
LK "$L/astc-k1h.o" "$L/cpg-k1h.o" "$L/k1h/libGGKeplerFramebuffer.dylib" || { echo "STOP: K1h nu se construiește:"; grep -E 'error|warning' "$L/cc.log" | grep "$K5" | tail -15 | cut -c1-220; exit 1; }
k1h=$(sha "$L/k1h/libGGKeplerFramebuffer.dylib")
echo "[$(date +%T)] K1h construit: $k1h ($(stat -f %z "$L/k1h/libGGKeplerFramebuffer.dylib") octeți); avertismente WeatherASTC.m: $(grep "$K5/WeatherASTC.m" "$L/cc.log" | grep -c 'warning:'), CpuGuard.m: $(grep "$K5/CpuGuard.m" "$L/cc.log" | grep -c 'warning:')"
grep -E '(WeatherASTC|CpuGuard).m.*(warning|error)' "$L/cc.log" | grep "$K5" | head -6 | cut -c1-220 | sed 's/^/  /'
LK "$L/astc-k1h.o" "$L/cpg-k1h.o" "$L/k1h2/libGGKeplerFramebuffer.dylib"
[ "$(sha "$L/k1h2/libGGKeplerFramebuffer.dylib")" = "$k1h" ] && echo "K1h refăcut identic (aceleași obiecte, a doua legare)" || echo "ATENȚIE: K1h nu se reface identic la a doua legare"
ex4=$("$nmx" -gU "$L/k1g/libGGKeplerFramebuffer.dylib" | awk '{print $3}' | grep -E '^_gg_' | sort | tr '\n' ' ')
ex5=$("$nmx" -gU "$L/k1h/libGGKeplerFramebuffer.dylib" | awk '{print $3}' | grep -E '^_gg_' | sort | tr '\n' ' ')
nx=$(comm -13 <(printf '%s\n' $ex4) <(printf '%s\n' $ex5) | tr '\n' ' '); echo "K1h: exporturi noi față de K1g: $nx"
[ "$nx" = "_gg_hao_cpuguard_ms_stats _gg_hao_k1h_astc_formats _gg_hao_k1h_astc_stats " ] || { echo "STOP: exporturile noi nu sunt exact cele 3 ale K1h"; exit 1; }
[ -z "$(comm -23 <(printf '%s\n' $ex4) <(printf '%s\n' $ex5))" ] || { echo "STOP: K1h a pierdut exporturi ale K1g"; exit 1; }
ci=$(initc "$L/k1h/libGGKeplerFramebuffer.dylib"); echo "K1h: constructori statici: $ci (așteptat 0)"; [ "$ci" = 0 ] || { echo "STOP: K1h are constructori"; exit 1; }
d4=$(otool -L "$L/k1g/libGGKeplerFramebuffer.dylib" | tail -n +2 | awk '{print $1}'); d5=$(otool -L "$L/k1h/libGGKeplerFramebuffer.dylib" | tail -n +2 | awk '{print $1}')
[ "$d4" = "$d5" ] && echo "K1h: dependențe = K1g ($(printf '%s\n' "$d5" | wc -l | tr -d ' ') biblioteci)" || { echo "STOP: K1h are alte dependențe decât K1g"; exit 1; }
echo "--- programele de probă"
TF=(-arch x86_64 -isysroot "$sdk" -mmacosx-version-min=15.0 -O1 -fno-objc-arc -fobjc-exceptions -Wall -Wno-deprecated-declarations -Wno-unguarded-availability-new)
perl -e 'alarm 60; exec @ARGV' "$cc" "${MF[@]}" -Wall -Wno-unguarded-availability-new "$T/tgtest.m" -framework Foundation -framework Metal -o "$L/tgtest" >> "$L/cc.log" 2>&1 || { echo "STOP: tgtest nu se construiește"; exit 1; }
perl -e 'alarm 60; exec @ARGV' "$cc" "${TF[@]}" "$T/k1etest.m" -I "$E" -framework Foundation -framework Metal -o "$L/k1etest" >> "$L/cc.log" 2>&1 || { echo "STOP: k1etest nu se construiește"; exit 1; }
perl -e 'alarm 60; exec @ARGV' "$cc" "${TF[@]}" "$K4/k1gtest.m" -I "$E" -framework Foundation -framework Metal -o "$L/k1gtest" >> "$L/cc.log" 2>&1 || { echo "STOP: k1gtest nu se construiește"; exit 1; }
perl -e 'alarm 60; exec @ARGV' "$cc" "${TF[@]}" "$K5/k1htest.m" -I "$E" -framework Foundation -framework Metal -o "$L/k1htest" >> "$L/cc.log" 2>&1 || { echo "STOP: k1htest nu se construiește:"; grep -E 'k1htest.m.*error' "$L/cc.log" | head -8 | cut -c1-220; exit 1; }
for p in tgtest k1etest k1gtest k1htest; do codesign --force --sign - "$L/$p" >/dev/null 2>&1; done
mkdir -p "$K5/build"; cp -f "$L/k1h/libGGKeplerFramebuffer.dylib" "$K5/build/"
( cd "$K5" && shasum -a 256 build/libGGKeplerFramebuffer.dylib WeatherASTC.m CpuGuard.m k1htest.m > build/SHA256SUMS.txt
  echo "baza: K1g 275d24e9d99f77f0fd3aa8840146db85dc21ff23552c3d2c9a49d3607c538278 (instalat în S4; rollback); refăcut aici = $k1g" >> build/SHA256SUMS.txt )
echo "[$(date +%T)] păstrat: $K5/build (K1h + SHA256SUMS.txt); nimic instalat"
"${SSH[@]}" 'rm -rf "$HOME/Developer/GG-R5-K1H" /tmp/gg-r5-k1h.txt /tmp/gg-r5-k1h-dovezi.tgz; mkdir -p "$HOME/Developer/GG-R5-K1H"' 2>&1
scp -q -o ControlPath="$CP" "${GG_MB_SSHID[@]}" "$L/k1h/libGGKeplerFramebuffer.dylib" "$DS/dsprobe.m" "$DS/focus.inc" "$CG/cpuprobe.m" "$L/tgtest" "$L/k1etest" "$L/k1gtest" "$L/k1htest" "$TARGET:Developer/GG-R5-K1H/" || { echo "STOP: copierea a eșuat"; "${SSH[@]}" 'rm -rf "$HOME/Developer/GG-R5-K1H"'; exit 1; }
st=$(printf '%s' "$REMOTE" | "${SSH[@]}" 'cat > "$HOME/Developer/GG-R5-K1H/bc.sh"; nohup bash "$HOME/Developer/GG-R5-K1H/bc.sh" > /tmp/gg-r5-k1h.txt 2>&1 & echo "@@PID $!"' 2>&1)
RP=$(printf '%s\n' "$st" | sed -n 's/^@@PID \([0-9][0-9]*\)$/\1/p' | tail -1)
[ -n "$RP" ] || { echo "STOP: pornirea pe MacBook a eșuat: $st"; exit 1; }
echo "[$(date +%T)] pornit pe MacBook (pid $RP); aștept prima linie (maximum 30 s)"
ok=0; for i in 1 2 3 4 5 6; do sleep 5; "${SSH[@]}" 'grep -q "^VIATA_DS" /tmp/gg-r5-k1h.txt 2>/dev/null' && { ok=1; break; }; done
if [ $ok = 0 ]; then
  echo "STOP: testul de viață a eșuat (fără prima linie în 30 s). Stare:"
  "${SSH[@]}" "ps -o pid,etime,stat,command -p $RP 2>&1 | cut -c1-200; head -c 600 /tmp/gg-r5-k1h.txt; kill -9 $RP 2>/dev/null; rm -rf \$HOME/Developer/GG-R5-K1H /tmp/gg-r5-k1h.txt" 2>&1 | sed 's/^/    /'
  ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1; echo "GG_VREME_R5_K1H_END (eșuat la testul de viață)"; exit 1
fi
echo "[$(date +%T)] test de viață trecut"
n=0; fin=0; t0=$(date +%s); last=$t0; lp=$t0; fail=0; pas="(început)"
PULS='ps -axo pid=,ppid=,etime=,pcpu=,comm= | awk -v r='"$RP"' '"'"'{pp[$1]=$2; l[$1]=$0} END{for(p in pp){q=p; n=0; while(q!="" && q!=r && n<50){q=pp[q]; n++} if(q==r && p!=r) print l[p]}}'"'"' | awk '"'"'$5 !~ /(bash|sh|sleep|perl|ps|awk|date|sed|grep|tr|cut|wc|cat|tee)$/ {c=$5; sub(/.*\//,"",c); printf "%s %s %s%%; ", c, $3, $4}'"'"'; echo; uptime | sed "s/.*load averages*: *//"'
for i in $(seq 1 200); do
  sleep 5
  chunk=$("${SSH[@]}" "f=/tmp/gg-r5-k1h.txt; c=\$(wc -l < \$f 2>/dev/null | tr -d ' '); c=\${c:-0}; [ \$c -gt $n ] && sed -n \"$((n+1)),\${c}p\" \$f; echo \"@@C \$c\"; kill -0 $RP 2>/dev/null && echo '@@VIU 1' || echo '@@VIU 0'" 2>/dev/null) || { fail=$((fail+1)); [ $fail -ge 6 ] && echo "[$(date +%T)] ATENȚIE: SSH nu răspunde de $((fail*5)) s"; continue; }
  fail=0
  c=$(printf '%s\n' "$chunk" | sed -n 's/^@@C \([0-9][0-9]*\)$/\1/p' | tail -1); [ -n "$c" ] || continue
  new=$(printf '%s\n' "$chunk" | grep -v '^@@' | grep -v '^$'); [ -n "$new" ] && { printf '%s\n' "$new"; pas=$(printf '%s\n' "$new" | tail -1 | sed 's/^\[[0-9:]*\] *//' | cut -c1-90); }
  [ "$c" -gt "$n" ] && { n=$c; last=$(date +%s); lp=$last; }
  printf '%s\n' "$chunk" | grep -q GG_DS_REMOTE_END && { fin=1; break; }
  if printf '%s\n' "$chunk" | grep -q '^@@VIU 0'; then
    sleep 2; rest=$("${SSH[@]}" "sed -n '$((n+1)),\$p' /tmp/gg-r5-k1h.txt" 2>/dev/null); [ -n "$rest" ] && printf '%s\n' "$rest"
    printf '%s\n' "$rest" | grep -q GG_DS_REMOTE_END && { fin=1; break; }
    echo "[$(date +%T)] STOP: procesul de pe MacBook (pid $RP) nu mai există și n-a ajuns la final"; break
  fi
  now=$(date +%s)
  if [ $((now-last)) -ge 30 ] && [ $((now-lp)) -ge 30 ]; then lp=$now
    pl=$("${SSH[@]}" "$PULS" 2>/dev/null); act=$(printf '%s\n' "$pl" | sed -n 1p); ld=$(printf '%s\n' "$pl" | sed -n 2p)
    echo "[$(date +%T)] (puls) $(( (now-last)/60 ))m$(( (now-last)%60 ))s fără linii noi, total $(( (now-t0)/60 )) min | pas: $pas | activ: ${act:-nimic în afară de script} | load: ${ld:-?}"
  fi
done
[ $fin = 1 ] || echo "ATENȚIE: proba n-a terminat normal; ieșirea rămâne pe MacBook în /tmp/gg-r5-k1h.txt"
scp -q -o ControlPath="$CP" "${GG_MB_SSHID[@]}" "$TARGET:/tmp/gg-r5-k1h-dovezi.tgz" "$EV" 2>/dev/null && echo "[$(date +%T)] dovezi copiate: $EV" || echo "[$(date +%T)] dovezi: nimic de copiat"
[ $fin = 1 ] && "${SSH[@]}" 'rm -f /tmp/gg-r5-k1h.txt /tmp/gg-r5-k1h-dovezi.tgz; ls -d "$HOME/Developer/GG-R5-K1H" /tmp/gg-r5-k1h.txt /tmp/gg-r5-k1h-dovezi.tgz 2>/dev/null || echo "curățare MacBook: ZERO LEFTOVERS"' 2>&1
ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1
echo "GG_VREME_R5_K1H_END $(date '+%F %T')"
} 2>&1 | tee "$OUT"
# ---- verdictul, citit automat de instalarea K1h (o singură linie, la final)
KB="$K5/build/libGGKeplerFramebuffer.dylib"; r=""
grep -a -q 'STOP:' "$OUT" && r="${r}STOP,"
grep -a -q 'GG_DS_REMOTE_END' "$OUT" && grep -a -q 'ZERO LEFTOVERS' "$OUT" || r="${r}proba_MacBook_neterminata,"
grep -a 'DSGUARD integrat: PASS' "$OUT" | tail -1 | grep -q 'PASS 29 / LIMITĂ 2 / FAIL 0 ' || r="${r}DSGUARD,"
grep -a 'CPUGUARD integrat: PASS' "$OUT" | tail -1 | grep -q 'PASS 14 / FAIL 0 ' || r="${r}CPUGUARD,"
grep -a '  K1g (k1gtest, comportament K1g): ' "$OUT" | tail -1 | grep -q ': PASS' || r="${r}K1G,"
grep -a '  K1h (k1htest complet): ' "$OUT" | tail -1 | grep -q ': PASS' || r="${r}K1H,"
grep -a '  K1h (k1htest control): ' "$OUT" | tail -1 | grep -q ': PASS' || r="${r}K1H_control,"
grep -a -q 'K1h refăcut identic' "$OUT" || r="${r}K1h_nereproductibil,"
grep -a -q 'izolare: procese cu K-ul instalat încărcat lângă cel probat: 0 (așteptat 0)' "$OUT" || r="${r}proba_contaminata,"
tl=$(grep -a 'garda de texturi (K1h):' "$OUT" | tail -1)
case "$tl" in *": PASS (PASS=22 FAIL=0);"*) ;;
  *": FAIL (PASS=21 FAIL=1);"*) grep -a -q 'FAIL NVIDIA GeForce GT 650M: atașamente convertite' "$OUT" || r="${r}TEXGUARD_alt_FAIL,";; *) r="${r}TEXGUARD,";; esac
case "$tl" in *"regresia K1e: PASS"*) ;; *) r="${r}K1e,";; esac
grep -a -q '  GPU Intel HD Graphics 4000 (MTLIGAccelDevice)' "$OUT" || r="${r}fara_Intel_HD4000,"
grep -a -q '  GPU NVIDIA GeForce GT 650M' "$OUT" || r="${r}fara_GT650M,"
[ -f "$KB" ] || r="${r}fara_binar,"
if [ -z "$r" ]; then
  ks=$(shasum -a 256 "$KB" | awk '{print $1}'); ku=$(otool -l "$KB" | awk '$1=="uuid"{print $2; exit}'); kz=$(stat -f %z "$KB")
  grep -q "^$ks  build/libGGKeplerFramebuffer.dylib" "$K5/build/SHA256SUMS.txt" || r="${r}SHA256SUMS,"
fi
if [ -z "$r" ]; then VL="GG_VREME_R5_VERDICT=PASS sha=$ks uuid=$ku size=$kz path=$KB"; RC=0
else VL="GG_VREME_R5_VERDICT=FAIL motiv=${r%,}"; RC=1; fi
echo "$VL" | tee -a "$OUT"
echo; echo "Raport: $OUT"
exit $RC

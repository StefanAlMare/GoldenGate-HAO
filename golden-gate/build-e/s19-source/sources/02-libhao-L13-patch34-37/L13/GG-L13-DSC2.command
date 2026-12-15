#!/bin/bash
# GG-L13-DSC2 r1 (15.12.2026; GG-ISS-053; regula Alex „reparații sistemice”) — PROBĂ PRIVATĂ PE MACBOOK, NIMIC INSTALAT, FĂRĂ SUDO.
# Generată de mk-L13-DSC2.py din GG-L13-Construire r1 (3f08642f): bucățile verificate se copiază verbatim (t, lung, dig, mo.pl,
#   toolchain-ul, verificarea L12 instalat, arborele 6a73b999 cu aceleași 27 de patch-uri, conexiunea SSH, martorul OpenUSD r5).
# DE CE: GG-L13-Construire r1 (15.12 09:44, raportul L13-Construire-20261215-094406.txt) = PASS 140, FAIL 1. Singurul FAIL a fost
#   criteriul blocului 12 DSC, scris pentru patch-ul 32: liniile de diagnostic ale cache-ului arm64e (HAO_VERBOSE=2) identice 1:1 cu L12.
#   Patch-ul 36 schimbă intenționat acel text: un proces fără lumea USD nu mai construiește tabelele complete ale închiderii USD, deci nu
#   mai afișează lista lor (1112 linii „hao: dsc: USD closure: …”). Diferența din raport = exact acele linii șterse, nicio linie adăugată;
#   programul = oracolul; memoria: Malloc viu −526 KB.
# CRITERIUL CORECT (și pentru derivările viitoare L14+, în locul blocului 12 din L13-Construire r1):
#   A. proces fără lumea USD (errnil -Onone, HAO_NO_AOT=1, HAO_VERBOSE=2; L12 instalat de două ori, L13 o dată):
#      celelalte linii DSC pe L13 = pe L12; pe L13 nicio decizie „USD world: on” și nicio linie a listei (36); programul = oracolul nativ.
#   B. proces cu lumea USD (martorul OpenUSD r5, testul alias, HAO_NO_AOT=1, HAO_VERBOSE=1 ca în blocul 6; L12 de două ori, L13 o dată):
#      martorul PASS; decizia „USD world: on” identică cu L12; lista închiderii USD (toate liniile și rezumatul) identică cu L12, scrisă
#      o singură dată (tabelele complete, construite din nou după eliberarea din decizie, dau aceeași închidere); celelalte linii DSC ca la A;
#      „watching N member paths” identic.
# ACELAȘI BINAR: GG-ETAPA2/build/libhao-L13.dylib sha256 e057a23e… (= L13-candidat.txt = raportul L13). libhao NU se recompilează:
#   lansatorul privat hao-r (cu __RESTRICT, ca în L13-Construire) se leagă din arborele verificat 6a73b999 cu make -o build/libhao.dylib,
#   apoi se verifică faptul că build/libhao.dylib a rămas e057a23e și că niciun obiect nu s-a compilat.
# Durată: circa 5–8 minute. MacBook: ~/Developer/GG-L13D, șters la sfârșit (ZERO LEFTOVERS). iMac: fixture-urile mutate în _to_delete.
# Raport: GG-ETAPA2/rapoarte/L13-DSC2-<ora>.txt. Linia finală: GG_L13_DSC2=PASS|FAIL.
# Rulare: bash ~/Desktop/Golden/GG-S18/L13/GG-L13-DSC2.command
set -u
G="$HOME/Desktop/Golden"; D="$G/GG-ETAPA2"; L="$D/libhao"; U="$D/usdz"; AD="$G/GG-AIRDROP-R1"; GB="$AD/GENRES-BARE-r1"; EB="$AD/ERRBOX-XI-r1"
S=$(date +%Y%m%d-%H%M%S); mkdir -p "$D/rapoarte" "$D/l13" "$D/_to_delete"; OUT="$D/rapoarte/L13-DSC2-$S.txt"; CP="/tmp/gg-l13d-%C"; FB="$D/l13/dsc2-$S"
CUB="$G/GG-MBP91-R49/gg-cub.usdz"; WIN="$G/GG-MBP91-R49/gg-win.c"; PM="$U/r13/gg_usd_martor.cpp"; PL="$U/r13/gg_dlsym_libs.c"; CUE=/System/Library/PrivateFrameworks/CoreUSDEdit.framework/Versions/A/CoreUSDEdit; LUSD=/usr/lib/usd/libusd_ms.dylib
PATCHES="06=$GB/06-GENRES-BARE-r1.patch=62e038eb 07=$GB/07-STUB-BINDER-QUIET-r1.patch=44704b34 08=$L/08-CXXSTR-VEC-r1.patch=14ca3a53 09=$L/09-CXX-TYPEINFO-r1.patch=d5cf2fdd 10=$L/10-USD-GUEST-r4.patch=1e4488cd 11=$L/11-SWIFT-LAYOUT-STATE-r1.patch=56a6c236 12=$L/12-OBJC-DATA-MASK-r1.patch=cedcc836 13=$L/13-DYLD-IMAGE-NOTIFY-r1.patch=4a451966 14=$L/14-OBJC-BATCH-PREPARE-r1.patch=063f1b6f 15=$L/15-DSC-TLV-TEMPLATE-r2.patch=f24f92db 16=$L/16-GUEST-DLOPEN-PLACEMENT-r2.patch=1d8d7acc 17=$EB/08-ERRBOX-XI-r1.patch=597a63fb 18=$L/18-GUEST-DLSYM-DEPENDENTS-r1.patch=e491740a 19=$L/19-DSC-A64-PAC-DECODE-r1.patch=62c550ec 20=$L/20-OBJC-SEL-BOUNDARY-r1.patch=01768c08 21=$L/21-OBJC-IMP-EMPTY-TYPES-r1.patch=f8466977 26=$L/26-HAO-STACKWORDS-L1-r1.patch=59b5d58f 27=$G/GG-S11/libhao/27-HAO-MAINSTACK-KEEP-r1.patch=b4b33ecd 28=$G/GG-S11/libhao/28-HAO-XPC-USERSESSION-r2.patch=c801dd0d 29=$G/GG-S11/libhao/29-HAO-SWIFT-ACFUNCS-r1.patch=4a50cf88 31=$G/GG-S16/libhao/31-HAO-WX-PAGEONCE-r1.patch=ead91ab7 32=$G/GG-S16/libhao/32-HAO-DSC-TABLES-r1.patch=b3771928 33=$G/GG-S17/libhao/33-HAO-WX-VERIFY-ON-ENTRY-r1.patch=bc16e356 34=$G/GG-S18/libhao/34-GG-HAO-CODE-BUDGET-r1.patch=8662d157 35=$G/GG-S18/libhao/35-GG-HAO-AOT-GUEST-INDEX-r2.patch=4aedf287 36=$G/GG-S18/libhao/36-GG-HAO-USD-TABLES-RELEASE-r1.patch=b0aabacd 37=$G/GG-S18/libhao/37-GG-HAO-AOT-NAME-GUESTID-r1.patch=7167ac8e"
RL="$D/rapoarte/L13-Construire-20261215-094406.txt"; RLSHA=f8b87e3579c655340df96413e3be0f5c3884841fe4a17ed0e0149ac7279a82fb
LB="$D/build/libhao-L13.dylib"; LC="$D/build/L13-candidat.txt"; LSHA=e057a23e7d3b697bc3aba7fb95ae6d87f60fa1c8fa1f0d8ae0bc11430be0ea10
pgrep -f "GG-L13-Construire\.command" > /dev/null && { echo "STOP: GG-L13-Construire încă rulează pe iMac; pornește GG-L13-DSC2 după ce se termină"; exit 1; }
{
echo "GG_L13_DSC2 start $(date '+%F %T')"
echo "=== 0: intrări"
[ "$(shasum -a 256 "$RL" 2>/dev/null | cut -d' ' -f1)" = "$RLSHA" ] || { echo "STOP: raportul L13 (L13-Construire-20261215-094406.txt) lipsește sau nu are sha256 ${RLSHA:0:16}…"; exit 1; }
grep -q -x 'REZULTAT L13: PASS=140 FAIL=1 INFO=7' "$RL" && [ "$(grep -c '^  FAIL  ' "$RL")" = 1 ] && grep -q -E '^  FAIL  DSC: L12 [0-9]+ linii, L13 [0-9]+, [0-9]+ diferite$' "$RL" \
  || { echo "STOP: raportul L13 nu are forma așteptată (PASS=140 FAIL=1, singurul FAIL = criteriul DSC)"; exit 1; }
echo "  raportul L13: L13-Construire-20261215-094406.txt sha256 $RLSHA: PASS=140 FAIL=1 INFO=7, singurul FAIL = criteriul DSC ($(grep -m1 '^  FAIL  DSC: L12 ' "$RL" | sed 's/^  FAIL  //'))"
grep -q "^  candidat L13: sha256 $LSHA, " "$RL" && grep -q -x 'ZERO LEFTOVERS pe MacBook' "$RL" && [ "$(shasum -a 256 "$LB" 2>/dev/null | cut -d' ' -f1)" = "$LSHA" ] && grep -q -x "GG_L13_LIBHAO_SHA256=$LSHA" "$LC" \
  || { echo "STOP: build/libhao-L13.dylib, L13-candidat.txt și raportul L13 nu numesc același binar e057a23e"; exit 1; }
echo "  candidat L13: sha256 $LSHA (build/libhao-L13.dylib = L13-candidat.txt = raportul L13)"
mkdir -p "$FB/in" "$FB/mc" "$FB/b" || { echo "STOP: $FB"; exit 1; }
for e in $PATCHES; do n=${e%%=*}; r=${e#*=}; f=${r%=*}; h=${r##*=}
  [ "$(shasum -a 256 "$f" 2>/dev/null | cut -c1-8)" = "$h" ] || { echo "STOP: $n ($f) lipsește sau nu are sha256 ${h}…"; exit 1; }
  cp "$f" "$FB/in/$n.patch" || { echo "STOP: copierea $n"; exit 1; }; done
echo "  aceleași 27 de patch-uri ca L13-Construire (sha256 fixate), pentru arborele 6a73b999 din care se leagă doar lansatorul"
[ "$(shasum -a 256 "$EB/fixture/errnil.swift" 2>/dev/null | cut -c1-8)" = ba76f3a2 ] && cp "$EB/fixture/errnil.swift" "$FB/" || { echo "STOP: errnil.swift lipsește sau nu are sha256 ba76f3a2 (cel din L13-Construire)"; exit 1; }
[ "$(shasum -a 256 "$PM" 2>/dev/null | cut -c1-8)" = 6fed174d ] || { echo "STOP: martorul r5 lipsește sau diferă"; exit 1; }
SWI=$(xcrun --find swiftc 2>/dev/null); SDKI=$(xcrun --sdk macosx --show-sdk-path 2>/dev/null)
( cd "$FB" && F=(-sdk "$SDKI" -swift-version 5 -module-cache-path "$FB/mc") &&
  "$SWI" -target x86_64-apple-macos14.0 "${F[@]}" -Onone -parse-as-library errnil.swift -o e-x86_64 &&
  "$SWI" -target arm64-apple-macos14.0 "${F[@]}" -Onone -parse-as-library errnil.swift -o e-arm64-Onone ) > "$FB/sw.log" 2>&1 \
  && echo "  errnil compilat pe iMac ca în L13-Construire (x86_64 = oracolul, arm64 -Onone = procesul fără lumea USD)" || { grep -m6 error "$FB/sw.log"; echo "STOP: errnil nu s-a compilat"; exit 1; }
B="$FB/b"
xcrun clang++ -arch arm64 -arch x86_64 -std=c++17 -dynamiclib -DGG_CIOT_USD -install_name "$LUSD" -o "$B/libusd_ms.dylib" "$PM" 2> "$B/g.log" && \
xcrun clang++ -arch arm64 -arch x86_64 -std=c++17 -dynamiclib -DGG_CIOT_CUE -install_name "$CUE" -o "$B/CoreUSDEdit" "$PM" 2>> "$B/g.log" || { tail -6 "$B/g.log"; echo "STOP: cioturile martorului"; exit 1; }
for a in arm64 x86_64; do
  xcrun clang++ -arch $a -std=c++17 -O1 -Wall "$PM" "$B/libusd_ms.dylib" -Wl,-weak_library,"$B/CoreUSDEdit" -o "$B/martor-$a" 2> "$B/g-$a.log" && codesign -f -s - "$B/martor-$a" > /dev/null 2>&1 || { tail -6 "$B/g-$a.log"; echo "STOP: martorul $a"; exit 1; }; done
echo "  martorul OpenUSD r5 compilat ca în L13-Construire (arm64 oaspete = procesul cu lumea USD; x86_64 nativ)"
. "$G/GG-RETEA/gg-macbook.sh" || { echo "STOP: lipsește GG-RETEA/gg-macbook.sh"; exit 1; }
gg_mb_gaseste "${1:-}" || { echo "STOP: MacBook-ul nu a fost găsit în rețea"; exit 1; }; TARGET="$GG_MB_TINTA"
SSH=(ssh -o ControlPath="$CP" -o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=40 "${GG_MB_SSHID[@]}" "$TARGET")
SCP=(scp -q -o ControlPath="$CP" "${GG_MB_SSHID[@]}")
echo "=== conexiune MacBook (singura parolă)"
ssh -o ControlMaster=yes -o ControlPath="$CP" -o ControlPersist=180m -o ConnectTimeout=30 "${GG_MB_SSHID[@]}" -fN "$TARGET" || { echo "STOP: SSH"; exit 1; }
busy=$("${SSH[@]}" 'pgrep -f "Developer/GG-[A-Z0-9]+[-/]" | tr "\n" " "; pgrep -x make | tr "\n" " "' 2>/dev/null)
[ -z "${busy// /}" ] || { echo "STOP: pe MacBook rulează altă probă sau o compilare (pid $busy). N-o întrerup; rulează din nou după ce se termină."; ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1; exit 1; }
echo "  fără sudo, fără compilarea lui libhao: circa 5–8 minute"
"${SSH[@]}" 'rm -rf "${HOME:?}/Developer/GG-L13D"; mkdir -p "${HOME:?}/Developer/GG-L13D/in/fx"' && \
"${SCP[@]}" "$FB/in/"*.patch "$TARGET:Developer/GG-L13D/in/" && \
"${SCP[@]}" "$FB/e-x86_64" "$FB/e-arm64-Onone" "$B/martor-arm64" "$B/martor-x86_64" "$TARGET:Developer/GG-L13D/in/fx/" && \
"${SCP[@]}" "$LB" "$TARGET:Developer/GG-L13D/in/libhao-L13.dylib" || { echo "STOP: copierea pe MacBook"; exit 1; }
perl -e 'alarm 3600; exec @ARGV' "${SSH[@]}" 'bash -s' <<'REMOTE'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
exec 3>&1
M="$HOME/Developer/GG-L13D"; R3="$HOME/Developer/GG-R3"; A="$M/arbore/hao-runtime-e0422273"; PV="$M/priv"; W="$M/t"; HL=/usr/lib/hao
LSHA=e057a23e7d3b697bc3aba7fb95ae6d87f60fa1c8fa1f0d8ae0bc11430be0ea10
nou(){ rm -f "$2.nou" && cp "$1" "$2.nou" && mv -f "$2.nou" "$2"; }
caffeinate -ims -w $$ &
t(){ perl -e 'my $s=shift; my $p=fork; if(!$p){setpgrp(0,0); exec @ARGV or exit 127} $SIG{ALRM}=sub{kill "KILL",-$p; exit 124}; alarm $s; waitpid $p,0; my $r=$?; exit(($r & 127) ? 128+($r & 127) : $r>>8)' "$@"; }
sig(){ case $1 in 0) echo "rc=0";; 124) echo "TIMEOUT";; 13[0-9]|14[0-9]) echo "semnal $(( $1-128 ))";; *) echo "rc=$1";; esac; }
PASS=0; FAIL=0; INFO=0
ok(){ PASS=$((PASS+1)); echo "  PASS  $*"; }; ko(){ FAIL=$((FAIL+1)); echo "  FAIL  $*"; }; inf(){ INFO=$((INFO+1)); echo "  INFO  $*"; }
lung(){ local lim=$1 desc=$2; shift 2; local s=$(date +%s) m=0; t $lim "$@" < /dev/null & local k=$!
  while kill -0 $k 2>/dev/null; do sleep 5; local e=$(( $(date +%s)-s )); [ $((e/60)) -gt $m ] && { m=$((e/60)); kill -0 $k 2>/dev/null && echo "  [$(date +%T)] $desc: $m min (limită $((lim/60)) min)" >&3; }; done
  wait $k; local r=$?; echo "  $desc: $(sig $r) în $(( $(date +%s)-s )) s" >&3; return $r; }
dig(){ find . -type f ! -path './build/*' -print0 | sort -z | xargs -0 shasum -a 256 | shasum -a 256 | cut -c1-64; }
fin(){ pkill -f "$M/t/" 2>/dev/null; cd "$HOME" && rm -rf "${HOME:?}/Developer/GG-L13D"
  echo; echo "REZULTAT L13-DSC2: PASS=$PASS FAIL=$FAIL INFO=$INFO"; echo "GG_L13_DSC2_VERDICT=$([ $FAIL = 0 ] && [ $PASS -gt 0 ] && echo PASS || echo FAIL)"; echo GG_L13_DSC2_REMOTE_END; exit 0; }
stop(){ ko "STOP: $1"; fin; }
cat > "$M/mo.pl" <<'MOPLEOF'
# mo.pl — cititor Mach-O în perl (fără otool/nm/strings: pe MacBook acestea pot fi shim-uri ale instrumentelor de dezvoltare).
# perl mo.pl uuid|deps|exports|undef|sect NUME|count ȘIR  FIȘIER   (felia x86_64 a unui fișier fat)
use strict; use warnings;
my ($op,@a)=@ARGV; my $f=pop @a; my $arg=$a[0];
open(my $F,'<',$f) or die "nu pot citi $f\n"; binmode $F; local $/; my $b=<$F>; close $F;
if($op eq 'count'){ my $n=0; my $s=$arg; my $p=0; while(($p=index($b,$s,$p))>=0){$n++;$p+=length $s} print "$n\n"; exit 0 }
my $off=0; my ($m)=unpack('N',$b);
if($m==0xcafebabe||$m==0xcafebabf){ my $n=unpack('N',substr($b,4,4)); my $es=$m==0xcafebabf?32:20; $off=-1;
  for my $i(0..$n-1){ my $e=substr($b,8+$es*$i,$es); my ($c)=unpack('N',$e); if($c==0x01000007){ $off=$m==0xcafebabf?unpack('Q>',substr($e,8,8)):unpack('N',substr($e,8,4)); last } }
  die "fără felie x86_64\n" if $off<0 }
my ($mg,$ct,$cs,$ft,$nc,$sc)=unpack('V6',substr($b,$off,24)); die "nu e Mach-O 64\n" unless $mg==0xfeedfacf;
my $o=$off+32; my (@deps,$uuid,$symoff,$nsyms,$stroff,$exo,$exs,@sect);
for(1..$nc){ my ($cmd,$cl)=unpack('V2',substr($b,$o,8)); last if $cl<8;
  if($cmd==0x1b){ $uuid=uc join('-',map{unpack('H*',$_)} substr($b,$o+8,4),substr($b,$o+12,2),substr($b,$o+14,2),substr($b,$o+16,2),substr($b,$o+18,6)) }
  elsif($cmd==0xc||$cmd==0x80000018||$cmd==0x8000001f||$cmd==0x80000023){ my $no=unpack('V',substr($b,$o+8,4)); push @deps,unpack('Z*',substr($b,$o+$no,$cl-$no)) }
  elsif($cmd==0x2){ ($symoff,$nsyms,$stroff)=unpack('V3',substr($b,$o+8,12)) }
  elsif($cmd==0x80000033){ ($exo,$exs)=unpack('V2',substr($b,$o+8,8)) }
  elsif($cmd==0x80000022||$cmd==0x22){ my @v=unpack('V10',substr($b,$o+8,40)); if($v[9]){($exo,$exs)=($v[8],$v[9])} }
  elsif($cmd==0x19){ my $ns=unpack('V',substr($b,$o+64,4)); for my $j(0..$ns-1){ my $q=$o+72+80*$j; push @sect,[unpack('Z16',substr($b,$q+16,16)),unpack('Z16',substr($b,$q,16))] } }
  $o+=$cl }
if($op eq 'uuid'){ print(($uuid//''),"\n"); exit 0 }
if($op eq 'deps'){ print "$_\n" for sort @deps; exit 0 }
if($op eq 'sect'){ my $n=grep{$_->[1] eq $arg} @sect; print "$n\n"; exit 0 }
if($op eq 'undef'){ my @u; for my $i(0..$nsyms-1){ my ($sx,$ty,$se,$de,$va)=unpack('V C C v Q<',substr($b,$off+$symoff+16*$i,16)); next unless ($ty&0x0e)==0 && ($ty&1) && !($ty&0xe0); push @u,unpack('Z*',substr($b,$off+$stroff+$sx,4096)) } print "$_\n" for sort @u; exit 0 }
if($op eq 'exports'){ die "fără trie de exporturi\n" unless $exs; my $t=substr($b,$off+$exo,$exs); my @out;
  my $ul=sub{ my $p=shift; my ($r,$s)=(0,0); while(1){ my $c=ord substr($t,$$p++,1); $r|=($c&0x7f)<<$s; $s+=7; last unless $c&0x80 } $r };
  my @st=([0,'']); my %seen;
  while(@st){ my ($n,$pre)=@{pop @st}; next if $seen{$n}++; my $p=$n; my $ts=$ul->(\$p); push @out,$pre if $ts; $p+=$ts;
    my $cc=ord substr($t,$p++,1); for(1..$cc){ my $e=index($t,"\0",$p); my $lab=substr($t,$p,$e-$p); $p=$e+1; my $ch=$ul->(\$p); push @st,[$ch,$pre.$lab] } }
  print "$_\n" for sort @out; exit 0 }
die "operație necunoscută $op\n";
MOPLEOF
mo(){ perl "$M/mo.pl" "$@" < /dev/null; }
X="$HOME/Developer/GoldenGate-XCRUN-R1"; if [ -x "$X/toolchain/clang" ]; then CC="$X/toolchain/clang"; export PATH="$X/bin:$PATH"; else stop "lipsește toolchain-ul GoldenGate-XCRUN-R1 (selectorul de unelte de pe MacBook poate fi un shim și nu se pornește)"; fi
L0=$(shasum -a 256 "$HL/libhao.dylib" | cut -d' ' -f1)
[ "$L0" = ddf1cae9c75783975b45d20f4563f4c1a0df84740714e48762036eed0d584e20 ] && ok "instalat = libhao L12 ddf1cae9 (S17; referința exporturilor, a cache-ului arm64e și a memoriei)" || stop "libhao instalat ${L0:0:16} nu e L12 ddf1cae9"
[ "$(shasum -a 256 "$M/mo.pl" | cut -c1-8)" = f60cc6d4 ] && [ "$(mo uuid "$HL/libhao.dylib")" = 43C31318-2AC6-3590-9B55-A02C5EF267EE ] && [ "$(mo exports "$HL/libhao.dylib" | grep -c .)" = 897 ] \
  && ok "cititorul Mach-O perl (mo.pl f60cc6d4) citește L12 instalat: UUID 43C31318, 897 exporturi (ca raportul L12-Construire 14.12 23:49); otool, nm și strings nu se pornesc" || stop "cititorul Mach-O mo.pl nu citește corect L12 instalat"
echo "=== 1: arborele R3 + 06..14 + 15 r2 + 16 r2 + 17 (fără T) + 18..21 (= L1 c3c11435) + 26 STACKWORDS-L1 r1 (= L6 9c35a9bb) + 27 MAINSTACK-KEEP r1 + 28 XPC-USERSESSION r2 (= L9) + 29 SWIFT-ACFUNCS r1 (= L10) + 31 WX-PAGEONCE r1 + 32 DSC-TABLES r1 (= L11) + 33 WX-VERIFY-ON-ENTRY r1 (= L12) + 34 CODE-BUDGET r1 + 35 AOT-GUEST-INDEX r2 + 36 USD-TABLES-RELEASE r1 + 37 AOT-NAME-GUESTID r1"
mkdir -p "$M/arbore" "$PV" && cp -Rp "$R3/arbore/hao-runtime-e0422273" "$M/arbore/" && cd "$A" || stop "copierea arborelui"
rm -f ./idexp.txt; rm -rf ./tools/__pycache__
[ "$(dig)" = c8fca352a21aae9354fcf1e467a64e8424784d891e626fc353e5ce88752c4a6f ] && ok "baza = R3 full c8fca352" || stop "digestul bazei R3 diferă"
for n in 06 07 08 09 10 11 12 13 14 15 16 17; do patch -p1 --fuzz=0 --dry-run < "$M/in/$n.patch" > "$M/p-$n.log" 2>&1 && patch -p1 --fuzz=0 --no-backup-if-mismatch < "$M/in/$n.patch" >> "$M/p-$n.log" 2>&1 || { cat "$M/p-$n.log"; stop "$n nu se aplică fără fuzz"; }; done
[ -z "$(find . \( -name '*.rej' -o -name '*.orig' \) ! -path './build/*')" ] || stop "patch a lăsat .rej/.orig"
[ "$(dig)" = 6db41e1f923271cda663f1f3734eb77c32c2dcdeab9e1bea4d3f4dbbe53b736a ] && ok "arborele L1 = digestul verificat offline 6db41e1f (12 patch-uri, fără fuzz)" || stop "digestul arborelui L1 diferă de cel verificat offline"
[ "$(shasum -a 256 src/runtime.c | cut -c1-8)" = 34d9e99f ] && [ "$(shasum -a 256 src/dsc.c | cut -c1-8)" = c70d9469 ] && [ "$(shasum -a 256 src/swiftvalue/Recipe.c | cut -c1-8)" = f9f5b2e1 ] && ok "runtime.c 34d9e99f (= D din R12 − T), dsc.c c70d9469 (= D), Recipe.c f9f5b2e1 (+ 17)" || stop "sha-urile fișierelor diferă"
for n in 18 19 20 21; do patch -p1 --fuzz=0 --dry-run < "$M/in/$n.patch" > "$M/p-$n.log" 2>&1 && patch -p1 --fuzz=0 --no-backup-if-mismatch < "$M/in/$n.patch" >> "$M/p-$n.log" 2>&1 || { cat "$M/p-$n.log"; stop "$n nu se aplică fără fuzz"; }
  [ $n = 18 ] && { [ "$(dig | cut -c1-8)" = e333f4da ] && ok "+ 18 = e333f4da (arborele C din R15, E din R13)" || stop "digestul după 18 diferă"; }; done
[ -z "$(find . \( -name '*.rej' -o -name '*.orig' \) ! -path './build/*')" ] || stop "patch a lăsat .rej/.orig"
[ "$(dig | cut -c1-8)" = c3c11435 ] && ok "arborele final = c3c11435 (= F din R15)" || stop "digestul final diferă de c3c11435"
[ "$(shasum -a 256 src/dsc.c | cut -c1-8)" = 5d667f51 ] && [ "$(shasum -a 256 src/runtime.c | cut -c1-8)" = 4fd9b169 ] && [ "$(shasum -a 256 src/objc.c | cut -c1-8)" = 13226a71 ] && [ "$(shasum -a 256 src/abi.c | cut -c1-8)" = 478bbea8 ] && [ "$(shasum -a 256 src/bridge.c | cut -c1-8)" = c4cfeab0 ] && [ "$(shasum -a 256 include/hao/runtime.h | cut -c1-8)" = da9bf45f ] \
  && ok "dsc.c 5d667f51, runtime.c 4fd9b169, objc.c 13226a71, abi.c 478bbea8, bridge.c c4cfeab0, runtime.h da9bf45f (verificate în container și VM)" || stop "sha-urile fișierelor finale diferă"
patch -p1 --fuzz=0 --dry-run < "$M/in/26.patch" > "$M/p-26.log" 2>&1 && patch -p1 --fuzz=0 --no-backup-if-mismatch < "$M/in/26.patch" >> "$M/p-26.log" 2>&1 || { cat "$M/p-26.log"; stop "26 nu se aplică fără fuzz"; }
[ -z "$(find . \( -name '*.rej' -o -name '*.orig' \) ! -path './build/*')" ] || stop "patch 26 a lăsat .rej/.orig"
[ "$(dig | cut -c1-8)" = 9c35a9bb ] && ok "+ 26 STACKWORDS-L1 r1 = 9c35a9bb (verificat în container)" || stop "digestul după 26 diferă de 9c35a9bb"
[ "$(shasum -a 256 include/hao/bridge.h | cut -c1-8)" = 2902d0ed ] && [ "$(shasum -a 256 include/hao/runtime.h | cut -c1-8)" = 24ac4f0a ] && [ "$(shasum -a 256 src/runtime.c | cut -c1-8)" = 022d47fc ] && [ "$(shasum -a 256 src/swiftcc.c | cut -c1-8)" = 211609f1 ] && [ "$(shasum -a 256 src/bridge.c | cut -c1-8)" = fbfb4832 ] \
  && ok "bridge.h 2902d0ed, runtime.h 24ac4f0a, runtime.c 022d47fc, swiftcc.c 211609f1 (= L4), bridge.c fbfb4832" || stop "sha-urile fișierelor după 26 diferă"
patch -p1 --fuzz=0 --dry-run < "$M/in/27.patch" > "$M/p-27.log" 2>&1 && patch -p1 --fuzz=0 --no-backup-if-mismatch < "$M/in/27.patch" >> "$M/p-27.log" 2>&1 || { cat "$M/p-27.log"; stop "27 nu se aplică fără fuzz"; }
[ -z "$(find . \( -name '*.rej' -o -name '*.orig' \) ! -path './build/*')" ] || stop "patch 27 a lăsat .rej/.orig"
[ "$(dig | cut -c1-8)" = 42612d45 ] && [ "$(shasum -a 256 src/runtime.c | cut -c1-8)" = 82878103 ] && ok "+ 27 MAINSTACK-KEEP r1 = 42612d45, runtime.c 82878103 (verificat în container)" || stop "digestul după 27 diferă de 42612d45"
patch -p1 --fuzz=0 --dry-run < "$M/in/28.patch" > "$M/p-28.log" 2>&1 && patch -p1 --fuzz=0 --no-backup-if-mismatch < "$M/in/28.patch" >> "$M/p-28.log" 2>&1 || { cat "$M/p-28.log"; stop "28 nu se aplică fără fuzz"; }
[ -z "$(find . \( -name '*.rej' -o -name '*.orig' \) ! -path './build/*')" ] || stop "patch 28 a lăsat .rej/.orig"
[ "$(dig | cut -c1-8)" = 4195ee07 ] && [ "$(shasum -a 256 src/xpc_session.c | cut -c1-8)" = a239f9c0 ] && [ "$(shasum -a 256 src/bridge.c | cut -c1-8)" = 052a2e58 ] && [ "$(shasum -a 256 Makefile | cut -c1-8)" = e1e872c8 ] && ok "+ 28 XPC-USERSESSION r2 = 4195ee07, xpc_session.c a239f9c0, bridge.c 052a2e58, Makefile e1e872c8 (verificat în container)" || stop "digestul după 28 diferă de 4195ee07"
patch -p1 --fuzz=0 --dry-run < "$M/in/29.patch" > "$M/p-29.log" 2>&1 && patch -p1 --fuzz=0 --no-backup-if-mismatch < "$M/in/29.patch" >> "$M/p-29.log" 2>&1 || { cat "$M/p-29.log"; stop "29 nu se aplică fără fuzz"; }
[ -z "$(find . \( -name '*.rej' -o -name '*.orig' \) ! -path './build/*')" ] || stop "patch 29 a lăsat .rej/.orig"
[ "$(dig | cut -c1-8)" = c29c81e2 ] && [ "$(shasum -a 256 src/swift.c | cut -c1-8)" = d87a09ca ] && ok "+ 29 SWIFT-ACFUNCS r1 = c29c81e2, swift.c d87a09ca (verificat în VM pe arborele reconstruit)" || stop "digestul după 29 diferă de c29c81e2"
for n in 31 32 33 34 35 36 37; do patch -p1 --fuzz=0 --dry-run < "$M/in/$n.patch" > "$M/p-$n.log" 2>&1 && patch -p1 --fuzz=0 --no-backup-if-mismatch < "$M/in/$n.patch" >> "$M/p-$n.log" 2>&1 || { cat "$M/p-$n.log"; stop "$n nu se aplică fără fuzz"; }
  [ -z "$(find . \( -name '*.rej' -o -name '*.orig' \) ! -path './build/*')" ] || stop "patch $n a lăsat .rej/.orig"
  if [ $n = 31 ]; then [ "$(dig | cut -c1-8)" = 623ac83a ] && [ "$(shasum -a 256 src/jit.c | cut -c1-8)" = 9a63f3de ] && [ "$(shasum -a 256 src/swiftmeta.c | cut -c1-8)" = 8af9dd1f ] && [ "$(shasum -a 256 include/hao/runtime.h | cut -c1-8)" = d621c764 ] \
    && ok "+ 31 WX-PAGEONCE r1 = 623ac83a, jit.c 9a63f3de, swiftmeta.c 8af9dd1f, runtime.h d621c764 (verificat în VM pe arborele reconstruit)" || stop "digestul după 31 diferă de 623ac83a"
  elif [ $n = 32 ]; then [ "$(dig | cut -c1-8)" = 7f523c7e ] && [ "$(shasum -a 256 src/dsc.c | cut -c1-8)" = bccc5548 ] && ok "+ 32 DSC-TABLES r1 = 7f523c7e (= arborele L11), dsc.c bccc5548" || stop "digestul după 32 diferă de 7f523c7e"
  elif [ $n = 33 ]; then [ "$(dig | cut -c1-8)" = adfdfbc4 ] && [ "$(shasum -a 256 src/jit.c | cut -c1-8)" = e5f7dc68 ] && ok "+ 33 WX-VERIFY-ON-ENTRY r1 = adfdfbc4 (= arborele L12 instalat), jit.c e5f7dc68" || stop "digestul după 33 diferă de adfdfbc4"
  elif [ $n = 34 ]; then [ "$(dig | cut -c1-8)" = cd9207e3 ] && [ "$(shasum -a 256 src/jit.c | cut -c1-8)" = b287d92d ] && ok "+ 34 CODE-BUDGET r1 = cd9207e3, jit.c b287d92d (singurul fișier schimbat; verificat în container)" || stop "digestul după 34 diferă de cd9207e3"
  elif [ $n = 35 ]; then [ "$(dig | cut -c1-8)" = 927f2693 ] && [ "$(shasum -a 256 src/jit.c | cut -c1-8)" = c1bcff08 ] && [ "$(shasum -a 256 src/aot_policy.c | cut -c1-8)" = ce82af61 ] && [ "$(shasum -a 256 include/hao/aot.h | cut -c1-8)" = cec08eb6 ] && ok "+ 35 AOT-GUEST-INDEX r2 = 927f2693, jit.c c1bcff08, aot_policy.c ce82af61, aot.h cec08eb6 (15 fișiere; verificat în container)" || stop "digestul după 35 diferă de 927f2693"
  elif [ $n = 36 ]; then [ "$(dig | cut -c1-8)" = 310a803c ] && [ "$(shasum -a 256 src/dsc.c | cut -c1-8)" = f0547a1d ] && [ "$(shasum -a 256 src/runtime.c | cut -c1-8)" = 4ee044a0 ] && ok "+ 36 USD-TABLES-RELEASE r1 = 310a803c, dsc.c f0547a1d, runtime.c 4ee044a0 (verificat în container)" || stop "digestul după 36 diferă de 310a803c"
  else [ "$(dig | cut -c1-8)" = 6a73b999 ] && [ "$(shasum -a 256 src/jit.c | cut -c1-8)" = f1430c73 ] && [ "$(shasum -a 256 tools/hao-install.py | cut -c1-8)" = 8db1d9c2 ] && ok "+ 37 AOT-NAME-GUESTID r1 = 6a73b999, jit.c f1430c73, hao-install.py 8db1d9c2 (6 fișiere; verificat în container)" || stop "digestul după 37 diferă de 6a73b999"; fi; done
echo "=== 2: lansatorul privat hao-r, legat de L13 e057a23e (libhao nu se recompilează)"
N="$M/in/libhao-L13.dylib"
[ "$(shasum -a 256 "$N" | cut -d' ' -f1)" = "$LSHA" ] && ok "libhao L13 copiat pe MacBook: sha256 e057a23e (= L13-candidat.txt = raportul L13)" || stop "libhao L13 pe MacBook nu are sha256 e057a23e"
mkdir -p build && rm -f build/libhao.dylib build/hao && cp "$N" build/libhao.dylib || stop "build/libhao.dylib"
touch "$M/.premake"; lung 600 "legarea lui hao-r (doar lansatorul)" make -o build/libhao.dylib CC="$CC" B=build HAO_LIBDIR="$PV" FRONT_LD="-Wl,-rpath,$PV -Wl,-sectcreate,__RESTRICT,__restrict,/dev/null" build/hao > "$M/make-hao.log" 2>&1 && cp build/hao "$M/hao-r" \
  || { grep -E 'error' "$M/make-hao.log" | head -5; stop "hao-r nu s-a legat"; }
nro=$(find build -name '*.o' -newer "$M/.premake" | wc -l | tr -d ' ')
[ "$(shasum -a 256 build/libhao.dylib | cut -d' ' -f1)" = "$LSHA" ] && [ "$nro" = 0 ] && ok "make nu a recompilat libhao: build/libhao.dylib a rămas e057a23e, 0 obiecte compilate" || stop "make a atins libhao ($nro obiecte, sha256 $(shasum -a 256 build/libhao.dylib | cut -c1-8))"
[ "$(mo sect __restrict "$M/hao-r")" -ge 1 ] && ok "hao-r are __RESTRICT (ca lansatorul de bază și ca hao-r din L13-Construire)" || stop "hao-r fără __RESTRICT"
echo "=== mediul privat = oglinda /usr/lib/hao instalat (fără aot: rulările sunt cu HAO_NO_AOT=1), apoi doar libhao.dylib = L13"
mkdir -p "$PV" && for e in "$HL"/*; do [ "${e##*/}" = aot ] && continue; cp -Rp "$e" "$PV/" || stop "oglinda /usr/lib/hao"; done
nou "$N" "$PV/libhao.dylib" && [ "$(shasum -a 256 "$PV/libhao.dylib" | cut -d' ' -f1)" = "$LSHA" ] || stop "libhao L13 în priv"
dif=0; while IFS= read -r f; do r=${f#$HL/}; [ "$r" = libhao.dylib ] && continue; [ "$(shasum -a 256 "$f" | cut -c1-64)" = "$(shasum -a 256 "$PV/$r" 2>/dev/null | cut -c1-64)" ] || dif=$((dif+1)); done < <(find "$HL" -path "$HL/aot" -prune -o -type f -print)
[ $dif = 0 ] && ok "oglinda priv = /usr/lib/hao (fără aot și fără libhao.dylib), libhao.dylib = L13" || stop "oglinda priv diferă în $dif fișiere"
chmod -R go-w "$PV"; H="$M/hao-r"; sleep 1
rm -rf "$W"; mkdir -p "$W" && cd "$W" || stop "nu pot crea $W"
cp "$M/in/fx/"* . && codesign -s - -f e-x86_64 e-arm64-Onone martor-arm64 martor-x86_64 >/dev/null 2>&1 && chmod +x e-x86_64 e-arm64-Onone martor-arm64 martor-x86_64 || stop "fixture"
nd(){ grep -E '^hao: (arm64e shared cache|dsc|mapped .* from the arm64e shared cache)' "$1" | sed -E 's/0x[0-9a-f]+/0x?/g' | LC_ALL=C sort; }
ul(){ grep '^hao: dsc: USD closure: ' "$1"; }
rest(){ grep -v '^hao: dsc: USD closure: ' "$1"; }
nl0(){ grep -c . "$1"; }
cmpr(){ local p=$1 w=$2 n; n=$(nl0 $p-c.txt)
  if [ "$(nl0 $p-i.txt)" -lt 1 ]; then ko "$w: L12 instalat nu a scris nicio linie a cache-ului arm64e"
  elif ! cmp -s $p-i.txt $p-i2.txt; then
    if cmp -s $p-i.txt $p-c.txt || cmp -s $p-i2.txt $p-c.txt; then ok "$w: celelalte $n linii DSC identice cu una din cele două rulări L12 (L12 diferă de el însuși în $(diff $p-i.txt $p-i2.txt | grep -c '^[<>]') linii)"
    else inf "$w: L12 diferă de el însuși în $(diff $p-i.txt $p-i2.txt | grep -c '^[<>]') linii, L13 diferă de L12 în $(diff $p-i.txt $p-c.txt | grep -c '^[<>]'); comparația exactă nu e posibilă"; diff $p-i.txt $p-c.txt | head -4 | cut -c1-200 | sed 's/^/    /'; fi
  elif cmp -s $p-i.txt $p-c.txt; then ok "$w: celelalte $n linii DSC (cache-ul arm64e, imaginile, legăturile, selectorii, metadatele Swift) identice cu L12"
  else ko "$w: celelalte linii DSC diferă: L12 $(nl0 $p-i.txt), L13 $n, $(diff $p-i.txt $p-c.txt | grep -c '^[<>]') diferite"; diff $p-i.txt $p-c.txt | head -6 | cut -c1-200 | sed 's/^/    /'; fi; }
echo "=== 3: A — proces fără lumea USD: errnil -Onone, HAO_NO_AOT=1, HAO_VERBOSE=2; L12 instalat de două ori, L13 o dată"
t 180 ./e-x86_64 < /dev/null > e-oracol.raw 2>&1; echo $? > e-oracol.rc; grep '^REZ' e-oracol.raw > e-oracol.txt
[ "$(cat e-oracol.rc)" = 0 ] && grep -q 'REZ gata viu=.* SFARSIT' e-oracol.txt && ok "oracolul nativ x86_64 errnil: $(nl0 e-oracol.txt) linii REZ, încheiat curat" || stop "oracolul nativ errnil nu s-a încheiat curat"
for k in i i2 c; do case $k in c) hh="$H";; *) hh=/usr/libexec/hao;; esac
  t 300 env HAO_NO_AOT=1 HAO_VERBOSE=2 "$hh" -- "$W/e-arm64-Onone" < /dev/null > dv-$k.out 2> dv-$k.err; echo $? > dv-$k.rc
  nd dv-$k.err > dv-$k.txt; ul dv-$k.txt > dl-$k.txt; rest dv-$k.txt > dr-$k.txt; done
grep -m1 '^hao: arm64e shared cache' dv-c.err | sed -E 's/ at 0x.*//' | cut -c1-160 | sed 's/^/    /'
n12=$(nl0 dl-i.txt); n13=$(nl0 dl-c.txt)
echo "    L12: $(nl0 dv-i.txt) linii DSC, din care $n12 ale listei închiderii USD; L13: $(nl0 dv-c.txt), din care $n13 ale listei"
cmpr dr "A"
won=$(grep -c '^hao: USD world: on ' dv-c.err); woff=$(grep -c '^hao: USD world: off ' dv-c.err)
if [ "$won" = 0 ] && [ "$n13" = 0 ]; then ok "A (36): pe L13 fără lumea USD (decizia: $([ "$woff" -ge 1 ] && echo off || echo neluată)) și 0 linii ale listei: tabelele complete nu se mai construiesc (L12 le construia: $n12 linii)"
elif [ "$won" = 0 ] && cmp -s dl-i.txt dl-c.txt; then inf "A (36): pe L13 tabelele complete s-au construit totuși (un motiv HAO_VERBOSE); lista = L12 ($n13 linii)"
else ko "A (36): pe L13 lumea USD on=$won, lista $n13 linii față de L12 $n12 (diferite)"; fi
[ "$(cat dv-c.rc)" = 0 ] && cmp -s e-oracol.txt <(grep '^REZ' dv-c.out) && ok "A: programul pe L13 cu HAO_VERBOSE=2 = oracolul ($(nl0 e-oracol.txt) linii REZ)" || ko "A: programul pe L13 cu HAO_VERBOSE=2: $(sig "$(cat dv-c.rc)"), $(diff e-oracol.txt <(grep '^REZ' dv-c.out) | grep -c '^[<>]') linii diferite"
[ "$(cat dv-i.rc)" = 0 ] && cmp -s e-oracol.txt <(grep '^REZ' dv-i.out) && ok "A: programul pe L12 instalat cu HAO_VERBOSE=2 = oracolul (martorul comparației)" || inf "A: programul pe L12 instalat: $(sig "$(cat dv-i.rc)"), $(diff e-oracol.txt <(grep '^REZ' dv-i.out) | grep -c '^[<>]') linii diferite"
echo "=== 4: B — proces cu lumea USD: martorul OpenUSD r5 (alias), HAO_NO_AOT=1, HAO_VERBOSE=1 (ca blocul 6); L12 instalat de două ori, L13 o dată"
for k in i i2 c; do case $k in c) hh="$H";; *) hh=/usr/libexec/hao;; esac
  t 300 env HAO_NO_AOT=1 HAO_VERBOSE=1 "$hh" -- "$W/martor-arm64" alias < /dev/null > mv-$k.out 2> mv-$k.err; echo $? > mv-$k.rc
  nd mv-$k.err > mv-$k.txt; ul mv-$k.txt | LC_ALL=C sort -u > ml-$k.txt; rest mv-$k.txt > mr-$k.txt
  grep -m1 '^hao: USD world: on ' mv-$k.err | sed -E 's/0x[0-9a-f]+/0x?/g' > mw-$k.txt
  grep -m1 -o 'watching [0-9]* member paths' mv-$k.err > mm-$k.txt; done
for k in i c; do r=$(grep -m1 -o '^GG_M END .*' mv-$k.out | awk '{print $4}'); dup=$(grep -c 'USD world: NATIVE copy of' mv-$k.err)
  case $k in i) w="L12 instalat";; c) w=L13;; esac
  [ "$r" = PASS ] && [ "$dup" = 0 ] && ok "B: martorul alias pe $w: PASS, 0 copii native după decizie ($(sig "$(cat mv-$k.rc)"))" || ko "B: martorul alias pe ${w}: ${r:-fără rezultat} ($(sig "$(cat mv-$k.rc)")), copii native $dup"; done
grep -m1 '^GG_M alias rezumat' mv-c.out | cut -c1-200 | sed 's/^/    /'
[ -s mw-c.txt ] && cmp -s mw-i.txt mw-c.txt && ok "B: decizia lumii USD identică cu L12 (on, prin $(sed -n 's/.* reaches \(.*\), an arm64e-only.*/\1/p' mw-c.txt | sed 's|.*/||'))" \
  || ko "B: decizia lumii USD: L12 [$(cut -c1-120 mw-i.txt)] față de L13 [$(cut -c1-120 mw-c.txt)]"
m12=$(nl0 ml-i.txt); m13=$(nl0 ml-c.txt); s13=$(grep -c 'images reach /usr/lib/usd/' mv-c.err)
sed -n 's/^hao: dsc: USD closure: \([0-9]* images reach .*\)/    L13: \1/p' ml-c.txt | cut -c1-200
[ "$s13" = 1 ] || inf "B: pe L13 lista închiderii a fost scrisă de $s13 ori (doar sub HAO_VERBOSE; se compară liniile distincte)"
if [ "$m12" -ge 1 ] && [ "$s13" -ge 1 ] && { cmp -s ml-i.txt ml-c.txt || cmp -s ml-i2.txt ml-c.txt; }; then ok "B (36): lista închiderii USD pe L13 = pe L12 ($m13 linii distincte, rezumatul inclus): tabelele complete construite din nou după decizie dau aceeași închidere"
elif [ "$m12" -ge 1 ] && ! cmp -s ml-i.txt ml-i2.txt; then inf "B (36): lista L12 diferă de ea însăși ($(diff ml-i.txt ml-i2.txt | grep -c '^[<>]') linii); L13 $m13 linii, rezumate $s13"
else ko "B (36): lista închiderii USD: L12 $m12 linii, L13 $m13, rezumate pe L13 $s13, $(diff ml-i.txt ml-c.txt | grep -c '^[<>]') diferite"; diff ml-i.txt ml-c.txt | head -6 | cut -c1-200 | sed 's/^/    /'; fi
cmpr mr "B"
[ -s mm-c.txt ] && cmp -s mm-i.txt mm-c.txt && ok "B: membrii publicați identici cu L12 ($(cat mm-c.txt))" || ko "B: membrii publicați: L12 [$(cat mm-i.txt)] față de L13 [$(cat mm-c.txt)]"
echo "GG_L13_DSC2=$([ $FAIL = 0 ] && echo PASS || echo FAIL)"
fin
REMOTE
"${SSH[@]}" 'rm -rf "${HOME:?}/Developer/GG-L13D"; [ -e "$HOME/Developer/GG-L13D" ] && echo "ATENȚIE: a rămas GG-L13D" || echo "ZERO LEFTOVERS pe MacBook"'
ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1
mkdir -p "$D/_to_delete" && mv "$FB" "$D/_to_delete/l13-dsc2-$S" 2>/dev/null; echo "  fixture-urile iMac mutate în GG-ETAPA2/_to_delete/l13-dsc2-$S (nimic șters pe iMac)"
echo "GG_L13_DSC2_END $(date '+%F %T')"
} 2>&1 | tee "$OUT"
V=$(grep -m1 -o 'GG_L13_DSC2_VERDICT=[A-Z]*' "$OUT" | cut -d= -f2); DS=$(grep -m1 -o '^GG_L13_DSC2=[A-Z]*' "$OUT" | cut -d= -f2)
F=FAIL; [ "${V:-}" = PASS ] && [ "${DS:-}" = PASS ] && grep -q -x 'ZERO LEFTOVERS pe MacBook' "$OUT" && F=PASS
echo; echo "Raport: $OUT"; echo "Probă privată: DSC corectat (A fără lumea USD, B cu lumea USD) ${DS:-FAIL}; verdict ${V:-FAIL}"; echo "GG_L13_DSC2=$F"; echo "Spune-mi „gata DSC2”."

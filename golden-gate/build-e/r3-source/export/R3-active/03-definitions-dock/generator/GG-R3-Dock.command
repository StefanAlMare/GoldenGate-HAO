#!/bin/bash
# GG-R3-Dock — calificarea punctuală a reparației Dock (GG-ISSUE-11, biluțe / Cmd+Tab) pe baza R3 (decizia owner 07.12 14:41: intră în R3).
# Întrebări: (1) pe libhao R3 (e0422273 + seria GG, imaginea full d8a7b8c5) defectul _CPSEqualProcess mai apare fără unitate?
#            (2) unitatea fuzionată 21acabfa (8 înregistrări, sha 29112cb6) îl repară tot pe R3?
#            (3) fișierul de definiții activ de pe Data e acceptat de runtime-ul R3 la fel ca de cel instalat?
#            (4) revizia nouă a definițiilor (rândul ifunit 21acabfa înlocuit, celelalte neschimbate, versiunea +1) e acceptată de R3?
# Metoda = GG-DOCK-R7 (program ARM încorporat privat, HAO_IF_DIR fără/cu unitate), dar cu stub-ul și libhao-ul R3:
#   stub-ul se compilează în ~/Developer/GG-R3/arbore (doar src/front/stub.c; NU se recompilează libhao) și se șterge la final.
# DOAR CITIRE pe sistem: nu atinge Dock-ul, /usr/lib/hao, definițiile instalate, Data în afara ~/Developer/GG-R3-DOCK (șters la final).
#   pas 0 (≤30 s)   stare: libhao R3 full din priv/ și din build/ identice, python3 MacPorts pentru hao-embed
#   pas 1 (≤10 min) stub R3 (make doar pentru stub.c; oprire dacă make ar recompila altceva)
#   pas 2 (≤2 min)  programul de probă (C, arm64 + x86_64), referința nativă
#   pas 3 (≤3 min)  încorporare privată cu stub-ul R3; rulări „fără” și „cu unitate”
#   pas 4 (≤2 min)  definițiile: --defs-check cu HAO instalat și cu R3; revizia candidat; dovezi + payload pe iMac
# Progres live cu ora pe linii, test de viață în 30 s, puls la ~30 s fără linii noi (doar afișează).
set -u
export LC_ALL=C
caffeinate -dimsu -w $$ >/dev/null 2>&1 &
D="$HOME/Desktop/Golden/GG-R3-UPSTREAM"; TARGET="${1:-gg-user@192.0.2.10}"; mkdir -p "$D/rapoarte"
STAMP=$(date +%Y%m%d-%H%M%S); OUT="$D/rapoarte/R3-Dock-$STAMP.txt"; EV="$D/rapoarte/Dovezi-R3-Dock-$STAMP.tgz"
CP="/tmp/gg-r3dock-%C"
SSH=(ssh -o ConnectTimeout=30 -o ServerAliveInterval=30 -o ServerAliveCountMax=40 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=60m "$TARGET")
read -r -d '' REMOTE <<'EOF'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
export LC_ALL=C
M="$HOME/Developer/GG-R3"; A="$M/arbore/hao-runtime-e0422273"; B="$A/build"; W="$HOME/Developer/GG-R3-DOCK"
FULL=d8a7b8c54ca0d35627e6990a6deba06284038cedf99ca8743081754fdfbf2a09
UNIT=21acabfab6cc3ec9a3cf6d4d6b637f5a; USHA=29112cb6cd9c4868ccdde63c952aa9273832e1a7852e974fc105e7b9075f6d62
DD="/Library/Application Support/hao/definitions"; SD=/usr/lib/hao/definitions
echo "VIATA_R3DOCK $(date '+%F %T') pid $$"
cd "$W" || { echo "STOP: nu pot intra în $W"; echo GG_R3DOCK_REMOTE_END; exit 1; }
caffeinate -dimsu -w $$ & CAF=$!
exec > >(while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done) 2>&1
t(){ perl -e 'my $s=shift; my $p=fork; if(!$p){setpgrp(0,0); exec @ARGV or exit 127} $SIG{ALRM}=sub{kill "KILL",-$p; exit 124}; alarm $s; waitpid $p,0; my $r=$?; exit(($r & 127) ? 128+($r & 127) : $r>>8)' "$@"; }
sha(){ shasum -a 256 "$1" 2>/dev/null | cut -d' ' -f1; }
PASS=0; FAIL=0; INFO=0
ok(){ PASS=$((PASS+1)); echo "PASS  $*"; }; ko(){ FAIL=$((FAIL+1)); echo "FAIL  $*"; }; inf(){ INFO=$((INFO+1)); echo "INFO  $*"; }
mkdir -p dovezi cand
STUB_HAD=1; STO_HAD=1; FRONT_HAD=1; NEC=""; REP=""; DEFS=""
fin(){ kill $CAF 2>/dev/null
  [ $STUB_HAD = 0 ] && rm -f "$B/hao-stub"; [ $STO_HAD = 0 ] && rm -f "$B/front/stub.o"; [ $FRONT_HAD = 0 ] && rmdir "$B/front" 2>/dev/null
  [ "$(sha "$B/libhao.dylib")" = $FULL ] && echo "arbore/build: libhao full neatins; artefactele stub-ului scoase (arborele e ca după GG-R3-Build)" || echo "ATENȚIE: arbore/build/libhao.dylib nu mai e full"
  echo; echo "REZULTAT R3-DOCK: PASS=$PASS FAIL=$FAIL INFO=$INFO"
  echo "VERDICT R3-DOCK: necesară=${NEC:-?} reparată=${REP:-?} definiții=${DEFS:-?}"
  t 60 tar czf /tmp/gg-r3dock-dovezi.tgz -C "$W" dovezi cand 2>/dev/null && echo "dovezi: $(du -k /tmp/gg-r3dock-dovezi.tgz | cut -f1) KB"
  cd "$HOME"; rm -rf "$W"; echo GG_R3DOCK_REMOTE_END; exit 0; }
stop(){ ko "STOP: $1"; fin; }

SDK=$(ls -d /Library/Developer/CommandLineTools/SDKs/MacOSX27*.sdk 2>/dev/null | tail -1)
X="$HOME/Developer/GoldenGate-XCRUN-R1"; MKPATH="$PATH"; if [ -x "$X/toolchain/clang" ]; then CC="$X/toolchain/clang"; MKPATH="$X/bin:$PATH"; else CC="xcrun --sdk macosx clang"; fi   # ca în GG-R3-Build, doar pentru make
PY=""; for p in /opt/local/bin/python3.14 /opt/local/bin/python3; do [ -x "$p" ] && { PY=$p; break; }; done
CACHE=/System/Volumes/Preboot/Cryptexes/OS/System/Library/dyld

echo "=== pas 0: stare (≤30 s)"
echo "snapshot: $(t 20 diskutil info / 2>/dev/null | awk -F': *' '/Snapshot UUID/{print $2; exit}'); libhao instalat $(sha /usr/lib/hao/libhao.dylib | cut -c1-16); identitate $(sha /usr/lib/hao/libhao_identity.dylib | cut -c1-16); if/: $(ls /usr/lib/hao/if 2>/dev/null | wc -l | tr -d ' ') fișiere"
[ "$(sha "$M/priv/full/libhao.dylib")" = $FULL ] && ok "priv/full/libhao.dylib = R3 full d8a7b8c5" || stop "priv/full/libhao.dylib nu e d8a7b8c5"
[ "$(sha "$B/libhao.dylib")" = $FULL ] && ok "arbore/build/libhao.dylib = R3 full (stub-ul se leagă de el)" || stop "arbore/build/libhao.dylib nu e full (arborele a fost schimbat după GG-R3-Build)"
[ -f "$B/libhao_identity.dylib" ] || stop "lipsește arbore/build/libhao_identity.dylib"
[ -x "$M/priv/full/hao-r" ] || stop "lipsește priv/full/hao-r"
[ -n "$PY" ] && echo "python pentru hao-embed: $PY" || stop "lipsește python3 MacPorts (pentru hao-embed)"
echo "compilator: $CC"
[ -e "$B/hao-stub" ] || STUB_HAD=0; [ -e "$B/front/stub.o" ] || STO_HAD=0; [ -d "$B/front" ] || FRONT_HAD=0

echo; echo "=== pas 1: stub-ul R3 (≤10 min; doar src/front/stub.c)"
cd "$A" || stop "nu pot intra în arbore"
t 120 env PATH="$MKPATH" make -n CC="$CC" B=build HAO_LIBDIR="$M/priv/full" build/front/stub.o build/hao-stub > "$W/dovezi/make-plan.txt" 2>&1
grep -E '\.(c|S|m)( |$)' "$W/dovezi/make-plan.txt" | grep -v 'src/front/stub\.c' > "$W/dovezi/make-altele.txt"
if [ -s "$W/dovezi/make-altele.txt" ] || grep -q -- '-dynamiclib' "$W/dovezi/make-plan.txt"; then
  head -3 "$W/dovezi/make-altele.txt" | cut -c1-200; stop "make ar recompila și altceva decât stub.c (libhao rămâne neatins; nu continui)"; fi
ok "planul make: doar stub.c ($(grep -c 'src/front/stub\.c' "$W/dovezi/make-plan.txt") comenzi)"
s=$(date +%s); t 600 env PATH="$MKPATH" make CC="$CC" B=build HAO_LIBDIR="$M/priv/full" build/front/stub.o build/hao-stub > "$W/dovezi/make-stub.log" 2>&1; r=$?
echo "  make stub: rc=$r în $(( $(date +%s)-s )) s"
[ $r = 0 ] && [ -x "$B/hao-stub" ] && [ -f "$B/front/stub.o" ] && ok "stub R3 construit (hao-stub $(sha "$B/hao-stub" | cut -c1-12))" || { tail -5 "$W/dovezi/make-stub.log" | cut -c1-200; stop "stub-ul nu s-a construit"; }
[ "$(sha "$B/libhao.dylib")" = $FULL ] && ok "libhao din build neschimbat după make" || stop "make a schimbat libhao din build"
otool -L "$B/hao-stub" | grep -E 'libhao' | sed 's/^/    /'
cd "$W" || stop "nu pot intra în $W"

echo; echo "=== pas 2: programul de probă (≤2 min)"
cat > cps.c <<'C'
#include <stdio.h>
#include <stdint.h>
#include <stdlib.h>
#include <dlfcn.h>
#include <mach-o/loader.h>
typedef struct { uint32_t hi, lo; } PSN;
extern uint32_t _CPSEqualProcess(const PSN *, const PSN *);   /* tip lărgit intenționat: vedem tot registrul */
int main(int argc, char **argv) {
#if defined(__x86_64__)
    const char *arch = "x86_64";
#else
    const char *arch = "arm64";
#endif
    void *f = dlsym(RTLD_DEFAULT, "_CPSEqualProcess");
    printf("ARH %s dlsym=%s\n", arch, f ? "da" : "nu");
    int n = argc - 1 > 8 ? 8 : argc - 1; PSN p[8];
    for (int i = 0; i < n; i++) { p[i].hi = 0; p[i].lo = (uint32_t)strtoul(argv[i + 1], 0, 0); }
    for (int i = 0; i < n; i++) for (int j = 0; j < n; j++) {
        uint32_t r = _CPSEqualProcess(&p[i], &p[j]);
        uint32_t r2 = f ? ((uint32_t (*)(const PSN *, const PSN *))f)(&p[i], &p[j]) : 0;
        printf("PERECHE %s 0x%x 0x%x egale=%d import_w0=0x%08x dlsym_w0=0x%08x\n", arch, p[i].lo, p[j].lo, i == j, r, r2);
    }
    return 0;
}
C
t 90 xcrun clang -O1 -arch x86_64 cps.c -o cps-x86 -framework CoreGraphics -Wl,-undefined,dynamic_lookup 2>&1 | tail -3
t 90 xcrun clang -O1 -arch arm64 cps.c -o cps-arm -framework CoreGraphics -Wl,-undefined,dynamic_lookup 2>&1 | tail -3
[ -x cps-x86 ] && [ -x cps-arm ] && ok "compilat x86_64 + arm64" || stop "compilarea programului de probă a eșuat"
printf '%s' "SEFPSUYwMQACAAAAQAAAACGsq/q2zD7Jo89tTWtjf1oIAAAAGAAAAAABAACnAAAApwEAAAAAAADT/usncZI9CQEAAAAAAAAAAAAAAAAAAAAAAAJDAAAAABYAAAAAAAAAAAAAAAAAAAAAAAJDAAAAADAAAAAAAAAAAAAAAAAAAAAAAAJCAAAAAEEAAAAAAAAAAAAAAAAAAAAAAAJCAAAAAFMAAAAAAAAAAAAAAAAAAAAAAAJDAAAAAGgAAAAAAAAAAAAAAAAAAAAAAAJDAAAAAIIAAAAAAAAAAAAAAAAAAAAAAAJCAAAAAJQAAAAAAAAAAAAAAAAAAAAAAAJCAAAAAABfQ0dTSW5wdXRCdXR0b25TdGF0ZQBfQ0dTSW5wdXRNb2RpZmllcktleVN0YXRlAF9DUFNFcXVhbFByb2Nlc3MAX1NMUFNFcXVhbFByb2Nlc3MAX1NMU0lucHV0QnV0dG9uU3RhdGUAX1NMU0lucHV0TW9kaWZpZXJLZXlTdGF0ZQBfX0NQU0VxdWFsUHJvY2VzcwBfX1NMUFNFcXVhbFByb2Nlc3MA" > unit.b64
mkdir -p d-fara d-U; base64 -D -i unit.b64 -o "d-U/$UNIT" 2>/dev/null || base64 -d < unit.b64 > "d-U/$UNIT"
[ "$(sha "d-U/$UNIT")" = $USHA ] && ok "unitatea fuzionată (4 vechi + 4 noi) scrisă în director privat, sha 29112cb6" || stop "unitatea are alt hash"
chmod -R u+rwX,go+rX d-fara d-U
t 30 lsappinfo list > dovezi/ls.txt 2>&1
ASNS=$(grep -o 'ASN:0x0-0x[0-9a-f]*' dovezi/ls.txt | sed 's/ASN:0x0-//' | awk '!s[$0]++' | head -4 | tr '\n' ' ')
echo "procese folosite (ASN): $ASNS"
[ $(echo $ASNS | wc -w) -ge 2 ] || stop "prea puține procese pentru perechi"
t 30 ./cps-x86 $ASNS > dovezi/x86.txt 2>&1
awk 'function hx(s,  i,v){s=tolower(s); sub(/^0x/,"",s); v=0; for(i=1;i<=length(s);i++) v=v*16+index("0123456789abcdef",substr(s,i,1))-1; return v} /^PERECHE/{split($6,a,"="); v=hx(a[2]); lo=v%256; e=substr($5,7); if(lo!=e) bad++; n++; if(v!=lo) murdar++} END{printf "nativ x86_64: %d perechi, octetul de jos corect la %d, registru murdar (biți în plus) la %d\n", n, n-bad, murdar+0}' dovezi/x86.txt

echo; echo "=== pas 3: încorporare privată cu stub-ul R3 (≤3 min) și două rulări"
mkdir -p prog
( cd "$A" && t 180 "$PY" tools/hao-embed --stub "$B/hao-stub" --host-test --translate --x86-cache "$CACHE" -o "$W/prog/cps" "$W/cps-arm" ) > dovezi/emb.log 2>&1
[ -x prog/cps ] && ok "încorporat privat cu stub-ul R3: prog/cps" || { tail -3 dovezi/emb.log | tr -cd '[:print:]\n' | cut -c1-300; stop "hao-embed a eșuat"; }
otool -l prog/cps | awk '/LC_RPATH/{getline;getline;print "    rpath: " $2}'
LIBS=$(t 30 env DYLD_PRINT_LIBRARIES=1 HAO_IF_DIR="$W/d-fara" ./prog/cps 0x1 0x2 2>&1 >/dev/null | grep -a -o '/[^ ]*libhao\.dylib' | sort -u)
echo "    libhao încărcat: ${LIBS:-nevizibil}"
if [ -n "$LIBS" ]; then lb=1; for l in $LIBS; do [ "$(sha "$l")" = $FULL ] || lb=0; done; [ $lb = 1 ] && ok "programul încorporat rulează pe libhao R3 full" || ko "programul încorporat a încărcat alt libhao"; else inf "dyld nu arată biblioteca (rpath-urile de mai sus duc doar la R3 full)"; fi
for c in fara U; do
  t 60 env HAO_VERBOSE=1 HAO_IF_DIR="$W/d-$c" ./prog/cps $ASNS > dovezi/arm-$c.txt 2> dovezi/arm-$c.err; r=$?
  echo "rularea „$c”: rc=$r; $(grep -c ^PERECHE dovezi/arm-$c.txt) perechi"
  grep -a -i "$UNIT\|definitions file" dovezi/arm-$c.err | head -3 | cut -c1-230 | sed 's/^/    /'
  awk 'function hx(s,  i,v){s=tolower(s); sub(/^0x/,"",s); v=0; for(i=1;i<=length(s);i++) v=v*16+index("0123456789abcdef",substr(s,i,1))-1; return v} /^PERECHE/{e=substr($5,7); split($6,a,"="); split($7,b,"="); v=hx(a[2]); w=hx(b[2]);
       if(e==0 && v!=0) fi++; if(e==1 && v!=1) fe++; if(e==0 && w!=0) di++; n++; if(e==0 && v!=0 && shown<2){print "    FALS EGALE: " $3 " vs " $4 " w0=" a[2]; shown++}}
       END{printf "  %d perechi; DIFERITE „egale” (import): %d; EGALE greșit: %d; DIFERITE „egale” (dlsym): %d\n", n, fi+0, fe+0, di+0}' dovezi/arm-$c.txt
done
cnt(){ awk 'function hx(s,  i,v){s=tolower(s); sub(/^0x/,"",s); v=0; for(i=1;i<=length(s);i++) v=v*16+index("0123456789abcdef",substr(s,i,1))-1; return v} /^PERECHE/{e=substr($5,7); split($6,a,"="); split($7,b,"="); if(e==0 && (hx(a[2])!=0 || hx(b[2])!=0)) c++; if(e==1 && (hx(a[2])!=1 || hx(b[2])!=1)) c++} END{print c+0}' "$1"; }
NP=$(grep -c ^PERECHE dovezi/arm-U.txt); F0=$(cnt dovezi/arm-fara.txt); F1=$(cnt dovezi/arm-U.txt)
echo "fără unitate: $F0 greșeli; cu unitate: $F1 greșeli (din $NP perechi)"
if [ "$F0" -gt 0 ]; then NEC=DA; ok "pe R3 defectul apare fără unitate ($F0 greșeli): reparația e încă necesară (nu e rezolvată upstream)"
else NEC=NU; inf "pe R3 defectul NU apare fără unitate: reparația nu mai e necesară (UPSTREAM_RESOLVED de confirmat)"; fi
UL=$(grep -a -o '[0-9]* records, [0-9]* at their addresses' dovezi/arm-U.err | head -1)
if [ "$NP" -ge 4 ] && [ "$F1" = 0 ] && [ "$UL" = "8 records, 4 at their addresses" ]; then REP=DA; ok "cu unitatea fuzionată: 0 greșeli, „$UL”"
else REP=NU; ko "cu unitatea: $F1 greșeli, „${UL:-unitate neîncărcată}” (aștept 0 și 8 records, 4 at their addresses)"; fi

echo; echo "=== pas 4: definițiile (≤2 min)"
ls -le@O "$DD" "$SD" > dovezi/defs-ls.txt 2>&1
vmax(){ ls "$1" 2>/dev/null | grep -E '^26B131-[0-9]+\.haodefs$' | sed -E 's/^26B131-([0-9]+)\.haodefs$/\1/' | sort -n | tail -1; }
CUR=$(vmax "$DD"); BASEV=$(vmax "$SD")
echo "Data: $(ls "$DD" 2>/dev/null | tr '\n' ' '); cea mai mare versiune: ${CUR:-niciuna}"
echo "sistem ($SD): $(ls "$SD" 2>/dev/null | tr '\n' ' '); cea mai mare versiune: ${BASEV:-niciuna}"
[ -n "$CUR" ] || stop "nu există definiții pe Data"
P="$DD/26B131-$CUR.haodefs"; NV=$((CUR+1)); C="$W/cand/26B131-$NV.haodefs"
echo "predecesor: $P ($(stat -f '%z B %Su:%Sg %Sp' "$P"), sha $(sha "$P" | cut -c1-16))"
[ -z "$BASEV" ] || [ "$BASEV" -lt "$NV" ] && ok "versiunea nouă $NV e peste definițiile de bază din sistem (${BASEV:-niciuna})" || ko "definițiile de bază au versiunea $BASEV ≥ $NV"
t 30 /usr/libexec/hao --defs-check "$P" > dovezi/defs-pred-instalat.txt 2>&1; r1=$?
t 30 "$M/priv/full/hao-r" --defs-check "$P" > dovezi/defs-pred-r3.txt 2>&1; r2=$?
sed 's/^/    instalat: /' dovezi/defs-pred-instalat.txt | head -6; sed 's/^/    R3:       /' dovezi/defs-pred-r3.txt | head -6
if [ $r1 = 0 ] && [ $r2 = 0 ] && cmp -s dovezi/defs-pred-instalat.txt dovezi/defs-pred-r3.txt; then ok "definițiile active (versiunea $CUR) sunt acceptate identic de HAO instalat și de R3"
else ko "definițiile active: instalat rc=$r1, R3 rc=$r2, rezultate $(cmp -s dovezi/defs-pred-instalat.txt dovezi/defs-pred-r3.txt && echo identice || echo DIFERITE)"; fi
if [ -n "$BASEV" ]; then t 30 "$M/priv/full/hao-r" --defs-check "$SD/26B131-$BASEV.haodefs" > dovezi/defs-baza-r3.txt 2>&1; inf "definițiile de bază din sistem prin R3: $(head -1 dovezi/defs-baza-r3.txt | sed 's/.*: //' | cut -c1-120)"; fi
cp "$P" "cand/26B131-$CUR.haodefs.predecesor"
perl -e '
  use strict; use Digest::SHA qw(sha256_hex); use MIME::Base64;
  my ($in, $out, $b64f, $uuid, $nv) = @ARGV;
  open my $f, "<", $in or die "citire\n"; my $d = do { local $/; <$f> }; close $f;
  my ($h1, $h2, $body) = $d =~ /\A([^\n]*)\n([^\n]*)\n(.*)\z/s or die "format\n";
  $h1 =~ /^hao-defs 1 build=26B131 version=(\d+)$/ or die "antet: $h1\n";
  $h2 eq "sha256 " . sha256_hex($body) or die "sha-ul predecesorului nu corespunde\n";
  open my $u, "<", $b64f or die; my $b64 = do { local $/; <$u> }; $b64 =~ s/\s+//g;
  my @l = split /\n/, $body, -1; my $hit = 0;
  for my $x (@l) {
    my ($code) = split /#/, $x, 2; my @t = grep { length } split /[ \t]+/, $code;
    next unless @t == 3 && $t[0] eq "ifunit";
    (my $id = lc $t[1]) =~ s/-//g; next unless $id eq $uuid;
    $x =~ s/\Q$t[2]\E/$b64/ or die "înlocuire\n"; $hit++;
  }
  $hit == 1 or die "rânduri ifunit $uuid: $hit (aștept 1)\n";
  my $nb = join "\n", @l;
  open my $o, ">", $out or die; print $o "hao-defs 1 build=26B131 version=$nv\nsha256 " . sha256_hex($nb) . "\n" . $nb; close $o;
  print "candidat scris: versiunea $nv\n";' "$P" "$C" unit.b64 "$UNIT" "$NV" 2>&1 | sed 's/^/    /'
[ -s "$C" ] || stop "revizia candidat nu s-a generat"
ND=$(diff "$P" "$C" | grep -c '^[<>]'); echo "    diferențe față de predecesor: $ND linii (aștept 6 = antet, sha256, rândul ifunit $UNIT)"
DU=$(UNIT=$UNIT perl -MMIME::Base64 -MDigest::SHA=sha256_hex -ne 'my ($c)=split /#/; my @t=grep{length}split /[ \t]+/,$c; next unless @t==3 && $t[0] eq "ifunit"; (my $i=lc $t[1])=~s/-//g; print sha256_hex(decode_base64($t[2])),"\n" if $i eq $ENV{UNIT};' "$C")
t 30 "$M/priv/full/hao-r" --defs-check --no-owner-check "$C" > dovezi/defs-cand-r3.txt 2>&1; r3=$?
t 30 /usr/libexec/hao --defs-check --no-owner-check "$C" > dovezi/defs-cand-instalat.txt 2>&1; r4=$?
sed 's/^/    R3:       /' dovezi/defs-cand-r3.txt | head -6
rows(){ sed -n '2,$p' "$1"; }
if [ "$ND" = 6 ] && [ "$DU" = $USHA ] && [ $r3 = 0 ] && grep -q "accepted: format 1, build 26B131, version $NV" dovezi/defs-cand-r3.txt && [ "$(rows dovezi/defs-cand-r3.txt)" = "$(rows dovezi/defs-pred-r3.txt)" ]; then
  DEFS=OK; ok "revizia 26B131-$NV: acceptată de R3, aceleași rânduri ca predecesorul, unitatea decodată = 29112cb6, doar rândul $UNIT schimbat"
else DEFS=NU; ko "revizia 26B131-$NV: diferențe=$ND, unitate=${DU:0:12}, R3 rc=$r3"; fi
[ $r4 = 0 ] && inf "și HAO instalat acceptă revizia $NV (formatul nu s-a schimbat)" || inf "HAO instalat refuză revizia $NV: $(head -1 dovezi/defs-cand-instalat.txt | cut -c1-120)"
( cd cand && shasum -a 256 * ) > cand/SHA256SUMS.txt; sed 's/^/    /' cand/SHA256SUMS.txt
echo "PAYLOAD_DEFS_PRED=26B131-$CUR $(sha "$P")"; echo "PAYLOAD_DEFS_NEW=26B131-$NV $(sha "$C")"
fin
EOF
{
echo "GG_R3DOCK start $(date '+%F %T')"
echo "[$(date +%T)] verific MacBook-ul prin SSH"
busy=$("${SSH[@]}" 'pgrep -f "Developer/GG-(NSURL|PYSPAWN|AGGSPI|MODA|R3-DOCK|DOCK-R|SNAP-DUPA)" | tr "\n" " "; pgrep -x make | tr "\n" " "' 2>/dev/null) || { echo "STOP: MacBook-ul nu răspunde prin SSH"; exit 1; }
[ -z "${busy// /}" ] || { echo "STOP: pe MacBook rulează deja o probă sau o compilare (pid $busy); las-o să termine"; exit 1; }
"${SSH[@]}" 'rm -rf "$HOME/Developer/GG-R3-DOCK" /tmp/gg-r3dock.txt /tmp/gg-r3dock-dovezi.tgz; mkdir -p "$HOME/Developer/GG-R3-DOCK"' 2>&1
st=$(printf '%s' "$REMOTE" | "${SSH[@]}" 'cat > "$HOME/Developer/GG-R3-DOCK/d.sh"; nohup bash "$HOME/Developer/GG-R3-DOCK/d.sh" > /tmp/gg-r3dock.txt 2>&1 & echo "@@PID $!"' 2>&1)
RP=$(printf '%s\n' "$st" | sed -n 's/^@@PID \([0-9][0-9]*\)$/\1/p' | tail -1)
[ -n "$RP" ] || { echo "STOP: pornirea pe MacBook a eșuat: $st"; exit 1; }
echo "[$(date +%T)] pornit pe MacBook (pid $RP); aștept prima linie (maximum 30 s)"
ok=0; for i in 1 2 3 4 5 6; do sleep 5; "${SSH[@]}" 'grep -q "^VIATA_R3DOCK" /tmp/gg-r3dock.txt 2>/dev/null' && { ok=1; break; }; done
if [ $ok = 0 ]; then
  echo "STOP: testul de viață a eșuat (fără prima linie în 30 s). Stare:"
  "${SSH[@]}" "ps -o pid,etime,stat,command -p $RP 2>&1 | cut -c1-200; head -c 600 /tmp/gg-r3dock.txt; kill -9 $RP 2>/dev/null; rm -rf \$HOME/Developer/GG-R3-DOCK /tmp/gg-r3dock.txt" 2>&1 | sed 's/^/    /'
  ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1; echo "GG_R3DOCK_END (eșuat la testul de viață)"; exit 1
fi
echo "[$(date +%T)] test de viață trecut"
n=0; fin=0; t0=$(date +%s); last=$t0; lp=$t0; fail=0; pas="(început)"
PULS='ps -axo pid=,ppid=,etime=,pcpu=,comm= | awk -v r='"$RP"' '"'"'{pp[$1]=$2; l[$1]=$0} END{for(p in pp){q=p; n=0; while(q!="" && q!=r && n<50){q=pp[q]; n++} if(q==r && p!=r) print l[p]}}'"'"' | awk '"'"'$5 !~ /(bash|sh|sleep|perl|ps|awk|date|sed|grep|tr|cut|wc|cat|tee)$/ {c=$5; sub(/.*\//,"",c); printf "%s %s %s%%; ", c, $3, $4}'"'"'; echo; uptime | sed "s/.*load averages*: *//"'
for i in $(seq 1 600); do
  sleep 5
  chunk=$("${SSH[@]}" "f=/tmp/gg-r3dock.txt; c=\$(wc -l < \$f 2>/dev/null | tr -d ' '); c=\${c:-0}; [ \$c -gt $n ] && sed -n \"$((n+1)),\${c}p\" \$f; echo \"@@C \$c\"; kill -0 $RP 2>/dev/null && echo '@@VIU 1' || echo '@@VIU 0'" 2>/dev/null) || { fail=$((fail+1)); [ $fail -ge 6 ] && echo "[$(date +%T)] ATENȚIE: SSH nu răspunde de $((fail*5)) s"; continue; }
  fail=0
  c=$(printf '%s\n' "$chunk" | sed -n 's/^@@C \([0-9][0-9]*\)$/\1/p' | tail -1); [ -n "$c" ] || continue
  new=$(printf '%s\n' "$chunk" | grep -v '^@@' | grep -v '^$'); [ -n "$new" ] && { printf '%s\n' "$new"; pas=$(printf '%s\n' "$new" | tail -1 | sed 's/^\[[0-9:]*\] *//' | cut -c1-90); }
  [ "$c" -gt "$n" ] && { n=$c; last=$(date +%s); lp=$last; }
  printf '%s\n' "$chunk" | grep -q GG_R3DOCK_REMOTE_END && { fin=1; break; }
  if printf '%s\n' "$chunk" | grep -q '^@@VIU 0'; then
    sleep 2; rest=$("${SSH[@]}" "sed -n '$((n+1)),\$p' /tmp/gg-r3dock.txt" 2>/dev/null); [ -n "$rest" ] && printf '%s\n' "$rest"
    printf '%s\n' "$rest" | grep -q GG_R3DOCK_REMOTE_END && { fin=1; break; }
    echo "[$(date +%T)] STOP: procesul de pe MacBook (pid $RP) nu mai există și n-a ajuns la final"; break
  fi
  now=$(date +%s)
  if [ $((now-last)) -ge 30 ] && [ $((now-lp)) -ge 30 ]; then lp=$now
    pl=$("${SSH[@]}" "$PULS" 2>/dev/null); act=$(printf '%s\n' "$pl" | sed -n 1p); ld=$(printf '%s\n' "$pl" | sed -n 2p)
    echo "[$(date +%T)] (puls) $(( (now-last)/60 ))m$(( (now-last)%60 ))s fără linii noi, total $(( (now-t0)/60 )) min | pas: $pas | activ: ${act:-nimic în afară de script} | load: ${ld:-?}"
  fi
done
[ $fin = 1 ] || echo "ATENȚIE: proba n-a terminat normal; ieșirea rămâne pe MacBook în /tmp/gg-r3dock.txt"
if scp -q -o ControlPath="$CP" "$TARGET:/tmp/gg-r3dock-dovezi.tgz" "$EV" 2>/dev/null; then
  echo "[$(date +%T)] dovezi copiate: $EV"
  PD="$D/payload-r3/defs"; mkdir -p "$PD"; TX=$(mktemp -d /tmp/gg-r3dock.XXXXXX)
  tar xzf "$EV" -C "$TX" cand 2>/dev/null && cp "$TX"/cand/* "$PD/" && echo "[$(date +%T)] payload definiții pentru tranzacție: $PD ($(ls "$TX/cand" | tr '\n' ' '))"
  rm -rf "${TX:?}"
else echo "[$(date +%T)] dovezi: nimic de copiat"; fi
[ $fin = 1 ] && "${SSH[@]}" 'rm -f /tmp/gg-r3dock.txt /tmp/gg-r3dock-dovezi.tgz; ls -d "$HOME/Developer/GG-R3-DOCK" /tmp/gg-r3dock* 2>/dev/null || echo "curățare MacBook: ZERO LEFTOVERS (în afară de ~/Developer/GG-R3, păstrat pentru R3)"' 2>&1
ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1
echo "GG_R3DOCK_END $(date '+%F %T')"
} 2>&1 | tee "$OUT"
echo; echo "Raport: $OUT"; echo "Spune-mi „Gata”."

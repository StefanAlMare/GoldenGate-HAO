#!/bin/bash
# GG-GLPIN-R3-Local — verificare LOCALĂ pe iMac (fără SSH, fără MacBook, nimic instalat) a gărzii r2 GG-LEGACY-GL-TSD-GUARD.
#   1) adaptorul se construiește exact ca în R2 pas 0 (-Werror) și are aceleași exporturi / dependențe / __interpose ca ef4b6ba1;
#   2) un „driver GL” fals (bundle care leagă OpenGL și își face o cheie pthread cu destructor, ca GeForceGLDriver) reproduce
#      căderea fără gardă (martor) și nu mai cade cu garda; testat cu legare modernă (__got/__DATA_CONST) și veche (__la_symbol_ptr);
#   3) destructorul driverului rulează normal cât timp driverul e încărcat; o cheie ștearsă de driver nu e atinsă după reutilizare.
set -u
G="$HOME/Desktop/Golden"; D="$G/GG-GLPIN-R1"; S=$(date +%Y%m%d-%H%M%S); L="$D/build/local"; OUT="$D/rapoarte/GLPIN-R3-Local-$S.txt"
mkdir -p "$D/rapoarte" "$L"; rm -rf "$L/ext" "$L/w"; mkdir -p "$L/ext" "$L/w"
G5="$G/GG-METAL-ADAPTER-R1/build/libGGMetalABI-ADAPTER-R1.dylib"
t(){ perl -e 'my $s=shift; my $p=fork; if(!$p){exec @ARGV or exit 127} $SIG{ALRM}=sub{kill "KILL",$p; exit 124}; alarm $s; waitpid $p,0; my $r=$?; exit(($r & 127) ? 128+($r & 127) : $r>>8)' "$@"; }
{
PASS=0; FAIL=0; ok(){ PASS=$((PASS+1)); echo "  PASS $1"; }; ko(){ FAIL=$((FAIL+1)); echo "  FAIL $1"; }
cc=$(xcrun --find clang 2>/dev/null); sdk=/Applications/Xcode.app/Contents/Developer/Platforms/MacOSX.platform/Developer/SDKs/MacOSX26.5.sdk
[ -d "$sdk" ] || sdk=$(xcrun --sdk macosx --show-sdk-path 2>/dev/null)
echo "GG_GLPIN_R3_LOCAL start $(date '+%F %T'); $("$cc" --version | head -1); sdk $(basename "$sdk")"
echo "surse: adapter.m $(shasum -a 256 "$D/source/adapter.m" | cut -c1-8), gl_tsd_pin.h $(shasum -a 256 "$D/source/gl_tsd_pin.h" | cut -c1-8)"
echo "=== 1: adaptorul (rețeta R2 pas 0)"
W="$L/w"; cp "$D/source/"*.h "$D/source/adapter.m" "$D/source/native_demand.c" "$W/"
CF=(-arch x86_64 -isysroot "$sdk" -mmacosx-version-min=13.0 -O2 -Wall -Wextra -Werror)
if ( cd "$W" && "$cc" "${CF[@]}" -DGG_ARCHIVE_GATE_NONEMPTY=1 -dynamiclib -install_name /usr/lib/hao/libGGMetalABI.dylib adapter.m native_demand.c -lobjc -framework Metal -Wl,-not_for_dyld_shared_cache -o "$W/cand.dylib" ) 2>"$W/c.log"; then
  ok "adaptorul se compilează cu -Werror ($(shasum -a 256 "$W/cand.dylib" | cut -c1-8))"
  nm -gU "$G5" | awk '{print $3}' | sort > "$W/e0"; nm -gU "$W/cand.dylib" | awk '{print $3}' | sort > "$W/e1"
  cmp -s "$W/e0" "$W/e1" && ok "exporturi identice cu ef4b6ba1" || ko "exporturi: $(diff "$W/e0" "$W/e1" | tr '\n' ' ')"
  d0=$(otool -L "$G5" | tail -n +2 | awk '{print $1}' | tr '\n' ' '); d1=$(otool -L "$W/cand.dylib" | tail -n +2 | awk '{print $1}' | tr '\n' ' ')
  [ "$d0" = "$d1" ] && ok "dependențe + install_name identice" || ko "dependențe: G5 [$d0] candidat [$d1]"
  i0=$(otool -s __DATA __interpose "$G5" | tail -n +3 | wc -l | tr -d ' '); i1=$(otool -s __DATA __interpose "$W/cand.dylib" | tail -n +3 | wc -l | tr -d ' ')
  [ "$i0" = "$i1" ] && ok "__interpose neschimbat ($i1 rânduri)" || ko "__interpose G5 $i0 / candidat $i1"
  strings -a "$W/cand.dylib" | grep -q 'GG_E_GLPIN INSTALLED r2' && ok "marcajul GLPIN r2 prezent" || ko "marcajul GLPIN r2 lipsește"
else tail -15 "$W/c.log"; ko "adaptorul NU se compilează"; fi
echo "=== 2: driverul GL fals + programul de test"
P="$L/ext/"
for v in Fake:modern Old:veche; do n=${v%%:*}; b="$L/ext/${n}GLDriver.bundle/Contents/MacOS"; mkdir -p "$b"
  ex=(); [ "$n" = Old ] && ex=(-Wl,-no_fixup_chains)
  if "$cc" -arch x86_64 -isysroot "$sdk" -mmacosx-version-min=13.0 -O1 -bundle ${ex[@]+"${ex[@]}"} "$D/tests/gg_glpin_fake.c" -Wl,-needed_framework,OpenGL -o "$b/${n}GLDriver" 2>"$W/f-$n.log" && codesign -f -s - "$b/${n}GLDriver" >/dev/null 2>&1; then
    sec=$(otool -l "$b/${n}GLDriver" | grep -E 'sectname (__got|__la_symbol_ptr)' | awk '{print $2}' | sort -u | tr '\n' ' ')
    ok "driver fals $n (legare ${v#*:}: $sec) construit"; else cat "$W/f-$n.log"; ko "driverul fals $n nu se construiește"; fi
done
"$cc" "${CF[@]}" -DGG_GLPIN_TEST_PREFIX="\"$P\"" -I"$D/source" "$D/tests/gg_glpin_local.c" -o "$L/gg_glpin_local" 2>"$W/h.log" && codesign -f -s - "$L/gg_glpin_local" >/dev/null 2>&1 \
  && ok "programul de test se compilează cu antetul gărzii (-Werror)" || { cat "$W/h.log"; ko "programul de test nu se compilează"; }
touch "$W/.t0"
sig(){ case $1 in 0) echo rc=0;; 124) echo TIMEOUT;; 134) echo SIGABRT;; 138) echo SIGBUS;; 139) echo SIGSEGV;; *) echo "rc=$1";; esac; }
r(){ local n=$1; shift; ( cd "$L" && t 20 env ${RENV:-GG_NOP=1} ./gg_glpin_local "$@" ) > "$W/o-$n.txt" 2>&1; S=$(sig $?); O="$W/o-$n.txt"
     echo "  [$n $2 $3] $S | $(grep -E '^GG_E_GLPIN|^UNLOAD|^FAKE_DTOR|^HARNESS|^SURVIVED|^FAKE_INIT' "$O" | cut -c1-90 | tr '\n' ';')"; }
for n in Fake Old; do B="$L/ext/${n}GLDriver.bundle/Contents/MacOS/${n}GLDriver"; [ -f "$B" ] || continue
  r $n-ctl "$B" ctl own
  case "$S" in SIGSEGV|SIGBUS) ok "$n martor: căderea reprodusă ($S la ieșirea firului, destructor descărcat)";; *) ko "$n martor fără cădere ($S): testul nu reproduce defectul";; esac
  r $n-cand "$B" cand own
  { [ "$S" = rc=0 ] && grep -q '^UNLOAD UNLOADED' "$O" && grep -q '^SURVIVED' "$O"; } && ok "$n candidat: driver descărcat, firul iese fără cădere" || ko "$n candidat own ($S)"
  grep -q "GG_E_GLPIN GUARDED .*path=$B" "$O" && ok "$n: cheia driverului e păzită (GUARDED)" || ko "$n: lipsește GUARDED"
  grep -q 'GG_E_GLPIN REBOUND .*pointers=[1-9].*failed=0' "$O" && ok "$n: importul redirecționat (REBOUND, failed=0)" || ko "$n: REBOUND lipsă sau eșuat"
  grep -q 'GG_E_GLPIN NEUTRALIZED .*keys=1' "$O" && ok "$n: destructorul neutralizat la descărcare" || ko "$n: lipsește NEUTRALIZED"
  grep -q '^FAKE_DTOR' "$O" && ko "$n: destructorul driverului a rulat după descărcare" || ok "$n: niciun apel în driverul descărcat"
  r $n-live "$B" cand live
  { [ "$S" = rc=0 ] && grep -q '^FAKE_DTOR' "$O"; } && ok "$n: cât e încărcat, destructorul driverului rulează normal (prin trambulină)" || ko "$n live ($S)"
  r $n-self "$B" cand self
  { [ "$S" = rc=0 ] && grep -q '^HARNESS_DTOR' "$O" && grep -q '^FAKE_SELFDELETE rc=0' "$O"; } && ok "$n: cheie ștearsă de driver → numărul refolosit rămâne intact (HARNESS_DTOR)" || ko "$n self ($S)"
  grep -q 'NEUTRALIZED' "$O" && ko "$n self: a neutralizat o cheie care nu mai era a driverului" || ok "$n self: nicio cheie străină atinsă"
  RENV=GG_GLPIN_DISABLE=1; r $n-off "$B" off own
  { case "$S" in SIGSEGV|SIGBUS) true;; *) false;; esac; } && grep -q 'GG_E_GLPIN DISABLED' "$O" && ok "$n comutator GG_GLPIN_DISABLE: comportament = martor ($S)" || ko "$n comutator ($S)"
  RENV=
done
find "$HOME/Library/Logs/DiagnosticReports" -maxdepth 1 -newer "$W/.t0" -name 'gg_glpin_local*' -exec rm -f {} \; 2>/dev/null
echo "=== rezumat local: PASS $PASS / FAIL $FAIL"
[ "$FAIL" = 0 ] && [ "$PASS" -gt 20 ] && echo "GG_GLPIN_LOCAL_VERDICT=PASS" || echo "GG_GLPIN_LOCAL_VERDICT=FAIL"
} 2>&1 | tee "$OUT"
echo "Raport: $OUT"

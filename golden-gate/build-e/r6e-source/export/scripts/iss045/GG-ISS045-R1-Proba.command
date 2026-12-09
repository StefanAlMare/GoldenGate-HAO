#!/bin/bash
# GG-ISS045-R1 — probă PRIVATĂ (GG-ISS-045, pauza de ~3 min la prima pornire a unei aplicații noi).
# Candidat GG-METAL-LOWPOWER-ROUTE r1 = adaptorul R6C + filtrul de enumerare (lowpower_route.h): cadrele sistemului
# (RenderBox, WebCore, CoreImage, AppKit) nu mai primesc HD 4000 în lista de GPU-uri când există GT 650M.
# Pe MacBook: o copie TextMate/OCC cu bundle id nou, pornită o dată rece cu candidatul inserat. Fără sudo, fără instalare.
# ~5 minute. O singură parolă. La final se șterge tot ce a creat proba.
set -u
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
G="$HOME/Desktop/Golden"; F="$G/GG-ISS045-R1"
. "$G/GG-RETEA/gg-macbook.sh" || { echo "STOP: lipsește GG-RETEA/gg-macbook.sh"; exit 1; }
S=$(date +%Y%m%d-%H%M%S); W="$F/work-$S"; RP="$F/rapoarte/ISS045-R1-$S"; OUT="$RP.txt"
mkdir -p "$F/rapoarte" "$W/pkg" "$RP"
lim(){ perl -e 'alarm shift; exec @ARGV' "$@"; }
{
echo "GG_ISS045_R1 start $(date '+%F %T')"
sdk=/Applications/Xcode.app/Contents/Developer/Platforms/MacOSX.platform/Developer/SDKs/MacOSX26.5.sdk
[ -d "$sdk" ] || sdk=$(xcrun --sdk macosx --show-sdk-path 2>/dev/null)
echo "=== 1. candidatul (sursele R6C + lowpower_route.h; install_name de probă, ca să nu se ciocnească cu adaptorul din cache)"
cp "$F/adapter/"*.h "$F/adapter/adapter.m" "$F/adapter/native_demand.c" "$W/"
( cd "$W" && xcrun clang -arch x86_64 -isysroot "$sdk" -mmacosx-version-min=13.0 -O2 -Wall -Wextra -Werror -DGG_ARCHIVE_GATE_NONEMPTY=1 \
   -dynamiclib -install_name /usr/lib/hao/libGGMetalABI-lpr-proba.dylib adapter.m native_demand.c -lobjc -framework Metal \
   -Wl,-not_for_dyld_shared_cache -o "$W/pkg/cand.dylib" ) 2>"$W/c.log" && codesign -f -s - "$W/pkg/cand.dylib" >/dev/null 2>&1 \
   || { tail -10 "$W/c.log"; echo "STOP: candidatul nu se compilează"; exit 1; }
echo "  cand.dylib $(shasum -a 256 "$W/pkg/cand.dylib" | cut -c1-8); lowpower_route.h $(shasum -a 256 "$F/adapter/lowpower_route.h" | cut -c1-8)"
cp "$F/source/remote.sh" "$W/pkg/remote.sh"; echo "$S" > "$W/pkg/stamp.txt"
tar czf "$W/pkg.tgz" -C "$W/pkg" . || { echo "STOP: pachet"; exit 1; }
GG_MB_ORA=0; gg_mb_gaseste "${1:-}" || { echo "STOP: MacBook negăsit"; exit 1; }; TARGET=$GG_MB_TINTA
echo "=== 2. MacBook $TARGET (o singură parolă; ~5 minute; pe ecranul MacBook apare o fereastră TextMate/OCC și se închide singură)"
CP="/tmp/gg-lsslice-%C"   # 09.12: conexiunea comună cu etapa 2a (o singură parolă)
SSHM=(ssh -o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=40 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=40m "${GG_MB_SSHID[@]}" "$TARGET")
RDIR='$HOME/Developer/GG-ISS045-R1'
lim 120 "${SSHM[@]}" "D=\"$RDIR\"; rm -rf \"\$D\"; mkdir -p \"\$D/rap\"; tar xzf - -C \"\$D\" && (nohup /bin/bash \"\$D/remote.sh\" >/dev/null 2>&1 </dev/null &); echo lansat" < "$W/pkg.tgz" || echo "  nu am putut lansa (SSH)"
ok=0
for i in $(seq 1 40); do
  sleep 10
  r=$(lim 40 "${SSHM[@]}" "test -f \"$RDIR/rap/GATA\" && echo GATA; tail -1 \"$RDIR/rap/ps.txt\" 2>/dev/null" 2>/dev/null)
  [ -n "$r" ] && echo "  [$i] $(echo "$r" | tr '\n' ' ')"
  case "$r" in *GATA*) ok=1; break;; esac
done
lim 180 "${SSHM[@]}" "tar czf - -C \"$RDIR\" rap" 2>/dev/null | tar xzf - -C "$RP"
[ "$ok" = 1 ] && lim 40 "${SSHM[@]}" "rm -rf \"$RDIR\"; test -e \"$RDIR\" && echo RAMAS || echo ZERO_RESTURI" 2>/dev/null
ssh -o ControlPath="$CP" -O exit "$TARGET" 2>/dev/null
P="$RP/rap"; [ -d "$P" ] || { echo "STOP: nu au venit rapoarte"; exit 1; }
echo "=== 3. rezultate"
for n in bundle context semn durata imagini curatare; do echo "--- $n"; cut -c1-200 "$P/$n.txt" 2>/dev/null; done
APPN=$(grep -o 'ParentProcessName=[^)]*' "$P/mtl.txt" | grep -v -i -E 'WebKit|WindowServer|loginwindow' | sed 's/ParentProcessName=//; s/_[0-9]*$//' | sort | uniq -c | sort -rn | head -1 | awk '{print $2}')
mx=$(perl -ne 'print "$1\n" if /Compilation SUCCESS \(ParentProcessName=(?!com_apple_WebKit)[^)]*\).*Time ([\d.]+) ms/' "$P/mtl.txt" | sort -n | tail -1)
wk=$(perl -ne 'print "$1\n" if /Compilation SUCCESS \(ParentProcessName=com_apple_WebKit[^)]*\).*Time ([\d.]+) ms/' "$P/mtl.txt" | sort -n | tail -1)
nc=$(grep -c "Compilation SUCCESS" "$P/mtl.txt" 2>/dev/null)
fl=$(cat "$P/app-log.txt" "$P/app-stderr.txt" 2>/dev/null | grep -c -E "Compiler failed|precondition failure")
ro=$(cat "$P/app-log.txt" "$P/app-stderr.txt" 2>/dev/null | grep -c "GG_E_LPR ROUTED")
ka=$(cat "$P/app-log.txt" "$P/app-stderr.txt" 2>/dev/null | grep -c -E "GG_E_KEPLER_NATIVE ADMISSION armed=1|GG_KEPLER_ARM result=0 lowerer=1")   # 09.12: pe R6E jurnalul nu compune mesajele imaginilor din cache (compose failure); libGGKeplerFramebuffer e în afara cache-ului
ig=$(grep -c -i "libIGIL" "$P/sample-mtl.txt" 2>/dev/null)
viu=$(sed -n 's/.*aplicatia_vie_la_final=\([01]\).*/\1/p' "$P/durata.txt")
echo "aplicatie=$APPN compilari=$nc max_aplicatie_ms=${mx:-0} max_WebKitGPU_ms=${wk:-0} (WebKit GPU e proces de platformă: îl repară doar instalarea în cache)"
echo "GG_E_LPR_ROUTED=$ro KEPLER_ARMED=$ka Compiler_failed_sau_precondition=$fl libIGIL_in_sample=${ig:-0} aplicatia_vie=$viu"
v=PASS
[ "$ro" -ge 1 ] || v=INCONCLUSIV
[ "$ka" -ge 1 ] || v=INCONCLUSIV
[ "$v" = PASS ] && { awk -v m="${mx:-0}" 'BEGIN{exit !(m<10000)}' || v=FAIL; [ "$fl" = 0 ] || v=FAIL; [ "${ig:-0}" = 0 ] || v=FAIL; [ "$viu" = 1 ] || v=FAIL; }
echo "GG_ISS045_R1=$v"
echo "GG_ISS045_R1 gata $(date '+%F %T')"
} 2>&1 | tee "$OUT"

#!/bin/bash
# GG-S2-Garda r1 (09.12, GG-ISS-028/043, după GG-S2-Cadere 22:18) — DOAR CITIRE. O singură parolă (MacBook), fără sudo, ~1–2 min.
# Cadere: cmio a căzut în ACELAȘI destructor mort GeForceGLDriver+0x27172d, apelat direct de _pthread_tsd_cleanup (fără
# trambulina gărzii). Raportul arată și de ce: în proces, libsystem_pthread e încărcat la 0x10cd44000, ÎN AFARA cache-ului
# (cache la 0x7ff80db4d000), la fel libsystem_kernel și libsystem_platform; așa e în toate rapoartele din 06–09.12 (sharingd,
# hao-r, cmio). Garda r4 redirecționează pthread_key_create în trie-ul lui libsystem_pthread DIN CACHE; dacă biblioteca vine
# de pe disc, dyld nu consultă trie-ul acela și garda nu e atinsă. Proba măsoară direct, în sistemul instalat:
#   1  fișierele de pe disc de la căile din cache (libSystem.B, libsystem_kernel/platform/pthread/c, libobjc, Metal, OpenGL)
#   2  un program de măsură, în 2 legări (chained fixups și opcode-uri clasice, ca driverele PSP): unde ajung importurile
#      pthread_key_create/_delete, ce imagini vin din afara cache-ului, și martorul Metal (redirecționarea R6E/S2, țintă în cache)
#   3  importurile driverelor GL (GeForceGLDriver, libclh): de unde cer pthread_key_create (copii doar pentru citire, în /tmp
#      pe iMac, șterse la final)
#   4  driverul real (gg_glpin_probe unload 5 own, ca în calificare) DOAR dacă legarea ajunge la gardă; altfel ar fi redundant
#      (raportul cmio din 22:10:12 e deja martorul)
# Nimic nu se instalează sau se modifică. Pe MacBook se lucrează doar în ~/Developer/GG-S2-GARDA, șters la final.
# Rezultate: rapoarte/S2-garda-<ora>/.
set -u
G="$HOME/Desktop/Golden"; R="$G/GG-ETAPA2"; S=$(date +%Y%m%d-%H%M%S); OUT="$R/rapoarte/S2-garda-$S"; CP="/tmp/gg-s2gar-%C"
SRC="$R/tests/gg_garda_bind.c"; PROBE="$R/build/gg_glpin_probe"; GLD="/System/Library/Extensions/GeForceGLDriver.bundle/Contents/MacOS"
mkdir -p "$OUT" || { echo "STOP: nu pot crea $OUT"; exit 1; }
W=$(mktemp -d /tmp/gg-s2gar.XXXXXX) || { echo "STOP: mktemp"; exit 1; }
DISC=$(cat <<'SET'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
for f in /usr/lib/libSystem.B.dylib /usr/lib/system/libsystem_kernel.dylib /usr/lib/system/libsystem_platform.dylib \
         /usr/lib/system/libsystem_pthread.dylib /usr/lib/system/libsystem_c.dylib /usr/lib/libobjc.A.dylib \
         /System/Library/Frameworks/Metal.framework/Versions/A/Metal /System/Library/Frameworks/OpenGL.framework/Versions/A/OpenGL \
         /usr/lib/hao/libGGMetalABI.dylib; do
  if [ -e "$f" ]; then echo "  PE DISC  $(ls -lnT "$f" | awk '{print $5" B, "$6" "$7" "$9" "$8}') | sha $(shasum -a 256 "$f" | cut -c1-12) | $f"
  else echo "  absent   $f"; fi
done
echo "  /usr/lib/system/*.dylib pe disc: $(ls /usr/lib/system/ 2>/dev/null | grep -c '\.dylib$'): $(ls /usr/lib/system/ 2>/dev/null | grep '\.dylib$' | head -40 | tr '\n' ' ')"
echo "  volumul lui libsystem_pthread: $(df /usr/lib/system/libsystem_pthread.dylib 2>/dev/null | awk 'NR==2{print $1" montat pe "$NF}')"
echo "  SIP: $(csrutil status 2>/dev/null | head -1)"
SET
)
{
trap 'rm -rf "$W"; ssh -O exit -o ControlPath="$CP" "${TARGET:-gg-nimic}" >/dev/null 2>&1' EXIT
echo "GG_S2_GARDA r1 start $(date '+%F %T')"
echo "=== 0: programul de măsură, compilat pe iMac în 2 legări"
[ "$(shasum -a 256 "$SRC" 2>/dev/null | cut -c1-8)" = c1c4748d ] || { echo "STOP: sursa $SRC lipsește sau diferă (aștept c1c4748d)"; exit 1; }
[ "$(shasum -a 256 "$PROBE" 2>/dev/null | cut -c1-8)" = 574146e0 ] || { echo "STOP: $PROBE lipsește sau diferă (aștept 574146e0)"; exit 1; }
xcrun clang -arch x86_64 -mmacosx-version-min=13.0 -O1 -Wall "$SRC" -o "$W/gg_bw_cf" 2>"$W/c1.log" && codesign -f -s - "$W/gg_bw_cf" >/dev/null 2>&1 \
  || { tail -6 "$W/c1.log"; echo "STOP: programul de măsură (chained) nu se compilează"; exit 1; }
{ xcrun clang -arch x86_64 -mmacosx-version-min=10.13 -O1 -Wall -Wl,-no_fixup_chains "$SRC" -o "$W/gg_bw_op" 2>"$W/c2.log" \
  || xcrun clang -arch x86_64 -mmacosx-version-min=11.0 -O1 -Wall -Wl,-no_fixup_chains "$SRC" -o "$W/gg_bw_op" 2>>"$W/c2.log"; } \
  && codesign -f -s - "$W/gg_bw_op" >/dev/null 2>&1 || { tail -6 "$W/c2.log"; echo "STOP: programul de măsură (clasic) nu se compilează"; exit 1; }
fmt(){ local l; l=$(xcrun otool -l "$1" 2>/dev/null); if printf '%s' "$l" | grep -q LC_DYLD_CHAINED_FIXUPS; then echo "chained fixups"
  elif printf '%s' "$l" | grep -q LC_DYLD_INFO; then echo "opcode-uri clasice (LC_DYLD_INFO)"; else echo "format necunoscut"; fi; }
echo "  gg_bw_cf: $(fmt "$W/gg_bw_cf"); gg_bw_op: $(fmt "$W/gg_bw_op")"
. "$G/GG-RETEA/gg-macbook.sh" || { echo "STOP: lipsește GG-RETEA/gg-macbook.sh"; exit 1; }
gg_mb_gaseste "${1:-}" || { echo "STOP: MacBook-ul nu a fost găsit în rețea"; exit 1; }; TARGET="$GG_MB_TINTA"
ssh -o ControlMaster=yes -o ControlPath="$CP" -o ControlPersist=10m -o ConnectTimeout=30 "${GG_MB_SSHID[@]}" -fN "$TARGET" || { echo "STOP: SSH"; exit 1; }
SS=(ssh -o ControlPath="$CP" "${GG_MB_SSHID[@]}" "$TARGET")
busy=$("${SS[@]}" 'pgrep -f "Developer/GG-[A-Z0-9]+[-/]" | tr "\n" " "; pgrep -x make | tr "\n" " "' 2>/dev/null)
[ -z "${busy// /}" ] || { echo "STOP: pe MacBook rulează altă probă sau o compilare (pid $busy). N-o întrerup; rulează din nou după ce se termină."; ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1; exit 1; }

echo "=== 1: fișierele de pe disc de la căile din cache (pe MacBook)"
perl -e 'alarm 120; exec @ARGV' "${SS[@]}" 'bash -s' <<<"$DISC"

echo "=== 2: unde se leagă pthread_key_create în sistemul instalat (programul de măsură, pe MacBook)"
"${SS[@]}" 'rm -rf "${HOME:?}/Developer/GG-S2-GARDA"; mkdir -p "${HOME:?}/Developer/GG-S2-GARDA"' && \
  tar -C "$W" -cf - gg_bw_cf gg_bw_op | "${SS[@]}" 'tar -C ~/Developer/GG-S2-GARDA -xf -' || { "${SS[@]}" 'rm -rf "${HOME:?}/Developer/GG-S2-GARDA"'; echo "STOP: copierea pe MacBook"; exit 1; }
for v in cf op; do
  perl -e 'alarm 60; exec @ARGV' "${SS[@]}" "cd ~/Developer/GG-S2-GARDA && ./gg_bw_$v gl" > "$OUT/bw-$v.txt" 2>&1; echo "RC $?" >> "$OUT/bw-$v.txt"
done
echo "  --- legarea chained fixups (complet):"
grep -E '^GG_BW|^RC ' "$OUT/bw-cf.txt" | cut -c1-260 | sed 's/^/  /'
echo "  --- legarea clasică (importurile):"
grep -E 'import |^RC ' "$OUT/bw-op.txt" | cut -c1-260 | sed 's/^/  /'
bind(){ local l; l=$(grep -m1 'import pthread_key_create' "$1")
  if [ -z "$l" ]; then echo lipsa
  elif printf '%s' "$l" | grep -q 'libsystem_pthread.dylib | pthread_key_create' && printf '%s' "$l" | grep -q 'AFARA'; then echo disc
  elif printf '%s' "$l" | grep -q 'libsystem_pthread.dylib | pthread_key_create'; then echo cache_original
  elif printf '%s' "$l" | grep -q 'în cache'; then echo garda
  else echo altul; fi; }
B1=$(bind "$OUT/bw-cf.txt"); B2=$(bind "$OUT/bw-op.txt")
MW=$(grep -m1 'martor: dlsym(Metal, MTLCreateSystemDefaultDevice)' "$OUT/bw-cf.txt")
if printf '%s' "$MW" | grep -q 'în cache' && ! printf '%s' "$MW" | grep -q 'Metal.framework'; then MT=redirect; else MT=fara; fi
LSB=$(grep -m1 'GG_BW_LIB /usr/lib/libSystem.B.dylib' "$OUT/bw-cf.txt" | grep -o 'DIN CACHE\|DE PE DISC' | head -1)
echo "  legarea pthread_key_create: chained=$B1, clasic=$B2 | martorul Metal: $MT | libSystem.B: ${LSB:-?}"

echo "=== 3: importurile driverelor GL (copii pentru citire în $W, șterse la final)"
for f in GeForceGLDriver libclh.dylib; do
  "${SS[@]}" "cat '$GLD/$f'" > "$W/$f" 2>/dev/null
  if [ -s "$W/$f" ]; then
    echo "  $f ($(wc -c < "$W/$f" | tr -d ' ') B, $(fmt "$W/$f"), steaguri: $(xcrun otool -hv "$W/$f" 2>/dev/null | tail -1 | awk '{for(i=8;i<=NF;i++) printf $i" "}'))"
    xcrun nm -m "$W/$f" 2>/dev/null | grep -E '_pthread_key_(create|delete)$' | sed 's/^ */    /'
    echo "    dependențe libSystem/pthread: $(xcrun otool -L "$W/$f" 2>/dev/null | grep -E 'libSystem|libsystem_pthread' | awk '{print $1}' | tr '\n' ' ')"
  else echo "  $f: nu s-a putut citi"; fi
done

echo "=== 4: driverul real (doar dacă legarea ajunge la gardă)"
PR=sarit
if [ "$B1" = garda ] && [ "$B2" = garda ]; then
  tar -C "$R/build" -cf - gg_glpin_probe | "${SS[@]}" 'tar -C ~/Developer/GG-S2-GARDA -xf -' || { "${SS[@]}" 'rm -rf "${HOME:?}/Developer/GG-S2-GARDA"'; echo "STOP: copierea probei"; exit 1; }
  perl -e 'alarm 200; exec @ARGV' "${SS[@]}" 'bash -s' > "$OUT/proba.txt" 2>&1 <<'REMOTE'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
M="$HOME/Developer/GG-S2-GARDA"; cd "$M" || exit 0; touch .t0
t(){ perl -e 'my $s=shift; my $p=fork; if(!$p){setpgrp(0,0); exec @ARGV or exit 127} $SIG{ALRM}=sub{kill "KILL",-$p; exit 124}; alarm $s; waitpid $p,0; my $r=$?; exit(($r & 127) ? 128+($r & 127) : $r>>8)' "$@"; }
run(){ local n=$1; shift; t 60 "$@" > "o-$n.txt" 2>&1; local rc=$?
  echo "PROBA $n rc=$rc GUARDED=$(grep -c 'GG_E_GLPIN GUARDED' "o-$n.txt") NEUTRALIZED=$(grep -c 'GG_E_GLPIN NEUTRALIZED' "o-$n.txt") | $(grep -m1 -o 'GeForceGLDriver [A-Z ]* dupa [0-9]* iteratii' "o-$n.txt")"
  grep -m6 'GG_E_GLPIN' "o-$n.txt" | cut -c1-170 | sed 's/^/      /'; }
run inst ./gg_glpin_probe unload 5 own
if grep -q 'GG_E_GLPIN GUARDED' o-inst.txt; then run inst-off env GG_GLPIN_DISABLE=1 ./gg_glpin_probe unload 5 own; fi
sleep 3
for f in $(find "$HOME/Library/Logs/DiagnosticReports" -maxdepth 1 -newer .t0 -name 'gg_glpin_probe*'); do
  echo "  .ips $(basename "$f"): $(grep -o '"symbol":"[^"]*"' "$f" | head -6 | cut -d'"' -f4 | tr '\n' ' ')"; rm -f "$f"; done
REMOTE
  cat "$OUT/proba.txt" | sed 's/^/  /'
  if grep -q 'PROBA inst rc=0 ' "$OUT/proba.txt" && grep -q 'PROBA inst .*GUARDED=[1-9]' "$OUT/proba.txt"; then PR=garda_merge; else PR=cade; fi
else
  echo "  sărit: legarea nu ajunge la gardă; driverul real ar cădea ca în cmio la 22:10:12 (martorul există deja)"
fi

echo "=== verdict"
if [ "$B1" = disc ] && [ "$B2" = disc ]; then
  echo "  CAUZA: pthread_key_create se leagă la libsystem_pthread DE PE DISC (în afara cache-ului), în ambele legări."
  echo "  Trie-ul redirecționat din cache (garda r4) nu e consultat de dyld, deci garda nu poate fi atinsă în niciun proces."
  [ "$MT" = redirect ] && echo "  Martorul: redirecționarea Metal (țintă în cache) funcționează, deci mecanismul trie e bun acolo unde biblioteca vine din cache."
  [ "${LSB:-}" = "DIN CACHE" ] && echo "  libSystem.B vine DIN CACHE: o redirecționare pusă în trie-ul lui libSystem.B (umbrela prin care se leagă driverele) ar fi consultată."
  V="GG_S2_GARDA=CAUZA_DOVEDITA legare=libsystem_pthread_de_pe_disc metal=$MT libSystem=${LSB:-?}"
elif [ "$PR" = garda_merge ]; then V="GG_S2_GARDA=GARDA_MERGE_IN_PROCES_UTILIZATOR (cauza din cmio e alta)"
elif [ "$PR" = cade ]; then V="GG_S2_GARDA=GARDA_ATINSA_DAR_CADE"
else V="GG_S2_GARDA=NEDECIS legare=$B1/$B2 metal=$MT"; fi
echo "$V"
"${SS[@]}" 'rm -rf "${HOME:?}/Developer/GG-S2-GARDA"; [ -e "$HOME/Developer/GG-S2-GARDA" ] && echo "ATENȚIE: a rămas GG-S2-GARDA" || echo "ZERO LEFTOVERS GARDA"'
echo "Raport: $OUT/raport.txt"
echo "GG_S2_GARDA_END $(date '+%F %T')"
} 2>&1 | tee "$OUT/raport.txt"

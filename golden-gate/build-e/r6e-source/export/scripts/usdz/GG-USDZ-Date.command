#!/bin/bash
# GG-USDZ-Date r1 (09.12, GG-ISS-032, decizia lui Alex „Terminăm întâi USDZ”) — DOAR CITIRE + două probe native scurte.
# NIMIC INSTALAT, nimic schimbat pe MacBook în afara ~/Developer/GG-USDZD (șters la final). O singură parolă (MacBook).
# Poate rula în paralel cu GG-S2-Construire (aceea lucrează doar pe iMac).
#   1  recensământul suprafeței C++ a bibliotecii oaspete CoreUSDEdit (cache-ul arm64e, doar citire): ce importă din
#      bibliotecile native, pe clase de risc ABI (RTTI/vtable = moștenire din clase native, type_info, std::string,
#      vector<string>, VtValue/VtDictionary, std::function, shared_ptr) + aceeași listă pentru dependențele ei doar-arm64e
#   2  cum pornește Preview (arhitecturi, cheile Info.plist de arhitectură)
#   3  felia x86_64 a Preview, NATIV (fără HAO), cu cubul USDZ, 45 s: fereastră? cădere?
#   4  QuickLook nativ: miniatura cubului (qlmanage -t), adică stiva USD nativă randează pe acest Mac?
# Linia finală: GG_USDZ_DATE_END. Rezultatele: GG-ETAPA2/usdz/date-<ora>/
set -u
G="$HOME/Desktop/Golden"; U="$G/GG-ETAPA2/usdz"; S=$(date +%Y%m%d-%H%M%S); OUT="$U/date-$S"; mkdir -p "$OUT"
CUB="$G/GG-MBP91-R49/gg-cub.usdz"; WIN="$G/GG-MBP91-R49/gg-win.c"; TOOL="$U/gg_dsc_imports.py"; CP="/tmp/gg-usdz-%C"
{
echo "GG_USDZ_DATE start $(date '+%F %T')"
[ "$(shasum -a 256 "$TOOL" | cut -c1-8)" = b4c7ee9f ] || { echo "STOP: $TOOL lipsește sau are alt sha256"; exit 1; }
for f in "$CUB" "$WIN"; do [ -f "$f" ] || { echo "STOP: lipsește $f"; exit 1; }; done
xcrun clang -arch x86_64 -O1 "$WIN" -framework CoreGraphics -framework CoreFoundation -o "$OUT/gg-win" 2>"$OUT/g.log" && codesign -f -s - "$OUT/gg-win" >/dev/null 2>&1 || { tail -4 "$OUT/g.log"; echo "STOP: gg-win"; exit 1; }
. "$G/GG-RETEA/gg-macbook.sh" || { echo "STOP: lipsește GG-RETEA/gg-macbook.sh"; exit 1; }
gg_mb_gaseste "${1:-}" || { echo "STOP: MacBook-ul nu a fost găsit în rețea"; exit 1; }; TARGET="$GG_MB_TINTA"
SSH=(ssh -o ControlPath="$CP" -o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=40 "${GG_MB_SSHID[@]}" "$TARGET")
SCP=(scp -q -o ControlPath="$CP" "${GG_MB_SSHID[@]}")
ssh -o ControlMaster=yes -o ControlPath="$CP" -o ControlPersist=30m -o ConnectTimeout=30 "${GG_MB_SSHID[@]}" -fN "$TARGET" || { echo "STOP: SSH"; exit 1; }
busy=$("${SSH[@]}" 'pgrep -f "Developer/GG-[A-Z0-9]+[-/]" | tr "\n" " "; pgrep -x make | tr "\n" " "' 2>/dev/null)
[ -z "${busy// /}" ] || { echo "STOP: pe MacBook rulează altă probă (pid $busy). N-o întrerup."; ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1; exit 1; }
"${SSH[@]}" 'rm -rf "${HOME:?}/Developer/GG-USDZD"; mkdir -p "${HOME:?}/Developer/GG-USDZD/keep"' && \
"${SCP[@]}" "$TOOL" "$CUB" "$OUT/gg-win" "$TARGET:Developer/GG-USDZD/" || { echo "STOP: copiere"; exit 1; }
perl -e 'alarm 900; exec @ARGV' "${SSH[@]}" 'bash -s' <<'REMOTE'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
M="$HOME/Developer/GG-USDZD"; KP="$M/keep"; cd "$M" || exit 0; touch .t0
PY=/opt/local/bin/python3.14; PB=/System/Applications/Preview.app/Contents/MacOS/Preview; DR="$HOME/Library/Logs/DiagnosticReports"
t(){ perl -e 'my $s=shift; my $p=fork; if(!$p){setpgrp(0,0); exec @ARGV or exit 127} $SIG{ALRM}=sub{kill "KILL",-$p; exit 124}; alarm $s; waitpid $p,0; my $r=$?; exit(($r & 127) ? 128+($r & 127) : $r>>8)' "$@"; }
echo "=== 1: recensământul CoreUSDEdit (cache-ul arm64e, doar citire)"
C=""; for c in /System/Cryptexes/OS/System/Library/dyld/dyld_shared_cache_arm64e /System/Volumes/Preboot/Cryptexes/OS/System/Library/dyld/dyld_shared_cache_arm64e /System/Library/dyld/dyld_shared_cache_arm64e; do [ -r "$c" ] && { C=$c; break; }; done
if [ -z "$C" ]; then echo "  cache-ul arm64e nu e lizibil în niciuna din cele 3 căi ale HAO"
else
  echo "  cache: $C ($(ls "$C"* 2>/dev/null | wc -l | tr -d ' ') fișiere)"
  t 300 "$PY" -I gg_dsc_imports.py "$C" CoreUSDEdit.framework "$KP/CoreUSDEdit.tsv" < /dev/null > "$KP/CoreUSDEdit.txt" 2>&1; echo "  rc=$?"
  cut -c1-230 "$KP/CoreUSDEdit.txt" | sed 's/^/  /'
  grep '| OASPETE' "$KP/CoreUSDEdit.txt" | awk '{print $2}' | while IFS= read -r d; do
    b=$(basename "$d"); case "$b" in libc++*) continue;; esac
    echo "--- dependență doar-arm64e: $d"
    t 300 "$PY" -I gg_dsc_imports.py "$C" "$d" "$KP/dep-$b.tsv" < /dev/null > "$KP/dep-$b.txt" 2>&1
    grep -v '^   load\|^   weak\|^   upward\|^   lazy\|^   reexport' "$KP/dep-$b.txt" | head -40 | cut -c1-230 | sed 's/^/  /'
  done
fi
echo "=== 2: cum pornește Preview"
echo "  arhitecturi: $(lipo -archs "$PB" 2>&1)"
for k in LSArchitecturePriority LSRequiresNativeExecution LSMinimumSystemVersion CFBundleShortVersionString; do echo "  $k: $(defaults read /System/Applications/Preview.app/Contents/Info "$k" 2>&1 | tr '\n' ' ' | cut -c1-160)"; done
echo "=== 3: Preview x86_64 NATIV (fără HAO) cu cubul, 45 s"
s=$(date +%s); T=$(date '+%F %T'); arch -x86_64 "$PB" "$M/gg-cub.usdz" < /dev/null > "$KP/pv-nativ.out" 2> "$KP/pv-nativ.err" &
pid=$!; e=0; while [ $e -lt 45 ] && kill -0 $pid 2>/dev/null; do sleep 3; e=$(( $(date +%s)-s )); done
viu=0; kill -0 $pid 2>/dev/null && viu=1
win=$("$M/gg-win" < /dev/null 2>/dev/null | grep " pid=$pid " | head -4 | sed 's/^WIN //' | tr '\n' ';')
kill $pid 2>/dev/null; sleep 2; kill -9 $pid 2>/dev/null; wait $pid 2>/dev/null; rc=$?
[ $viu = 1 ] && echo "  pid $pid: în viață la $e s | ferestre: ${win:-niciuna}" || echo "  pid $pid: ieșit cu rc=$rc după $e s | ferestre: ${win:-niciuna}"
grep -v '^[[:space:]]*$' "$KP/pv-nativ.err" | tail -12 | cut -c1-220 | sed 's/^/    stderr: /'
sleep 5; for f in $(find "$DR" -maxdepth 1 -name 'Preview*.ips' -newer .t0 2>/dev/null); do echo "  .ips $(basename "$f"): $(grep -o '"symbol":"[^"]*"' "$f" | head -8 | cut -d'"' -f4 | tr '\n' ' ' | cut -c1-200)"; cp "$f" "$KP/"; done
t 60 log show --start "$T" --style compact --predicate "processID == $pid" < /dev/null 2>/dev/null | grep -i -E 'usd|scenekit|modelio|quicklook|fault|error' | tail -10 | cut -c1-220 | sed 's/^/    jurnal: /'
echo "=== 4: QuickLook nativ, miniatura cubului"
mkdir -p "$M/ql"; t 90 qlmanage -t -s 512 -o "$M/ql" "$M/gg-cub.usdz" < /dev/null > "$KP/ql.txt" 2>&1; echo "  rc=$? | $(tail -2 "$KP/ql.txt" | tr '\n' ' ' | cut -c1-200)"
for f in "$M"/ql/*; do [ -f "$f" ] && { echo "  miniatură: $(basename "$f") $(stat -f %z "$f") B"; cp "$f" "$KP/"; }; done
echo GG_USDZ_REMOTE_END
REMOTE
"${SCP[@]}" -r "$TARGET:Developer/GG-USDZD/keep" "$OUT/" 2>/dev/null && echo "  date pe iMac: $OUT/keep ($(ls "$OUT/keep" | wc -l | tr -d ' ') fișiere)" || echo "  ATENȚIE: datele nu au venit pe iMac"
"${SSH[@]}" 'rm -rf "${HOME:?}/Developer/GG-USDZD"; [ -e "$HOME/Developer/GG-USDZD" ] && echo "ATENȚIE: a rămas GG-USDZD" || echo "ZERO LEFTOVERS"'
ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1
echo "GG_USDZ_DATE_END $(date '+%F %T')"
} 2>&1 | while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done | tee "$OUT/raport.txt"
echo; echo "Raport: $OUT/raport.txt"

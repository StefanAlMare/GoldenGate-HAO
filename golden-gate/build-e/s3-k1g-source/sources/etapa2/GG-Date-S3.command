#!/bin/bash
# GG-Date-S3 r1 (09.12, lista S3 a lui Alex 22:55) — DOAR CITIRE. O singură parolă (MacBook), fără sudo, ~2–3 min.
# Strânge datele pentru ce mai poate intra în construirea unică S3 (cache + libhao), fără nicio probă nouă:
#   1  jurnalul ilizibil: mesajele cadrelor din cache apar „<compose failure [shared UUID]>” (de la R6E încoace), deci nici
#      garda GL, nici Vremea, nici Continuity Camera nu se pot citi în jurnal. Se verifică dacă există fișierul de șiruri al
#      cache-ului montat în /private/var/db/uuidtext/dsc și ce spune logd despre el (logd e pe disc, mesajele lui se citesc).
#   2  GG-ISS-052: rapoartele MTLCompilerService (Vremea) de la pornire și cele mai noi; binarele de pe drum (libMTLRestore din
#      MTLCompilerService.xpc, GeForceAIRPlugin și _real) copiate pe iMac pentru citire statică; versiunile MTLCompiler/GPUCompiler.
#   3  GG-ISS-053: rapoartele WallpaperAgent și findmylocateagent de la pornire (cadrele HAO).
#   4  Continuity Camera: rapoartele familiei Continuity de la pornire; decodarea HEVC/H.264 în VideoToolbox (hardware: da/nu).
# Nimic nu se instalează sau se modifică pe MacBook. Rezultate: rapoarte/Date-S3-<ora>/.
set -u
G="$HOME/Desktop/Golden"; R="$G/GG-ETAPA2"; S=$(date +%Y%m%d-%H%M%S); OUT="$R/rapoarte/Date-S3-$S"; CP="/tmp/gg-dates3-%C"
mkdir -p "$OUT/ips" "$OUT/bin" || { echo "STOP: nu pot crea $OUT"; exit 1; }
REM=$(cat <<'SET'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
b=$(sysctl -n kern.boottime | sed -E 's/^\{ sec = ([0-9]+),.*/\1/'); BA=$(date -r "$b" '+%Y-%m-%d %H:%M:%S')
echo "=== 0: sistemul"
echo "  pornire: $BA | macOS $(sw_vers -productVersion) $(sw_vers -buildVersion) | snapshot: $(diskutil info / 2>/dev/null | awk -F': *' '/Snapshot UUID/{print $2; exit}')"
CU=$(/usr/bin/python3 -I -c 'import ctypes; l=ctypes.CDLL(None); u=(ctypes.c_ubyte*16)(); l._dyld_get_shared_cache_uuid.restype=ctypes.c_bool; print(bytes(u).hex().upper() if l._dyld_get_shared_cache_uuid(u) else "NECUNOSCUT")' 2>/dev/null)
echo "  cache-ul montat (dyld): ${CU:-NECUNOSCUT}"
for c in /System/Volumes/Preboot/Cryptexes/OS/System/Library/dyld/dyld_shared_cache_x86_64h /System/Volumes/Preboot/Cryptexes/OS/System/Library/dyld/dyld_shared_cache_x86_64; do
  [ -e "$c" ] && echo "  $(basename "$c"): $(stat -f '%z B, modificat %Sm' -t '%F %T' "$c")"; done
echo "=== 1: jurnalul ilizibil — fișierele de șiruri ale cache-urilor (uuidtext/dsc)"
D=/private/var/db/uuidtext/dsc
if [ -d "$D" ]; then
  echo "  $D: $(ls "$D" 2>/dev/null | wc -l | tr -d ' ') fișiere (drepturi $(stat -f '%Sp %Su:%Sg' "$D"))"
  ls -lT "$D" 2>/dev/null | awk 'NR>1{printf "    %s %s %s %s  %12s B  %s\n", $6, $7, $8, $9, $5, $10}' | sort -k4,4 -k1,1M -k2,2n -k3,3 | tail -14
  if [ -n "${CU:-}" ] && [ "$CU" != NECUNOSCUT ]; then
    if [ -e "$D/$CU" ]; then echo "  fișierul cache-ului montat: EXISTĂ ($(stat -f '%z B, %Sm' -t '%F %T' "$D/$CU")), antet: $(head -c 16 "$D/$CU" | xxd -p)"
    else echo "  fișierul cache-ului montat $CU: LIPSEȘTE"; fi
  fi
  n=$(ls -t "$D" 2>/dev/null | head -1); [ -n "$n" ] && echo "  cel mai nou: $n, antet $(head -c 16 "$D/$n" | xxd -p)"
else echo "  $D: nu există sau nu se poate citi"; fi
for x in /System/Volumes/Preboot/Cryptexes/OS/private/var/db/uuidtext /System/Cryptexes/OS/private/var/db/uuidtext /System/Volumes/Preboot/Cryptexes/OS/System/Library/Caches; do
  [ -e "$x" ] && echo "  în Cryptex: $x → $(ls "$x" 2>/dev/null | head -5 | tr '\n' ' ')"; done
echo "  logd de la pornire despre șiruri/cache (mesajele logd sunt pe disc, se citesc):"
log show --start "$BA" --style compact --info --debug --predicate 'process == "logd" OR sender == "logd"' 2>/dev/null | grep -i -E 'uuidtext|dsc|shared ?cache|harvest|compose|catalog' | head -14 | cut -c1-230 | sed 's/^/    /'
log show --last 2m --style compact --info 2>/dev/null | grep -v -E '^(Timestamp|Filtering)' > /tmp/gg-ds3-l.$$
echo "  ultimele 2 min, tot sistemul: $(grep -c . /tmp/gg-ds3-l.$$) linii, ilizibile $(grep -c 'compose failure' /tmp/gg-ds3-l.$$)"
rm -f /tmp/gg-ds3-l.$$
echo "=== 2: GG-ISS-052 MTLCompilerService (Vremea)"
X=/System/Library/Frameworks/Metal.framework/Versions/A/XPCServices/MTLCompilerService.xpc/Contents
echo "  $X/MacOS:"; ls -lT "$X/MacOS" | awk 'NR>1{printf "    %s %s:%s %10s  %s %s %s  %s\n", $1, $3, $4, $5, $6, $7, $9, $10}'
for f in "$X/MacOS/libMTLRestore.dylib" /System/Library/Extensions/GeForceAIRPlugin.bundle/Contents/MacOS/GeForceAIRPlugin; do
  [ -e "$f" ] && echo "  $(basename "$f"): $(codesign -dv "$f" 2>&1 | grep -E '^(Identifier|Signature|TeamIdentifier|CDHash)=' | tr '\n' ' ')"; done
echo "  MTLCompiler: $(ls /System/Library/PrivateFrameworks/MTLCompiler.framework/Versions/ | tr '\n' ' ') | GPUCompiler: $(ls /System/Library/PrivateFrameworks/GPUCompiler.framework/Versions/ | tr '\n' ' ')"
for a in /System/Applications/Weather.app /Applications/Weather.app; do [ -d "$a" ] && echo "  Vremea: $a $(lipo -archs "$a/Contents/MacOS/Weather" 2>/dev/null)"; done
SET
)
IPS=$(cat <<'SET'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
b=$(sysctl -n kern.boottime | sed -E 's/^\{ sec = ([0-9]+),.*/\1/'); touch -t "$(date -r "$b" +%Y%m%d%H%M.%S)" /tmp/gg-ds3-boot.$$
U="$HOME/Library/Logs/DiagnosticReports"; L=/Library/Logs/DiagnosticReports
{ for d in "$U" "$L"; do [ -d "$d" ] && find "$d" -maxdepth 1 -name '*.ips' -newer /tmp/gg-ds3-boot.$$ 2>/dev/null | grep -E '/(MTLCompilerService|WallpaperAgent|findmylocateagent|Continuity[A-Za-z]*|ContinuityCapture[A-Za-z]*)-'; done
  ls -t "$U"/MTLCompilerService-*.ips 2>/dev/null | head -2; } | sort -u > /tmp/gg-ds3-list.$$
X=/System/Library/Frameworks/Metal.framework/Versions/A/XPCServices/MTLCompilerService.xpc/Contents/MacOS/libMTLRestore.dylib
A=/System/Library/Extensions/GeForceAIRPlugin.bundle/Contents/MacOS
for f in "$X" "$A/GeForceAIRPlugin" "$A/GeForceAIRPlugin_real.dylib"; do [ -e "$f" ] && echo "$f"; done >> /tmp/gg-ds3-list.$$
tar -cf - -T /tmp/gg-ds3-list.$$ 2>/dev/null
rm -f /tmp/gg-ds3-boot.$$ /tmp/gg-ds3-list.$$
SET
)
VT=$(cat <<'SET'
import ctypes
vt = ctypes.CDLL('/System/Library/Frameworks/VideoToolbox.framework/VideoToolbox')
vt.VTIsHardwareDecodeSupported.restype = ctypes.c_bool; vt.VTIsHardwareDecodeSupported.argtypes = [ctypes.c_uint32]
for n in ('hvc1', 'avc1'):
    print('  VideoToolbox decodare hardware %s: %s' % (n, 'DA' if vt.VTIsHardwareDecodeSupported(int.from_bytes(n.encode(), 'big')) else 'NU'))
SET
)
PYIPS=$(cat <<'SET'
import json, os, sys
d = sys.argv[1]; fs = sorted(f for f in os.listdir(d) if f.endswith('.ips'))
by = {}
for f in fs: by.setdefault(f.split('-20')[0], []).append(f)
print('  rapoarte copiate: %d (%s)' % (len(fs), ', '.join('%s %d' % (k, len(v)) for k, v in sorted(by.items()))))
for k, v in sorted(by.items()):
    for f in (v[:1] + v[-1:] if len(v) > 1 else v):
        t = open(os.path.join(d, f), encoding='utf-8', errors='replace').read().split('\n', 1)
        try: h = json.loads(t[0]); b = json.loads(t[1])
        except Exception as e: print('  %s: ilizibil (%s)' % (f, e)); continue
        e = b.get('exception', {}); imgs = b.get('usedImages', []); ths = b.get('threads') or []; ft = b.get('faultingThread', 0)
        th = ths[ft] if ft < len(ths) else {}
        print('  --- %s | %s pid %s | %s %s | resp %s | coaliție %s' % (f, b.get('procName'), b.get('pid'), e.get('type'), e.get('subtype', ''), b.get('responsibleProc'), b.get('coalitionName')))
        st = th.get('threadState', {})
        print('    rip %s rax %s rdi %s rsi %s rdx %s' % tuple(hex((st.get(r) or {}).get('value', 0)) for r in ('rip', 'rax', 'rdi', 'rsi', 'rdx')))
        for x in (th.get('frames') or [])[:12]:
            im = imgs[x['imageIndex']] if 'imageIndex' in x and x['imageIndex'] < len(imgs) else {}
            print('      %-30s %-60s +%#x' % ((im.get('name') or str(im.get('path', '?'))).split('/')[-1][:30], (x.get('symbol') or '?')[:60], x.get('imageOffset', 0)))
SET
)
{
echo "GG_DATE_S3 start $(date '+%F %T')"
. "$G/GG-RETEA/gg-macbook.sh" || { echo "STOP: lipsește GG-RETEA/gg-macbook.sh"; exit 1; }
gg_mb_gaseste "${1:-}" || { echo "STOP: MacBook-ul nu a fost găsit în rețea"; exit 1; }; TARGET="$GG_MB_TINTA"
ssh -o ControlMaster=yes -o ControlPath="$CP" -o ControlPersist=10m -o ConnectTimeout=30 "${GG_MB_SSHID[@]}" -fN "$TARGET" || { echo "STOP: SSH"; exit 1; }
SS=(ssh -o ControlPath="$CP" "${GG_MB_SSHID[@]}" "$TARGET")
perl -e 'alarm 300; exec @ARGV' "${SS[@]}" 'bash -s' <<<"$REM"
echo "=== 2b, 3, 4: rapoartele de la pornire (MTLCompilerService, WallpaperAgent, findmylocateagent, Continuity) și binarele ISS-052"
"${SS[@]}" 'bash -s' <<<"$IPS" | (cd "$OUT/ips" && tar -xf - 2>/dev/null)
find "$OUT/ips" -name '*.ips' -type f -exec mv {} "$OUT/ips/" \; 2>/dev/null
find "$OUT/ips" \( -name 'libMTLRestore.dylib' -o -name 'GeForceAIRPlugin' -o -name 'GeForceAIRPlugin_real.dylib' \) -type f -exec mv {} "$OUT/bin/" \; 2>/dev/null
/usr/bin/python3 -I -c "$PYIPS" "$OUT/ips" 2>&1 | head -150
echo "  binare copiate pe iMac:"; for f in "$OUT/bin"/*; do [ -f "$f" ] && echo "    $(basename "$f") $(shasum -a 256 "$f" | cut -c1-12) $(lipo -archs "$f" 2>/dev/null) $(stat -f '%z' "$f") B"; done
for f in "$OUT/bin/libMTLRestore.dylib" "$OUT/bin/GeForceAIRPlugin"; do
  [ -f "$f" ] && { otool -L "$f"; nm -m "$f"; otool -tV "$f"; } > "$OUT/bin/$(basename "$f").txt" 2>&1; done
[ -f "$OUT/bin/libMTLRestore.dylib.txt" ] && { echo "  libMTLRestore: importuri și exporturi"; nm -m "$OUT/bin/libMTLRestore.dylib" | grep -v ' non-external ' | cut -c1-160 | sed 's/^/    /' | head -30; }
echo "=== 4b: Continuity Camera — decodarea video pe MacBook"
"${SS[@]}" '/usr/bin/python3 -I -' <<<"$VT" 2>&1 | head -4
ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1
echo "Raport: $OUT/raport.txt"
echo "GG_DATE_S3_END $(date '+%F %T')"
} 2>&1 | tee "$OUT/raport.txt"

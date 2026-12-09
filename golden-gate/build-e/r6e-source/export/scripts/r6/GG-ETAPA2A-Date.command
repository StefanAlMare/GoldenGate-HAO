#!/bin/bash
# GG-ETAPA2A-Date — colectare DOAR CITIRE (09.12.2026, etapa 2a), datele exacte pentru reparațiile etapei 2. Nu repetă nimic deja dovedit.
#  A. GG-ISS-028 (cmio): garda GLPIN r2 se instalează doar din gg_metal_abi_prepare (primul dispozitiv Metal cerut prin adaptor).
#     Întrebarea: în cmio (pid 175 și 1976) s-a instalat garda și înainte sau după încărcarea driverului GL? Destructorul mort din
#     crash e tot GeForceGLDriver+0x27172d (0x22872672d − 0x27172d și 0x221d0772d − 0x27172d sunt aliniate la pagină).
#  B. WallpaperAgent (pid 578, 01:25:46) și findmylocateagent (pid 6877, 02:15:58): cod oaspete HAO citește/scrie la adresa 0 într-un job
#     Swift Concurrency. Jurnalul procesului în ultimul minut + jurnalul de diagnostic HAO al utilizatorului.
#  C. MTLCompilerService (10 căderi 01:37–01:38, toate cerute de Vremea): llvm::parseBitcodeFile din libLLVM 3802 apelat de
#     GeForceAIRPlugin. Versiunea AIR din metallib-urile Vremii, învelișul GeForceAIRPlugin, jurnalul compilatorului.
#  D. USDZ / GG-CORE-CXXSTR-VEC: refuzurile HAO de la pornire (toate procesele), exportul exact AppendUserPluginPaths + primii 192 de
#     octeți de cod (ca să știu dacă primește this), și toate exporturile C++ cu std::string din cache-ul x86_64 (pentru generatorul
#     sistemic al tabelei).
# Pe MacBook se scrie doar în /tmp/gg2a (șters la final). Fără sudo. Aceeași conexiune SSH ca GG-HAO-ARM64-LS-SLICE (fără parolă nouă
# dacă rulează imediat după ea). ~3–5 min.
set -u
G="$HOME/Desktop/Golden"; R="$G/GG-R6C"; TS=$(date +%Y%m%d-%H%M%S)
OUT="$R/rapoarte/Date2A-$TS.txt"; D="$R/rapoarte/Date2A-$TS"; mkdir -p "$D" || exit 1
. "$G/GG-RETEA/gg-macbook.sh" || { echo "STOP: lipsește ~/Desktop/Golden/GG-RETEA/gg-macbook.sh"; exit 1; }; GG_MB_ORA=0
CP="/tmp/gg-lsslice-%C"
gg_mb_gaseste "${1:-}" || { echo "STOP: MacBook-ul nu a fost găsit"; exit 1; }; T=$GG_MB_TINTA
SSH=(ssh -o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=40 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=40m "${GG_MB_SSHID[@]}" "$T")
read -r -d '' REM <<'EOF'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
O=/tmp/gg2a; rm -rf "$O"; mkdir -p "$O" || { echo "STOP: /tmp/gg2a"; exit 1; }
lim(){ perl -e 'alarm shift; exec @ARGV' "$@"; }
LOGS(){ lim 300 log show --style compact --info "$@" 2>/dev/null; }
B=$(sysctl -n kern.boottime | sed -n 's/^{ sec = \([0-9]*\),.*/\1/p'); BS=$(date -r "$B" '+%Y-%m-%d %H:%M:%S')
echo "pornit: $BS · build $(sw_vers -buildVersion) · snapshot $(diskutil info / 2>/dev/null | awk -F': *' '/APFS Snapshot UUID/{print $2; exit}')"

echo "=== A. GG-ISS-028: garda GLPIN de la pornire, pe procese"
LOGS --start "$BS" --predicate 'eventMessage BEGINSWITH "GG_E_GLPIN"' > "$O/A-glpin.txt"
echo "  linii GG_E_GLPIN: $(grep -c GG_E_GLPIN "$O/A-glpin.txt")"
awk '{for(i=1;i<=NF;i++) if($i=="GG_E_GLPIN"){p=$4; sub(/\[.*/,"",p); print p, $(i+1); break}}' "$O/A-glpin.txt" | sort | uniq -c | sort -rn | head -40 | sed 's/^/  /'
for w in "175|2026-12-09 01:20:30|2026-12-09 01:33:33" "1976|2026-12-09 01:33:28|2026-12-09 02:17:34"; do
  IFS='|' read -r pid s e <<< "$w"
  LOGS --start "$s" --end "$e" --predicate "processIdentifier == $pid" > "$O/A-cmio-$pid.txt"
  echo "--- cmio pid $pid ($s → $e): $(wc -l < "$O/A-cmio-$pid.txt") linii; imaginile care au scris în jurnal:"
  awk '{i=$5; if(i ~ /^\(/) print i}' "$O/A-cmio-$pid.txt" | sort | uniq -c | sort -rn | head -25 | sed 's/^/  /'
  echo "  liniile GG_E_ (ordinea în timp):"; grep 'GG_E_' "$O/A-cmio-$pid.txt" | cut -c1-230 | head -40 | sed 's/^/    /'
  echo "  primele linii ale driverelor GL/CL și OpenGL:"; grep -E '\((GeForceGLDriver|AppleIntelHD4000GraphicsGLDriver|libGL|GLEngine|OpenGL|libclh|GeForceCLDriver|libWrapGL)' "$O/A-cmio-$pid.txt" | head -6 | cut -c1-200 | sed 's/^/    /'
done
pgrep -lf registerassistantservice | sed 's/^/  rulează acum: /'

echo "=== B. Căderile oaspetelui HAO în joburi Swift Concurrency"
for w in "578|WallpaperAgent|2026-12-09 01:24:46|2026-12-09 01:25:47" "6877|findmylocateagent|2026-12-09 02:14:58|2026-12-09 02:15:59"; do
  IFS='|' read -r pid n s e <<< "$w"
  LOGS --start "$s" --end "$e" --predicate "processIdentifier == $pid" > "$O/B-$n.txt"
  echo "--- $n pid $pid: $(wc -l < "$O/B-$n.txt") linii în ultimul minut; sursele:"
  awk '{i=$5; if(i ~ /^\(/) print i}' "$O/B-$n.txt" | sort | uniq -c | sort -rn | head -12 | sed 's/^/  /'
  echo "  ultimele 45 de linii lizibile:"; grep -v '<private>$' "$O/B-$n.txt" | tail -45 | cut -c1-230 | sed 's/^/    /'
done
U=$(id -u); ls -la /private/var/log/hao "/private/var/log/hao/user/$U" 2>&1 | sed 's/^/  /' | head -14
for f in "/private/var/log/hao/user/$U/console.log" "/private/var/log/hao/user/$U/console.log.0"; do
  [ -r "$f" ] || continue
  sz=$(stat -f %z "$f"); echo "  $f: $sz octeți"
  [ "$sz" -le 41943040 ] && cp "$f" "$O/B-hao-$(basename "$f")"
  grep -n -E '(^|[^0-9])(578|6877)([^0-9]|$)|WallpaperAgent|findmylocateagent' "$f" | head -12 | cut -c1-230 | sed 's/^/    /'
done

echo "=== C. MTLCompilerService (Vremea) · GeForceAIRPlugin · versiunea AIR"
find "$HOME/Library/Logs/DiagnosticReports" -maxdepth 1 -name 'MTLCompilerService*' -newermt "$BS" 2>/dev/null | sort > "$O/C-ips.txt"
echo "  rapoarte MTLCompilerService de la pornire: $(wc -l < "$O/C-ips.txt")"
while read -r f; do printf '  %s %s\n' "$(basename "$f")" "$(grep -o -m1 '"coalitionName" : "[^"]*"' "$f")"; done < "$O/C-ips.txt" | head -14
P=/System/Library/Extensions/GeForceAIRPlugin.bundle/Contents/MacOS
ls -la "$P" 2>&1 | sed 's/^/  /'
for f in "$P"/*; do [ -f "$f" ] || continue; echo "  $(basename "$f") sha=$(shasum -a 256 "$f" | cut -c1-12) arch=$(lipo -archs "$f" 2>/dev/null)"; otool -L "$f" 2>/dev/null | sed -n '2,9p' | sed 's/^/      /'; done
codesign -dv "$P/GeForceAIRPlugin" 2>&1 | grep -E 'Identifier|TeamIdentifier|flags' | sed 's/^/  /'
strings -a "$P/GeForceAIRPlugin" 2>/dev/null | grep -i -E '_real|GG_|hao|oclp|psp|version' | head -10 | sed 's/^/    str: /'
plutil -p /System/Library/Extensions/GeForceAIRPlugin.bundle/Contents/Info.plist 2>/dev/null | grep -i -E 'version|identifier' | sed 's/^/  /'
W=$(mdfind "kMDItemCFBundleIdentifier == 'com.apple.weather'" 2>/dev/null | head -1); [ -n "$W" ] || W=/System/Applications/Weather.app
echo "  Vremea: $W $(lipo -archs "$W/Contents/MacOS/Weather" 2>/dev/null)"
find "$W" -name '*.metallib' 2>/dev/null | head -6 | while read -r m; do echo "    $m $(stat -f %z "$m")"; xxd -l 96 "$m" | sed 's/^/      /'; done
LOGS --start "2026-12-09 01:37:40" --end "2026-12-09 01:38:10" --predicate 'process == "MTLCompilerService" OR process == "Weather"' > "$O/C-jurnal.txt"
echo "  jurnal 01:37:40–01:38:10: $(wc -l < "$O/C-jurnal.txt") linii; cele despre compilare:"
grep -v '<private>$' "$O/C-jurnal.txt" | grep -i -E 'compil|bitcode|metallib|air|llvm|version|fail|error|GG_E_' | head -40 | cut -c1-230 | sed 's/^/    /'

echo "=== D. USDZ / CXXSTR-VEC: refuzurile HAO de la pornire (toate procesele)"
LOGS --start "$BS" --predicate 'subsystem == "com.hao" AND category == "refusal"' > "$O/D-refuz.txt"
echo "  înregistrări de refuz: $(grep -c . "$O/D-refuz.txt")"
awk '{p=$4; sub(/\[.*/,"",p); $1=$2=$3=$4=""; sub(/^ *\[com\.hao:refusal\] */,""); print p" | "$0}' "$O/D-refuz.txt" | sed 's/  */ /g' | sort | uniq -c | sort -rn | head -50 | cut -c1-260 | sed 's/^/  /'
L=/usr/lib/usd/libusd_ms.dylib
lim 120 dyld_info -exports "$L" > "$O/D-usd-exports.txt" 2>&1
echo "  exporturi libusd_ms: $(wc -l < "$O/D-usd-exports.txt"); AppendUserPluginPaths:"; grep AppendUserPluginPaths "$O/D-usd-exports.txt" | sed 's/^/    /'
lim 90 /opt/local/bin/python3.14 -I - "$O" <<'PY' 2>&1 | sed 's/^/    /'
import ctypes, sys
o = sys.argv[1]
names = [l.split()[-1] for l in open(o + '/D-usd-exports.txt', errors='replace') if 'AppendUserPluginPaths' in l]
lib = ctypes.CDLL('/usr/lib/usd/libusd_ms.dylib', mode=ctypes.RTLD_LOCAL)
for n in names:
    nm = n[1:] if n.startswith('_') else n
    try: a = ctypes.cast(getattr(lib, nm), ctypes.c_void_p).value
    except AttributeError: print('LIPSĂ', n); continue
    print('SYM', n); print('ADDR', hex(a)); print('BYTES', ctypes.string_at(a, 192).hex())
PY
echo "  exporturile C++ cu std::string din tot cache-ul x86_64 (pentru tabela generată):"
lim 420 dyld_info -exports -all_dyld_cache 2>/dev/null | awk '/^[^ \t]/{h=$0; next} /basic_string/{print h"\t"$0}' > "$O/D-cache-string-exports.tsv"
n=$(wc -l < "$O/D-cache-string-exports.tsv" | tr -d ' ')
if [ "$n" -gt 0 ]; then echo "    $n exporturi; în $(cut -f1 "$O/D-cache-string-exports.tsv" | sort -u | wc -l | tr -d ' ') biblioteci"
else echo "    dyld_info -all_dyld_cache n-a dat nimic; le citesc din familia de cache de pe iMac"; fi
gzip -9 "$O/D-cache-string-exports.tsv" 2>/dev/null
echo GG2A_REMOTE_END
EOF
{
echo "GG_ETAPA2A_DATE start $(date '+%F %T') · țintă $T"
"${SSH[@]}" true || { echo "STOP: MacBook-ul nu răspunde prin SSH"; exit 1; }
printf '%s\n' "$REM" | "${SSH[@]}" 'bash -s' 2>&1
"${SSH[@]}" 'test -d /tmp/gg2a && tar czf - -C /tmp gg2a' | tar xzf - -C "$D" 2>/dev/null
"${SSH[@]}" 'rm -rf /tmp/gg2a; test -e /tmp/gg2a && echo "  /tmp/gg2a RĂMAS" || echo "  MacBook: /tmp/gg2a șters"' 2>/dev/null
echo "copiat pe iMac: $(find "$D" -type f | wc -l | tr -d ' ') fișiere în $D"
echo "GG_ETAPA2A_DATE_END $(date '+%F %T')"
} 2>&1 | tee "$OUT"
echo "Raport: $OUT"

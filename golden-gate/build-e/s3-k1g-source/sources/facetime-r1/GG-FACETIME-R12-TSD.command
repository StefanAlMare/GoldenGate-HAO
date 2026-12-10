#!/bin/bash
# GG-FACETIME-R12-TSD — DOAR CITIRE (fără sudo, nimic modificat, nimic rulat în afară de unelte de citire). GG-ISS-028.
# R11 + rapoartele cmio: destructorul TSD mort stă mereu la distanță fixă după driverele Metal (GeForceMTLDriver + 0xED2A272D
# sau + 0xEE7D372D, 7 rapoarte, 2 variante) → imaginea descărcată se încarcă după stiva Metal legacy.
#   pas 1 recensământ: toate rapoartele .ips din ultimele 7 zile care cad în _pthread_tsd_cleanup (orice proces), cu distanța
#         față de GeForceMTLDriver / HD4000 driver; și dacă serviciul cmio mai cade după 03:30 (paznicul oprit)
#   pas 2 GeForceAIRPlugin(.bundle) și _real.dylib: importuri TSD / TLV / atexit, UUID, segmente (unde se încarcă)
#   pas 3 alte imagini pe care stiva Metal legacy le poate încărca și descărca: pluginuri MTLCompiler / GPUCompiler
set -u
G="$HOME/Desktop/Golden"; D="$G/GG-FACETIME-R1/rapoarte"; mkdir -p "$D"; S=$(date +%Y%m%d-%H%M%S)
TARGET="${1:-<user>@<lan-ip>}"; OUT="$D/TSD-R12-$S.txt"
SSHO=(-o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=20)
lim(){ perl -e 'alarm shift; exec @ARGV' "$@"; }
ts(){ while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done; }
{
echo "GG_FACETIME_R12 start $(date '+%F %T') țintă $TARGET"
lim 290 ssh "${SSHO[@]}" "$TARGET" '/bin/bash -s' <<'REMOTE'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
l1(){ perl -e 'alarm shift; exec @ARGV' "$@"; }
echo "=== pas 1: recensământ _pthread_tsd_cleanup (7 zile, toate procesele)"
l1 120 /usr/bin/python3 -I - <<'PY'
import json,glob,os,time
roots=['/Library/Logs/DiagnosticReports',os.path.expanduser('~/Library/Logs/DiagnosticReports')]
files=[f for r in roots for f in glob.glob(r+'/**/*.ips',recursive=True) if time.time()-os.path.getmtime(f)<7*86400]
hits=0;procs={}
for f in sorted(files,key=os.path.getmtime):
    try:
        t=open(f,errors='replace').read()
        if '_pthread_tsd_cleanup' not in t: continue
        b=json.loads(t.partition('\n')[2])
        th=b['threads'][b['faultingThread']]
        names=[x.get('symbol','') for x in th.get('frames',[])[:3]]
        if '_pthread_tsd_cleanup' not in names: continue
        rip=th['threadState']['rip']['value']; ims={i.get('name'):i.get('base') for i in b.get('usedImages',[])}
        g=ims.get('GeForceMTLDriver'); h=ims.get('AppleIntelHD4000GraphicsMTLDriver')
        hits+=1;procs[b.get('procName')]=procs.get(b.get('procName'),0)+1
        print('  %s %-45s rip=%#x GeForce%s HD4000%s'%(b.get('captureTime','')[:19],b.get('procName','?')[:45],rip,
              ('+%#x'%(rip-g)) if g else ':absent',('+%#x'%(rip-h)) if h else ':absent'))
    except Exception as e: pass
print('  total %d rapoarte în %d fișiere .ips; pe proces: %s'%(hits,len(files),procs))
PY
echo "  serviciul cmio acum: $(pgrep -lf registerassistantservice | grep -v pgrep | head -2 | tr '\n' ' ')"
echo "=== pas 2: GeForceAIRPlugin și _real.dylib"
for f in /System/Library/Extensions/GeForceAIRPlugin.bundle/Contents/MacOS/GeForceAIRPlugin /System/Library/Extensions/GeForceAIRPlugin.bundle/Contents/MacOS/GeForceAIRPlugin_real.dylib; do
  echo "  -- $(basename "$f") $(stat -f %z "$f") B $(shasum -a 256 "$f" | cut -c1-16) $(l1 10 dwarfdump --uuid "$f" 2>/dev/null | awk '{print $2,$3}' | tr '\n' ' ')"
  l1 30 nm -m -arch x86_64 "$f" 2>/dev/null | grep -i -E 'pthread_key|tlv|thread_atexit|cxa_atexit|dlclose|dlopen' | head -8 | sed 's/^/     /'
  l1 30 otool -l -arch x86_64 "$f" 2>/dev/null | awk '/cmd LC_SEGMENT_64/{s=1} s&&/segname/{n=$2} s&&/vmaddr/{a=$2} s&&/vmsize/{print "     seg",n,a,$2; s=0}' | head -8
  l1 20 otool -L -arch x86_64 "$f" 2>/dev/null | tail -n +2 | head -12 | sed 's/^/     dep/'
done
echo "=== pas 3: alte pluginuri ale compilatorului Metal legacy"
for d in /System/Library/PrivateFrameworks/MTLCompiler.framework/Versions/3802 /System/Library/PrivateFrameworks/GPUCompiler.framework /System/Library/Extensions/GeForceMTLDriver.bundle/Contents/MacOS /System/Library/Extensions/AppleIntelHD4000GraphicsMTLDriver.bundle/Contents/MacOS; do
  [ -d "$d" ] && find "$d" -maxdepth 4 -type f \( -name '*.dylib' -o -perm -u+x \) 2>/dev/null | while IFS= read -r f; do
    k=$(l1 15 nm -u -arch x86_64 "$f" 2>/dev/null | grep -c -E 'pthread_key_create|_tlv_atexit|cxa_thread_atexit')
    echo "  $(basename "$f") | tsd=$k | $(stat -f %z "$f") B | $f"
  done
done
REMOTE
echo "GG_FACETIME_R12 gata $(date '+%F %T')"
} 2>&1 | ts | tee "$OUT"
echo; echo "Raport: $OUT"

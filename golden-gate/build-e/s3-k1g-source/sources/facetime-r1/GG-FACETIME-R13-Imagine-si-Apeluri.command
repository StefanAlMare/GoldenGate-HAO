#!/bin/bash
# GG-FACETIME-R13 — DOAR CITIRE (fără sudo, nimic modificat). O singură conexiune SSH la MacBook (o parolă). Pe 3E52E2F0 (R3).
# A) GG-ISS-028 (cmio.registerassistantservice): destructorul TSD mort stă la HD4000-__LINKEDIT-end + 0x5D7B572D sau + 0x5ECE672D
#    (9 rapoarte, inclusiv 15:49 și 16:08 pe R3) → imaginea descărcată e mapată imediat după driverul HD4000 și are codul la
#    ~1,5 GB de începutul ei (imagine extrasă din cache, cu segmente răsfirate). Caut în pluginurile GL/Metal/CoreImage/CMIO:
#    aranjamentul segmentelor, importurile TSD și dacă un început de funcție cade exact la una din cele două distanțe.
# B) GG-ISS-034 (apeluri FaceTime cu telefonul): daemonii apelurilor, căderile lor din 48 h, erorile din jurnal (2 h), AWDL, Bluetooth.
set -u
G="$HOME/Desktop/Golden"; D="$G/GG-FACETIME-R1/rapoarte"; mkdir -p "$D"; S=$(date +%Y%m%d-%H%M%S)
TARGET="${1:-<user>@<lan-ip>}"; OUT="$D/R13-$S.txt"
SSHO=(-o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=20)
lim(){ perl -e 'alarm shift; exec @ARGV' "$@"; }
ts(){ while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done; }
{
echo "GG_FACETIME_R13 start $(date '+%F %T') țintă $TARGET"
lim 420 ssh "${SSHO[@]}" "$TARGET" '/bin/bash -s' <<'REMOTE'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
l1(){ perl -e 'alarm shift; exec @ARGV' "$@"; }
echo "=== A1: candidați (drivere GL/Metal, OpenGL, CoreImage, compilatoare GPU, CMIO)"
C=$(mktemp -t gg-r13); trap 'rm -f "$C"' EXIT
for d in /System/Library/Extensions /System/Library/Frameworks/OpenGL.framework /System/Library/Frameworks/CoreImage.framework \
         /System/Library/PrivateFrameworks/GPUCompiler.framework /System/Library/PrivateFrameworks/MTLCompiler.framework \
         /System/Library/Frameworks/CoreMediaIO.framework/Versions/A/Resources /System/Library/Frameworks/CoreVideo.framework; do
  find "$d" -maxdepth 6 -type f \( -path '*Contents/MacOS/*' -o -name '*.dylib' \) 2>/dev/null | grep -v -E '\.kext/'
done | sort -u > "$C"
echo "  $(wc -l < "$C" | tr -d ' ') fișiere"
echo "=== A2: imagini cu segmente răsfirate (span > 256 MB) — pentru fiecare: segmente, TSD, funcții la distanța țintă"
while IFS= read -r f; do
  l1 4 lipo -archs "$f" 2>/dev/null | grep -q x86_64 || continue
  L=$(l1 10 otool -arch x86_64 -l "$f" 2>/dev/null | awk '/cmd LC_SEGMENT_64/{s=1} s&&/segname/{n=$2} s&&/vmaddr/{a=$2} s&&/vmsize/{print n,a,$2; s=0}')
  [ -n "$L" ] || continue
  R=$(printf '%s\n' "$L" | perl -ne 'chomp; my($n,$a,$s)=split; next if $n eq "__PAGEZERO"; $a=hex($a); $s=hex($s); push @x,[$n,$a,$s];
     END{ exit unless @x; my($lo,$hi)=(~0,0); for(@x){ $lo=$_->[1] if $_->[1]<$lo; $hi=$_->[1]+$_->[2] if $_->[1]+$_->[2]>$hi }
       my $span=$hi-$lo; exit if $span < 0x10000000; my ($t)=grep{$_->[0] eq "__TEXT"}@x;
       printf "span=0x%x lo=0x%x text_off=0x%x text_size=0x%x segs=%s", $span,$lo,($t?$t->[1]-$lo:0),($t?$t->[2]:0), join(",",map{sprintf("%s\@+0x%x",$_->[0],$_->[1]-$lo)}@x) }')
  [ -n "$R" ] || continue
  lo=$(printf '%s' "$R" | sed -E 's/.* lo=(0x[0-9a-f]+).*/\1/')
  k=$(l1 10 nm -u -arch x86_64 "$f" 2>/dev/null | grep -c -E '_pthread_key_create|_tlv_atexit|cxa_thread_atexit')
  hit=$(l1 20 dyld_info -arch x86_64 -function_starts "$f" 2>/dev/null | grep -o -i -E '0x[0-9a-f]+' | LO="$lo" TOFF="$(printf '%s' "$R" | sed -E 's/.* text_off=(0x[0-9a-f]+).*/\1/')" perl -ne 'chomp; my $v=hex($_); next unless ($v & 0xfff)==0x72d; my $d=($v>=hex($ENV{LO}))? $v-hex($ENV{LO}) : $v+hex($ENV{TOFF});
     for my $t (0x5D7B572D,0x5ECE672D){ if(abs($d-$t) < 0x4000000){ printf "0x%x(+0x%x) ",$v,$d; last } }' | head -c 300)
  echo "  $(basename "$f") | tsd=$k | $R | potrivire: ${hit:-—} | $f"
done < "$C"
echo "=== A3: componente GG/PSP din serviciul camerei"
for f in /System/Library/Extensions/GeForceMTLDriver.bundle/Contents/MacOS/KeplerHeapCompat.dylib /System/Library/PrivateFrameworks/MTLCompiler.framework/Versions/3802/Libraries/libMTL3802DriverCompat.dylib /System/Library/Frameworks/CoreImage.framework/Versions/A/Frameworks/libWrapGL.dylib; do
  echo "  $(basename "$f") $(stat -f '%z B %Sm' "$f" 2>/dev/null) $(shasum -a 256 "$f" 2>/dev/null | cut -c1-16) id=$(l1 5 otool -D "$f" 2>/dev/null | tail -1) GGstr=$(strings -a "$f" 2>/dev/null | grep -c -E 'GG_|GoldenGate|HAO')"
  l1 5 otool -L "$f" 2>/dev/null | tail -n +2 | head -6 | sed 's/^/     dep/'
done
echo "=== B1: daemonii apelurilor FaceTime / Continuity"
for p in identityservicesd avconferenced callservicesd imagent apsd sharingd rapportd bluetoothd airportd wifid wifip2pd FaceTime telephonyutilities; do
  echo "  $p: $(pgrep -lx "$p" 2>/dev/null | head -2 | tr '\n' ' ')"
done
echo "=== B2: căderile lor în ultimele 48 h"
find /Library/Logs/DiagnosticReports "$HOME/Library/Logs/DiagnosticReports" -maxdepth 2 -mtime -2 -name '*.ips' 2>/dev/null \
  | grep -i -E 'identityservices|avconference|callservices|imagent|apsd|sharingd|rapportd|bluetooth|airport|wifi|FaceTime|telephony|CommCenter|nearbyd' | sed 's#.*/#  #' | head -30
echo "=== B3: jurnal (2 h) — erori ale apelurilor"
l1 90 /usr/bin/log show --last 2h --style compact --predicate 'process IN {"avconferenced","callservicesd","identityservicesd","FaceTime","apsd","rapportd","sharingd"} AND (messageType == error OR messageType == fault)' 2>/dev/null \
  | grep -v '^Timestamp' | cut -c1-230 | awk '{k=$0; sub(/^[^ ]+ [^ ]+ /,"",k); if(!(k in s)){s[k]=1; print}}' | tail -40
echo "=== B4: Wi-Fi AWDL și Bluetooth"
ifconfig awdl0 2>/dev/null | head -4 | sed 's/^/  /'; ifconfig llw0 2>/dev/null | head -2 | sed 's/^/  /'
l1 40 system_profiler SPBluetoothDataType 2>/dev/null | grep -E 'Chipset|Firmware|Transport|State|Discoverable|Address|Supported services|Vendor ID' | head -10 | sed 's/^/  /'
l1 40 system_profiler SPAirPortDataType 2>/dev/null | grep -E 'Card Type|Firmware Version|Supported PHY|AirDrop|Status|Channel' | head -8 | sed 's/^/  /'
REMOTE
echo "GG_FACETIME_R13 gata $(date '+%F %T')"
} 2>&1 | ts | tee "$OUT"
echo; echo "Raport: $OUT"

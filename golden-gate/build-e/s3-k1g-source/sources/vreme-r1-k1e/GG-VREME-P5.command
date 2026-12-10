#!/bin/bash
# GG-VREME-P5 — Vremea, fundalul animat (ColorRamps din VFX) pe E. Test PRIVAT: nimic instalat, nimic modificat în sistem.
# Crash-ul de la 18:17: VFX cere unei texturi Metal metoda cu 5 argumente
#   newTextureViewWithPixelFormat:textureType:levels:slices:swizzle:  →  „unrecognized selector” → SIGABRT.
#   Este exact metoda pe care C o adăuga prin adaptorul „Weather color ramp v1” (5→4 argumente, doar swizzle identitate).
# Testul: un program x86_64 propriu, construit pe iMac (Xcode, ca la K1c), rulat pe MacBook, care face aceeași textură ca Vremea
#   (1DArray RGBA16Float, 256×2) pe FIECARE GPU (GeForce Kepler și Intel HD4000) și arată:
#   clasa texturii și driverul ei · dacă driverul are metoda cu 4 / 5 argumente · native4, native5, bridge5 = PASS/FAIL pe pixeli
#   bridge5 = adaptorul C adăugat clasei driverului DOAR în procesul acestui test (moare odată cu el).
#   pas 0 (≤30 s) verificări · pas 1 (≤90 s, pe iMac) construire · pas 2 (≤60 s, pe MacBook) rulare
#   Notă: crearea texturii pe GeForce poate porni GPU-ul dedicat câteva secunde; revine singur după test.
# Afișare: oră pe linii, test de viață 30 s, puls la ~30 s (doar afișează). ZERO LEFTOVERS pe MacBook și în /tmp pe iMac.
set -u
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
D="$HOME/Desktop/Golden/GG-VREME-R1"; TARGET="${1:-<user>@<lan-ip>}"; mkdir -p "$D"
STAMP=$(date +%Y%m%d-%H%M%S); OUT="$D/Raport-VREME-P5-$STAMP.txt"; EV="$D/Dovezi-VREME-P5-$STAMP.tgz"
CP="/tmp/gg-vp5-%C"
SSH=(ssh -o ConnectTimeout=30 -o ServerAliveInterval=30 -o ServerAliveCountMax=40 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=30m "$TARGET")
L=$(mktemp -d /tmp/gg-vp5.XXXXXX); trap 'rm -rf "$L"' EXIT
cat > "$L/ramp.m" <<'RAMPEND'
// GG-VREME-P5: ColorRamps (VFX) pe E — reproduce selectorul lipsă și verifică adaptorul 5→4 argumente, privat, în acest proces.
#import <Foundation/Foundation.h>
#import <Metal/Metal.h>
#import <objc/runtime.h>
#import <objc/message.h>
#include <dlfcn.h>
#include <mach-o/dyld.h>
#include <mach-o/loader.h>
#include <string.h>

static void uuidOf(const char *needle) {
  for (uint32_t i = 0; i < _dyld_image_count(); i++) {
    const char *n = _dyld_get_image_name(i); if (!n || !strstr(n, needle)) continue;
    const struct mach_header_64 *h = (const struct mach_header_64 *)_dyld_get_image_header(i);
    const uint8_t *c = (const uint8_t *)(h + 1);
    for (uint32_t k = 0; k < h->ncmds; k++) { const struct load_command *lc = (const void *)c;
      if (lc->cmd == LC_UUID) { const uint8_t *u = ((const struct uuid_command *)lc)->uuid;
        printf("RAMP UUID %s %02x%02x%02x%02x\n", strrchr(n,'/')+1, u[0],u[1],u[2],u[3]); }
      c += lc->cmdsize; }
  }
}
// Adaptorul din C (metalold-selectors, Weather color ramp v1), redus: doar cazul ColorRamps, altfel nil.
// Metoda e din familia „new”: întoarce +1, ca la metoda reală (altfel Vremea ar elibera vederea de două ori).
typedef id (*New5)(id,SEL,MTLPixelFormat,MTLTextureType,NSRange,NSRange,MTLTextureSwizzleChannels) __attribute__((ns_returns_retained));
static id bridge5(id self, SEL _cmd, MTLPixelFormat f, MTLTextureType t, NSRange l, NSRange s, MTLTextureSwizzleChannels c) __attribute__((ns_returns_retained));
static id bridge5(id self, SEL _cmd, MTLPixelFormat f, MTLTextureType t, NSRange l, NSRange s, MTLTextureSwizzleChannels c) {
  BOOL ident = c.red == MTLTextureSwizzleRed && c.green == MTLTextureSwizzleGreen && c.blue == MTLTextureSwizzleBlue && c.alpha == MTLTextureSwizzleAlpha;
  id<MTLTexture> src = self;
  if (!(ident && f == MTLPixelFormatRGBA16Float && t == MTLTextureType1D && l.location == 0 && l.length == 1 && s.length == 1 &&
        src.textureType == MTLTextureType1DArray && src.pixelFormat == f && s.location < src.arrayLength)) return nil;
  return [src newTextureViewWithPixelFormat:f textureType:t levels:l slices:s];
}
static int check(id<MTLDevice> d, id<MTLTexture> view, const uint16_t *want) {
  if (!view) return -1;
  id<MTLBuffer> b = [d newBufferWithLength:256*8 options:MTLResourceStorageModeShared];
  id<MTLCommandQueue> q = [d newCommandQueue]; id<MTLCommandBuffer> cb = [q commandBuffer];
  id<MTLBlitCommandEncoder> e = [cb blitCommandEncoder];
  [e copyFromTexture:view sourceSlice:0 sourceLevel:0 sourceOrigin:MTLOriginMake(0,0,0) sourceSize:MTLSizeMake(256,1,1) toBuffer:b destinationOffset:0 destinationBytesPerRow:256*8 destinationBytesPerImage:0];
  [e endEncoding]; [cb commit]; [cb waitUntilCompleted];
  if (cb.error) { printf("RAMP     eroare GPU: %s\n", cb.error.localizedDescription.UTF8String); return -2; }
  const uint16_t *g = b.contents; int ok = 0; for (int i = 0; i < 256*4; i++) ok += g[i] == want[i]; return ok;
}
int main(void) { @autoreleasepool {
  SEL s4 = @selector(newTextureViewWithPixelFormat:textureType:levels:slices:);
  SEL s5 = @selector(newTextureViewWithPixelFormat:textureType:levels:slices:swizzle:);
  NSArray<id<MTLDevice>> *all = MTLCopyAllDevices(); printf("RAMP dispozitive Metal: %lu\n", (unsigned long)all.count);
  int fails = 0;
  for (id<MTLDevice> d in all) {
    MTLTextureDescriptor *td = [MTLTextureDescriptor new];
    td.textureType = MTLTextureType1DArray; td.pixelFormat = MTLPixelFormatRGBA16Float; td.width = 256; td.arrayLength = 2;
    td.storageMode = MTLStorageModeManaged; td.usage = MTLTextureUsageShaderRead | MTLTextureUsagePixelFormatView;
    id<MTLTexture> tex = [d newTextureWithDescriptor:td];
    if (!tex) { printf("RAMP %s: textura 1DArray RGBA16Float refuzată\n", d.name.UTF8String); fails++; continue; }
    Class k = object_getClass(tex); Dl_info di = {0}; dladdr((__bridge void *)k, &di);
    static uint16_t px[2][256*4];
    for (int sl = 0; sl < 2; sl++) { for (int i = 0; i < 256*4; i++) px[sl][i] = (uint16_t)(0x3C00 + sl*0x400 + (i & 0x3FF));
      [tex replaceRegion:MTLRegionMake1D(0,256) mipmapLevel:0 slice:sl withBytes:px[sl] bytesPerRow:256*8 bytesPerImage:0]; }
    BOOL r4 = [tex respondsToSelector:s4], r5 = [tex respondsToSelector:s5];
    printf("RAMP %s: clasa %s (%s); 4 argumente: %s; 5 argumente: %s\n", d.name.UTF8String, class_getName(k),
           di.dli_fname ? strrchr(di.dli_fname,'/')+1 : "?", r4 ? "da" : "NU", r5 ? "da" : "NU (aici cade Vremea)");
    NSRange L = NSMakeRange(0,1), S = NSMakeRange(1,1);
    int n4 = r4 ? check(d, [tex newTextureViewWithPixelFormat:MTLPixelFormatRGBA16Float textureType:MTLTextureType1D levels:L slices:S], px[1]) : -3;
    printf("RAMP   native4 (felia 1): %s (%d/1024 valori)\n", n4 == 1024 ? "PASS" : "FAIL", n4);
    int n5 = -3;
    if (r5) {
      id v = ((New5)objc_msgSend)(tex, s5, MTLPixelFormatRGBA16Float, MTLTextureType1D, L, S, MTLTextureSwizzleChannelsDefault);
      n5 = check(d, v, px[1]); printf("RAMP   native5 (metoda driverului): %s (%d/1024)%s\n", n5 == 1024 ? "PASS" : "FAIL", n5, v ? "" : " — a întors nil");
    }
    int b5 = -3;
    if (!r5) {   // ca în C: metoda se adaugă clasei driverului, DOAR în procesul acestui test
      class_addMethod(k, s5, (IMP)bridge5, "@72@0:8Q16Q24{_NSRange=QQ}32{_NSRange=QQ}48{?=CCCC}64");
      id v = ((New5)objc_msgSend)(tex, s5, MTLPixelFormatRGBA16Float, MTLTextureType1D, L, S, MTLTextureSwizzleChannelsDefault);
      b5 = check(d, v, px[1]); printf("RAMP   bridge5 (metodă adăugată, adaptor 5→4 ca în C): %s (%d/1024)\n", b5 == 1024 ? "PASS" : "FAIL", b5);
    } else if (n5 != 1024) {   // driverul are metoda dar refuză ColorRamps (Intel în C): rezerva adaptorului
      b5 = check(d, bridge5(tex, s5, MTLPixelFormatRGBA16Float, MTLTextureType1D, L, S, MTLTextureSwizzleChannelsDefault), px[1]);
      printf("RAMP   bridge5 (rezervă după metoda driverului): %s (%d/1024)\n", b5 == 1024 ? "PASS" : "FAIL", b5);
    }
    if (n4 != 1024 || (n5 != 1024 && b5 != 1024)) fails++;
  }
  uuidOf("GeForceMTLDriver.bundle"); uuidOf("AppleIntelHD4000GraphicsMTLDriver.bundle");
  printf("RAMP REZULTAT %s\n", fails ? "FAIL" : "PASS");
  return fails ? 1 : 0;
}}
RAMPEND
read -r -d '' REMOTE <<'EOF'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
W="$HOME/Developer/GG-VREME-P5"
echo "VIATA_VP5 $(date '+%F %T') pid $$"
cd "$W" || { echo "STOP: nu pot intra în $W"; echo GG_VP5_REMOTE_END; exit 1; }
exec > >(while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done) 2>&1
t(){ perl -e 'my $s=shift; my $p=fork; if(!$p){setpgrp(0,0); exec @ARGV or exit 127} $SIG{ALRM}=sub{kill "KILL",-$p; exit 124}; alarm $s; waitpid $p,0; my $r=$?; exit(($r & 127) ? 128+($r & 127) : $r>>8)' "$@"; }
sig(){ case $1 in 124) echo "TIMEOUT";; 13[0-9]|14[0-9]) echo "semnal $(( $1-128 ))";; *) echo "rc=$1";; esac; }
fin(){ mkdir -p dovezi; cp -f ramp.out ramp.err dovezi/ 2>/dev/null; t 60 tar czf /tmp/gg-vreme-p5-dovezi.tgz -C "$W" dovezi 2>/dev/null && echo "dovezi: $(du -k /tmp/gg-vreme-p5-dovezi.tgz | cut -f1) KB"
  cd "$HOME"; rm -rf "$W"; echo GG_VP5_REMOTE_END; exit 0; }
echo "=== pas 2: rulare pe MacBook (≤60 s)"
echo "sistem: $(sw_vers -productVersion) ($(sw_vers -buildVersion)); libhao $(shasum -a 256 /usr/lib/hao/libhao.dylib 2>/dev/null | cut -c1-8)"
[ -x ramp ] || { echo "STOP: lipsește programul de test"; fin; }
s=$(date +%s); t 60 ./ramp > ramp.out 2> ramp.err; r=$?
echo "programul: $(sig $r) în $(( $(date +%s)-s )) s"
grep '^RAMP' ramp.out | sed 's/^RAMP /  /' | cut -c1-220
grep -a -i -E 'unrecognized|exception|abort' ramp.err | head -3 | cut -c1-200 | sed 's/^/  stderr: /'
if grep -q 'RAMP REZULTAT PASS' ramp.out; then
  echo "REZULTAT P5: PASS — adaptorul din C dă pixelii corecți pe E; portarea lui în stratul Metal HAO este validă"
else
  echo "REZULTAT P5: FAIL — vezi liniile de mai sus (care GPU, care variantă)"
fi
fin
EOF
{
echo "GG_VREME_P5 start $(date '+%F %T')"
echo "=== pas 0: verificări (≤30 s)"
echo "[$(date +%T)] verific MacBook-ul prin SSH"
busy=$("${SSH[@]}" 'pgrep -f "Developer/GG-(R3[0-9]b?|R4[0-9]b?|VREME-P[0-9])/" | tr "\n" " "' 2>/dev/null) || { echo "STOP: MacBook-ul nu răspunde prin SSH"; exit 1; }
[ -z "${busy// /}" ] || { echo "STOP: pe MacBook rulează deja o probă (pid $busy); las-o să termine"; exit 1; }
xcode-select -p >/dev/null 2>&1 || { echo "STOP: pe iMac nu e selectat Xcode/CLT (nu instalez nimic)"; exit 1; }
cc=$(xcrun --find clang 2>/dev/null); sdk=/Applications/Xcode.app/Contents/Developer/Platforms/MacOSX.platform/Developer/SDKs/MacOSX26.5.sdk
[ -d "$sdk" ] || sdk=$(xcrun --sdk macosx --show-sdk-path 2>/dev/null)
[ -x "$cc" ] && [ -d "$sdk" ] || { echo "STOP: lipsește clang sau SDK-ul pe iMac"; exit 1; }
echo "[$(date +%T)] iMac: $("$cc" --version | head -1); sdk $(basename "$sdk")"
echo "=== pas 1: construire pe iMac (≤90 s)"
perl -e 'alarm 90; exec @ARGV' "$cc" -arch x86_64 -isysroot "$sdk" -mmacosx-version-min=15.0 -O1 -fobjc-arc -Wall -Wno-deprecated-declarations \
  "$L/ramp.m" -framework Foundation -framework Metal -o "$L/ramp" > "$L/cc.log" 2>&1 || { echo "STOP: compilarea a eșuat:"; tail -15 "$L/cc.log" | cut -c1-200; exit 1; }
grep -c warning "$L/cc.log" | sed 's/^/[compilare] avertismente: /'
codesign --force --sign - "$L/ramp" >/dev/null 2>&1 && codesign --verify --strict "$L/ramp" >/dev/null 2>&1 || { echo "STOP: semnătura ad-hoc a eșuat"; exit 1; }
echo "[$(date +%T)] construit: ramp x86_64 $(shasum -a 256 "$L/ramp" | cut -c1-8)"
"${SSH[@]}" 'rm -rf "$HOME/Developer/GG-VREME-P5" /tmp/gg-vreme-p5.txt /tmp/gg-vreme-p5-dovezi.tgz; mkdir -p "$HOME/Developer/GG-VREME-P5"' 2>&1
scp -q -o ControlPath="$CP" "$L/ramp" "$TARGET:Developer/GG-VREME-P5/ramp" || { echo "STOP: copierea a eșuat"; "${SSH[@]}" 'rm -rf "$HOME/Developer/GG-VREME-P5"'; exit 1; }
st=$(printf '%s' "$REMOTE" | "${SSH[@]}" 'cat > "$HOME/Developer/GG-VREME-P5/p5.sh"; nohup bash "$HOME/Developer/GG-VREME-P5/p5.sh" > /tmp/gg-vreme-p5.txt 2>&1 & echo "@@PID $!"' 2>&1)
RP=$(printf '%s\n' "$st" | sed -n 's/^@@PID \([0-9][0-9]*\)$/\1/p' | tail -1)
[ -n "$RP" ] || { echo "STOP: pornirea pe MacBook a eșuat: $st"; exit 1; }
echo "[$(date +%T)] pornit pe MacBook (pid $RP); aștept prima linie (maximum 30 s)"
ok=0; for i in 1 2 3 4 5 6; do sleep 5; "${SSH[@]}" 'grep -q "^VIATA_VP5" /tmp/gg-vreme-p5.txt 2>/dev/null' && { ok=1; break; }; done
if [ $ok = 0 ]; then
  echo "STOP: testul de viață a eșuat (fără prima linie în 30 s). Stare:"
  "${SSH[@]}" "ps -o pid,etime,stat,command -p $RP 2>&1 | cut -c1-200; head -c 600 /tmp/gg-vreme-p5.txt; kill -9 $RP 2>/dev/null; rm -rf \$HOME/Developer/GG-VREME-P5 /tmp/gg-vreme-p5.txt" 2>&1 | sed 's/^/    /'
  ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1; echo "GG_VREME_P5_END (eșuat la testul de viață)"; exit 1
fi
echo "[$(date +%T)] test de viață trecut"
n=0; fin=0; t0=$(date +%s); last=$t0; lp=$t0; fail=0; pas="(început)"
PULS='ps -axo pid=,ppid=,etime=,pcpu=,comm= | awk -v r='"$RP"' '"'"'{pp[$1]=$2; l[$1]=$0} END{for(p in pp){q=p; n=0; while(q!="" && q!=r && n<50){q=pp[q]; n++} if(q==r && p!=r) print l[p]}}'"'"' | awk '"'"'$5 !~ /(bash|sh|sleep|perl|ps|awk|date|sed|grep|tr|cut|wc|cat|tee)$/ {c=$5; sub(/.*\//,"",c); printf "%s %s %s%%; ", c, $3, $4}'"'"'; echo; uptime | sed "s/.*load averages*: *//"'
for i in $(seq 1 30); do
  sleep 5
  chunk=$("${SSH[@]}" "f=/tmp/gg-vreme-p5.txt; c=\$(wc -l < \$f 2>/dev/null | tr -d ' '); c=\${c:-0}; [ \$c -gt $n ] && sed -n \"$((n+1)),\${c}p\" \$f; echo \"@@C \$c\"; kill -0 $RP 2>/dev/null && echo '@@VIU 1' || echo '@@VIU 0'" 2>/dev/null) || { fail=$((fail+1)); [ $fail -ge 6 ] && echo "[$(date +%T)] ATENȚIE: SSH nu răspunde de $((fail*5)) s"; continue; }
  fail=0
  c=$(printf '%s\n' "$chunk" | sed -n 's/^@@C \([0-9][0-9]*\)$/\1/p' | tail -1); [ -n "$c" ] || continue
  new=$(printf '%s\n' "$chunk" | grep -v '^@@' | grep -v '^$'); [ -n "$new" ] && { printf '%s\n' "$new"; pas=$(printf '%s\n' "$new" | tail -1 | sed 's/^\[[0-9:]*\] *//' | cut -c1-90); }
  [ "$c" -gt "$n" ] && { n=$c; last=$(date +%s); lp=$last; }
  printf '%s\n' "$chunk" | grep -q GG_VP5_REMOTE_END && { fin=1; break; }
  if printf '%s\n' "$chunk" | grep -q '^@@VIU 0'; then
    sleep 2; rest=$("${SSH[@]}" "sed -n '$((n+1)),\$p' /tmp/gg-vreme-p5.txt" 2>/dev/null); [ -n "$rest" ] && printf '%s\n' "$rest"
    printf '%s\n' "$rest" | grep -q GG_VP5_REMOTE_END && { fin=1; break; }
    echo "[$(date +%T)] STOP: procesul de pe MacBook (pid $RP) nu mai există și n-a ajuns la final"; break
  fi
  now=$(date +%s)
  if [ $((now-last)) -ge 30 ] && [ $((now-lp)) -ge 30 ]; then lp=$now
    pl=$("${SSH[@]}" "$PULS" 2>/dev/null); act=$(printf '%s\n' "$pl" | sed -n 1p); ld=$(printf '%s\n' "$pl" | sed -n 2p)
    echo "[$(date +%T)] (puls) $(( (now-last)/60 ))m$(( (now-last)%60 ))s fără linii noi, total $(( (now-t0)/60 )) min | pas: $pas | activ: ${act:-nimic în afară de script} | load: ${ld:-?}"
  fi
done
[ $fin = 1 ] || echo "ATENȚIE: proba n-a terminat normal; ieșirea rămâne pe MacBook în /tmp/gg-vreme-p5.txt"
scp -q -o ControlPath="$CP" "$TARGET:/tmp/gg-vreme-p5-dovezi.tgz" "$EV" 2>/dev/null && echo "[$(date +%T)] dovezi copiate: $EV" || echo "[$(date +%T)] dovezi: nimic de copiat"
[ $fin = 1 ] && "${SSH[@]}" 'rm -f /tmp/gg-vreme-p5.txt /tmp/gg-vreme-p5-dovezi.tgz; ls -d "$HOME/Developer/GG-VREME-P5" /tmp/gg-vreme-p5* 2>/dev/null || echo "curățare MacBook: ZERO LEFTOVERS"' 2>&1
ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1
echo "GG_VREME_P5_END $(date '+%F %T')"
} 2>&1 | tee "$OUT"
echo; echo "Raport: $OUT"; echo "Spune-mi „Gata”."

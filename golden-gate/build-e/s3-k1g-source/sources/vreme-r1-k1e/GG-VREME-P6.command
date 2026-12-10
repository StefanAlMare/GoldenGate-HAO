#!/bin/bash
# GG-VREME-P6 — Vremea, fundalul (ColorRamps), pasul 2. Test PRIVAT: nimic instalat, nimic modificat în sistem.
# P5 (21:29): GeForce NVMTLTexture n-are metoda cu 5 argumente; adaptorul din C dă 1024/1024 pixeli corecți → crash-ul de la 18:17 se repară.
#   Intel MTLIGAccelTexture are metoda, dar întoarce nil, iar vederea cu 4 argumente a dat 0/1024. P5 a încărcat textura cu bytesPerImage 0,
#   deci nu se știe dacă e de vină vederea Intel sau încărcarea. P6 desparte cele două:
#   pe fiecare GPU, 3 variante (Managed/bpi 0 ca în P5, Managed/bpi 2048, Shared/bpi 2048): sursa citită direct · vedere 1D · vedere 1DArray ·
#   native5 · adaptorul. Plus UUID-ul executabilului Vremea (poarta K1d) și hash-urile HAO instalate (baza de rollback).
#   pas 0 (≤30 s) verificări · pas 1 (≤90 s, pe iMac) construire · pas 2 (≤60 s, pe MacBook) rulare
# Afișare: oră pe linii, test de viață 30 s, puls la ~30 s (doar afișează). ZERO LEFTOVERS pe MacBook și în /tmp pe iMac.
set -u
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
D="$HOME/Desktop/Golden/GG-VREME-R1"; TARGET="${1:-<user>@<lan-ip>}"; mkdir -p "$D"
STAMP=$(date +%Y%m%d-%H%M%S); OUT="$D/Raport-VREME-P6-$STAMP.txt"; EV="$D/Dovezi-VREME-P6-$STAMP.tgz"
CP="/tmp/gg-vp6-%C"
SSH=(ssh -o ConnectTimeout=30 -o ServerAliveInterval=30 -o ServerAliveCountMax=40 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=30m "$TARGET")
L=$(mktemp -d /tmp/gg-vp6.XXXXXX); trap 'rm -rf "$L"' EXIT
cat > "$L/ramp.m" <<'RAMPEND'
// GG-VREME-P6: ColorRamps pe E, pasul 2 — de ce Intel dă 0/1024 în P5 (încărcare sau vedere?) + identitatea Vremii pentru K1d.
#import <Foundation/Foundation.h>
#import <Metal/Metal.h>
#import <objc/runtime.h>
#import <objc/message.h>
#include <mach-o/loader.h>
#include <mach-o/fat.h>
#include <libkern/OSByteOrder.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

typedef id (*New5)(id,SEL,MTLPixelFormat,MTLTextureType,NSRange,NSRange,MTLTextureSwizzleChannels) __attribute__((ns_returns_retained));
static id bridge5(id self, SEL _cmd, MTLPixelFormat f, MTLTextureType t, NSRange l, NSRange s, MTLTextureSwizzleChannels c) __attribute__((ns_returns_retained));
static id bridge5(id self, SEL _cmd, MTLPixelFormat f, MTLTextureType t, NSRange l, NSRange s, MTLTextureSwizzleChannels c) {
  BOOL ident = c.red == MTLTextureSwizzleRed && c.green == MTLTextureSwizzleGreen && c.blue == MTLTextureSwizzleBlue && c.alpha == MTLTextureSwizzleAlpha;
  id<MTLTexture> src = self;
  if (!(ident && f == MTLPixelFormatRGBA16Float && t == MTLTextureType1D && l.location == 0 && l.length == 1 && s.length == 1 &&
        src.textureType == MTLTextureType1DArray && src.pixelFormat == f && s.location < src.arrayLength)) return nil;
  return [src newTextureViewWithPixelFormat:f textureType:t levels:l slices:s];
}
// citește felia `slice` (256 px) prin blit într-un buffer partajat; întoarce câte valori din 1024 sunt corecte (-1 nil, -2 eroare GPU)
static int check(id<MTLDevice> d, id<MTLTexture> t, NSUInteger slice, const uint16_t *want, uint16_t *first) {
  if (!t) return -1;
  id<MTLBuffer> b = [d newBufferWithLength:256*8 options:MTLResourceStorageModeShared]; memset(b.contents, 0xEE, 256*8);
  id<MTLCommandBuffer> cb = [[d newCommandQueue] commandBuffer]; id<MTLBlitCommandEncoder> e = [cb blitCommandEncoder];
  [e copyFromTexture:t sourceSlice:slice sourceLevel:0 sourceOrigin:MTLOriginMake(0,0,0) sourceSize:MTLSizeMake(256,1,1) toBuffer:b destinationOffset:0 destinationBytesPerRow:256*8 destinationBytesPerImage:256*8];
  [e endEncoding]; [cb commit]; [cb waitUntilCompleted];
  if (cb.error) { printf("RAMP       eroare GPU: %s\n", cb.error.localizedDescription.UTF8String); return -2; }
  const uint16_t *g = b.contents; if (first) *first = g[0]; int ok = 0; for (int i = 0; i < 1024; i++) ok += g[i] == want[i]; return ok;
}
static const char *v(int n) { return n == 1024 ? "PASS" : "FAIL"; }
static void weatherUUID(const char *path) {
  FILE *f = fopen(path, "rb"); if (!f) { printf("RAMP Weather: nu pot citi %s\n", path); return; }
  static uint8_t hd[4096], buf[65536]; size_t n = fread(hd, 1, sizeof hd, f);
  uint32_t off[8], cnt = 0;
  if (n >= 8 && OSReadBigInt32(hd, 0) == FAT_MAGIC) { uint32_t k = OSReadBigInt32(hd, 4);
    for (uint32_t i = 0; i < k && i < 8 && 8 + (i+1)*sizeof(struct fat_arch) <= n; i++) {
      const struct fat_arch *a = (const void *)(hd + 8 + i*sizeof(struct fat_arch)); off[cnt++] = OSSwapBigToHostInt32(a->offset); } }
  else { off[0] = 0; cnt = 1; }
  for (uint32_t i = 0; i < cnt; i++) {
    if (fseek(f, (long)off[i], SEEK_SET) != 0) continue; size_t m = fread(buf, 1, sizeof buf, f);
    const struct mach_header_64 *h = (const void *)buf; if (m < sizeof *h || h->magic != MH_MAGIC_64) continue;
    const uint8_t *c = (const uint8_t *)(h + 1);
    for (uint32_t k = 0; k < h->ncmds && c + sizeof(struct load_command) <= buf + m; k++) { const struct load_command *lc = (const void *)c;
      if (lc->cmd == LC_UUID) { const uint8_t *u = ((const struct uuid_command *)lc)->uuid;
        printf("RAMP UUID Weather %s %02x%02x%02x%02x\n", h->cputype == CPU_TYPE_ARM64 ? "arm64" : h->cputype == CPU_TYPE_X86_64 ? "x86_64" : "alta", u[0],u[1],u[2],u[3]); }
      if (!lc->cmdsize) break; c += lc->cmdsize; }
  }
  fclose(f);
}
int main(void) { @autoreleasepool {
  SEL s5 = @selector(newTextureViewWithPixelFormat:textureType:levels:slices:swizzle:);
  NSArray<id<MTLDevice>> *all = MTLCopyAllDevices(); int gfail = 0, ifail = 0;
  static uint16_t px[2][1024];
  for (int sl = 0; sl < 2; sl++) for (int i = 0; i < 1024; i++) px[sl][i] = (uint16_t)(0x3C00 + sl*0x400 + (i & 0x3FF));
  for (id<MTLDevice> d in all) {
    BOOL intel = [d.name rangeOfString:@"Intel"].location != NSNotFound;
    printf("RAMP %s (%s):\n", d.name.UTF8String, intel ? "Intel" : "GeForce");
    // A/B = încărcare cu pasul de imagine 0 (ca în P5) sau 2048; M/S = stocare Managed sau Shared
    const struct { NSUInteger bpi; MTLStorageMode m; const char *nume; } V[3] = {
      {0, MTLStorageModeManaged, "Managed, bytesPerImage 0"}, {256*8, MTLStorageModeManaged, "Managed, bytesPerImage 2048"},
      {256*8, MTLStorageModeShared, "Shared, bytesPerImage 2048"} };
    for (int vi = 0; vi < 3; vi++) {
      MTLTextureDescriptor *td = [MTLTextureDescriptor new];
      td.textureType = MTLTextureType1DArray; td.pixelFormat = MTLPixelFormatRGBA16Float; td.width = 256; td.arrayLength = 2;
      td.storageMode = V[vi].m; td.usage = MTLTextureUsageShaderRead | MTLTextureUsagePixelFormatView;
      id<MTLTexture> tex = [d newTextureWithDescriptor:td];
      if (!tex) { printf("RAMP   [%s] textura refuzată\n", V[vi].nume); continue; }
      for (int sl = 0; sl < 2; sl++) [tex replaceRegion:MTLRegionMake1D(0,256) mipmapLevel:0 slice:sl withBytes:px[sl] bytesPerRow:256*8 bytesPerImage:V[vi].bpi];
      uint16_t f0 = 0, f1 = 0, f2 = 0;
      int src = check(d, tex, 1, px[1], &f0);
      id<MTLTexture> v4 = [tex newTextureViewWithPixelFormat:MTLPixelFormatRGBA16Float textureType:MTLTextureType1D levels:NSMakeRange(0,1) slices:NSMakeRange(1,1)];
      int n4 = check(d, v4, 0, px[1], &f1);
      id<MTLTexture> va = [tex newTextureViewWithPixelFormat:MTLPixelFormatRGBA16Float textureType:MTLTextureType1DArray levels:NSMakeRange(0,1) slices:NSMakeRange(1,1)];
      int na = check(d, va, 0, px[1], &f2);
      printf("RAMP   [%s] sursa felia 1: %s (%d, primul %04x) | vedere 1D: %s (%d, primul %04x, clasa %s) | vedere 1DArray: %s (%d)\n",
             V[vi].nume, v(src), src, f0, v(n4), n4, f1, v4 ? object_getClassName(v4) : "nil", v(na), na);
      int n5 = -3, b5 = -3;
      if ([tex respondsToSelector:s5]) {
        n5 = check(d, ((New5)objc_msgSend)(tex, s5, MTLPixelFormatRGBA16Float, MTLTextureType1D, NSMakeRange(0,1), NSMakeRange(1,1), MTLTextureSwizzleChannelsDefault), 0, px[1], NULL);
        b5 = check(d, bridge5(tex, s5, MTLPixelFormatRGBA16Float, MTLTextureType1D, NSMakeRange(0,1), NSMakeRange(1,1), MTLTextureSwizzleChannelsDefault), 0, px[1], NULL);
        printf("RAMP     native5: %s (%d) | adaptor ca rezervă: %s (%d)\n", v(n5), n5, v(b5), b5);
      } else {
        Class k = object_getClass(tex);
        if (!class_getInstanceMethod(k, s5)) class_addMethod(k, s5, (IMP)bridge5, "@72@0:8Q16Q24{_NSRange=QQ}32{_NSRange=QQ}48{?=CCCC}64");
        b5 = check(d, ((New5)objc_msgSend)(tex, s5, MTLPixelFormatRGBA16Float, MTLTextureType1D, NSMakeRange(0,1), NSMakeRange(1,1), MTLTextureSwizzleChannelsDefault), 0, px[1], NULL);
        printf("RAMP     metoda lipsește; adaptor adăugat: %s (%d)\n", v(b5), b5);
      }
      BOOL ok = src == 1024 && (n5 == 1024 || b5 == 1024);
      if (vi > 0 || !intel) { if (!ok) { if (intel) ifail++; else gfail++; } }
    }
  }
  weatherUUID("/System/Applications/Weather.app/Contents/MacOS/Weather");
  printf("RAMP REZULTAT GeForce %s, Intel %s\n", gfail ? "FAIL" : "PASS", ifail ? "FAIL" : "PASS");
  return (gfail || ifail) ? 1 : 0;
}}
RAMPEND
read -r -d '' REMOTE <<'EOF'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
W="$HOME/Developer/GG-VREME-P6"
echo "VIATA_VP6 $(date '+%F %T') pid $$"
cd "$W" || { echo "STOP: nu pot intra în $W"; echo GG_VP6_REMOTE_END; exit 1; }
exec > >(while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done) 2>&1
t(){ perl -e 'my $s=shift; my $p=fork; if(!$p){setpgrp(0,0); exec @ARGV or exit 127} $SIG{ALRM}=sub{kill "KILL",-$p; exit 124}; alarm $s; waitpid $p,0; my $r=$?; exit(($r & 127) ? 128+($r & 127) : $r>>8)' "$@"; }
sig(){ case $1 in 124) echo "TIMEOUT";; 13[0-9]|14[0-9]) echo "semnal $(( $1-128 ))";; *) echo "rc=$1";; esac; }
fin(){ mkdir -p dovezi; cp -f ramp.out ramp.err dovezi/ 2>/dev/null; t 60 tar czf /tmp/gg-vreme-p6-dovezi.tgz -C "$W" dovezi 2>/dev/null && echo "dovezi: $(du -k /tmp/gg-vreme-p6-dovezi.tgz | cut -f1) KB"
  cd "$HOME"; rm -rf "$W"; echo GG_VP6_REMOTE_END; exit 0; }
echo "=== pas 2: rulare pe MacBook (≤60 s)"
echo "sistem: $(sw_vers -productVersion) ($(sw_vers -buildVersion)); libhao $(shasum -a 256 /usr/lib/hao/libhao.dylib 2>/dev/null | cut -c1-8)"
for f in libhao.dylib libhao_identity.dylib libGGKeplerFramebuffer.dylib libmetal-framebuffer.dylib; do echo "instalat /usr/lib/hao/$f: $(shasum -a 256 /usr/lib/hao/$f 2>/dev/null | cut -c1-12)"; done
[ -x ramp ] || { echo "STOP: lipsește programul de test"; fin; }
s=$(date +%s); t 60 ./ramp > ramp.out 2> ramp.err; r=$?
echo "programul: $(sig $r) în $(( $(date +%s)-s )) s"
grep '^RAMP' ramp.out | sed 's/^RAMP /  /' | cut -c1-240
grep -a -i -E 'unrecognized|exception|abort' ramp.err | head -3 | cut -c1-200 | sed 's/^/  stderr: /'
echo "REZULTAT P6: $(grep '^RAMP REZULTAT' ramp.out | sed 's/^RAMP REZULTAT //')"
fin
EOF
{
echo "GG_VREME_P6 start $(date '+%F %T')"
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
"${SSH[@]}" 'rm -rf "$HOME/Developer/GG-VREME-P6" /tmp/gg-vreme-p6.txt /tmp/gg-vreme-p6-dovezi.tgz; mkdir -p "$HOME/Developer/GG-VREME-P6"' 2>&1
scp -q -o ControlPath="$CP" "$L/ramp" "$TARGET:Developer/GG-VREME-P6/ramp" || { echo "STOP: copierea a eșuat"; "${SSH[@]}" 'rm -rf "$HOME/Developer/GG-VREME-P6"'; exit 1; }
st=$(printf '%s' "$REMOTE" | "${SSH[@]}" 'cat > "$HOME/Developer/GG-VREME-P6/p6.sh"; nohup bash "$HOME/Developer/GG-VREME-P6/p6.sh" > /tmp/gg-vreme-p6.txt 2>&1 & echo "@@PID $!"' 2>&1)
RP=$(printf '%s\n' "$st" | sed -n 's/^@@PID \([0-9][0-9]*\)$/\1/p' | tail -1)
[ -n "$RP" ] || { echo "STOP: pornirea pe MacBook a eșuat: $st"; exit 1; }
echo "[$(date +%T)] pornit pe MacBook (pid $RP); aștept prima linie (maximum 30 s)"
ok=0; for i in 1 2 3 4 5 6; do sleep 5; "${SSH[@]}" 'grep -q "^VIATA_VP6" /tmp/gg-vreme-p6.txt 2>/dev/null' && { ok=1; break; }; done
if [ $ok = 0 ]; then
  echo "STOP: testul de viață a eșuat (fără prima linie în 30 s). Stare:"
  "${SSH[@]}" "ps -o pid,etime,stat,command -p $RP 2>&1 | cut -c1-200; head -c 600 /tmp/gg-vreme-p6.txt; kill -9 $RP 2>/dev/null; rm -rf \$HOME/Developer/GG-VREME-P6 /tmp/gg-vreme-p6.txt" 2>&1 | sed 's/^/    /'
  ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1; echo "GG_VREME_P6_END (eșuat la testul de viață)"; exit 1
fi
echo "[$(date +%T)] test de viață trecut"
n=0; fin=0; t0=$(date +%s); last=$t0; lp=$t0; fail=0; pas="(început)"
PULS='ps -axo pid=,ppid=,etime=,pcpu=,comm= | awk -v r='"$RP"' '"'"'{pp[$1]=$2; l[$1]=$0} END{for(p in pp){q=p; n=0; while(q!="" && q!=r && n<50){q=pp[q]; n++} if(q==r && p!=r) print l[p]}}'"'"' | awk '"'"'$5 !~ /(bash|sh|sleep|perl|ps|awk|date|sed|grep|tr|cut|wc|cat|tee)$/ {c=$5; sub(/.*\//,"",c); printf "%s %s %s%%; ", c, $3, $4}'"'"'; echo; uptime | sed "s/.*load averages*: *//"'
for i in $(seq 1 30); do
  sleep 5
  chunk=$("${SSH[@]}" "f=/tmp/gg-vreme-p6.txt; c=\$(wc -l < \$f 2>/dev/null | tr -d ' '); c=\${c:-0}; [ \$c -gt $n ] && sed -n \"$((n+1)),\${c}p\" \$f; echo \"@@C \$c\"; kill -0 $RP 2>/dev/null && echo '@@VIU 1' || echo '@@VIU 0'" 2>/dev/null) || { fail=$((fail+1)); [ $fail -ge 6 ] && echo "[$(date +%T)] ATENȚIE: SSH nu răspunde de $((fail*5)) s"; continue; }
  fail=0
  c=$(printf '%s\n' "$chunk" | sed -n 's/^@@C \([0-9][0-9]*\)$/\1/p' | tail -1); [ -n "$c" ] || continue
  new=$(printf '%s\n' "$chunk" | grep -v '^@@' | grep -v '^$'); [ -n "$new" ] && { printf '%s\n' "$new"; pas=$(printf '%s\n' "$new" | tail -1 | sed 's/^\[[0-9:]*\] *//' | cut -c1-90); }
  [ "$c" -gt "$n" ] && { n=$c; last=$(date +%s); lp=$last; }
  printf '%s\n' "$chunk" | grep -q GG_VP6_REMOTE_END && { fin=1; break; }
  if printf '%s\n' "$chunk" | grep -q '^@@VIU 0'; then
    sleep 2; rest=$("${SSH[@]}" "sed -n '$((n+1)),\$p' /tmp/gg-vreme-p6.txt" 2>/dev/null); [ -n "$rest" ] && printf '%s\n' "$rest"
    printf '%s\n' "$rest" | grep -q GG_VP6_REMOTE_END && { fin=1; break; }
    echo "[$(date +%T)] STOP: procesul de pe MacBook (pid $RP) nu mai există și n-a ajuns la final"; break
  fi
  now=$(date +%s)
  if [ $((now-last)) -ge 30 ] && [ $((now-lp)) -ge 30 ]; then lp=$now
    pl=$("${SSH[@]}" "$PULS" 2>/dev/null); act=$(printf '%s\n' "$pl" | sed -n 1p); ld=$(printf '%s\n' "$pl" | sed -n 2p)
    echo "[$(date +%T)] (puls) $(( (now-last)/60 ))m$(( (now-last)%60 ))s fără linii noi, total $(( (now-t0)/60 )) min | pas: $pas | activ: ${act:-nimic în afară de script} | load: ${ld:-?}"
  fi
done
[ $fin = 1 ] || echo "ATENȚIE: proba n-a terminat normal; ieșirea rămâne pe MacBook în /tmp/gg-vreme-p6.txt"
scp -q -o ControlPath="$CP" "$TARGET:/tmp/gg-vreme-p6-dovezi.tgz" "$EV" 2>/dev/null && echo "[$(date +%T)] dovezi copiate: $EV" || echo "[$(date +%T)] dovezi: nimic de copiat"
[ $fin = 1 ] && "${SSH[@]}" 'rm -f /tmp/gg-vreme-p6.txt /tmp/gg-vreme-p6-dovezi.tgz; ls -d "$HOME/Developer/GG-VREME-P6" /tmp/gg-vreme-p6.txt /tmp/gg-vreme-p6-dovezi.tgz 2>/dev/null || echo "curățare MacBook: ZERO LEFTOVERS"' 2>&1
ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1
echo "GG_VREME_P6_END $(date '+%F %T')"
} 2>&1 | tee "$OUT"
echo; echo "Raport: $OUT"; echo "Spune-mi „Gata”."

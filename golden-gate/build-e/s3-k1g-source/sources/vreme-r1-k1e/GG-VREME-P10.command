#!/bin/bash
# GG-VREME-P10 — Vremea, harta mică: proba PRIVATĂ a emulării ASTC 8×8. Nimic instalat, nimic modificat în sistem.
# P9 (21:58): WeatherMaps cere o textură pixelFormat 212 (ASTC 8×8 LDR); HD4000/GT650M n-au ASTC → aserție Metal → crash.
# Corecția propusă (K1e): textura ASTC devine RGBA8, iar dalele se decodează pe CPU cu biblioteca de sistem AppleTextureEncoder.
# P10 dovedește, într-un program de test: decodorul de sistem există și merge pe E (x86_64), cât durează o dală 512×512,
#   și textura RGBA8 cu pixelii decodați e citită corect în shader pe ambele GPU-uri (blit din buffer și replaceRegion).
#   pas 0 (≤30 s) verificări · pas 1 (≤90 s, pe iMac) antetul AppleTextureEncoder din SDK + construire · pas 2 (≤60 s, pe MacBook) rulare
# Afișare: oră pe linii, test de viață 30 s, puls la ~30 s (doar afișează). ZERO LEFTOVERS pe MacBook și în /tmp pe iMac.
set -u
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
D="$HOME/Desktop/Golden/GG-VREME-R1"; TARGET="${1:-<user>@<lan-ip>}"; mkdir -p "$D"
STAMP=$(date +%Y%m%d-%H%M%S); OUT="$D/Raport-VREME-P10-$STAMP.txt"; EV="$D/Dovezi-VREME-P10-$STAMP.tgz"
CP="/tmp/gg-vp10-%C"
SSH=(ssh -o ConnectTimeout=30 -o ServerAliveInterval=30 -o ServerAliveCountMax=40 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=30m "$TARGET")
L=$(mktemp -d /tmp/gg-vp10.XXXXXX); trap 'rm -rf "$L"' EXIT
cat > "$L/astc.m" <<'RAMPEND'
// GG-VREME-P10: harta mică pe E — emularea ASTC 8×8 (pixelFormat 212, refuzat de HD4000/GT650M, P9).
// Dovedește, în acest proces de test: (1) biblioteca de sistem AppleTextureEncoder decodează ASTC 8×8 pe E (x86_64) și cât durează
// o dală 512×512; (2) textura RGBA8 înlocuitoare, umplută cu pixelii decodați, e citită corect în shader pe ambele GPU-uri,
// atât încărcată prin blit din buffer (Private), cât și prin replaceRegion (Managed). Compilat fără ARC.
#import <Foundation/Foundation.h>
#import <Metal/Metal.h>
#include <AppleTextureEncoder.h>
#include "gg_at.h"
#include <dlfcn.h>
#include <mach/mach_time.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define N 512
static __typeof__(&at_encoder_create) pCreate;
static __typeof__(&at_encoder_compress_texels) pComp;
static __typeof__(&at_encoder_decompress_texels) pDecomp;
static NSString *const SRC = @"#include <metal_stdlib>\nusing namespace metal;\n"
  "kernel void rd(texture2d<float, access::read> t [[texture(0)]], device uchar4 *o [[buffer(0)]], uint2 g [[thread_position_in_grid]]) {\n"
  "  o[g.y * 512 + g.x] = uchar4(round(t.read(g) * 255.0f)); }\n";
static double ms(uint64_t a, uint64_t b) { mach_timebase_info_data_t tb; mach_timebase_info(&tb); return (double)(b - a) * tb.numer / tb.denom / 1e6; }

static int viaShader(id<MTLDevice> d, id<MTLComputePipelineState> p, id<MTLTexture> t, const uint8_t *want) {
  if (!t) return -1; if (!p) return -3;
  id<MTLBuffer> b = [d newBufferWithLength:N*N*4 options:MTLResourceStorageModeShared]; memset(b.contents, 0xEE, N*N*4);
  id<MTLCommandBuffer> cb = [[d newCommandQueue] commandBuffer]; id<MTLComputeCommandEncoder> e = [cb computeCommandEncoder];
  [e setComputePipelineState:p]; [e setTexture:t atIndex:0]; [e setBuffer:b offset:0 atIndex:0];
  [e dispatchThreadgroups:MTLSizeMake(N/16, N/16, 1) threadsPerThreadgroup:MTLSizeMake(16, 16, 1)]; [e endEncoding]; [cb commit]; [cb waitUntilCompleted];
  if (cb.error) { printf("ASTC       eroare GPU: %s\n", cb.error.localizedDescription.UTF8String); return -2; }
  return memcmp(b.contents, want, N*N*4) == 0 ? 1 : 0;
}

int main(void) { @autoreleasepool {
  const char *libs[] = { "/usr/lib/libate.dylib", "/System/Library/PrivateFrameworks/AppleTextureEncoder.framework/AppleTextureEncoder",
                         "/System/Library/Frameworks/MetalKit.framework/MetalKit", "/System/Library/Frameworks/ModelIO.framework/ModelIO" };
  const char *used = NULL;
  for (unsigned i = 0; i < sizeof libs / sizeof *libs && !pDecomp; i++) {
    if (!dlopen(libs[i], RTLD_NOW | RTLD_GLOBAL)) continue;
    pCreate = dlsym(RTLD_DEFAULT, "at_encoder_create"); pComp = dlsym(RTLD_DEFAULT, "at_encoder_compress_texels"); pDecomp = dlsym(RTLD_DEFAULT, "at_encoder_decompress_texels");
    if (pCreate && pComp && pDecomp) used = libs[i]; else pDecomp = NULL;
  }
  if (!used) { printf("ASTC decodorul de sistem (AppleTextureEncoder) NU e disponibil pe E\nASTC REZULTAT FAIL\n"); return 1; }
  Dl_info di = {0}; dladdr((const void *)pDecomp, &di);
  printf("ASTC decodor: at_encoder_decompress_texels din %s\n", di.dli_fname ? di.dli_fname : used);
  // dală de probă 512×512, opacă, cu degradeuri și margini (ca o hartă de precipitații)
  uint8_t *rgba = malloc(N*N*4), *dec = malloc(N*N*4), *blocks = calloc(1, (N/8)*(N/8)*16);
  for (int y = 0; y < N; y++) for (int x = 0; x < N; x++) {
    uint8_t *p = rgba + (y*N + x)*4; int r2 = (x-256)*(x-256) + (y-256)*(y-256);
    p[0] = (uint8_t)(x/2); p[1] = (uint8_t)(r2 < 160*160 ? 200 : y/2); p[2] = (uint8_t)((x^y) & 0x3F ? 64 : 255); p[3] = 255; }
  at_encoder_t enc = pCreate(GG_AT_TEXEL, at_alpha_opaque, GG_AT_BLOCK, at_alpha_opaque, NULL);
  if (!enc) { printf("ASTC at_encoder_create a refuzat RGBA8 → ASTC 8×8\nASTC REZULTAT FAIL\n"); return 1; }
  at_texel_region_t src = { .texels = rgba, .validSize = { N, N, 1 }, .rowBytes = N*4, .sliceBytes = N*N*4 };
  at_block_buffer_t blk = { .blocks = blocks, .rowBytes = (N/8)*16, .sliceBytes = (N/8)*(N/8)*16 };
  at_texel_region_t dst = { .texels = dec, .validSize = { N, N, 1 }, .rowBytes = N*4, .sliceBytes = N*N*4 };
  uint64_t t0 = mach_absolute_time(); double ce = (double)pComp(enc, &src, &blk, 0.01f, (at_flags_t)0); uint64_t t1 = mach_absolute_time();
  printf("ASTC codare de probă (doar pentru date ASTC reale): %s, %.0f ms\n", ce >= 0 ? "ok" : "EȘEC", ms(t0, t1));
  if (ce < 0) { printf("ASTC REZULTAT FAIL\n"); return 1; }
  memset(dec, 0, N*N*4); t0 = mach_absolute_time(); long de = (long)pDecomp(enc, &blk, &dst, (at_flags_t)0); t1 = mach_absolute_time();
  uint8_t *dec2 = malloc(N*N*4); at_texel_region_t dst2 = dst; dst2.texels = dec2;
  uint64_t t2 = mach_absolute_time(); long de2 = (long)pDecomp(enc, &blk, &dst2, (at_flags_t)0); uint64_t t3 = mach_absolute_time();
  double sum = 0; int mx = 0; for (int i = 0; i < N*N*4; i++) { int dd = abs((int)dec[i] - (int)rgba[i]); sum += dd; if (dd > mx) mx = dd; }
  double mean = sum / (N*N*4); BOOL same = memcmp(dec, dec2, N*N*4) == 0;
  BOOL decOK = de >= 0 && de2 >= 0 && same && mean < 12.0;
  printf("ASTC decodare dală 512×512: %s (rc %ld/%ld, %.1f ms și %.1f ms; eroare medie %.2f, max %d; repetabilă: %s)\n",
         decOK ? "PASS" : "FAIL", de, de2, ms(t0, t1), ms(t2, t3), mean, mx, same ? "da" : "NU");
  int fails = decOK ? 0 : 1;
  NSArray<id<MTLDevice>> *all = MTLCopyAllDevices();
  for (id<MTLDevice> d in all) {
    NSError *err = nil; id<MTLLibrary> lib = [d newLibraryWithSource:SRC options:nil error:&err];
    id<MTLComputePipelineState> pr = lib ? [d newComputePipelineStateWithFunction:[lib newFunctionWithName:@"rd"] error:&err] : nil;
    if (!pr) { printf("ASTC %s: shader refuzat: %s\n", d.name.UTF8String, err.localizedDescription.UTF8String); fails++; continue; }
    MTLTextureDescriptor *td = [MTLTextureDescriptor texture2DDescriptorWithPixelFormat:MTLPixelFormatRGBA8Unorm width:N height:N mipmapped:NO];
    td.usage = MTLTextureUsageShaderRead;
    td.storageMode = MTLStorageModePrivate; id<MTLTexture> tp = [d newTextureWithDescriptor:td];
    id<MTLBuffer> up = [d newBufferWithBytes:dec length:N*N*4 options:MTLResourceStorageModeShared];
    id<MTLCommandBuffer> cb = [[d newCommandQueue] commandBuffer]; id<MTLBlitCommandEncoder> be = [cb blitCommandEncoder];
    [be copyFromBuffer:up sourceOffset:0 sourceBytesPerRow:N*4 sourceBytesPerImage:N*N*4 sourceSize:MTLSizeMake(N, N, 1)
             toTexture:tp destinationSlice:0 destinationLevel:0 destinationOrigin:MTLOriginMake(0, 0, 0)];
    [be endEncoding]; [cb commit]; [cb waitUntilCompleted];
    td.storageMode = MTLStorageModeManaged; id<MTLTexture> tm = [d newTextureWithDescriptor:td];
    [tm replaceRegion:MTLRegionMake2D(0, 0, N, N) mipmapLevel:0 withBytes:dec bytesPerRow:N*4];
    int a = viaShader(d, pr, tp, dec), b = viaShader(d, pr, tm, dec);
    printf("ASTC %s: RGBA8 înlocuitor, blit din buffer (Private): %s | replaceRegion (Managed): %s\n", d.name.UTF8String,
           a == 1 ? "PASS" : "FAIL", b == 1 ? "PASS" : "FAIL");
    fails += (a != 1) + (b != 1);
  }
  printf("ASTC REZULTAT %s\n", fails ? "FAIL" : "PASS");
  return fails ? 1 : 0;
}}
RAMPEND
read -r -d '' REMOTE <<'EOF'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
W="$HOME/Developer/GG-VREME-P10"
echo "VIATA_VP10 $(date '+%F %T') pid $$"
cd "$W" || { echo "STOP: nu pot intra în $W"; echo GG_VP10_REMOTE_END; exit 1; }
exec > >(while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done) 2>&1
t(){ perl -e 'my $s=shift; my $p=fork; if(!$p){setpgrp(0,0); exec @ARGV or exit 127} $SIG{ALRM}=sub{kill "KILL",-$p; exit 124}; alarm $s; waitpid $p,0; my $r=$?; exit(($r & 127) ? 128+($r & 127) : $r>>8)' "$@"; }
sig(){ case $1 in 124) echo "TIMEOUT";; 13[0-9]|14[0-9]) echo "semnal $(( $1-128 ))";; *) echo "rc=$1";; esac; }
fin(){ mkdir -p dovezi; cp -f astc.out astc.err dovezi/ 2>/dev/null; t 60 tar czf /tmp/gg-vreme-p10-dovezi.tgz -C "$W" dovezi 2>/dev/null && echo "dovezi: $(du -k /tmp/gg-vreme-p10-dovezi.tgz | cut -f1) KB"
  cd "$HOME"; rm -rf "$W"; echo GG_VP10_REMOTE_END; exit 0; }
echo "=== pas 2: rulare pe MacBook (≤60 s)"
echo "sistem: $(sw_vers -productVersion) ($(sw_vers -buildVersion)); libhao $(shasum -a 256 /usr/lib/hao/libhao.dylib 2>/dev/null | cut -c1-8)"
[ -x astc ] || { echo "STOP: lipsește programul de test"; fin; }
s=$(date +%s); t 60 ./astc > astc.out 2> astc.err; r=$?
echo "programul: $(sig $r) în $(( $(date +%s)-s )) s"
grep '^ASTC' astc.out | sed 's/^ASTC /  /' | cut -c1-240
grep -a -i -E 'unrecognized|exception|abort|assert' astc.err | head -3 | cut -c1-200 | sed 's/^/  stderr: /'
echo "REZULTAT P10: $(grep '^ASTC REZULTAT' astc.out | sed 's/^ASTC REZULTAT //')"
fin
EOF
{
echo "GG_VREME_P10 start $(date '+%F %T')"
echo "=== pas 0: verificări (≤30 s)"
echo "[$(date +%T)] verific MacBook-ul prin SSH"
busy=$("${SSH[@]}" 'pgrep -f "Developer/GG-(R3[0-9]b?|R4[0-9]b?|VREME-P[0-9]+)/" | tr "\n" " "' 2>/dev/null) || { echo "STOP: MacBook-ul nu răspunde prin SSH"; exit 1; }
[ -z "${busy// /}" ] || { echo "STOP: pe MacBook rulează deja o probă (pid $busy); las-o să termine"; exit 1; }
xcode-select -p >/dev/null 2>&1 || { echo "STOP: pe iMac nu e selectat Xcode/CLT (nu instalez nimic)"; exit 1; }
cc=$(xcrun --find clang 2>/dev/null); sdk=/Applications/Xcode.app/Contents/Developer/Platforms/MacOSX.platform/Developer/SDKs/MacOSX26.5.sdk
[ -d "$sdk" ] || sdk=$(xcrun --sdk macosx --show-sdk-path 2>/dev/null)
[ -x "$cc" ] && [ -d "$sdk" ] || { echo "STOP: lipsește clang sau SDK-ul pe iMac"; exit 1; }
echo "[$(date +%T)] iMac: $("$cc" --version | head -1); sdk $(basename "$sdk")"
echo "=== pas 1: antetul AppleTextureEncoder și construire pe iMac (≤90 s)"
H="$sdk/usr/include/AppleTextureEncoder.h"
[ -f "$H" ] || { echo "STOP: SDK-ul nu are AppleTextureEncoder.h; caut:"; find "$sdk" -iname '*TextureEncoder*' 2>/dev/null | head -5; exit 1; }
pick(){ for n in "$@"; do grep -q -w "$n" "$H" && { echo "$n"; return; }; done; }
TX=$(pick at_texel_format_rgba8_unorm); BL=$(pick at_block_format_astc_8x8_ldr at_texel_format_astc_8x8_ldr)
miss=""; for n in at_alpha_opaque at_encoder_create at_encoder_compress_texels at_encoder_decompress_texels texels validSize rowBytes sliceBytes blocks; do grep -q -w "$n" "$H" || miss="$miss $n"; done
echo "antet: texel=${TX:-LIPSĂ} bloc=${BL:-LIPSĂ}; lipsesc:${miss:- nimic}"
[ -n "$TX" ] && [ -n "$BL" ] && [ -z "$miss" ] || { echo "STOP: antetul diferă de cel așteptat; extras:"; grep -n -E 'rgba8|astc_8x8|validSize|blocks;|decompress_texels|at_alpha_' "$H" | head -20 | cut -c1-200; exit 1; }
printf '#define GG_AT_TEXEL %s\n#define GG_AT_BLOCK %s\n' "$TX" "$BL" > "$L/gg_at.h"
perl -e 'alarm 90; exec @ARGV' "$cc" -arch x86_64 -isysroot "$sdk" -mmacosx-version-min=15.0 -O1 -fno-objc-arc -Wall -Wno-deprecated-declarations -Wno-unguarded-availability-new \
  -I "$L" "$L/astc.m" -framework Foundation -framework Metal -o "$L/astc" > "$L/cc.log" 2>&1 || { echo "STOP: compilarea a eșuat:"; grep -E 'error' "$L/cc.log" | head -10 | cut -c1-220; echo "antet:"; grep -n -E 'rgba8|astc_8x8|validSize|blocks;|decompress_texels|compress_texels' "$H" | head -12 | cut -c1-200; exit 1; }
echo "[compilare] avertismente: $(grep -c 'warning:' "$L/cc.log")"
codesign --force --sign - "$L/astc" >/dev/null 2>&1 && codesign --verify --strict "$L/astc" >/dev/null 2>&1 || { echo "STOP: semnătura ad-hoc a eșuat"; exit 1; }
echo "[$(date +%T)] construit: astc x86_64 $(shasum -a 256 "$L/astc" | cut -c1-8)"
"${SSH[@]}" 'rm -rf "$HOME/Developer/GG-VREME-P10" /tmp/gg-vreme-p10.txt /tmp/gg-vreme-p10-dovezi.tgz; mkdir -p "$HOME/Developer/GG-VREME-P10"' 2>&1
scp -q -o ControlPath="$CP" "$L/astc" "$TARGET:Developer/GG-VREME-P10/astc" || { echo "STOP: copierea a eșuat"; "${SSH[@]}" 'rm -rf "$HOME/Developer/GG-VREME-P10"'; exit 1; }
st=$(printf '%s' "$REMOTE" | "${SSH[@]}" 'cat > "$HOME/Developer/GG-VREME-P10/p10.sh"; nohup bash "$HOME/Developer/GG-VREME-P10/p10.sh" > /tmp/gg-vreme-p10.txt 2>&1 & echo "@@PID $!"' 2>&1)
RP=$(printf '%s\n' "$st" | sed -n 's/^@@PID \([0-9][0-9]*\)$/\1/p' | tail -1)
[ -n "$RP" ] || { echo "STOP: pornirea pe MacBook a eșuat: $st"; exit 1; }
echo "[$(date +%T)] pornit pe MacBook (pid $RP); aștept prima linie (maximum 30 s)"
ok=0; for i in 1 2 3 4 5 6; do sleep 5; "${SSH[@]}" 'grep -q "^VIATA_VP10" /tmp/gg-vreme-p10.txt 2>/dev/null' && { ok=1; break; }; done
if [ $ok = 0 ]; then
  echo "STOP: testul de viață a eșuat (fără prima linie în 30 s). Stare:"
  "${SSH[@]}" "ps -o pid,etime,stat,command -p $RP 2>&1 | cut -c1-200; head -c 600 /tmp/gg-vreme-p10.txt; kill -9 $RP 2>/dev/null; rm -rf \$HOME/Developer/GG-VREME-P10 /tmp/gg-vreme-p10.txt" 2>&1 | sed 's/^/    /'
  ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1; echo "GG_VREME_P10_END (eșuat la testul de viață)"; exit 1
fi
echo "[$(date +%T)] test de viață trecut"
n=0; fin=0; t0=$(date +%s); last=$t0; lp=$t0; fail=0; pas="(început)"
PULS='ps -axo pid=,ppid=,etime=,pcpu=,comm= | awk -v r='"$RP"' '"'"'{pp[$1]=$2; l[$1]=$0} END{for(p in pp){q=p; n=0; while(q!="" && q!=r && n<50){q=pp[q]; n++} if(q==r && p!=r) print l[p]}}'"'"' | awk '"'"'$5 !~ /(bash|sh|sleep|perl|ps|awk|date|sed|grep|tr|cut|wc|cat|tee)$/ {c=$5; sub(/.*\//,"",c); printf "%s %s %s%%; ", c, $3, $4}'"'"'; echo; uptime | sed "s/.*load averages*: *//"'
for i in $(seq 1 30); do
  sleep 5
  chunk=$("${SSH[@]}" "f=/tmp/gg-vreme-p10.txt; c=\$(wc -l < \$f 2>/dev/null | tr -d ' '); c=\${c:-0}; [ \$c -gt $n ] && sed -n \"$((n+1)),\${c}p\" \$f; echo \"@@C \$c\"; kill -0 $RP 2>/dev/null && echo '@@VIU 1' || echo '@@VIU 0'" 2>/dev/null) || { fail=$((fail+1)); [ $fail -ge 6 ] && echo "[$(date +%T)] ATENȚIE: SSH nu răspunde de $((fail*5)) s"; continue; }
  fail=0
  c=$(printf '%s\n' "$chunk" | sed -n 's/^@@C \([0-9][0-9]*\)$/\1/p' | tail -1); [ -n "$c" ] || continue
  new=$(printf '%s\n' "$chunk" | grep -v '^@@' | grep -v '^$'); [ -n "$new" ] && { printf '%s\n' "$new"; pas=$(printf '%s\n' "$new" | tail -1 | sed 's/^\[[0-9:]*\] *//' | cut -c1-90); }
  [ "$c" -gt "$n" ] && { n=$c; last=$(date +%s); lp=$last; }
  printf '%s\n' "$chunk" | grep -q GG_VP10_REMOTE_END && { fin=1; break; }
  if printf '%s\n' "$chunk" | grep -q '^@@VIU 0'; then
    sleep 2; rest=$("${SSH[@]}" "sed -n '$((n+1)),\$p' /tmp/gg-vreme-p10.txt" 2>/dev/null); [ -n "$rest" ] && printf '%s\n' "$rest"
    printf '%s\n' "$rest" | grep -q GG_VP10_REMOTE_END && { fin=1; break; }
    echo "[$(date +%T)] STOP: procesul de pe MacBook (pid $RP) nu mai există și n-a ajuns la final"; break
  fi
  now=$(date +%s)
  if [ $((now-last)) -ge 30 ] && [ $((now-lp)) -ge 30 ]; then lp=$now
    pl=$("${SSH[@]}" "$PULS" 2>/dev/null); act=$(printf '%s\n' "$pl" | sed -n 1p); ld=$(printf '%s\n' "$pl" | sed -n 2p)
    echo "[$(date +%T)] (puls) $(( (now-last)/60 ))m$(( (now-last)%60 ))s fără linii noi, total $(( (now-t0)/60 )) min | pas: $pas | activ: ${act:-nimic în afară de script} | load: ${ld:-?}"
  fi
done
[ $fin = 1 ] || echo "ATENȚIE: proba n-a terminat normal; ieșirea rămâne pe MacBook în /tmp/gg-vreme-p10.txt"
scp -q -o ControlPath="$CP" "$TARGET:/tmp/gg-vreme-p10-dovezi.tgz" "$EV" 2>/dev/null && echo "[$(date +%T)] dovezi copiate: $EV" || echo "[$(date +%T)] dovezi: nimic de copiat"
[ $fin = 1 ] && "${SSH[@]}" 'rm -f /tmp/gg-vreme-p10.txt /tmp/gg-vreme-p10-dovezi.tgz; ls -d "$HOME/Developer/GG-VREME-P10" /tmp/gg-vreme-p10.txt /tmp/gg-vreme-p10-dovezi.tgz 2>/dev/null || echo "curățare MacBook: ZERO LEFTOVERS"' 2>&1
ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1
echo "GG_VREME_P10_END $(date '+%F %T')"
} 2>&1 | tee "$OUT"
echo; echo "Raport: $OUT"; echo "Spune-mi „Gata”."

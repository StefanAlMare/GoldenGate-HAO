#!/bin/bash
# GG-VREME-P7 — Vremea, fundalul (ColorRamps), pasul 3. Test PRIVAT: nimic instalat, nimic modificat în sistem.
# P6 (21:32): GeForce PASS peste tot (adaptorul din C e bun). Intel: sursa e corectă, dar vederea feliei 1 citită prin blit dă felia 0
#   (primul 3c00 în loc de 4000), iar metoda nativă cu 5 argumente întoarce nil. VFX nu citește rampa prin blit, ci în shader.
# P7, pe fiecare GPU: vederea feliei 1 citită în shader (read și sample), reper felia 0, și rezerva fără vedere (copie 1D a feliei 1).
#   pas 0 (≤30 s) verificări · pas 1 (≤90 s, pe iMac) construire · pas 2 (≤60 s, pe MacBook) rulare (compilează 2 kerneluri mici pe fiecare GPU)
# Afișare: oră pe linii, test de viață 30 s, puls la ~30 s (doar afișează). ZERO LEFTOVERS pe MacBook și în /tmp pe iMac.
set -u
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
D="$HOME/Desktop/Golden/GG-VREME-R1"; TARGET="${1:-<user>@<lan-ip>}"; mkdir -p "$D"
STAMP=$(date +%Y%m%d-%H%M%S); OUT="$D/Raport-VREME-P7-$STAMP.txt"; EV="$D/Dovezi-VREME-P7-$STAMP.tgz"
CP="/tmp/gg-vp7-%C"
SSH=(ssh -o ConnectTimeout=30 -o ServerAliveInterval=30 -o ServerAliveCountMax=40 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=30m "$TARGET")
L=$(mktemp -d /tmp/gg-vp7.XXXXXX); trap 'rm -rf "$L"' EXIT
cat > "$L/ramp.m" <<'RAMPEND'
// GG-VREME-P7: ColorRamps pe E, pasul 3 — P6: pe Intel, vederea dă prin blit felia 0 în loc de felia 1. VFX nu face blit, citește rampa
// în shader. P7 citește vederea exact ca un shader (read și sample) și încearcă rezerva fără vedere: o copie 1D a feliei.
#import <Foundation/Foundation.h>
#import <Metal/Metal.h>
#include <stdio.h>
#include <string.h>

static NSString *const SRC = @"#include <metal_stdlib>\nusing namespace metal;\n"
  "kernel void rd(texture1d<half, access::read> t [[texture(0)]], device half4 *o [[buffer(0)]], uint i [[thread_position_in_grid]]) { o[i] = t.read(i); }\n"
  "kernel void sm(texture1d<half> t [[texture(0)]], device half4 *o [[buffer(0)]], uint i [[thread_position_in_grid]]) {\n"
  "  constexpr sampler s(filter::nearest, address::clamp_to_edge); o[i] = t.sample(s, (float(i) + 0.5f) / 256.0f); }\n";

// rulează kernelul pe textura 1D și întoarce câte valori din 1024 sunt corecte (-1 nil, -2 eroare GPU); *first = prima valoare citită
static int viaShader(id<MTLDevice> d, id<MTLComputePipelineState> p, id<MTLTexture> t, const uint16_t *want, uint16_t *first) {
  if (!t) return -1; if (!p) return -3;
  id<MTLBuffer> b = [d newBufferWithLength:256*8 options:MTLResourceStorageModeShared]; memset(b.contents, 0xEE, 256*8);
  id<MTLCommandBuffer> cb = [[d newCommandQueue] commandBuffer]; id<MTLComputeCommandEncoder> e = [cb computeCommandEncoder];
  [e setComputePipelineState:p]; [e setTexture:t atIndex:0]; [e setBuffer:b offset:0 atIndex:0];
  [e dispatchThreadgroups:MTLSizeMake(256/32,1,1) threadsPerThreadgroup:MTLSizeMake(32,1,1)]; [e endEncoding]; [cb commit]; [cb waitUntilCompleted];
  if (cb.error) { printf("RAMP       eroare GPU: %s\n", cb.error.localizedDescription.UTF8String); return -2; }
  const uint16_t *g = b.contents; *first = g[0]; int ok = 0; for (int i = 0; i < 1024; i++) ok += g[i] == want[i]; return ok;
}
static const char *v(int n) { return n == 1024 ? "PASS" : "FAIL"; }

int main(void) { @autoreleasepool {
  SEL s5 = @selector(newTextureViewWithPixelFormat:textureType:levels:slices:swizzle:);
  NSArray<id<MTLDevice>> *all = MTLCopyAllDevices(); int gfail = 0, ifail = 0, icopy = 1;
  static uint16_t px[2][1024];
  for (int sl = 0; sl < 2; sl++) for (int i = 0; i < 1024; i++) px[sl][i] = (uint16_t)(0x3C00 + sl*0x400 + (i & 0x3FF));
  for (id<MTLDevice> d in all) {
    BOOL intel = [d.name rangeOfString:@"Intel"].location != NSNotFound;
    printf("RAMP %s (%s):\n", d.name.UTF8String, intel ? "Intel" : "GeForce");
    NSError *err = nil; id<MTLLibrary> lib = [d newLibraryWithSource:SRC options:nil error:&err];
    if (!lib) { printf("RAMP   compilatorul de shadere a refuzat: %s\n", err.localizedDescription.UTF8String); if (intel) ifail++; else gfail++; continue; }
    id<MTLComputePipelineState> pr = [d newComputePipelineStateWithFunction:[lib newFunctionWithName:@"rd"] error:&err];
    id<MTLComputePipelineState> ps = [d newComputePipelineStateWithFunction:[lib newFunctionWithName:@"sm"] error:&err];
    if (!pr || !ps) printf("RAMP   pipeline refuzat: %s\n", err.localizedDescription.UTF8String);
    MTLTextureDescriptor *td = [MTLTextureDescriptor new];
    td.textureType = MTLTextureType1DArray; td.pixelFormat = MTLPixelFormatRGBA16Float; td.width = 256; td.arrayLength = 2;
    td.storageMode = MTLStorageModeManaged; td.usage = MTLTextureUsageShaderRead | MTLTextureUsagePixelFormatView;
    id<MTLTexture> tex = [d newTextureWithDescriptor:td];
    for (int sl = 0; sl < 2; sl++) [tex replaceRegion:MTLRegionMake1D(0,256) mipmapLevel:0 slice:sl withBytes:px[sl] bytesPerRow:256*8 bytesPerImage:256*8];
    // vederile, ca la Vremea: felia 1 (felia 0 e verificată separat, ca reper)
    id<MTLTexture> v0 = [tex newTextureViewWithPixelFormat:MTLPixelFormatRGBA16Float textureType:MTLTextureType1D levels:NSMakeRange(0,1) slices:NSMakeRange(0,1)];
    id<MTLTexture> v1 = [tex newTextureViewWithPixelFormat:MTLPixelFormatRGBA16Float textureType:MTLTextureType1D levels:NSMakeRange(0,1) slices:NSMakeRange(1,1)];
    // rezerva fără vedere: o textură 1D nouă, umplută prin blit din felia 1 (ce ar face K1d pe Intel dacă vederea e greșită)
    MTLTextureDescriptor *cd = [MTLTextureDescriptor new];
    cd.textureType = MTLTextureType1D; cd.pixelFormat = MTLPixelFormatRGBA16Float; cd.width = 256;
    cd.storageMode = MTLStorageModePrivate; cd.usage = MTLTextureUsageShaderRead;
    id<MTLTexture> cp = [d newTextureWithDescriptor:cd];
    id<MTLCommandBuffer> cb = [[d newCommandQueue] commandBuffer]; id<MTLBlitCommandEncoder> be = [cb blitCommandEncoder];
    [be copyFromTexture:tex sourceSlice:1 sourceLevel:0 sourceOrigin:MTLOriginMake(0,0,0) sourceSize:MTLSizeMake(256,1,1)
              toTexture:cp destinationSlice:0 destinationLevel:0 destinationOrigin:MTLOriginMake(0,0,0)];
    [be endEncoding]; [cb commit]; [cb waitUntilCompleted];
    uint16_t a = 0, b = 0, c = 0, e = 0, f = 0, g = 0;
    int r0 = viaShader(d, pr, v0, px[0], &a), r1 = viaShader(d, pr, v1, px[1], &b), s1 = viaShader(d, ps, v1, px[1], &c);
    int rc = viaShader(d, pr, cp, px[1], &e), sc = viaShader(d, ps, cp, px[1], &f);
    printf("RAMP   vedere felia 0 (reper), read: %s (%d, primul %04x)\n", v(r0), r0, a);
    printf("RAMP   vedere felia 1, read: %s (%d, primul %04x) | sample: %s (%d, primul %04x)\n", v(r1), r1, b, v(s1), s1, c);
    printf("RAMP   copie 1D a feliei 1, read: %s (%d, primul %04x) | sample: %s (%d, primul %04x)\n", v(rc), rc, e, v(sc), sc, f);
    BOOL has5 = [tex respondsToSelector:s5]; (void)g;
    printf("RAMP   metoda cu 5 argumente în driver: %s\n", has5 ? "da" : "NU");
    if (intel) { if (r1 != 1024 || s1 != 1024) ifail++; if (rc != 1024 || sc != 1024) icopy = 0; }
    else if (r1 != 1024 || s1 != 1024) gfail++;
  }
  printf("RAMP REZULTAT GeForce vedere %s | Intel vedere %s | Intel copie %s\n", gfail ? "FAIL" : "PASS", ifail ? "FAIL" : "PASS", icopy ? "PASS" : "FAIL");
  return gfail ? 1 : 0;
}}
RAMPEND
read -r -d '' REMOTE <<'EOF'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
W="$HOME/Developer/GG-VREME-P7"
echo "VIATA_VP7 $(date '+%F %T') pid $$"
cd "$W" || { echo "STOP: nu pot intra în $W"; echo GG_VP7_REMOTE_END; exit 1; }
exec > >(while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done) 2>&1
t(){ perl -e 'my $s=shift; my $p=fork; if(!$p){setpgrp(0,0); exec @ARGV or exit 127} $SIG{ALRM}=sub{kill "KILL",-$p; exit 124}; alarm $s; waitpid $p,0; my $r=$?; exit(($r & 127) ? 128+($r & 127) : $r>>8)' "$@"; }
sig(){ case $1 in 124) echo "TIMEOUT";; 13[0-9]|14[0-9]) echo "semnal $(( $1-128 ))";; *) echo "rc=$1";; esac; }
fin(){ mkdir -p dovezi; cp -f ramp.out ramp.err dovezi/ 2>/dev/null; t 60 tar czf /tmp/gg-vreme-p7-dovezi.tgz -C "$W" dovezi 2>/dev/null && echo "dovezi: $(du -k /tmp/gg-vreme-p7-dovezi.tgz | cut -f1) KB"
  cd "$HOME"; rm -rf "$W"; echo GG_VP7_REMOTE_END; exit 0; }
echo "=== pas 2: rulare pe MacBook (≤60 s)"
echo "sistem: $(sw_vers -productVersion) ($(sw_vers -buildVersion)); libhao $(shasum -a 256 /usr/lib/hao/libhao.dylib 2>/dev/null | cut -c1-8)"
[ -x ramp ] || { echo "STOP: lipsește programul de test"; fin; }
s=$(date +%s); t 60 ./ramp > ramp.out 2> ramp.err; r=$?
echo "programul: $(sig $r) în $(( $(date +%s)-s )) s"
grep '^RAMP' ramp.out | sed 's/^RAMP /  /' | cut -c1-240
grep -a -i -E 'unrecognized|exception|abort' ramp.err | head -3 | cut -c1-200 | sed 's/^/  stderr: /'
echo "REZULTAT P7: $(grep '^RAMP REZULTAT' ramp.out | sed 's/^RAMP REZULTAT //')"
fin
EOF
{
echo "GG_VREME_P7 start $(date '+%F %T')"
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
"${SSH[@]}" 'rm -rf "$HOME/Developer/GG-VREME-P7" /tmp/gg-vreme-p7.txt /tmp/gg-vreme-p7-dovezi.tgz; mkdir -p "$HOME/Developer/GG-VREME-P7"' 2>&1
scp -q -o ControlPath="$CP" "$L/ramp" "$TARGET:Developer/GG-VREME-P7/ramp" || { echo "STOP: copierea a eșuat"; "${SSH[@]}" 'rm -rf "$HOME/Developer/GG-VREME-P7"'; exit 1; }
st=$(printf '%s' "$REMOTE" | "${SSH[@]}" 'cat > "$HOME/Developer/GG-VREME-P7/p7.sh"; nohup bash "$HOME/Developer/GG-VREME-P7/p7.sh" > /tmp/gg-vreme-p7.txt 2>&1 & echo "@@PID $!"' 2>&1)
RP=$(printf '%s\n' "$st" | sed -n 's/^@@PID \([0-9][0-9]*\)$/\1/p' | tail -1)
[ -n "$RP" ] || { echo "STOP: pornirea pe MacBook a eșuat: $st"; exit 1; }
echo "[$(date +%T)] pornit pe MacBook (pid $RP); aștept prima linie (maximum 30 s)"
ok=0; for i in 1 2 3 4 5 6; do sleep 5; "${SSH[@]}" 'grep -q "^VIATA_VP7" /tmp/gg-vreme-p7.txt 2>/dev/null' && { ok=1; break; }; done
if [ $ok = 0 ]; then
  echo "STOP: testul de viață a eșuat (fără prima linie în 30 s). Stare:"
  "${SSH[@]}" "ps -o pid,etime,stat,command -p $RP 2>&1 | cut -c1-200; head -c 600 /tmp/gg-vreme-p7.txt; kill -9 $RP 2>/dev/null; rm -rf \$HOME/Developer/GG-VREME-P7 /tmp/gg-vreme-p7.txt" 2>&1 | sed 's/^/    /'
  ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1; echo "GG_VREME_P7_END (eșuat la testul de viață)"; exit 1
fi
echo "[$(date +%T)] test de viață trecut"
n=0; fin=0; t0=$(date +%s); last=$t0; lp=$t0; fail=0; pas="(început)"
PULS='ps -axo pid=,ppid=,etime=,pcpu=,comm= | awk -v r='"$RP"' '"'"'{pp[$1]=$2; l[$1]=$0} END{for(p in pp){q=p; n=0; while(q!="" && q!=r && n<50){q=pp[q]; n++} if(q==r && p!=r) print l[p]}}'"'"' | awk '"'"'$5 !~ /(bash|sh|sleep|perl|ps|awk|date|sed|grep|tr|cut|wc|cat|tee)$/ {c=$5; sub(/.*\//,"",c); printf "%s %s %s%%; ", c, $3, $4}'"'"'; echo; uptime | sed "s/.*load averages*: *//"'
for i in $(seq 1 30); do
  sleep 5
  chunk=$("${SSH[@]}" "f=/tmp/gg-vreme-p7.txt; c=\$(wc -l < \$f 2>/dev/null | tr -d ' '); c=\${c:-0}; [ \$c -gt $n ] && sed -n \"$((n+1)),\${c}p\" \$f; echo \"@@C \$c\"; kill -0 $RP 2>/dev/null && echo '@@VIU 1' || echo '@@VIU 0'" 2>/dev/null) || { fail=$((fail+1)); [ $fail -ge 6 ] && echo "[$(date +%T)] ATENȚIE: SSH nu răspunde de $((fail*5)) s"; continue; }
  fail=0
  c=$(printf '%s\n' "$chunk" | sed -n 's/^@@C \([0-9][0-9]*\)$/\1/p' | tail -1); [ -n "$c" ] || continue
  new=$(printf '%s\n' "$chunk" | grep -v '^@@' | grep -v '^$'); [ -n "$new" ] && { printf '%s\n' "$new"; pas=$(printf '%s\n' "$new" | tail -1 | sed 's/^\[[0-9:]*\] *//' | cut -c1-90); }
  [ "$c" -gt "$n" ] && { n=$c; last=$(date +%s); lp=$last; }
  printf '%s\n' "$chunk" | grep -q GG_VP7_REMOTE_END && { fin=1; break; }
  if printf '%s\n' "$chunk" | grep -q '^@@VIU 0'; then
    sleep 2; rest=$("${SSH[@]}" "sed -n '$((n+1)),\$p' /tmp/gg-vreme-p7.txt" 2>/dev/null); [ -n "$rest" ] && printf '%s\n' "$rest"
    printf '%s\n' "$rest" | grep -q GG_VP7_REMOTE_END && { fin=1; break; }
    echo "[$(date +%T)] STOP: procesul de pe MacBook (pid $RP) nu mai există și n-a ajuns la final"; break
  fi
  now=$(date +%s)
  if [ $((now-last)) -ge 30 ] && [ $((now-lp)) -ge 30 ]; then lp=$now
    pl=$("${SSH[@]}" "$PULS" 2>/dev/null); act=$(printf '%s\n' "$pl" | sed -n 1p); ld=$(printf '%s\n' "$pl" | sed -n 2p)
    echo "[$(date +%T)] (puls) $(( (now-last)/60 ))m$(( (now-last)%60 ))s fără linii noi, total $(( (now-t0)/60 )) min | pas: $pas | activ: ${act:-nimic în afară de script} | load: ${ld:-?}"
  fi
done
[ $fin = 1 ] || echo "ATENȚIE: proba n-a terminat normal; ieșirea rămâne pe MacBook în /tmp/gg-vreme-p7.txt"
scp -q -o ControlPath="$CP" "$TARGET:/tmp/gg-vreme-p7-dovezi.tgz" "$EV" 2>/dev/null && echo "[$(date +%T)] dovezi copiate: $EV" || echo "[$(date +%T)] dovezi: nimic de copiat"
[ $fin = 1 ] && "${SSH[@]}" 'rm -f /tmp/gg-vreme-p7.txt /tmp/gg-vreme-p7-dovezi.tgz; ls -d "$HOME/Developer/GG-VREME-P7" /tmp/gg-vreme-p7.txt /tmp/gg-vreme-p7-dovezi.tgz 2>/dev/null || echo "curățare MacBook: ZERO LEFTOVERS"' 2>&1
ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1
echo "GG_VREME_P7_END $(date '+%F %T')"
} 2>&1 | tee "$OUT"
echo; echo "Raport: $OUT"; echo "Spune-mi „Gata”."

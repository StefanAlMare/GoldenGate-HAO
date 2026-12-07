#!/bin/bash
# GG-R37 — probă PRIVATĂ pe MacBook, nimic instalat.
# 1) Modulul B, probă largă: programe C, ObjC/Foundation, Swift/Foundation+concurență și fixture-ul SwiftUI (body-arm din R34),
#    rulate cu: hao instalat, stub privat fără unități, 7 unități + swift.thunks (B8), 7 unități + swift.thunks + thunks.thunks (B9), set complet.
# 2) Modulul C, WeatherKit: ce funcții sunt la WeatherKit+0x14049b (WeatherMenu) și +0xa45c8 (Weather), dacă unitatea e87ba82e le acoperă,
#    și un program arm64 care folosește WeatherKit (metadate generice Forecast<...>, serviciul meteo), comparat cu varianta nativă x86_64.
# Scrie doar în ~/Developer/GG-R37 (șters la final). Pe iMac păstrează doar raportul și GG-R37/wk-arm (pentru probe viitoare).
set -u
D="$HOME/Desktop/Golden/GG-SWIFT-CC-R5"; TARGET="${1:-gg-user@192.0.2.10}"
OUT="$D/Raport-R37-$(date +%Y%m%d-%H%M%S).txt"
IFT="$D/GG-R32/hao-if-497f126.tar.gz"; IFT_SHA=756160d6b10155d1621ce385b17f64137fed11e5bee9b6484384abff8df61fe0
CP="/tmp/gg-r37-%C"
SSH=(ssh -o ConnectTimeout=60 -o ServerAliveInterval=30 -o ServerAliveCountMax=40 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=60m "$TARGET")
read -r -d '' REMOTE <<'EOF'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
W="$HOME/Developer/GG-R37"; cd "$W" || exit 1
stop(){ echo "STOP: $1"; cd "$HOME"; rm -rf "$W"; echo GG_R37_REMOTE_END; exit 0; }
o=$(lsof -a -u "$(id -un)" -d cwd -Fpn 2>/dev/null | awk '/^p/{p=substr($0,2)} /^n/ && (index($0,"/Developer/GG-Build-Regresie") || index($0,"/Developer/GG-R3") || index($0,"/Developer/GG-MODA")){print p}' | sort -u | tr '\n' ' ')
[ -n "$o" ] && kill -9 $o 2>/dev/null; echo "curățare la start: procese rămase oprite: ${o:-niciunul}"
t(){ perl -e 'my $s=shift; my $p=fork; if(!$p){setpgrp(0,0); exec @ARGV or exit 127} $SIG{ALRM}=sub{kill "KILL",-$p; exit 124}; alarm $s; waitpid $p,0; my $r=$?; exit(($r & 127) ? 128+($r & 127) : $r>>8)' "$@"; }
R="$HOME/Developer/GG-RECON-R1"; S="$R/source"; P="$R/private"
SDK=$(ls -d /Library/Developer/CommandLineTools/SDKs/MacOSX27*.sdk 2>/dev/null | tail -1)
PY=""; for p in /opt/local/bin/python3.14 /opt/local/bin/python3; do [ -x "$p" ] && { PY=$p; break; }; done
CACHE=/System/Volumes/Preboot/Cryptexes/OS/System/Library/dyld
for f in "$S/tools/hao-embed" "$P/hao-stub" "$P/libhao.dylib" "$P/libhao_identity.dylib" "$P/front/stub.o" "$SDK"; do [ -e "$f" ] || stop "lipsește $f"; done
[ -n "$PY" ] || stop "lipsește python3 MacPorts (necesar pentru hao-embed)"
echo "start $(date +%T); libhao instalat $(shasum -a 256 /usr/lib/hao/libhao.dylib | cut -c1-8), privat $(shasum -a 256 $P/libhao.dylib | cut -c1-8); load: $(uptime | sed 's/.*load/load/')"
mkdir -p if-full if-async prog && tar xzf hao-if.tar.gz -C if-full && mv if-full/async-contract.json if-full/libhao_async_contract.dylib if-async/ && mv if-full/if if-units && rmdir if-full
echo "unități în setul complet: $(ls if-units | wc -l | tr -d ' ')"
emb(){ ( cd "$S" && $PY tools/hao-embed --stub "$P/hao-stub" --host-test --translate --x86-cache "$CACHE" -o "$W/prog/$1" "$2" ) > "$W/emb-$1.log" 2>&1; [ -x "$W/prog/$1" ] && echo "  încorporat privat: $1" || { echo "  hao-embed $1 a eșuat:"; tail -4 "$W/emb-$1.log" | cut -c1-200 | sed 's/^/    /'; false; }; }
sig(){ case $1 in 124) echo "TIMEOUT";; 13[0-9]|14[0-9]) echo "semnal $(( $1-128 ))";; *) echo "rc=$1";; esac; }
U7="0ce597f8a4db3f90a7248147a168bd48 3825ddec72013b968fe9ab77c58742cf 49108603ba403392aba48e7815296603 54f671eeb22d3f02930c2cc027116e14 710e7a8a45ae3a1ead5fbaac223c3dee a56d71461c963bb99fe47fa8b6a66c69 e6ffda98360b399e801cfb42cba208d6"
WKU=e87ba82e89d6375fa93b64bde904a68d
mk(){ d=$1; shift; mkdir -p $d; for u in $U7; do cp if-units/$u $d/ || stop "lipsește unitatea $u"; done; for x in "$@"; do cp "if-units/$x" $d/ || stop "lipsește $x"; done; }
mk dB8 swift.thunks; mk dB9 swift.thunks thunks.thunks; mk dB9W swift.thunks thunks.thunks $WKU
# compilare în fundal cu semn de viață la fiecare minut
comp(){ n=$1; shift; s=$(date +%s); t 1800 "$@" > comp-$n.log 2>&1 & k=$!
  while kill -0 $k 2>/dev/null; do sleep 20; kill -0 $k 2>/dev/null && [ $(( ($(date +%s)-s) % 60 )) -lt 20 ] && echo "  compilare $n în curs: $(( ($(date +%s)-s)/60 )) min (maximum 30)"; done
  wait $k; r=$?; echo "  compilare $n: $(sig $r) în $(( $(date +%s)-s )) s"; [ $r = 0 ] || grep -m3 -i 'error' comp-$n.log | cut -c1-220 | sed 's/^/    /'; return $r; }

cat > c.c <<'X'
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <pthread.h>
#include <math.h>
static int cmp(const void*a,const void*b){return *(const int*)a-*(const int*)b;}
static void* th(void*a){ return (void*)((long)a*2); }
int main(void){ int ok=0; char b[64]; void*r=0; pthread_t t; int v[5]={5,3,9,1,7}; char*m;
 snprintf(b,sizeof b,"%d-%.2f-%s",42,3.14159,"x"); if(!strcmp(b,"42-3.14-x")) ok++;
 qsort(v,5,sizeof(int),cmp); if(v[0]==1&&v[4]==9) ok++;
 if(fabs(strtod("2.5e3",0)-2500.0)<1e-9) ok++;
 m=malloc(1<<20); if(m){ memset(m,7,1<<20); if(m[12345]==7) ok++; free(m); }
 if(!pthread_create(&t,0,th,(void*)21)&&!pthread_join(t,&r)&&(long)r==42) ok++;
 if(fabs(sqrt(2.0)*sqrt(2.0)-2.0)<1e-12) ok++;
 printf("GG_OK %d/6\n",ok); return ok==6?0:1; }
X
cat > o.m <<'X'
#import <Foundation/Foundation.h>
int main(void){ @autoreleasepool{ int ok=0;
 NSString*s=[NSString stringWithFormat:@"%d-%@-%.1f",7,@"ab",2.5]; if([s isEqualToString:@"7-ab-2.5"]) ok++;
 NSArray*a=[@[@3,@1,@2] sortedArrayUsingSelector:@selector(compare:)]; if([a[0] intValue]==1) ok++;
 NSData*j=[NSJSONSerialization dataWithJSONObject:@{@"k":@[@1,@2]} options:0 error:nil]; NSDictionary*o=j?[NSJSONSerialization JSONObjectWithData:j options:0 error:nil]:nil; if([o[@"k"] count]==2) ok++;
 NSDateFormatter*f=[NSDateFormatter new]; f.dateFormat=@"yyyy"; f.timeZone=[NSTimeZone timeZoneWithName:@"UTC"]; if([[f stringFromDate:[NSDate dateWithTimeIntervalSince1970:0]] isEqualToString:@"1970"]) ok++;
 dispatch_semaphore_t sem=dispatch_semaphore_create(0); __block int x=0; dispatch_async(dispatch_get_global_queue(0,0),^{x=5;dispatch_semaphore_signal(sem);}); dispatch_semaphore_wait(sem,dispatch_time(DISPATCH_TIME_NOW,10*NSEC_PER_SEC)); if(x==5) ok++;
 NSMutableDictionary*d=[NSMutableDictionary dictionary]; for(int i=0;i<1000;i++) d[@(i)]=[@(i) stringValue]; if(d.count==1000&&[d[@500] isEqualToString:@"500"]) ok++;
 NSURL*u=[NSURL URLWithString:@"https://example.com/a?b=c"]; if([u.host isEqualToString:@"example.com"]) ok++;
 printf("GG_OK %d/7\n",ok); return ok==7?0:1; }}
X
cat > sw.swift <<'X'
import Foundation
struct P: Codable, Equatable { var a: Int; var b: String; var c: [Double]; var d: Date? }
@main struct M { static func main() async {
  var ok = 0; let n = 9
  let p = P(a: 1, b: "x", c: [1.5, 2.5], d: nil)
  if let data = try? JSONEncoder().encode(p), let q = try? JSONDecoder().decode(P.self, from: data), q == p { ok += 1 }
  let s = (1...100).map { String($0) }.joined(separator: ","); if s.count == 291 { ok += 1 }
  var dict = [String: Int](); for i in 0..<1000 { dict["k\(i)"] = i }; if dict["k500"] == 500 { ok += 1 }
  let m = Measurement(value: 10, unit: UnitLength.kilometers).converted(to: .meters); if abs(m.value - 10000) < 1e-9 { ok += 1 }
  let f = DateFormatter(); f.dateFormat = "yyyy"; f.timeZone = TimeZone(identifier: "UTC"); if f.string(from: Date(timeIntervalSince1970: 0)) == "1970" { ok += 1 }
  let t = Task { () -> Int in try? await Task.sleep(nanoseconds: 10_000_000); return 7 }; if await t.value == 7 { ok += 1 }
  let sum = await withTaskGroup(of: Int.self) { g -> Int in for i in 1...10 { g.addTask { i * i } }; var r = 0; for await v in g { r += v }; return r }; if sum == 385 { ok += 1 }
  let opt: Data? = nil; if opt == nil, Optional(Data([1, 2, 3]))?.count == 3 { ok += 1 }
  if URL(string: "https://example.com/a?b=c")?.host == "example.com" { ok += 1 }
  print("GG_OK \(ok)/\(n)"); exit(ok == n ? 0 : 1)
} }
X
cat > wk.swift <<'X'
import Foundation
import WeatherKit
import CoreLocation
@main struct M { static func main() async {
  print("WK_BEGIN"); fflush(stdout)
  print("WK_META \(Forecast<DayWeather>.self) \(Forecast<HourWeather>.self) \(Forecast<MinuteWeather>.self)"); fflush(stdout)
  print("WK_ENUM \(WeatherCondition.clear.description) \(MoonPhase.full) \(Precipitation.rain)"); fflush(stdout)
  let svc = WeatherService.shared; print("WK_SERVICE \(type(of: svc))"); fflush(stdout)
  do { let a = try await svc.attribution; print("WK_ATTR ok \(a.serviceName)") } catch { print("WK_ATTR eroare \(String(String(describing: error).prefix(160)))") }
  fflush(stdout)
  do {
    let w = try await svc.weather(for: CLLocation(latitude: 44.43, longitude: 26.10))
    print("WK_WEATHER ok \(w.currentWeather.temperature) zile=\(w.dailyForecast.forecast.count)")
    if let d = w.dailyForecast.forecast.first { print("WK_DAY \(d.highTemperature) \(d.lowTemperature) \(d.condition)") }
  } catch { print("WK_WEATHER eroare \(String(String(describing: error).prefix(160)))") }
  print("WK_END"); fflush(stdout); exit(0)
} }
X
cat > wkaddr.c <<'X'
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>
#include <dlfcn.h>
#include <mach-o/dyld.h>
int main(int c,char**v){ const char*p="/System/Library/Frameworks/WeatherKit.framework/Versions/A/WeatherKit"; const struct mach_header*h=0; uint32_t i; int k;
 if(!dlopen(p,RTLD_LAZY)){ printf("dlopen: %s\n",dlerror()); return 1; }
 for(i=0;i<_dyld_image_count();i++){ const char*n=_dyld_get_image_name(i); if(n&&!strcmp(n,p)){ h=_dyld_get_image_header(i); break; } }
 if(!h){ puts("ADDR imaginea WeatherKit nu e încărcată"); return 1; }
 for(k=1;k<c;k++){ unsigned long off=strtoul(v[k],0,16); Dl_info d; memset(&d,0,sizeof d);
  if(dladdr((const char*)h+off,&d)&&d.dli_sname) printf("ADDR %s %s +0x%lx\n",v[k],d.dli_sname,(unsigned long)((const char*)h+off-(const char*)d.dli_saddr));
  else printf("ADDR %s (fără simbol exportat)\n",v[k]); }
 return 0; }
X

echo; echo "=== 1. compilare (arm64 pentru HAO; wk și nativ x86_64 ca martor)"
/usr/bin/clang -arch arm64 -isysroot "$SDK" c.c -o c-arm > comp-c.log 2>&1 && echo "  c: compilat" || { echo "  c: compilare eșuată"; head -3 comp-c.log | sed 's/^/    /'; }
/usr/bin/clang -arch arm64 -isysroot "$SDK" -fobjc-arc -framework Foundation o.m -o objc-arm > comp-objc.log 2>&1 && echo "  objc: compilat" || { echo "  objc: compilare eșuată"; head -3 comp-objc.log | sed 's/^/    /'; }
/usr/bin/clang -arch x86_64 -isysroot "$SDK" wkaddr.c -o wkaddr > comp-wkaddr.log 2>&1 || { echo "  wkaddr: compilare eșuată"; head -3 comp-wkaddr.log | sed 's/^/    /'; }
comp sw /usr/bin/swiftc -target arm64-apple-macos27.0 -sdk "$SDK" -swift-version 5 -parse-as-library -Onone sw.swift -o sw-arm
comp wk /usr/bin/swiftc -target arm64-apple-macos27.0 -sdk "$SDK" -swift-version 5 -parse-as-library -Onone wk.swift -o wk-arm
[ -x wk-arm ] && comp wk-x86 /usr/bin/swiftc -target x86_64-apple-macos27.0 -sdk "$SDK" -swift-version 5 -parse-as-library -Onone wk.swift -o wk-x86
cp body-arm.in body-arm && chmod +x body-arm
[ -x wk-arm ] && cp wk-arm /tmp/gg-r37-wk-arm
for p in c objc sw body wk; do [ -x $p-arm ] && emb $p "$W/$p-arm"; done

echo; echo "=== 2. modulul B: proba largă (instalat / fără unități / B8 / B9 / set complet)"
res(){ case $1 in body) echo "pași $(grep -c GG_BODY_STEP $2.out)/37, complet $(grep -c GG_BODY_COMPLETE $2.out)";;
  wk) echo "ultimul: $(grep '^WK_' $2.out | tail -1 | cut -c1-120)";; *) echo "$(grep -m1 '^GG_OK' $2.out || echo 'GG_OK lipsă')";; esac; }
run(){ p=$1; c=$2; shift 2; n=$p-$c; s=$(date +%s); t 90 env "$@" > $n.out 2> $n.err; r=$?
  echo "--- $p / $c: $(sig $r) în $(( $(date +%s)-s )) s; $(res $p $n); unități $(grep -c -i 'interface unit ' $n.err); refuzuri $(grep -c 'hao-refusal' $n.err)"
  grep -m2 'hao-refusal' $n.err | grep -o 'key="[^"]*" reason="[^"]*"' | cut -c1-200 | sed 's/^/    refuz: /'
  [ $r = 0 ] || [ $r = 1 ] || grep -h -i -E 'fatal|abort|host fault|guest fault|signal|SIGSEGV|SIGBUS' $n.err | grep -v 'function-pointer slots' | tail -2 | cut -c1-220 | sed 's/^/    /'; }
for p in c objc sw body; do
  [ -x prog/$p ] || { echo "--- $p: lipsește (compilare sau încorporare eșuată)"; continue; }
  run $p instalat ./$p-arm
  run $p fara HAO_VERBOSE=1 prog/$p
  run $p B8 HAO_VERBOSE=1 HAO_IF_DIR=$W/dB8 prog/$p
  run $p B9 HAO_VERBOSE=1 HAO_IF_DIR=$W/dB9 prog/$p
  run $p complet HAO_VERBOSE=1 HAO_IF_DIR=$W/if-units prog/$p
done

echo; echo "=== 3. modulul C: WeatherKit"
if [ -x wkaddr ]; then
  ./wkaddr 14049b a45c8 > wkaddr.out 2>&1; sed 's/^/  /' wkaddr.out
  for sym in $(awk '/^ADDR/ && $4 ~ /^[+]0x/ {print $3}' wkaddr.out); do
    echo "  $sym: în unitatea WeatherKit $WKU: $(grep -a -c -F "_$sym" if-units/$WKU); în alte unități: $(grep -a -l -F "_$sym" if-units/* 2>/dev/null | grep -v $WKU | wc -l | tr -d ' ')"
  done
fi
echo "  înregistrări în unitatea WeatherKit: $(strings -n 6 if-units/$WKU | grep -c '^_\$s10WeatherKit') simboluri WeatherKit"
if [ -x wk-x86 ]; then s=$(date +%s); t 90 ./wk-x86 > wk-nativ.out 2> wk-nativ.err; r=$?
  echo "--- wk / nativ x86_64 (martor): $(sig $r) în $(( $(date +%s)-s )) s"; grep '^WK_' wk-nativ.out | cut -c1-200 | sed 's/^/    /'; fi
if [ -x prog/wk ]; then
  for c in instalat fara B9 B9W complet complet-async; do
    case $c in instalat) run wk $c ./wk-arm;; fara) run wk $c HAO_VERBOSE=1 prog/wk;; B9) run wk $c HAO_VERBOSE=1 HAO_IF_DIR=$W/dB9 prog/wk;;
      B9W) run wk $c HAO_VERBOSE=1 HAO_IF_DIR=$W/dB9W prog/wk;; complet) run wk $c HAO_VERBOSE=1 HAO_IF_DIR=$W/if-units prog/wk;;
      complet-async) run wk $c HAO_VERBOSE=1 HAO_IF_DIR=$W/if-units HAO_ASYNC_CONTRACT_LIBRARY=$W/if-async/libhao_async_contract.dylib prog/wk;; esac
    grep '^WK_' wk-$c.out | cut -c1-200 | sed 's/^/    /'
  done
  echo "  unități încărcate de wk cu setul complet (în afară de B9W):"
  grep -i 'interface unit ' wk-complet.err | grep -o 'if-units/[0-9a-fA-F]\{32\} ([^)]*)' | sort -u > wk-u.txt
  for u in $U7 $WKU; do grep -v "$u" wk-u.txt > wk-u2.txt; mv wk-u2.txt wk-u.txt; done
  sed 's#if-units/##; s/^/    /' wk-u.txt; echo "    total: $(wc -l < wk-u.txt | tr -d ' ')"
fi

echo; echo "REZULTAT R37 (sfârșit $(date +%T))"
cd "$HOME"; rm -rf "$W"; echo GG_R37_REMOTE_END
EOF
{
echo "GG_R37 start $(date '+%F %T')"
[ "$(shasum -a 256 "$IFT" | cut -c1-64)" = "$IFT_SHA" ] || { echo "STOP: arhiva unităților nu are hash-ul așteptat"; exit 1; }
BA="$D/GG-R34/body-arm"; [ -x "$BA" ] || { echo "STOP: lipsește $BA (din R34)"; exit 1; }
"${SSH[@]}" 'rm -rf "$HOME/Developer/GG-R37" /tmp/gg-r37.txt /tmp/gg-r37-wk-arm; mkdir -p "$HOME/Developer/GG-R37"' 2>&1
scp -q -o ControlPath="$CP" "$IFT" "$TARGET:Developer/GG-R37/hao-if.tar.gz" && scp -q -o ControlPath="$CP" "$BA" "$TARGET:Developer/GG-R37/body-arm.in" || { echo "STOP: copierea pe MacBook a eșuat"; exit 1; }
printf '%s' "$REMOTE" | "${SSH[@]}" 'cat > "$HOME/Developer/GG-R37/r37.sh"; nohup bash "$HOME/Developer/GG-R37/r37.sh" > /tmp/gg-r37.txt 2>&1 & echo "pornit pe MacBook (pid $!); progresul apare mai jos"' 2>&1
n=0; fin=0
for i in $(seq 1 360); do
  sleep 10
  chunk=$("${SSH[@]}" "f=/tmp/gg-r37.txt; c=\$(wc -l < \$f 2>/dev/null | tr -d ' '); c=\${c:-0}; [ \$c -gt $n ] && sed -n \"$((n+1)),\${c}p\" \$f; echo \"@@C \$c\"" 2>/dev/null) || continue
  c=$(printf '%s\n' "$chunk" | sed -n 's/^@@C \([0-9][0-9]*\)$/\1/p' | tail -1); [ -n "$c" ] || continue
  printf '%s\n' "$chunk" | grep -v '^@@C ' | grep -v '^$' ; [ "$c" -gt "$n" ] && n=$c
  printf '%s\n' "$chunk" | grep -q GG_R37_REMOTE_END && { fin=1; break; }
done
[ $fin = 1 ] || echo "ATENȚIE: R37 n-a terminat în 60 de minute; rulează încă pe MacBook (/tmp/gg-r37.txt)"
mkdir -p "$D/GG-R37" && scp -q -o ControlPath="$CP" "$TARGET:/tmp/gg-r37-wk-arm" "$D/GG-R37/wk-arm" 2>/dev/null && echo "wk-arm salvat pe iMac în GG-R37 (pentru probe viitoare, fără recompilare)"
[ $fin = 1 ] && "${SSH[@]}" 'rm -f /tmp/gg-r37.txt /tmp/gg-r37-wk-arm' 2>&1
ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1
echo "GG_R37_END"
} 2>&1 | tee "$OUT"
echo; echo "Raport: $OUT"; echo "Spune-mi „Gata”."

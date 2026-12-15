echo "=== pas 0s: SwiftPM pe lansatorul instalat (identitatea r5k; ≈5–10 min, maximum 40; martorul: același lansator cu r5j în S18, SPM-R4 și SPM-R5)"
# xfind rulează și în shell-ul de login al MacBook-ului (zsh sau bash), deci fără construcții doar-bash (aceeași ca în GG-SPM-R4/R5)
read -r -d '' XFIND <<'XF'
xok(){ [ -x "$1/Contents/Developer/usr/bin/xcodebuild" ] && [ -x "$1/Contents/Developer/Toolchains/XcodeDefault.xctoolchain/usr/bin/swift" ]; }
xfind(){
  for a in "$HOME/Library/Application Support/GoldenGate/Xcode-Real/Xcode-27.2.app" "/Applications/Xcode-27.2.app"; do xok "$a" && { echo "$a"; return 0; }; done
  xs=$(xcode-select -p 2>/dev/null)
  if [ -n "$xs" ] && [ -x "$xs/usr/bin/xcodebuild" ]; then
    rp=$(perl -MCwd -e 'print Cwd::abs_path($ARGV[0])' "$xs/usr/bin/xcodebuild" 2>/dev/null); a=${rp%/Contents/Developer/usr/bin/xcodebuild}
    [ -n "$rp" ] && [ "$a" != "$rp" ] && xok "$a" && { echo "$a"; return 0; }
  fi
  return 1; }
xver(){ perl -0ne 'print $1 if /CFBundleShortVersionString<\/key>\s*<string>([^<]*)/' "$1/Contents/version.plist" 2>/dev/null; }
XF
read -r -d '' SREM <<'EOF'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
W="$HOME/Developer/GG-S19S"
echo "VIATA_S19S $(date '+%F %T') pid $$"
cd "$W" || { echo "STOP: nu pot intra în $W"; echo GG_S19S_REMOTE_END; exit 1; }
exec > >(while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done) 2>&1
touch "$W/t0"; chmod 755 "$W/idprobe3" "$W/cprobe" 2>/dev/null
t(){ perl -e 'my $s=shift; my $p=fork; if(!$p){setpgrp(0,0); exec @ARGV or exit 127} $SIG{ALRM}=sub{kill "KILL",-$p; exit 124}; alarm $s; waitpid $p,0; my $r=$?; exit(($r & 127) ? 128+($r & 127) : $r>>8)' "$@"; }
flt(){ grep -a -v -E '^(hao-swift-audit|GG_E_R[0-9]+_ABI|GG_KEPLER|hao: unresolved import|hao\[[^]]*\] *Swift value (survey|report))|Swift value report-only'; }
# căile pe care SwiftPM/xcodebuild le pot crea; se șterg la final doar cele care NU existau acum
CAND="$HOME/Library/Caches/org.swift.swiftpm $HOME/Library/org.swift.swiftpm $HOME/.swiftpm $HOME/Library/Caches/com.apple.dt.xcodebuild $HOME/Library/Developer/Xcode/DerivedData"
NOI=""; for c in $CAND; do [ -e "$c" ] || NOI="$NOI $c"; done
mine(){ for p in $(pgrep -f 'XcodeDefault.xctoolchain|Xcode-27.2.app|GG-S19S/(idprobe3|cprobe|T/|P15|PDEF)' 2>/dev/null); do [ "$p" = $$ ] && continue; d=$(lsof -a -p $p -d cwd -Fn 2>/dev/null | sed -n 's/^n//p'); case "$d" in "$W"|"$W"/*) echo $p;; esac; done; }
clean(){ for p in $(mine); do kill -9 $p 2>/dev/null; done; sleep 1; r=$(mine | tr '\n' ' '); [ -z "${r// /}" ] || echo "  ATENȚIE rămas: $r"; }
fin_r(){ cd "$W"; clean
  for c in $NOI; do [ -e "$c" ] && { rm -rf "$c"; echo "  șters (creat acum): ${c#$HOME/}"; }; done
  DD="$HOME/Library/Developer/Xcode/DerivedData"; [ -d "$DD" ] && find "$DD" -maxdepth 1 -name 'ggpkg-*' -newer "$W/t0" -print 2>/dev/null | while read -r d; do rm -rf "$d"; echo "  șters (creat acum): DerivedData/${d##*/}"; done
  TD=$(getconf DARWIN_USER_TEMP_DIR 2>/dev/null); [ -n "$TD" ] && [ -d "$TD" ] && find "$TD" -maxdepth 1 -name 'ResultBundle_*.xcresult' -newer "$W/t0" -print 2>/dev/null | while read -r d; do rm -rf "$d"; echo "  șters (creat acum): ${d##*/}"; done
  cd "$HOME"; rm -rf "$W"
  rest=$(pgrep -fl 'Contents/Developer/(usr/bin/xcodebuild|Toolchains)|SWBBuildService' 2>/dev/null | cut -c1-160 | head -5)
  [ -n "$rest" ] && { echo "  INFO procese Xcode încă vii (nu le opresc, pot fi ale lui Alex):"; echo "$rest" | sed 's/^/    /'; }
  echo GG_S19S_REMOTE_END; exit 0; }
XAPP=$(xfind) || { for k in T L X S; do echo "REZ $k FAIL nu găsesc Xcode pe MacBook (Xcode-Real, /Applications/Xcode-27.2.app, xcode-select)"; done; fin_r; }
DEV="$XAPP/Contents/Developer"; XT="$DEV/Toolchains/XcodeDefault.xctoolchain"; TC="$XT/usr/bin"; XB="$DEV/usr/bin/xcodebuild"
SDK="$DEV/Platforms/MacOSX.platform/Developer/SDKs/MacOSX27.2.sdk"; [ -d "$SDK" ] || SDK="$DEV/Platforms/MacOSX.platform/Developer/SDKs/MacOSX.sdk"
# folosire naturală: fără DEVELOPER_DIR, SDKROOT sau alte ocolișuri (xcode-select arată deja Xcode)
unset DEVELOPER_DIR SDKROOT CCC_OVERRIDE_OPTIONS SWIFT_EXEC SWIFT_DRIVER_SWIFT_EXEC SWIFT_DRIVER_SWIFT_FRONTEND_EXEC
lu(){ sed "s|$W|<lucru>|g; s|$DEV|<Xcode>|g"; }
echo "  Xcode: $(xver "$XAPP") ($(echo "$XAPP" | lu)); xcode-select -p: $(xcode-select -p 2>&1 | lu)"

if [ -x "$W/idprobe3" ] && [ -x "$W/cprobe" ]; then
  echo "== B ce identitate încarcă un program pornit prin lansatorul instalat (lsof, cât sonda doarme)"
  /usr/libexec/hao -- "$W/idprobe3" dorm < /dev/null > "$W/B.out" 2>&1 & bp=$!
  : > "$W/B.lib"; i=0
  while kill -0 $bp 2>/dev/null && [ $i -lt 40 ]; do lsof -p $bp -Fn 2>/dev/null | sed -n 's/^n//p' | grep 'libhao_identity' | sort -u > "$W/B.lib"; [ -s "$W/B.lib" ] && break; sleep 0.5; i=$((i+1)); done
  i=0; while kill -0 $bp 2>/dev/null && [ $i -lt 60 ]; do sleep 0.5; i=$((i+1)); done; kill -9 $bp 2>/dev/null; wait $bp 2>/dev/null
  bl=$(cat "$W/B.lib"); bs=$(shasum -a 256 /usr/lib/hao/libhao_identity.dylib | cut -c1-8)
  echo "  bibliotecile de identitate ale procesului: ${bl:-niciuna văzută}; /usr/lib/hao/libhao_identity.dylib pe disc: $bs"
  if [ "$(grep -c . "$W/B.lib")" = 1 ] && grep -q '/usr/lib/hao/libhao_identity\.dylib$' "$W/B.lib"; then echo "REZ B PASS programul pornit prin /usr/libexec/hao încarcă /usr/lib/hao/libhao_identity.dylib (pe disc $bs, comparat cu r5k la pasul 0): comutatorul onorat"
  elif [ -z "$bl" ]; then echo "REZ B NV lsof nu arată bibliotecile procesului (identitatea încărcată se vede doar prin sharingd și prin I)"
  else echo "REZ B FAIL procesul încarcă altă identitate: $bl"; fi

  echo "== I sonda Swift (Foundation) pe ruta de sistem: ce vede CoreFoundation (S18 cu r5j: DIFERIT direct și prin „hao --”)"
  t 120 "$W/idprobe3" < /dev/null > "$W/Is.out" 2>&1; echo "  [direct] rc=$?"; grep -a '^IDSONDA3' "$W/Is.out" | lu | cut -c1-260 | sed 's/^/    /'
  t 120 /usr/libexec/hao -- "$W/idprobe3" < /dev/null > "$W/Ix.out" 2>&1; echo "  [/usr/libexec/hao --] rc=$?"; grep -a '^IDSONDA3' "$W/Ix.out" | lu | cut -c1-260 | sed 's/^/    /'
  vs=$(grep -a -c 'VERDICT=LA_FEL' "$W/Is.out"); vx=$(grep -a -c 'VERDICT=LA_FEL' "$W/Ix.out")
  pn=$(sed -n 's/^IDSONDA3 A_processName=//p' "$W/Is.out" | head -1)
  if [ "$vs" = 1 ] && [ "$vx" = 1 ]; then echo "REZ I PASS Bundle.main, _CFProcessPath și numele procesului = programul, direct și prin „hao --” (numele: ${pn:-?}; în S18: /usr/libexec/hao și „hao”)"
  else echo "REZ I FAIL CoreFoundation tot nu vede programul (LA_FEL direct=$vs, prin hao=$vx)"; fi
  cs=$(sed -n 's/^IDSONDA3 csflags=//p' "$W/Is.out" | head -1); dr=$(sed -n 's/^IDSONDA3 dyld_process_is_restricted=//p' "$W/Is.out" | head -1)
  if [ "$cs" = 0x26010801 ] && [ "$dr" = true ]; then echo "REZ R PASS lansatorul rămâne restricționat ca în S18 (csflags $cs, dyld_process_is_restricted $dr): reparația nu relaxează nicio protecție"
  else echo "REZ R INFO steagurile procesului: csflags ${cs:-?}, dyld_process_is_restricted ${dr:-?} (în S18: 0x26010801, true)"; fi

  echo "== C program C fără CoreFoundation, apoi cu CoreFoundation încărcat târziu (dlopen)"
  t 60 "$W/cprobe" < /dev/null > "$W/C0.out" 2>&1; c0=$?; echo "  [fără CoreFoundation] rc=$c0 $(head -1 "$W/C0.out" | cut -c1-80)"
  t 60 "$W/cprobe" cf < /dev/null > "$W/C1.out" 2>&1; echo "  [cu CoreFoundation] rc=$?"; grep -a '^CPROBE' "$W/C1.out" | lu | cut -c1-260 | sed 's/^/    /'
  cpre=$(sed -n 's/^CPROBE cf_inainte=//p' "$W/C1.out" | head -1)
  if grep -a -q '^GG_C_OK' "$W/C0.out" && grep -a -q 'VERDICT=LA_FEL' "$W/C1.out"; then echo "REZ C PASS programul fără CoreFoundation rulează neschimbat; cu CoreFoundation încărcat târziu pachetul principal = programul ($([ "$cpre" = nu ] && echo 'a lucrat cârligul de după dlopen' || echo 'CoreFoundation era deja încărcat: a lucrat scrierea de la pornire'))"
  else echo "REZ C FAIL fără CoreFoundation: $(head -c 80 "$W/C0.out" | tr '\n' ' '); cu CoreFoundation: $(sed -n 's/^CPROBE VERDICT=//p' "$W/C1.out" | head -1)"; fi
else for k in B I C; do echo "REZ $k NV sondele arm64 nu au fost compilate pe iMac"; done; fi

echo "== T unde își caută swiftc uneltele, fără DEVELOPER_DIR și fără -tools-directory (S18: CommandLineTools)"
mkdir -p "$W/T"; printf 'print("GG_SWIFTC_OK")\n' > "$W/T/m.swift"; cd "$W/T"
rr(){ grep -a -m1 '"runtimeResourcePath"' "$1" | sed 's/.*: *"//; s/".*//' | lu; }
t 240 "$TC/swiftc" -print-target-info -target x86_64-apple-macos12.0 < /dev/null > "$W/T0.out" 2>&1; echo "  rc=$? runtimeResourcePath: $(rr "$W/T0.out")"
[ -n "$(rr "$W/T0.out")" ] || flt < "$W/T0.out" | tail -3 | cut -c1-200 | lu | sed 's/^/    /'
case "$(rr "$W/T0.out")" in "<Xcode>/Toolchains/XcodeDefault.xctoolchain/usr/lib/swift") echo "REZ T PASS swiftc își găsește singur bibliotecile Swift din Xcode";;
  *CommandLineTools*) echo "REZ T FAIL swiftc tot cade pe CommandLineTools";; *) echo "REZ T FAIL runtimeResourcePath: $(rr "$W/T0.out")";; esac
clean

echo "== L legarea directă x86_64, ținta macOS 12, fără ajutor (S18: 300 s fără rezultat; max 400 s)"
s=$(date +%s); t 400 "$TC/swiftc" -target x86_64-apple-macos12.0 -sdk "$SDK" m.swift -o L0 < /dev/null > "$W/L0.out" 2>&1; rc=$?
o=""; [ -x "$W/T/L0" ] && o=$(t 30 "$W/T/L0" 2>&1 | flt | head -1)
echo "  rc=$rc ($(( $(date +%s)-s )) s) -> ${o:-fără program}"; flt < "$W/L0.out" | grep -a -i -E 'Compatibility|missing required|ignoring file|error' | sort -u | head -3 | cut -c1-220 | lu | sed 's/^/    /'
[ "$o" = GG_SWIFTC_OK ] && echo "REZ L PASS programul x86_64 se leagă cu bibliotecile Swift din Xcode și rulează (GG_SWIFTC_OK)" || echo "REZ L FAIL legarea x86_64 fără ajutor tot cade (rc=$rc)"
clean; cd "$W"

mk(){ mkdir -p "$W/$1/Sources/ggpkg"; printf '// swift-tools-version:6.0\nimport PackageDescription\nlet package = Package(name: "ggpkg"%s, targets: [ .executableTarget(name: "ggpkg") ])\n' "$2" > "$W/$1/Package.swift"
  printf 'print("GG_PKG_OK")\n' > "$W/$1/Sources/ggpkg/main.swift"; }
mk P15 ', platforms: [.macOS(.v15)]'; mk PDEF ''
prod(){ find "$1/.build" -type f -name ggpkg -perm -u+x 2>/dev/null | grep -v -e "\.dSYM" -e "\.build/checkouts" | head -1; }

echo "== X xcodebuild -resolvePackageDependencies (S18: rc 74, „hao: error … unableToFind(tool: swift)”; max 300 s)"
cd "$W/P15"; s=$(date +%s); t 300 "$XB" -resolvePackageDependencies -scheme ggpkg < /dev/null > "$W/X.out" 2>&1; rc=$?
pn(){ flt < "$W/X.out" | grep -a -c -E "(^|[] ])$1(: error:|\[[0-9]+:[0-9]+\])"; }
xu=$(grep -a -c 'unableToFind' "$W/X.out")
echo "  rc=$rc ($(( $(date +%s)-s )) s); unableToFind ×$xu; numele procesului în mesaje: „hao” ×$(pn hao), „xcodebuild” ×$(pn xcodebuild)"
flt < "$W/X.out" | grep -a -i -E 'error|resolved' | sort -u | head -4 | cut -c1-260 | lu | sed 's/^/    /'
if [ "$rc" = 0 ] && [ "$xu" = 0 ]; then echo "REZ X PASS xcodebuild rezolvă pachetul (rc 0, fără unableToFind)"; else echo "REZ X FAIL rc=$rc, unableToFind ×$xu"; fi
clean

echo "== S swift build --arch x86_64, pachet fără platforms, fără -Xswiftc -tools-directory (R3: cădea la bibliotecile de compatibilitate; max 600 s)"
cd "$W/PDEF"; s=$(date +%s); t 600 "$TC/swift" build --arch x86_64 < /dev/null > "$W/S.out" 2>&1; rc=$?
echo "  rc=$rc ($(( $(date +%s)-s )) s)$([ $rc = 124 ] && echo ' TIMEOUT')"; flt < "$W/S.out" | tail -4 | cut -c1-300 | lu | sed 's/^/    /'
flt < "$W/S.out" | grep -a -i -E 'Compatibility|missing required architecture|ignoring file|Undefined symbols' | sort -u | head -4 | cut -c1-300 | lu | sed 's/^/    /'
pf=$(prod "$W/PDEF"); po=""; [ -n "$pf" ] && [ -x "$pf" ] && po=$(t 60 "$pf" 2>&1 | flt | head -1 | cut -c1-80)
echo "  produs: ${po:-nu există}"
case "$po" in GG_PKG_OK) echo "REZ S PASS SwiftPM leagă pachetul x86_64 cu bibliotecile din Xcode, fără ocolișuri (GG_PKG_OK)";; *) echo "REZ S FAIL rc=$rc, produs: ${po:-nu există}";; esac
clean

echo "== curățare"
fin_r
EOF
SREM="$XFIND"$'\n'"$SREM"; SPO="$D/swiftpm-macbook.txt"; : > "$SPO"; SPV=0
r 30 'rm -rf "$HOME/Developer/GG-S19S"; mkdir -p -m 700 "$HOME/Developer/GG-S19S"' < /dev/null
if [ "$SONDE" = 1 ]; then
  if "${SCP[@]}" "$SO/idprobe3" "$SO/cprobe" "$T:Developer/GG-S19S/" < /dev/null \
     && [ "$(r 30 'cd "$HOME/Developer/GG-S19S" && shasum -a 256 idprobe3 cprobe | cut -c1-64 | tr "\n" " "' < /dev/null)" = "$S_ID $S_CP " ]; then inf "sondele copiate pe MacBook (SHA identic)"
  else nv "copierea sondelor pe MacBook a eșuat (B, I și C se sar)"; r 30 'rm -f "$HOME/Developer/GG-S19S/idprobe3" "$HOME/Developer/GG-S19S/cprobe"' < /dev/null; fi
fi
SPST=$(printf '%s' "$SREM" | "${SSH[@]}" 'cat > "$HOME/Developer/GG-S19S/p.sh"; nohup bash "$HOME/Developer/GG-S19S/p.sh" > /tmp/gg-s19spm.txt 2>&1 & echo "@@PID $!"' 2>&1)
SPP=$(printf '%s\n' "$SPST" | sed -n 's/^@@PID \([0-9][0-9]*\)$/\1/p' | tail -1)
if [ -z "$SPP" ]; then ko "SwiftPM: pornirea pe MacBook a eșuat: $SPST"; r 30 'rm -rf "$HOME/Developer/GG-S19S"' < /dev/null
else
  inf "SwiftPM pornit pe MacBook (pid $SPP); aștept prima linie (maximum 30 s)"
  SPV=0; for i in 1 2 3 4 5 6; do sleep 5; r 20 'grep -q "^VIATA_S19S" /tmp/gg-s19spm.txt' < /dev/null && { SPV=1; break; }; done
  if [ $SPV = 0 ]; then
    ko "SwiftPM: testul de viață a eșuat (fără prima linie în 30 s). Stare:"
    r 30 "ps -o pid,etime,stat,command -p $SPP 2>&1 | cut -c1-200; head -c 600 /tmp/gg-s19spm.txt; kill -9 $SPP 2>/dev/null; rm -rf \$HOME/Developer/GG-S19S /tmp/gg-s19spm.txt" < /dev/null | sed 's/^/    /'
  else
    n=0; SPD=0; t0=$(date +%s); last=$t0; lp=$t0
    while [ $(( $(date +%s)-t0 )) -lt 2400 ]; do
      sleep 5
      chunk=$(r 30 "f=/tmp/gg-s19spm.txt; c=\$(wc -l < \$f 2>/dev/null | tr -d ' '); c=\${c:-0}; [ \$c -gt $n ] && sed -n \"$((n+1)),\${c}p\" \$f; echo \"@@C \$c\"; kill -0 $SPP 2>/dev/null && echo '@@VIU 1' || echo '@@VIU 0'" < /dev/null) || continue
      c=$(printf '%s\n' "$chunk" | sed -n 's/^@@C \([0-9][0-9]*\)$/\1/p' | tail -1); [ -n "$c" ] || continue
      new=$(printf '%s\n' "$chunk" | grep -v '^@@' | grep -v '^$'); [ -n "$new" ] && printf '%s\n' "$new" | sed 's/^/  /' | tee -a "$SPO"
      [ "$c" -gt "$n" ] && { n=$c; last=$(date +%s); lp=$last; }
      printf '%s\n' "$chunk" | grep -q GG_S19S_REMOTE_END && { SPD=1; break; }
      if printf '%s\n' "$chunk" | grep -q '^@@VIU 0'; then
        sleep 2; rest=$(r 30 "sed -n '$((n+1)),\$p' /tmp/gg-s19spm.txt" < /dev/null); [ -n "$rest" ] && printf '%s\n' "$rest" | sed 's/^/  /' | tee -a "$SPO"
        printf '%s\n' "$rest" | grep -q GG_S19S_REMOTE_END && { SPD=1; break; }
        ko "SwiftPM: procesul de pe MacBook (pid $SPP) nu mai există și n-a ajuns la final"; break
      fi
      now=$(date +%s); [ $((now-last)) -ge 60 ] && [ $((now-lp)) -ge 60 ] && { lp=$now; echo "  (puls) $(( now-last ))s fără linii noi, SwiftPM de $(( (now-t0)/60 )) min"; }
    done
    if [ $SPD = 1 ]; then
      SPC=$(r 30 'rm -f /tmp/gg-s19spm.txt; ls -d "$HOME/Developer/GG-S19S" /tmp/gg-s19spm.txt 2>/dev/null || echo "ZERO LEFTOVERS"' < /dev/null)
      [ "$SPC" = "ZERO LEFTOVERS" ] && ok "SwiftPM: proba de pe MacBook s-a terminat, curățare ZERO LEFTOVERS" || ko "SwiftPM: au rămas pe MacBook: $SPC"
    else ko "SwiftPM: proba n-a terminat în 40 min; ieșirea rămâne pe MacBook în /tmp/gg-s19spm.txt"; fi
  fi
fi
spz(){ grep -a "REZ $1 " "$SPO" | tail -1 | sed "s/.*REZ $1 //"; }
for k in B I C T L X S; do v=$(spz $k)
  case "$v" in PASS*) ok "SwiftPM $k: ${v#PASS }";; NV*) nv "SwiftPM $k: ${v#NV }";; FAIL*) ko "SwiftPM $k: ${v#FAIL }";; *) ko "SwiftPM $k: fără rezultat (vezi $SPO)";; esac; done
v=$(spz R); case "$v" in PASS*) ok "SwiftPM R: ${v#PASS }";; INFO*) inf "SwiftPM R: ${v#INFO }";; esac
VSPM="B=$(spz B | awk '{print $1}') I=$(spz I | awk '{print $1}') C=$(spz C | awk '{print $1}') T=$(spz T | awk '{print $1}') L=$(spz L | awk '{print $1}') X=$(spz X | awk '{print $1}') S=$(spz S | awk '{print $1}')"
IDH=$(h /usr/lib/hao/libhao_identity.dylib)
VID="pe disc ${IDH:-?} ($([ "$IDH" = "${R5K:0:8}" ] && echo r5k || echo 'NU e r5k')); în sharingd: $(case "${SDL:-}" in ''|0) echo nevăzută;; *) echo încărcată;; esac); prin /usr/libexec/hao: $(spz B | awk '{print $1}')"


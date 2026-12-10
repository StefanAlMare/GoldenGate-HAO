#!/bin/bash
# GG-R4-K1f-tg — construiește K1f-tg = K1e (c3d4a1cd, instalat în 3E52E2F0) + garda de descriptori de textură (TexGuard.m, GG-ISS-033),
#   OFFLINE pe iMac, apoi o probează PRIVAT pe MacBook (P13). Nimic instalat, nimic modificat în sistem, nicio parolă.
# K1f-tg = K1e + TexGuard.m + 2 rânduri în KeplerHAO.m (declarația și apelul gărzii, după rampa K1e). Un singur fișier HAO: libGGKeplerFramebuffer.dylib.
#   Garda: pe clasele de dispozitiv Metal din driverele /System/Library/Extensions (fără să încarce vreun driver), DOAR descriptorii pe care
#   driverul i-ar refuza (exact regulile dovedite de P12: adâncime/stencil sau multisample cu Shared/Managed) primesc o copie Private; restul, inclusiv memoryless, trec neatinși.
#   pas 0 (≤30 s) verificări: MacBook liber, Xcode/SDK, sursele K1c și K1e neschimbate (sha), KeplerHAO.m K1f = K1e + 2 rânduri
#   pas 1 (≤120 s, iMac) construire: K1e refăcut (reproductibilitate față de c3d4a1cd), K1f-tg, programele de probă tgtest și k1etest
#   pas 2 (≤4 min, MacBook) P13: tgtest (control fără gardă și memoryless cu gardă, în procese copil; 7 cazuri pe fiecare GPU; randare cu adâncime multisample
#     convertită; ASTC K1e înlănțuit cu garda) + k1etest (regresia completă K1e/P11) cu biblioteca K1f-tg
# Rezultat păstrat: ~/Desktop/Golden/GG-R4/K1f-tg/build/ (bibliotecă + SHA256SUMS.txt). ZERO LEFTOVERS pe MacBook și în /tmp.
set -u
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
G="$HOME/Desktop/Golden"; D="$G/GG-R4"; S="$D/K1f-tg"; TARGET="${1:-<user>@<lan-ip>}"; mkdir -p "$D/rapoarte"
C="$G/GG-METAL-KEPLER-R1-Candidat"; E="$G/GG-VREME-R1/K1e"
STAMP=$(date +%Y%m%d-%H%M%S); OUT="$D/rapoarte/Raport-R4-K1f-tg-$STAMP.txt"; EV="$D/rapoarte/Dovezi-R4-K1f-tg-$STAMP.tgz"
CP="/tmp/gg-r4k1f-%C"
SSH=(ssh -o ConnectTimeout=30 -o ServerAliveInterval=30 -o ServerAliveCountMax=40 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=30m "$TARGET")
L=$(mktemp -d /tmp/gg-k1f.XXXXXX); trap 'rm -rf "$L"' EXIT
sha() { shasum -a 256 "$1" | awk '{print $1}'; }
read -r -d '' REMOTE <<'EOF'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
W="$HOME/Developer/GG-R4-K1F"
echo "VIATA_K1F $(date '+%F %T') pid $$"
cd "$W" || { echo "STOP: nu pot intra în $W"; echo GG_K1F_REMOTE_END; exit 1; }
exec > >(while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done) 2>&1
t(){ perl -e 'my $s=shift; my $p=fork; if(!$p){setpgrp(0,0); exec @ARGV or exit 127} $SIG{ALRM}=sub{kill "KILL",-$p; exit 124}; alarm $s; waitpid $p,0; my $r=$?; exit(($r & 127) ? 128+($r & 127) : $r>>8)' "$@"; }
sig(){ case $1 in 124) echo "TIMEOUT";; 13[0-9]|14[0-9]) echo "semnal $(( $1-128 ))";; *) echo "rc=$1";; esac; }
fin(){ mkdir -p dovezi; cp -f tg.out tg.err k1e.out k1e.err dovezi/ 2>/dev/null; t 60 tar czf /tmp/gg-r4-k1f-dovezi.tgz -C "$W" dovezi 2>/dev/null && echo "dovezi: $(du -k /tmp/gg-r4-k1f-dovezi.tgz | cut -f1) KB"
  cd "$HOME"; rm -rf "$W"; echo GG_K1F_REMOTE_END; exit 0; }
touch "$W/t0"
echo "=== pas 2: pe MacBook (≤4 min)"
echo "sistem: $(sw_vers -productVersion) ($(sw_vers -buildVersion)); instalat acum: libGGKeplerFramebuffer $(shasum -a 256 /usr/lib/hao/libGGKeplerFramebuffer.dylib 2>/dev/null | cut -c1-12)"
[ -x tgtest ] && [ -x k1etest ] && [ -f libGGKeplerFramebuffer.dylib ] || { echo "STOP: lipsesc fișierele probei"; fin; }
echo "--- P13: garda de descriptori (≤120 s)"
s=$(date +%s); t 120 ./tgtest "$W/libGGKeplerFramebuffer.dylib" > tg.out 2> tg.err; r=$?
echo "programul: $(sig $r) în $(( $(date +%s)-s )) s"
grep '^TGT' tg.out | sed 's/^TGT //' | cut -c1-260
grep -a -E '^GG_TEXGUARD|failed assertion|TGT_CONTROL|TGT_MEM|cannot be allocated|emoryless' tg.err | cut -c1-200 | sort | uniq -c | sort -rn | head -16 | sed 's/^/  stderr: /'
echo "--- regresia K1e cu biblioteca K1f-tg (≤60 s)"
s=$(date +%s); t 60 ./k1etest "$W/libGGKeplerFramebuffer.dylib" > k1e.out 2> k1e.err; r=$?
echo "programul: $(sig $r) în $(( $(date +%s)-s )) s"
grep '^K1E' k1e.out | sed 's/^K1E /  /' | cut -c1-220
grep -a -i -E 'unrecognized|exception|abort|failed assertion' k1e.err | head -3 | cut -c1-220 | sed 's/^/  stderr: /'
sleep 3; ips=$(find "$HOME/Library/Logs/DiagnosticReports" -maxdepth 1 \( -name 'tgtest-*' -o -name 'k1etest-*' \) -newer "$W/t0" 2>/dev/null)
if [ -n "$ips" ]; then mkdir -p dovezi; for f in $ips; do cp "$f" dovezi/; rm -f "$f"; echo "  raport de crash al probei (copiat în dovezi, șters din DiagnosticReports): $(basename "$f")"; done; else echo "  niciun raport de crash al programelor de probă"; fi
echo "REZULTAT P13: garda $(grep '^TGT REZULTAT' tg.out | sed 's/^TGT REZULTAT //'); regresia K1e $(grep '^K1E REZULTAT' k1e.out | sed 's/^K1E REZULTAT //')"
fin
EOF
{
echo "GG_R4_K1F start $(date '+%F %T')"
echo "=== pas 0: verificări (≤30 s)"
echo "[$(date +%T)] verific MacBook-ul prin SSH"
busy=$("${SSH[@]}" 'pgrep -f "Developer/GG-(R3[0-9]b?|R4[0-9]b?|R4-K1F|VREME-P[0-9]+|NVFLICKER-P[0-9]+|SNAP-DUPA|NSURL|PYSPAWN|AGGSPI|MODA|R3-DOCK|DOCK-R|A-SEC|ORIENT)" | tr "\n" " "' 2>/dev/null) || { echo "STOP: MacBook-ul nu răspunde prin SSH"; exit 1; }
[ -z "${busy// /}" ] || { echo "STOP: pe MacBook rulează deja o probă (pid $busy); las-o să termine"; exit 1; }
xcode-select -p >/dev/null 2>&1 || { echo "STOP: pe iMac nu e selectat Xcode/CLT (nu instalez nimic)"; exit 1; }
cc=$(xcrun --find clang 2>/dev/null); nmx=$(xcrun --find nm 2>/dev/null); sdk=/Applications/Xcode.app/Contents/Developer/Platforms/MacOSX.platform/Developer/SDKs/MacOSX26.5.sdk
[ -d "$sdk" ] || sdk=$(xcrun --sdk macosx --show-sdk-path 2>/dev/null)
[ -x "$cc" ] && [ -x "$nmx" ] && [ -d "$sdk" ] || { echo "STOP: lipsește clang, nm sau SDK-ul pe iMac"; exit 1; }
echo "[$(date +%T)] iMac: $("$cc" --version | head -1); sdk $(basename "$sdk")"
ok=1
for w in "$C/kepler/Encoder.m b28f1da09b911dcd7a4b173c825e1281510dd98f947420221cc45a5d94c987c9" "$C/kepler/kepler_log.h 7275a0b5385f2db3fb350565e3f38fe89e0bea6db1957e9175bdebc9d2ab5f08" \
         "$C/kepler/frontend.h 3c16f895e158e75f4aa1e8b2547214b13094c5e853556479def5cb3219a5553f" \
         "$E/WeatherRamp.m a51040008a806b69df52b7187d218a835f7f674e135f2424553733865c74f251" "$E/WeatherASTC.m d9f2ae0ff16378d1b9d1e41d1ccffd1e8a65bab866c015e4a9a3df24776a3ab2" \
         "$E/KeplerHAO.m 3fa000cfc4e3f169e377b4c001492630a6c3cda04baac0ea33b790cd9bbf0b54" "$E/gg_at.h 05e9af793b58f478af0536e8783db72bf46f4954518a45a398c42dc6f8714ef0"; do
  set -- $w; [ -f "$1" ] && [ "$(sha "$1")" = "$2" ] && echo "sursă neschimbată: ${1#$G/}" || { echo "STOP: $1 lipsește sau diferă"; ok=0; }
done
for f in TexGuard.m KeplerHAO.m tgtest.m k1etest.m; do [ -f "$S/$f" ] && echo "sursă K1f-tg: $f $(sha "$S/$f" | cut -c1-16)" || { echo "STOP: lipsește $S/$f"; ok=0; }; done
[ $ok = 1 ] || exit 1
dk=$(diff "$E/KeplerHAO.m" "$S/KeplerHAO.m"); na=$(printf '%s\n' "$dk" | grep -c '^>'); nd=$(printf '%s\n' "$dk" | grep -c '^<')
[ "$na" = 2 ] && [ "$nd" = 0 ] && echo "KeplerHAO.m K1f = K1e + 2 rânduri (declarația și apelul gărzii), nimic șters" || { echo "STOP: KeplerHAO.m K1f nu e K1e + 2 rânduri"; exit 1; }
echo "=== pas 1: construire pe iMac (≤120 s)"
KF=(-arch x86_64 -isysroot "$sdk" -mmacosx-version-min=15.0 -O2 -fobjc-arc -fblocks -Wno-deprecated-declarations)
MF=(-arch x86_64 -isysroot "$sdk" -mmacosx-version-min=15.0 -O2 -fno-objc-arc -fblocks -Wno-deprecated-declarations)
EF=(-include "$C/kepler/kepler_log.h" -DFBState=GGK1FBState -DFBFramebufferFunction=GGFramebufferFunction -DFBFramebufferVertexFunction=GGFramebufferVertexFunction -I "$C/kepler")
cb() { perl -e 'alarm 60; exec @ARGV' "$cc" "$@" >> "$L/cc.log" 2>&1; }
mkdir -p "$L/k1e" "$L/k1f"
cb "${KF[@]}" "${EF[@]}" -c "$C/kepler/Encoder.m" -o "$L/encoder.o" && cb "${KF[@]}" -c "$E/KeplerHAO.m" -o "$L/kh-k1e.o" && \
cb "${MF[@]}" -Wall -Wextra -Wno-unused-parameter -c "$E/WeatherRamp.m" -o "$L/wr.o" && \
cb "${MF[@]}" -Wall -Wextra -Wno-unused-parameter -Wno-unguarded-availability-new -I "$E" -c "$E/WeatherASTC.m" -o "$L/astc.o" && \
cb "${KF[@]}" -dynamiclib -install_name /usr/lib/hao/libGGKeplerFramebuffer.dylib "$L/encoder.o" "$L/kh-k1e.o" "$L/wr.o" "$L/astc.o" -framework Foundation -framework Metal -lobjc -o "$L/k1e/libGGKeplerFramebuffer.dylib" || { echo "STOP: K1e nu se reconstruiește:"; grep -E 'error' "$L/cc.log" | tail -10 | cut -c1-200; exit 1; }
codesign --force --sign - "$L/k1e/libGGKeplerFramebuffer.dylib" >/dev/null 2>&1
k1e=$(sha "$L/k1e/libGGKeplerFramebuffer.dylib")
[ "$k1e" = c3d4a1cdadd842d33ad6c0921f9067e03b3b27f6e91b856da87beb320496a643 ] && echo "[$(date +%T)] K1e refăcut = c3d4a1cdadd8 (identic cu cel instalat): construirea e reproductibilă" || echo "[$(date +%T)] ATENȚIE: K1e refăcut = ${k1e:0:12}, nu c3d4a1cdadd8 (toolchain diferit?); K1f se compară doar ca surse"
cb "${KF[@]}" -c "$S/KeplerHAO.m" -o "$L/kh-k1f.o" && \
cb "${MF[@]}" -Wall -Wextra -Wno-unused-parameter -c "$S/TexGuard.m" -o "$L/tg.o" && \
cb "${KF[@]}" -dynamiclib -install_name /usr/lib/hao/libGGKeplerFramebuffer.dylib "$L/encoder.o" "$L/kh-k1f.o" "$L/wr.o" "$L/astc.o" "$L/tg.o" -framework Foundation -framework Metal -lobjc -o "$L/k1f/libGGKeplerFramebuffer.dylib" || { echo "STOP: K1f-tg nu se construiește:"; grep -E 'error|warning' "$L/cc.log" | tail -15 | cut -c1-220; exit 1; }
codesign --force --sign - "$L/k1f/libGGKeplerFramebuffer.dylib" >/dev/null 2>&1 && codesign --verify --strict "$L/k1f/libGGKeplerFramebuffer.dylib" >/dev/null 2>&1 || { echo "STOP: codesign K1f-tg"; exit 1; }
k1f=$(sha "$L/k1f/libGGKeplerFramebuffer.dylib")
echo "[$(date +%T)] K1f-tg construit: ${k1f:0:12} ($(stat -f %z "$L/k1f/libGGKeplerFramebuffer.dylib") octeți); avertismente: $(grep -c 'warning:' "$L/cc.log")"
grep -E 'TexGuard.m.*(warning|error)' "$L/cc.log" | head -5 | cut -c1-200 | sed 's/^/  /'
ex1=$("$nmx" -gU "$L/k1e/libGGKeplerFramebuffer.dylib" | awk '{print $3}' | grep -E '^_gg_' | sort | tr '\n' ' ')
ex2=$("$nmx" -gU "$L/k1f/libGGKeplerFramebuffer.dylib" | awk '{print $3}' | grep -E '^_gg_' | sort | tr '\n' ' ')
echo "exporturi noi față de K1e: $(comm -13 <(printf '%s\n' $ex1) <(printf '%s\n' $ex2) | tr '\n' ' ')"
[ -z "$(comm -23 <(printf '%s\n' $ex1) <(printf '%s\n' $ex2))" ] || { echo "STOP: K1f-tg a pierdut exporturi ale K1e"; exit 1; }
case "$ex2" in *_gg_hao_texguard_install*_gg_hao_texguard_stats*) ;; *) echo "STOP: lipsesc exporturile gărzii"; exit 1;; esac
ci=$(otool -l "$L/k1f/libGGKeplerFramebuffer.dylib" | grep -c 'sectname __mod_init_func\|sectname __init_offsets'); echo "constructori statici în K1f-tg: $ci (așteptat 0)"; [ "$ci" = 0 ] || { echo "STOP: K1f-tg are constructori"; exit 1; }
d1=$(otool -L "$L/k1e/libGGKeplerFramebuffer.dylib" | tail -n +2 | awk '{print $1}'); d2=$(otool -L "$L/k1f/libGGKeplerFramebuffer.dylib" | tail -n +2 | awk '{print $1}')
[ "$d1" = "$d2" ] && echo "dependențe K1f-tg = K1e (aceleași $(printf '%s\n' "$d2" | wc -l | tr -d ' ') biblioteci)" || { echo "STOP: K1f-tg are alte dependențe decât K1e"; exit 1; }
perl -e 'alarm 60; exec @ARGV' "$cc" "${MF[@]}" -Wall -Wno-unguarded-availability-new "$S/tgtest.m" -framework Foundation -framework Metal -o "$L/tgtest" >> "$L/cc.log" 2>&1 || { echo "STOP: tgtest nu se construiește:"; grep -E 'error' "$L/cc.log" | tail -8 | cut -c1-200; exit 1; }
perl -e 'alarm 60; exec @ARGV' "$cc" -arch x86_64 -isysroot "$sdk" -mmacosx-version-min=15.0 -O1 -fno-objc-arc -Wall -Wno-deprecated-declarations -Wno-unguarded-availability-new "$S/k1etest.m" -I "$E" -framework Foundation -framework Metal -o "$L/k1etest" >> "$L/cc.log" 2>&1 || { echo "STOP: k1etest nu se construiește"; exit 1; }
codesign --force --sign - "$L/tgtest" >/dev/null 2>&1; codesign --force --sign - "$L/k1etest" >/dev/null 2>&1
mkdir -p "$S/build"; cp -f "$L/k1f/libGGKeplerFramebuffer.dylib" "$S/build/"
( cd "$S" && shasum -a 256 build/libGGKeplerFramebuffer.dylib TexGuard.m KeplerHAO.m tgtest.m > build/SHA256SUMS.txt; echo "baza: K1e c3d4a1cdadd842d33ad6c0921f9067e03b3b27f6e91b856da87beb320496a643 (instalat în 3E52E2F0; rollback)" >> build/SHA256SUMS.txt )
echo "[$(date +%T)] păstrat pentru R4: $S/build (bibliotecă + SHA256SUMS.txt); nimic instalat"
"${SSH[@]}" 'rm -rf "$HOME/Developer/GG-R4-K1F" /tmp/gg-r4-k1f.txt /tmp/gg-r4-k1f-dovezi.tgz; mkdir -p "$HOME/Developer/GG-R4-K1F"' 2>&1
scp -q -o ControlPath="$CP" "$L/k1f/libGGKeplerFramebuffer.dylib" "$L/tgtest" "$L/k1etest" "$TARGET:Developer/GG-R4-K1F/" || { echo "STOP: copierea a eșuat"; "${SSH[@]}" 'rm -rf "$HOME/Developer/GG-R4-K1F"'; exit 1; }
st=$(printf '%s' "$REMOTE" | "${SSH[@]}" 'cat > "$HOME/Developer/GG-R4-K1F/k1f.sh"; nohup bash "$HOME/Developer/GG-R4-K1F/k1f.sh" > /tmp/gg-r4-k1f.txt 2>&1 & echo "@@PID $!"' 2>&1)
RP=$(printf '%s\n' "$st" | sed -n 's/^@@PID \([0-9][0-9]*\)$/\1/p' | tail -1)
[ -n "$RP" ] || { echo "STOP: pornirea pe MacBook a eșuat: $st"; exit 1; }
echo "[$(date +%T)] pornit pe MacBook (pid $RP); aștept prima linie (maximum 30 s)"
ok=0; for i in 1 2 3 4 5 6; do sleep 5; "${SSH[@]}" 'grep -q "^VIATA_K1F" /tmp/gg-r4-k1f.txt 2>/dev/null' && { ok=1; break; }; done
if [ $ok = 0 ]; then
  echo "STOP: testul de viață a eșuat (fără prima linie în 30 s). Stare:"
  "${SSH[@]}" "ps -o pid,etime,stat,command -p $RP 2>&1 | cut -c1-200; head -c 600 /tmp/gg-r4-k1f.txt; kill -9 $RP 2>/dev/null; rm -rf \$HOME/Developer/GG-R4-K1F /tmp/gg-r4-k1f.txt" 2>&1 | sed 's/^/    /'
  ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1; echo "GG_R4_K1F_END (eșuat la testul de viață)"; exit 1
fi
echo "[$(date +%T)] test de viață trecut"
n=0; fin=0; t0=$(date +%s); last=$t0; lp=$t0; fail=0; pas="(început)"
PULS='ps -axo pid=,ppid=,etime=,pcpu=,comm= | awk -v r='"$RP"' '"'"'{pp[$1]=$2; l[$1]=$0} END{for(p in pp){q=p; n=0; while(q!="" && q!=r && n<50){q=pp[q]; n++} if(q==r && p!=r) print l[p]}}'"'"' | awk '"'"'$5 !~ /(bash|sh|sleep|perl|ps|awk|date|sed|grep|tr|cut|wc|cat|tee)$/ {c=$5; sub(/.*\//,"",c); printf "%s %s %s%%; ", c, $3, $4}'"'"'; echo; uptime | sed "s/.*load averages*: *//"'
for i in $(seq 1 60); do
  sleep 5
  chunk=$("${SSH[@]}" "f=/tmp/gg-r4-k1f.txt; c=\$(wc -l < \$f 2>/dev/null | tr -d ' '); c=\${c:-0}; [ \$c -gt $n ] && sed -n \"$((n+1)),\${c}p\" \$f; echo \"@@C \$c\"; kill -0 $RP 2>/dev/null && echo '@@VIU 1' || echo '@@VIU 0'" 2>/dev/null) || { fail=$((fail+1)); [ $fail -ge 6 ] && echo "[$(date +%T)] ATENȚIE: SSH nu răspunde de $((fail*5)) s"; continue; }
  fail=0
  c=$(printf '%s\n' "$chunk" | sed -n 's/^@@C \([0-9][0-9]*\)$/\1/p' | tail -1); [ -n "$c" ] || continue
  new=$(printf '%s\n' "$chunk" | grep -v '^@@' | grep -v '^$'); [ -n "$new" ] && { printf '%s\n' "$new"; pas=$(printf '%s\n' "$new" | tail -1 | sed 's/^\[[0-9:]*\] *//' | cut -c1-90); }
  [ "$c" -gt "$n" ] && { n=$c; last=$(date +%s); lp=$last; }
  printf '%s\n' "$chunk" | grep -q GG_K1F_REMOTE_END && { fin=1; break; }
  if printf '%s\n' "$chunk" | grep -q '^@@VIU 0'; then
    sleep 2; rest=$("${SSH[@]}" "sed -n '$((n+1)),\$p' /tmp/gg-r4-k1f.txt" 2>/dev/null); [ -n "$rest" ] && printf '%s\n' "$rest"
    printf '%s\n' "$rest" | grep -q GG_K1F_REMOTE_END && { fin=1; break; }
    echo "[$(date +%T)] STOP: procesul de pe MacBook (pid $RP) nu mai există și n-a ajuns la final"; break
  fi
  now=$(date +%s)
  if [ $((now-last)) -ge 30 ] && [ $((now-lp)) -ge 30 ]; then lp=$now
    pl=$("${SSH[@]}" "$PULS" 2>/dev/null); act=$(printf '%s\n' "$pl" | sed -n 1p); ld=$(printf '%s\n' "$pl" | sed -n 2p)
    echo "[$(date +%T)] (puls) $(( (now-last)/60 ))m$(( (now-last)%60 ))s fără linii noi, total $(( (now-t0)/60 )) min | pas: $pas | activ: ${act:-nimic în afară de script} | load: ${ld:-?}"
  fi
done
[ $fin = 1 ] || echo "ATENȚIE: proba n-a terminat normal; ieșirea rămâne pe MacBook în /tmp/gg-r4-k1f.txt"
scp -q -o ControlPath="$CP" "$TARGET:/tmp/gg-r4-k1f-dovezi.tgz" "$EV" 2>/dev/null && echo "[$(date +%T)] dovezi copiate: $EV" || echo "[$(date +%T)] dovezi: nimic de copiat"
[ $fin = 1 ] && "${SSH[@]}" 'rm -f /tmp/gg-r4-k1f.txt /tmp/gg-r4-k1f-dovezi.tgz; ls -d "$HOME/Developer/GG-R4-K1F" /tmp/gg-r4-k1f.txt /tmp/gg-r4-k1f-dovezi.tgz 2>/dev/null || echo "curățare MacBook: ZERO LEFTOVERS"' 2>&1
ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1
echo "GG_R4_K1F_END $(date '+%F %T')"
} 2>&1 | tee "$OUT"
echo; echo "Raport: $OUT"; echo "Spune-mi „Gata”."

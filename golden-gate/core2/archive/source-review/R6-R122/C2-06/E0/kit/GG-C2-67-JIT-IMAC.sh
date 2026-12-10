#!/bin/bash
# GG-C2-67-JIT-IMAC · CORE2 · ISS-039 · rulat pe iMac, P5Q în GOLDEN după GG-C2-66. (1) Probă fără sudo: gg-jschost (proces x86_64 nativ ca
# Safari/OCC) rulează JS cu JIT-ul PORNIT explicit (JSC_useJIT=true, RegExp JIT, DFG/FTL implicite): bucle cu double și regex, care înainte
# cădeau cu SIGILL pe vmovq. (2) DOAR dacă proba trece: retrage workaround-ul PATCH-016 (GG-C2-24 --revert, parola sudo) ca JIT-ul să
# revină în toate procesele. Dacă proba pică, PATCH-016 rămâne și nu se schimbă nimic.
set -u; T=OWNER@HOST; K=$(cd "$(dirname "$0")" && pwd); R=$(cd "$K/.." && pwd)/rapoarte; st=$(date +%Y%m%d-%H%M%S); F=$R/jit67-$st.txt
CP=$(mktemp -u /tmp/gg-c2-ssh.XXXXXX); KH=$HOME/.ssh/known_hosts_gg_golden_p5q
O=(-o ConnectTimeout=90 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=30m -o ServerAliveInterval=30 -o UserKnownHostsFile="$KH" -o StrictHostKeyChecking=accept-new)
fin(){ ssh "${O[@]}" -O exit "$T" >/dev/null 2>&1; rm -f "$CP"; }; trap fin EXIT
v=$(ssh "${O[@]}" "$T" 'sw_vers -buildVersion && mkdir -p GG-E0/c2-67') || { echo 'OPRIT: conectare.'; echo GG_C2_67_IMAC=FAIL; exit 1; }
[[ $v == 26B131 ]] || { echo 'OPRIT: P5Q nu e în Golden.'; echo GG_C2_67_IMAC=FAIL; exit 1; }
scp -q "${O[@]}" "$K/jsc-host/gg-jschost" "$K/GG-C2-24-JSC.sh" "$T:GG-E0/c2-67/" || { echo 'OPRIT: copierea.'; echo GG_C2_67_IMAC=FAIL; exit 1; }
ssh "${O[@]}" "$T" 'bash -s' <<'G' 2>&1 | grep -v '^dyld' | tee "$F"
export PATH=/usr/bin:/bin:/usr/sbin:/sbin; cd ~/GG-E0/c2-67; chmod +x gg-jschost
to(){ perl -e 'alarm shift; exec @ARGV' "$@"; }
r=$(mktemp); ok=1
P1="var s=0; for (var i=0;i<3000000;i++){ s+=Math.random()*i; if(/a(b+)c/.test('xabbbc'+i)) s+=1; } 'gg-js-ok '+(s>0)"
P2="function f(a){var t=0.5; for(var i=0;i<a.length;i++){t=t*1.0000001+a[i]/3.3; t+=Math.sqrt(i)} return t} var a=[]; for(var i=0;i<200000;i++)a.push(i*0.25); var z=0; for(var k=0;k<60;k++) z+=f(a); 'gg-dfg-ok '+(z>0)"
for p in "$P1" "$P2"; do out=$(to 300 env JSC_useJIT=true JSC_useRegExpJIT=true JSC_useDFGJIT=true JSC_useFTLJIT=true ./gg-jschost "$p" 2>&1); rc=$?
  echo "== JIT pornit · rc=$rc · $(echo "$out" | tail -1 | cut -c1-80)"; [[ $rc == 0 && $out == *-ok\ true* ]] || ok=0; done
n=$(find ~/Library/Logs/DiagnosticReports -name 'gg-jschost*' -newer "$r" 2>/dev/null | wc -l | tr -d ' '); echo "== rapoarte de cădere gg-jschost noi: $n"; [[ $n == 0 ]] || ok=0; rm -f "$r"
(( ok )) && echo GG_JIT=PASS || echo GG_JIT=FAIL
G
if grep -q GG_JIT=PASS "$F"; then echo "[$(date +%T)] JIT-ul merge: retrag workaround-ul PATCH-016 (parola sudo)"
  ssh "${O[@]}" -t "$T" "sudo bash ~/GG-E0/c2-67/GG-C2-24-JSC.sh --revert" 2>&1 | grep -v '^dyld' | tee -a "$F"
else echo "[$(date +%T)] proba JIT a picat: PATCH-016 rămâne (nimic schimbat)" | tee -a "$F"; fi
ssh "${O[@]}" "$T" 'rm -rf ~/GG-E0/c2-67'; echo "raport: $F"; echo GG_C2_67_IMAC=GATA

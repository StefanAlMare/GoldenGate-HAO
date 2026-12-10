#!/bin/bash
# GG-VREME-R2-P3 — proba PRIVATĂ a gărzii DSGUARD r2 (pipeline + render pass; după P2: pe GT650M texturile separate dau „Internal Error”) (GG-ISS-033: pipeline Depth32Float + Stencil8 refuzat de Metal pe GPU-urile Mac).
#   Rulează pe iMac, lucrează pe MacBook prin SSH. NIMIC instalat, nimic modificat în sistem, nicio parolă. Candidatul e construit pe
#   MacBook într-un dosar de lucru și încărcat doar în programul de probă; K1f INSTALAT e armat doar în procesul probei (ca în Vremea).
#   pas 0 (≤30 s) MacBook liber · pas 1 (≤2 min) construirea candidatului și a probei · pas 2 (≤6 min) matricea, pe AMBELE GPU, fiecare caz
#   într-un proces separat (≤40 s): control fără gardă (trebuie să reproducă aserția Vremii), cele 4 căi de creare, desen cu texturi separate
#   și combinate, 1 și 4 eșantioane, descriptori care trebuie să rămână neatinși · pas 3 dovezi și curățare. ZERO LEFTOVERS pe MacBook.
set -u
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
G="$HOME/Desktop/Golden"; D="$G/GG-VREME-R2"; S="$D/DSGUARD"; TARGET="${1:-<user>@<lan-ip>}"; mkdir -p "$D/rapoarte"
STAMP=$(date +%Y%m%d-%H%M%S); OUT="$D/rapoarte/Raport-VREME-R2-P3-$STAMP.txt"; EV="$D/rapoarte/Dovezi-VREME-R2-P3-$STAMP.tgz"
CP="/tmp/gg-vr2p3-%C"
SSH=(ssh -o ConnectTimeout=30 -o ServerAliveInterval=20 -o ServerAliveCountMax=30 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=20m "$TARGET")
read -r -d '' REMOTE <<'EOF'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
W="$HOME/Developer/GG-VREME-R2-P3"
cd "$W" || { echo "STOP: nu pot intra în $W"; echo GG_VR2P3_REMOTE_END; exit 1; }
t(){ perl -e 'my $s=shift; my $p=fork; if(!$p){setpgrp(0,0); exec @ARGV or exit 127} $SIG{ALRM}=sub{kill "KILL",-$p; exit 124}; alarm $s; waitpid $p,0; my $r=$?; exit(($r & 127) ? 128+($r & 127) : $r>>8)' "$@"; }
sig(){ case $1 in 124) echo "TIMEOUT";; 134) echo "abort (semnal 6)";; 13[0-9]|14[0-9]) echo "semnal $(( $1-128 ))";; *) echo "rc=$1";; esac; }
fin(){ mkdir -p dovezi; cp -f *.out *.err build-*.err DSGuard.m dsprobe.m dovezi/ 2>/dev/null; shasum -a 256 libggdsguard.dylib DSGuard.m > dovezi/sha.txt 2>/dev/null
  t 60 tar czf /tmp/gg-vr2p3-dovezi.tgz -C "$W" dovezi 2>/dev/null && echo "dovezi: $(du -k /tmp/gg-vr2p3-dovezi.tgz | cut -f1) KB"
  cd "$HOME"; rm -rf "$W"; echo GG_VR2P3_REMOTE_END; exit 0; }
echo "sistem: $(sw_vers -productVersion) ($(sw_vers -buildVersion)); snapshot $(diskutil info / 2>/dev/null | awk -F': *' '/Snapshot UUID/{print $2; exit}')"
echo "K1f instalat: $(shasum -a 256 /usr/lib/hao/libGGKeplerFramebuffer.dylib 2>/dev/null | cut -c1-16) (R4 = 57b07924b3696b8d); libmetal-framebuffer $(shasum -a 256 /usr/lib/hao/libmetal-framebuffer.dylib 2>/dev/null | cut -c1-16)"
echo "=== pas 1: construire pe MacBook"
t 90 xcrun clang -dynamiclib -fno-objc-arc -O2 -Wall -Wextra -Wno-unused-parameter -fvisibility=hidden -install_name @rpath/libggdsguard.dylib \
  -o libggdsguard.dylib DSGuard.m dsfprintf.c -framework Foundation -framework Metal 2> build-ds.err; echo "  candidat: $([ -f libggdsguard.dylib ] && echo "construit, sha $(shasum -a 256 libggdsguard.dylib | cut -c1-16); exporturi: $(nm -gU libggdsguard.dylib | awk '{print $3}' | tr '\n' ' ')" || echo "EȘUAT: $(head -5 build-ds.err | tr '\n' ' ' | cut -c1-300)")"
grep -a -c 'warning' build-ds.err | sed 's/^/  avertismente: /'
t 90 xcrun clang -fobjc-arc -O1 -Wall -o dsprobe dsprobe.m -framework Foundation -framework Metal 2> build-probe.err; [ -x dsprobe ] && echo "  dsprobe construit" || echo "  dsprobe EȘUAT: $(head -5 build-probe.err | tr '\n' ' ' | cut -c1-300)"
[ -f libggdsguard.dylib ] && [ -x dsprobe ] || { echo "STOP: construirea a eșuat"; fin; }
L="$W/libggdsguard.dylib"; PASS=0; FAIL=0
run(){ local tag=$1 exp=$2; shift 2; t 40 env "$@" > $tag.out 2> $tag.err; local rc=$?
  local res=$(grep -a '^DS REZ' $tag.out | tail -1 | sed 's/^DS REZ //'); local why=$(grep -a -h -o 'failed assertion.*\|must match\.' $tag.err | head -2 | tr '\n' ' ' | cut -c1-200)
  local ok=0
  if [ "$exp" = abort ]; then [ $rc = 134 ] && grep -a -q 'must match' $tag.err && ok=1
  else [ $rc = 0 ] && case "$res" in PASS*|SĂRIT*) ok=1;; esac; fi
  [ $ok = 1 ] && PASS=$((PASS+1)) || FAIL=$((FAIL+1))
  echo "  $([ $ok = 1 ] && echo PASS || echo FAIL)  $tag: $(sig $rc); ${res:-fără rezultat}${why:+ — $why}"
  grep -a -E '^DS (DESEN|căi|STAT după desen|neatins|GPU)' $tag.out | sed 's/^/        /' | cut -c1-220
  grep -a -h -E 'GG_DSGUARD (combined|pass_|hooked|armed)' $tag.err | sed -E 's/0x[0-9a-f]+/0x…/g' | sort -u | head -8 | sed 's/^/        /' | cut -c1-200; }
echo "=== pas 2: matricea (fiecare caz ≤40 s)"
for g in intel nvidia; do
  echo "--- GPU $g"
  run ctl-$g abort GG_X=1 ./dsprobe $g ctl
  run ctlk-$g abort GG_DS_K1F=1 ./dsprobe $g ctl
  run pipe0-$g ok GG_DS_LIB="$L" ./dsprobe $g pipe
  for c in pipe comb msaa msaac load loadm par neatins; do run $c-$g ok GG_DS_K1F=1 GG_DS_LIB="$L" ./dsprobe $g $c; done
done
echo "=== rezultat: PASS $PASS / FAIL $FAIL"
echo "  (ctl/ctlk trebuie să CADĂ cu aserția Vremii; pipe = garda pe pipeline cu texturi separate; comb = cu textură combinată;"
echo "   r2: pipe, msaa, load, loadm, par trebuie CORECT pe ambele GPU (umbra combinată din render pass))"
echo "--- .ips noi ale probei: $(find "$HOME/Library/Logs/DiagnosticReports" -maxdepth 1 -name 'dsprobe*' -newer "$W/DSGuard.m" 2>/dev/null | wc -l | tr -d ' ') (rapoartele căderilor de control se șterg din dosarul probei, nu din sistem)"
fin
EOF
{
echo "GG_VREME_R2_P3 start $(date '+%F %T')"
echo "=== pas 0: verificări"
for f in DSGuard.m dsfprintf.c dsprobe.m; do [ -f "$S/$f" ] || { echo "STOP: lipsește $S/$f"; exit 1; }; echo "  sursă $f $(shasum -a 256 "$S/$f" | cut -c1-16)"; done
busy=$("${SSH[@]}" 'pgrep -f "Developer/GG-" | tr "\n" " "' 2>/dev/null) || { echo "STOP: MacBook-ul nu răspunde prin SSH"; exit 1; }
[ -z "${busy// /}" ] || { echo "STOP: pe MacBook rulează deja o probă (pid $busy); las-o să termine și rulează din nou"; exit 1; }
"${SSH[@]}" 'rm -rf "$HOME/Developer/GG-VREME-R2-P3" /tmp/gg-vr2p3-dovezi.tgz; mkdir -p "$HOME/Developer/GG-VREME-R2-P3"' || exit 1
scp -q -o ControlPath="$CP" "$S/DSGuard.m" "$S/dsfprintf.c" "$S/dsprobe.m" "$TARGET:Developer/GG-VREME-R2-P3/" || { echo "STOP: copierea a eșuat"; "${SSH[@]}" 'rm -rf "$HOME/Developer/GG-VREME-R2-P3"'; exit 1; }
printf '%s\n' "$REMOTE" | "${SSH[@]}" 'bash -s' 2>&1 | while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done
scp -q -o ControlPath="$CP" "$TARGET:/tmp/gg-vr2p3-dovezi.tgz" "$EV" 2>/dev/null && echo "[$(date +%T)] dovezi copiate: $EV"
"${SSH[@]}" 'rm -rf /tmp/gg-vr2p3-dovezi.tgz "$HOME/Developer/GG-VREME-R2-P3"; ls -d "$HOME/Developer/GG-VREME-R2-P3" /tmp/gg-vr2p3-dovezi.tgz 2>/dev/null || echo "curățare MacBook: ZERO LEFTOVERS"' 2>&1
ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1
echo "GG_VREME_R2_P3_END $(date '+%F %T')"
} 2>&1 | tee "$OUT"
echo; echo "Raport: $OUT"; echo "Spune-mi „Gata”."

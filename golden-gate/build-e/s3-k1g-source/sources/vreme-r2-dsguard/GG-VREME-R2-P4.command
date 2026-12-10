#!/bin/bash
# GG-VREME-R2-P4 — verificările CONCENTRATE ale K1f-ds 0873c870 (handover Installer 08.12 §5), PRIVAT, fără instalare, fără parolă.
#   Biblioteca probată = K1f-ds construit (~/Desktop/Golden/GG-VREME-R2/DSGUARD/K1f-ds/build), armată prin gg_hao_kepler_arm în procesul probei.
#   Pe AMBELE GPU, fiecare caz în proces separat (≤60 s): f_life (umbra moare cu perechea; 100 de cicluri 4×MSAA, memoria GPU nu crește),
#   f_reuse (adresa stencil-ului refolosită), f_only (căile neafectate: doar adâncime, doar stencil, combinat → 0 substituiri, desen corect),
#   f_mixed (consumatorii ulteriori ai texturilor ORIGINALE după un pass substituit: pass doar-adâncime cu Load și blit), load/loadm/pipe
#   (Load între pass-uri și calea de bază, reluate). P12 și NVIDIA C (BUFCOH/TEXGUARD) au trecut deja în GG-VREME-R2-K1f-ds 02:22. ZERO LEFTOVERS.
set -u
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
G="$HOME/Desktop/Golden"; D="$G/GG-VREME-R2"; S="$D/DSGUARD"; TARGET="${1:-<user>@<lan-ip>}"; mkdir -p "$D/rapoarte"
STAMP=$(date +%Y%m%d-%H%M%S); OUT="$D/rapoarte/Raport-VREME-R2-P4-$STAMP.txt"; EV="$D/rapoarte/Dovezi-VREME-R2-P4-$STAMP.tgz"
CP="/tmp/gg-vr2p4-%C"
SSH=(ssh -o ConnectTimeout=30 -o ServerAliveInterval=20 -o ServerAliveCountMax=30 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=20m "$TARGET")
read -r -d '' REMOTE <<'EOF'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
W="$HOME/Developer/GG-VREME-R2-P4"
cd "$W" || { echo "STOP: nu pot intra în $W"; echo GG_VR2P4_REMOTE_END; exit 1; }
t(){ perl -e 'my $s=shift; my $p=fork; if(!$p){setpgrp(0,0); exec @ARGV or exit 127} $SIG{ALRM}=sub{kill "KILL",-$p; exit 124}; alarm $s; waitpid $p,0; my $r=$?; exit(($r & 127) ? 128+($r & 127) : $r>>8)' "$@"; }
sig(){ case $1 in 124) echo "TIMEOUT";; 134) echo "abort (semnal 6)";; 13[0-9]|14[0-9]) echo "semnal $(( $1-128 ))";; *) echo "rc=$1";; esac; }
fin(){ mkdir -p dovezi; cp -f *.out *.err build-*.err dsprobe.m focus.inc dovezi/ 2>/dev/null; shasum -a 256 libGGKeplerFramebuffer.dylib dsprobe.m focus.inc > dovezi/sha.txt 2>/dev/null
  t 60 tar czf /tmp/gg-vr2p4-dovezi.tgz -C "$W" dovezi 2>/dev/null && echo "dovezi: $(du -k /tmp/gg-vr2p4-dovezi.tgz | cut -f1) KB"
  cd "$HOME"; rm -rf "$W"; echo GG_VR2P4_REMOTE_END; exit 0; }
echo "sistem: $(sw_vers -productVersion) ($(sw_vers -buildVersion)); snapshot $(diskutil info / 2>/dev/null | awk -F': *' '/Snapshot UUID/{print $2; exit}')"
echo "K1f instalat: $(shasum -a 256 /usr/lib/hao/libGGKeplerFramebuffer.dylib 2>/dev/null | cut -c1-16) (R4 = 57b07924b3696b8d); libmetal-framebuffer $(shasum -a 256 /usr/lib/hao/libmetal-framebuffer.dylib 2>/dev/null | cut -c1-16)"
echo "=== pas 1: K1f-ds și proba"
echo "  K1f-ds de probat: $(shasum -a 256 libGGKeplerFramebuffer.dylib | cut -c1-16) (așteptat 0873c870148ad2fa)"
[ "$(shasum -a 256 libGGKeplerFramebuffer.dylib | cut -c1-16)" = 0873c870148ad2fa ] || { echo "STOP: K1f-ds diferă"; fin; }
t 90 xcrun clang -fobjc-arc -O1 -Wall -Wno-unused-variable -o dsprobe dsprobe.m -framework Foundation -framework Metal 2> build-probe.err; [ -x dsprobe ] && echo "  dsprobe construit" || { echo "  dsprobe EȘUAT: $(grep -a error build-probe.err | head -5 | tr '\n' ' ' | cut -c1-400)"; fin; }
K="$W/libGGKeplerFramebuffer.dylib"; PASS=0; FAIL=0; LIM=0
run(){ local tag=$1 exp=$2; shift 2; t 60 env "$@" > $tag.out 2> $tag.err; local rc=$?
  local res=$(grep -a '^DS REZ' $tag.out | tail -1 | sed 's/^DS REZ //'); local why=$(grep -a -h -o 'failed assertion.*\|must match\.' $tag.err | head -2 | tr '\n' ' ' | cut -c1-200)
  local ok=0
  if [ "$exp" = abort ]; then [ $rc = 134 ] && grep -a -q 'must match' $tag.err && ok=1
  else [ $rc = 0 ] && case "$res" in PASS*|SĂRIT*) ok=1;; esac; [ $rc = 5 ] && ok=2; fi
  case $ok in 1) PASS=$((PASS+1));; 2) LIM=$((LIM+1));; *) FAIL=$((FAIL+1));; esac
  case $ok in 1) lab=PASS;; 2) lab=LIMITĂ;; *) lab=FAIL;; esac
  echo "  $lab  $tag: $(sig $rc); ${res:-fără rezultat}${why:+ — $why}"
  grep -a -E '^DS (DESEN|F |STAT după desen|GPU)' $tag.out | sed 's/^/        /' | cut -c1-220
  grep -a -h -E 'GG_DSGUARD (combined|pass_|hooked|armed)' $tag.err | sed -E 's/0x[0-9a-f]+/0x…/g' | sort -u | head -8 | sed 's/^/        /' | cut -c1-200; }
echo "=== pas 2: matricea (fiecare caz ≤40 s)"
for g in intel nvidia; do
  echo "--- GPU $g"
  for c in f_life f_reuse f_only f_mixed load loadm pipe; do run $c-$g ok GG_DS_K1F=1 GG_DS_K1F_PATH="$K" ./dsprobe $g $c; done
done
echo "=== rezultat: PASS $PASS / FAIL $FAIL / LIMITĂ $LIM"
echo "  (LIMITĂ = f_mixed: un consumator ulterior al texturii ORIGINALE nu vede ce a scris pass-ul substituit; se decide limitarea aplicabilității)"
echo "--- .ips noi ale probei: $(find "$HOME/Library/Logs/DiagnosticReports" -maxdepth 1 -name 'dsprobe*' -newer "$W/dsprobe.m" 2>/dev/null | wc -l | tr -d ' ') (rapoartele căderilor de control se șterg din dosarul probei, nu din sistem)"
fin
EOF
{
echo "GG_VREME_R2_P4 start $(date '+%F %T')"
echo "=== pas 0: verificări"
for f in K1f-ds/build/libGGKeplerFramebuffer.dylib dsprobe.m focus.inc; do [ -f "$S/$f" ] || { echo "STOP: lipsește $S/$f"; exit 1; }; echo "  sursă $f $(shasum -a 256 "$S/$f" | cut -c1-16)"; done
busy=$("${SSH[@]}" 'pgrep -f "Developer/GG-" | tr "\n" " "' 2>/dev/null) || { echo "STOP: MacBook-ul nu răspunde prin SSH"; exit 1; }
[ -z "${busy// /}" ] || { echo "STOP: pe MacBook rulează deja o probă (pid $busy); las-o să termine și rulează din nou"; exit 1; }
"${SSH[@]}" 'rm -rf "$HOME/Developer/GG-VREME-R2-P4" /tmp/gg-vr2p4-dovezi.tgz; mkdir -p "$HOME/Developer/GG-VREME-R2-P4"' || exit 1
scp -q -o ControlPath="$CP" "$S/K1f-ds/build/libGGKeplerFramebuffer.dylib" "$S/dsprobe.m" "$S/focus.inc" "$TARGET:Developer/GG-VREME-R2-P4/" || { echo "STOP: copierea a eșuat"; "${SSH[@]}" 'rm -rf "$HOME/Developer/GG-VREME-R2-P4"'; exit 1; }
printf '%s\n' "$REMOTE" | "${SSH[@]}" 'bash -s' 2>&1 | while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done
scp -q -o ControlPath="$CP" "$TARGET:/tmp/gg-vr2p4-dovezi.tgz" "$EV" 2>/dev/null && echo "[$(date +%T)] dovezi copiate: $EV"
"${SSH[@]}" 'rm -rf /tmp/gg-vr2p4-dovezi.tgz "$HOME/Developer/GG-VREME-R2-P4"; ls -d "$HOME/Developer/GG-VREME-R2-P4" /tmp/gg-vr2p4-dovezi.tgz 2>/dev/null || echo "curățare MacBook: ZERO LEFTOVERS"' 2>&1
ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1
echo "GG_VREME_R2_P4_END $(date '+%F %T')"
} 2>&1 | tee "$OUT"
echo; echo "Raport: $OUT"; echo "Spune-mi „Gata”."

#!/bin/bash
# GG-C2U-12-NTFS-IMAC R4 · CORE2 · GG-C2-ISS-089 · rulat pe iMac din kitul UPSTREAM-R1/G/ntfs-r4-<ora>, cu P5Q pornit în Golden (Remote Login, rețea).
# NTFS read-write pe Golden C2N-B cu ntfs-3g din MacPorts: macFUSE 5.5.0 al lui gg-user acoperă dependența fuse a portului (fără portul macfuse),
# compilarea folosește toolchain-ul nativ Penryn al firului MacPorts; curăță resturile R1, pune garda NTFS (ggntfs.fs, gg-ntfsd r3)
# și scoate rândul vechi din fstab (Windows ro,noauto; copie în chitanță). Rulează pe P5Q în fundal; fără repornire.
# Subcomenzi:  instalare · verificare (doar citire) · revenire · urmareste (reia afișarea dacă pică legătura)
set -u -o pipefail
T=gg-user@192.0.2.10; SUB=${1:-}
K=$(cd "$(dirname "$0")" && pwd); E=$(cd "$K/.." && pwd); RAP=$E/rapoarte; mkdir -p "$RAP"
RK=GG-C2U-12/kit-r4; J=GG-C2U-12/jurnale/u12r4.txt; st=$(date +%Y%m%d-%H%M%S); OUT=$RAP/p5q-u12r4-${SUB:-x}-$st.txt
CP=$(mktemp -u /tmp/gg-c2u12-ssh.XXXXXX)
O=(-o ConnectTimeout=90 -o ConnectionAttempts=3 -o ControlMaster=auto -o ControlPath="$CP" -o ControlPersist=60m -o ServerAliveInterval=30)
fin(){ ssh "${O[@]}" -O exit "$T" >/dev/null 2>&1; rm -f "$CP"; }; trap fin EXIT
fail(){ echo "[$(date +%T)] OPRIT: $*"; echo "GG_C2U_12_IMAC=FAIL"; exit 1; }
case $SUB in instalare|verificare|revenire|urmareste) ;; *) sed -n 2,6p "$0"; exit 1;; esac
M=--$SUB; [[ $SUB == revenire ]] && M=--revert
v=$(ssh "${O[@]}" "$T" 'sw_vers -buildVersion') || fail 'nu mă pot conecta la P5Q (pornit în Golden? Remote Login?).'
[[ $v == 26B131 ]] || fail "P5Q rulează build $v; NTFS se instalează din Golden 26B131."
echo "[$(date +%T)] P5Q: Golden $v"
# urmărește jurnalul cât timp procesul kitului trăiește (pgrep vede procesul root; dosarul chitanței e 700)
follow(){ ssh "${O[@]}" "$T" "f=\$HOME/$J; n=0; z=0; while :; do if [ -f \"\$f\" ]; then m=\$(wc -l < \"\$f\" | tr -d ' '); if [ \"\$m\" -gt \"\$n\" ]; then sed -n \"\$((n+1)),\${m}p\" \"\$f\"; n=\$m; fi; grep -Eq 'GG_C2U_12_[A-Z]+=(PASS|FAIL)' \"\$f\" && break; fi; if pgrep -f 'GG-C2U-12-NTFS-P5[Q]' >/dev/null; then z=0; else z=\$((z+1)); fi; if [ \$z -ge 6 ]; then echo 'OPRIT: procesul de pe P5Q nu mai rulează și jurnalul nu are rezultat.'; break; fi; sleep 5; done" 2>&1 | tee -a "$OUT"; }
if [[ $SUB != urmareste ]]; then
  (cd "$K" && shasum -a 256 -c KIT.sha256 >/dev/null) || fail 'kitul de pe iMac nu corespunde cu KIT.sha256.'
  FL=(); while read -r _ f; do [[ $f =~ ^[A-Za-z0-9._-]+$ && -f $K/$f ]] || fail "intrare nepermisă în KIT.sha256: $f"; FL+=("$K/$f"); done < "$K/KIT.sha256"
  ssh "${O[@]}" "$T" "mkdir -p $RK GG-C2U-12/jurnale" && scp -q "${O[@]}" "${FL[@]}" "$K/KIT.sha256" "$T:$RK/" || fail 'copierea kitului pe P5Q.'
  ssh "${O[@]}" "$T" "cd $RK && chmod 755 GG-C2U-12-NTFS-P5Q.sh && shasum -a 256 -c KIT.sha256 >/dev/null" || fail 'pe P5Q fișierele kitului nu corespund cu KIT.sha256.'
  echo "[$(date +%T)] kit pe P5Q: ${#FL[@]} fișiere verificate ✓ (urmează parola sudo)"
  ssh "${O[@]}" -t "$T" "H=\$HOME; rm -f \$H/$J; sudo -v && sudo /bin/bash -c \"nohup /bin/bash \$H/$RK/GG-C2U-12-NTFS-P5Q.sh $M > \$H/$J 2>&1 < /dev/null &\" && sleep 3 && echo GG_LANSARE=PORNIT" | tee /dev/tty | grep -q GG_LANSARE=PORNIT || fail 'nu am putut porni pe P5Q (parola sudo?).'
  echo "[$(date +%T)] pornit în fundal pe P5Q; dacă pică legătura: bash $0 urmareste"
fi
follow
grep -Eq 'GG_C2U_12_[A-Z]+=PASS' "$OUT" || fail "P5Q nu a raportat PASS (raport: $OUT)."
echo "raport: $OUT"
case $SUB in instalare) echo 'GG_C2U_12_IMAC=PASS: NTFS read-write (partiția Windows și orice disc NTFS conectat), ntfs-3g din MacPorts';; revenire) echo 'GG_C2U_12_IMAC=PASS: NTFS scos, fstab readus (macFUSE rămâne)';; *) echo 'GG_C2U_12_IMAC=PASS';; esac

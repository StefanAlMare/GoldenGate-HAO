#!/bin/bash
# GG-C2 ARHIVA-PROBA r3 · CORE2 · GG-C2-ISS-100 · rulat pe P5Q în Golden, ca utilizatorul. Doar măsurare: scrie numai în ~/GG-C2-ARH3,
# în /tmp/gg-arh3-<pid>.metallib (șters imediat) și în cache-uri Metal proprii (sufix gg-arh3-r-* / gg-arh3-l-*), pe care le scoate la
# sfârșit. Arhitectura falsă există doar în procesul gg_arh (class_addMethod pe clasa dispozitivului), nimic în sistem. Probele r1, r2
# (~/GG-C2-ARH, ~/GG-C2-ARH2) rămân neatinse.
# r3 (R8): r2 a arătat „Serialization of binaries to file failed” cu arhitectura falsă. Acum, pentru fiecare tip: arhiva GOALĂ serializată
# (fals-gol-scrie), apoi arhiva mică (fals-mic-scrie, cu eroarea întreagă și a doua încercare în /tmp); la sfârșit jurnalul unificat al
# proceselor gg_arh din fereastra probei (info + debug: motivele Metal) în rez/metal-jurnal.txt.
#   (jurnalul unificat se cere cu „command log”: funcția log() de mai jos e jurnalul probei și ar umbri comanda)
#   rapid  sincron, secunde: arhitectura (introspecția) + arhiva mică cu arhitectura falsă: scriere (și redeschidere în același proces),
#          verificare din alt proces cu cache Metal gol (FailOnBinaryArchiveMiss), subtip diferit (eșec curat așteptat), urmărirea
#          mesajelor pe care Metal le trimite arhitecturii (proxy). Tipurile din GG_ARH_CPUS, până la primul care scrie.
#          Gardă 300 s pe pas: R6 a măsurat 2 s pentru tot pasul mic (sursă 1,3 s, adăugare 94 ms), deci peste 100x marjă.
#   lent   detașat: intrările pcq din depozit (Xgc, TimgXc ...) cu tipul găsit: adăugarea (compilarea lentă, o dată, 11-21 min măsurat),
#          serializarea, apoi verificarea din alt proces cu cache Metal gol, doar din arhivă. Fără gardă (regula Alex 14.12).
export PATH=${GG_SIM_PATH:+$GG_SIM_PATH:}/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C   # GG_SIM_PATH: doar simularea kitului
F=${1:-}; [[ $F == rapid || $F == lent ]] || { echo "uz: gg-arh.sh rapid|lent"; exit 1; }
D=$HOME/GG-C2-ARH3; X=$D/bin/gg_arh; R=$D/rez; W=$D/lucru-$F; L=$D/.lucru-$F; P=${F:0:1}
mkdir -p "$R" || exit 1
if ! mkdir "$L" 2>/dev/null; then
  op=$(cat "$L/pid" 2>/dev/null); [[ -n $op ]] && ps -p "$op" -o command= 2>/dev/null | grep -q gg-arh && { echo "GG_ARH3 $F rulează deja (pid $op)"; exit 0; }
  rm -rf "${L:?}"; mkdir "$L" || exit 1; fi
echo $$ > "$L/pid"
C=$(getconf DARWIN_USER_CACHE_DIR); [[ -n $C && -d $C ]] || { echo "fără DARWIN_USER_CACHE_DIR" > "$R/eroare-$F.txt"; rm -rf "${L:?}"; exit 1; }
curata(){ rm -rf "${W:?}"; for d in "${C%/}"/gg-arh3-$P-*; do [[ -d $d && ${d##*/} == gg-arh3-$P-* ]] && rm -rf "${d:?}"; done; rm -rf "${L:?}"; }
trap curata EXIT
rm -rf "${W:?}"; mkdir -p "$W" || exit 1
ST="$HOME/Library/Application Support/GoldenGate/pcq/store"
log(){ echo "[$(date '+%F %T')] $*" >> "$R/jurnal.txt"; }
pas(){ # FIȘIER SUFIX GARDĂ-S MOD ARG...   (GARDĂ 0 = fără gardă)
  local f=$1 suf=gg-arh3-$P-$2 g=$3 t0=$SECONDS rc n=0 p; shift 3
  GG_DIR_SUFFIX=$suf nice -n 10 "$X" "$@" >> "$R/$f" 2>&1 & p=$!
  if (( g > 0 )); then while kill -0 $p 2>/dev/null; do sleep 1; n=$((n+1)); (( n >= g )) && { kill -9 $p 2>/dev/null; echo "GG_ARH gardă: oprit după $g s" >> "$R/$f"; break; }; done; fi
  wait $p; rc=$?
  echo "GG_ARH rc=$rc s=$((SECONDS-t0)) pas=$1 cpu=${GG_ARH_CPU:--} sub=${GG_ARH_SUB:--} urma=${GG_ARH_URMA:-0}" >> "$R/$f"
  log "$F $f $1 rc=$rc $((SECONDS-t0)) s cpu=${GG_ARH_CPU:--} sub=${GG_ARH_SUB:--} urma=${GG_ARH_URMA:-0}"; return $rc; }
if [[ $F == rapid ]]; then
  rm -f "$R/rapid.gata" "$R/arhitectura.txt" "$R/fals.txt" "$R/tip.txt" "$R/metal-jurnal.txt"
  T0=$(date '+%Y-%m-%d %H:%M:%S')
  log "start r3 rapid · unealta $(shasum -a 256 "$X" | cut -c1-16) · $(sw_vers -buildVersion)"
  pas arhitectura.txt arh 300 arhitectura
  ok=""
  for cpu in ${GG_ARH_CPUS:-0x1000016 0x1000014}; do
    [[ $cpu =~ ^0x[0-9a-fA-F]+$ ]] || continue
    export GG_ARH_CPU=$cpu GG_ARH_SUB=1; unset GG_ARH_URMA
    echo "== cpu $cpu sub 1: arhiva goală (fără funcții)" >> "$R/fals.txt"
    pas fals.txt "g-$cpu" 300 fals-gol-scrie "$W/gol-$cpu.metallib"
    echo "== cpu $cpu sub 1: scriere" >> "$R/fals.txt"
    if pas fals.txt "s-$cpu" 300 fals-mic-scrie "$W/mic-$cpu.metallib"; then ok=$cpu
      echo "== cpu $cpu sub 1: verificare din alt proces, cache Metal gol" >> "$R/fals.txt"
      pas fals.txt "v-$cpu" 300 fals-mic-verifica "$W/mic-$cpu.metallib"
      export GG_ARH_SUB=2; echo "== cpu $cpu sub 2: alt subtip (eșec curat așteptat, fără abort)" >> "$R/fals.txt"
      pas fals.txt "a-$cpu" 300 fals-mic-verifica "$W/mic-$cpu.metallib"
      export GG_ARH_SUB=1 GG_ARH_URMA=1; echo "== cpu $cpu sub 1: urmărirea mesajelor" >> "$R/fals.txt"
      pas fals.txt "u-$cpu" 300 fals-mic-scrie "$W/mic-u-$cpu.metallib"; unset GG_ARH_URMA
      break
    fi
    export GG_ARH_URMA=1; echo "== cpu $cpu sub 1: urmărirea mesajelor (scrierea a picat)" >> "$R/fals.txt"
    pas fals.txt "u-$cpu" 300 fals-mic-scrie "$W/mic-u-$cpu.metallib"; unset GG_ARH_URMA
  done
  echo "${ok:-niciunul}" > "$R/tip.txt"; log "rapid gata: tipul care scrie ${ok:-niciunul}"
  command log show --start "$T0" --info --debug --style compact --predicate 'process == "gg_arh"' > "$R/metal-jurnal.txt" 2>&1
  log "jurnalul unificat al gg_arh: $(grep -c . "$R/metal-jurnal.txt") rânduri"; date > "$R/rapid.gata"
  exit 0
fi
rm -f "$R/lent.gata"
cpu=$(cat "$R/tip.txt" 2>/dev/null)
if [[ ! $cpu =~ ^0x[0-9a-fA-F]+$ ]]; then log "lent: niciun tip nu scrie (rapid: ${cpu:-lipsă}); nimic de făcut"; date > "$R/lent.gata"; exit 0; fi
export GG_ARH_CPU=$cpu GG_ARH_SUB=1; unset GG_ARH_URMA
log "start r3 lent · tip $cpu · depozit: $(ls "$ST" 2>/dev/null | wc -l | tr -d ' ') intrări"
for e in "$ST"/[0-9a-f]*; do
  [[ -f $e/desc.plist && -f $e/v.air && -f $e/f.air ]] || continue; k=${e##*/}
  echo "== $k $(plutil -extract fragment raw "$e/desc.plist" 2>/dev/null)" >> "$R/intrari.txt"
  pas intrari.txt "$k-s" 0 fals-intrare-scrie "$e" "$W/$k.metallib" && pas intrari.txt "$k-v" 0 fals-intrare-verifica "$e" "$W/$k.metallib"
  rm -f "$W/$k.metallib"
done
log "lent gata"; date > "$R/lent.gata"

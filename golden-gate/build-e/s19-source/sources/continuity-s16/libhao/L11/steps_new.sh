num(){ printf '%s\n' "$2" | sed -n "s/.* $1=\([0-9]*\).*/\1/p" | head -1; }
real_tool(){ local c=$1 L; [ -x "$c" ] && [ -f "$c" ] || return 1; [ -f /usr/bin/otool ] && [ "$c" != /usr/bin/otool ] && cmp -s "$c" /usr/bin/otool && return 1
  L=$(mo deps "$c" 2>/dev/null) || return 1; [ -n "$(printf '%s\n' "$L" | grep -v -E 'libxcselect|libSystem' | grep .)" ]; }
echo "=== 11: AOTBURST pe L11 (GG-ISS-053, patch 31): 2000 de funcții mici din cache AOT leneș și prin JIT; ieșirea = oracolul, nicio pagină refuzată"
WF=0; chmod +x burst-copy.x86_64; codesign -s - -f burst-copy.arm64e burst-chain.arm64e burst-threads.arm64e burst-copy.x86_64 > /dev/null 2>&1
t 60 ./burst-copy.x86_64 < /dev/null > bo-copy.out 2>&1
[ "$(cat bo-copy.out)" = "$(cat burst-copy.exp)" ] && ok "oracolul nativ x86_64 copy = suma calculată ($(cat burst-copy.exp)); chain $(cat burst-chain.exp), threads $(cat burst-threads.exp) (calculate)" || stop "oracolul nativ copy [$(head -1 bo-copy.out)] diferă de suma calculată [$(cat burst-copy.exp)]"
for m in copy chain threads; do e=$(cat burst-$m.exp)
  mkdir -m 700 ab-$m; lung 900 "AOT privat burst $m" "$H" --aot --cache "$W/ab-$m" "$W/burst-$m.arm64e" > ab-$m.log 2>&1
  t 180 env HAO_CACHE="$W/ab-$m" "$H" --stats "$W/burst-$m.arm64e" < /dev/null > ab-$m.out 2> ab-$m.err; r=$?
  l=$(grep '^hao-jit: aot_blocks=' ab-$m.err | tail -1); bl=$(num aot_blocks "$l"); lb=$(num aot_lazy_blobs "$l"); bu=$(num aot_lazy_bursts "$l"); wx=$(num wx_writes "$l"); rf=$(num wx_refused "$l")
  echo "    ${m}: aot_blocks=${bl:-?} aot_lazy_blobs=${lb:-?} aot_lazy_bursts=${bu:-?} wx_writes=${wx:-?} wx_refused=${rf:-?} ($(sig $r))"
  if [ "$r" = 0 ] && [ "$(cat ab-$m.out)" = "$e" ] && [ "${lb:-0}" -ge 1 ] && [ "${bu:-0}" -ge 1 ] && [ "${rf:-x}" = 0 ]; then ok "AOTBURST ${m}: $e = oracolul, din cache leneș (${lb} blob, ${bu} rafale), 0 pagini refuzate"
  else WF=1; ko "AOTBURST ${m}: [$(head -1 ab-$m.out)] față de [$e], $(sig $r), blobs=${lb:-?} bursts=${bu:-?} refused=${rf:-?}; $(grep -m1 -E '^hao' ab-$m.err | cut -c1-160)"; fi
  if [ -n "$bl" ] && [ -n "$wx" ] && [ $((wx*8)) -le "$bl" ]; then ok "AOTBURST ${m}: $wx aliasuri de scriere pentru $bl blocuri (cel mult 1 la 8, criteriul upstream)"
  else mkdir -m 700 ai-$m; lung 900 "AOT L10 burst $m" /usr/libexec/hao --aot --cache "$W/ai-$m" "$W/burst-$m.arm64e" > ai-$m.log 2>&1
    t 180 env HAO_CACHE="$W/ai-$m" /usr/libexec/hao --stats "$W/burst-$m.arm64e" < /dev/null > ai-$m.out 2> ai-$m.err
    li=$(grep '^hao-jit: aot_blocks=' ai-$m.err | tail -1); bi=$(num aot_blocks "$li"); wi=$(num wx_writes "$li")
    if [ -n "$bi" ] && [ -n "$wi" ] && [ $((wi*8)) -le "$bi" ]; then WF=1; ko "AOTBURST ${m}: ${wx:-?} aliasuri pentru ${bl:-?} blocuri, iar L10 instalat atinge 1 la 8 (${wi} pentru ${bi}): regres"
    else inf "AOTBURST ${m}: ${wx:-?} aliasuri pentru ${bl:-?} blocuri; nici L10 instalat nu atinge 1 la 8 (${wi:-?} pentru ${bi:-?})"; fi; fi
  t 300 env HAO_NO_AOT=1 "$H" --stats "$W/burst-$m.arm64e" < /dev/null > aj-$m.out 2> aj-$m.err; r=$?
  l=$(grep '^hao-jit: aot_blocks=' aj-$m.err | tail -1); rf=$(num wx_refused "$l")
  [ "$r" = 0 ] && [ "$(cat aj-$m.out)" = "$e" ] && [ "${rf:-x}" = 0 ] && ok "JIT burst ${m} = oracolul, 0 pagini refuzate" || { WF=1; ko "JIT burst ${m}: [$(head -1 aj-$m.out)] față de [$e], $(sig $r), refused=${rf:-?}"; }
done
echo "=== 12: DSC (patch 32): liniile cache-ului arm64e pe L11 = pe L10 instalat (HAO_VERBOSE=2, adresele înlocuite cu 0x?)"
DF=0
nd(){ grep -E '^hao: (arm64e shared cache|dsc|mapped .* from the arm64e shared cache)' "$1" | sed -E 's/0x[0-9a-f]+/0x?/g' | LC_ALL=C sort; }
for k in i i2 c; do case $k in c) hh="$H";; *) hh=/usr/libexec/hao;; esac
  t 300 env HAO_NO_AOT=1 HAO_VERBOSE=2 "$hh" -- "$W/e-arm64-Onone" < /dev/null > dv-$k.out 2> dv-$k.err; echo $? > dv-$k.rc; nd dv-$k.err > dv-$k.txt; done
ni=$(grep -c . dv-i.txt); nc=$(grep -c . dv-c.txt)
grep -m1 '^hao: arm64e shared cache' dv-c.err | sed -E 's/ at 0x.*//' | cut -c1-160 | sed 's/^/    /'
if [ "$ni" -lt 1 ]; then DF=1; ko "DSC: L10 instalat nu a scris nicio linie a cache-ului arm64e ($(sig "$(cat dv-i.rc)"))"
elif ! cmp -s dv-i.txt dv-i2.txt; then
  if cmp -s dv-i.txt dv-c.txt || cmp -s dv-i2.txt dv-c.txt; then ok "DSC: $nc linii identice cu una din cele două rulări L10 (L10 nu e identic cu el însuși: $(diff dv-i.txt dv-i2.txt | grep -c '^[<>]') linii)"
  else inf "DSC: L10 diferă de el însuși în $(diff dv-i.txt dv-i2.txt | grep -c '^[<>]') linii, L11 diferă de L10 în $(diff dv-i.txt dv-c.txt | grep -c '^[<>]'); comparația exactă nu e posibilă"; diff dv-i.txt dv-c.txt | head -4 | cut -c1-200 | sed 's/^/    /'; fi
elif cmp -s dv-i.txt dv-c.txt; then ok "DSC: $nc linii identice cu L10 (imaginile, legăturile, selectorii, metadatele Swift, închiderea USD)"
else DF=1; ko "DSC: L10 $ni linii, L11 $nc, $(diff dv-i.txt dv-c.txt | grep -c '^[<>]') diferite"; diff dv-i.txt dv-c.txt | head -6 | cut -c1-200 | sed 's/^/    /'; fi
[ "$(cat dv-c.rc)" = 0 ] && cmp -s e-oracol-m.txt <(grep '^REZ' dv-c.out) && ok "DSC: programul rulat cu HAO_VERBOSE=2 pe L11 = oracolul" || { DF=1; ko "DSC: programul pe L11 cu HAO_VERBOSE=2: $(sig "$(cat dv-c.rc)")"; }
echo "=== 13: MEMORIA (patch 32): același program oaspete pe L10 instalat și pe L11, cu HAO_NO_AOT=1 (heap, vmmap)"
HP=""; VP=""; for c in /usr/bin/heap "$(xcode-select -p 2>/dev/null)/usr/bin/heap"; do real_tool "$c" && { HP=$c; break; }; done
for c in /usr/bin/vmmap "$(xcode-select -p 2>/dev/null)/usr/bin/vmmap"; do real_tool "$c" && { VP=$c; break; }; done
chmod +x mem-arm64; codesign -s - -f mem-arm64 > /dev/null 2>&1
mm(){ local k=$1; shift; "$@" "$W/mem-arm64" < /dev/null > mem-$k.out 2> mem-$k.err & local p=$! i=0
  while [ $i -lt 60 ] && ! grep -q 'GG-MEM pornit' mem-$k.out 2>/dev/null; do sleep 1; i=$((i+1)); kill -0 $p 2>/dev/null || break; done; sleep 3
  if kill -0 $p 2>/dev/null; then perl -e 'alarm 120; exec @ARGV' "$HP" $p > mem-$k.heap 2>&1 < /dev/null; [ -n "$VP" ] && perl -e 'alarm 60; exec @ARGV' "$VP" --summary $p > mem-$k.vm 2>&1 < /dev/null; fi
  kill $p 2>/dev/null; wait $p 2>/dev/null; }
if [ -z "$HP" ]; then inf "MEMORIA: heap real negăsit (doar shim), măsurarea sărită; nicio unealtă shim pornită"
else mm i env HAO_NO_AOT=1 /usr/libexec/hao --; mm c env HAO_NO_AOT=1 "$H" --
  for k in i c; do eval "sz_$k=\"\$(grep -m1 'nodes malloced - Sizes:' mem-$k.heap | sed 's/.*Sizes: //' | cut -c1-110)\""
    eval "by_$k=\"\$(grep -m1 -o -E 'All zones: [0-9]+ nodes \([0-9]+ bytes\)' mem-$k.heap | sed -E 's/.*\(([0-9]+) bytes\)/\1/')\""
    eval "fp_$k=\"\$(grep -m1 'Physical footprint:' mem-$k.vm 2>/dev/null | awk '{print \$3}')\""; done
  echo "    L10: Malloc ${by_i:-?} B, amprentă ${fp_i:-?}; mărimi: ${sz_i:-?}"; echo "    L11: Malloc ${by_c:-?} B, amprentă ${fp_c:-?}; mărimi: ${sz_c:-?}"
  if [ -z "$by_i" ] && [ -z "$by_c" ]; then inf "MEMORIA: heap nu a putut citi niciunul din procese fără root ($(head -1 mem-i.heap | cut -c1-80)); măsurarea rămâne pentru acceptanța S16"
  elif [ -z "$by_i" ] || [ -z "$by_c" ]; then DF=1; ko "MEMORIA: heap a citit doar unul din procese ($(head -1 mem-i.heap | cut -c1-80) / $(head -1 mem-c.heap | cut -c1-80))"
  else case " $sz_i " in *" 768KB[1] "*) case " $sz_c " in *" 768KB[1] "*) DF=1; ko "MEMORIA: blocul de 768 KB (D.ranges) e tot în L11";; *) ok "MEMORIA: blocul de 768 KB (D.ranges, 24 B × 32768) a dispărut în L11";; esac;; *) inf "MEMORIA: nici L10 nu are aici blocul de 768 KB";; esac
    [ "$by_c" -lt "$by_i" ] && ok "MEMORIA: Malloc viu L11 $by_c B < L10 $by_i B (−$(( (by_i-by_c)/1024 )) KB)" || { DF=1; ko "MEMORIA: Malloc viu L11 $by_c B, nu mai mic decât L10 $by_i B"; }; fi
  grep -q 'GG-MEM pornit' mem-c.out && ok "MEMORIA: programul a pornit pe L11" || { DF=1; ko "MEMORIA: programul nu a pornit pe L11: $(head -2 mem-c.err | tr '\n' ' ' | cut -c1-160)"; }
fi
echo "GG_L11_DSC=$([ $DF = 0 ] && echo PASS || echo FAIL)"
echo "=== 14: REFUZURI (patch 31): construcția de test (TEST_SWITCHES, nu se livrează) refuză fiecare a N-a citire înapoi; programele trebuie să dea tot oracolul"
RF=0; T14=$(date "+%Y-%m-%d %H:%M:%S"); cd "$A" || stop "arborele"
cpvt(){ local e; mkdir -p "$PVT" || return 1; for e in "$HL"/*; do [ "${e##*/}" = aot ] && continue; cp -Rp "$e" "$PVT/" || return 1; done; }
if lung 3600 "compilare libhao L11 de test (TEST_SWITCHES)" make CC="$CC" B=build-t TEST_SWITCHES=1 HAO_LIBDIR="$PVT" build-t/libhao.dylib > "$M/make-t.log" 2>&1 \
  && cpvt && nou build-t/libhao.dylib "$PVT/libhao.dylib" && chmod -R go-w "$PVT" \
  && lung 1200 "compilare hao-t" make CC="$CC" B=build-t TEST_SWITCHES=1 HAO_LIBDIR="$PVT" FRONT_LD="-Wl,-rpath,$PVT -Wl,-sectcreate,__RESTRICT,__restrict,/dev/null" build-t/hao > "$M/make-ht.log" 2>&1 && cp build-t/hao "$M/hao-t"; then
  HT="$M/hao-t"; cd "$W" || stop "$W"
  [ "$(mo count HAO_WX_REFUSE "$PVT/libhao.dylib")" -ge 1 ] && [ "$(mo count HAO_WX_REFUSE "$N")" = 0 ] && ok "comutatorul HAO_WX_REFUSE e doar în construcția de test, nu în L11" || { RF=1; ko "HAO_WX_REFUSE: test $(mo count HAO_WX_REFUSE "$PVT/libhao.dylib"), L11 $(mo count HAO_WX_REFUSE "$N") (L11 trebuie 0)"; }
  for m in copy chain threads; do e=$(cat burst-$m.exp)
    mkdir -m 700 at-$m; lung 900 "AOT de test burst $m" "$HT" --aot --cache "$W/at-$m" "$W/burst-$m.arm64e" > at-$m.log 2>&1
    for n in 3 7; do t 600 env HAO_CACHE="$W/at-$m" HAO_WX_REFUSE=$n "$HT" --stats "$W/burst-$m.arm64e" < /dev/null > rt-$m-$n.out 2> rt-$m-$n.err; r=$?
      l=$(grep '^hao-jit: aot_blocks=' rt-$m-$n.err | tail -1); rf=$(num wx_refused "$l")
      [ "$r" = 0 ] && [ "$(cat rt-$m-$n.out)" = "$e" ] && [ "${rf:-0}" -gt 0 ] && ok "REFUZ AOT ${m}, 1 din ${n}: oracolul, ${rf} pagini refuzate și ocolite" || { RF=1; ko "REFUZ AOT ${m}, 1 din ${n}: [$(head -1 rt-$m-$n.out)] față de [$e], $(sig $r), refused=${rf:-?}; $(grep -m1 -E '^hao' rt-$m-$n.err | cut -c1-140)"; }; done
    t 600 env HAO_NO_AOT=1 HAO_WX_REFUSE=5 "$HT" --stats "$W/burst-$m.arm64e" < /dev/null > rj-$m.out 2> rj-$m.err; r=$?
    l=$(grep '^hao-jit: aot_blocks=' rj-$m.err | tail -1); rf=$(num wx_refused "$l")
    [ "$r" = 0 ] && [ "$(cat rj-$m.out)" = "$e" ] && [ "${rf:-0}" -gt 0 ] && ok "REFUZ JIT ${m}, 1 din 5: oracolul, ${rf} pagini refuzate și ocolite" || { RF=1; ko "REFUZ JIT ${m}, 1 din 5: [$(head -1 rj-$m.out)] față de [$e], $(sig $r), refused=${rf:-?}"; }
  done
  t 300 env HAO_CACHE="$W/at-copy" "$HT" --stats "$W/burst-copy.arm64e" < /dev/null > r0.out 2> r0.err; l=$(grep '^hao-jit: aot_blocks=' r0.err | tail -1)
  [ "$(cat r0.out)" = "$(cat burst-copy.exp)" ] && [ "$(num wx_refused "$l")" = 0 ] && ok "fără comutator, construcția de test: 0 refuzuri (refuzurile vin doar din comutator)" || { RF=1; ko "fără comutator: [$(cat r0.out)] refused=$(num wx_refused "$l")"; }
  t 300 env HAO_NO_AOT=1 HAO_WX_REFUSE=5 "$HT" -- "$W/e-arm64-O" < /dev/null > re.raw 2>&1; grep '^REZ' re.raw > re.txt
  cmp -s e-oracol-m.txt re.txt && ok "REFUZ JIT 1 din 5, errnil (-O): oracolul" || { RF=1; ko "REFUZ errnil: $(diff e-oracol-m.txt re.txt | grep -c '^[<>]') linii diferite"; }
  t 300 env HAO_NO_AOT=1 HAO_WX_REFUSE=5 "$HT" -- "$W/s-arm64-O" < /dev/null > rs.raw 2>&1; grep '^REZ' rs.raw > rs.txt
  cmp -s s-oracol-all.txt rs.txt && ok "REFUZ JIT 1 din 5, STACKWORDS (-O): oracolul (71 linii)" || { RF=1; ko "REFUZ STACKWORDS: $(diff s-oracol-all.txt rs.txt | grep -c '^[<>]') linii diferite"; }
  t 300 env HAO_NO_AOT=1 HAO_WX_REFUSE=5 "$HT" -- "$W/d-arm64-O" < /dev/null > rd.raw 2> rd.err; grep '^REZ' rd.raw > rd.txt
  cmp -s d-oracol.txt rd.txt && ok "REFUZ JIT 1 din 5, ACFUNCS (-O): oracolul (7 linii)" || { RF=1; ko "REFUZ ACFUNCS: $(diff d-oracol.txt rd.txt | grep -c '^[<>]') linii diferite"; }
  nrs=$(cat rt-*.err rj-*.err 2>/dev/null | grep -c 'hao-refusal v1 kind=wx'); sleep 2
  nrl=$(log show --start "$T14" --style compact --predicate 'eventMessage CONTAINS "kind=wx"' 2>/dev/null | grep -v -E ' log\[[0-9]+:' | grep -c 'kind=wx')
  [ "$((nrs+nrl))" -ge 1 ] && ok "refuzul e înregistrat: $nrs linii hao-refusal kind=wx în ieșirile de diagnostic, $nrl în jurnalul unificat" || inf "nicio înregistrare kind=wx (diagnostic $nrs, jurnal $nrl); contorul wx_refused o arată"
else RF=1; ko "construcția de test nu s-a făcut: $(grep -m3 -E 'error' "$M/make-t.log" "$M/make-ht.log" 2>/dev/null | cut -c1-160 | tr '\n' ' ')"; cd "$W" 2>/dev/null; fi
echo "GG_L11_WX=$([ $WF = 0 ] && [ $RF = 0 ] && echo PASS || echo FAIL)"

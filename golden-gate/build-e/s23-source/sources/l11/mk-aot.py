# mk-aot.py — derivă GG-L11-AOT.command din GG-L11-Construire.command (r1, 14.12): aceeași probă, cu lansatoare de test DESCHISE pentru AOT și refuzuri.
import sys
src, dst = sys.argv[1], sys.argv[2]
s = open(src, encoding='utf-8').read()
def rep(old, new, n=1):
    global s
    c = s.count(old)
    if c != n: sys.exit('nepotrivire (%d în loc de %d): %r' % (c, n, old[:140]))
    s = s.replace(old, new)

# E1 antet
rep('# GG-L11-Construire r1 (14.12.2026; GG-ISS-053; regula proprietarul „reparații sistemice”) — PROBĂ PRIVATĂ PE MACBOOK, NIMIC INSTALAT, FĂRĂ SUDO.\n',
    '# GG-L11-AOT r1 (14.12.2026; GG-ISS-053) — PROBĂ PRIVATĂ PE MACBOOK, NIMIC INSTALAT, FĂRĂ SUDO. Derivată din GG-L11-Construire r1.\n'
    '# DE CE: în GG-L11-Construire (14.12 13:07) lansatorul privat hao-r era legat cu un segment __RESTRICT, ca lansatorul instalat; HAO îl tratează\n'
    '#   ca proces protejat și ignoră HAO_CACHE, --stats și HAO_WX_REFUSE („HAO_CACHE ignored (guarded process)”). Rezultatele programelor erau corecte,\n'
    '#   dar rulările „AOT privat” au mers prin JIT, iar contoarele AOT și refuzurile nu s-au putut citi. Greșeala e a comenzii, nu a lui L11.\n'
    '# CE SE SCHIMBĂ: hao-r rămâne protejat (paritate cu lansatorul instalat, pentru regresii); se adaugă hao-o (L11) și hao-o10 (L10, pentru\n'
    '#   comparație), lansatoare de test DESCHISE, fără __RESTRICT, folosite doar pentru AOT și contoare; construcția de test hao-t e și ea deschisă.\n'
    '#   Pasul T dovedește modul fiecărui lansator. Orice rulare AOT trebuie să arate aot_blocks > 0 (cache-ul chiar a servit), iar orice „ignored (”\n'
    '#   în ieșirea unui lansator deschis e FAIL. libhao L11 se compilează din nou și trebuie să fie bit cu bit ce95fb93 (construcție reproductibilă).\n'
    '# Nu suprascrie GG-ETAPA2/build/libhao-L11.dylib: copia reprodusă merge în build/libhao-L11-reprodus.dylib.\n'
    '# --- antetul comenzii de bază (GG-L11-Construire r1) ---\n')
rep('# Linia finală: GG_L11_CONSTRUIRE=PASS|FAIL (regresiile, ACFUNCS, WX și DSC PASS).\n',
    '# Linia finală: GG_L11_AOT=PASS|FAIL (reproducere, mod lansatoare, regresii, ACFUNCS, WX și DSC PASS).\n')
# E2 nume
rep('OUT="$D/rapoarte/L11-Construire-$S.txt"; CP="/tmp/gg-l11-%C"; FB="$D/l11/fx-$S"', 'OUT="$D/rapoarte/L11-AOT-$S.txt"; CP="/tmp/gg-l11a-%C"; FB="$D/l11/fxa-$S"')
# E13 nu în paralel cu comanda de bază
rep('{\necho "GG_L11_CONSTRUIRE start $(date \'+%F %T\')"\n',
    'pgrep -f "GG-L11-Construire.command" > /dev/null && { echo "STOP: GG-L11-Construire încă rulează pe iMac; pornește GG-L11-AOT după ce se termină"; exit 1; }\n'
    '{\necho "GG_L11_AOT start $(date \'+%F %T\')"\n')
rep('# Rezultat: GG-ETAPA2/build/libhao-L11.dylib + GG-ETAPA2/build/L11-candidat.txt. Raport: GG-ETAPA2/rapoarte/L11-Construire-<ora>.txt.\n',
    '# Rezultat: GG-ETAPA2/build/libhao-L11-reprodus.dylib + GG-ETAPA2/build/L11-AOT-candidat.txt. Raport: GG-ETAPA2/rapoarte/L11-AOT-<ora>.txt.\n')
# E5 lansatoarele deschise
rep('lung 1200 "compilare hao-r" make CC="$CC" B=build HAO_LIBDIR="$PV" FRONT_LD="-Wl,-rpath,$PV -Wl,-sectcreate,__RESTRICT,__restrict,/dev/null" build/hao > "$M/make-hao.log" 2>&1 && cp build/hao "$M/hao-r" || stop "hao-r"\n',
    'lung 1200 "compilare hao-r" make CC="$CC" B=build HAO_LIBDIR="$PV" FRONT_LD="-Wl,-rpath,$PV -Wl,-sectcreate,__RESTRICT,__restrict,/dev/null" build/hao > "$M/make-hao.log" 2>&1 && cp build/hao "$M/hao-r" || stop "hao-r"\n'
    'PV10="$M/priv10"; mkdir -p "$PV10" && for e in "$HL"/*; do [ "${e##*/}" = aot ] && continue; cp -Rp "$e" "$PV10/" || stop "oglinda L10"; done; chmod -R go-w "$PV10"\n'
    'rm -f build/hao; lung 1200 "compilare hao-o (lansator de test deschis, L11)" make CC="$CC" B=build HAO_LIBDIR="$PV" FRONT_LD="-Wl,-rpath,$PV" build/hao > "$M/make-hao-o.log" 2>&1 && cp build/hao "$M/hao-o" || stop "hao-o"\n'
    'rm -f build/hao; lung 1200 "compilare hao-o10 (lansator de test deschis, L10)" make CC="$CC" B=build HAO_LIBDIR="$PV10" FRONT_LD="-Wl,-rpath,$PV10" build/hao > "$M/make-hao-o10.log" 2>&1 && cp build/hao "$M/hao-o10" || stop "hao-o10"\n'
    '[ "$(mo sect __restrict "$M/hao-r")" -ge 1 ] && [ "$(mo sect __restrict "$M/hao-o")" = 0 ] && [ "$(mo sect __restrict "$M/hao-o10")" = 0 ] && ok "hao-r are __RESTRICT (ca lansatorul de bază); hao-o și hao-o10 nu (lansatoare de test, nu se livrează)" || stop "segmentul __RESTRICT al lansatoarelor nu e cel așteptat"\n'
    '[ "$(shasum -a 256 "$PV10/libhao.dylib" | cut -c1-8)" = 752866dd ] && ok "oglinda L10 (fără aot) are libhao L10 752866dd" || stop "oglinda L10"\n')
# E11 reproducere
rep('echo "  candidat L11: sha256 $SN, $(stat -f %z "$N") B, UUID $UN (instalat: $U0)"\n',
    'echo "  candidat L11: sha256 $SN, $(stat -f %z "$N") B, UUID $UN (instalat: $U0)"\n'
    '[ "$SN" = ce95fb93e01d7bd7fadcb9da15d23adad415491cae4d88ab613818cd339f698c ] && [ "$UN" = D69C6E80-C092-350B-ADF4-4DE761A0E9A0 ] && ok "L11 reprodus bit cu bit: ce95fb93, UUID D69C6E80 (ca în GG-L11-Construire 13:07)" || ko "L11 NU e reprodus: $SN / $UN (așteptat ce95fb93 / D69C6E80)"\n')
# E6 pasul T
rep('chmod -R go-w "$PV"; sleep 1\nT3=$(date "+%Y-%m-%d %H:%M:%S")\n',
    'chmod -R go-w "$PV"; sleep 1\n'
    'HO="$M/hao-o"; HO10="$M/hao-o10"\n'
    'num(){ printf \'%s\\n\' "$2" | sed -n "s/.* $1=\\([0-9]*\\).*/\\1/p" | head -1; }\n'
    'aotv(){ local l b; grep -q \'ignored (\' "$1" && { echo "ignorat: $(grep -m1 \'ignored (\' "$1" | cut -c1-100)"; return; }; l=$(grep \'^hao-jit: aot_blocks=\' "$1" | tail -1); b=$(num aot_blocks "$l"); [ -n "$b" ] && [ "$b" -gt 0 ] && echo "=$b" || echo "fără blocuri AOT (aot_blocks=${b:-?})"; }\n'
    'echo "=== T: modul lansatoarelor (cauza contoarelor lipsă din GG-L11-Construire 13:07)"\n'
    'chmod +x e-arm64-O; t 120 env HAO_NO_AOT=1 "$H" --stats "$W/e-arm64-O" < /dev/null > tr.out 2> tr.err; t 120 env HAO_NO_AOT=1 "$HO" --stats "$W/e-arm64-O" < /dev/null > to.out 2> to.err\n'
    't 120 env HAO_NO_AOT=1 "$HO10" --stats "$W/e-arm64-O" < /dev/null > to10.out 2> to10.err\n'
    'grep -q \'ignored (guarded process)\' tr.err && ! grep -q \'^hao-jit: aot_blocks=\' tr.err && ok "hao-r (cu __RESTRICT) e proces protejat: $(grep -m1 \'ignored (\' tr.err | cut -c1-80) — explică contoarele \'?\' din 13:07" || inf "hao-r: [$(grep -m1 \'^hao\' tr.err | cut -c1-120)]"\n'
    'for x in o o10; do f=to.err; [ $x = o10 ] && f=to10.err\n'
    '  ! grep -q \'ignored (\' $f && grep -q \'^hao-jit: aot_blocks=\' $f && ok "hao-$x e deschis: --stats onorat, nicio comandă ignorată" || { codesign -d --entitlements - "$M/hao-$x" 2>&1 | tail -4 | sed \'s/^/    /\'; stop "hao-$x nu e deschis: [$(grep -m1 -E \'ignored|^hao\' $f | cut -c1-140)]"; }; done\n'
    'T3=$(date "+%Y-%m-%d %H:%M:%S")\n')
# E7 variantele aot
rep('aot) cmd=(env HAO_CACHE="$W/aots" "$H" -- "$W/s-arm64-O");;', 'aot) cmd=(env HAO_CACHE="$W/aots" "$HO" --stats -- "$W/s-arm64-O");;')
rep('aot) cmd=(env HAO_CACHE="$W/aotd" "$H" -- "$W/d-arm64-O");;', 'aot) cmd=(env HAO_CACHE="$W/aotd" "$HO" --stats -- "$W/d-arm64-O");;')
rep('aot) cmd=(env HAO_CACHE="$W/aote" "$H" -- "$W/e-arm64-O");;', 'aot) cmd=(env HAO_CACHE="$W/aote" "$HO" --stats -- "$W/e-arm64-O");;')
rep('aot) cmd=(env HAO_CACHE="$W/aot" "$H" -- "$F");;', 'aot) cmd=(env HAO_CACHE="$W/aot" "$HO" --stats -- "$F");;')
# E8 dovada că cache-ul a servit
rep('lung 900 "AOT privat ACFUNCS" "$H" --aot', 'lung 900 "AOT privat ACFUNCS" "$HO" --aot')
rep('if [ "$na" -gt 0 ]; then dr aot; e=$(dst aot); [ "$e" = "=" ] && ok "ACFUNCS AOT privat ($na fișiere) = oracolul" || { AF=1; ko "ACFUNCS AOT privat: $e"; }; else inf "AOT privat ACFUNCS fără cache: $(tail -1 aotd.log | cut -c1-120)"; fi',
    'if [ "$na" -gt 0 ]; then dr aot; e=$(dst aot); v=$(aotv d-aot.err); [ "$e" = "=" ] && [ "${v:0:1}" = "=" ] && ok "ACFUNCS AOT privat ($na fișiere) = oracolul, servit din cache (aot_blocks=${v#=})" || { AF=1; ko "ACFUNCS AOT privat: $e; cache: $v"; }; else AF=1; ko "AOT privat ACFUNCS fără cache: $(tail -1 aotd.log | cut -c1-120)"; fi')
rep('lung 900 "AOT privat errnil" "$H" --aot', 'lung 900 "AOT privat errnil" "$HO" --aot')
rep('if [ "$na" -gt 0 ]; then er aot m; [ "$(est aot m)" = "=" ] && ok "errnil AOT privat ($na fișiere) = nativ" || ko "errnil AOT privat: $(est aot m)"; else inf "AOT privat errnil fără cache: $(tail -1 aote.log | cut -c1-120)"; fi',
    'if [ "$na" -gt 0 ]; then er aot m; v=$(aotv e-aot-m.raw); [ "$(est aot m)" = "=" ] && [ "${v:0:1}" = "=" ] && ok "errnil AOT privat ($na fișiere) = nativ, servit din cache (aot_blocks=${v#=})" || ko "errnil AOT privat: $(est aot m); cache: $v"; else ko "AOT privat errnil fără cache: $(tail -1 aote.log | cut -c1-120)"; fi')
rep('lung 900 "AOT privat GENRES" "$H" --aot', 'lung 900 "AOT privat GENRES" "$HO" --aot')
rep('if [ "$na" -gt 0 ]; then run aot all $ALL; [ "$(st aot all)" = "=" ] && ok "GENRES AOT privat ($na fișiere) = nativ" || ko "GENRES AOT privat: $(st aot all)"; else inf "GENRES AOT privat fără cache: $(tail -1 aot.log | cut -c1-120)"; fi',
    'if [ "$na" -gt 0 ]; then run aot all $ALL; v=$(aotv o-aot-all.raw); [ "$(st aot all)" = "=" ] && [ "${v:0:1}" = "=" ] && ok "GENRES AOT privat ($na fișiere) = nativ, servit din cache (aot_blocks=${v#=})" || ko "GENRES AOT privat: $(st aot all); cache: $v"; else ko "GENRES AOT privat fără cache: $(tail -1 aot.log | cut -c1-120)"; fi')
rep('lung 900 "AOT privat STACKWORDS" "$H" --aot', 'lung 900 "AOT privat STACKWORDS" "$HO" --aot')
rep('if [ "$na" -gt 0 ]; then sw aot all; e=$(sst aot all); [ "$e" = "=" ] && ok "STACKWORDS AOT privat ($na fișiere) = nativ" || ko "STACKWORDS AOT privat: $e"; else inf "AOT privat STACKWORDS fără cache: $(tail -1 aots.log | cut -c1-120)"; fi',
    'if [ "$na" -gt 0 ]; then sw aot all; e=$(sst aot all); v=$(aotv s-aot-all.raw); [ "$e" = "=" ] && [ "${v:0:1}" = "=" ] && ok "STACKWORDS AOT privat ($na fișiere) = nativ, servit din cache (aot_blocks=${v#=})" || ko "STACKWORDS AOT privat: $e; cache: $v"; else ko "AOT privat STACKWORDS fără cache: $(tail -1 aots.log | cut -c1-120)"; fi')
# E9 pasul 11
rep('num(){ printf \'%s\\n\' "$2" | sed -n "s/.* $1=\\([0-9]*\\).*/\\1/p" | head -1; }\nreal_tool(){', 'real_tool(){')
rep('lung 900 "AOT privat burst $m" "$H" --aot', 'lung 900 "AOT privat burst $m" "$HO" --aot')
rep('t 180 env HAO_CACHE="$W/ab-$m" "$H" --stats', 't 180 env HAO_CACHE="$W/ab-$m" "$HO" --stats')
rep('lung 900 "AOT L10 burst $m" /usr/libexec/hao --aot', 'lung 900 "AOT L10 (hao-o10) burst $m" "$HO10" --aot')
rep('t 180 env HAO_CACHE="$W/ai-$m" /usr/libexec/hao --stats', 't 180 env HAO_CACHE="$W/ai-$m" "$HO10" --stats')
rep('iar L10 instalat atinge 1 la 8', 'iar L10 atinge 1 la 8')
rep('nici L10 instalat nu atinge 1 la 8', 'nici L10 nu atinge 1 la 8')
rep('t 300 env HAO_NO_AOT=1 "$H" --stats "$W/burst-$m.arm64e" < /dev/null > aj-$m.out 2> aj-$m.err; r=$?',
    't 300 env HAO_NO_AOT=1 "$HO" --stats "$W/burst-$m.arm64e" < /dev/null > aj-$m.out 2> aj-$m.err; r=$?')
rep('done\necho "=== 12:', 'done\nni=$(cat ab-*.err ai-*.err aj-*.err 2>/dev/null | grep -c \'ignored (\'); [ "$ni" = 0 ] && ok "AOTBURST: nicio comandă ignorată de lansatoarele deschise" || { WF=1; ko "AOTBURST: $ni linii „ignored (” în ieșirile lansatoarelor deschise"; }\necho "=== 12:')
# E10 pasul 14: construcția de test deschisă
rep('FRONT_LD="-Wl,-rpath,$PVT -Wl,-sectcreate,__RESTRICT,__restrict,/dev/null" build-t/hao', 'FRONT_LD="-Wl,-rpath,$PVT" build-t/hao')
rep('  HT="$M/hao-t"; cd "$W" || stop "$W"\n',
    '  HT="$M/hao-t"; cd "$W" || stop "$W"\n'
    '  [ "$(mo sect __restrict "$HT")" = 0 ] && ok "hao-t (construcția de test) e deschis, fără __RESTRICT" || { RF=1; ko "hao-t are __RESTRICT"; }\n')
rep('  nrs=$(cat rt-*.err rj-*.err 2>/dev/null | grep -c \'hao-refusal v1 kind=wx\'); sleep 2\n',
    '  ni=$(cat rt-*.err rj-*.err r0.err rd.err 2>/dev/null | grep -c \'ignored (\'); [ "$ni" = 0 ] && ok "REFUZURI: HAO_WX_REFUSE și HAO_CACHE onorate (nicio linie „ignored (”)" || { RF=1; ko "REFUZURI: $ni linii „ignored (” (comutatorul de test nu a lucrat)"; }\n'
    '  nrs=$(cat rt-*.err rj-*.err 2>/dev/null | grep -c \'hao-refusal v1 kind=wx\'); sleep 2\n')
# E4 sfârșitul: copia reprodusă separat
rep('LB="$D/build/libhao-L11.dylib"; LOK=0', 'LB="$D/build/libhao-L11-reprodus.dylib"; LOK=0')
rep('"$D/build/L11-candidat.txt" 2>/dev/null; then', '"$D/build/L11-AOT-candidat.txt" 2>/dev/null; then')
rep('(+ build/L11-candidat.txt)', '(+ build/L11-AOT-candidat.txt); trebuie să fie ce95fb93, ca build/libhao-L11.dylib')
rep('echo "GG_L11_CONSTRUIRE_END $(date \'+%F %T\')"', 'echo "GG_L11_AOT_END $(date \'+%F %T\')"')
rep('F=FAIL; [ "${V:-}" = PASS ]', 'F=FAIL; [ "$(shasum -a 256 "$D/build/libhao-L11-reprodus.dylib" 2>/dev/null | cut -c1-8)" = ce95fb93 ] && [ "${V:-}" = PASS ]')
rep('echo "GG_L11_CONSTRUIRE=$F"', 'echo "GG_L11_AOT=$F"; echo "Spune-mi „gata L11 AOT”."')
open(dst, 'w', encoding='utf-8').write(s)
print('ok')

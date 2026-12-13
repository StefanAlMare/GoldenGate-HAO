#!/bin/bash
# negative R292 (componentele modificate) + recuperarea din exemplarul independent
S=/tmp/sim5; K=$S/home/GG-C2N/kit; CPD=$S/home/GG-C2N/copie-R271; export SIMST=$S/st GG_DEVR=$S/dev SIMTREE=$S/tree PATH=$S/bin:$PATH
R() { bash $K/GG-C2N-05-P5Q.sh "$@" 2>&1; }
tok() { cat $K/stare/token.txt; }
kitsum() { (cd $K && shasum -a 256 GG-C2N-05-P5Q.sh GG-C2N-05-CONTRACT.md GG-C2N-B.conf GG-C2N-B.system-files.sha256 GG-C2N-B.installed-meta.txt GG-C2N-B.dmg.sha256 > KIT.sha256); }
ind() { IFS='|' read -r PS RAW GZS GZB _ < $K/stare/copie.ok; printf '%s|%s|%s\n' "$GZS" "$RAW" "iMac:/Users/gg/sim" > $K/jurnale/copie-independenta.ok; mkdir -p $S/imac; cp $CPD/R271-partitie.raw.gz $S/imac/; }
setst() { python3 -c "import json;s=json.load(open('$SIMST/state.json'));$1;json.dump(s,open('$SIMST/state.json','w'))"; }
chk() { local out=$3 d=$(sha256sum $S/dev/rdisk0s6 | cut -c1-16)
  if echo "$out" | grep -q "=FAIL" && echo "$out" | grep -Eq "$2" && ! echo "$out" | grep -q '=== SCRIERE'; then
    echo "NEG $1: OK ($(echo "$out" | grep -m1 OPRIT | sed 's/.*OPRIT: //' | cut -c1-95)) dev=$d"
  else echo "NEG $1: ESEC"; echo "$out" | tail -4; fi; }
pos() { if echo "$3" | grep -q "GG_C2N_05_.*=PASS"; then echo "POZ $1: OK ($2)"; else echo "POZ $1: ESEC"; echo "$3" | tail -4; fi; }
full() { R --verificare >/dev/null; R --copie $(tok) >/dev/null; ind; }

$S/setup.sh >/dev/null; echo 'PATH=/x' >> $K/GG-C2N-B.conf; kitsum; chk conf-cheie-nepermisa 'cheie nepermisă' "$(R --verificare)"
$S/setup.sh >/dev/null; sed -i 's#^DMG_NAME=.*#DMG_NAME=../../etc/passwd#' $K/GG-C2N-B.conf; kitsum; chk conf-valoare-nepermisa 'valoare nepermisă pentru DMG_NAME' "$(R --verificare)"
$S/setup.sh >/dev/null; rm -f /tmp/gg-pwned; sed -i 's#^DMG_SHA=.*#DMG_SHA=$(touch /tmp/gg-pwned)#' $K/GG-C2N-B.conf; kitsum; out=$(R --verificare); chk conf-fara-executie 'valoare nepermisă pentru DMG_SHA' "$out"; [[ -e /tmp/gg-pwned ]] && echo '  !! conf a fost executată' || echo '  conf neexecutată ✓'
$S/setup.sh >/dev/null; sed -i '/^R271_SNAP=/d' $K/GG-C2N-B.conf; kitsum; chk conf-cheie-lipsa 'lipsește R271_SNAP' "$(R --verificare)"
$S/setup.sh >/dev/null; chk efi-neverificabil 'EFI nu poate fi verificat' "$(SIM_EFI_FAIL=1 R --verificare)"
$S/setup.sh >/dev/null; full; chk efi-neverificabil-la-instalare 'EFI nu se poate verifica' "$(SIM_EFI_FAIL=1 R --instalare $(tok))"
$S/setup.sh >/dev/null; full; setst "s.setdefault('media',{})['disk0']='ALT SSD'"; chk disc-schimbat 'nu mai este cel de la --verificare' "$(R --instalare $(tok))"
$S/setup.sh >/dev/null; full; touch -r $K/GG-C2N-B.dmg $S/ref; printf Q | dd of=$K/GG-C2N-B.dmg bs=1 seek=777 conv=notrunc 2>/dev/null; touch -r $S/ref $K/GG-C2N-B.dmg; chk imagine-alterata-aceeasi-amprenta 'are acum SHA-256' "$(R --instalare $(tok))"
$S/setup.sh >/dev/null; R --verificare >/dev/null; sleep 60 & sp=$!; mkdir $K/stare/blocare; echo "$sp|alt|--copie" > $K/stare/blocare/pid; chk executie-concurenta 'altă execuție' "$(R --copie $(tok))"; kill $sp
[[ -d $K/stare/blocare ]] && echo '  blocarea celeilalte execuții lăsată neatinsă ✓'; rm -rf $K/stare/blocare
$S/setup.sh >/dev/null; R --verificare >/dev/null; mkdir $K/stare/blocare; echo "999999|mort|--copie" > $K/stare/blocare/pid; out=$(R --copie $(tok)); pos blocare-ramasa-preluata "$(echo "$out" | grep -o 'blocare rămasă[^;]*' | head -1)" "$out"
$S/setup.sh >/dev/null; full; R --instalare $(tok) >/dev/null; setst "s['parts'][5]['uuid']='ALT-UUID'"; chk revenire-partitie-alt-uuid 'are UUID' "$(R --revenire $(tok))"
# recuperarea din exemplarul independent: local lipsă, apoi local corupt
$S/setup.sh >/dev/null; O=$(sha256sum $S/dev/rdisk0s6|cut -c1-16); full; R --instalare $(tok) >/dev/null
mv $CPD/R271-partitie.raw.gz $S/pus-deoparte.gz; chk revenire-local-lipsa 'copia locală .* lipsește' "$(R --revenire $(tok))"
cp $S/imac/R271-partitie.raw.gz $CPD/; [[ $(sha256sum < $CPD/R271-partitie.raw.gz | cut -c1-64) == "$GZS" ]] && echo '  restituit din exemplarul independent, SHA gz ✓'
out=$(R --revenire $(tok)); pos recuperare-din-independent "partiția = original: $([[ $(sha256sum $S/dev/rdisk0s6|cut -c1-16) == $O ]] && echo da || echo NU)" "$out"
$S/setup.sh >/dev/null; O=$(sha256sum $S/dev/rdisk0s6|cut -c1-16); full; R --instalare $(tok) >/dev/null
printf Z | dd of=$CPD/R271-partitie.raw.gz bs=1 seek=300 conv=notrunc 2>/dev/null; chk revenire-local-corupt 'copia nu mai corespunde' "$(R --revenire $(tok))"
mv $CPD/R271-partitie.raw.gz $CPD/R271-partitie.raw.gz.inlocuit; cp $S/imac/R271-partitie.raw.gz $CPD/
out=$(R --revenire $(tok)); pos recuperare-din-independent-dupa-corupere "partiția = original: $([[ $(sha256sum $S/dev/rdisk0s6|cut -c1-16) == $O ]] && echo da || echo NU)" "$out"

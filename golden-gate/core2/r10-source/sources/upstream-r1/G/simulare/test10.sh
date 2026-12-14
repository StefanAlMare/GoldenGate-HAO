#!/bin/bash
# test10 · calificarea în simulare a GG-C2U-10-P5Q: pozitive (verificare, instalare, reluare, revenire exactă fără resturi, reinstalare,
# originale 2.0.10, volume montate de Tahoe, bless eșuat, scriere întreruptă) și negative (oprire înainte de orice scriere)
D=$(cd "$(dirname "$0")" && pwd); S=/tmp/sim10; K=$S/home/GG-C2U-10/kit; O=$S/home/GG-C2U-10/orig
AIRB=System/Library/Extensions/GeForceAIRPlugin.bundle/Contents/MacOS
DRVB=System/Library/Extensions/GeForceMTLDriver.bundle/Contents
XPC=System/Library/Frameworks/Metal.framework/Versions/A/XPCServices/MTLCompilerService.xpc/Contents
SNAP0=com.apple.bless.00000000-0000-4000-8000-000000000005
P=0; F=0
ok(){ echo "  PASS  $*"; P=$((P+1)); }; ko(){ echo "  FAIL  $*"; F=$((F+1)); }
run(){ bash $D/run10.sh "$@" > $S/last.log 2>&1; echo $?; }
dig(){ ( cd $S/tree && find sys -print0 | sort -z | xargs -0 -I{} sh -c 'if [ -f "{}" ]; then echo "F {} $(sha256sum "{}" | cut -c1-16) $(stat -c %a:%u:%g "{}")"; else echo "D {}"; fi' ); }
all(){ dig; python3 -c "import json;s=json.load(open('$S/state.json'));print(s['rootto'],len(s['snaps']))"; ls -la $O 2>/dev/null | awk '{print $NF}'; }
fresh(){ VAR=${1:-209} bash $D/setup10.sh >/dev/null; }
snapst(){ python3 -c "import json;print(json.load(open('$S/state.json'))['rootto'])"; }
setst(){ python3 -c "import json,sys;p='$S/state.json';s=json.load(open(p));s.update(json.loads(sys.argv[1]));[s.pop(k) for k in json.loads(sys.argv[2])];json.dump(s,open(p,'w'))" "$1" "${2:-[]}"; }
PATHS="usr/lib/hao/libggc2-mtld.dylib usr/lib/hao/libggc2-mtlc.dylib $XPC/MacOS/libMTLRestore.dylib $XPC/_CodeSignature/CodeResources $XPC/MacOS/MTLCompilerService $DRVB/MacOS/GeForceMTLDriver"
FILES="libggc2-mtld.dylib libggc2-mtlc.dylib libMTLRestore.dylib CodeResources MTLCompilerService GeForceMTLDriver"
cand_ok(){ local r=$1 i=0 p f; set -- $FILES; for p in $PATHS; do i=$((i+1)); f=$(eval echo \${$i}); cmp -s $K/$f "$r/$p" || return 1; done; }
rest_same(){ local ex=""; for p in $PATHS; do ex="$ex ! -path ./$p"; done
  diff <(cd $1 && eval find . -type f $ex -exec sha256sum {} + | sort) <(cd $2 && eval find . -type f $ex -exec sha256sum {} + | sort) >/dev/null; }
echo '== pozitive'
fresh; dig > $S/initial.dig; all > $S/pre.all
r=$(run --verificare); [[ $r == 0 ]] && grep -q 'GG_C2U_10_VERIFICARE=PASS' $S/last.log && grep -q 'System viu: oooooo · snapshot de pornire .*: oooooo ' $S/last.log && cmp -s <(all) $S/pre.all && ok 'verificare: oooooo, nicio scriere' || { ko "verificare rc=$r"; tail -3 $S/last.log; }
r=$(run --instalare); [[ $r == 0 ]] && grep -q 'GG_C2U_10_INSTALARE=PASS' $S/last.log && grep -q 'în snapshotul nou .*: gărzile Kepler (6 fișiere candidat) ✓' $S/last.log && ok 'instalare' || { ko "instalare rc=$r"; tail -5 $S/last.log; }
N=$S/tree/snaps/$(snapst); cand_ok $N && rest_same $N $S/tree/snaps/$SNAP0 && ok 'snapshotul de pornire nou: cele 6 candidate, restul identic cu C57D92A6' || ko 'snapshotul nou nu e cel așteptat'
[[ $(stat -c %a:%u:%g $N/usr/lib/hao/libggc2-mtld.dylib) == $(stat -c %a:%u:%g $N/usr/lib/hao/libhao.dylib) && $(stat -c %a:%u:%g $N/usr/lib/hao/libggc2-mtlc.dylib) == $(stat -c %a:%u:%g $N/usr/lib/hao/libhao.dylib) ]] && ok 'fișierele noi au modul și proprietarul vecinului libhao' || ko 'atributele fișierelor noi'
[[ $(stat -c %a $N/$XPC/_CodeSignature/CodeResources) == 644 && $(stat -c %a $N/$DRVB/MacOS/GeForceMTLDriver) == 755 ]] && ok 'fișierele înlocuite își păstrează modul (sigiliul 644, driverul 755)' || ko 'modul fișierelor înlocuite'
[[ -f $O/gata && $(ls $O | grep -c -v -e gata -e SHA256 -e atribute.txt) == 4 ]] && (cd $O && sha256sum -c --quiet SHA256) && cmp -s $O/GeForceMTLDriver $S/tree/snaps/$SNAP0/$DRVB/MacOS/GeForceMTLDriver && cmp -s $O/CodeResources $S/tree/snaps/$SNAP0/$XPC/_CodeSignature/CodeResources && ok 'originalele OCLP: 4 fișiere + sumă + atribute' || ko 'originalele'
[[ $(grep -c '|lipsa$' $O/atribute.txt) == 2 && $(grep -c '|755|0:0|-$' $O/atribute.txt) == 3 && $(grep -c '|644|0:0|-$' $O/atribute.txt) == 1 ]] && ok 'atributele originalelor (2 fișiere noi, 3×755, sigiliul 644)' || { ko 'atribute'; cat $O/atribute.txt; }
[[ -z $(find $S/tree/sys -name '*.ggu10') ]] && ok 'fără fișiere temporare rămase' || ko 'temporare rămase'
dig > $S/after1.dig; all > $S/after1.all
r=$(run --instalare); [[ $r == 0 ]] && grep -q 'are deja gărzile Kepler' $S/last.log && grep -q 'sunt deja în .*verificate' $S/last.log && cmp -s <(all) $S/after1.all && ok 'reluare idempotentă (nimic schimbat)' || { ko "reluare rc=$r"; tail -3 $S/last.log; }
r=$(run --revert); [[ $r == 0 ]] && grep -q 'GG_C2U_10_REVERT=PASS' $S/last.log && grep -q 'în snapshotul nou .*: originalele OCLP, fără libggc2 ✓' $S/last.log && ok 'revenire' || { ko "revenire rc=$r"; tail -5 $S/last.log; }
diff <(dig) $S/initial.dig > $S/rev.diff && ok 'după revenire: System = starea de dinainte exact (fără libggc2, conținut, mod, proprietar)' || { ko 'revenirea nu e exactă'; head $S/rev.diff; }
[[ ! -e $S/tree/snaps/$(snapst)/usr/lib/hao/libggc2-mtld.dylib && ! -e $S/tree/snaps/$(snapst)/usr/lib/hao/libggc2-mtlc.dylib ]] && ok 'în snapshotul revenirii bibliotecile noi lipsesc (fără resturi)' || ko 'resturi libggc2 în snapshot'
r=$(run --revert); [[ $r == 0 ]] && grep -q 'are deja originalele OCLP' $S/last.log && ok 'revenire repetată: deja originalele' || ko "revenire repetată rc=$r"
r=$(run --instalare); [[ $r == 0 ]] && grep -q 'GG_C2U_10_INSTALARE=PASS' $S/last.log && ok 'reinstalare după revenire (originalele păstrate)' || ko "reinstalare rc=$r"
echo '== originale PSP 2.0.10'
fresh 2010; dig > $S/i2010.dig; r=$(run --instalare); [[ $r == 0 ]] && cand_ok $S/tree/snaps/$(snapst) && ok 'originale 2.0.10: instalare, aceleași candidate' || { ko "2.0.10 rc=$r"; tail -3 $S/last.log; }
r=$(run --revert); [[ $r == 0 ]] && diff -q <(dig) $S/i2010.dig >/dev/null && ok 'originale 2.0.10: revenirea pune înapoi exact 2.0.10' || { ko "2.0.10 revenire rc=$r"; tail -3 $S/last.log; }
echo '== volume montate de Tahoe, întreruperi'
fresh; setst '{"mounted":{"disk3s1":"/Volumes/GoldenGate-E-R6"}}'; r=$(run --instalare); [[ $r == 0 ]] && grep -q 'GG_C2U_10_INSTALARE=PASS' $S/last.log && ok 'System montat de Tahoe: demontat, instalare PASS' || { ko "montat rc=$r"; tail -3 $S/last.log; }
fresh; setst '{"mounted":{"disk3s1":"/Volumes/GoldenGate-E-R6"},"busy":"disk3s1"}'; r=$(run --instalare); [[ $r == 0 ]] && grep -q 'demontare forțată' $S/last.log && ok 'System ocupat: demontare forțată, instalare PASS' || { ko "ocupat rc=$r"; tail -3 $S/last.log; }
fresh; setst '{"fail_bless":1}'; r=$(run --instalare); [[ $r != 0 ]] && grep -q 'bless a eșuat' $S/last.log && [[ $(snapst) == $SNAP0 ]] && ok 'bless eșuat: snapshotul de pornire rămâne C57D92A6' || ko "bless eșuat rc=$r"
setst '{}' '["fail_bless"]'; r=$(run --instalare); [[ $r == 0 ]] && grep -q 'System viu: nnnnnn · snapshot de pornire .*: oooooo ' $S/last.log && ok 'reluare după bless eșuat (viu nnnnnn, snapshot oooooo)' || { ko "reluare după bless rc=$r"; tail -4 $S/last.log; }
fresh; cp $K/libggc2-mtld.dylib $S/tree/sys/usr/lib/hao/; cp $K/libMTLRestore.dylib $S/tree/sys/$XPC/MacOS/; r=$(run --instalare); [[ $r == 0 ]] && grep -q 'System viu: nonooo · snapshot de pornire .*: oooooo ' $S/last.log && grep -q 'în snapshotul nou .*: gărzile Kepler' $S/last.log && ok 'scriere întreruptă (viu nonooo): reluată până la capăt' || { ko "întrerupt rc=$r"; tail -3 $S/last.log; }
fresh; cp $K/libggc2-mtld.dylib $S/tree/sys/usr/lib/hao/; r=$(run --revert); { [[ $r == 0 ]] && grep -q 'în snapshotul nou .*: originalele OCLP' $S/last.log && diff -q <(dig) $S/initial.dig >/dev/null && ok 'revenire din viu amestecat fără originale salvate: exactă'; } || { grep -q 'originalul din .* lipsește' $S/last.log && ok 'revenire fără originale: refuzată înainte de scriere' || ko "revenire amestecată rc=$r"; }
echo '== negative (fără nicio scriere)'
neg(){ local name=$1 msg=$2 mode=${3:---instalare}; all > $S/pre.all; r=$(run $mode); if [[ $r != 0 ]] && grep -q -- "$msg" $S/last.log && cmp -s <(all) $S/pre.all; then ok "$name"; else ko "$name (rc=$r)"; tail -3 $S/last.log; fi; }
fresh; echo x > $S/tree/sys/usr/lib/hao/libggc2-mtlc.dylib; neg 'libggc2-mtlc străin pe System viu' 'stare necunoscută'
fresh; echo x > $S/tree/snaps/$SNAP0/usr/lib/hao/libggc2-mtld.dylib; neg 'libggc2-mtld străin în snapshotul de pornire' 'stare necunoscută'
fresh; echo x >> $S/tree/sys/$XPC/MacOS/MTLCompilerService; neg 'MTLCompilerService necunoscut' 'stare necunoscută'
fresh; echo x >> $S/tree/sys/$DRVB/MacOS/GeForceMTLDriver; neg 'GeForceMTLDriver necunoscut' 'stare necunoscută'
fresh; echo x >> $S/tree/snaps/$SNAP0/$XPC/_CodeSignature/CodeResources; neg 'sigiliul serviciului necunoscut în snapshot' 'stare necunoscută'
fresh; printf 'dyld r1 c895e23c\n' > $S/tree/sys/usr/lib/dyld; neg 'context: dyld r1 (fără GG-C2U-08)' 'contextul GG-C2U-06/08'
fresh; echo x >> $S/tree/sys/$XPC/Info.plist; neg 'context: Info.plist al serviciului diferit (legat în semnătură)' 'contextul GG-C2U-06/08'
fresh; echo x >> $S/tree/sys/$DRVB/_CodeSignature/CodeResources; neg 'context: sigiliul driverului diferit (legat în semnătură)' 'contextul GG-C2U-06/08'
fresh; echo x >> $S/tree/sys/$DRVB/Info.plist; neg 'context: Info.plist al driverului diferit' 'contextul GG-C2U-06/08'
fresh; echo x >> "$S/tree/sys/$AIRB/GeForceAIRPlugin_real.dylib"; neg 'context: GeForceAIRPlugin_real diferit' 'contextul GG-C2U-06/08'
fresh; rm $S/tree/sys/usr/lib/hao/libhao.dylib; neg 'libhao lipsă (context și vecinul fișierelor noi)' 'contextul GG-C2U-06/08'
fresh; echo x >> $K/GeForceMTLDriver; neg 'kit alterat' 'KIT.sha256'
fresh; echo x >> $K/libggc2-mtlc.dylib; ( cd $K && sha256sum $(ls | grep -v -x -e KIT.sha256 -e stare) > KIT.sha256 ); neg 'kit consistent dar nu candidatul' 'nu e candidatul'
fresh; rm $K/CodeResources; neg 'kit incomplet' 'lipsește din kit'
fresh; sed -i 's#print(.   APFS Physical Store:       disk0s2.)#print("   APFS Physical Store:       disk0s6")#' $S/fake10.py; neg 'Golden pornit' 'Golden e pornit'
fresh; setst '{"store":"disk0s4"}'; neg 'alt disc fizic' 'nu e pe disk0s6'
fresh; setst '{"free":1000}'; neg 'spațiu insuficient' 'liberi'
fresh; r=$(run --instalare); mv $O $O.mutat; neg 'revenire fără originale când System e nnnnnn' 'lipsește' --revert
fresh; r=$(run --instalare); echo x >> $O/MTLCompilerService; neg 'revenire cu original alterat' 'alterat' --revert
fresh; r=$(run --instalare); r=$(run --revert); echo x >> $O/libMTLRestore.dylib; neg 'reinstalare cu original alterat' 'alterat'
fresh; mkdir -p $K/stare/blocare; sleep 300 & echo "$!|x|--instalare" > $K/stare/blocare/pid; neg 'execuție concurentă' 'rulează deja'; kill %1 2>/dev/null
fresh; mkdir -p $K/stare/blocare; echo "999999|x|--instalare" > $K/stare/blocare/pid; r=$(run --verificare); [[ $r == 0 ]] && grep -q 'blocare rămasă' $S/last.log && ok 'blocare rămasă de la o execuție oprită: preluată' || ko "blocare rămasă rc=$r"
echo "== rezultat: $P PASS / $F FAIL"

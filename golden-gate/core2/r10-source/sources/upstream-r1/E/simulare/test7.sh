#!/bin/bash
# test7 · calificarea în simulare a GG-C2U-06-P5Q: pozitive (verificare, instalare, reluare, revenire, reinstalare, volume montate de Tahoe,
# bless eșuat, scriere întreruptă) și negative (oprire înainte de orice scriere)
D=$(cd "$(dirname "$0")" && pwd); S=/tmp/sim7; K=$S/home/GG-C2U-06/kit; O=$S/home/GG-C2U-06/orig
AIRB=System/Library/Extensions/GeForceAIRPlugin.bundle/Contents/MacOS
P=0; F=0
ok(){ echo "  PASS  $*"; P=$((P+1)); }; ko(){ echo "  FAIL  $*"; F=$((F+1)); }
run(){ bash $D/run7.sh "$@" > $S/last.log 2>&1; echo $?; }
dig(){ ( cd $S/tree && find sys -print0 | sort -z | xargs -0 -I{} sh -c 'if [ -f "{}" ]; then echo "F {} $(sha256sum "{}" | cut -c1-16) $(stat -c %a:%u:%g "{}")"; else echo "D {}"; fi' ); }
all(){ dig; python3 -c "import json;s=json.load(open('$S/state.json'));print(s['rootto'],len(s['snaps']))"; ls -la $O 2>/dev/null | awk '{print $NF}'; }
fresh(){ bash $D/setup7.sh >/dev/null; }
snapst(){ python3 -c "import json;print(json.load(open('$S/state.json'))['rootto'])"; }
setst(){ python3 -c "import json,sys;p='$S/state.json';s=json.load(open(p));s.update(json.loads(sys.argv[1]));[s.pop(k) for k in json.loads(sys.argv[2])];json.dump(s,open(p,'w'))" "$1" "${2:-[]}"; }
echo '== pozitive'
fresh; dig > $S/initial.dig; all > $S/pre.all
r=$(run --verificare); [[ $r == 0 ]] && grep -q 'GG_C2U_06_VERIFICARE=PASS' $S/last.log && grep -q 'System viu: oooo · snapshot de pornire .*: oooo' $S/last.log && cmp -s <(all) $S/pre.all && ok 'verificare: oooo, nicio scriere' || { ko "verificare rc=$r"; tail -3 $S/last.log; }
r=$(run --instalare); [[ $r == 0 ]] && grep -q 'GG_C2U_06_INSTALARE=PASS' $S/last.log && grep -q 'în snapshotul nou .*: candidatul (toate cele 4 componente) ✓' $S/last.log && ok 'instalare' || { ko "instalare rc=$r"; tail -5 $S/last.log; }
[[ $(cmp $K/dyld $S/tree/snaps/$(snapst)/usr/lib/dyld && cmp $K/libhao.dylib $S/tree/snaps/$(snapst)/usr/lib/hao/libhao.dylib && cmp $K/libGGKeplerFramebuffer.dylib $S/tree/snaps/$(snapst)/usr/lib/hao/libGGKeplerFramebuffer.dylib && cmp $K/GeForceAIRPlugin "$S/tree/snaps/$(snapst)/$AIRB/GeForceAIRPlugin" && echo y) == y ]] && ok 'snapshotul de pornire nou are cele 4 fișiere candidat' || ko 'snapshotul nou nu are candidatul'
[[ -f $O/gata && $(ls $O | grep -c -v -e gata -e SHA256 -e atribute.txt) == 4 ]] && (cd $O && sha256sum -c --quiet SHA256) && cmp -s $O/dyld $S/tree/snaps/com.apple.bless.00000000-0000-4000-8000-000000000002/usr/lib/dyld && ok 'originalele R2: 4 fișiere + sume + atribute' || ko 'originalele'
grep -c '|755|0:0|-' $O/atribute.txt | grep -qx 4 && ok 'atributele originalelor (mod, proprietar, flaguri)' || ko 'atribute'
[[ -z $(find $S/tree/sys -name '*.ggu6') ]] && ok 'fără fișiere temporare rămase' || ko 'temporare rămase'
dig > $S/after1.dig; all > $S/after1.all
r=$(run --instalare); [[ $r == 0 ]] && grep -q 'e deja candidatul' $S/last.log && grep -q 'deja în .*verificate' $S/last.log && cmp -s <(all) $S/after1.all && ok 'reluare idempotentă (nimic schimbat)' || { ko "reluare rc=$r"; tail -3 $S/last.log; }
r=$(run --revert); [[ $r == 0 ]] && grep -q 'GG_C2U_06_REVERT=PASS' $S/last.log && grep -q 'în snapshotul nou .*: R2 (toate cele 4 originale) ✓' $S/last.log && ok 'revenire' || { ko "revenire rc=$r"; tail -5 $S/last.log; }
diff <(dig) $S/initial.dig > $S/rev.diff && ok 'după revenire: System = R2 exact (conținut, mod, proprietar)' || { ko 'revenirea nu e exactă'; head $S/rev.diff; }
r=$(run --revert); [[ $r == 0 ]] && grep -q 'e deja R2' $S/last.log && ok 'revenire repetată: deja R2' || ko "revenire repetată rc=$r"
r=$(run --instalare); [[ $r == 0 ]] && grep -q 'GG_C2U_06_INSTALARE=PASS' $S/last.log && ok 'reinstalare după revenire (originalele păstrate)' || ko "reinstalare rc=$r"
echo '== volume montate de Tahoe, întreruperi'
fresh; setst '{"mounted":{"disk3s1":"/Volumes/GoldenGate-E-R6"}}'; r=$(run --instalare); [[ $r == 0 ]] && grep -q 'GG_C2U_06_INSTALARE=PASS' $S/last.log && ok 'System montat de Tahoe: demontat, instalare PASS' || { ko "montat rc=$r"; tail -3 $S/last.log; }
fresh; setst '{"mounted":{"disk3s1":"/Volumes/GoldenGate-E-R6"},"busy":"disk3s1"}'; r=$(run --instalare); [[ $r == 0 ]] && grep -q 'demontare forțată' $S/last.log && ok 'System ocupat: demontare forțată, instalare PASS' || { ko "ocupat rc=$r"; tail -3 $S/last.log; }
fresh; setst '{"fail_bless":1}'; r=$(run --instalare); [[ $r != 0 ]] && grep -q 'bless a eșuat' $S/last.log && [[ $(snapst) == com.apple.bless.00000000-0000-4000-8000-000000000002 ]] && ok 'bless eșuat: snapshotul de pornire rămâne R2' || ko "bless eșuat rc=$r"
setst '{}' '["fail_bless"]'; r=$(run --instalare); [[ $r == 0 ]] && grep -q 'System viu: nnnn · snapshot de pornire .*: oooo' $S/last.log && ok 'reluare după bless eșuat (viu nnnn, snapshot oooo)' || { ko "reluare după bless rc=$r"; tail -4 $S/last.log; }
fresh; cp $K/libhao.dylib $S/tree/sys/usr/lib/hao/libhao.dylib; r=$(run --instalare); [[ $r == 0 ]] && grep -q 'System viu: oono' $S/last.log && ok 'scriere întreruptă (viu oono): reluată până la capăt' || { ko "întrerupt rc=$r"; tail -3 $S/last.log; }
fresh; cp $K/libhao.dylib $S/tree/sys/usr/lib/hao/libhao.dylib; r=$(run --revert); [[ $r == 0 ]] && grep -q 'în snapshotul nou .*: R2' $S/last.log && diff -q <(dig) $S/initial.dig >/dev/null && ok 'revenire dintr-o stare amestecată fără originale salvate: refuzată sau exactă' || { grep -q 'originalele din .* lipsesc' $S/last.log && ok 'revenire fără originale dintr-o stare amestecată: refuzată înainte de scriere' || ko "revenire amestecată rc=$r"; }
echo '== negative (fără nicio scriere)'
neg(){ local name=$1 msg=$2 mode=${3:---instalare}; all > $S/pre.all; r=$(run $mode); if [[ $r != 0 ]] && grep -q -- "$msg" $S/last.log && cmp -s <(all) $S/pre.all; then ok "$name"; else ko "$name (rc=$r)"; tail -3 $S/last.log; fi; }
fresh; echo x >> $S/tree/sys/usr/lib/dyld; neg 'dyld necunoscut pe System viu' 'stare necunoscută'
fresh; echo x >> $S/tree/snaps/com.apple.bless.00000000-0000-4000-8000-000000000002/usr/lib/hao/libhao.dylib; neg 'libhao necunoscut în snapshotul de pornire' 'stare necunoscută'
fresh; echo x >> $S/tree/sys/usr/lib/hao/libGGMetalABIIngress.dylib; neg 'context: ingress diferit' 'contextul R2'
fresh; echo x >> $S/tree/sys/usr/libexec/hao; neg 'context: lansatorul hao diferit' 'contextul R2'
fresh; echo x >> "$S/tree/sys/$AIRB/GeForceAIRPlugin_real.dylib"; neg 'context: GeForceAIRPlugin_real diferit' 'contextul R2'
fresh; rm "$S/tree/sys/$AIRB/GeForceAIRPlugin"; neg 'GeForceAIRPlugin lipsă' 'stare necunoscută'
fresh; echo x >> $K/libhao.dylib; neg 'kit alterat' 'KIT.sha256'
fresh; echo x >> $K/dyld; ( cd $K && sha256sum $(ls | grep -v -x -e KIT.sha256 -e stare) > KIT.sha256 ); neg 'kit consistent dar nu candidatul' 'nu e candidatul'
fresh; rm $K/GeForceAIRPlugin; neg 'kit incomplet' 'lipsește din kit'
fresh; sed -i 's#print(.   APFS Physical Store:       disk0s2.)#print("   APFS Physical Store:       disk0s6")#' $S/fake7.py; neg 'Golden pornit' 'Golden e pornit'
fresh; setst '{"store":"disk0s4"}'; neg 'alt disc fizic' 'nu e pe disk0s6'
fresh; setst '{"free":1000}'; neg 'spațiu insuficient' 'liberi'
fresh; r=$(run --instalare); mv $O $O.mutat; neg 'revenire fără originale când System e candidatul' 'lipsesc' --revert
fresh; r=$(run --instalare); echo x >> $O/libhao.dylib; neg 'revenire cu originale alterate' 'alterate' --revert
fresh; r=$(run --instalare); r=$(run --revert); echo x >> $O/dyld; neg 'reinstalare cu originale alterate' 'alterate'
fresh; mkdir -p $K/stare/blocare; sleep 300 & echo "$!|x|--instalare" > $K/stare/blocare/pid; neg 'execuție concurentă' 'rulează deja'; kill %1 2>/dev/null
fresh; mkdir -p $K/stare/blocare; echo "999999|x|--instalare" > $K/stare/blocare/pid; r=$(run --verificare); [[ $r == 0 ]] && grep -q 'blocare rămasă' $S/last.log && ok 'blocare rămasă de la o execuție oprită: preluată' || ko "blocare rămasă rc=$r"
echo "== rezultat: $P PASS / $F FAIL"

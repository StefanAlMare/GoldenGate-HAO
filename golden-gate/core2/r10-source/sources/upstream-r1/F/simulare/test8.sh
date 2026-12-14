#!/bin/bash
# test8 · calificarea în simulare a GG-C2U-08-P5Q: pozitive (verificare, instalare, reluare, revenire, reinstalare, volume montate de Tahoe,
# bless eșuat, scriere întreruptă) și negative (oprire înainte de orice scriere)
D=$(cd "$(dirname "$0")" && pwd); S=/tmp/sim8; K=$S/home/GG-C2U-08/kit; O=$S/home/GG-C2U-08/orig
AIRB=System/Library/Extensions/GeForceAIRPlugin.bundle/Contents/MacOS
P=0; F=0
ok(){ echo "  PASS  $*"; P=$((P+1)); }; ko(){ echo "  FAIL  $*"; F=$((F+1)); }
run(){ bash $D/run8.sh "$@" > $S/last.log 2>&1; echo $?; }
dig(){ ( cd $S/tree && find sys -print0 | sort -z | xargs -0 -I{} sh -c 'if [ -f "{}" ]; then echo "F {} $(sha256sum "{}" | cut -c1-16) $(stat -c %a:%u:%g "{}")"; else echo "D {}"; fi' ); }
all(){ dig; python3 -c "import json;s=json.load(open('$S/state.json'));print(s['rootto'],len(s['snaps']))"; ls -la $O 2>/dev/null | awk '{print $NF}'; }
fresh(){ bash $D/setup8.sh >/dev/null; }
snapst(){ python3 -c "import json;print(json.load(open('$S/state.json'))['rootto'])"; }
setst(){ python3 -c "import json,sys;p='$S/state.json';s=json.load(open(p));s.update(json.loads(sys.argv[1]));[s.pop(k) for k in json.loads(sys.argv[2])];json.dump(s,open(p,'w'))" "$1" "${2:-[]}"; }
echo '== pozitive'
fresh; dig > $S/initial.dig; all > $S/pre.all
r=$(run --verificare); [[ $r == 0 ]] && grep -q 'GG_C2U_08_VERIFICARE=PASS' $S/last.log && grep -q 'System viu: o · snapshot de pornire .*: o ' $S/last.log && cmp -s <(all) $S/pre.all && ok 'verificare: o (r1), nicio scriere' || { ko "verificare rc=$r"; tail -3 $S/last.log; }
r=$(run --instalare); [[ $r == 0 ]] && grep -q 'GG_C2U_08_INSTALARE=PASS' $S/last.log && grep -q 'în snapshotul nou .*: dyld r2 (f9529714) ✓' $S/last.log && ok 'instalare' || { ko "instalare rc=$r"; tail -5 $S/last.log; }
[[ $(cmp $K/dyld $S/tree/snaps/$(snapst)/usr/lib/dyld && echo y) == y ]] && diff <(cd $S/tree/snaps/$(snapst) && find . -type f ! -path ./usr/lib/dyld -exec sha256sum {} + | sort) <(cd $S/tree/snaps/com.apple.bless.00000000-0000-4000-8000-000000000003 && find . -type f ! -path ./usr/lib/dyld -exec sha256sum {} + | sort) >/dev/null && ok 'snapshotul de pornire nou: dyld r2, restul identic cu 71CF5AEB' || ko 'snapshotul nou nu e cel așteptat'
[[ -f $O/gata && $(ls $O | grep -c -v -e gata -e SHA256 -e atribute.txt) == 1 ]] && (cd $O && sha256sum -c --quiet SHA256) && cmp -s $O/dyld $S/tree/snaps/com.apple.bless.00000000-0000-4000-8000-000000000003/usr/lib/dyld && ok 'originalul r1: 1 fișier + sumă + atribute' || ko 'originalul'
grep -c '|755|0:0|-' $O/atribute.txt | grep -qx 1 && ok 'atributele originalului (mod, proprietar, flaguri)' || ko 'atribute'
[[ -z $(find $S/tree/sys -name '*.ggu8') ]] && ok 'fără fișiere temporare rămase' || ko 'temporare rămase'
dig > $S/after1.dig; all > $S/after1.all
r=$(run --instalare); [[ $r == 0 ]] && grep -q 'are deja dyld r2' $S/last.log && grep -q 'e deja în .*verificat' $S/last.log && cmp -s <(all) $S/after1.all && ok 'reluare idempotentă (nimic schimbat)' || { ko "reluare rc=$r"; tail -3 $S/last.log; }
r=$(run --revert); [[ $r == 0 ]] && grep -q 'GG_C2U_08_REVERT=PASS' $S/last.log && grep -q 'în snapshotul nou .*: dyld r1 (c895e23c) ✓' $S/last.log && ok 'revenire' || { ko "revenire rc=$r"; tail -5 $S/last.log; }
diff <(dig) $S/initial.dig > $S/rev.diff && ok 'după revenire: System = starea de dinainte exact (conținut, mod, proprietar)' || { ko 'revenirea nu e exactă'; head $S/rev.diff; }
r=$(run --revert); [[ $r == 0 ]] && grep -q 'are deja dyld r1' $S/last.log && ok 'revenire repetată: deja r1' || ko "revenire repetată rc=$r"
r=$(run --instalare); [[ $r == 0 ]] && grep -q 'GG_C2U_08_INSTALARE=PASS' $S/last.log && ok 'reinstalare după revenire (originalul păstrat)' || ko "reinstalare rc=$r"
echo '== volume montate de Tahoe, întreruperi'
fresh; setst '{"mounted":{"disk3s1":"/Volumes/GoldenGate-E-R6"}}'; r=$(run --instalare); [[ $r == 0 ]] && grep -q 'GG_C2U_08_INSTALARE=PASS' $S/last.log && ok 'System montat de Tahoe: demontat, instalare PASS' || { ko "montat rc=$r"; tail -3 $S/last.log; }
fresh; setst '{"mounted":{"disk3s1":"/Volumes/GoldenGate-E-R6"},"busy":"disk3s1"}'; r=$(run --instalare); [[ $r == 0 ]] && grep -q 'demontare forțată' $S/last.log && ok 'System ocupat: demontare forțată, instalare PASS' || { ko "ocupat rc=$r"; tail -3 $S/last.log; }
fresh; setst '{"fail_bless":1}'; r=$(run --instalare); [[ $r != 0 ]] && grep -q 'bless a eșuat' $S/last.log && [[ $(snapst) == com.apple.bless.00000000-0000-4000-8000-000000000003 ]] && ok 'bless eșuat: snapshotul de pornire rămâne 71CF5AEB' || ko "bless eșuat rc=$r"
setst '{}' '["fail_bless"]'; r=$(run --instalare); [[ $r == 0 ]] && grep -q 'System viu: n · snapshot de pornire .*: o ' $S/last.log && ok 'reluare după bless eșuat (viu n, snapshot o)' || { ko "reluare după bless rc=$r"; tail -4 $S/last.log; }
fresh; cp $K/dyld $S/tree/sys/usr/lib/dyld; r=$(run --instalare); [[ $r == 0 ]] && grep -q 'System viu: n · snapshot de pornire .*: o ' $S/last.log && grep -q 'în snapshotul nou .*: dyld r2' $S/last.log && ok 'scris dar fără snapshot (viu n): reluat până la capăt' || { ko "întrerupt rc=$r"; tail -3 $S/last.log; }
fresh; cp $K/dyld $S/tree/sys/usr/lib/dyld; r=$(run --revert); { [[ $r == 0 ]] && grep -q 'în snapshotul nou .*: dyld r1' $S/last.log && diff -q <(dig) $S/initial.dig >/dev/null && ok 'revenire din viu n / snapshot o fără original salvat: exactă'; } || { grep -q 'originalul din .* lipsește' $S/last.log && ok 'revenire fără original: refuzată înainte de scriere' || ko "revenire amestecată rc=$r"; }
echo '== negative (fără nicio scriere)'
neg(){ local name=$1 msg=$2 mode=${3:---instalare}; all > $S/pre.all; r=$(run $mode); if [[ $r != 0 ]] && grep -q -- "$msg" $S/last.log && cmp -s <(all) $S/pre.all; then ok "$name"; else ko "$name (rc=$r)"; tail -3 $S/last.log; fi; }
fresh; echo x >> $S/tree/sys/usr/lib/dyld; neg 'dyld necunoscut pe System viu' 'stare necunoscută'
fresh; echo x >> $S/tree/snaps/com.apple.bless.00000000-0000-4000-8000-000000000003/usr/lib/dyld; neg 'dyld necunoscut în snapshotul de pornire' 'stare necunoscută'
fresh; echo x >> $S/tree/sys/usr/lib/hao/libhao.dylib; neg 'context: libhao diferit (GG-C2U-06)' 'contextul GG-C2U-06'
fresh; echo x >> $S/tree/sys/usr/lib/hao/libGGKeplerFramebuffer.dylib; neg 'context: K1v diferit' 'contextul GG-C2U-06'
fresh; printf 'dyld R2 2fc4e0d5\n' > $S/tree/sys/usr/lib/dyld; neg 'dyld Apple (fără GG-C2U-06) pe System viu' 'stare necunoscută'
fresh; echo x >> $S/tree/sys/usr/lib/hao/libGGMetalABIIngress.dylib; neg 'context: ingress diferit' 'contextul GG-C2U-06'
fresh; echo x >> $S/tree/sys/usr/libexec/hao; neg 'context: lansatorul hao diferit' 'contextul GG-C2U-06'
fresh; echo x >> "$S/tree/sys/$AIRB/GeForceAIRPlugin_real.dylib"; neg 'context: GeForceAIRPlugin_real diferit' 'contextul GG-C2U-06'
fresh; rm "$S/tree/sys/$AIRB/GeForceAIRPlugin"; neg 'GeForceAIRPlugin lipsă (context)' 'contextul GG-C2U-06'
fresh; echo x >> $K/dyld; neg 'kit alterat' 'KIT.sha256'
fresh; echo x >> $K/dyld; ( cd $K && sha256sum $(ls | grep -v -x -e KIT.sha256 -e stare) > KIT.sha256 ); neg 'kit consistent dar nu candidatul' 'nu e candidatul'
fresh; rm $K/dyld; neg 'kit incomplet' 'lipsește din kit'
fresh; sed -i 's#print(.   APFS Physical Store:       disk0s2.)#print("   APFS Physical Store:       disk0s6")#' $S/fake8.py; neg 'Golden pornit' 'Golden e pornit'
fresh; setst '{"store":"disk0s4"}'; neg 'alt disc fizic' 'nu e pe disk0s6'
fresh; setst '{"free":1000}'; neg 'spațiu insuficient' 'liberi'
fresh; r=$(run --instalare); mv $O $O.mutat; neg 'revenire fără original când System e r2' 'lipsește' --revert
fresh; r=$(run --instalare); echo x >> $O/dyld; neg 'revenire cu original alterat' 'alterat' --revert
fresh; r=$(run --instalare); r=$(run --revert); echo x >> $O/dyld; neg 'reinstalare cu original alterat' 'alterat'
fresh; mkdir -p $K/stare/blocare; sleep 300 & echo "$!|x|--instalare" > $K/stare/blocare/pid; neg 'execuție concurentă' 'rulează deja'; kill %1 2>/dev/null
fresh; mkdir -p $K/stare/blocare; echo "999999|x|--instalare" > $K/stare/blocare/pid; r=$(run --verificare); [[ $r == 0 ]] && grep -q 'blocare rămasă' $S/last.log && ok 'blocare rămasă de la o execuție oprită: preluată' || ko "blocare rămasă rc=$r"
echo "== rezultat: $P PASS / $F FAIL"

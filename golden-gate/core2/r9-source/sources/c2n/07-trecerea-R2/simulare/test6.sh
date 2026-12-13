#!/bin/bash
# test6 · calificarea în simulare a GG-C2N-06-P5Q: pozitive (instalare, reluare, revenire, reinstalare, AWDL=0) și negative (oprire înainte de scriere)
D=$(cd "$(dirname "$0")" && pwd); S=/tmp/sim6; K=$S/home/GG-C2N-06/kit; GROUP=00000000-0000-4000-8000-00000000000D
P=0; F=0
ok(){ echo "  PASS  $*"; P=$((P+1)); }; ko(){ echo "  FAIL  $*"; F=$((F+1)); }
run(){ bash $D/run6.sh "$@" > $S/last.log 2>&1; echo $?; }
snapdig(){ ( cd $S/tree && find sys data pb -path '*/.gg06' -prune -o -print0 | sort -z | xargs -0 -I{} sh -c 'if [ -L "{}" ]; then echo "L {} $(readlink "{}")"; elif [ -f "{}" ]; then echo "F {} $(sha256sum "{}" | cut -c1-16) $(stat -c %a "{}")"; else echo "D {}"; fi' ); }
fresh(){ bash $D/setup6.sh ${1:-1} >/dev/null; }
echo '== pozitive'
fresh; snapdig > $S/initial.dig
r=$(run --instalare); [[ $r == 0 ]] && grep -q 'GG_C2N_06_INSTALARE=PASS' $S/last.log && ok 'instalare' || ko "instalare rc=$r"
snapdig > $S/after1.dig
r=$(run --instalare); [[ $r == 0 ]] && grep -q 'e deja R2' $S/last.log && grep -q 'Cryptex e deja' $S/last.log && grep -q 'deja pusă' $S/last.log && grep -q 'deja scos' $S/last.log && ok 'reluare idempotentă' || ko "reluare rc=$r"
cmp -s <(snapdig) $S/after1.dig && ok 'reluarea nu schimbă nimic' || ko 'reluarea a schimbat ceva'
r=$(run --revert); [[ $r != 0 ]] && grep -q 'os-c2nb.dmg' $S/last.log && ok 'revenire refuzată fără os-c2nb.dmg' || ko "revenire fără dmg rc=$r"
cp $S/os-c2nb.dmg $K/os-c2nb.dmg
r=$(run --revert); [[ $r == 0 ]] && grep -q 'GG_C2N_06_REVERT=PASS' $S/last.log && ok 'revenire' || { ko "revenire rc=$r"; tail -5 $S/last.log; }
diff <(snapdig | grep -v -e '^D sys$' ) <(grep -v -e '^D sys$' $S/initial.dig) > $S/rev.diff && ok 'după revenire: System, Data, Preboot = C2N-B exact' || { ko 'revenirea nu e exactă'; head -20 $S/rev.diff; }
r=$(run --instalare); [[ $r == 0 ]] && ok 'reinstalare după revenire (originalele păstrate)' || ko "reinstalare rc=$r"
fresh 0; r=$(run --instalare); [[ $r == 0 && ! -e "$S/tree/data/Library/LaunchDaemons/com.goldengate.awdlguard.plist" ]] && ok 'AWDL=0: garda nu se instalează' || ko "AWDL=0 rc=$r"
echo '== volume montate de Tahoe (căderea verificării 18:57)'
mset(){ python3 -c "import json,sys;p='/tmp/sim6/state.json';s=json.load(open(p));s['mounted']={'disk3s5':'/Volumes/GoldenGate-E-R6 - Data','disk3s1':'/Volumes/GoldenGate-E-R6'};s.update(json.loads(sys.argv[1]));json.dump(s,open(p,'w'))" "${1:-{\}}"; }
fresh; mset '{}'; r=$(run --verificare); [[ $r == 0 ]] && grep -q 'disk3s5 era montat de Tahoe' $S/last.log && grep -q 'GG_C2N_06_VERIFICARE=PASS' $S/last.log && ok 'verificare cu Data și System montate de Tahoe' || { ko "verificare montate rc=$r"; tail -3 $S/last.log; }
fresh; mset '{}'; r=$(run --instalare); [[ $r == 0 ]] && grep -q 'GG_C2N_06_INSTALARE=PASS' $S/last.log && ok 'instalare cu Data și System montate de Tahoe' || { ko "instalare montate rc=$r"; tail -3 $S/last.log; }
fresh; mset '{"busy":"disk3s5"}'; r=$(run --instalare); [[ $r == 0 ]] && grep -q 'demontare forțată' $S/last.log && ok 'Data ocupat (Spotlight): demontare forțată, instalare PASS' || { ko "Data ocupat rc=$r"; tail -3 $S/last.log; }
fresh; python3 -c "import json;p='/tmp/sim6/state.json';s=json.load(open(p));s['fail_mount']='disk3s5';json.dump(s,open(p,'w'))"; r=$(run --verificare); [[ $r != 0 ]] && grep -q 'mount_apfs .*mount refused · Mounted=No' $S/last.log && ok 'montare refuzată: jurnalul arată eroarea și starea volumului' || { ko "diagnostic montare rc=$r"; tail -3 $S/last.log; }
echo '== întrerupere și reluare'
fresh; python3 -c "import json;p='/tmp/sim6/state.json';s=json.load(open(p));s['fail_bless']=1;json.dump(s,open(p,'w'))"
r=$(run --instalare); grep -q 'bless a eșuat' $S/last.log && [[ $(python3 -c "import json;print(json.load(open('/tmp/sim6/state.json'))['rootto'])") == com.apple.bless.00000000-0000-4000-8000-00000000000E ]] && ok 'bless eșuat: snapshotul de pornire rămâne C2N-B' || ko "bless eșuat rc=$r"
python3 -c "import json;p='/tmp/sim6/state.json';s=json.load(open(p));s.pop('fail_bless');json.dump(s,open(p,'w'))"
r=$(run --instalare); [[ $r == 0 ]] && ok 'reluare după bless eșuat (System viu deja R2, snapshot vechi)' || { ko "reluare după bless rc=$r"; tail -4 $S/last.log; }
fresh; mkdir -p $K/stare; echo "cryptex-start x $(date +%FT%T)" > $K/stare/tranzactie-cryptex.txt
head -c 5000 /dev/urandom > $S/tree/pb/$GROUP/cryptex1/current/os.dmg
r=$(run --instalare); [[ $r == 0 ]] && grep -q 'pereche parțială' $S/last.log && ok 'Cryptex parțial cu jurnal: rescris din sursă' || ko "cryptex parțial rc=$r"
echo '== negative (fără nicio scriere)'
neg(){ local name=$1 msg=$2; snapdig > $S/pre.dig; r=$(run --instalare); if [[ $r != 0 ]] && grep -q -- "$msg" $S/last.log && cmp -s <(snapdig) $S/pre.dig; then ok "$name"; else ko "$name (rc=$r)"; tail -3 $S/last.log; fi; }
fresh; echo x >> $S/tree/sys/usr/lib/hao/libGGMetalABIIngress.dylib; neg 'ingress necunoscut pe System viu' 'stare necunoscută'
fresh; echo x >> $S/tree/sys/usr/lib/hao/libhao.dylib; neg 'libhao diferit' 'stare necunoscută'
fresh; head -c 5000 /dev/urandom > $S/tree/pb/$GROUP/cryptex1/current/os.dmg; neg 'Cryptex necunoscut fără jurnal' 'necunoscută și nu există jurnal'
fresh; echo x >> $K/libGGKeplerFramebuffer.dylib; neg 'kit alterat' 'KIT.sha256'
fresh; echo 'EVIL=1' >> $K/GG-C2N-06.conf; ( cd $K && sha256sum $(ls | grep -v -x -e os.dmg -e KIT.sha256 -e stare) > KIT.sha256 ); neg 'conf cu cheie nepermisă' 'cheie nepermisă'
fresh; echo x >> $K/os.dmg; neg 'os.dmg alterat' 'alt SHA'
fresh; sed -i 's#print(.   APFS Physical Store:       disk0s2.)#print("   APFS Physical Store:       disk0s6")#' $S/fake6.py; neg 'Golden pornit' 'Golden e pornit'
fresh; python3 -c "import json;p='/tmp/sim6/state.json';s=json.load(open(p));s['store']='disk0s4';json.dump(s,open(p,'w'))"; neg 'alt disc fizic' 'nu e pe disk0s6'
fresh; mkdir -p "$S/tree/data/Library/Application Support/GoldenGate"; echo altceva > "$S/tree/data/Library/Application Support/GoldenGate/gg-awdl-guard.sh"; neg 'fișier AWDL străin pe Data' 'alt conținut'
fresh; mkdir -p $S/tree/pb/Cryptexes/Rosetta/System/Library/dyld; neg 'Rosetta dyld există și nu e legătură' 'nu e legătura PATCH-013'
fresh; echo x >> $S/tree/sys/System/Library/Frameworks/CoreServices.framework/Versions/A/Frameworks/Metadata.framework/Versions/A/Support/corespotlightd; neg 'corespotlightd necunoscut' 'stare necunoscută'
fresh; python3 -c "import json;p='/tmp/sim6/state.json';s=json.load(open(p));s['free']=1000;json.dump(s,open(p,'w'))"; neg 'spațiu insuficient în container' 'liberi'
fresh; echo 'compat străin' > $S/tree/sys/System/Library/PrivateFrameworks/CoreWiFi.framework/Versions/A/CoreWiFiTahoe.dylib; neg 'CoreWiFiTahoe străin' 'stare necunoscută'
fresh; mkdir -p $K/stare/blocare; sleep 300 & echo "$!|x|--instalare" > $K/stare/blocare/pid; neg 'execuție concurentă' 'rulează deja'; kill %1 2>/dev/null
echo "== rezultat: $P PASS / $F FAIL"

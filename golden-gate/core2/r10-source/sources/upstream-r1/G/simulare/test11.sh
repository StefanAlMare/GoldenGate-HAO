#!/bin/bash
# test11 · calificarea în simulare a GG-C2U-11-FAT-P5Q (din Tahoe și din Golden): instalare, reluare, revenire exactă fără resturi, negative fără scriere
D=$(cd "$(dirname "$0")" && pwd); S=/tmp/sim11; K=$S/home/GG-C2U-11/kit; DT=$S/tree/data
FF=Library/Preferences/FeatureFlags/Domain; SC=Library/Preferences/SystemConfiguration
P=0; F=0
ok(){ echo "  PASS  $*"; P=$((P+1)); }; ko(){ echo "  FAIL  $*"; F=$((F+1)); }
run(){ bash $D/run11.sh "$@" > $S/last.log 2>&1; echo $?; }
dig(){ ( cd $DT && find . -printf '%y %p %m %u:%g\n' -type f -exec sha256sum {} \; | sort ); }
fresh(){ MOD=${1:-tahoe} bash $D/setup11.sh >/dev/null; }
golden(){ printf '#!/bin/sh\necho 26B131\n' > $S/bin/sw_vers; }; tahoe(){ printf '#!/bin/sh\necho 25G429\n' > $S/bin/sw_vers; }
recipe(){ cmp -s $K/FSKit.plist $DT/$FF/FSKit.plist && cmp -s $K/DiskArbitration.plist $DT/$FF/DiskArbitration.plist && cmp -s $K/com.apple.DiskArbitration.diskarbitrationd.plist $DT/$SC/com.apple.DiskArbitration.diskarbitrationd.plist; }
echo '== din Tahoe'
fresh; dig > $S/i.dig
r=$(run --verificare); [[ $r == 0 ]] && grep -q 'stare: ooo' $S/last.log && diff -q <(dig) $S/i.dig >/dev/null && ok 'verificare: ooo, nicio scriere' || { ko "verificare rc=$r"; tail -3 $S/last.log; }
r=$(run --instalare); [[ $r == 0 ]] && recipe && ok 'instalare: cele trei fișiere cu octeții rețetei upstream' || { ko "instalare rc=$r"; tail -3 $S/last.log; }
[[ $(stat -c %a:%u:%g $DT/$FF/FSKit.plist $DT/$FF/DiskArbitration.plist $DT/$SC/com.apple.DiskArbitration.diskarbitrationd.plist | sort -u) == 644:0:0 && $(stat -c %a:%u:%g $DT/$FF $DT/Library/Preferences/FeatureFlags | sort -u) == 755:0:0 ]] && ok 'fișiere 644 root:wheel, dosare noi 755 root:wheel' || ko 'atribute'
[[ -z $(find $DT -name '*.ggu11') ]] && [[ $(cat $DT/private/var/db/gg-c2u11/dosare-create | tr '\n' ' ') == 'Library/Preferences/FeatureFlags Library/Preferences/FeatureFlags/Domain ' ]] && ok 'fără temporare; chitanța notează exact cele 2 dosare create' || ko 'temporare sau chitanță'
cmp -s $DT/private/etc/fstab <(printf 'UUID=E5B6F154 none ntfs ro,noauto\n') && cmp -s $DT/$SC/preferences.plist <(printf 'net prefs\n') && ok 'fstab și celelalte fișiere neatinse' || ko 'fstab sau alt fișier schimbat'
dig > $S/a.dig; r=$(run --instalare); [[ $r == 0 ]] && grep -q 'are deja cele trei' $S/last.log && diff -q <(dig) $S/a.dig >/dev/null && ok 'reluare: deja, nimic schimbat' || ko "reluare rc=$r"
r=$(run --revert); [[ $r == 0 ]] && diff <(dig) $S/i.dig >/dev/null && ok 'revenire: Data exact ca înainte (fără fișiere, dosare create sau chitanță)' || { ko "revenire rc=$r"; diff <(dig) $S/i.dig | head; }
r=$(run --revert); [[ $r == 0 ]] && diff -q <(dig) $S/i.dig >/dev/null && ok 'revenire repetată: nimic de scos' || ko "revenire repetată rc=$r"
fresh; mkdir -p $DT/$FF; chmod 755 $DT/$FF; dig > $S/i2.dig; r=$(run --instalare); r2=$(run --revert); [[ $r == 0 && $r2 == 0 ]] && diff -q <(dig) $S/i2.dig >/dev/null && [[ -d $DT/$FF ]] && ok 'dosarul FeatureFlags existent dinainte rămâne la revenire' || ko "dosar existent r=$r r2=$r2"
fresh; cp $K/DiskArbitration.plist $DT/$SC/../; mkdir -p $DT/$FF && cp $K/DiskArbitration.plist $DT/$FF/; r=$(run --instalare); [[ $r == 0 ]] && grep -q 'stare: ono' $S/last.log && recipe && ok 'un fișier al rețetei deja prezent (ono): completat' || { ko "parțial rc=$r"; tail -3 $S/last.log; }
fresh; python3 -c "import json;p='$S/state.json';s=json.load(open(p));s['mounted']={'disk3s5':'/Volumes/GoldenGate-E-R6 - Data'};json.dump(s,open(p,'w'))"; r=$(run --instalare); [[ $r == 0 ]] && grep -q 'era montat de Tahoe' $S/last.log && recipe && ok 'Data montat de Tahoe: demontat, instalare PASS' || { ko "montat rc=$r"; tail -3 $S/last.log; }
echo '== din Golden'
fresh golden; dig > $S/g.dig; r=$(run --instalare); [[ $r == 0 ]] && grep -q 'Golden pornit: Data viu' $S/last.log && recipe && ok 'instalare din Golden pe Data viu' || { ko "golden rc=$r"; tail -3 $S/last.log; }
tahoe; r=$(run --revert); [[ $r == 0 ]] && diff -q <(dig) $S/g.dig >/dev/null && ok 'revenire din Tahoe după instalarea din Golden: exactă (chitanța e pe Data)' || { ko "revenire încrucișată rc=$r"; tail -3 $S/last.log; }
echo '== negative (fără nicio scriere)'
neg(){ local name=$1 msg=$2 mode=${3:---instalare}; dig > $S/pre.dig; r=$(run $mode); if [[ $r != 0 ]] && grep -q -- "$msg" $S/last.log && diff -q <(dig) $S/pre.dig >/dev/null; then ok "$name"; else ko "$name (rc=$r)"; tail -3 $S/last.log; fi; }
fresh; mkdir -p $DT/$FF; printf 'altceva\n' > $DT/$FF/FSKit.plist; neg 'FSKit.plist existent cu alt conținut' 'întreabă-l pe gg-user'
fresh; printf 'altceva\n' > $DT/$SC/com.apple.DiskArbitration.diskarbitrationd.plist; neg 'preferințele diskarbitrationd existente (revenire refuzată)' 'întreabă-l pe gg-user' --revert
fresh; echo x >> $K/FSKit.plist; neg 'kit alterat' 'KIT.sha256'
fresh; echo x >> $K/FSKit.plist; ( cd $K && sha256sum $(ls | grep -v -x KIT.sha256) > KIT.sha256 ); neg 'kit consistent dar nu rețeta' 'nu e fișierul rețetei'
fresh golden; printf '#!/bin/sh\nexit 1\n' > $S/bin/plutil; neg 'Golden: msdos.fs fără implementarea kext' 'nu declară implementarea kext'
fresh; python3 -c "import json;p='$S/state.json';s=json.load(open(p));s['store']='disk0s4';json.dump(s,open(p,'w'))"; neg 'Data Golden pe alt disc' 'nu e pe disk0s6'
fresh; python3 -c "import json;p='$S/state.json';s=json.load(open(p));s['group']='0000';json.dump(s,open(p,'w'))"; neg 'grupul Golden diferit' 'nu găsesc Data Golden'
fresh; rm -rf $DT/Users; neg 'volumul nu arată ca Data Golden' 'nu arată ca volumul Data'
echo "== rezultat: $P PASS / $F FAIL"

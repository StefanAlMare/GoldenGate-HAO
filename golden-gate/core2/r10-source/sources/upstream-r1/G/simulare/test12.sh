#!/bin/bash
# GG-C2U-12 simulation. Usage: test12.sh KITDIR
KIT=$(cd "$1" && pwd); BASE=/tmp/u12sim; P=0; F=0
ok(){ P=$((P+1)); echo "PASS $*"; }; ko(){ F=$((F+1)); echo "FAIL $*"; }
setup(){ rm -rf $BASE; mkdir -p $BASE/k $BASE/root/opt/local/bin $BASE/root/Library/Filesystems "$BASE/root/Library/LaunchDaemons" $BASE/root/private/var/db
  cp $KIT/* $BASE/k/; bash $(dirname $0)/mkfakes12.sh $BASE/fk $BASE/st >/dev/null
  mv $BASE/fk/port $BASE/root/opt/local/bin/port
  mkdir -p $BASE/root/private/etc; printf 'UUID=00000000-0000-4000-8000-000000000006 none auto ro,noauto 0 0\n' > $BASE/root/private/etc/fstab
  mkdir -p $BASE/root/Applications/Xcode.app/Contents/Developer/usr/bin; printf '#!/bin/sh\n' > $BASE/root/Applications/Xcode.app/Contents/Developer/usr/bin/clang; chmod 755 $BASE/root/Applications/Xcode.app/Contents/Developer/usr/bin/clang
  echo /Applications/Xcode.app/Contents/Developer > $BASE/st/xcode
  cat > $BASE/guard.sh <<G
#!/bin/bash
R=$BASE/root
[ "\$1" = --instaleaza ] || exit 1
[ -f $BASE/st/guardfail ] && { echo "REZULTAT PASS=3 FAIL=1 INFO=0 NOT_VERIFIED=0"; exit 0; }
mkdir -p "\$R/Library/Filesystems/ggntfs.fs/Contents/Resources" "\$R/Library/Application Support/GoldenGate" \$R/private/var/db/gg-ntfs-guard-r3/x
cp $BASE/k/ggntfs.util "\$R/Library/Filesystems/ggntfs.fs/Contents/Resources/ggntfs.util"
cp $BASE/k/gg-ntfsd "\$R/Library/Application Support/GoldenGate/gg-ntfsd"
echo '<string>/Library/Application Support/GoldenGate/gg-ntfsd</string>' > "\$R/Library/LaunchDaemons/com.goldengate.ntfsd.plist"
touch $BASE/st/running; echo "/dev/disk0s3 on /Volumes/Win (macfuse, local)" > $BASE/st/mounts
echo "PASS  com.goldengate.ntfsd rulează"; echo "REZULTAT PASS=6 FAIL=0 INFO=3 NOT_VERIFIED=0"
G
  chmod 755 $BASE/guard.sh; : > $BASE/st/log; }
run(){ GG_SIM=1 GG_SIM_ROOT=$BASE/root GG_SIM_PATH=$BASE/fk GG_SIM_GUARD=$BASE/guard.sh GG_SIM_SLEEP=0 GG_SIM_SLEEP0=0 bash $BASE/k/GG-C2U-12-NTFS-P5Q.sh "$@" > $BASE/out.txt 2>&1; echo $?; }
R=$BASE/root; DB=$R/private/var/db/gg-c2u12
has(){ grep -q -- "$1" $BASE/out.txt; }

# 1 normal install
setup; rc=$(run --instalare)
[ $rc = 0 ] && has 'GG_C2U_12_INSTALARE=PASS' && ok "1 instalare PASS" || { ko "1 instalare rc=$rc"; cat $BASE/out.txt; }
[ -x $R/opt/local/bin/ntfs-3g ] && grep -qx ntfs-3g $BASE/st/ports && ok "1 ntfs-3g instalat" || ko "1 ntfs-3g"
[ "$(sort $DB/chitanta.porturi | tr '\n' ' ')" = "macfuse ntfs-3g ossp-uuid " ] && ok "1 chitanța porturilor" || ko "1 chitanta: $(cat $DB/chitanta.porturi)"
[ ! -d $DB/ruleaza ] && ok "1 blocarea eliberată" || ko "1 blocarea rămasă"
has '\[montat\] /dev/disk0s3' && ok "1 stare arată montarea" || ko "1 stare"
[ ! -e $R/private/etc/fstab ] && [ "$(sha256sum < $DB/chitanta.fstab | cut -c1-16)" = 9052a4818db58c50 ] && ok "1 fstab scos, copia în chitanță" || ko "1 fstab"
# 2 rerun idempotent
rc=$(run --instalare); [ $rc = 0 ] && has 'deja instalat' && ! grep -q 'install ntfs-3g' <(tail -n +2 $BASE/st/log | grep -c 'install ntfs-3g' | grep -v '^1$' ) && ok "2 a doua instalare nu reinstalează" || { ko "2 rc=$rc"; cat $BASE/out.txt; }
[ "$(grep -c '^install ntfs-3g' $BASE/st/log)" = 1 ] && ok "2 port install o singură dată" || ko "2 port install de $(grep -c '^install ntfs-3g' $BASE/st/log) ori"
# 3 verificare
rc=$(run --verificare); [ $rc = 0 ] && has 'GG_C2U_12_VERIFICARE=PASS' && has 'daemon: rulează' && ok "3 verificare" || { ko "3 verificare"; cat $BASE/out.txt; }
# 4 revert
rc=$(run --revert); [ $rc = 0 ] && has 'GG_C2U_12_REVERT=PASS' && ok "4 revert PASS" || { ko "4 revert rc=$rc"; cat $BASE/out.txt; }
[ ! -e "$R/Library/Filesystems/ggntfs.fs" ] && [ ! -e "$R/Library/Application Support/GoldenGate/gg-ntfsd" ] && [ ! -e $R/Library/LaunchDaemons/com.goldengate.ntfsd.plist ] && ok "4 garda scoasă" || ko "4 garda rămasă"
[ ! -s $BASE/st/ports ] && [ ! -e $R/opt/local/bin/ntfs-3g ] && [ ! -e $R/Library/Filesystems/macfuse.fs ] && ok "4 porturile kitului dezinstalate" || ko "4 porturi: $(cat $BASE/st/ports)"
[ ! -e $DB ] && [ ! -e $R/private/var/db/gg-ntfs-guard-r3 ] && ok "4 fără resturi în /private/var/db" || ko "4 resturi: $(ls $R/private/var/db)"
grep -q 'unmount /dev/disk0s3' $BASE/st/log && ok "4 NTFS demontat înainte" || ko "4 fără demontare"
[ "$(sha256sum < $R/private/etc/fstab | cut -c1-16)" = 9052a4818db58c50 ] && [ "$(stat -c %a $R/private/etc/fstab)" = 644 ] && ok "4 fstab readus identic, 0644" || ko "4 fstab nereadus"
# 5 no dev tools -> stop before any write
setup; rm $BASE/st/xcode; rc=$(run --instalare)
[ $rc = 1 ] && has 'uneltele de compilare lipsesc' && [ ! -s $BASE/st/ports ] && [ ! -e $R/Library/Filesystems/ggntfs.fs ] && ok "5 fără Xcode: oprit, nimic scris" || { ko "5 rc=$rc"; cat $BASE/out.txt; }
[ ! -d $DB/ruleaza ] && ok "5 blocarea eliberată" || ko "5 blocare"
# 6 ntfs-3g preinstalled by gg-user -> revert keeps it
setup; echo ntfs-3g > $BASE/st/ports; echo macfuse >> $BASE/st/ports; echo ossp-uuid >> $BASE/st/ports; mkdir -p $R/Library/Filesystems/macfuse.fs; printf '#!/bin/sh\n' > $R/opt/local/bin/ntfs-3g; chmod 755 $R/opt/local/bin/ntfs-3g; rm $BASE/st/xcode
rc=$(run --instalare); [ $rc = 0 ] && has 'deja instalat' && ok "6 ntfs-3g existent: instalare fără Xcode" || { ko "6 rc=$rc"; cat $BASE/out.txt; }
rc=$(run --revert); [ $rc = 0 ] && grep -qx ntfs-3g $BASE/st/ports && [ -x $R/opt/local/bin/ntfs-3g ] && ok "6 revert păstrează porturile lui gg-user" || { ko "6 revert"; cat $BASE/out.txt; }
# 7 foreign ggntfs.fs -> ask gg-user
setup; mkdir -p $R/Library/Filesystems/ggntfs.fs/Contents/Resources; echo other > $R/Library/Filesystems/ggntfs.fs/Contents/Resources/ggntfs.util
rc=$(run --instalare); [ $rc = 1 ] && has 'întreabă-l pe gg-user' && [ ! -s $BASE/st/ports ] && ok "7 ggntfs.fs străin: oprit" || { ko "7 rc=$rc"; cat $BASE/out.txt; }
rc=$(run --revert); [ $rc = 1 ] && [ -e $R/Library/Filesystems/ggntfs.fs/Contents/Resources/ggntfs.util ] && ok "7 revert nu șterge fișierul străin" || ko "7 revert a șters"
# 8 foreign plist
setup; echo '<string>/usr/local/x</string>' > $R/Library/LaunchDaemons/com.goldengate.ntfsd.plist
rc=$(run --instalare); [ $rc = 1 ] && has 'nu pornește gg-ntfsd' && ok "8 plist străin: oprit" || { ko "8"; cat $BASE/out.txt; }
# 9 macfuse.fs present without port
setup; mkdir -p $R/Library/Filesystems/macfuse.fs
rc=$(run --instalare); [ $rc = 1 ] && has 'fără portul macfuse' && [ ! -s $BASE/st/ports ] && ok "9 macfuse.fs fără port: oprit" || { ko "9"; cat $BASE/out.txt; }
# 10 port build fails -> receipt has partial ports, revert cleans them
setup; touch $BASE/st/portfail; rc=$(run --instalare)
[ $rc = 1 ] && has 'port install ntfs-3g a eșuat' && [ "$(sort $DB/chitanta.porturi | tr '\n' ' ')" = "macfuse ossp-uuid " ] && ok "10 compilare eșuată: chitanță parțială" || { ko "10 rc=$rc $(cat $DB/chitanta.porturi 2>/dev/null)"; cat $BASE/out.txt; }
rm $BASE/st/portfail; rc=$(run --revert); [ $rc = 0 ] && [ ! -s $BASE/st/ports ] && [ ! -e $DB ] && ok "10 revert după eșec curăță" || { ko "10 revert"; cat $BASE/out.txt; }
# 11 tree without ntfs-3g -> sync
setup; touch $BASE/st/notree; rc=$(run --instalare); [ $rc = 0 ] && grep -q synced $BASE/st/log && ok "11 port sync când lipsește portul" || { ko "11"; cat $BASE/out.txt; }
# 12 guard fails
setup; touch $BASE/st/guardfail; rc=$(run --instalare); [ $rc = 1 ] && has 'garda NTFS nu a trecut' && ok "12 garda eșuată raportată" || { ko "12"; cat $BASE/out.txt; }
# 13 Tahoe -> stop
setup; echo 25G429 > $BASE/st/build; rc=$(run --instalare); [ $rc = 1 ] && has 'doar în Golden' && ok "13 Tahoe: oprit" || ko "13"
# 14 tampered kit
setup; echo x >> $BASE/k/gg-ntfsd; rc=$(run --instalare); [ $rc = 1 ] && has 'KIT.sha256' && ok "14 kit modificat: oprit" || { ko "14"; cat $BASE/out.txt; }
# 15 concurrent run
setup; mkdir -p $DB/ruleaza; rc=$(run --instalare); [ $rc = 1 ] && has 'rulează deja' && [ -d $DB/ruleaza ] && ok "15 execuție concurentă refuzată, blocarea celeilalte păstrată" || { ko "15"; cat $BASE/out.txt; }
# 16 foreign fstab -> stop before anything
setup; echo 'UUID=X none ntfs rw 0 0' > $R/private/etc/fstab; rc=$(run --instalare)
[ $rc = 1 ] && has 'fstab are alt conținut' && [ ! -s $BASE/st/ports ] && [ ! -e $R/Library/Filesystems/ggntfs.fs ] && grep -q 'UUID=X' $R/private/etc/fstab && ok "16 fstab străin: oprit, neatins" || { ko "16"; cat $BASE/out.txt; }
# 17 fstab absent from the start -> install ok, revert does not create it
setup; rm $R/private/etc/fstab; rc=$(run --instalare); rc2=$(run --revert)
[ $rc = 0 ] && [ $rc2 = 0 ] && [ ! -e $R/private/etc/fstab ] && ok "17 fără fstab: instalare și revenire fără să-l creeze" || { ko "17 $rc $rc2"; cat $BASE/out.txt; }
# 18 guard fails -> fstab untouched
setup; touch $BASE/st/guardfail; rc=$(run --instalare); [ $rc = 1 ] && [ -e $R/private/etc/fstab ] && ok "18 garda eșuată: fstab neatins" || ko "18"
# 19 interrupted revert (fstab already restored, receipt still there) -> revert completes
setup; rc=$(run --instalare); cp $DB/chitanta.fstab $R/private/etc/fstab; rc=$(run --revert); [ $rc = 0 ] && [ ! -e $DB ] && [ "$(sha256sum < $R/private/etc/fstab | cut -c1-16)" = 9052a4818db58c50 ] && ok "19 revenire reluată după fstab readus" || { ko "19"; cat $BASE/out.txt; }
echo "REZULTAT $P PASS / $F FAIL"

#!/bin/bash
# GG-C2U-12 R3 simulation. Usage: test12r3.sh KITDIR
KIT=$(cd "$1" && pwd); BASE=/tmp/u12r3sim; P=0; F=0
ok(){ P=$((P+1)); echo "PASS $*"; }; ko(){ F=$((F+1)); echo "FAIL $*"; }
setup(){ rm -rf $BASE; R=$BASE/root; ST=$BASE/st; FK=$BASE/fk; mkdir -p $BASE/k $R/Library/Filesystems "$R/Library/LaunchDaemons" $R/private/var/db $R/private/etc $ST $FK $R/usr/local/lib $R/opt/local/bin
  cp $KIT/* $BASE/k/
  printf 'UUID=00000000-0000-4000-8000-000000000006 none auto ro,noauto 0 0\n' > $R/private/etc/fstab
  mkdir -p $R/Library/Filesystems/macfuse.fs/Contents/Resources; echo 5.5.0 > $R/Library/Filesystems/macfuse.fs/Contents/Info.plist
  printf '#!/bin/sh\n' > $R/Library/Filesystems/macfuse.fs/Contents/Resources/mount_macfuse; chmod 4755 $R/Library/Filesystems/macfuse.fs/Contents/Resources/mount_macfuse
  echo lib > $R/usr/local/lib/libfuse.2.dylib
  # R1 leftovers
  mkdir -p $R/private/var/db/gg-c2u12 $R/opt/local/var/macports/build/_opt_local_var_macports_sources_x_fuse_macfuse; : > $R/private/var/db/gg-c2u12/porturi-inainte
  cat > $FK/sw_vers <<X
#!/bin/bash
cat "$ST/build" 2>/dev/null || echo 26B131
X
  cat > $FK/plutil <<X
#!/bin/bash
[ "\$1" = -extract ] && { cat "\${@: -1}" 2>/dev/null || exit 1; exit 0; }; exit 0
X
  cat > $FK/kmutil <<X
#!/bin/bash
echo "  1 0 0 0 0 io.macfuse.filesystems.macfuse (5.5.0)"
X
  cat > $FK/launchctl <<X
#!/bin/bash
case \$1 in print) [ -f "$ST/running" ] && echo "	state = running"; exit 0;; bootout) rm -f "$ST/running";; esac; exit 0
X
  cat > $FK/mount <<X
#!/bin/bash
cat "$ST/mounts" 2>/dev/null; exit 0
X
  cat > $FK/diskutil <<X
#!/bin/bash
[ "\$1" = unmount ] && { echo "unmount \$2" >> "$ST/log"; : > "$ST/mounts"; }; exit 0
X
  for x in umount sleep; do printf '#!/bin/bash\nexit 0\n' > $FK/$x; done
  cat > $R/opt/local/bin/port <<X
#!/bin/bash
while [[ \$1 == -* ]]; do shift; done
case \$1 in clean) echo "clean \$*" >> "$ST/log"; rm -rf $R/opt/local/var/macports/build/*macfuse*;; uninstall) echo "uninstall \$2" >> "$ST/log";; esac; exit 0
X
  chmod 755 $FK/* $R/opt/local/bin/port
  cat > $BASE/guard.sh <<G
#!/bin/bash
[ "\$1" = --instaleaza ] || exit 1
[ -f $ST/guardfail ] && { echo "REZULTAT PASS=3 FAIL=1 INFO=0 NOT_VERIFIED=0"; exit 0; }
mkdir -p "$R/Library/Filesystems/ggntfs.fs/Contents/Resources" "$R/Library/Application Support/GoldenGate" $R/private/var/db/gg-ntfs-guard-r3/x
cp $BASE/k/ggntfs.util "$R/Library/Filesystems/ggntfs.fs/Contents/Resources/ggntfs.util"
cp $BASE/k/gg-ntfsd "$R/Library/Application Support/GoldenGate/gg-ntfsd"
echo '<string>/Library/Application Support/GoldenGate/gg-ntfsd</string>' > "$R/Library/LaunchDaemons/com.goldengate.ntfsd.plist"
[ -x $R/usr/local/bin/ntfs-3g ] || { echo "REZULTAT PASS=0 FAIL=1 (ntfs-3g lipsă la selftest)"; exit 0; }
touch $ST/running; echo "/dev/disk0s3 on /Volumes/Win (macfuse, local)" > $ST/mounts
echo "REZULTAT PASS=6 FAIL=0 INFO=3 NOT_VERIFIED=0"
G
  chmod 755 $BASE/guard.sh; : > $ST/log; }
run(){ GG_SIM=1 GG_SIM_ROOT=$BASE/root GG_SIM_PATH=$BASE/fk GG_SIM_GUARD=$BASE/guard.sh GG_SIM_SLEEP=0 GG_SIM_SLEEP0=0 bash $BASE/k/GG-C2U-12-NTFS-P5Q.sh "$@" > $BASE/out.txt 2>&1; echo $?; }
has(){ grep -q -- "$1" $BASE/out.txt; }
h16(){ sha256sum < "$1" | cut -c1-16; }
R=$BASE/root; DB=$R/private/var/db/gg-c2u12
# 1 install
setup; rc=$(run --instalare)
[ $rc = 0 ] && has 'GG_C2U_12_INSTALARE=PASS' && ok "1 instalare PASS" || { ko "1 rc=$rc"; cat $BASE/out.txt; }
[ "$(h16 $R/usr/local/bin/ntfs-3g)" = "$(h16 $KIT/ntfs-3g)" ] && [ "$(stat -c %a $R/usr/local/bin/ntfs-3g)" = 755 ] && [ -x $R/usr/local/sbin/mkntfs ] && [ -x $R/usr/local/bin/ntfs-3g.probe ] && ok "1 ntfs-3g, probe, mkntfs instalate 0755" || ko "1 unelte"
grep -q 'clean --all macfuse' $BASE/st/log && [ ! -e $R/opt/local/var/macports/build/_opt_local_var_macports_sources_x_fuse_macfuse ] && [ ! -e $DB/porturi-inainte ] && ok "1 resturile R1 curățate" || ko "1 resturi R1"
[ ! -e $R/private/etc/fstab ] && [ "$(h16 $DB/chitanta.fstab)" = 9052a4818db58c50 ] && ok "1 fstab scos, copie în chitanță" || ko "1 fstab"
[ "$(sort $DB/chitanta.dosare | tr '\n' ' ')" = "usr/local/bin usr/local/sbin " ] && ok "1 dosarele create înregistrate" || ko "1 dosare: $(cat $DB/chitanta.dosare)"
[ ! -d $DB/ruleaza ] && has '\[montat\] /dev/disk0s3' && ok "1 blocare eliberată, montare vizibilă" || ko "1 stare"
# 2 rerun
rc=$(run --instalare); [ $rc = 0 ] && has 'e deja la zi' && has 'nicio construcție MacPorts rămasă' && has 'fstab nu există' && ok "2 a doua rulare idempotentă" || { ko "2"; cat $BASE/out.txt; }
# 3 verificare
rc=$(run --verificare); [ $rc = 0 ] && has 'daemon: rulează' && has 'macFUSE: 5.5.0' && ok "3 verificare" || { ko "3"; cat $BASE/out.txt; }
# 4 revert
rc=$(run --revert); [ $rc = 0 ] && has 'GG_C2U_12_REVERT=PASS' && ok "4 revert PASS" || { ko "4 rc=$rc"; cat $BASE/out.txt; }
[ "$(h16 $R/private/etc/fstab)" = 9052a4818db58c50 ] && [ "$(stat -c %a $R/private/etc/fstab)" = 644 ] && ok "4 fstab readus identic 0644" || ko "4 fstab"
[ ! -e $R/usr/local/bin ] && [ ! -e $R/usr/local/sbin ] && [ ! -e "$R/Library/Filesystems/ggntfs.fs" ] && [ ! -e $R/Library/LaunchDaemons/com.goldengate.ntfsd.plist ] && [ ! -e "$R/Library/Application Support/GoldenGate" ] && ok "4 unelte, gardă, dosare create scoase" || ko "4 resturi: $(ls $R/usr/local)"
[ -d $R/Library/Filesystems/macfuse.fs ] && [ -f $R/usr/local/lib/libfuse.2.dylib ] && ok "4 macFUSE lui gg-user păstrat" || ko "4 macFUSE atins"
[ ! -e $DB ] && [ ! -e $R/private/var/db/gg-ntfs-guard-r3 ] && ok "4 fără chitanțe rămase" || ko "4 chitanțe: $(ls $DB 2>/dev/null)"
grep -q 'unmount /dev/disk0s3' $BASE/st/log && ok "4 demontare înainte" || ko "4 demontare"
# 5 no macFUSE -> stop, nothing written
setup; rm -rf $R/Library/Filesystems/macfuse.fs; rc=$(run --instalare)
[ $rc = 1 ] && has 'macFUSE lipsește' && [ ! -e $R/usr/local/bin ] && [ -e $R/private/etc/fstab ] && [ -e $R/opt/local/var/macports/build/_opt_local_var_macports_sources_x_fuse_macfuse ] && [ ! -d $DB/ruleaza ] && ok "5 fără macFUSE: oprit înainte de orice scriere" || { ko "5"; cat $BASE/out.txt; }
# 6 wrong macFUSE version
setup; echo 5.4.1 > $R/Library/Filesystems/macfuse.fs/Contents/Info.plist; rc=$(run --instalare); [ $rc = 1 ] && has 'versiunea 5.4.1' && ok "6 altă versiune macFUSE: oprit" || { ko "6"; cat $BASE/out.txt; }
# 7 foreign ntfs-3g in /usr/local/bin
setup; mkdir -p $R/usr/local/bin; echo other > $R/usr/local/bin/ntfs-3g; rc=$(run --instalare); [ $rc = 1 ] && has 'există cu alt conținut' && grep -q other $R/usr/local/bin/ntfs-3g && ok "7 ntfs-3g străin: oprit, neatins" || { ko "7"; cat $BASE/out.txt; }
rc=$(run --revert); [ $rc = 1 ] && grep -q other $R/usr/local/bin/ntfs-3g && ok "7 revert nu șterge ntfs-3g străin" || ko "7 revert"
# 8 foreign fstab
setup; echo 'UUID=X none ntfs rw' > $R/private/etc/fstab; rc=$(run --instalare); [ $rc = 1 ] && has 'fstab are alt conținut' && [ ! -e $R/usr/local/bin ] && ok "8 fstab străin: oprit" || { ko "8"; cat $BASE/out.txt; }
# 9 guard fails -> fstab untouched
setup; touch $BASE/st/guardfail; rc=$(run --instalare); [ $rc = 1 ] && has 'garda NTFS nu a trecut' && [ -e $R/private/etc/fstab ] && ok "9 garda eșuată: fstab neatins" || { ko "9"; cat $BASE/out.txt; }
rc=$(run --revert); [ $rc = 0 ] && [ ! -e $R/usr/local/bin/ntfs-3g ] && [ -e $R/private/etc/fstab ] && [ ! -e $DB ] && ok "9 revert după eșec curăță" || { ko "9 revert"; cat $BASE/out.txt; }
# 10 R1 receipt listing ports -> uninstalled
setup; printf 'pkgconfig\n' > $DB/chitanta.porturi; rc=$(run --instalare); [ $rc = 0 ] && grep -q 'uninstall pkgconfig' $BASE/st/log && [ ! -e $DB/chitanta.porturi ] && ok "10 portul instalat de R1 dezinstalat" || { ko "10"; cat $BASE/out.txt; }
# 11 /usr/local/bin pre-existing -> not recorded, not removed
setup; mkdir -p $R/usr/local/bin; echo x > $R/usr/local/bin/other; rc=$(run --instalare); rc2=$(run --revert); [ $rc = 0 ] && [ $rc2 = 0 ] && [ -f $R/usr/local/bin/other ] && [ ! -e $R/usr/local/sbin ] && ok "11 dosar existent păstrat, cel creat scos" || { ko "11 $rc $rc2"; cat $BASE/out.txt; }
# 12 Tahoe
setup; echo 25G429 > $BASE/st/build; rc=$(run --instalare); [ $rc = 1 ] && has 'doar în Golden' && ok "12 Tahoe: oprit" || ko "12"
# 13 tampered kit
setup; echo x >> $BASE/k/ntfs-3g; rc=$(run --instalare); [ $rc = 1 ] && has 'KIT.sha256' && ok "13 kit modificat: oprit" || ko "13"
# 14 concurrent
setup; mkdir -p $DB/ruleaza; rc=$(run --instalare); [ $rc = 1 ] && has 'rulează deja' && [ -d $DB/ruleaza ] && ok "14 execuție concurentă refuzată" || ko "14"
# 15 no MacPorts at all -> install fine
setup; rm -rf $R/opt/local; rc=$(run --instalare); [ $rc = 0 ] && has 'nicio construcție MacPorts' && ok "15 fără MacPorts: instalare fără el" || { ko "15"; cat $BASE/out.txt; }
echo "REZULTAT $P PASS / $F FAIL"

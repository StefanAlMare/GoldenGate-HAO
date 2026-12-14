#!/bin/bash
# GG-C2U-12 R4 simulation. Usage: test12r4.sh KITDIR
KIT=$(cd "$1" && pwd); BASE=/tmp/u12r4sim; P=0; F=0
ok(){ P=$((P+1)); echo "PASS $*"; }; ko(){ F=$((F+1)); echo "FAIL $*"; }
setup(){ rm -rf $BASE; R=$BASE/root; ST=$BASE/st; FK=$BASE/fk; TC=$BASE/tc
  mkdir -p $BASE/k $R/Library/Filesystems "$R/Library/LaunchDaemons" $R/private/var/db $R/private/etc $ST $FK $R/usr/local/lib/pkgconfig $R/usr/local/include/fuse $R/opt/local/bin $R/opt/local/lib/pkgconfig $R/opt/local/sbin $TC/usr/bin $TC/SDKs/MacOSX.sdk
  cp $KIT/* $BASE/k/
  printf 'UUID=00000000-0000-4000-8000-000000000006 none auto ro,noauto 0 0\n' > $R/private/etc/fstab
  mkdir -p $R/Library/Filesystems/macfuse.fs/Contents/Resources; echo 5.5.0 > $R/Library/Filesystems/macfuse.fs/Contents/Info.plist
  printf '#!/bin/sh\n' > $R/Library/Filesystems/macfuse.fs/Contents/Resources/mount_macfuse; chmod 4755 $R/Library/Filesystems/macfuse.fs/Contents/Resources/mount_macfuse
  echo lib > $R/usr/local/lib/libfuse.2.dylib; echo pc > $R/usr/local/lib/pkgconfig/fuse.pc; echo h > $R/usr/local/include/fuse/fuse.h
  echo pc > $R/opt/local/lib/pkgconfig/zlib.pc
  for t in clang++ make ar ranlib ld; do printf '#!/bin/sh\nexit 0\n' > $TC/usr/bin/$t; done
  printf '#!/bin/sh\necho "Apple clang version 17.0.0 (clang-1700.6.3.2)"\n' > $TC/usr/bin/clang
  # R1 leftovers
  mkdir -p $R/private/var/db/gg-c2u12 $R/opt/local/var/macports/build/_opt_local_var_macports_sources_x_fuse_macfuse $R/opt/local/var/macports/distfiles/macfuse $R/opt/local/var/macports/logs
  : > $R/private/var/db/gg-c2u12/porturi-inainte
  printf '  git @2.56.1_0 (active)\n  gettext-runtime @0.22.5_0 (active)\n  python314 @3.14.10_0 (active)\n' > $ST/ports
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
q=0; while [[ \$1 == -* ]]; do shift; done
case \$1 in
 installed) if [ -n "\$2" ]; then grep "^  \$2 @" "$ST/ports"; else cat "$ST/ports"; fi; exit 0;;
 clean) echo "clean \${*:2}" >> "$ST/log"; [ "\$2" = --all ] && rm -rf $R/opt/local/var/macports/build/*macfuse* $R/opt/local/var/macports/distfiles/macfuse; exit 0;;
 uninstall) echo "uninstall \$2" >> "$ST/log"; [ -f "$ST/uninstfail" ] && exit 1; grep -v "^  \$2 @" "$ST/ports" > "$ST/p2"; mv "$ST/p2" "$ST/ports"; [ "\$2" = ntfs-3g ] && rm -f $R/opt/local/bin/ntfs-3g; exit 0;;
 install) echo "install \${*:2}" >> "$ST/log"; echo "PORTSRC=\$PORTSRC" >> "$ST/log"; cat "\$PORTSRC" >> "$ST/log"
   [ -L $R/opt/local/lib/pkgconfig/fuse.pc ] || { echo "Error: macfuse build failed"; exit 1; }
   printf '  ossp-uuid @1.6.2_13 (active)\n' >> "$ST/ports"
   if [ -f "$ST/portfail" ]; then mkdir -p $R/opt/local/var/macports/logs/x/ntfs-3g; echo "clang: error: linker failed" > $R/opt/local/var/macports/logs/x/ntfs-3g/main.log; echo "Error: Failed to build ntfs-3g"; exit 1; fi
   printf '  pkgconfig @0.29.2_3 (active)\n  ntfs-3g @2026.11.30_0 (active)\n' >> "$ST/ports"
   printf '#!/bin/bash\n# /usr/local/lib/libfuse.2.dylib\necho "ntfs-3g 2026.11.30 external FUSE 29" >&2\n' > $R/opt/local/bin/ntfs-3g; chmod 755 $R/opt/local/bin/ntfs-3g
   echo "--->  Installing ntfs-3g @2026.11.30_0"; exit 0;;
esac; exit 0
X
  chmod 755 $FK/* $R/opt/local/bin/port $TC/usr/bin/*
  cat > $BASE/guard.sh <<G
#!/bin/bash
[ "\$1" = --instaleaza ] || exit 1
[ -f $ST/guardfail ] && { echo "REZULTAT PASS=3 FAIL=1 INFO=0 NOT_VERIFIED=0"; exit 0; }
mkdir -p "$R/Library/Filesystems/ggntfs.fs/Contents/Resources" "$R/Library/Application Support/GoldenGate" $R/private/var/db/gg-ntfs-guard-r3/x
cp $BASE/k/ggntfs.util "$R/Library/Filesystems/ggntfs.fs/Contents/Resources/ggntfs.util"
cp $BASE/k/gg-ntfsd "$R/Library/Application Support/GoldenGate/gg-ntfsd"
echo '<string>/Library/Application Support/GoldenGate/gg-ntfsd</string>' > "$R/Library/LaunchDaemons/com.goldengate.ntfsd.plist"
[ -x $R/opt/local/bin/ntfs-3g ] || { echo "REZULTAT PASS=0 FAIL=1 (ntfs-3g lipsă la selftest)"; exit 0; }
touch $ST/running; echo "/dev/disk0s3 on /Volumes/Win (macfuse, local)" > $ST/mounts
echo "REZULTAT PASS=6 FAIL=0 INFO=3 NOT_VERIFIED=0"
G
  chmod 755 $BASE/guard.sh; : > $ST/log; }
run(){ GG_SIM=1 GG_SIM_ROOT=$BASE/root GG_SIM_PATH=$BASE/fk GG_SIM_GUARD=$BASE/guard.sh GG_SIM_TC=$BASE/tc GG_SIM_SLEEP=0 GG_SIM_SLEEP0=0 bash $BASE/k/GG-C2U-12-NTFS-P5Q.sh "$@" > $BASE/out.txt 2>&1; echo $?; }
has(){ grep -q -- "$1" $BASE/out.txt; }
h16(){ sha256sum < "$1" | cut -c1-16; }
R=$BASE/root; DB=$R/private/var/db/gg-c2u12; ST=$BASE/st
# 1 install
setup; rc=$(run --instalare)
[ $rc = 0 ] && has 'GG_C2U_12_INSTALARE=PASS' && ok "1 instalare PASS" || { ko "1 rc=$rc"; cat $BASE/out.txt; }
[ -L $R/opt/local/lib/pkgconfig/fuse.pc ] && [ "$(readlink $R/opt/local/lib/pkgconfig/fuse.pc)" = /usr/local/lib/pkgconfig/fuse.pc ] && ok "1 fuse.pc -> macFUSE lui gg-user" || ko "1 fuse.pc"
grep -q "install ntfs-3g configure.cc=$BASE/tc/usr/bin/clang configure.cxx=$BASE/tc/usr/bin/clang++ configure.objc=$BASE/tc/usr/bin/clang configure.objcxx=$BASE/tc/usr/bin/clang++ configure.cpp=$BASE/tc/usr/bin/clang -E configure.sdkroot=$BASE/tc/SDKs/MacOSX.sdk build.cmd=$BASE/tc/usr/bin/make" $ST/log && ok "1 port install cu toolchain-ul nativ" || { ko "1 opțiuni port"; cat $ST/log; }
grep -q "^binpath /opt/local/bin:/opt/local/sbin:$BASE/tc/usr/bin:/bin:/sbin:/usr/bin:/usr/sbin$" $ST/log && grep -qx 'macportsuser root' $ST/log && grep -qx 'revupgrade_autorun no' $ST/log && ok "1 PORTSRC temporar (binpath, macportsuser, revupgrade)" || ko "1 PORTSRC"
[ ! -e $DB/mp-* ] 2>/dev/null; ls -d $DB/mp-* >/dev/null 2>&1 && ko "1 PORTSRC rămas" || ok "1 PORTSRC temporar șters"
[ "$(cat $DB/chitanta.porturi-r4 | tr '\n' ' ')" = "ntfs-3g ossp-uuid pkgconfig " ] && ok "1 porturi noi înregistrate (fără cele preexistente)" || ko "1 chitanta porturi: $(cat $DB/chitanta.porturi-r4)"
grep -q 'clean --dist ntfs-3g' $ST/log && grep -q 'clean --dist pkgconfig' $ST/log && ok "1 distfiles curățate" || ko "1 distfiles"
grep -q 'clean --all macfuse' $ST/log && [ ! -e $R/opt/local/var/macports/build/_opt_local_var_macports_sources_x_fuse_macfuse ] && [ ! -e $R/opt/local/var/macports/distfiles/macfuse ] && [ ! -e $DB/porturi-inainte ] && ok "1 resturile R1 curățate" || ko "1 resturi R1"
[ ! -e $R/private/etc/fstab ] && [ "$(h16 $DB/chitanta.fstab)" = 9052a4818db58c50 ] && ok "1 fstab scos, copie în chitanță" || ko "1 fstab"
has 'ntfs-3g pornește: ntfs-3g 2026.11.30 external FUSE 29' && has 'toolchain nativ: Apple clang' && ok "1 ntfs-3g pornește, toolchain raportat" || ko "1 versiune"
[ ! -d $DB/ruleaza ] && has '\[montat\] /dev/disk0s3' && ok "1 blocare eliberată, montare vizibilă" || ko "1 stare"
# 2 rerun (idempotent, no rebuild, toolchain not needed)
rm -rf $BASE/tc; : > $ST/log; rc=$(run --instalare); [ $rc = 0 ] && has 'e deja instalat' && has 'nicio construcție MacPorts rămasă' && has 'fstab nu există' && ! grep -q '^install' $ST/log && ok "2 a doua rulare idempotentă, fără toolchain" || { ko "2"; cat $BASE/out.txt; }
# 3 verificare
rc=$(run --verificare); [ $rc = 0 ] && has 'daemon: rulează' && has 'macFUSE: 5.5.0' && has 'port ntfs-3g: @2026.11.30_0' && has 'legătură spre /usr/local/lib/pkgconfig/fuse.pc' && ok "3 verificare" || { ko "3"; cat $BASE/out.txt; }
# 4 revert
: > $ST/log; rc=$(run --revert); [ $rc = 0 ] && has 'GG_C2U_12_REVERT=PASS' && ok "4 revert PASS" || { ko "4 rc=$rc"; cat $BASE/out.txt; }
[ "$(h16 $R/private/etc/fstab)" = 9052a4818db58c50 ] && [ "$(stat -c %a $R/private/etc/fstab)" = 644 ] && ok "4 fstab readus identic 0644" || ko "4 fstab"
[ "$(grep uninstall $ST/log | head -1)" = "uninstall ntfs-3g" ] && ! grep -q '^  ntfs-3g\|^  ossp-uuid\|^  pkgconfig' $ST/ports && grep -q '^  git @' $ST/ports && grep -q '^  gettext-runtime @' $ST/ports && ok "4 porturile kitului dezinstalate (ntfs-3g întâi), cele vechi păstrate" || { ko "4 porturi"; cat $ST/log $ST/ports; }
[ ! -e $R/opt/local/lib/pkgconfig/fuse.pc ] && [ -f $R/opt/local/lib/pkgconfig/zlib.pc ] && ok "4 legătura fuse.pc scoasă, pkgconfig păstrat" || ko "4 fuse.pc"
[ ! -e "$R/Library/Filesystems/ggntfs.fs" ] && [ ! -e $R/Library/LaunchDaemons/com.goldengate.ntfsd.plist ] && [ ! -e "$R/Library/Application Support/GoldenGate" ] && ok "4 garda scoasă" || ko "4 garda"
[ -d $R/Library/Filesystems/macfuse.fs ] && [ -f $R/usr/local/lib/libfuse.2.dylib ] && [ -f $R/usr/local/lib/pkgconfig/fuse.pc ] && ok "4 macFUSE lui gg-user păstrat" || ko "4 macFUSE atins"
[ ! -e $DB ] && [ ! -e $R/private/var/db/gg-ntfs-guard-r3 ] && ok "4 fără chitanțe rămase" || ko "4 chitanțe: $(ls $DB 2>/dev/null)"
grep -q 'unmount /dev/disk0s3' $ST/log && ok "4 demontare înainte" || ko "4 demontare"
# 5 no macFUSE -> stop, nothing written
setup; rm -rf $R/Library/Filesystems/macfuse.fs; rc=$(run --instalare)
[ $rc = 1 ] && has 'macFUSE lipsește' && [ ! -L $R/opt/local/lib/pkgconfig/fuse.pc ] && [ -e $R/private/etc/fstab ] && [ -e $R/opt/local/var/macports/build/_opt_local_var_macports_sources_x_fuse_macfuse ] && [ ! -d $DB/ruleaza ] && ok "5 fără macFUSE: oprit înainte de orice scriere" || { ko "5"; cat $BASE/out.txt; }
# 6 macFUSE without pkgconfig file
setup; rm $R/usr/local/lib/pkgconfig/fuse.pc; rc=$(run --instalare); [ $rc = 1 ] && has 'incomplet' && ok "6 macFUSE incomplet: oprit" || { ko "6"; cat $BASE/out.txt; }
# 7 wrong macFUSE version
setup; echo 5.4.1 > $R/Library/Filesystems/macfuse.fs/Contents/Info.plist; rc=$(run --instalare); [ $rc = 1 ] && has 'versiunea 5.4.1' && ok "7 altă versiune macFUSE: oprit" || { ko "7"; cat $BASE/out.txt; }
# 8 no toolchain -> stop before writes
setup; rm -rf $BASE/tc; rc=$(run --instalare); [ $rc = 1 ] && has 'toolchain-ul nativ lipsește' && [ -e $R/opt/local/var/macports/build/_opt_local_var_macports_sources_x_fuse_macfuse ] && [ -e $R/private/etc/fstab ] && ! grep -q install $ST/log && ok "8 fără toolchain: oprit înainte de orice scriere" || { ko "8"; cat $BASE/out.txt; }
# 9 clang does not start
setup; printf '#!/bin/sh\nexit 132\n' > $BASE/tc/usr/bin/clang; rc=$(run --instalare); [ $rc = 1 ] && has 'clang-ul nativ nu pornește' && ok "9 clang care nu pornește: oprit" || { ko "9"; cat $BASE/out.txt; }
# 10 foreign fuse.pc
setup; echo other > $R/opt/local/lib/pkgconfig/fuse.pc; rc=$(run --instalare); [ $rc = 1 ] && has 'fuse.pc există' && grep -q other $R/opt/local/lib/pkgconfig/fuse.pc && ok "10 fuse.pc străin: oprit, neatins" || { ko "10"; cat $BASE/out.txt; }
# 11 port build fails -> main.log shown, receipts kept, revert cleans
setup; touch $ST/portfail; rc=$(run --instalare); [ $rc = 1 ] && has 'port install ntfs-3g a eșuat' && has '\[main.log\] clang: error: linker failed' && [ -e $R/private/etc/fstab ] && [ "$(cat $DB/chitanta.porturi-r4)" = ossp-uuid ] && ok "11 eșec port: jurnal în raport, fstab neatins, chitanță" || { ko "11"; cat $BASE/out.txt; }
ls -d $DB/mp-* >/dev/null 2>&1 && ko "11 PORTSRC rămas după eșec" || ok "11 PORTSRC șters și după eșec"
: > $ST/log; rc=$(run --revert); [ $rc = 0 ] && grep -q 'uninstall ossp-uuid' $ST/log && [ ! -e $R/opt/local/lib/pkgconfig/fuse.pc ] && [ ! -e $DB ] && grep -q '^  git @' $ST/ports && ok "11 revert după eșec: ossp-uuid și fuse.pc scoase" || { ko "11 revert"; cat $BASE/out.txt; }
# 12 foreign fstab
setup; echo 'UUID=X none ntfs rw' > $R/private/etc/fstab; rc=$(run --instalare); [ $rc = 1 ] && has 'fstab are alt conținut' && [ ! -L $R/opt/local/lib/pkgconfig/fuse.pc ] && ok "12 fstab străin: oprit" || { ko "12"; cat $BASE/out.txt; }
# 13 guard fails -> fstab untouched
setup; touch $ST/guardfail; rc=$(run --instalare); [ $rc = 1 ] && has 'garda NTFS nu a trecut' && [ -e $R/private/etc/fstab ] && ok "13 garda eșuată: fstab neatins" || { ko "13"; cat $BASE/out.txt; }
# 14 R1 receipt listing a port -> uninstalled
setup; printf 'pkgconfig\n' > $DB/chitanta.porturi; rc=$(run --instalare); [ $rc = 0 ] && grep -q 'uninstall pkgconfig' $ST/log && [ ! -e $DB/chitanta.porturi ] && ok "14 portul instalat de R1 dezinstalat" || { ko "14"; cat $BASE/out.txt; }
# 15 pkgconfig dir missing -> created, recorded, removed on revert
setup; rm -rf $R/opt/local/lib/pkgconfig; rc=$(run --instalare); rc2=$(run --revert); [ $rc = 0 ] && [ $rc2 = 0 ] && [ ! -e $R/opt/local/lib/pkgconfig ] && ok "15 dosar pkgconfig creat de kit, scos la revert" || { ko "15 $rc $rc2"; cat $BASE/out.txt; }
# 16 Tahoe / tampered / concurrent / no MacPorts
setup; echo 25G429 > $ST/build; rc=$(run --instalare); [ $rc = 1 ] && has 'doar în Golden' && ok "16 Tahoe: oprit" || ko "16"
setup; echo x >> $BASE/k/gg-ntfsd; rc=$(run --instalare); [ $rc = 1 ] && has 'KIT.sha256' && ok "17 kit modificat: oprit" || ko "17"
setup; mkdir -p $DB/ruleaza; rc=$(run --instalare); [ $rc = 1 ] && has 'rulează deja' && [ -d $DB/ruleaza ] && ok "18 execuție concurentă refuzată" || ko "18"
setup; rm -f $R/opt/local/bin/port; rc=$(run --instalare); [ $rc = 1 ] && has 'MacPorts lipsește' && [ -e $R/private/etc/fstab ] && ok "19 fără MacPorts: oprit" || { ko "19"; cat $BASE/out.txt; }
# 20 uninstall fails in revert -> FAIL, receipts kept
setup; rc=$(run --instalare); touch $ST/uninstfail; rc2=$(run --revert); [ $rc2 = 1 ] && has 'nu s-au putut dezinstala' && [ -f $DB/chitanta.porturi-r4 ] && ok "20 dezinstalare eșuată: FAIL, chitanța rămâne" || { ko "20 $rc2"; cat $BASE/out.txt; }
echo "REZULTAT $P PASS / $F FAIL"

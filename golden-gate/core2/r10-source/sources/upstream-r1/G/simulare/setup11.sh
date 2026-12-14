#!/bin/bash
# setup11 · stare simulată pentru GG-C2U-11-FAT-P5Q: Data Golden C2N-B fără rețetă (Linux, rădăcină). MOD=golden simulează P5Q pornit în Golden.
set -e
D=$(cd "$(dirname "$0")" && pwd); KS=$D/../kit-src; HS=/home/user/lythka/hao/patches/kernel/files/golden-gate-fat-kext-mount
S=/tmp/sim11; rm -rf $S; mkdir -p $S/{bin,tmp,home/GG-C2U-11/kit,sys,tree/{sys,pb,data,snaps}}
export SIM10=$S
cp $D/fake10.py $S/fake10.py; chmod +x $S/fake10.py
for t in diskutil mount_apfs umount stat cp chflags; do ln -s $S/fake10.py $S/bin/$t; done
if [[ ${MOD:-tahoe} == golden ]]; then printf '#!/bin/sh\necho 26B131\n' > $S/bin/sw_vers; else printf '#!/bin/sh\necho 25G429\n' > $S/bin/sw_vers; fi
printf '#!/bin/sh\ncase "$2" in *msdos.fs*|*exfat.fs*) printf "  \\"FSImplementation\\" => [\\n    0 => {\\n      \\"FSImplementationType\\" => \\"kext\\"\\n";; *) exit 1;; esac\n' > $S/bin/plutil
chmod +x $S/bin/sw_vers $S/bin/plutil
DT=$S/tree/data; mkdir -p $DT/Library/Preferences/SystemConfiguration $DT/Users/gg-user $DT/private/var/db $DT/private/etc
printf 'net prefs\n' > $DT/Library/Preferences/SystemConfiguration/preferences.plist; printf 'UUID=E5B6F154 none ntfs ro,noauto\n' > $DT/private/etc/fstab
echo '{"group":"00000000-0000-4000-8000-000000000001","snaps":["s0"],"rootto":"s0"}' > $S/state.json; mkdir -p $S/tree/snaps/s0
K=$S/home/GG-C2U-11/kit
cp $HS/FSKit.plist $HS/DiskArbitration.plist $HS/com.apple.DiskArbitration.diskarbitrationd.plist $KS/GG-C2U-11-FAT-P5Q.sh $KS/GG-C2U-11-FAT-IMAC.sh $K/
( cd $K && sha256sum $(ls | grep -v -x KIT.sha256) > KIT.sha256 )
echo setup11-ok

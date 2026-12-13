#!/bin/bash
# reface starea simulării P5Q
set -e
S=/tmp/sim5; export SIMST=$S/st GG_DEVR=$S/dev SIMTREE=$S/tree
rm -rf $SIMST $GG_DEVR $SIMTREE $S/home; mkdir -p $SIMST $GG_DEVR $SIMTREE/{sys,pb,efi/EFI/OC} $S/home/GG-C2N/kit/jurnale
# conținutul C2N-B
T=$SIMTREE/sys; mkdir -p $T/usr/lib/hao/{aot,definitions,if} $T/usr/libexec $T/System/Library/KernelCollections $T/System/Library/PrivateFrameworks/SkyLight.framework/Versions/A/Resources
for f in libhao.dylib libhao_identity.dylib libGGKeplerFramebuffer.dylib install.json; do echo "hao $f" > $T/usr/lib/hao/$f; done
echo dss > $T/usr/lib/dss_shim.dylib; echo lexec > $T/usr/libexec/hao; echo dyld > $T/usr/lib/dyld; echo ws > $T/System/Library/PrivateFrameworks/SkyLight.framework/Versions/A/Resources/WindowServer
printf 'xx Darwin Kernel Version 27.2.0 yy' > $T/System/Library/KernelCollections/BootKernelExtensions.kc
chmod 755 $T/usr/lib/hao $T/usr/lib/hao/*/ ; chmod 644 $T/usr/lib/hao/install.json
mkdir -p $SIMTREE/pb/cryptex1/current $SIMTREE/pb/System/Library/CoreServices; head -c 300000 /dev/urandom > $SIMTREE/pb/cryptex1/current/os.dmg; cp $SIMTREE/pb/cryptex1/current/os.dmg $SIMTREE/pb/cryptex1/current/os.clone.dmg; echo efi > $SIMTREE/pb/System/Library/CoreServices/boot.efi
echo "config" > $SIMTREE/efi/EFI/OC/config.plist
# kit
K=$S/home/GG-C2N/kit
head -c 2000000 /dev/urandom > $K/GG-C2N-B.dmg
( cd $T && { find usr/lib/hao -type f; echo usr/lib/dss_shim.dylib; echo usr/libexec/hao; echo usr/lib/dyld; echo System/Library/PrivateFrameworks/SkyLight.framework/Versions/A/Resources/WindowServer; echo System/Library/KernelCollections/BootKernelExtensions.kc; } | sort | while read -r f; do shasum -a 256 "./$f"; done ) > $K/GG-C2N-B.system-files.sha256
( cd $T && { find usr/lib/hao; echo usr/lib/dss_shim.dylib; echo usr/libexec/hao; } | sort | while read -r f; do echo "$f|$($S/bin/stat -f '%Lp|%u:%g|%Sf' "$f")"; done ) > $K/GG-C2N-B.installed-meta.txt
cat > $K/GG-C2N-B.conf <<C
DMG_NAME=GG-C2N-B.dmg
DMG_SHA=$(shasum -a 256 $K/GG-C2N-B.dmg | cut -d' ' -f1)
SRCVOL=GoldenGate-E-R6
SRCSNAP=com.apple.bless.00000000-0000-4000-8000-000000000005
CX_SIZE=300000
CX_SHA=$(shasum -a 256 $SIMTREE/pb/cryptex1/current/os.dmg | cut -d' ' -f1)
BOOTKC_SHA=$(shasum -a 256 $T/System/Library/KernelCollections/BootKernelExtensions.kc | cut -d' ' -f1)
DARWIN='Darwin Kernel Version 27.2.0'
R271_GROUP=00000000-0000-4000-8000-000000000006
R271_SNAP=com.apple.bless.00000000-0000-4000-8000-000000000007
R271_PSIZE=67108864
C
echo "x  GG-C2N-B.dmg" > $K/GG-C2N-B.dmg.sha256
sed -e 's#PATH=/usr/bin:/bin:/usr/sbin:/sbin#PATH=/tmp/sim5/bin:/usr/bin:/bin:/usr/sbin:/sbin#' -e 's#/usr/sbin/diskutil#diskutil#g; s#/usr/bin/plutil#plutil#g; s#/usr/sbin/ioreg#ioreg#g; s#/usr/sbin/asr#asr#g; s#/usr/sbin/bless#bless#g; s#/sbin/mount_apfs#mount_apfs#g; s#/sbin/umount#umount#g; s#/usr/sbin/sysctl#sysctl#g; s#/usr/bin/caffeinate#caffeinate#g' \
  -e 's#"/dev/r$T"#"$GG_DEVR/r$T"#g' -e 's#/private/var/tmp#/tmp#g' /tmp/c2n06/GG-C2N-05-P5Q.sh > $K/GG-C2N-05-P5Q.sh
cp /tmp/c2n06/GG-C2N-05-CONTRACT.md $K/
( cd $K && shasum -a 256 GG-C2N-05-P5Q.sh GG-C2N-05-CONTRACT.md GG-C2N-B.conf GG-C2N-B.system-files.sha256 GG-C2N-B.installed-meta.txt GG-C2N-B.dmg.sha256 > KIT.sha256 )
# disc
mk() { truncate -s $2 $GG_DEVR/r$1; }
mk disk0s1 1048576; mk disk0s2 1048576; mk disk0s3 1048576; mk disk0s4 1048576; mk disk0s5 1048576; mk disk0s6 67108864
python3 - <<P
import json,os
D='$GG_DEVR'
h={'cuuid':'R271-CONT-UUID','group':'00000000-0000-4000-8000-000000000006','kind':'r271','marker':'R271 date','snaps':[{'SnapshotName':'com.apple.bless.00000000-0000-4000-8000-000000000007','SnapshotUUID':'AAAA-SNAP','RootTo':True}],'vols':[{'role':'Data','name':'GoldenGate-E-R6 - Data'},{'role':'System','name':'GoldenGate-E-R6'},{'role':'Preboot','name':'Preboot'},{'role':'Recovery','name':'Recovery'}]}
d=json.dumps(h).encode()
with open(D+'/rdisk0s6','r+b') as f:
    f.write(d+b'\0'*(4096-len(d)))
    for off in (1<<20, 9<<20, 30<<20): f.seek(off); f.write(os.urandom(1<<20))
G='00000000-0000-4000-8000-000000000008'
parts=[('disk0s1',20480,1048576,'00000000-0000-4000-8000-000000000009','U1'),('disk0s2',2000000,1048576,G,'U2'),('disk0s3',4000000,1048576,'00000000-0000-4000-8000-00000000000A','U3'),('disk0s4',6000000,1048576,'00000000-0000-4000-8000-00000000000B','U4'),('disk0s5',8000000,1048576,'00000000-0000-4000-8000-00000000000C','U5'),('disk0s6',10000000,67108864,G,'U6')]
s={'bootstore':'disk0s2','bootcont':'disk1','wholes':{'disk0':'Physical'},'boot':'1700000000','mounts':{},
   'parts':[{'bsd':b,'whole':'disk0','base':ba,'size':sz,'content':c,'uuid':u,'ctype':'Apple_APFS' if c==G else 'Other','attached':b=='disk0s6','cont':'disk2' if b=='disk0s6' else ''} for b,ba,sz,c,u in parts]}
json.dump(s,open('$SIMST/state.json','w'),indent=1)
P
echo setup-ok

#!/bin/bash
# setup7 · reface starea simulată C2N-B + R2 pentru GG-C2U-06-P5Q (Linux, rădăcină). Uz: bash setup7.sh
set -e
D=$(cd "$(dirname "$0")" && pwd); KS=$D/../kit-src
S=/tmp/sim7; rm -rf $S; mkdir -p $S/{bin,tmp,home/GG-C2U-06/kit,tree/{sys,pb,data,snaps}}
export SIM7=$S
cp $D/fake7.py $S/fake7.py; chmod +x $S/fake7.py
for t in diskutil mount_apfs umount bless plutil stat cp chflags; do ln -s $S/fake7.py $S/bin/$t; done
GROUP=00000000-0000-4000-8000-000000000001
AIRB=System/Library/Extensions/GeForceAIRPlugin.bundle/Contents/MacOS
T=$S/tree/sys; mkdir -p $T/usr/lib/hao/{aot,definitions,if} $T/usr/libexec $T/System/Library/CoreServices $T/$AIRB
w(){ printf '%s\n' "$2" > "$T/$1"; chmod ${3:-755} "$T/$1"; }
w usr/lib/dyld 'dyld R2 2fc4e0d5'; w usr/lib/hao/libGGKeplerFramebuffer.dylib 'K1nb'; w usr/lib/hao/libhao.dylib 'libhao feac00cb'
w $AIRB/GeForceAIRPlugin 'AIRPlugin 2.0.9'; w $AIRB/GeForceAIRPlugin_real.dylib 'AIRPlugin_real 2.0.9'
w usr/lib/hao/libGGMetalABIIngress.dylib 'ingress N2'; w usr/lib/hao/libhao_identity.dylib 'identity 29ca19d6'
w usr/libexec/hao 'hao d838eee0'; w usr/lib/hao/libhao_swift_compat.dylib 'swift_compat 0d40a6c4'
w usr/lib/hao/if/swift.thunks 'if' 644
SNAP=com.apple.bless.00000000-0000-4000-8000-000000000002; cp -a $T $S/tree/snaps/$SNAP
echo "{\"group\":\"$GROUP\",\"snaps\":[\"$SNAP\"],\"rootto\":\"$SNAP\"}" > $S/state.json
K=$S/home/GG-C2U-06/kit
printf 'dyld c895e23c\n' > $K/dyld; printf 'K1v\n' > $K/libGGKeplerFramebuffer.dylib; printf 'libhao 09a74d68\n' > $K/libhao.dylib; printf 'AIRPlugin 2.0.10\n' > $K/GeForceAIRPlugin
h(){ sha256sum "$1" | cut -d' ' -f1; }
python3 - "$KS/GG-C2U-06-P5Q.sh" "$K/GG-C2U-06-P5Q.sh" <<P
import sys
s=open(sys.argv[1],encoding='utf-8').read()
R={'2fc4e0d5fe06b1b3cdbdf9337bc1fe3588f3367a2d22d97bfc99655b587b9d04':'$(h $T/usr/lib/dyld)',
 'c895e23c44478279c5e425412ebfd082c62ce62a6c5bbcebf96f018d9df10226':'$(h $K/dyld)',
 '6f73106e0be4ad2b0f2ce2935dcae57587122af6d373919b01577ad01b09c186':'$(h $T/usr/lib/hao/libGGKeplerFramebuffer.dylib)',
 'a6e84d17fba4a573a5e90f499a6a381133f3771c56401c80325bd86025b6f74f':'$(h $K/libGGKeplerFramebuffer.dylib)',
 'feac00cb365166d7df10378d19ddd826558553d983fd27012d330dba42b34ad2':'$(h $T/usr/lib/hao/libhao.dylib)',
 '09a74d68bfc98558b07430bd37afc6f53ca0e1dc9d5ed7c85d375dfdb5689222':'$(h $K/libhao.dylib)',
 'bcb45dc429a7632a0496b4d9f6f2d8df20f170ff1481a0a67979a9ad266d123e':'$(h $T/$AIRB/GeForceAIRPlugin)',
 '6adb9b581e1e1c8f2a223af2547ae42b72183397711de916038ac093ed7d6008':'$(h $K/GeForceAIRPlugin)',
 '0cbcf3125ab09653eea1aa9fb69068fa5e09fb70801c223b8503962157c9eb82':'$(h $T/usr/lib/hao/libGGMetalABIIngress.dylib)',
 '29ca19d69b239887f62c7eb480ad70e3924ec467cf229e5f9f5a9145578f40d6':'$(h $T/usr/lib/hao/libhao_identity.dylib)',
 'd838eee06c923edbd3324c2569c726928dd29b0d128573a4ceaa3154b1ca5dbb':'$(h $T/usr/libexec/hao)',
 '0d40a6c4ad52dc988d44d3c13876ea26d720c47da4574244dc770bf811a0bfb4':'$(h $T/usr/lib/hao/libhao_swift_compat.dylib)',
 '062ce12e7f293136882eb98a50e450057d5d138d7d72410f0c568f793382cb62':'$(h $T/$AIRB/GeForceAIRPlugin_real.dylib)'}
for k,v in R.items():
    assert s.count(k)==1, k; s=s.replace(k,v)
open(sys.argv[2],'w',encoding='utf-8').write(s)
P
cp $KS/GG-C2U-06-P5Q-IMAC.sh $K/
( cd $K && sha256sum $(ls | grep -v -x -e KIT.sha256 -e stare -e jurnale) > KIT.sha256 )
echo setup7-ok

#!/bin/bash
# setup8 · reface starea simulată de după GG-C2U-06 (dyld r1, K1v, libhao 63b057bd+Penryn, GeForceAIRPlugin 2.0.10) pentru GG-C2U-08-P5Q (Linux, rădăcină)
set -e
D=$(cd "$(dirname "$0")" && pwd); KS=$D/../kit-src
S=/tmp/sim8; rm -rf $S; mkdir -p $S/{bin,tmp,home/GG-C2U-08/kit,tree/{sys,pb,data,snaps}}
export SIM8=$S
cp $D/fake8.py $S/fake8.py; chmod +x $S/fake8.py
for t in diskutil mount_apfs umount bless plutil stat cp chflags; do ln -s $S/fake8.py $S/bin/$t; done
GROUP=00000000-0000-4000-8000-000000000001
AIRB=System/Library/Extensions/GeForceAIRPlugin.bundle/Contents/MacOS
T=$S/tree/sys; mkdir -p $T/usr/lib/hao/{aot,definitions,if} $T/usr/libexec $T/System/Library/CoreServices $T/$AIRB
w(){ printf '%s\n' "$2" > "$T/$1"; chmod ${3:-755} "$T/$1"; }
w usr/lib/dyld 'dyld r1 c895e23c'; w usr/lib/hao/libGGKeplerFramebuffer.dylib 'K1v'; w usr/lib/hao/libhao.dylib 'libhao 09a74d68'
w $AIRB/GeForceAIRPlugin 'AIRPlugin 2.0.10'; w $AIRB/GeForceAIRPlugin_real.dylib 'AIRPlugin_real 2.0.9'
w usr/lib/hao/libGGMetalABIIngress.dylib 'ingress N2'; w usr/lib/hao/libhao_identity.dylib 'identity 29ca19d6'
w usr/libexec/hao 'hao d838eee0'; w usr/lib/hao/libhao_swift_compat.dylib 'swift_compat 0d40a6c4'
w usr/lib/hao/if/swift.thunks 'if' 644
SNAP=com.apple.bless.00000000-0000-4000-8000-000000000003; cp -a $T $S/tree/snaps/$SNAP
echo "{\"group\":\"$GROUP\",\"snaps\":[\"$SNAP\"],\"rootto\":\"$SNAP\"}" > $S/state.json
K=$S/home/GG-C2U-08/kit
printf 'dyld r2 f9529714\n' > $K/dyld
h(){ sha256sum "$1" | cut -d' ' -f1; }
python3 - "$KS/GG-C2U-08-P5Q.sh" "$K/GG-C2U-08-P5Q.sh" <<P
import sys
s=open(sys.argv[1],encoding='utf-8').read()
R={'c895e23c44478279c5e425412ebfd082c62ce62a6c5bbcebf96f018d9df10226':'$(h $T/usr/lib/dyld)',
 'f95297148ea9de53da5ebd2dd84ebc581c4621dc0a932d760dd7040730fa37f9':'$(h $K/dyld)',
 'a6e84d17fba4a573a5e90f499a6a381133f3771c56401c80325bd86025b6f74f':'$(h $T/usr/lib/hao/libGGKeplerFramebuffer.dylib)',
 '09a74d68bfc98558b07430bd37afc6f53ca0e1dc9d5ed7c85d375dfdb5689222':'$(h $T/usr/lib/hao/libhao.dylib)',
 '6adb9b581e1e1c8f2a223af2547ae42b72183397711de916038ac093ed7d6008':'$(h $T/$AIRB/GeForceAIRPlugin)',
 '0cbcf3125ab09653eea1aa9fb69068fa5e09fb70801c223b8503962157c9eb82':'$(h $T/usr/lib/hao/libGGMetalABIIngress.dylib)',
 '29ca19d69b239887f62c7eb480ad70e3924ec467cf229e5f9f5a9145578f40d6':'$(h $T/usr/lib/hao/libhao_identity.dylib)',
 'd838eee06c923edbd3324c2569c726928dd29b0d128573a4ceaa3154b1ca5dbb':'$(h $T/usr/libexec/hao)',
 '0d40a6c4ad52dc988d44d3c13876ea26d720c47da4574244dc770bf811a0bfb4':'$(h $T/usr/lib/hao/libhao_swift_compat.dylib)',
 '062ce12e7f293136882eb98a50e450057d5d138d7d72410f0c568f793382cb62':'$(h $T/$AIRB/GeForceAIRPlugin_real.dylib)'}
for k,v in R.items():
    assert s.count(k)==1, k; s=s.replace(k,v)
open(sys.argv[2],'w',encoding='utf-8').write(s)
P
cp $KS/GG-C2U-08-P5Q-IMAC.sh $K/
( cd $K && sha256sum $(ls | grep -v -x -e KIT.sha256 -e stare -e jurnale) > KIT.sha256 )
echo setup8-ok

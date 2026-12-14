#!/bin/bash
# setup10 · reface starea simulată de după GG-C2U-08 (dyld r2, K1v, libhao, GeForceAIRPlugin 2.0.10, originalele OCLP 2.0.9 ale driverului
# și ale serviciului de compilare) pentru GG-C2U-10-P5Q (Linux, rădăcină). VAR=2010 pune originalele 2.0.10 în locul celor 2.0.9.
set -e
D=$(cd "$(dirname "$0")" && pwd); KS=$D/../kit-src
S=/tmp/sim10; rm -rf $S; mkdir -p $S/{bin,tmp,home/GG-C2U-10/kit,tree/{sys,pb,data,snaps}}
export SIM10=$S
cp $D/fake10.py $S/fake10.py; chmod +x $S/fake10.py
for t in diskutil mount_apfs umount bless plutil stat cp chflags; do ln -s $S/fake10.py $S/bin/$t; done
GROUP=00000000-0000-4000-8000-000000000001
AIRB=System/Library/Extensions/GeForceAIRPlugin.bundle/Contents/MacOS
DRVB=System/Library/Extensions/GeForceMTLDriver.bundle/Contents
XPC=System/Library/Frameworks/Metal.framework/Versions/A/XPCServices/MTLCompilerService.xpc/Contents
T=$S/tree/sys; mkdir -p $T/usr/lib/hao/{aot,definitions,if} $T/usr/libexec $T/System/Library/CoreServices $T/$AIRB $T/$DRVB/MacOS $T/$DRVB/_CodeSignature $T/$XPC/MacOS $T/$XPC/_CodeSignature
w(){ printf '%s\n' "$2" > "$T/$1"; chmod ${3:-755} "$T/$1"; }
V=${VAR:-209}
w usr/lib/dyld 'dyld r2 f9529714'; w usr/lib/hao/libGGKeplerFramebuffer.dylib 'K1v'; w usr/lib/hao/libhao.dylib 'libhao 09a74d68'
w $AIRB/GeForceAIRPlugin 'AIRPlugin 2.0.10'; w $AIRB/GeForceAIRPlugin_real.dylib 'AIRPlugin_real 2.0.9'
w usr/lib/hao/libGGMetalABIIngress.dylib 'ingress N2'; w usr/lib/hao/libhao_identity.dylib 'identity 29ca19d6'
w usr/libexec/hao 'hao d838eee0'; w usr/lib/hao/libhao_swift_compat.dylib 'swift_compat 0d40a6c4'
w usr/lib/hao/if/swift.thunks 'if' 644
w $XPC/Info.plist 'xpc Info 9a666078' 644; w $DRVB/Info.plist 'drv Info 48ab200c' 644; w $DRVB/_CodeSignature/CodeResources 'drv seal e4977d22' 644
w $XPC/MacOS/libMTLRestore.dylib "restore $V"; w $XPC/MacOS/MTLCompilerService "service $V"; w $DRVB/MacOS/GeForceMTLDriver "driver $V"
w $XPC/_CodeSignature/CodeResources 'seal 44c929b3' 644
SNAP=com.apple.bless.00000000-0000-4000-8000-000000000005; cp -a $T $S/tree/snaps/$SNAP
echo "{\"group\":\"$GROUP\",\"snaps\":[\"$SNAP\"],\"rootto\":\"$SNAP\"}" > $S/state.json
K=$S/home/GG-C2U-10/kit
for f in libggc2-mtld.dylib libggc2-mtlc.dylib libMTLRestore.dylib CodeResources MTLCompilerService GeForceMTLDriver; do printf 'candidat %s\n' $f > $K/$f; done
h(){ printf '%s\n' "$1" | sha256sum | cut -d' ' -f1; }; hf(){ sha256sum "$1" | cut -d' ' -f1; }
python3 - "$KS/GG-C2U-10-P5Q.sh" "$K/GG-C2U-10-P5Q.sh" <<P
import sys
s=open(sys.argv[1],encoding='utf-8').read()
R={'a593283e0810882be086a5911730a59fe9b8298dcfb4391a86c49b1b32a851b8':'$(hf $K/libggc2-mtld.dylib)',
 'b5f2462b26afe2f1a608284997fed88bc15d14646a27f6f7a15b495408784b29':'$(hf $K/libggc2-mtlc.dylib)',
 '1d1c484a7c1f463d9334275ef972ee70f529113a4605a44421391047fa9787c1':'$(hf $K/libMTLRestore.dylib)',
 '3b742049b00b921e25cd4f395f82bc8da6c00ac42bf2e3b8a9a06883cfdc6c28':'$(hf $K/CodeResources)',
 'ac15308f155bb7cd02c02c09bef73ffc2eee3504f61ef1be4e954488870d2f04':'$(hf $K/MTLCompilerService)',
 '0a8ecdaf846f5e40b53b1691215b08b6f831a7367126b4438b7b1c31bcab7166':'$(hf $K/GeForceMTLDriver)',
 'b83b0bef4cdf36829aef44335de977975e4e95e36705473f0080dd4c8d92fa31':'$(h 'restore 209')',
 'ef7d211362925529ac4ee683ce55eac5186b9cb16cf299536487c465e18c5fd0':'$(h 'restore 2010')',
 '36d23920d5d70b2c10644eb985655d86539f3fb3571568bb5421da17b128ab70':'$(h 'service 209')',
 '99d004a87a759525334472383920eeb630edc7689a87431b9c29a318ee9be829':'$(h 'service 2010')',
 'ef7b365bd3e65e502b93b8bb87679bff38f60c46fd66f45c95c230b46008204d':'$(h 'driver 209')',
 '8b7875b51ce4a334ee2fee0ead8b90403ac680d00cafe53ddc30ad9e4a258611':'$(h 'driver 2010')',
 '44c929b34dc74e6132362840d58f1819e9d46e863126f71cc7fe4788e6e3be15':'$(h 'seal 44c929b3')',
 'f95297148ea9de53da5ebd2dd84ebc581c4621dc0a932d760dd7040730fa37f9':'$(h 'dyld r2 f9529714')',
 'a6e84d17fba4a573a5e90f499a6a381133f3771c56401c80325bd86025b6f74f':'$(h 'K1v')',
 '09a74d68bfc98558b07430bd37afc6f53ca0e1dc9d5ed7c85d375dfdb5689222':'$(h 'libhao 09a74d68')',
 '6adb9b581e1e1c8f2a223af2547ae42b72183397711de916038ac093ed7d6008':'$(h 'AIRPlugin 2.0.10')',
 '0cbcf3125ab09653eea1aa9fb69068fa5e09fb70801c223b8503962157c9eb82':'$(h 'ingress N2')',
 '29ca19d69b239887f62c7eb480ad70e3924ec467cf229e5f9f5a9145578f40d6':'$(h 'identity 29ca19d6')',
 'd838eee06c923edbd3324c2569c726928dd29b0d128573a4ceaa3154b1ca5dbb':'$(h 'hao d838eee0')',
 '0d40a6c4ad52dc988d44d3c13876ea26d720c47da4574244dc770bf811a0bfb4':'$(h 'swift_compat 0d40a6c4')',
 '062ce12e7f293136882eb98a50e450057d5d138d7d72410f0c568f793382cb62':'$(h 'AIRPlugin_real 2.0.9')',
 '9a66607830d52173e3df7ae659bd0b9224c171e0552206c1e41c7f53a81fb304':'$(h 'xpc Info 9a666078')',
 '48ab200ce0aa40bba5737e145c2da6baccc65bcc57ebd74ffbd18f017a661822':'$(h 'drv Info 48ab200c')',
 'e4977d22991bc34e677d53a5f5a52889e0b797c6a66f4aec0d5d4c86c7baa290':'$(h 'drv seal e4977d22')'}
for k,v in R.items():
    assert s.count(k)==1, k; s=s.replace(k,v)
open(sys.argv[2],'w',encoding='utf-8').write(s)
P
cp $KS/GG-C2U-10-P5Q-IMAC.sh $K/
( cd $K && sha256sum $(ls | grep -v -x -e KIT.sha256 -e stare -e jurnale) > KIT.sha256 )
echo setup10-ok

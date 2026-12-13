#!/bin/bash
# setup6 · reface starea simulată C2N-B pentru GG-C2N-06-P5Q (Linux, rădăcină). Uz: bash setup6.sh [AWDL=0|1]
set -e
D=$(cd "$(dirname "$0")" && pwd); KS=$D/../kit-src
S=/tmp/sim6; rm -rf $S; mkdir -p $S/{bin,tmp,home/GG-C2N-06/kit,tree/{sys,pb,data,snaps}}
export SIM6=$S
cp $D/fake6.py $S/fake6.py; chmod +x $S/fake6.py
for t in diskutil mount_apfs umount bless plutil PlistBuddy stat cp chflags install; do ln -s $S/fake6.py $S/bin/$t; done

cat > $S/bin/codesign <<'C'
#!/bin/bash
f=${@: -1}
case " $* " in *" -dv "*) echo "Identifier=com.apple.$(basename "$f")" >&2; exit 0;; esac
[[ $1 == -v ]] && { tail -1 "$f" | grep -qx x && exit 1; exit 0; }
a=("${@:1:$#-1}"); printf '\nSIG %s' "${a[*]}" >> "$f"
C
chmod +x $S/bin/codesign
GROUP=00000000-0000-4000-8000-00000000000D
SUP=System/Library/Frameworks/CoreServices.framework/Versions/A/Frameworks/Metadata.framework/Versions/A/Support
T=$S/tree/sys; mkdir -p $T/usr/lib/hao/{aot,definitions,if} $T/System/Library/CoreServices $T/System/Library/PrivateFrameworks/CoreWiFi.framework/Versions/A $T/$SUP
for f in libhao.dylib libhao_identity.dylib; do echo "hao $f" > $T/usr/lib/hao/$f; done
echo 'ingress N' > $T/usr/lib/hao/libGGMetalABIIngress.dylib; echo 'K1n' > $T/usr/lib/hao/libGGKeplerFramebuffer.dylib
echo 'CoreWiFi Tahoe dad48f73' > $T/System/Library/PrivateFrameworks/CoreWiFi.framework/Versions/A/CoreWiFi
CSD=$SUP/corespotlightd; MCSD=$SUP/managedcorespotlightd
echo corespotlightd > $T/$CSD; echo managedcorespotlightd > $T/$MCSD
chmod 755 $T/usr/lib/hao/*.dylib $T/System/Library/PrivateFrameworks/CoreWiFi.framework/Versions/A/CoreWiFi $T/$CSD $T/$MCSD
SNAP=com.apple.bless.00000000-0000-4000-8000-00000000000E; cp -a $T $S/tree/snaps/$SNAP
mkdir -p $S/tree/pb/$GROUP/cryptex1/current; head -c 1000000 /dev/urandom > $S/tree/pb/$GROUP/cryptex1/current/os.dmg; cp $S/tree/pb/$GROUP/cryptex1/current/os.dmg $S/tree/pb/$GROUP/cryptex1/current/os.clone.dmg
mkdir -p $S/tree/pb/Cryptexes/OS
DT=$S/tree/data; mkdir -p $DT/Library/LaunchDaemons $DT/Library/GoldenGate "$DT/Library/Application Support" $DT/private/var/db/com.apple.xpc.launchd
python3 - $DT <<'P'
import plistlib,sys; d=sys.argv[1]
plistlib.dump({'Label':'org.goldengate.builde.firstboot-observer','ProgramArguments':['/bin/bash','/Library/GoldenGate/gg-firstboot-observer.sh']},open(d+'/Library/LaunchDaemons/org.goldengate.builde.firstboot-observer.plist','wb'))
plistlib.dump({'com.apple.ftp-proxy':True},open(d+'/private/var/db/com.apple.xpc.launchd/disabled.plist','wb'))
P
echo 'observer' > $DT/Library/GoldenGate/gg-firstboot-observer.sh
echo "{\"group\":\"$GROUP\",\"snaps\":[\"$SNAP\"],\"rootto\":\"$SNAP\"}" > $S/state.json
# kitul
K=$S/home/GG-C2N-06/kit
echo 'ingress N2' > $K/libGGMetalABIIngress.dylib; echo 'K1nb' > $K/libGGKeplerFramebuffer.dylib
IFS_=""; for e in 0ce597f8a4db3f90a7248147a168bd48 3825ddec72013b968fe9ab77c58742cf 49108603ba403392aba48e7815296603 54f671eeb22d3f02930c2cc027116e14 710e7a8a45ae3a1ead5fbaac223c3dee a56d71461c963bb99fe47fa8b6a66c69 e6ffda98360b399e801cfb42cba208d6 e87ba82e89d6375fa93b64bde904a68d swift.thunks; do
  echo "if $e" > $K/if-$e; IFS_+="$e $(sha256sum $K/if-$e | cut -d' ' -f1)"$'\n'; done
echo 'corewifi_compat' > $K/corewifi_compat.dylib; echo 'corespotlight_compat' > $K/corespotlight_compat.dylib
cat > $K/gg_macho <<'C'
#!/bin/bash
case $1 in
  uuid) head -1 "$2" | grep -q 'CoreWiFi Tahoe dad48f73' && echo dad48f731529e94c11291f3f7053e229 || echo 00000000000000000000000000000000;;
  setid) cp "$2" "$3" && printf '\nSETID %s' "$4" >> "$3";;
  addload) grep -q "ADDLOAD $4" "$2" && exit 1; cp "$2" "$3" && printf '\nADDLOAD %s' "$4" >> "$3";;
  *) exit 2;;
esac
C
chmod +x $K/gg_macho
cp $KS/../../../C2N/C/kit-src/GG-C2N-06-P5Q.sh $S/orig-script.sh 2>/dev/null || cp $KS/GG-C2N-06-P5Q.sh $S/orig-script.sh
printf '#!/bin/bash\necho awdl\n' > $K/gg-awdl-guard.sh; printf '<plist>awdl</plist>\n' > $K/com.goldengate.awdlguard.plist
head -c 1000000 /dev/urandom > $K/os.dmg; cp $S/tree/pb/$GROUP/cryptex1/current/os.dmg $S/os-c2nb.dmg
h(){ sha256sum "$1" | cut -d' ' -f1; }
python3 - "$KS/GG-C2N-06-P5Q.sh" "$K/GG-C2N-06-P5Q.sh" <<P
import sys,re
s=open(sys.argv[1],encoding='utf-8').read()
R={'ING=cfb7284d2501bfd4e50bb809a0f2a489c9480ec633b2e4918784b74c59cae16c':'ING=$(h $T/usr/lib/hao/libGGMetalABIIngress.dylib)',
 'K1N=73547f150aef8ac6a55bf9c4dc62317344889373e8b9f469c3f7589f64ee4460':'K1N=$(h $T/usr/lib/hao/libGGKeplerFramebuffer.dylib)',
 'LIBHAO=feac00cb365166d7df10378d19ddd826558553d983fd27012d330dba42b34ad2':'LIBHAO=$(h $T/usr/lib/hao/libhao.dylib)',
 'IDN=29ca19d69b239887f62c7eb480ad70e3924ec467cf229e5f9f5a9145578f40d6':'IDN=$(h $T/usr/lib/hao/libhao_identity.dylib)',
 'CW_N=9ba1cc660485d9470f41a61fb613564e5f4b005e815c819018c492501e1270bb':'CW_N=$(h $K/corewifi_compat.dylib)',
 'CSC_N=d95d380dcbcfc9c8c4ef5676433a216fbaf99ac71d3c4d6875b68e4ddff20bfa':'CSC_N=$(h $K/corespotlight_compat.dylib)',
 'AWS_SHA=ba51fb722a4a7d40f5e5df1c2710d7b5546bdb27cab161a75127f508291d89dd':'AWS_SHA=$(h $K/gg-awdl-guard.sh)',
 'AWP_SHA=64a6359759485a52f3b8e2d5527593191a9bab6b0ed95dbe9476a65c36d37ada':'AWP_SHA=$(h $K/com.goldengate.awdlguard.plist)'}
for k,v in R.items():
    assert k in s, k; s=s.replace(k,v)
i=s.index("IFSET='"); j=s.index("'",i+7); s=s[:i]+"IFSET='"+"""$(printf '%s' "$IFS_" | sed '/^$/d')"""+"'"+s[j+1:]
assert '@@' not in s
open(sys.argv[2],'w',encoding='utf-8').write(s)
P
cat > $K/GG-C2N-06.conf <<C
# simulare
ING2=$(h $K/libGGMetalABIIngress.dylib)
K1NB=$(h $K/libGGKeplerFramebuffer.dylib)
CXN=$(h $K/os.dmg)
CXS=1000000
CXB0=$(h $S/os-c2nb.dmg)
AWDL=${1:-1}
C
( cd $K && sha256sum $(ls | grep -v -x -e os.dmg -e KIT.sha256) > KIT.sha256 )
echo "setup6-ok (AWDL=${1:-1})"

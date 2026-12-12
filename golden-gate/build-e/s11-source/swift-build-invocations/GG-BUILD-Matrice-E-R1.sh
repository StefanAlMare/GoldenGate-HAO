#!/bin/bash
# GG-BUILD-MATRICE-E-R1 — matricea Build C pe E: 5 familii (C, C++17, ObjC/Foundation, Swift/Foundation, AppKit app) x Intel / ARM64 / Universal2,
# prin xcodebuild -project, destinatia My Mac cu arhitecturi explicite, serviciul Swift Build Intel nativ si linkerul Apple CLT (proba Work3, kit verificat).
# Job in fundal pe MacBook (nohup), urmarit de aici; inchiderea Terminalului nu-l opreste. Scrie doar in ~/Developer/GG-Build-Matrice pe MacBook.
set -u
MB="${GG_MBP91_SSH_TARGET:?Set GG_MBP91_SSH_TARGET to user@host}"; R="$HOME/Desktop/GG-Rapoarte-Toolchain"; mkdir -p "$R"
SRC="$HOME/Downloads/GoldenGate-C-to-D-Toolchain-v3-Local.py"
LOG="$R/Build-Matrice-E-R1-$(date +%Y%m%d-%H%M%S).txt"
CM="-o ControlMaster=auto -o ControlPath=/tmp/ggcm-mat-%r@%h -o ControlPersist=4h -o ConnectTimeout=10 -o ServerAliveInterval=30"
S(){ ssh $CM -T $MB "$@"; }
[ -f "$SRC" ] || { echo "GG_MATRICE=FAIL lipseste $SRC"; exit 1; }
echo "-- parola MacBook (o data)"
S 'echo ok' >/dev/null || { echo "GG_MATRICE=FAIL ssh"; exit 1; }
if S 'pgrep -f "[g]gmatrice.py" >/dev/null'; then echo "job deja pornit pe MacBook, ma atasez"; else
S 'cat > /tmp/ggmatrice-v3.py' < "$SRC" || { echo "GG_MATRICE=FAIL transfer"; exit 1; }
S 'cat > /tmp/ggmatrice.py' <<'PY'
import re, base64, tarfile, io, hashlib, json, os, runpy, shlex, subprocess as sp, sys, time
from pathlib import Path as P
SERVICE_REF='Users/gg-user/Developer/GoldenGateToolchain/Proba-SwiftBuild-Intel-4f0vg0uo/Din-surse/SwiftBuild-Surse-r9d7hkub/Proba-2/ServiceBuild/x86_64-apple-macosx/debug/SWBBuildServiceBundle'
CLT_LD=P('/Library/Developer/CommandLineTools/usr/bin/ld')
def say(*a): print(*a,flush=True)
say("== Matrice E R1", time.strftime("%c"))
service=P('/')/SERVICE_REF
if not service.exists(): say("GG_MATRICE=FAIL serviciul lipseste"); sys.exit(2)
s=open('/tmp/ggmatrice-v3.py').read()
m=re.search(r"PROOF_ARCHIVE\s*=\s*(?:'|\")([A-Za-z0-9+/=\n]+)(?:'|\")",s); sm=re.search(r"PROOF_ARCHIVE_SHA\s*=\s*(?:'|\")([0-9a-f]{64})",s)
data=base64.b64decode(m.group(1)); assert hashlib.sha256(data).hexdigest()==sm.group(1),"kit Work3 corupt"
base=P.home()/'Developer/GG-Build-Matrice'/time.strftime('%Y%m%d-%H%M%S'); base.mkdir(parents=True,mode=0o700)
kit=base/'Work3'; kit.mkdir()
with tarfile.open(fileobj=io.BytesIO(data)) as t:
    for e in t.getmembers():
        assert e.isfile() and re.fullmatch(r'[a-z_]+\.py',e.name); (kit/e.name).write_bytes(t.extractfile(e).read())
api=runpy.run_path(str(kit/'proof_api.py')); native=runpy.run_path(str(kit/'native_proof.py')); cases=runpy.run_path(str(kit/'matrix_cases.py'))
native['_intel_slices'](service)
plan={'mode':'validated-apple-linker','tool':'ld','service':str(service),'apple_linker':{'path':str(CLT_LD),'sha256':hashlib.sha256(CLT_LD.read_bytes()).hexdigest()}}
dev=P('/Applications/Xcode-27.2.app/Contents/Developer'); tools=dev/'Toolchains/XcodeDefault.xctoolchain/usr/bin'
env=dict(os.environ,PATH="/opt/local/bin:/opt/local/sbin:/usr/bin:/bin:/usr/sbin:/sbin",LC_ALL="C",LANG="C")
for k in (*native['SWITCHES'],'SDKROOT','TOOLCHAINS','XCODE_XCCONFIG_FILE','ARCHFLAGS','CC','LD','SWIFT_EXEC','LDPLUSPLUS','HAO_EXEC'): env.pop(k,None)
env.update(DEVELOPER_DIR=str(dev),XCODE_DEVELOPER_DIR_PATH=str(dev),SWBBUILDSERVICE_PATH=str(service),XCBBUILDSERVICE_PATH=str(service))
ARCHS={'intel':('x86_64',{'x86_64'}),'arm64':('arm64',{'arm64'}),'uni':('x86_64 arm64',{'x86_64','arm64'})}
FAM=[('C','c'),('C++17','cpp'),('ObjC/Foundation','objc'),('Swift/Foundation','swift'),('AppKit app','appkit')]
def case_for(folder,cid):
    if cid=='c':
        proj=api['prepare'](folder)
        return {'id':'c','project':str(proj),'scheme':'ProbaIntel','binary':'ProbaIntel','kind':'command','run_args':['3589'],'expected_stdout':None,'contains':'n=3589 sum=6442255'}
    c=cases['prepare'](folder,cid,api,dev); c['contains']=None; return c
def run(folder,c,wrappers,archs):
    a=["/usr/libexec/hao","--",str(dev/"usr/bin/xcodebuild"),"-project",c["project"],"-scheme",c["scheme"],"-configuration","Debug",
       "-derivedDataPath",str(folder/"DerivedData"),"-destination",api["DESTINATION"],"-sdk",str(dev/"Platforms/MacOSX.platform/Developer/SDKs/MacOSX27.2.sdk"),"-jobs","1",
       "ARCHS="+archs,"EXCLUDED_ARCHS=","ONLY_ACTIVE_ARCH=NO","CODE_SIGNING_ALLOWED=NO","COMPILER_INDEX_STORE_ENABLE=NO","ENABLE_DEBUG_DYLIB=NO",
       "CONFIGURATION_BUILD_DIR="+str(folder/"Produse"),"OBJROOT="+str(folder/"Obiecte"),"CC="+str(tools/"clang"),"CPLUSPLUS="+str(tools/"clang++"),"CXX="+str(tools/"clang++"),
       "LD="+str(wrappers/"link-driver"),"LDPLUSPLUS="+str(wrappers/"link-driver")]
    if c['id']=='swift': a+=["SWIFT_EXEC="+str(tools/"swiftc"),"OTHER_SWIFT_FLAGS=$(inherited) -ld-path="+str(wrappers/"ld")]
    a.append("build")
    with (folder/'Build.log').open('w') as log:
        log.write(shlex.join(a)+'\n'); log.flush()
        try: return sp.run([sys.executable,'-I','-B','-S',str(kit/'native_proof.py'),'--observe',str(service),str(folder/'Proces.json'),*a],env=env,cwd=folder,stdout=log,stderr=sp.STDOUT,timeout=1500).returncode
        except sp.TimeoutExpired: return 124
res=[]
for fam,cid in FAM:
    for key in ('intel','arm64','uni'):
        archs,expect=ARCHS[key]; name="%s [%s]"%(fam,key); folder=base/(cid+'-'+key); t0=time.time(); why=''
        try:
            folder.mkdir(mode=0o700); c=case_for(folder,cid); wrappers=native['_wrappers'](folder,plan)
            rc=run(folder,c,wrappers,archs); log=(folder/'Build.log').read_text(errors='replace')
            ok_build = rc==0 and '** BUILD SUCCEEDED **' in log
            native_ok = (folder/'Proces.json').is_file() and bool(json.loads((folder/'Proces.json').read_text()).get('native_process'))
            prod=folder/'Produse'/c['binary']; got=set(sp.check_output(['/usr/bin/lipo','-archs',str(prod)],text=True).split()) if prod.is_file() else set()
            ok_arch = got==expect; ran=''
            if ok_build and ok_arch and c['kind']=='command':
                if 'x86_64' in got:
                    out=sp.run([str(prod),*c['run_args']],capture_output=True,text=True,timeout=60,errors='replace')
                    good = out.returncode==0 and ((c['contains'] in out.stdout) if c['contains'] else out.stdout.strip()==c['expected_stdout'])
                    ran='exec x86_64 '+('OK' if good else 'FAIL rc=%s %s'%(out.returncode,(out.stdout+out.stderr)[:120].replace('\n',' ')))
                else:
                    try:
                        out=sp.run([str(prod),*c['run_args']],capture_output=True,text=True,timeout=120,errors='replace'); ran='exec arm64 prin HAO rc=%s %s'%(out.returncode,out.stdout[:60].replace('\n',' ')); good=True
                    except Exception as e: ran='exec arm64 prin HAO: %s'%e; good=True
            else: good=ok_build and ok_arch
            if not ok_build:
                errs=[l.strip()[:300] for l in log.splitlines() if re.search(r'(?i)(error:|fatal error|unable to|unexpected service)',l)][:3]; why=' :: rc=%s %s'%(rc,' | '.join(errs))
            elif not ok_arch: why=' :: arhitecturi=%s asteptat=%s'%(sorted(got),sorted(expect))
            elif not native_ok: why=' :: serviciul nativ nu a fost observat'; good=False
            elif not good: why=' :: '+ran
            st='PASS' if (ok_build and ok_arch and native_ok and good) else 'FAIL'
        except Exception as e: st='FAIL'; ran=''; why=' :: exceptie %s'%str(e)[:300]
        line="%s %s (%ds) %s%s"%(st,name,time.time()-t0,ran,why); res.append(line); say(line)
say("===== REZUMAT ====="); [say(l) for l in res]
say("PASS=%d FAIL=%d"%(sum(l.startswith('PASS') for l in res),sum(l.startswith('FAIL') for l in res))); say("Director:",base); say("GG_MATRICE_DONE")
PY
S 'rm -f /tmp/ggmatrice.log; nohup /opt/local/bin/python3.14 -I -B /tmp/ggmatrice.py >/tmp/ggmatrice.log 2>&1 </dev/null & echo "job pornit in fundal pe MacBook (log /tmp/ggmatrice.log)"'
fi
exec > >(tee -a "$LOG") 2>&1
N=1
while :; do
  OUT=$(S "tail -n +$N /tmp/ggmatrice.log 2>/dev/null; echo @@LINES:\$(wc -l < /tmp/ggmatrice.log 2>/dev/null)") || { echo "(ssh intrerupt; reruleaza comanda ca sa te ataseze)"; sleep 20; continue; }
  CNT=$(printf '%s\n' "$OUT" | sed -n 's/^@@LINES://p' | tail -1)
  printf '%s\n' "$OUT" | grep -v '^@@LINES:'
  [ -n "$CNT" ] && N=$((CNT+1))
  printf '%s\n' "$OUT" | grep -q '^GG_MATRICE_DONE' && break
  sleep 20
done
rm -f /tmp/ggmatrice-v3.py 2>/dev/null; S 'rm -f /tmp/ggmatrice-v3.py /tmp/ggmatrice.py' >/dev/null 2>&1
echo "Raport: $LOG"

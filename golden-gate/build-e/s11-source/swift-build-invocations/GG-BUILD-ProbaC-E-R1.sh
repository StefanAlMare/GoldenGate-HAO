#!/bin/bash
# GG-BUILD-PROBAC-E-R1 — reia pe E proba Build C (Work3): xcodebuild -project (ProbaIntel, C, Intel) prin serviciul Swift Build 6.4.2 nativ Intel
# si linkerul Apple CLT. Foloseste kitul Work3 din GoldenGate-C-to-D-Toolchain-v3-Local.py (SHA verificat). Scrie doar in ~/Developer/GG-Build-ProbaC pe MacBook.
set -u
MB="${GG_MBP91_SSH_TARGET:?Set GG_MBP91_SSH_TARGET to user@host}"; R="$HOME/Desktop/GG-Rapoarte-Toolchain"; mkdir -p "$R"
SRC="$HOME/Downloads/GoldenGate-C-to-D-Toolchain-v3-Local.py"
LOG="$R/Build-ProbaC-E-R1-$(date +%Y%m%d-%H%M%S).txt"; exec > >(tee -a "$LOG") 2>&1
[ -f "$SRC" ] || { echo "GG_PROBAC=FAIL lipseste $SRC"; exit 1; }
echo "-- parola MacBook (o data)"
SSH="ssh -o ConnectTimeout=10 -o ServerAliveInterval=30 -T $MB"
$SSH 'cat > /tmp/ggprobac-v3.py' < "$SRC" || { echo "GG_PROBAC=FAIL transfer"; exit 1; }
$SSH 'cat > /tmp/ggprobac.py; /opt/local/bin/python3.14 -I -B /tmp/ggprobac.py </dev/null; rc=$?; rm -f /tmp/ggprobac.py /tmp/ggprobac-v3.py; exit $rc' <<'PY'
import re, base64, tarfile, io, hashlib, json, os, runpy, shlex, subprocess as sp, sys, time
from pathlib import Path as P
SERVICE_REF='Users/gg-user/Developer/GoldenGateToolchain/Proba-SwiftBuild-Intel-4f0vg0uo/Din-surse/SwiftBuild-Surse-r9d7hkub/Proba-2/ServiceBuild/x86_64-apple-macosx/debug/SWBBuildServiceBundle'
CLT_LD=P('/Library/Developer/CommandLineTools/usr/bin/ld')
def say(*a): print(*a,flush=True)
say("== ProbaC E R1", time.strftime("%c"), os.uname().machine)
service=P('/')/SERVICE_REF
say("serviciu:", service, "EXISTA" if service.exists() else "LIPSA")
if not service.exists():
    d=P.home()/'Developer/GoldenGateToolchain'
    say("cautare alternative:")
    sp.run(['find',str(d),'-maxdepth','10','(','-name','SWBBuildService*','-o','-name','SWBBuildServiceBundle',')','-not','-path','*/Sources/*'],timeout=120)
    say("GG_PROBAC=FAIL serviciul Intel nativ lipseste pe E"); sys.exit(2)
s=open('/tmp/ggprobac-v3.py').read()
m=re.search(r"PROOF_ARCHIVE\s*=\s*(?:'|\")([A-Za-z0-9+/=\n]+)(?:'|\")",s)
sm=re.search(r"PROOF_ARCHIVE_SHA\s*=\s*(?:'|\")([0-9a-f]{64})",s)
data=base64.b64decode(m.group(1))
assert hashlib.sha256(data).hexdigest()==sm.group(1),"kit Work3 corupt"
root=P.home()/'Developer/GG-Build-ProbaC'/time.strftime('%Y%m%d-%H%M%S'); root.mkdir(parents=True,mode=0o700)
kit=root/'Work3'; kit.mkdir()
with tarfile.open(fileobj=io.BytesIO(data)) as t:
    for e in t.getmembers():
        assert e.isfile() and re.fullmatch(r'[a-z_]+\.py',e.name)
        (kit/e.name).write_bytes(t.extractfile(e).read())
api=runpy.run_path(str(kit/'proof_api.py')); native=runpy.run_path(str(kit/'native_proof.py'))
native['_intel_slices'](service)
ldsha=hashlib.sha256(CLT_LD.read_bytes()).hexdigest()
plan={'mode':'validated-apple-linker','tool':'ld','service':str(service),'apple_linker':{'path':str(CLT_LD),'sha256':ldsha}}
say("ld CLT:",ldsha[:16], "root:",root)
dev=P('/Applications/Xcode-27.2.app/Contents/Developer'); tools=dev/'Toolchains/XcodeDefault.xctoolchain/usr/bin'
project=api['prepare'](root); wrappers=native['_wrappers'](root,plan)
args=['/usr/libexec/hao','--',str(dev/'usr/bin/xcodebuild'),'-project',str(project),'-scheme','ProbaIntel','-configuration','Debug','-derivedDataPath',str(root/'DerivedData'),'-destination',api['DESTINATION'],'-sdk',str(dev/'Platforms/MacOSX.platform/Developer/SDKs/MacOSX27.2.sdk'),'-jobs','1','ARCHS=x86_64','EXCLUDED_ARCHS=','ONLY_ACTIVE_ARCH=NO','CODE_SIGNING_ALLOWED=NO','COMPILER_INDEX_STORE_ENABLE=NO','CC='+str(tools/'clang'),'LD='+str(wrappers/'link-driver'),'CONFIGURATION_BUILD_DIR='+str(root/'Produse'),'OBJROOT='+str(root/'Obiecte'),'build']
env=dict(os.environ,PATH="/opt/local/bin:/opt/local/sbin:/usr/bin:/bin:/usr/sbin:/sbin",LC_ALL="C",LANG="C")
for k in (*native['SWITCHES'],'SDKROOT','TOOLCHAINS','XCODE_XCCONFIG_FILE','ARCHFLAGS','CC','LD','HAO_EXEC'): env.pop(k,None)
env.update(DEVELOPER_DIR=str(dev),XCODE_DEVELOPER_DIR_PATH=str(dev),SWBBUILDSERVICE_PATH=str(service),XCBBUILDSERVICE_PATH=str(service))
say("pornesc xcodebuild -project (timeout 1250s)...")
t0=time.time()
with (root/'Build.log').open('w') as log:
    log.write(shlex.join(args)+'\n'); log.flush()
    try: cp=sp.run([sys.executable,'-I','-B','-S',str(kit/'native_proof.py'),'--observe',str(service),str(root/'Proces.json'),*args],env=env,cwd=root,stdout=log,stderr=sp.STDOUT,timeout=1250); rc=cp.returncode
    except sp.TimeoutExpired: rc=124
say("xcodebuild rc=%s in %ds"%(rc,time.time()-t0))
ev=json.loads((root/'Proces.json').read_text()) if (root/'Proces.json').is_file() else {}
say("proces serviciu nativ:", bool(ev.get('native_process')))
actions=native['_build_actions'](root); say("actiuni:",actions)
binary=root/'Produse/ProbaIntel'; ok=False
if rc==0 and binary.is_file():
    arch=sp.check_output(['/usr/bin/lipo','-archs',str(binary)],text=True).strip(); res=sp.check_output([str(binary),'3589'],text=True,timeout=30)
    say("lipo:",arch); say(res.strip()); ok='x86_64' in arch.split() and 'n=3589 sum=6442255' in res and all(actions.values()) and bool(ev.get('native_process'))
say("---- ultimele 40 linii Build.log ----")
lines=(root/'Build.log').read_text(errors='replace').splitlines()[-40:]
say("\n".join(l[:300] for l in lines))
say("GG_PROBAC=%s"%("PASS" if ok else "FAIL")); say("Director:",root)
sys.exit(0 if ok else 1)
PY
echo "Raport: $LOG"

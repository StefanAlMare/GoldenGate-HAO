#!/bin/bash
# GG-BUILD-GUI-CMDB-E-R1 — proba ⌘B din Xcode GUI pe E, reluata din gui_proof.py (Work3/Build C): Xcode pornit din Applications cu serviciul
# Swift Build nativ Intel (open --env SWBBUILDSERVICE_PATH/XCBBUILDSERVICE_PATH), proiect C ProbaIntel cu linkerul Apple CLT, nonce unic.
# Interactiv: Terminalul de pe iMac iti spune ce sa faci in Xcode pe MacBook. Scrie doar in ~/Developer/GG-Build-GUI pe MacBook.
# La inceput verifica si arhitecturile produselor SwiftPM din testul anterior (doar citire).
set -u
MB=gg-user@192.0.2.10; R="$HOME/Desktop/GG-Rapoarte-Toolchain"; mkdir -p "$R"
SRC="$HOME/Downloads/GoldenGate-C-to-D-Toolchain-v3-Local.py"
LOG="$R/Build-GUI-CmdB-E-R1-$(date +%Y%m%d-%H%M%S).txt"
CM="-o ControlMaster=auto -o ControlPath=/tmp/ggcm-gui-%r@%h -o ControlPersist=2h -o ConnectTimeout=10 -o ServerAliveInterval=30"
[ -f "$SRC" ] || { echo "GG_GUI=FAIL lipseste $SRC"; exit 1; }
echo "-- parola MacBook (o data)"
ssh $CM -T $MB 'echo ok' >/dev/null || { echo "GG_GUI=FAIL ssh"; exit 1; }
ssh $CM -T $MB 'cat > /tmp/gggui-v3.py' < "$SRC"
ssh $CM -T $MB 'cat > /tmp/gggui.py' <<'PY'
import re, base64, tarfile, io, hashlib, json, os, runpy, subprocess as sp, sys, time, secrets, struct, threading, glob
from pathlib import Path as P
SERVICE_REF='Users/gg-user/Developer/GoldenGateToolchain/Proba-SwiftBuild-Intel-4f0vg0uo/Din-surse/SwiftBuild-Surse-r9d7hkub/Proba-2/ServiceBuild/x86_64-apple-macosx/debug/SWBBuildServiceBundle'
CLT_LD=P('/Library/Developer/CommandLineTools/usr/bin/ld'); APP='/Applications/Xcode.app'
def say(*a): print(*a,flush=True)
say("== GUI Cmd-B E R1", time.strftime("%c"))
say("-- 0 produsele SwiftPM din Build-Test-R2 (doar citire)")
for b in sorted(glob.glob(str(P.home()/'Developer/GG-Build-SwiftPM/BT2-*/Pkg/.build/**/ggpkg'),recursive=True)):
    p=P(b)
    if p.is_file() and os.access(p,os.X_OK):
        a=sp.run(['/usr/bin/lipo','-archs',b],capture_output=True,text=True).stdout.strip(); o=sp.run([b],capture_output=True,text=True,timeout=60).stdout.strip()
        say("  %s -> %s | %s"%(b.split('/Pkg/')[1],a,o))
service=P('/')/SERVICE_REF
if not service.exists(): say("GG_GUI=FAIL serviciul lipseste"); sys.exit(2)
s=open('/tmp/gggui-v3.py').read()
m=re.search(r"PROOF_ARCHIVE\s*=\s*(?:'|\")([A-Za-z0-9+/=\n]+)(?:'|\")",s); sm=re.search(r"PROOF_ARCHIVE_SHA\s*=\s*(?:'|\")([0-9a-f]{64})",s)
data=base64.b64decode(m.group(1)); assert hashlib.sha256(data).hexdigest()==sm.group(1),"kit Work3 corupt"
base=P.home()/'Developer/GG-Build-GUI'/time.strftime('%Y%m%d-%H%M%S'); base.mkdir(parents=True,mode=0o700)
kit=base/'Work3'; kit.mkdir()
with tarfile.open(fileobj=io.BytesIO(data)) as t:
    for e in t.getmembers():
        assert e.isfile() and re.fullmatch(r'[a-z_]+\.py',e.name); (kit/e.name).write_bytes(t.extractfile(e).read())
api=runpy.run_path(str(kit/'proof_api.py')); native=runpy.run_path(str(kit/'native_proof.py'))
binary=native['_service'](service); native['_intel_slices'](binary)
plan={'mode':'validated-apple-linker','tool':'ld','service':str(service),'apple_linker':{'path':str(CLT_LD),'sha256':hashlib.sha256(CLT_LD.read_bytes()).hexdigest()}}
def xcode_running():
    out=sp.run(['/bin/ps','-U',str(os.getuid()),'-o','comm='],capture_output=True,text=True).stdout
    return any(P(l.strip()).name in ('GoldenGateStart','Xcode') for l in out.splitlines())
while xcode_running():
    input("Xcode e deschis pe MacBook. Salveaza si inchide-l cu ⌘Q, apoi apasa Return aici. ")
folder=base/'Proba'; folder.mkdir(mode=0o700)
proj=api['prepare'](folder); nonce=secrets.token_hex(8)
code=folder/'main.c'; txt=code.read_text(); assert txt.count("    return 0;")==1
code.write_text(txt.replace("    return 0;",'    puts("GUI-%s");\n    return 0;'%nonce))
wr=native['_wrappers'](folder,plan)
settings={"CONFIGURATION_BUILD_DIR":str(folder/"Produse"),"OBJROOT":str(folder/"Obiecte"),"COMPILER_INDEX_STORE_ENABLE":"NO","CC":str(native['TOOLS']/"clang"),"LD":str(wr/"link-driver")}
pbx=proj/'project.pbxproj'; t2=pbx.read_text(); anchor="PRODUCT_NAME = ProbaIntel;"; assert t2.count(anchor)==1
pbx.write_text(t2.replace(anchor,anchor+" "+" ".join(k+" = "+json.dumps(v)+";" for k,v in settings.items())))
env={k:v for k,v in os.environ.items() if k not in native['SWITCHES']}
sp.run(['/usr/bin/open','--env','SWBBUILDSERVICE_PATH='+str(service),'--env','XCBBUILDSERVICE_PATH='+str(service),APP],env=env,timeout=30,check=True)
sp.run(['/usr/bin/pbcopy'],input=str(proj),text=True)
say("\nXcode porneste pe MacBook (prima data poate dura cateva minute).")
say("Pe MacBook, in Xcode: ⌘O, apoi ⌘⇧G, lipeste cu ⌘V calea (e deja in clipboard-ul MacBook-ului), Return, Open:")
say("   "+str(proj))
input("Cand proiectul e deschis, cu schema ProbaIntel si destinatia My Mac, apasa Return AICI (inca fara ⌘B). ")
if (folder/'Produse/ProbaIntel').exists(): say("GG_GUI=FAIL produsul exista deja inainte de ⌘B"); sys.exit(1)
seen={}; stop=threading.Event()
def watch():
    while not stop.is_set():
        out=sp.run(['/bin/ps','-axo','pid=,comm='],capture_output=True,text=True).stdout
        for l in out.splitlines():
            if l.strip().endswith(str(binary)): seen.setdefault('service_pid',l.split()[0])
        stop.wait(0.3)
th=threading.Thread(target=watch,daemon=True); th.start()
ans=input("Acum apasa ⌘B in Xcode. La 'Build Succeeded' scrie DA aici; daca apare o eroare, copiaz-o aici: ").strip()
time.sleep(1); stop.set(); th.join(5)
prod=folder/'Produse/ProbaIntel'; ok=True; why=[]
if ans.upper()!='DA': ok=False; why.append('Xcode: '+ans[:300])
if not seen: ok=False; why.append('serviciul nativ Intel nu a fost observat in timpul ⌘B')
if prod.is_file():
    hdr=struct.unpack('<4I',prod.open('rb').read(16)); n=secrets.randbelow(9000)+100
    o=sp.run([str(prod),str(n)],capture_output=True,text=True,timeout=30).stdout
    good=hdr[1]==0x01000007 and ('GUI-'+nonce) in o and ('n=%d sum=%d'%(n,n*(n+1)//2)) in o
    say("produs: %s"%o.strip().replace('\n',' | '))
    if not good: ok=False; why.append('produsul nu confirma nonce-ul/calculul x86_64')
else: ok=False; why.append('lipseste produsul '+str(prod))
inv=(wr/'Invocari.log').read_text() if (wr/'Invocari.log').is_file() else ''
say("linker folosit:", 'apple-ld (CLT)' if 'apple-ld' in inv else 'NEOBSERVAT')
if 'apple-ld' not in inv: ok=False; why.append('linkerul CLT nu a fost observat')
say("serviciu nativ observat:", seen.get('service_pid','NU'))
(base/'Proba-GUI.json').write_text(json.dumps({'project':str(proj),'nonce':nonce,'answer':ans,'service':seen,'ok':ok,'why':why},indent=2,ensure_ascii=False))
say("GG_GUI=%s %s"%('PASS' if ok else 'FAIL','; '.join(why))); say("Director:",base)
PY
ssh $CM -t $MB '/opt/local/bin/python3.14 -I -B /tmp/gggui.py; rc=$?; rm -f /tmp/gggui.py /tmp/gggui-v3.py; exit $rc' 2>&1 | tee -a "$LOG"
echo "Raport: $LOG"

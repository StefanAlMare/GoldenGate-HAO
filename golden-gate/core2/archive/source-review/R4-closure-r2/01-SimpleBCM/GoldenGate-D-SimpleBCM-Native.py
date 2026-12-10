#!/opt/local/bin/python3
"""Golden Gate D: construct a local SimpleBCM native-ABI candidate.
READ-ONLY on Verbatim, no EFI or system writes, no kext loading.
Run as the ordinary iMac user. sudo is used only to read the verified APFS snapshot.
"""
import argparse
import ast
import gzip
import hashlib
import json
import os
from pathlib import Path
import platform
import plistlib
import pprint
import re
import runpy
import shutil
import stat
import subprocess
import sys
import tempfile
import traceback
import zipfile

WORK=Path("/Users/OWNER/Documents/Codex/2026-11-27/vad-c-nu-reu-e-ti/work")
BASE="1EE06AEB-88A8-4D1D-BCD4-7775A31AD448"
GROUP="78030DEB-47F2-404B-821D-FF5F538757E3"
BOOTKC="System/Library/KernelCollections/BootKernelExtensions.kc"
VERSION="System/Library/CoreServices/SystemVersion.plist"
FB="usr/lib/libmetal-framebuffer.dylib"
PINS={
    BOOTKC:"cb1086d5ff4f908d81fc6637f63af6f094a34da76fa14d4c145717edb75ec42f",
    FB:"50d01dadc4be156fc109619c913acb5031f0d39a5e42cb4b90a488e0ddf34c7b",
    "System/Library/Extensions/IOSkywalkFamily.kext/Contents/MacOS/IOSkywalkFamily":
        "573f65f351e2a99743b6a2f1f3e746376c7f866d0a732b2ce5365c4494ca1dd9",
    "System/Library/Extensions/IO80211Family.kext/Contents/MacOS/IO80211Family":
        "fe986b213f0068652756001c890f1274f80b806a21876b5d29a8264dcc13eda9",
}
SNAPSHOT_SHA="a728a2f53f2a163b145871b1ffcfbbd5104205adcfea614f3da040cb969b1a6b"
UPSTREAM="fcec84c2afb00d28ff85d33e241afd826dfb5ae0"
SKY="com.apple.iokit.IOSkywalkFamily"
WLAN="com.apple.iokit.IO80211Family"
SKY_UUID="A6EDB8DB-175B-3A49-8919-5769FCDB6BED"
WLAN_UUID="4C2B4969-2B92-3646-9512-C1769BE0F9A4"

def require(condition,message):
    if not condition:
        raise RuntimeError(message)

def sha(path):
    with Path(path).open("rb") as f:
        return hashlib.file_digest(f,"sha256").hexdigest()

def log(*a):
    print(*a,flush=True)

def capture(root):
    require(os.geteuid()==0,"Captura necesita autorizare sudo.")
    root=Path(root)
    require(root.parent==WORK and root.name.startswith("simplebcm-native-") and
            root.resolve()==root and root.is_dir(),"Director de lucru nevalid.")
    uid=int(os.environ["SUDO_UID"])
    gid=int(os.environ["SUDO_GID"])
    st=root.stat()
    require(uid!=0 and st.st_uid==uid and stat.S_IMODE(st.st_mode)==0o700,
            "Director de lucru nevalid sau cu proprietar diferit.")
    helper=WORK/"desktop2-209/reader/snapshot.py"
    require(sha(helper)==SNAPSHOT_SHA,"Helper snapshot diferit de Work5.")
    t=runpy.run_path(str(helper))
    require(t["GROUP"]==GROUP,"Grup APFS diferit.")
    ids=t["discover"]()
    with t["views"](readonly=True,expected=ids) as mounts:
        catalog,active=t["cat_snapshot"](mounts["System"],ids["System"])
        require(active==BASE,"Snapshot selectat diferit: "+active)
        with t["snapshot_view"](mounts["System"],catalog[active]) as snapshot:
            require(plistlib.loads((snapshot/VERSION).read_bytes())["ProductBuildVersion"]=="26B131",
                    "Build diferit.")
            for rel, expected in PINS.items():
                require(sha(snapshot/rel)==expected,"Amprenta diferita: "+rel)
            # Copy just the exact collection and the version metadata. No mounting RW.
            reference=root/"reference"/"GoldenGate"
            for rel in (BOOTKC,VERSION):
                dst=reference/rel
                require(not dst.exists(),"Fisier local deja existent: "+str(dst))
                require(dst.parent.is_dir() and dst.parent.resolve()==dst.parent,
                        "Director de referinta nevalid.")
                with (snapshot/rel).open("rb") as src, dst.open("xb") as out:
                    shutil.copyfileobj(src,out,4*1024*1024)
                    out.flush()
                    os.fsync(out.fileno())
                    os.fchown(out.fileno(),uid,gid)
                    os.fchmod(out.fileno(),0o600)
                require(sha(dst)==sha(snapshot/rel),"Copie incompleta: "+rel)
    log("GG_BOOTKC_COPIED",BASE,PINS[BOOTKC])

def run(args,root,logfile,env=None):
    args=[str(a) for a in args]
    log("\n>", " ".join(args))
    with logfile.open("a") as f:
        f.write("\n> "+" ".join(args)+"\n")
        f.flush()
        with subprocess.Popen(args,cwd=root,env=env,stdout=subprocess.PIPE,
                              stderr=subprocess.STDOUT,text=True,
                              encoding="utf-8",errors="replace",bufsize=1) as proc:
            try:
                for line in proc.stdout:
                    f.write(line)
                    f.flush()
                    print(line,end="",flush=True)
                rc=proc.wait()
            except KeyboardInterrupt:
                proc.terminate()
                proc.wait()
                raise
            require(rc==0,f"Comanda a esuat (exit={rc}): {args[0]} {args[1:]}")

def rewrite_profile(repo,reference,root):
    sys.path.insert(0,str(repo/"Tools"))
    from kernel_collection import KernelCollection
    from native_abi import Mach,class_size,table
    import system_profiles
    kc=reference/BOOTKC
    info=plistlib.loads((reference/VERSION).read_bytes())
    collection=KernelCollection(kc)
    try:
        kernel_version=collection.version()
        require(kernel_version.split(".")[0]=="27",
                "Darwin real din BootKC nu este 27: "+kernel_version)
        kernel_uuid=collection.kernel.uuid
    finally:
        collection.close()
    sky=Mach(kc,SKY)
    wifi=Mach(kc,WLAN)
    kernel=Mach(kc,"com.apple.kernel")
    try:
        require(sky.uuid==SKY_UUID and wifi.uuid==WLAN_UUID,
                "UUID din BootKC nu coincide cu modulele incarcate in captura.")
        old=dict(system_profiles.SYSTEMS["GoldenGate"])
        profile=dict(old,version=info["ProductVersion"],
                     build=info["ProductBuildVersion"],skywalk=sky.uuid,wireless=wifi.uuid,
                     ethernetSize=class_size(sky,"IOSkywalkEthernetInterface"),
                     poolSize=class_size(sky,"IOSkywalkPacketBufferPool"),
                     ethernetSlots=len(table(sky,"IOSkywalkEthernetInterface",kernel)))
    finally:
        sky.close()
        wifi.close()
        kernel.close()
    # Modify only the named reference profile, in the isolated checkout.
    # Preserve all runtime validation and the other three supported systems.
    src=repo/"Tools/system_profiles.py"
    text=src.read_text()
    node=next(n for n in ast.parse(text).body if isinstance(n,ast.Assign)
              and any(isinstance(target,ast.Name) and target.id=="SYSTEMS" for target in n.targets))
    require(isinstance(node.value,ast.Dict),"Forma SYSTEMS a fost schimbata.")
    values=ast.literal_eval(node.value)
    require(values["GoldenGate"]==old and set(values)=={"Sonoma","Sequoia","Tahoe","GoldenGate"},
            "Profil upstream diferit.")
    values["GoldenGate"]=profile
    lines=text.splitlines(keepends=True)
    offsets=[0]
    for line in lines:
        offsets.append(offsets[-1]+len(line))
    v=node.value
    start=offsets[v.lineno-1]+v.col_offset
    end=offsets[v.end_lineno-1]+v.end_col_offset
    src.write_text(text[:start]+pprint.pformat(values,width=100,sort_dicts=False)+text[end:])
    result={"upstream":UPSTREAM,"snapshot":BASE,"bootkc_sha256":PINS[BOOTKC],
            "kernel_version":kernel_version,"kernel_uuid":kernel_uuid,
            "upstream_golden":old,"measured_d":profile}
    (root/"Profile-D.json").write_text(json.dumps(result,indent=2)+"\n")
    log("Profil upstream:",old)
    log("Profil masurat pe D:",profile)
    return result

def check_eapol(repo,reference,root,kdk):
    """Check the independent GoldenGate kernel-specific EAPOL guard.
    Never weaken guards. Regenerate only with matching KDK if available."""
    from kernel_collection import KernelCollection, KernelImage
    import prepare_goldengate
    archive=repo/"Resources/GoldenGate/EAPOLKernelABI.hpp.gz"
    def inspect():
        header=gzip.decompress(archive.read_bytes()).decode()
        def scalar(name):
            m=re.search(r"\b"+name+r"\s*=\s*(-?(?:0x[0-9A-Fa-f]+|\d+))\s*;",header)
            require(m is not None,"Constanta EAPOL lipseste: "+name)
            return int(m.group(1),0)
        def array(name):
            m=re.search(r"\b"+name+r"\s*\[\s*\]\s*=\s*\{([^}]+)\}",header,re.S)
            require(m is not None,"Vector EAPOL lipseste: "+name)
            return bytes(int(x.strip(),0) for x in m.group(1).split(",") if x.strip())
        c=KernelCollection(reference/BOOTKC)
        try:
            image=c.kernel
            entry=image.symbols["_vfs_mount_at_path"]
            init=image.symbols["_bsdinit_task"]
            return {
                "mountEntry": image.read(entry,len(array("mountEntryBytes")))==array("mountEntryBytes"),
                "kernelMount": image.read(entry+scalar("kernelMountDelta"),
                                          len(array("kernelMountBytes")))==array("kernelMountBytes"),
                "initCall":image.read(init+scalar("initCallOffset")-3,
                                      len(array("initCallBytes")))==array("initCallBytes"),
            },image.uuid
        finally:
            c.close()
    checks,uuid=inspect()
    log("Verificari EAPOL upstream:",checks)
    data={"before":checks,"kernel_uuid":uuid}
    if not all(checks.values()):
        paths=[Path(kdk)] if kdk else sorted(Path("/Library/Developer/KDKs").glob("*.kdk"))
        matching=[]
        for p in paths:
            d=p/"System/Library/Kernels"
            kernel=d/"kernel"
            dwarf=d/"kernel.dSYM/Contents/Resources/DWARF/kernel"
            if not kernel.is_file() or not dwarf.is_file():
                continue
            try:
                if KernelImage(kernel.read_bytes()).uuid==uuid:
                    matching.append(d)
            except (ValueError,OSError):
                pass
        data["matching_kdk"]=[str(p) for p in matching]
        if len(matching)==1:
            stage=root/"EAPOL-regenerated"
            stage.mkdir()
            # Uses upstream's own call-site and instruction-boundary checks.
            prepare_goldengate.prepare_mount_abi(reference,matching[0],stage)
            archive.write_bytes(gzip.compress((stage/"EAPOLKernelABI.hpp").read_bytes(),
                                               compresslevel=9,mtime=0))
            checks,_=inspect()
            data["after"]=checks
    data["passed"]=all(checks.values())
    (root/"EAPOL-Guard.json").write_text(json.dumps(data,indent=2)+"\n")
    log("EAPOL guard:",data["passed"])
    return data["passed"]

def collect(root,status,error=None):
    info={"status":status,"error":error,"work":str(root),"snapshot":BASE,
          "upstream":UPSTREAM,"system_or_efi_modified":False}
    (root/"Result.json").write_text(json.dumps(info,indent=2)+"\n")
    out=Path.home()/"Desktop"/(root.name+"-Rezultat.zip")
    with zipfile.ZipFile(out,"x",zipfile.ZIP_DEFLATED) as z:
        for name in ("Result.json","Profile-D.json","EAPOL-Guard.json","Build.log"):
            p=root/name
            if p.is_file():
                z.write(p,name)
        repo=root/"SimpleBCM"
        for pattern in ("build/**/Validation*.json","build/**/manifest.json","build/Analysis-*.json"):
            for p in repo.glob(pattern):
                if p.is_file() and p.stat().st_size<5*1024*1024:
                    z.write(p,str(p.relative_to(repo)))
    log("GG_RESULT_ARCHIVE:",out)
    log("Director de lucru:",root)

def main():
    ap=argparse.ArgumentParser()
    ap.add_argument("--capture",type=Path,help=argparse.SUPPRESS)
    ap.add_argument("--kdk",type=Path,help="KDK Golden optional, numai daca este verificat prin UUID")
    args=ap.parse_args()
    if args.capture is not None:
        capture(args.capture)
        return 0
    require(os.geteuid()!=0,"Ruleaza ca alex, fara sudo; captura cere singura parola.")
    require(platform.system()=="Darwin" and platform.machine()=="x86_64",
            "Necesita iMac Intel.")
    require(WORK.is_dir(),"Director Work5 lipsa.")
    root=Path(tempfile.mkdtemp(prefix="simplebcm-native-",dir=WORK))
    log("Director candidat:",root)
    reference=root/"reference"/"GoldenGate"
    for rel in (BOOTKC,VERSION):
        (reference/rel).parent.mkdir(parents=True,exist_ok=True)
    logfile=root/"Build.log"
    status="STOP"
    error=None
    try:
        run(["/usr/bin/sudo",sys.executable,"-B",str(Path(__file__).resolve()),
             "--capture",str(root)],root,logfile)
        run(["/usr/bin/xcodebuild","-version"],root,logfile)
        repo=root/"SimpleBCM"
        repo.mkdir()
        run(["/usr/bin/git","init","-q"],repo,logfile)
        run(["/usr/bin/git","remote","add","origin","https://github.com/laobamac/SimpleBCM.git"],repo,logfile)
        run(["/usr/bin/git","fetch","--depth=1","origin",UPSTREAM],repo,logfile)
        run(["/usr/bin/git","checkout","--detach",UPSTREAM],repo,logfile)
        require(subprocess.check_output(["/usr/bin/git","rev-parse","HEAD"],cwd=repo,text=True).strip()==UPSTREAM,
                "Revizie sursa diferita.")
        env=dict(os.environ, SIMPLEBCM_NATIVE_SOURCE="snapshot",
                 SIMPLEBCM_NATIVE_REFRESH="GoldenGate", SIMPLEBCM_REFERENCE_ROOT=str(root/"reference"))
        env.pop("PYTHONPATH",None)
        run([sys.executable,"-B","Tools/bootstrap.py"],repo,logfile,env)
        rewrite_profile(repo,reference,root)
        run([sys.executable,"-B","Tools/native_abi.py","verify","--system","GoldenGate"],
            repo,logfile,env)
        require(check_eapol(repo,reference,root,args.kdk),
                "Profil Skywalk verificat; EAPOL necesita KDK Golden cu UUID identic. Nu instalam.")
        run([sys.executable,"-B","Tools/build.py","build","--configuration","Debug"],
            repo,logfile,env)
        product=repo/"build/DerivedData/Build/Products/Debug/SimpleBCM.kext"
        binary=product/"Contents/MacOS/SimpleBCM"
        require(binary.is_file(),"Kextul construit nu apare la calea upstream.")
        meta=plistlib.loads((product/"Contents/Info.plist").read_bytes())
        require(meta["CFBundleIdentifier"]=="cn.laobamac.SimpleBCM","Identificator kext nevalid.")
        log("GG_SIMPLEBCM_CANDIDATE",meta.get("CFBundleVersion"),sha(binary),product)
        status="CANDIDATE_BUILT_NOT_INSTALLED"
    except (Exception,KeyboardInterrupt) as exc:
        error=str(exc)
        log("STOP:",error)
        with logfile.open("a") as f:
            traceback.print_exc(file=f)
    finally:
        collect(root,status,error)
    return 0 if status=="CANDIDATE_BUILT_NOT_INSTALLED" else 1

if __name__=="__main__":
    sys.exit(main())

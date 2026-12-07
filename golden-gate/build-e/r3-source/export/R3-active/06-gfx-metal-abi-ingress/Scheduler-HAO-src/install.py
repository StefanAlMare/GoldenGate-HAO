#!/usr/bin/env python3
"""Offline, single-file Golden Gate Build E trial. Run on the iMac."""
import argparse
import contextlib
import fcntl
import hashlib
import json
import os
import plistlib
import re
import stat
import struct
import subprocess
import sys
import tempfile
from pathlib import Path

DISK = "/usr/sbin/diskutil"
BLESS = "/usr/sbin/bless"
NAME = "libGGMetalABIIngress.dylib"
REL = "usr/lib/hao/" + NAME
PRIOR_BASE = "97fe0a540ffe7b5dc5f7b0d41377d287cbf98ff72ff00405bf8be5a21d0a4ef7"
BASE = "0162cba7f5e024bfba5c72bcf24d4580cc6518bcca512d7cd58449408bc58a31"
# Filled in by the packager after the signed candidate and its tests are verified.
CANDIDATE_SHA256 = "85bc6972b95d08e7ec707ccb8a44fbde4080e3a4fe5622855c97a7e4856489ec"
PRIOR_DIR = Path("/private/var/db/GoldenGate-BuildE-Cache-Trial")
HOST_DIR = Path("/private/var/db/GoldenGate-BuildE-Scheduler-Trial")
IDS = {"System":"588E99C8-0000-0000-0000-000000000000","Data":"6EE3990C-0000-0000-0000-000000000000","Preboot":"4520424B-0000-0000-0000-000000000000"}
CONTAINER = "A70D587D-0000-0000-0000-000000000000"
STORE = "057911CE-0000-0000-0000-000000000000"
META = "private/var/folders/zz/fixture-account/C/WindowServer/com.apple.WindowServer/com.apple.metal"  # self-test only
PINS = {'usr/lib/hao/libhao.dylib': '4a05c081f726630693ba7da9615043d2bf8f9d7c59d0de6ab97292c07cd6d620',
 'usr/lib/dss_shim.dylib': '95be6e60f42873f4e666d6c75dbc1db02524efd17d6c6462ea0ec2f18f46c80d',
 'usr/lib/dyld': '2fc4e0d5fe06b1b3cdbdf9337bc1fe3588f3367a2d22d97bfc99655b587b9d04',
 'System/Library/PrivateFrameworks/SkyLight.framework/Versions/A/Resources/WindowServer': '2914fa4b03a5d35bf2790a4f479cbe07f8eaf9786796ff5ea2026ed9d9e1b932',
 'System/Library/PrivateFrameworks/MTLCompiler.framework/Versions/3802/Libraries/libMTL3802DriverCompat.dylib': '7414df0982cc32d0dd8451524f0363a624f803ec71cfd884807f0409665c199a',
 'System/Library/Extensions/AppleIntelHD4000GraphicsMTLDriver.bundle/Contents/MacOS/AppleIntelHD4000GraphicsMTLDriver': 'da6b05f5ae9737524a5a91de90996b07cc6aad747489593fa17b04916c7ebda0',
 'System/Library/Extensions/GeForceMTLDriver.bundle/Contents/MacOS/GeForceMTLDriver': 'ef7b365bd3e65e502b93b8bb87679bff38f60c46fd66f45c95c230b46008204d',
 'System/Library/Extensions/GeForceAIRPlugin.bundle/Contents/MacOS/GeForceAIRPlugin': 'bcb45dc429a7632a0496b4d9f6f2d8df20f170ff1481a0a67979a9ad266d123e',
 'System/Library/Extensions/GeForceAIRPlugin.bundle/Contents/MacOS/GeForceAIRPlugin_real.dylib': '062ce12e7f293136882eb98a50e450057d5d138d7d72410f0c568f793382cb62',
 'System/Library/Extensions/AppleIntelHD4000GraphicsMTLDriver.bundle/Contents/MacOS/libMTLIntelCompilerPlugin.dylib': '5ae39a90c6643246228d3b7861a104aae50d398ebc0b059f8df641d1bc5541c7',
 'System/Library/Extensions/AppleIntelHD4000GraphicsMTLDriver.bundle/Contents/MacOS/libMTLIntelCompilerPlugin_real.dylib': '13e00efbe675c53685df86b87cecf52a9fa7cf665864f65c8cb668533f815ead',
 'System/Library/Frameworks/Metal.framework/Versions/A/XPCServices/MTLCompilerService.xpc/Contents/MacOS/libMTLRestore.dylib': 'b83b0bef4cdf36829aef44335de977975e4e95e36705473f0080dd4c8d92fa31',
 'usr/lib/hao/libhao_identity.dylib': '5593779312bcb38cfd44b66959d351f03265269eee9d755c671023c1c505b92b'}
E0_META = {'System/Library/Extensions/AppleIntelHD4000GraphicsMTLDriver.bundle/Contents/MacOS/AppleIntelHD4000GraphicsMTLDriver': {'uid': 0,
                                                                                                                         'gid': 0,
                                                                                                                         'mode': 493,
                                                                                                                         'flags': 0,
                                                                                                                         'nlink': 1,
                                                                                                                         'size': 1361968},
 'System/Library/Extensions/AppleIntelHD4000GraphicsMTLDriver.bundle/Contents/MacOS/libMTLIntelCompilerPlugin.dylib': {'uid': 0,
                                                                                                                       'gid': 0,
                                                                                                                       'mode': 493,
                                                                                                                       'flags': 0,
                                                                                                                       'nlink': 1,
                                                                                                                       'size': 55760},
 'System/Library/Extensions/AppleIntelHD4000GraphicsMTLDriver.bundle/Contents/MacOS/libMTLIntelCompilerPlugin_real.dylib': {'uid': 0,
                                                                                                                            'gid': 0,
                                                                                                                            'mode': 493,
                                                                                                                            'flags': 0,
                                                                                                                            'nlink': 1,
                                                                                                                            'size': 419872},
 'System/Library/Extensions/GeForceAIRPlugin.bundle/Contents/MacOS/GeForceAIRPlugin': {'uid': 0,
                                                                                       'gid': 0,
                                                                                       'mode': 493,
                                                                                       'flags': 0,
                                                                                       'nlink': 1,
                                                                                       'size': 41744},
 'System/Library/Extensions/GeForceAIRPlugin.bundle/Contents/MacOS/GeForceAIRPlugin_real.dylib': {'uid': 0,
                                                                                                  'gid': 0,
                                                                                                  'mode': 493,
                                                                                                  'flags': 0,
                                                                                                  'nlink': 1,
                                                                                                  'size': 5459792},
 'System/Library/Extensions/GeForceMTLDriver.bundle/Contents/MacOS/GeForceMTLDriver': {'uid': 0,
                                                                                       'gid': 0,
                                                                                       'mode': 493,
                                                                                       'flags': 0,
                                                                                       'nlink': 1,
                                                                                       'size': 2280272},
 'System/Library/Frameworks/Metal.framework/Versions/A/XPCServices/MTLCompilerService.xpc/Contents/MacOS/libMTLRestore.dylib': {'uid': 0,
                                                                                                                                'gid': 0,
                                                                                                                                'mode': 493,
                                                                                                                                'flags': 524288,
                                                                                                                                'nlink': 1,
                                                                                                                                'size': 32224},
 'System/Library/PrivateFrameworks/MTLCompiler.framework/Versions/3802/Libraries/libMTL3802DriverCompat.dylib': {'uid': 0,
                                                                                                                 'gid': 0,
                                                                                                                 'mode': 493,
                                                                                                                 'flags': 524288,
                                                                                                                 'nlink': 1,
                                                                                                                 'size': 37920}}
PINS['System/Library/Frameworks/Metal.framework/Versions/A/XPCServices/MTLCompilerService.xpc/Contents/MacOS/MTLCompilerService'] = '36d23920d5d70b2c10644eb985655d86539f3fb3571568bb5421da17b128ab70'
E0_META['System/Library/Frameworks/Metal.framework/Versions/A/XPCServices/MTLCompilerService.xpc/Contents/MacOS/MTLCompilerService'] = {'uid': 0, 'gid': 0, 'mode': 493, 'flags': 524288, 'nlink': 1, 'size': 91200}
PAIR = {"os.dmg":14772338688,"os.clone.dmg":14772338688,"app.dmg":316669952}

ABSENT = [
  "usr/lib/hao/libHAOGPUCache.dylib", "usr/lib/hao/libGGMetalABI.dylib",
  "System/Library/PrivateFrameworks/MTLCompiler.framework/Versions/3802/Libraries/libHAOGPUCache.dylib",
  "usr/lib/hao/libGGAIRRoute.dylib", "usr/lib/hao/libHAOCompilerProxy.dylib",
  "usr/lib/hao/libHAOCompilerDispatch.dylib", "usr/lib/hao/libHAOAirBridge.dylib",
  "System/Library/PrivateFrameworks/HAOMetalCompat.framework",
  "System/Library/PrivateFrameworks/MTLCompiler.framework/Versions/3802/Libraries/libhaoMetalCompilerCompat.dylib",
]
BUNDLES = ["Library/GPUBundles/GoldenGate-HAO-AIR.bundle","Library/GPUBundles/GoldenGate-HAO-R13.bundle"]


VERIFIED_PAIR = {
    "os.dmg":[28844,14772338688,1796328058929810559,1796328422861131288],
    "os.clone.dmg":[28845,14772338688,1796328058929810559,1796328422863875304],
    "app.dmg":[190,316669952,1796230067091673826,1796230067654569705],
}
PAIR_HASH = {
    "os.dmg":"f6812d1ad16a4a63049612b2c26477094423f49323caa391f1fbff427bb53e81",
    "os.clone.dmg":"f6812d1ad16a4a63049612b2c26477094423f49323caa391f1fbff427bb53e81",
    "app.dmg":"c5a2fca9256f8104fc770fddbdf9c317c179936c1d1474e45a5f08e6b3660f22",
}

def pair_stamp(st):
    return [st.st_ino,st.st_size,st.st_mtime_ns,st.st_ctime_ns]

def stream_hash(p,stamp):
    with os.fdopen(os.open(p,os.O_NOFOLLOW|os.O_RDONLY),"rb") as f:
        need(pair_stamp(os.fstat(f.fileno()))==stamp,"Cryptex changed before hash")
        h=hashlib.sha256()
        while block:=f.read(8<<20): h.update(block)
        need(pair_stamp(os.fstat(f.fileno()))==stamp==pair_stamp(p.lstat()),"Cryptex changed during hash")
        return h.hexdigest()

def need(v, msg):
    if not v: raise RuntimeError(msg)

def digest(b): return hashlib.sha256(b).hexdigest()

def cmd(*args,timeout=240):
    p=subprocess.run([str(s) for s in args], capture_output=True, timeout=timeout, env={"PATH":"/usr/bin:/bin:/usr/sbin:/sbin","LC_ALL":"C"}, cwd="/")
    if p.returncode: raise RuntimeError(" ".join(map(str,args))+"\n"+p.stderr.decode(errors="replace").strip())
    return p.stdout

def plist(*args): return plistlib.loads(cmd(*args))

def tree(root,rel):
    path=root
    for part in Path(rel).parts:
        need(part not in ("..","/"), "Invalid relative path")
        path=path/part
        need(not path.is_symlink(),"Unexpected symlink: "+str(path))
    return path

def regular(p,limit=8<<20):
    fd=os.open(p,os.O_RDONLY|os.O_NOFOLLOW)
    with os.fdopen(fd,"rb") as f:
        st=os.fstat(f.fileno())
        need(stat.S_ISREG(st.st_mode) and 0<st.st_size<=limit,"Unexpected file type/size: "+str(p))
        data=f.read(limit+1)
        need(len(data)==st.st_size,"File changed: "+str(p))
        return data

def syncdir(d):
    fd=os.open(d,os.O_RDONLY)
    try: os.fsync(fd)
    finally: os.close(fd)

def save(p,data):
    fd,tmp=tempfile.mkstemp(prefix=".trial-",dir=p.parent)
    try:
        with os.fdopen(fd,"wb") as f:
            f.write(data); f.flush(); os.fsync(f.fileno())
        os.replace(tmp,p); syncdir(p.parent)
    finally:
        if os.path.exists(tmp): os.unlink(tmp)

def metadata(p):
    s=p.lstat()
    need(stat.S_ISREG(s.st_mode) and s.st_nlink==1 and s.st_uid==0 and s.st_gid==0 and stat.S_IMODE(s.st_mode)==0o755, "Unexpected mode/owner or linked ingress: "+str(p))
    need(s.st_flags==0 and not cmd("/usr/bin/xattr","-s",p).strip(), "Unexpected flags or xattrs on ingress")
    need(not re.search(rb"^\s*\d+: ",cmd("/bin/ls","-lde",p),re.M),"Unexpected ACL on ingress")
    cmd("/usr/bin/codesign","--verify","--strict",p)

def replace_file(dst,data,old_hash,target_hash,times=None):
    current=regular(dst)
    need(digest(current)==old_hash and digest(data)==target_hash, "Changed ingress or replacement")
    metadata(dst)
    if current==data: return
    s=dst.stat()
    fd,temp=tempfile.mkstemp(prefix=".gg-ingress-",dir=dst.parent); tmp=Path(temp)
    try:
        with os.fdopen(fd,"wb") as f:
            f.write(data);f.flush();os.fchown(f.fileno(),s.st_uid,s.st_gid);os.fchmod(f.fileno(),stat.S_IMODE(s.st_mode));os.fsync(f.fileno())
        if times is not None: os.utime(tmp,ns=tuple(times))
        metadata(tmp);need(digest(regular(tmp))==target_hash,"Staged ingress mismatch")
        t=dst.lstat();need((t.st_dev,t.st_ino,t.st_size,t.st_ctime_ns,t.st_nlink)==(s.st_dev,s.st_ino,s.st_size,s.st_ctime_ns,1),"Concurrent change to ingress")
        os.replace(tmp,dst);syncdir(dst.parent)
        metadata(dst);need(digest(regular(dst))==target_hash,"Installed ingress mismatch")
    finally:
        if tmp.exists(): tmp.unlink()

def vol_uuid(v):return str(v.get("APFSVolumeUUID",v.get("VolumeUUID",""))).upper()

def identify():
    ap=plist(DISK,"apfs","list","-plist")["Containers"]
    rows=[c for c in ap if c.get("APFSContainerUUID","").upper()==CONTAINER]
    need(len(rows)==1,"Build E USB container not uniquely attached")
    c=rows[0];stores=c.get("PhysicalStores",[])
    need(len(stores)==1 and stores[0].get("DiskUUID","").upper()==STORE,"Not the recorded Build E physical store")
    device=re.fullmatch(r"(disk\d+)s\d+",stores[0]["DeviceIdentifier"]);need(device,"Unrecognized physical store")
    d={"whole":device[1],"container":c["ContainerReference"]}
    info=plist(DISK,"info","-plist",d["whole"])
    need(info.get("Internal") is False and info.get("VirtualOrPhysical")=="Physical" and info.get("BusProtocol")=="USB","Target must be physical external USB")
    host=plist(DISK,"info","-plist","/")
    need(host.get("APFSContainerReference") and host["APFSContainerReference"]!=d["container"],"Refusing boot disk")
    for role,uid in IDS.items():
        vs=[v for cc in ap for v in cc.get("Volumes",[]) if vol_uuid(v)==uid]
        need(len(vs)==1 and vs[0] in c["Volumes"] and role in vs[0]["Roles"],"Invalid role/duplicate volume "+role)
        dev=vs[0]["DeviceIdentifier"];need(re.fullmatch(r"disk\d+s\d+",dev),"Invalid device")
        d[role]=dev
    return d

def mountsrc(p):
    rows=[l for l in cmd("/sbin/mount").decode().splitlines() if (" on "+str(p)+" (") in l]
    need(len(rows)==1 and "apfs" in rows[0].split(" (")[-1],"Expected dedicated APFS mount: "+str(p))
    return rows[0].split(" on ",1)[0],rows[0].split(" (")[-1]

def catalog(dev):
    rows=plist(DISK,"apfs","listSnapshots",dev,"-plist").get("Snapshots",[])
    ids={r["SnapshotUUID"].upper():r["SnapshotName"] for r in rows}
    selected=[r["SnapshotUUID"].upper() for r in rows if r.get("RootTo") is True]
    need(len(rows)==len(ids) and len(selected)==1,"Ambiguous selected snapshot")
    return ids,selected[0]

def native_cache_root(root):
    # The per-account cache folder contains a generated identifier.
    zz=tree(root,"private/var/folders/zz")
    found=[]
    for account in zz.iterdir():
        if account.is_symlink() or not account.is_dir():
            continue
        leaf=tree(account,"C/WindowServer/com.apple.WindowServer/com.apple.metal")
        if leaf.is_dir():
            found.append(leaf)
    need(len(found)==1,"WindowServer native cache root missing or ambiguous")
    return found[0]

def cache_gate(root):
    # Verify a real indexed native record per namespace, without requiring the
    # whole mutable file to match a captured hash/record count. CoreFS can retain
    # trailing extents, uncommitted slots and space beyond the committed segment.
    p=native_cache_root(root);observed={}
    for name in ("32902_358","4318_4053"):
        folder=tree(p,name)
        sd=folder.lstat()
        need(stat.S_ISDIR(sd.st_mode),"Unexpected WindowServer directory: "+str(folder))
        parts=[tree(folder,"functions."+ext) for ext in ("list","data")]
        with contextlib.ExitStack() as opened:
            files=[];stamps=[]
            for q in parts:
                f=opened.enter_context(os.fdopen(os.open(q,os.O_RDONLY|os.O_NOFOLLOW|os.O_NONBLOCK),"rb"))
                s=os.fstat(f.fileno())
                need(stat.S_ISREG(s.st_mode) and s.st_dev==sd.st_dev and s.st_nlink==1,
                     "Unexpected cache file: "+str(q))
                files.append(f);stamps.append((s.st_dev,s.st_ino,s.st_size,s.st_ctime_ns,s.st_mtime_ns))
            indexfile,datafile=files
            header=indexfile.read(44)
            need(len(header)==44,"Empty native WindowServer index: "+name)
            magic,version,committed,_=struct.unpack("<I32sII",header)
            slots=max(0,(stamps[0][2]-44)//56)
            need(magic==0x18273645 and version!=bytes(32) and slots and committed<=slots,
                 "Invalid native WindowServer index: "+name)
            inspected=0;ok=False
            for _ in range(min(slots,2048)):
                row=indexfile.read(56)
                if len(row)!=56:break
                size,off,key,_=struct.unpack("<QQ32sQ",row)
                if key==bytes(32) or not 64<size<=8<<20 or off+size>stamps[1][2]:continue
                if inspected+size>32<<20:continue
                inspected+=size;datafile.seek(off);prefix=datafile.read(64)
                if len(prefix)!=64 or prefix[32:]!=key:continue
                h=hashlib.sha256();remaining=size-64
                while remaining:
                    piece=datafile.read(min(remaining,1<<20))
                    if not piece:break
                    remaining-=len(piece);h.update(piece)
                if not remaining and prefix[:32]==h.digest():
                    ok=True;break
            for f,q,stamp in zip(files,parts,stamps):
                for s in (os.fstat(f.fileno()),q.lstat()):
                    need((s.st_dev,s.st_ino,s.st_size,s.st_ctime_ns,s.st_mtime_ns)==stamp,"Cache changed while reading")
            observed[name]={"version":version.hex(),"native_record_verified":ok,
                            "committed":committed,"complete_index_slots":slots}
            if not ok:
                print("GG Verificarea unui record nativ a rămas neconcludentă pentru",name,flush=True)
    print("GG Verificare read-only cache WindowServer:",json.dumps(observed),flush=True)
    return observed

class Target:
    def __init__(self,stack):
        self.stack=stack;self.id=identify();self.sys=None;self.ro=False;self.ownership=False;self.mps={};self.upgraded=False;self.original_ro=False;self.reference=None;self.snap_cache={};self.last_times=None;self.pair_verified=VERIFIED_PAIR.copy()
    def guard(self):
        need(identify()==self.id,"USB identity changed")
    def checkrole(self,role):
        p=self.mps[role];v=plist(DISK,"info","-plist",self.id[role]);src,opts=mountsrc(p)
        need(vol_uuid(v)==IDS[role] and v.get("APFSContainerReference")==self.id["container"] and v.get("MountPoint")==str(p) and src=="/dev/"+self.id[role] and os.path.ismount(p),"Wrong mount "+role)
        if role=="System": need(str(v.get("APFSVolumeGroupID","")).upper()==IDS["Data"],"System/Data group drift")
        return opts
    def mount(self,role):
        d=self.id[role];v=plist(DISK,"info","-plist",d)
        mp=v.get("MountPoint")
        own=not mp
        if own:
            p=Path(tempfile.mkdtemp(prefix="GG-cache-",dir="/private/tmp"))
            self.stack.callback(lambda: p.rmdir() if p.exists() and not os.path.ismount(p) else None)
            cmd(DISK,"mount","readOnly","-mountOptions","nobrowse","-mountPoint",p,d)
        else: p=Path(mp)
        self.mps[role]=p
        def cleanup():
            if not os.path.ismount(p):return
            self.checkrole(role)
            if role=="System" and self.ownership:cmd(DISK,"disableOwnership",d)
            if own or (role=="System" and self.upgraded):
                cmd(DISK,"unmount",d)
                if not own:
                    if p.is_dir():
                        cmd(DISK,"mount","readOnly","-mountOptions","nobrowse","-mountPoint",p,d)
                    elif p.parent==Path("/Volumes"):
                        cmd(DISK,"mount","readOnly",d)
                    else:
                        raise RuntimeError("Existing mountpoint no longer present: "+str(p))
                    need(plist(DISK,"info","-plist",d).get("MountPoint")==str(p),"Original mountpoint not restored")
        self.stack.callback(cleanup)
        opts=self.checkrole(role)
        v=plist(DISK,"info","-plist",d)
        if role=="System":
            if "noowners" in opts or v.get("GlobalPermissionsEnabled") is False:
                cmd(DISK,"enableOwnership",d);self.ownership=True
                need("noowners" not in self.checkrole(role),"Cannot verify ownership")
        return p
    def pins(self,root):
        need(plistlib.loads(regular(tree(root,"System/Library/CoreServices/SystemVersion.plist"))).get("ProductBuildVersion")=="26B131","Unexpected OS build")
        attrs={}
        diffs=[]
        for rel,h in PINS.items():
            p=root/rel
            if not p.resolve().is_relative_to(root.resolve()) or p.is_symlink() or not p.is_file():
                diffs.append(rel+": absent or redirected")
                continue
            st=p.lstat()
            observed=dict(uid=st.st_uid,gid=st.st_gid,mode=stat.S_IMODE(st.st_mode),flags=st.st_flags,nlink=st.st_nlink,size=st.st_size)
            actual=digest(regular(p,128<<20))
            if actual!=h:diffs.append(f"{rel}: sha256 {actual}, expected {h}")
            if rel in E0_META and observed!=E0_META[rel]:diffs.append(f"{rel}: {observed}, expected {E0_META[rel]}")
            attrs[rel]={"stat":observed,"xattr":cmd("/usr/bin/xattr","-ls",p).decode(errors="replace").strip(),"acl":[a.strip() for a in cmd("/bin/ls","-lde",p).decode(errors="replace").splitlines()[1:] if a.strip()]}
        for rel in ABSENT:
            if os.path.lexists(root/rel):diffs.append(rel+": residual file")
        if self.reference is not None:
            diffs.extend(rel+": metadata differs from verified R7R8 snapshot" for rel in attrs if attrs[rel]!=self.reference.get(rel))
        need(not diffs,"Build E baseline differs ["+str(root)+"]:\n"+"\n".join(diffs))
        q=tree(root,REL);metadata(q)
        self.last_meta=attrs
        return regular(q)
    def snap(self,name):
        if name in self.snap_cache:
            value,self.last_meta=self.snap_cache[name];return value
        need(re.fullmatch(r"com\.apple\.bless\.[0-9A-Fa-f-]+",name),"Unexpected snapshot name")
        with tempfile.TemporaryDirectory(prefix="GG-cache-snapshot-",dir="/private/tmp") as tmp:
            p=Path(tmp);d=self.id["System"]
            cmd("/sbin/mount_apfs","-o","rdonly,nobrowse","-s",name,"/dev/"+d,p)
            try:
                need(mountsrc(p)[0]==name+"@/dev/"+d and bool(os.statvfs(p).f_flag & os.ST_RDONLY),"Wrong snapshot mount")
                value=self.pins(p)
                self.snap_cache[name]=(value,self.last_meta)
                return value
            finally: cmd("/sbin/umount",p)
    def pair(self):
        d=self.id["Preboot"];v=plist(DISK,"info","-plist",d);mp=v.get("MountPoint")
        own=not mp
        if own:
            cmd(DISK,"mount","readOnly","-mountOptions","nobrowse",d)
        try:
            v=plist(DISK,"info","-plist",d);p=Path(v["MountPoint"])
            need(vol_uuid(v)==IDS["Preboot"] and mountsrc(p)[0]=="/dev/"+d,"Wrong Preboot mount")
            cur=p/IDS["Data"]/"cryptex1/current"
            need(cur.is_dir() and not cur.is_symlink() and cur.resolve().is_relative_to(p.resolve()),"Preboot group differs")
            stamps={}
            for name,size in PAIR.items():
                q=tree(cur,name);st=q.lstat()
                need(stat.S_ISREG(st.st_mode) and st.st_size==size and st.st_uid==0 and st.st_gid==0 and stat.S_IMODE(st.st_mode)==0o644 and not st.st_flags,"Unexpected Cryptex metadata: "+name)
                stamp=pair_stamp(st)
                if self.pair_verified[name]!=stamp:
                    print("GG Verific amprenta Cryptex după schimbarea metadatelor:",name,flush=True)
                    need(stream_hash(q,stamp)==PAIR_HASH[name],"Cryptex differs from R7R8: "+name)
                    self.pair_verified[name]=stamp
                stamps[name]=stamp
            return dict(PAIR_HASH)
        finally:
            if own:cmd(DISK,"unmount",d)
    def allow_update(self):
        v=plist(DISK,"info","-plist",self.id["Preboot"]);mp=v.get("MountPoint")
        need(not mp or not os.statvfs(mp).f_flag & os.ST_RDONLY,"Preboot already mounted read-only by user; unmount that volume then retry")
    def update(self):
        self.guard();self.checkrole("System");self.allow_update()
        print("GG Actualizez Preboot pe containerul USB verificat.",flush=True)
        cmd(DISK,"apfs","updatePreboot",self.id["System"],timeout=360)
    def state(self):
        self.guard();self.checkrole("System")
        rows,sel=catalog(self.id["System"])
        return rows,sel,digest(self.snap(rows[sel])),digest(self.pins(self.sys))
    def write(self,data,h,expected,times=None):
        self.guard();self.checkrole("System")
        if os.statvfs(self.sys).f_flag & os.ST_RDONLY:
            cmd("/sbin/mount","-uw",self.sys);self.upgraded=True
        self.checkrole("System");need(not (os.statvfs(self.sys).f_flag & os.ST_RDONLY),"System parent not writable")
        p=tree(self.sys,REL);replace_file(p,data,expected,h,times)

def host_dir():
    HOST_DIR.mkdir(mode=0o700,exist_ok=True)
    s=HOST_DIR.lstat();need(stat.S_ISDIR(s.st_mode) and s.st_uid==0 and s.st_gid==0 and stat.S_IMODE(s.st_mode)==0o700 and not HOST_DIR.is_symlink(),"Unsafe host journal directory")
    return HOST_DIR

def prior_dir():
    s=PRIOR_DIR.lstat()
    need(stat.S_ISDIR(s.st_mode) and s.st_uid==0 and s.st_gid==0 and stat.S_IMODE(s.st_mode)==0o700 and
         not PRIOR_DIR.is_symlink(),"Missing or unsafe cache-split transaction directory")
    return PRIOR_DIR

def checked_lockfile(file):
    ls=os.fstat(file.fileno())
    need(stat.S_ISREG(ls.st_mode) and ls.st_nlink==1 and ls.st_uid==0 and ls.st_gid==0 and stat.S_IMODE(ls.st_mode)==0o600,"Unsafe prior trial lock")

def preceding_receipt(path):
    s=path.lstat()
    need(stat.S_ISREG(s.st_mode) and s.st_nlink==1 and s.st_uid==0 and s.st_gid==0 and stat.S_IMODE(s.st_mode)==0o600,
         "Unsafe cache-split transaction receipt")
    return json.loads(regular(path))

def preceding_snapshot(j,rows):
    need(j.get("container")==CONTAINER and j.get("base")==PRIOR_BASE and j.get("candidate")==BASE and
         j.get("phase")=="applied","The cache-split transaction is not the committed base")
    selected=j.get("selected")
    need(isinstance(selected,str) and re.fullmatch(r"[A-F0-9]{8}(?:-[A-F0-9]{4}){3}-[A-F0-9]{12}",selected)
         and selected in rows and j.get("original") in rows and selected!=j["original"] and set(j["prior"])<=set(rows),
         "The cache-split snapshot or its inventory is unavailable")
    return selected

def _execute(mode):
    need(sys.platform=="darwin" and os.geteuid()==0,"Run on iMac with sudo")
    prior=prior_dir()
    # Use the same inode as the preceding tool. It holds this lock across the
    # entire transaction and cleanup, including rollback and APFS mount changes.
    with contextlib.ExitStack() as stack:
        lock=stack.enter_context(os.fdopen(os.open(prior/"lock",os.O_NOFOLLOW|os.O_RDWR),"r+b"))
        checked_lockfile(lock)
        fcntl.flock(lock.fileno(),fcntl.LOCK_EX|fcntl.LOCK_NB)
        prev=preceding_receipt(prior/"transaction.json")
        hdir=host_dir()
        print("GG Identific discul USB Build E și verific volumele.",flush=True)
        t=Target(stack);t.sys=t.mount("System");data=t.mount("Data")
        jpath=hdir/"transaction.json";pre=hdir/"original.dylib"
        j=json.loads(regular(jpath)) if jpath.exists() else None
        print("GG Compar ingress, fișierele HAO și driverele Metal cu starea de dinaintea testului.",flush=True)
        entered=tree(t.sys,REL).stat()
        rows,sel=catalog(t.id["System"])
        reference=preceding_snapshot(prev,rows)
        need(digest(t.snap(rows[reference]))==BASE,"Committed cache-split snapshot ingress differs")
        t.reference=t.last_meta
        for rel in BUNDLES:
            need(not os.path.lexists(tree(data,rel)), "Found leftover Data bundle "+rel)
        rows,sel,sh,mh=t.state();pair=t.pair()
        prior_pair=prev.get("pair",{})
        need(set(prior_pair)==set(PAIR) and all(isinstance(prior_pair[k],list) and len(prior_pair[k])==4 and prior_pair[k][1]==PAIR[k] for k in PAIR),
             "Incomplete prior Cryptex receipt")
        # Newly timestamped files have already been hashed by t.pair(); byte
        # identity, rather than a historical inode/time, controls this trial.
        if mode=="audit":
            if j and j.get("phase")=="applied" and j.get("candidate")==CANDIDATE_SHA256 and j.get("original")==reference and sel==j.get("selected") and sh==mh==CANDIDATE_SHA256:
                cache_gate(data)
                return "GG_SCHEDULER_TRIAL_VERIFIED "+sel
            need((j is None or j.get("phase")=="restored") and sel==reference and sh==mh==BASE,
                 "Different revision or pending trial; verify recovery journal")
            cache_gate(data)
            return "GG_CACHE_SPLIT_BASELINE_VERIFIED "+sel
        if mode=="restore" and j is None:
            need(sel==reference and sh==mh==BASE,"No matching recovery journal for original selection")
            return "GG_ALREADY_ORIGINAL"
        if mode=="apply":
            need(re.fullmatch("[0-9a-f]{64}",CANDIDATE_SHA256) and CANDIDATE_SHA256!=BASE,"Candidate digest not embedded")
            src=Path(__file__).resolve().parent/NAME
            candidate=regular(src);need(digest(candidate)==CANDIDATE_SHA256,"Candidate binary differs from approved digest")
        if j is None:
            need(sel==reference and sh==mh==BASE,"Original ingress or committed cache-split snapshot mismatch")
            # Original preimage read from verified, read-only snapshot.
            st=entered
            save(pre,t.snap(rows[sel]))
            j=dict(original=sel,candidate=CANDIDATE_SHA256,container=CONTAINER,base=BASE,pair=pair,prior=sorted(rows),phase="prepared",times=[st.st_atime_ns,st.st_mtime_ns])
            save(jpath,json.dumps(j).encode())
        ch=j["candidate"];need(j.get("container")==CONTAINER and j.get("base")==BASE and re.fullmatch("[0-9a-f]{64}",ch) and ch!=BASE,"Wrong transaction")
        need(j["original"]==reference and j["original"] in rows and set(j["prior"])<=set(rows) and pair==j["pair"],"Snapshot inventory or Cryptex changed")
        def authorized_selection(s,check_rows):
            if s==j["original"] or s==j.get("selected"):
                return True
            return j["phase"] in ("blessing","restoring") and not j.get("selected") and set(check_rows)-set(j.get("before_bless",j["prior"]))=={s}
        need(authorized_selection(sel,rows),"Unrelated snapshot selected")
        original=regular(pre);need(digest(original)==BASE and digest(t.snap(rows[j["original"]]))==BASE,"Original preimage/snapshot unavailable")
        need(sh in (BASE,ch) and mh in (BASE,ch),"Unrecognized current ingress")
        if mode=="apply":need(ch==CANDIDATE_SHA256,"Different trial already journaled")
        def mark(phase,**extra):
            j.update(phase=phase,**extra);save(jpath,json.dumps(j).encode())
        def restore():
            r,s,selected,parent=t.state()
            need(selected in (BASE,ch) and parent in (BASE,ch) and j["original"] in r and t.pair()==j["pair"],"Unrecognized recovery state")
            need(authorized_selection(s,r), "Unrelated snapshot selected during recovery")
            previous=j["phase"]
            if parent!=BASE or previous in ("preboot","blessing","restoring","changing","applied"):
                t.allow_update();mark("restoring")
                if parent!=BASE:t.write(original,BASE,ch,j["times"])
                t.update()
            if s!=j["original"] or j["phase"] in ("preboot","blessing","restoring"):
                mark("restoring")
                need(t.pair()==j["pair"],"Cryptex drift, stop")
                t.guard();t.checkrole("System");cmd(BLESS,"--folder",tree(t.sys,"System/Library/CoreServices"),"--bootefi","--snapshot",j["original"],timeout=360)
            rr,ss,hs,hp=t.state()
            need(ss==j["original"] and hs==hp==BASE and set(r)<=set(rr) and t.pair()==j["pair"],"Restore verification failed")
            mark("restored",selected=None)
        if mode=="restore":
            restore();return "GG_RESTORED_IMAGE "+j["original"]
        if sh==mh==ch and sel!=j["original"]:
            need(j.get("phase") in ("blessing","applied"),"Pending rollback; use --restore")
            mark("applied",selected=sel);return "GG_TRIAL_ALREADY_SELECTED "+sel
        need(sel==j["original"] and sh==BASE,"Unexpected snapshot before install")
        need(j.get("phase")!="restoring","Interrupted rollback; use --restore")
        cache_gate(data)
        try:
            if mh!=ch:
                t.allow_update();mark("changing");t.write(candidate,ch,BASE)
            t.guard();t.checkrole("System");need(t.pair()==pair,"Cryptex changed")
            mark("preboot");t.update()
            need(t.pair()==pair and catalog(t.id["System"])[1]==sel,"Boot selection or Cryptex changed before bless")
            mark("blessing",before_bless=sorted(rows));t.guard();t.checkrole("System")
            print("GG Creez și verific snapshotul de probă.",flush=True)
            cmd(BLESS,"--folder",tree(t.sys,"System/Library/CoreServices"),"--bootefi","--create-snapshot",timeout=360)
            rr,ss,hs,hp=t.state()
            need(ss not in rows and set(rows)<=set(rr) and hs==hp==ch and t.pair()==pair,"New boot snapshot not verified")
            mark("applied",selected=ss)
            return "GG_TRIAL_SNAPSHOT_VERIFIED "+ss
        except Exception as e:
            try: restore()
            except Exception as e2:raise RuntimeError("Installation incomplete: "+str(e)+"; recovery pending, reconnect same USB and run --restore: "+str(e2)) from e
            raise RuntimeError("Installation stopped; original snapshot and ingress verified: "+str(e)) from e

def execute(mode):
    result=_execute(mode)
    print(result,flush=True)
    return result

def selftest():
    with tempfile.TemporaryDirectory() as d:
        r=Path(d);p=r/META;p.mkdir(parents=True)
        for group,key in (("32902_358",b"A"),("4318_4053",b"B")):
            dd=p/group;dd.mkdir();record=b"GPU fixture";ckey=digest(key)
            (dd/"functions.data").write_bytes(hashlib.sha256(record).digest()+bytes.fromhex(ckey)+record)
            (dd/"functions.list").write_bytes(struct.pack("<I32sII",0x18273645,key*32,1,0)+struct.pack("<QQ32sQ",64+len(record),0,bytes.fromhex(ckey),0))
        assert all(x["native_record_verified"] for x in cache_gate(r).values())
        # Retired and trailing slots in an evolving cache do not block inspection.
        index=p/"4318_4053"/"functions.list"
        index.write_bytes(index.read_bytes()+bytes(56)+b"tail")
        assert cache_gate(r)["4318_4053"]["native_record_verified"]
        q=p/"4318_4053"/"functions.data";q.write_bytes(bytes(q.stat().st_size))
        assert not cache_gate(r)["4318_4053"]["native_record_verified"]
        s=r/"link";s.symlink_to("/")
        try:tree(r,"link/private")
        except RuntimeError:pass
        else:raise AssertionError("symlink accepted")
        b=r/"file";save(b,b"one");save(b,b"two");assert regular(b)==b"two"
    print("GG_INSTALLER_FIXTURES_PASS")

if __name__=="__main__":
    p=argparse.ArgumentParser();g=p.add_mutually_exclusive_group(required=True)
    for k in ("apply","restore","audit","self-test"):g.add_argument("--"+k,action="store_true")
    args=p.parse_args()
    try:
        if args.self_test:selftest()
        else:execute("apply" if args.apply else "audit" if args.audit else "restore")
    except Exception as exc:
        print("GG_STOP",exc,file=sys.stderr);sys.exit(2)

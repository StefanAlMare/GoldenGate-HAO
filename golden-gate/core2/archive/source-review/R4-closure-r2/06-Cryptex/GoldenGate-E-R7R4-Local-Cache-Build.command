#!/bin/bash
# GG-ARCH-2.3 / E0: private candidate only. No target activation.
set -euo pipefail
umask 077
if [[ "${1:-}" == --self-test ]]; then
  PY="$(command -v python3)"
else
  PY=/opt/local/bin/python3.14
  [[ -x "$PY" ]] || PY=/opt/local/bin/python3
  [[ -x "$PY" ]] || { echo 'GG HOLD: MacPorts Python unavailable.' >&2; exit 69; }
fi
exec "$PY" -I -B -u - "$@" <<'GG_R7R3_PY'
#!/usr/bin/env python3
"""GG-E-R7R3: build and independently verify an isolated native cache candidate.
No target writes, no automatic deployment, no change to the installed HAO runtime.
The real builder is the verified upstream hao-patcher, not a second cache builder.
"""
import argparse, contextlib, datetime, gzip, hashlib, json, os, plistlib, re, shutil, stat, struct, subprocess as sp, sys, tarfile, tempfile, urllib.request
from pathlib import Path, PurePosixPath

ID = 'GG-E-R7R4-LOCAL-CACHE-BUILD'
HEAD = 'cc58e60bb7c520614f8c32760a31914258f4fbfa'
REF = 'dde50c388e6e87c9dc7d1c97c12ddd36e74bc3fc'
TREE = '969591806e47ede04e3f6cac425eeb9540666d80'
UPSTREAM = 'https://github.com/lythka/hao-patcher.git'
D = '/usr/sbin/diskutil'
H = '/usr/bin/hdiutil'
GIT = '/usr/bin/git'
BASE = 'dyld_shared_cache_x86_64'
REL = 'usr/lib/hao/libGGMetalABI.dylib'
METAL = '/System/Library/Frameworks/Metal.framework/Versions/A/Metal'
RB = '/System/Library/PrivateFrameworks/RenderBox.framework/Versions/A/RenderBox'
HOOKS = {'_MTLCreateSystemDefaultDevice':'_gg_native_default_device','_MTLCopyAllDevices':'_gg_native_copy_devices'}
SYS = '588E99C8-6D8A-4B7B-963C-9D4E60DF0864'
DATA = '6EE3990C-FDAC-4790-A9B0-38AD150F40E4'
PART = '057911CE-0AC8-4F6F-A184-950B4AA992E5'
SNAP = '4FFA8E76-B054-4654-873A-67DC31C7E305'
ORIGINAL_ABI = '8f06ef9369b238192449d36856c21776c725338ab4a9f2123877dd6b09fbd2b7'
CANDIDATE_SHA = '529818a72faea3c3d2c7cf5716f0824a5b1a25e07bee3fb5eabf26d257ecdd48'
CANDIDATE_DIR = 'GG-E-R7R2R3-NATIVE-BOUNDARY-20261203-182327-65517'
OS_SUBDIR = 'GoldenGate-BuildE-R0/R4-Foundation-20261202-163619-46466/cryptex-cache/in/b9ec002b5e7ead9aab4e8b0b'
DMGS = {'os.dmg': (14295236608,'2f4acd996769c6d80f6bb0acce28056a5f78ae1149b1f54a267d347ed2345ab0'), 'app.dmg': (316669952,'c5a2fca9256f8104fc770fddbdf9c317c179936c1d1474e45a5f08e6b3660f22')}
# Pinned helper rows of the exact source revision; no use of developer fallback.
HELPERS = {'llvm_disasm': ('767edd1c0de8a91193e1d9600070bdf21feff498e0afa66fdfd027ffdbc3f59b','store/artifacts/llvm-disasm-universal-llvmorg-21.1.8-20261120/libhao-x86-disasm.dylib'), 'shared_cache_generator': ('273ca03734e60d270548d33c665ec84c1fe1fe09e422ef579f19e7adab54ea21','store/artifacts/shared-cache-helpers-universal-20261120-v2/generator'), 'shared_cache_objc_writer': ('be8e3393e14ef033414d12fdad19d46c987328f1ae1a987dcf03eebda3ef6857','store/artifacts/shared-cache-helpers-universal-20261120-v2/objc-writer'), 'shared_cache_swift_table_writer': ('70df93f6f9d63b0fe8197d769ac935fc40e841c728dbfb84239aa50e35102416','store/artifacts/shared-cache-helpers-universal-20261120-v2/swift-table-writer'), 'shared_cache_swift_conformance_writer': ('9eeffcbeb591b8bb4931d5c4954cfe7766c924c4cd665af6ff278ddc482ef18d','store/artifacts/shared-cache-helpers-universal-20261120-v2/swift-conformance-writer')}
BUNDLE = ('b459c7cfa0c4c71573a1e6871f895e66cd0a7b259137a0b2b2c91a8d6d5c1cc6','store/artifacts/patcher-20261121-user-cache-inputs-v2/cache-builder.tar.gz')
# Transaction witnesses copied from the exact submitted R7R2R4 and R7R1 receipts.
WITNESS = json.loads(r'''{"cache_uuid":"262fa161f25b34f2b18bc7ed4369d620","metal_uuid":"48f171cdface36bcb49335d09729952e","images":3945,"renderbox":{"decoded_instructions":404563,"counts":{"_MTLCreateSystemDefaultDevice":{"via_patchable_stub":1},"_MTLCopyAllDevices":{"via_patchable_stub":1}},"witnesses":[{"pc":"0x7ff81a11dda1","target":"0x7ff81a287a82","symbol":"_MTLCopyAllDevices","kind":"via_patchable_stub"},{"pc":"0x7ff81a11e0f7","target":"0x7ff81a287a88","symbol":"_MTLCreateSystemDefaultDevice","kind":"via_patchable_stub"}],"interpretation":"Static instruction-boundary evidence; not execution timing or proof of coverage of every pipeline.","image":"/System/Library/PrivateFrameworks/RenderBox.framework/Versions/A/RenderBox","uuid":"4a060bfa519d337fbc4aa5ac355b19af","text_sha256":"1b1d44bb68089a1caa64d895ed895ebb762d929f87e628f920daf2ea43b09c36","patchable_stubs":{"0x7ff81a287a82":"_MTLCopyAllDevices","0x7ff81a287a88":"_MTLCreateSystemDefaultDevice"},"tool":"/opt/local/libexec/llvm-20/bin/llvm-objdump","private_apple_text_removed":true},"uses":[{"target":"/System/Library/Frameworks/Metal.framework/Versions/A/Metal","symbol":"_MTLCopyAllDevices","implementation":140703520855601,"export_index":87975,"export_kind":0,"weak_import":false,"addend":0,"high8":0,"kind":"PATCH","location":140712798438968,"client_index":616,"client":"/System/Library/PrivateFrameworks/VideoProcessing.framework/Versions/A/VideoProcessing"},{"target":"/System/Library/Frameworks/Metal.framework/Versions/A/Metal","symbol":"_MTLCreateSystemDefaultDevice","implementation":140703520946212,"export_index":87982,"export_kind":0,"weak_import":false,"addend":0,"high8":0,"kind":"PATCH","location":140712798438976,"client_index":616,"client":"/System/Library/PrivateFrameworks/VideoProcessing.framework/Versions/A/VideoProcessing"},{"target":"/System/Library/Frameworks/Metal.framework/Versions/A/Metal","symbol":"_MTLCopyAllDevices","implementation":140703520855601,"export_index":87975,"export_kind":0,"weak_import":false,"addend":0,"high8":0,"kind":"GOT","location":140704202492480,"client_index":null,"client":null},{"target":"/System/Library/Frameworks/Metal.framework/Versions/A/Metal","symbol":"_MTLCopyAllDevices","implementation":140703520855601,"export_index":87975,"export_kind":0,"weak_import":true,"addend":0,"high8":0,"kind":"GOT","location":140704202492488,"client_index":null,"client":null},{"target":"/System/Library/Frameworks/Metal.framework/Versions/A/Metal","symbol":"_MTLCopyAllDevices","implementation":140703520855601,"export_index":87975,"export_kind":0,"weak_import":false,"addend":0,"high8":0,"kind":"GOT","location":140708497478152,"client_index":null,"client":null},{"target":"/System/Library/Frameworks/Metal.framework/Versions/A/Metal","symbol":"_MTLCopyAllDevices","implementation":140703520855601,"export_index":87975,"export_kind":0,"weak_import":false,"addend":0,"high8":0,"kind":"GOT","location":140712792427488,"client_index":null,"client":null},{"target":"/System/Library/Frameworks/Metal.framework/Versions/A/Metal","symbol":"_MTLCopyAllDevices","implementation":140703520855601,"export_index":87975,"export_kind":0,"weak_import":false,"addend":0,"high8":0,"kind":"GOT","location":140717087396880,"client_index":null,"client":null},{"target":"/System/Library/Frameworks/Metal.framework/Versions/A/Metal","symbol":"_MTLCopyAllDevices","implementation":140703520855601,"export_index":87975,"export_kind":0,"weak_import":false,"addend":0,"high8":0,"kind":"GOT","location":140721382350040,"client_index":null,"client":null},{"target":"/System/Library/Frameworks/Metal.framework/Versions/A/Metal","symbol":"_MTLCopyAllDevices","implementation":140703520855601,"export_index":87975,"export_kind":0,"weak_import":true,"addend":0,"high8":0,"kind":"GOT","location":140721382350048,"client_index":null,"client":null},{"target":"/System/Library/Frameworks/Metal.framework/Versions/A/Metal","symbol":"_MTLCopyAllDevices","implementation":140703520855601,"export_index":87975,"export_kind":0,"weak_import":false,"addend":0,"high8":0,"kind":"GOT","location":140725677319880,"client_index":null,"client":null},{"target":"/System/Library/Frameworks/Metal.framework/Versions/A/Metal","symbol":"_MTLCopyAllDevices","implementation":140703520855601,"export_index":87975,"export_kind":0,"weak_import":true,"addend":0,"high8":0,"kind":"GOT","location":140725677319888,"client_index":null,"client":null},{"target":"/System/Library/Frameworks/Metal.framework/Versions/A/Metal","symbol":"_MTLCopyAllDevices","implementation":140703520855601,"export_index":87975,"export_kind":0,"weak_import":false,"addend":0,"high8":0,"kind":"GOT","location":140729972259824,"client_index":null,"client":null},{"target":"/System/Library/Frameworks/Metal.framework/Versions/A/Metal","symbol":"_MTLCreateSystemDefaultDevice","implementation":140703520946212,"export_index":87982,"export_kind":0,"weak_import":true,"addend":0,"high8":0,"kind":"GOT","location":140704202492512,"client_index":null,"client":null},{"target":"/System/Library/Frameworks/Metal.framework/Versions/A/Metal","symbol":"_MTLCreateSystemDefaultDevice","implementation":140703520946212,"export_index":87982,"export_kind":0,"weak_import":false,"addend":0,"high8":0,"kind":"GOT","location":140704202492520,"client_index":null,"client":null},{"target":"/System/Library/Frameworks/Metal.framework/Versions/A/Metal","symbol":"_MTLCreateSystemDefaultDevice","implementation":140703520946212,"export_index":87982,"export_kind":0,"weak_import":false,"addend":0,"high8":0,"kind":"GOT","location":140708497478160,"client_index":null,"client":null},{"target":"/System/Library/Frameworks/Metal.framework/Versions/A/Metal","symbol":"_MTLCreateSystemDefaultDevice","implementation":140703520946212,"export_index":87982,"export_kind":0,"weak_import":true,"addend":0,"high8":0,"kind":"GOT","location":140708497478168,"client_index":null,"client":null},{"target":"/System/Library/Frameworks/Metal.framework/Versions/A/Metal","symbol":"_MTLCreateSystemDefaultDevice","implementation":140703520946212,"export_index":87982,"export_kind":0,"weak_import":false,"addend":0,"high8":0,"kind":"GOT","location":140712792427504,"client_index":null,"client":null},{"target":"/System/Library/Frameworks/Metal.framework/Versions/A/Metal","symbol":"_MTLCreateSystemDefaultDevice","implementation":140703520946212,"export_index":87982,"export_kind":0,"weak_import":true,"addend":0,"high8":0,"kind":"GOT","location":140712792427512,"client_index":null,"client":null},{"target":"/System/Library/Frameworks/Metal.framework/Versions/A/Metal","symbol":"_MTLCreateSystemDefaultDevice","implementation":140703520946212,"export_index":87982,"export_kind":0,"weak_import":false,"addend":0,"high8":0,"kind":"GOT","location":140717087396896,"client_index":null,"client":null},{"target":"/System/Library/Frameworks/Metal.framework/Versions/A/Metal","symbol":"_MTLCreateSystemDefaultDevice","implementation":140703520946212,"export_index":87982,"export_kind":0,"weak_import":true,"addend":0,"high8":0,"kind":"GOT","location":140721382350080,"client_index":null,"client":null},{"target":"/System/Library/Frameworks/Metal.framework/Versions/A/Metal","symbol":"_MTLCreateSystemDefaultDevice","implementation":140703520946212,"export_index":87982,"export_kind":0,"weak_import":false,"addend":0,"high8":0,"kind":"GOT","location":140721382350088,"client_index":null,"client":null},{"target":"/System/Library/Frameworks/Metal.framework/Versions/A/Metal","symbol":"_MTLCreateSystemDefaultDevice","implementation":140703520946212,"export_index":87982,"export_kind":0,"weak_import":false,"addend":0,"high8":0,"kind":"GOT","location":140725677319912,"client_index":null,"client":null},{"target":"/System/Library/Frameworks/Metal.framework/Versions/A/Metal","symbol":"_MTLCreateSystemDefaultDevice","implementation":140703520946212,"export_index":87982,"export_kind":0,"weak_import":true,"addend":0,"high8":0,"kind":"GOT","location":140725677319920,"client_index":null,"client":null},{"target":"/System/Library/Frameworks/Metal.framework/Versions/A/Metal","symbol":"_MTLCreateSystemDefaultDevice","implementation":140703520946212,"export_index":87982,"export_kind":0,"weak_import":false,"addend":0,"high8":0,"kind":"GOT","location":140729972259848,"client_index":null,"client":null}],"callthrough_source_binds":{"_MTLCreateSystemDefaultDevice":[32920],"_MTLCopyAllDevices":[32912]}}''')
PROTECTED = json.loads(r'''{"usr/lib/hao/libhao.dylib":"4a05c081f726630693ba7da9615043d2bf8f9d7c59d0de6ab97292c07cd6d620","usr/lib/hao/libhao_identity.dylib":"f476cd2a811a0a87f85cf0097118d58e31eb6630c85c919b40aa1029c774522b","usr/lib/hao/libGGMetalABIIngress.dylib":"97fe0a540ffe7b5dc5f7b0d41377d287cbf98ff72ff00405bf8be5a21d0a4ef7","usr/lib/dss_shim.dylib":"95be6e60f42873f4e666d6c75dbc1db02524efd17d6c6462ea0ec2f18f46c80d","usr/lib/dyld":"2fc4e0d5fe06b1b3cdbdf9337bc1fe3588f3367a2d22d97bfc99655b587b9d04","System/Library/PrivateFrameworks/SkyLight.framework/Versions/A/Resources/WindowServer":"2914fa4b03a5d35bf2790a4f479cbe07f8eaf9786796ff5ea2026ed9d9e1b932","System/Library/PrivateFrameworks/MTLCompiler.framework/Versions/3802/Libraries/libMTL3802DriverCompat.dylib":"7414df0982cc32d0dd8451524f0363a624f803ec71cfd884807f0409665c199a","System/Library/Extensions/AppleIntelHD4000GraphicsMTLDriver.bundle/Contents/MacOS/AppleIntelHD4000GraphicsMTLDriver":"da6b05f5ae9737524a5a91de90996b07cc6aad747489593fa17b04916c7ebda0","System/Library/Extensions/GeForceMTLDriver.bundle/Contents/MacOS/GeForceMTLDriver":"ef7b365bd3e65e502b93b8bb87679bff38f60c46fd66f45c95c230b46008204d","System/Library/Extensions/GeForceAIRPlugin.bundle/Contents/MacOS/GeForceAIRPlugin":"bcb45dc429a7632a0496b4d9f6f2d8df20f170ff1481a0a67979a9ad266d123e","System/Library/Extensions/GeForceAIRPlugin.bundle/Contents/MacOS/GeForceAIRPlugin_real.dylib":"062ce12e7f293136882eb98a50e450057d5d138d7d72410f0c568f793382cb62"}''')
LIMIT = 512*1024**2

def need(ok,msg):
    if not ok: raise RuntimeError(msg)

def sha(path):
    p=Path(path);s=p.lstat();need(stat.S_ISREG(s.st_mode) and not p.is_symlink(),'Not a regular file: '+str(p))
    with p.open('rb') as f:
        h=hashlib.file_digest(f,'sha256').hexdigest()
        end=os.fstat(f.fileno())
    now=p.stat()
    key=lambda x:(x.st_dev,x.st_ino,x.st_size,x.st_mtime_ns,x.st_ctime_ns)
    need(key(s)==key(end)==key(now),'File changed during verification: '+str(p));return h

def save(p,obj):
    p=Path(p);tmp=p.with_name(p.name+'.new');tmp.write_text(json.dumps(obj,indent=2,ensure_ascii=False)+'\n');os.replace(tmp,p)

def say(*args):print('GG',*args,flush=True)
def uuid(v):return str(v.get('APFSVolumeUUID',v.get('VolumeUUID',''))).upper()
def diskid(s):need(re.fullmatch(r'disk\d+(s\d+)?',str(s)) is not None,'Bad disk identifier');return str(s)
def digest_bytes(b):return hashlib.sha256(b).hexdigest()
def secure_rel(root,rel):
    q=PurePosixPath(rel);need(not q.is_absolute() and '..' not in q.parts,'Unsafe relative path')
    p=Path(root)/rel;need(p.resolve().is_relative_to(Path(root).resolve()) and p.is_file() and not p.is_symlink(),'Missing or escaped file: '+str(p));return p

def discover(ap,host):
    matches=[]
    for c in ap.get('Containers',[]):
        vs=c.get('Volumes',[]);ss=[v for v in vs if uuid(v)==SYS and 'System' in v.get('Roles',[])];dd=[v for v in vs if uuid(v)==DATA and 'Data' in v.get('Roles',[])];ps=[s for s in c.get('PhysicalStores',[]) if str(s.get('DiskUUID','')).upper()==PART]
        if len(ss)==len(dd)==len(ps)==1 and len(c.get('PhysicalStores',[]))==1:
            part=diskid(ps[0]['DeviceIdentifier']);m=re.fullmatch(r'(disk\d+)s\d+',part);need(m is not None,'Unknown physical store')
            matches.append({'container':diskid(c['ContainerReference']),'system':diskid(ss[0]['DeviceIdentifier']),'data':diskid(dd[0]['DeviceIdentifier']),'part':part,'whole':m[1]})
    need(len(matches)==1,'Connect original Build E USB; do not attach duplicate Build E images')
    for u in (SYS,DATA):need(sum(uuid(v)==u for c in ap.get('Containers',[]) for v in c.get('Volumes',[]))==1,'Duplicated transaction APFS volume')
    x=matches[0];need(host.get('APFSContainerReference') and host['APFSContainerReference']!=x['container'],'Refusing iMac host');return x

def selection(rows):
    rows=rows.get('Snapshots',[]);selected=[x for x in rows if x.get('RootTo') is True];need(len(selected)==1,'Ambiguous selected snapshot');return str(selected[0].get('SnapshotUUID','')).upper(),sorted(str(r.get('SnapshotUUID','')).upper() for r in rows)

def version(root):return plistlib.loads(secure_rel(root,'System/Library/CoreServices/SystemVersion.plist').read_bytes())['ProductBuildVersion']
def source_cache_id(p):
    with Path(p).open('rb') as f:b=f.read(104)
    need(len(b)==104 and b[:16]==b'dyld_v1  x86_64\0','Not x86_64 native cache');return b[88:104].hex()

class Run:
    def __init__(self,out,rec):self.out,self.rec=out,rec;self.mounted=[];self.disk_images=[];self.seq=0
    def cmd(self,*args,timeout=120,check=True,env=None):
        argv=list(map(str,args));name=f'command-{self.seq:03d}.log';self.seq+=1
        say(Path(argv[0]).name,*argv[1:3]);q=sp.run(argv,stdout=sp.PIPE,stderr=sp.PIPE,timeout=timeout,env=env)
        (self.out/name).write_bytes(q.stdout+b'\n'+q.stderr);self.rec['commands'].append({'argv':argv,'exit':q.returncode,'log':name})
        if check:need(q.returncode==0,'Command failed: '+name+' '+q.stderr.decode(errors='replace')[-1000:])
        return q
    def pl(self,*a):return plistlib.loads(self.cmd(*a).stdout)
    def target(self):
        t=discover(self.pl(D,'apfs','list','-plist'),self.pl(D,'info','-plist','/'))
        w=self.pl(D,'info','-plist',t['whole']);need(w.get('Internal') is False and w.get('VirtualOrPhysical')=='Physical' and w.get('BusProtocol')=='USB','Refusing nonphysical/non-USB target')
        return t
    def volume(self,device,expected):
        i=self.pl(D,'info','-plist',device);need(uuid(i)==expected,'Wrong APFS volume');mp=i.get('MountPoint')
        if not mp:
            self.cmd(D,'mount','readOnly','-mountOptions','nobrowse',device);i=self.pl(D,'info','-plist',device);mp=i.get('MountPoint');need(mp and uuid(i)==expected,'Read-only mount failed');self.mounted.append((device,expected,mp))
            need(bool(os.statvfs(mp).f_flag & os.ST_RDONLY),'New mount not read-only')
        p=Path(mp);need(p.is_dir() and os.path.ismount(p),'Missing mount point');return p
    def image(self,path):
        path=Path(path).resolve();before=self.pl(H,'info','-plist');matches=[x for x in before.get('images',[]) if Path(x.get('image-path','/nonexistent')).resolve()==path]
        need(len(matches)<=1,'Duplicate Cryptex image attachment')
        rows=matches[0].get('system-entities',[]) if matches else []
        if not rows:
            rows=self.pl(H,'attach','-readonly','-nobrowse','-plist',path).get('system-entities',[])
            devs=[x.get('dev-entry','') for x in rows if re.fullmatch(r'/dev/disk\d+',x.get('dev-entry',''))]
            old={x.get('dev-entry','') for i in before.get('images',[]) for x in i.get('system-entities',[])}
            now=self.pl(H,'info','-plist');linked=[i for i in now.get('images',[]) if Path(i.get('image-path','/nonexistent')).resolve()==path]
            need(len(linked)==1 and devs and devs[0] not in old and devs[0] in {x.get('dev-entry','') for x in linked[0].get('system-entities',[])},'Cannot establish new image identity; no forced detach')
            self.disk_images.append((devs[0],path))
        roots=[Path(x['mount-point']) for x in rows if x.get('mount-point')]
        # OS image has one SystemCryptex volume with this native family; App
        # image may have metadata/auxiliary entities. Accept a unique mount.
        if path.name=='os.dmg':roots=[x for x in roots if (x/'System/Library/dyld'/BASE).is_file()]
        need(len(roots)==1,'Ambiguous Cryptex root: '+str(path));root=roots[0]
        need(os.path.ismount(root) and bool(os.statvfs(root).f_flag&os.ST_RDONLY),'Cryptex not mounted read-only');return root
    def cleanup(self):
        for dev,path in reversed(self.disk_images):
            try:
                rows=[i for i in self.pl(H,'info','-plist').get('images',[]) if Path(i.get('image-path','/nonexistent')).resolve()==path]
                need(len(rows)==1 and dev in {x.get('dev-entry') for x in rows[0].get('system-entities',[])},'Image detach identity changed');self.cmd(H,'detach',dev,timeout=90)
            except Exception as e:self.rec['warnings'].append('Cleanup image: '+str(e))
        for dev,u,mp in reversed(self.mounted):
            try:
                i=self.pl(D,'info','-plist',dev);need(uuid(i)==u and i.get('MountPoint')==mp,'Mount identity changed');self.cmd(D,'unmount',dev)
            except Exception as e:self.rec['warnings'].append('Cleanup volume: '+str(e))



# Local-only producer adaptation. Exact upstream bytes are checked before any delta.
MODULES='tools/shared-cache/src/dyld_rebuild/'
PATCHES={
 'run_metadata.py':('7f427a18f3fed831ba8ab34ca3ead120e9bf0fe0',[
 ("    require(len(missing['protocols']) == 1, 'checked provider emitter requires exactly one new canonical protocol')",
 "    if not missing['protocols']:\n        require(not inventory['protocols'] and not inventory['classes'] and not inventory['categories'] and not plan['path_trie']['replacements'], 'GG addition-only provider must not define ObjC entities or replace images')\n    else:\n        require(len(missing['protocols']) == 1, 'checked provider emitter requires exactly one new canonical protocol')")]),
 'objc_emit.py':('ae7afc0c1bcb9eda789260f33deeddee115dc354',[
 ("    require(len(new_names)==1 and new_names[0] in rows_by_name,'new canonical protocol identity missing/ambiguous')",
 "    if not new_names:\n        require(not rows_by_name and not aliases, 'GG zero-protocol path requires no provider protocol definitions')\n        return {}\n    require(len(new_names)==1 and new_names[0] in rows_by_name,'new canonical protocol identity missing/ambiguous')"),
 ("    require(0<len(replaced)<128,'replacement category-owner contract differs')",
 "    if not replaced:\n        require(not inventory['classes'] and not inventory['categories'] and not transfer['incoming'], 'GG addition-only category path must have no classes/categories/transfers')\n        return {'categories':[], 'groups':[], 'retired_outgoing':[], 'original_index_fields_edited':[], 'global_index_remap_owner':'objc_tables worker'}\n    require(0<len(replaced)<128,'replacement category-owner contract differs')")]),
 'producer.py':('fceb9eba967c2de281cc63fce9f77aabb200220d',[
 ("    global_ = prepare_global_objc(prep['path'], meta['path'], structure['path'], work / 'global',",
 "    # GG: only now, after structural/metadata/patch admission, prepare missing host tools.\n    from .gg_local_host_tools import prepare as gg_prepare_host\n    gg_prepare_host(work)\n    global_ = prepare_global_objc(prep['path'], meta['path'], structure['path'], work / 'global',")])}

def gitblob(b):return hashlib.sha1(b'blob '+str(len(b)).encode()+b'\0'+b).hexdigest()
def exact_edit(s,pairs):
    for a,b in pairs:
        need(s.count(a)==1,'Source delta precondition differs; no blind patch')
        s=s.replace(a,b,1)
    compile(s,'gg-private-source','exec');return s

def checkout(root,out,run):
    src=root/'GG-E-R7R3-NATIVE-CACHE-20261203-185952-65856'/'producer';need(src.is_dir() and not src.is_symlink(),'Existing verified producer checkout unavailable')
    env={k:v for k,v in os.environ.items() if not k.startswith('GIT_')};env.update(GIT_TERMINAL_PROMPT='0',GIT_CONFIG_NOSYSTEM='1',GIT_CONFIG_GLOBAL='/dev/null')
    def git(p,*a):return run.cmd(GIT,'-C',p,*a,env=env).stdout.decode().strip()
    need(git(src,'rev-parse','HEAD')==REF and git(src,'rev-parse','HEAD^{tree}')==TREE and not git(src,'status','--porcelain','--untracked-files=no'),'Verified producer source changed')
    dest=out/'producer';run.cmd(GIT,'clone','--local','--no-hardlinks','--no-checkout',src,dest,env=env,timeout=180);git(dest,'checkout','--detach',REF)
    need(git(dest,'rev-parse','HEAD^{tree}')==TREE and not git(dest,'status','--porcelain','--untracked-files=no'),'Private producer clone differs')
    original=out/'original-source';original.mkdir();deltas={}
    for leaf,(want,pairs) in PATCHES.items():
        p=dest/MODULES/leaf;b=p.read_bytes();need(gitblob(b)==want,'Unexpected upstream source blob '+leaf);(original/leaf).write_bytes(b)
        changed=exact_edit(b.decode(),pairs);p.write_text(changed);deltas[leaf]={'upstream_blob':want,'before':digest_bytes(b),'after':sha(p),'reason':'strict addition-only metadata or deferred host-tools preparation'}
    p=dest/MODULES/'gg_local_host_tools.py';need(not p.exists(),'Unexpected local helper module');p.write_text(HOST_MODULE);compile(HOST_MODULE,str(p),'exec');deltas[p.name]={'after':sha(p),'reason':'use original local host adapter builders only after metadata preflight'}
    # The release helpers are known absent; preserve the official rows externally.
    # Local developer mode uses distinct local provenance, never changes an official
    # pin to pretend a local binary is its release counterpart.
    pins=out/'official-input-rows';pins.mkdir()
    for key,(h,rel) in HELPERS.items():
        p=dest/'pipeline/inputs/common'/key
        lines=[l.split('#',1)[0].split() for l in p.read_text().splitlines() if l.split('#',1)[0].strip()]
        need(lines==[[h,rel]],'Official helper row differs: '+key)
        (pins/key).write_bytes(p.read_bytes());p.unlink()
    run.rec['local_producer_delta']=deltas;run.rec['official_pins_preserved']=str(pins);return dest

def candidate_preflight(repo,candidate,rec):
    sys.path.insert(0,str(repo/'tools/shared-cache/src'))
    from dyld_rebuild.provider_layout import Provider,image_features
    p=Provider('gg-metal-abi',candidate.read_bytes(),'/'+REL)
    bad=[s['name'] for s in p.sections if s['size'] and s['name'] in ('__objc_classlist','__objc_nlclslist','__objc_protolist','__objc_catlist','__objc_nlcatlist')]
    need(not bad,'Candidate has ObjC definitions, unsupported by this narrowly scoped addition-only delta: '+str(bad))
    f=image_features(p,0);need(not f['initializers'] and not f['has_tlv_descriptors'] and not f['nonlazy_objc_sections'] and len(p.interpose)==2,'Candidate has unexpected initialization/TLV or interpose contract')
    rec['addition_only_preflight']={'class_protocol_category_definitions':bad,'interposes':len(p.interpose),'imports':p.import_count,'no_replacements':True,'status':'PASS'}
    # Verify the existing host SDK and decoder before launching any expensive stage.
    from dyld_rebuild.x86 import Disassembler
    dev=Path('/Applications/Xcode.app/Contents/Developer')
    if not (dev/'usr/bin/xcodebuild').is_file():
        dev=Path(sp.check_output(['/usr/bin/xcode-select','-p'],text=True).strip())
    need((dev/'usr/bin/xcodebuild').is_file(),'Full local Xcode is required for the missing host writers')
    env=dict(os.environ,DEVELOPER_DIR=str(dev))
    xcode=sp.check_output(['/usr/bin/xcodebuild','-version'],text=True,env=env).strip()
    sdk=sp.check_output(['/usr/bin/xcrun','--sdk','macosx','--show-sdk-path'],text=True,env=env).strip()
    clang=Path(sp.check_output(['/usr/bin/xcrun','--find','clang'],text=True,env=env).strip())
    decoder=clang.parent.parent/'lib/libLTO.dylib'
    if not decoder.is_file():decoder=dev/'Toolchains/XcodeDefault.xctoolchain/usr/lib/libLTO.dylib'
    need(decoder.is_file(),'Existing Xcode libLTO unavailable');decoder=decoder.resolve()
    sp.run(['/usr/bin/codesign','--verify','--strict',str(decoder)],check=True)
    dis=Disassembler(decoder)
    try:
        i=dis.decode(bytes.fromhex('e800000000'),0x1000);j=dis.decode(bytes.fromhex('ff2500000000'),0x2000)
        need(i and i.direct_target==0x1005 and j and j.rip_target==0x2006,'Existing LLVM decoder failed real instruction probe')
    finally:dis.close()
    rec['host_preflight']={'developer_dir':str(dev),'xcode':xcode,'sdk':sdk,'decoder':str(decoder),'decoder_sha256':sha(decoder),'status':'PASS'}

# This module runs only in the private source checkout of the current experiment.
HOST_MODULE='"""Golden Gate local host helper preparation. Not a release artifact or runtime patch."""\nimport hashlib,json,os,platform,shutil,subprocess,sys\nfrom pathlib import Path\nfrom .exports import require\nfrom .host_tools import _compile_adapter\nfrom .x86 import Disassembler\nREPO=Path(__file__).resolve().parents[4]\nDYLD=\'fd8d0c4d52320ebf64db34f3cb280310d905c5ae\'\nAVAIL=\'149b1777f3e8c2133042d8e188f72e3adf6a7110\'\ndef sha(p):\n    with Path(p).open(\'rb\') as f:return hashlib.file_digest(f,\'sha256\').hexdigest()\ndef run(*a,**kw):\n    print(\'GG HOST\',*(str(x) for x in a),flush=True);return subprocess.run(list(map(str,a)),check=True,**kw)\ndef output(*a):return subprocess.check_output(list(map(str,a)),text=True).strip()\ndef source(root,name,url,tag,commit):\n    # No broad disk scan. Reuse an exact Git source if it is in a known project source location.\n    home=Path.home();places=[home/\'Desktop/Hao\'/name,home/\'Desktop/Golden\'/name,home/\'Downloads\'/name]\n    for p in places:\n        if p.is_dir() and (p/\'.git\').exists():\n            q=subprocess.run([\'/usr/bin/git\',\'-C\',str(p),\'rev-parse\',\'HEAD\'],capture_output=True,text=True)\n            if q.returncode==0 and q.stdout.strip()==commit and not output(\'/usr/bin/git\',\'-C\',p,\'status\',\'--porcelain\',\'--untracked-files=no\'):\n                print(\'GG HOST reuse source\',p,flush=True);return p\n    dest=root/name\n    run(\'/usr/bin/git\',\'-c\',\'advice.detachedHead=false\',\'clone\',\'--depth\',\'1\',\'--branch\',tag,url,dest)\n    require(output(\'/usr/bin/git\',\'-C\',dest,\'rev-parse\',\'HEAD\')==commit,\'Apple source tag differs: \'+name)\n    return dest\n\ndef prepare(work):\n    require(platform.machine()==\'x86_64\' and os.geteuid()!=0,\'Run host builder as normal user on Intel iMac\')\n    require(os.environ.get(\'GG_BUILD_MISSING_HOST_TOOLS\')==\'1\',\'Missing explicit local helper build authorization\')\n    base=Path(work).resolve().parent.parent/\'host-tools\';base.mkdir()\n    # Use the installed SDK/toolchain, not another LLVM build. No xcode-select change.\n    dev=Path(\'/Applications/Xcode.app/Contents/Developer\')\n    if not (dev/\'usr/bin/xcodebuild\').is_file():dev=Path(output(\'/usr/bin/xcode-select\',\'-p\'))\n    require((dev/\'usr/bin/xcodebuild\').is_file(),\'Full local Xcode is required for the two missing host writers\')\n    os.environ[\'DEVELOPER_DIR\']=str(dev)\n    xcode=output(\'/usr/bin/xcodebuild\',\'-version\');sdk=output(\'/usr/bin/xcrun\',\'--sdk\',\'macosx\',\'--show-sdk-path\');clang=output(\'/usr/bin/xcrun\',\'--find\',\'clang++\')\n    d=Path(output(\'/usr/bin/xcrun\',\'--find\',\'clang\')).parent.parent/\'lib\'/\'libLTO.dylib\'\n    # The upstream fallback is Xcode libLTO. Use its real resolved bytes and a\n    # functional decoding probe, not the hash of the missing distributed decoder.\n    if not d.is_file():d=dev/\'Toolchains/XcodeDefault.xctoolchain/usr/lib/libLTO.dylib\'\n    require(d.is_file(),\'Existing Xcode libLTO unavailable\')\n    d=d.resolve();run(\'/usr/bin/codesign\',\'--verify\',\'--strict\',d)\n    dis=Disassembler(d)\n    try:\n        a=dis.decode(b\'\\xe8\\x00\\x00\\x00\\x00\',0x1000);b=dis.decode(b\'\\xff\\x25\\x00\\x00\\x00\\x00\',0x2000)\n        require(a and a.direct_target==0x1005 and b and b.rip_target==0x2006,\'Existing LLVM decoder failed real instruction probe\')\n    finally:dis.close()\n    os.environ[\'SHARED_CACHE_DISASM\']=str(d)\n    os.environ[\'SHARED_CACHE_DEVELOPER_BUILD\']=\'1\'\n    # No generator or Swift-catalog writer: the selected build uses JIT dyld\n    # loaders and retains the original Swift metadata catalog. Only two helpers\n    # are actually needed after the structural/metadata/patch stages.\n    dyld=source(base,\'dyld-1378\',\'https://github.com/apple-oss-distributions/dyld.git\',\'dyld-1378\',DYLD)\n    avail=source(base,\'AvailabilityVersions-157.2\',\'https://github.com/apple-oss-distributions/AvailabilityVersions.git\',\'AvailabilityVersions-157.2\',AVAIL)\n    tc=base/\'dyld-toolchain\';run(sys.executable,\'-I\',\'-B\',REPO/\'tools/shared-cache/toolchain/make\',dyld,tc,\'--arch\',\'x86_64\',\'--availability\',avail)\n    os.environ[\'CACHE_TOOLCHAIN\']=str(tc)\n    records={}\n    for name,src in ((\'objc-writer\',\'objc-table-writers/writer.cpp\'),(\'swift-conformance-writer\',\'swift-conformance-writer.cpp\')):\n        binary=_compile_adapter(base/name,name,[REPO/\'tools/shared-cache/tools\'/src]);run(\'/usr/bin/codesign\',\'--verify\',\'--strict\',binary)\n        require(output(\'/usr/bin/lipo\',\'-archs\',binary).split()==[\'x86_64\'],\'Local helper architecture differs\')\n        dest=REPO/\'store/local-gg-host-tools\'/name;dest.parent.mkdir(parents=True,exist_ok=True);require(not dest.exists(),\'Local helper already present; no overwrite\');shutil.copy2(binary,dest)\n        h=sha(dest);require(h==sha(binary),\'Local helper copy differs\')\n        row=REPO/\'pipeline/inputs/common\'/(\'shared_cache_\'+name.replace(\'-\',\'_\'));require(not row.exists(),\'Original helper row still present; refusing replacement\')\n        row.write_text(h+\' \'+dest.relative_to(REPO).as_posix()+\'\\n\')\n        records[name]={\'sha256\':h,\'path\':str(dest),\'origin\':\'locally compiled from exact upstream source; not a release pin\',\'source_sha256\':sha(REPO/\'tools/shared-cache/tools\'/src)}\n    manifest={\'mode\':\'local missing host tools only\',\'xcode\':xcode,\'sdk\':sdk,\'clang\':clang,\'dyld_commit\':DYLD,\'availability_commit\':AVAIL,\'decoder\':{\'path\':str(d),\'sha256\':sha(d)},\'helpers\':records,\'not_built\':[\'llvm_disasm\',\'generator\',\'swift-table-writer\'],\'originals_unchanged\':True}\n    (base/\'LocalHostTools.json\').write_text(json.dumps(manifest,indent=2)+\'\\n\')\n    print(\'GG HOST READY: two local serializers; no adapter/runtime rebuild\',flush=True)\n'

def verify_patch_value(row,actual,hook):
    need(row['addend']==0 and row['high8']==0,'Nonplain patch use');need(actual==hook,'Patched slot does not reach adapter: '+hex(row['location']))

def call_target(pc,b):
    need(len(b)>=5 and b[0] in (0xe8,0xe9),'Expected direct branch at recorded instruction boundary');return pc+5+struct.unpack_from('<i',b,1)[0]

def stub_slot(pc,b):
    pre=4 if b.startswith(b'\xf3\x0f\x1e\xfa') else 0
    need(len(b)>=pre+6 and b[pre:pre+2]==b'\xff\x25','Expected RIP-relative stub');return pc+pre+6+struct.unpack_from('<i',b,pre+2)[0]

def image_layout(f,path):
    from dyld_rebuild.cache import commands
    rows=[(i,h) for i,(p,h) in enumerate(f.images) if p==path];need(len(rows)==1,'Cache image not unique: '+path);i,h=rows[0];uu=[];secs=[];segs=[]
    for _,cmd,b in commands(f,h):
        if cmd==0x1b:uu.append(b[8:24].hex())
        if cmd!=0x19:continue
        vm,sz=struct.unpack_from('<QQ',b,24);prot=struct.unpack_from('<I',b,60)[0];segs.append((vm,sz,prot));n=struct.unpack_from('<I',b,64)[0];need(len(b)==72+n*80,'Invalid section inventory')
        for j in range(n):
            s=b[72+j*80:152+j*80];a,z=struct.unpack_from('<QQ',s,32);flags=struct.unpack_from('<I',s,64)[0];secs.append({'name':s[:16].split(b'\0')[0].decode('ascii'),'seg':s[16:32].split(b'\0')[0].decode('ascii'),'va':a,'size':z,'flags':flags})
    need(len(uu)==1,'Image UUID missing');return i,h,uu[0],secs,segs

def verify_output(repo,source,source_main,output,candidate,rec):
    sys.path.insert(0,str(repo/'tools/shared-cache/src'))
    from dyld_rebuild.cache import CacheFamily,interpose_sections
    from dyld_rebuild.candidate import CandidateFamily
    from dyld_rebuild.cache_exports import FinalGraph
    from dyld_rebuild.provider_layout import Provider
    from dyld_rebuild.patches import PatchTableV4
    from dyld_rebuild.slides import family_slides,pointer_at
    from dyld_rebuild.codesign import inspect as verify_signature
    prov=json.loads((output/'provider-provenance.json').read_text());build=json.loads((output/'build.json').read_text());expected={'gg-metal-abi':'/'+REL}
    need(prov['build']=='26B131' and build['build']=='26B131' and build['providers']==expected,'Wrong candidate build/provider scope')
    need(set(prov['provider_sources'])==set(expected),'Unexpected providers in output');ps=prov['provider_sources']['gg-metal-abi'];need(ps['sha256']==CANDIDATE_SHA and ps['install_path']=='/'+REL and ps['origin']=='file','Candidate provenance differs')
    need([s.lstrip('/') for s in (output/'retired-roots.txt').read_text().splitlines() if s]==[REL],'Unexpected retirement scope')
    need(build.get('prebuilt_loaders') is False and build.get('native_acceptance')=='OPEN','Unexpected upstream acceptance claim/loader mode')
    src=CacheFamily(source_main);f=None
    try:
        need(src.main.data[88:104].hex()==WITNESS['cache_uuid'] and len(src.images)==WITNESS['images'],'Source cache identity differs')
        f=CandidateFamily(output/BASE,image_count=build['images'],subcache_count=build['cache_files']-1)
        need(f.main.data[88:104].hex()!=WITNESS['cache_uuid'],'Output did not change native cache identity')
        need(f.images[:len(src.images)]==src.images and len(f.images)==len(src.images)+1,'Original cache image identities/addresses changed or duplicate providers')
        need(f.images[-1][0]=='/'+REL,'Wrong added provider')
        mi,mh,mu,_,_=image_layout(f,METAL);need(mu==WITNESS['metal_uuid'],'Metal UUID changed')
        _,ah,au,asecs,asegs=image_layout(f,'/'+REL)
        need(not any(s['size'] and (s['flags']&255 in (9,10,17,18,19,20,21,22) or s['name'] in ('__objc_nlclslist','__objc_nlcatlist','__interpose')) for s in asecs),'Provider has unexpected initializers/TLV/interpose')
        need(not interpose_sections(f),'Final cache contains ignored interpose entries')
        graph=FinalGraph(f,{})
        def addr(path,sym,base):
            x=graph.resolve(path,sym);need(x['status']=='resolved' and x['provider']==path and x['kind']=='regular' and not x['resolver'] and not x['function_variant'],'Export not an ordinary local function: '+sym);return base+int(x['input_offset'],16)
        hooks={s:addr('/'+REL,k,ah) for s,k in HOOKS.items()};originals={s:addr(METAL,s,mh) for s in HOOKS}
        need(all(any(v<=x<v+z and prot&4 for v,z,prot in asegs) for x in hooks.values()),'Adapter export is not executable code')
        patch_addr,patch_size=struct.unpack_from('<QQ',f.main.data,152);need(0<patch_size<=LIMIT,'Invalid output patch table')
        pt=PatchTableV4(f.read(patch_addr,patch_size),patch_addr,f.images,f.main.mappings[0].address)
        uses={(r['symbol'],r['location']):r for r in pt.image_uses(mi) if r['symbol'] in HOOKS}
        slides=family_slides(f);rows=[]
        for old in WITNESS['uses']:
            key=old['symbol'],old['location'];row=uses.get(key);need(row is not None,'Original patch location absent in output')
            need(all(row[k]==old[k] for k in ('kind','client','weak_import','addend','high8','implementation')),'Original patch contract differs')
            need(row['implementation']==originals[key[0]],'Original export address differs')
            actual=pointer_at(slides,key[1])[3]['target'];verify_patch_value(row,actual,hooks[key[0]]);rows.append({'symbol':key[0],'location':hex(key[1]),'target':hex(actual),'original':hex(originals[key[0]])})
        p=Provider('gg-metal-abi',candidate.read_bytes(),'/'+REL);own=[]
        for s,slots in WITNESS['callthrough_source_binds'].items():
            need(slots,'No source callthrough slot')
            for a in slots:
                need(p.reader.binds.get(a,{}).get('symbol')==s,'Callthrough source differs');slot=ah+a-p.base;got=pointer_at(slides,slot)[3]['target'];need(got==originals[s] and got!=hooks[s],'Adapter callthrough recurses or does not reach Metal: '+s);own.append({'symbol':s,'slot':hex(slot),'target':hex(got)})
        _,rh,ru,rsecs,_=image_layout(f,RB);need(ru==WITNESS['renderbox']['uuid'],'RenderBox UUID differs');text=[s for s in rsecs if s['seg']=='__TEXT' and s['name']=='__text'];need(len(text)==1,'RenderBox __text ambiguous');t=text[0]
        need(digest_bytes(f.read(t['va'],t['size']))==WITNESS['renderbox']['text_sha256'],'RenderBox executable code changed')
        rb=[]
        for w in WITNESS['renderbox']['witnesses']:
            need(w['kind']=='via_patchable_stub','Unexpected old witness kind');pc=int(w['pc'],16);stub=int(w['target'],16);s=w['symbol'];need(t['va']<=pc< t['va']+t['size'],'RenderBox callsite outside text');need(call_target(pc,f.read(pc,5))==stub,'RenderBox call target differs');need(any(q['flags']&255==8 and q['va']<=stub<q['va']+q['size'] for q in rsecs),'RenderBox stub outside stub section')
            # Six-byte stubs can end exactly at the section end; read the
            # prefix first, then only the actual instruction extent.
            first=f.read(stub,6);raw=f.read(stub,10) if first.startswith(b'\xf3\x0f\x1e\xfa') else first
            slot=stub_slot(stub,raw);need((s,slot) in uses and pointer_at(slides,slot)[3]['target']==hooks[s],'RenderBox actual route does not reach adapter');rb.append({'symbol':s,'pc':hex(pc),'stub':hex(stub),'slot':hex(slot),'target':hex(hooks[s])})
        need(len(rows)==len(WITNESS['uses'])==24 and len(own)==2 and len(rb)==2,'Incomplete differential readback')
        sigs={}
        for file in f.files:
            say('Verify final cache pages',file.path.name)
            sigs[file.path.name]=verify_signature(file.data,verify_pages=True)
        expected_files={x.path.name for x in f.files}|{BASE+'.map',BASE+'.atlas'};need({p.name for p in output.glob(BASE+'*')}==expected_files,'Unexpected cache family inventory')
        rec['readback']={'cache_uuid_before':WITNESS['cache_uuid'],'cache_uuid_after':f.main.data[88:104].hex(),'images_before':len(src.images),'images_after':len(f.images),'adapter_uuid':au,'patch_slots':rows,'own_original_slots':own,'renderbox_routes':rb,'signatures':sigs,'original_image_addresses_preserved':True,'native_acceptance':False}
    finally:
        if f is not None:f.close()
        src.close()
    rec['family_files']={p.name:{'bytes':p.stat().st_size,'sha256':sha(p)} for p in sorted(output.iterdir()) if p.is_file() and not p.is_symlink()}


def build_candidate(root,out,repo,system,data,osroot,approot,candidate,run,rec):
    selection_path=out/'feature.json';save(selection_path,{'providers':{'gg-metal-abi':'/'+REL},'sources':{'gg-metal-abi':{'path':str(candidate),'sha256':CANDIDATE_SHA}}})
    work=out/'work';family=out/'family';tmp=out/'scratch';tmp.mkdir();need(shutil.disk_usage(out).free>=38_000_000_000,'Upstream builder needs 38 GB free on iMac workspace volume')
    env={k:v for k,v in os.environ.items() if not k.startswith(('SHARED_CACHE_','CACHE_TOOLCHAIN','PYTHON','DYLD_'))};env.update(PATH='/opt/local/bin:/usr/bin:/bin:/usr/sbin:/sbin',TMPDIR=str(tmp),PYTHONDONTWRITEBYTECODE='1',GG_BUILD_MISSING_HOST_TOOLS='1')
    env.update(DEVELOPER_DIR=rec['host_preflight']['developer_dir'],SHARED_CACHE_DISASM=rec['host_preflight']['decoder'])
    # No prebuilt loader sets: exactly the upstream-supported JIT loader mode.
    # Preserve the source cache's Swift entries; do not add a different catalog.
    argv=[sys.executable,'-I','-B','-u',str(repo/'tools/shared-cache/make'),'--system',str(system),'--os',str(osroot),'--app',str(approot),'--data',str(data),'--features',str(selection_path),'--no-swift-catalog','--no-prebuilt-loaders','--work',str(work),'--output',str(family),'--keep-work','--developer-build']
    rec['builder']={'argv':argv,'mode':'isolated single provider; source Swift metadata retained; JIT loaders; no active writes','space_before':shutil.disk_usage(out).free,'mode_extension':'local addition-only producer delta; build two missing host serializers only after admission'}
    save(out/'Result.json',rec);say('Build isolated cache now. No target write. Full builder log:',out/'build.log')
    awake=None
    try:
        if Path('/usr/bin/caffeinate').is_file():awake=sp.Popen(['/usr/bin/caffeinate','-dims','-w',str(os.getpid())],stdout=sp.DEVNULL,stderr=sp.DEVNULL)
        with (out/'build.log').open('wb') as log:
            proc=sp.Popen(argv,stdout=sp.PIPE,stderr=sp.STDOUT,env=env,start_new_session=True)
            try:
                for line in iter(proc.stdout.readline,b''):
                    log.write(line);log.flush();print(line.decode(errors='replace').rstrip(),flush=True)
                code=proc.wait()
            except BaseException:
                import signal
                if proc.poll() is None:os.killpg(proc.pid,signal.SIGINT)
                try:proc.wait(timeout=20)
                except sp.TimeoutExpired:os.killpg(proc.pid,signal.SIGKILL);proc.wait()
                raise
        rec['builder']['exit']=code;need(code==0,'Upstream builder refused: see build.log and retained stage logs')
    finally:
        if awake is not None:awake.terminate();awake.wait()
    need(sha(candidate)==CANDIDATE_SHA,'Candidate changed while building');rec['status']='GG_E_R7R4_CACHE_BUILT_READBACK_PENDING';save(out/'Result.json',rec)
    verify_output(repo,osroot,osroot/'System/Library/dyld'/BASE,family,candidate,rec)
    # Keep compact build provenance and exact verification receipt; use the
    # upstream cleanup function only after independent readback succeeds.
    sys.path.insert(0,str(repo/'tools/shared-cache/src'));from dyld_rebuild import disk_guard
    disk_guard.remove_intermediates(work)
    rec['status']='GG_E_R7R4_ISOLATED_CACHE_VERIFIED';rec['space_after']=shutil.disk_usage(out).free


def bundle_report(out,desk,rec):
    host=out/'host-tools'/'LocalHostTools.json'
    if host.is_file():rec['local_host_tools']=json.loads(host.read_text())
    save(out/'Result.json',rec);dest=desk/(out.name+'.tar.gz');tmp=dest.with_name(dest.name+'.partial')
    with tarfile.open(tmp,'x:gz') as t:
        for p in sorted(out.iterdir()):
            if p.is_file() and p.suffix in ('.json','.log') and not p.is_symlink():t.add(p,arcname=p.name,recursive=False)
        # Include only bounded text diagnostics, never the Apple-derived cache,
        # source binaries, private provider code or full disassembly.
        work=out/'work'/'build'
        if rec['status']!='GG_E_R7R4_ISOLATED_CACHE_VERIFIED' and work.is_dir():
            for p in sorted(work.rglob('*.log')):
                if p.is_file() and not p.is_symlink() and p.stat().st_size<=2*1024**2:t.add(p,arcname='builder-logs/'+str(p.relative_to(work)),recursive=False)
    with gzip.open(tmp,'rb') as f:
        while f.read(1<<20):pass
    with tarfile.open(tmp,'r:gz') as t:need(json.load(t.extractfile('Result.json'))['status']==rec['status'],'Receipt readback differs')
    tmp.rename(dest);say(rec['status']);say('Raport:',dest);say('Target writes 0; candidate only, DO NOT BOOT');sp.run(['/usr/bin/open','-R',str(dest)],check=False)


def main(args):
    need(args.build_only_missing_tools,'Use --build-only-missing-tools; explicitly authorizes only the two missing host serializers');need(sys.platform=='darwin' and os.geteuid()!=0,'Run without sudo on iMac macOS');root=Path.home()/'Desktop'/'Golden';need(root.is_dir(),'Golden workspace absent')
    desk=root.parent;out=root/(ID+'-'+datetime.datetime.now().strftime('%Y%m%d-%H%M%S')+'-'+str(os.getpid()));out.mkdir(mode=0o700)
    rec={'id':ID,'contract':'GG-ARCH-2.3 + E0','canonical_commit':HEAD,'status':'HOLD','production_eligible':False,'target_writes':0,'Apple_binary_writes':0,'PSP_writes':0,'OCLP_writes':0,'EFI_writes':0,'snapshot_writes':0,'recompiled_adapter':False,'commands':[],'warnings':[],'history_preflight':{'R7R2R4_receipt_sha256':'f2629653066ec2a84d0050700e18140818db612e5c02c3660f8016370981c5cd','R7R1_receipt_sha256':'c8c174fb4838787094a31d58baf83715866ab2df74410a82fe507981f3fce227','Golden10_p54':'not_for_dyld_shared_cache input already fixed','Golden5_pp58_59':'no mixed linker eligibility repeat','Golden7_pp97_99':'private direct Metal probe not proof of natural native route; no IOAccelerator startup hook','Golden6_p102_GG_I07':'native cache identity must be reconciled, AOT selective; not live native cache regeneration','upstream_precedent':REF+':patches/golden-gate-shared-cache-install/README.md','previous_8_tests':'reused, no rerun','R7R3R4_receipt_sha256':'c756a792bfe0bc1dc616ba863e21023a5ddf84a3c4e6631c22617169cb4ae241','R7R3R4':'8218 extra files, no candidates; no repeat of 463278-file inventory/342 archives/63 failed manifest lookups','Golden9_R4_R8':'assembled original native cache from existing Cryptex; no evidence of fold-in toolchain build','upstream_actual_contract':'run_metadata.py requires exactly one new protocol; objc_emit.py requires >=1 replacement; addition-only support is a private, narrowly scoped delta','R7R2R4':'43/43 imports, 24 patch sites, 2 RenderBox stub calls; input verification reused'},'activation_blockers':['New native cache UUID and GG-I07 runtime/IF/stub/AOT reconciliation','Existing HAO disk copy of libGGMetalABI would shadow cache provider; exact reversible HAO-only retirement and single-instance verification required','Installing a derived OS Cryptex/cache requires explicit architecture decision, full recovery plan and target verification','Physical SecurityAgent/login, Intel/NVIDIA, nongraphics and Kepler AIR remain unvalidated']}
    run=Run(out,rec);target=None;protected_before=None;before=None
    try:
        need(shutil.disk_usage(out).free>=55_000_000_000,'Need 55 GB free on iMac workspace for 38 GB cache budget and local host tools')
        candidate=secure_rel(root,CANDIDATE_DIR+'/libGGMetalABI.dylib');need(sha(candidate)==CANDIDATE_SHA,'Verified R7R2R3 candidate absent or changed; no recompile');run.cmd('/usr/bin/codesign','--verify','--strict',candidate)
        rec['candidate']={'path':str(candidate),'sha256':CANDIDATE_SHA,'cache_only':True,'supersedes_candidate':'R7R2R4 input only; no active recipe changed'}
        target=run.target();rec['target']=target
        system=run.volume(target['system'],SYS);data=run.volume(target['data'],DATA);need(version(system)=='26B131','Wrong target build')
        before=selection(run.pl(D,'apfs','listSnapshots',target['system'],'-plist'));need(before[0]==SNAP,'Selected snapshot differs from verified R7R1 transaction; no deployment')
        def verify_protected():
            observed={k:sha(secure_rel(system,k)) for k in PROTECTED};need(observed==PROTECTED,'Protected component differs: '+str([k for k in PROTECTED if observed[k]!=PROTECTED[k]]));need(sha(secure_rel(system,REL))==ORIGINAL_ABI,'Active HAO converter differs from R7R1');return observed
        protected_before=verify_protected();rec['protected_before']=protected_before;rec['selected_snapshot_before']=before[0];say('Verified Build E and R7R1; 11 protected components unchanged')
        repo=checkout(root,out,run);rec['upstream']={'commit':REF,'tree':TREE,'path':str(repo),'original_checkouts_unchanged':True};candidate_preflight(repo,candidate,rec)
        # Preserve source DMGs; they are the exact R4 inputs used by R12R3 and
        # R7R2R4. Pin these large inputs once before mounting them read-only.
        images={}
        for n,(size,h) in DMGS.items():
            p=secure_rel(root,OS_SUBDIR+'/'+n);need(p.stat().st_size==size,'Cryptex length differs: '+n);say('Verify R4 Cryptex input',n);need(sha(p)==h,'Cryptex input SHA differs: '+n);images[n]=p
        rec['cryptex_sources']={n:{'path':str(p),'sha256':DMGS[n][1],'bytes':DMGS[n][0]} for n,p in images.items()}
        osroot=run.image(images['os.dmg']);approot=run.image(images['app.dmg']);need(source_cache_id(osroot/'System/Library/dyld'/BASE)==WITNESS['cache_uuid'],'R4 native cache UUID differs from physical evidence')
        # Preflight the exact source inventory required by the builder before
        # any expensive generation. Its signed pages are verified by producer.
        basepath=osroot/'System/Library/dyld';need(all((basepath/(BASE+s)).is_file() for s in ('.map','.atlas')),'Required source cache sidecars absent')
        say('Single-provider metadata preflight passed. No inventory or release download. Build host writers only if structural/metadata/patch admission succeeds.')
        build_candidate(root,out,repo,system,data,osroot,approot,candidate,run,rec)
    except (Exception,KeyboardInterrupt) as e:
        rec['failure']=str(e) or type(e).__name__;rec['status']='GG_E_R7R4_HOLD';say('HOLD',rec['failure'])
    finally:
        if target is not None and protected_before is not None and before is not None:
            try:
                need(run.target()==target,'Target identity changed');after=selection(run.pl(D,'apfs','listSnapshots',target['system'],'-plist'));need(after==before,'Snapshot catalog changed');rec['protected_after']=verify_protected();rec['selected_snapshot_after']=after[0];rec['snapshot_catalog_preserved']=True
            except Exception as e:rec['warnings'].append('Final target witness: '+str(e));rec['status']='GG_E_R7R4_HOLD'
        run.cleanup();rec['next']='Review isolated cache readback and plan exact GG-I07 native-cache dependency reconciliation before any deployment. Do not boot or select a snapshot. All prior physical references preserved.';bundle_report(out,desk,rec)
    return 0 if rec['status']=='GG_E_R7R4_ISOLATED_CACHE_VERIFIED' else 2


def selftest():
    def expect_refuse(fn):
        try:fn()
        except RuntimeError:return
        raise AssertionError('Expected refusal')
    for leaf,(_,pairs) in PATCHES.items():
        assert len(pairs)>=1
        for a,b in pairs:
            # Exact matching, duplicate and absent anchors. Actual fragments are
            # exercised in syntactically valid synthetic functions.
            fixture='def stage():\n'+a+'\n'
            if leaf=='producer.py':fixture="def stage():\n"+a+"  preparation_sha256='pin')\n"
            changed=exact_edit(fixture,[(a,b)]);assert b in changed
            expect_refuse(lambda:exact_edit(fixture+fixture,[(a,b)]))
            expect_refuse(lambda:exact_edit('pass\n',[(a,b)]))
    # Test the zero-protocol guard in the actual replacement fragment, preserving
    # the original one-protocol branch and rejecting ambiguous/new definitions.
    a,b=PATCHES['run_metadata.py'][1][0]
    ns={'require':need};exec('def gate(missing,inventory,plan):\n'+b+'\n',ns)
    gate=ns['gate'];inv={'protocols':[],'classes':[],'categories':[]};plan={'path_trie':{'replacements':[]}}
    gate({'protocols':[]},inv,plan);gate({'protocols':['P']},inv,plan)
    expect_refuse(lambda:gate({'protocols':['P','Q']},inv,plan))
    expect_refuse(lambda:gate({'protocols':[]},dict(inv,classes=['C']),plan))
    expect_refuse(lambda:gate({'protocols':[]},inv,{'path_trie':{'replacements':['X']}}))
    a,b=PATCHES['objc_emit.py'][1][0];ns={'require':need};exec('def gate(new_names,rows_by_name,aliases):\n'+b+'\n',ns)
    assert ns['gate']([],{}, {})=={};expect_refuse(lambda:ns['gate']([],{'P':1},{}));ns['gate'](['P'],{'P':1},{})
    a,b=PATCHES['objc_emit.py'][1][1];ns={'require':need};exec('def gate(replaced,inventory,transfer):\n'+b+'\n',ns)
    assert ns['gate']([],inv,{'incoming':[]})['groups']==[];expect_refuse(lambda:ns['gate']([],dict(inv,categories=['cat']),{'incoming':[]}));ns['gate'](['X'],inv,{'incoming':[]})
    compile(HOST_MODULE,'host-module','exec')
    assert len(WITNESS['uses'])==24 and len(PROTECTED)==11
    print('PASS: exact source anchors/refusals, zero/one protocol cases, zero-replacement scope, host module syntax, reused transaction witnesses. macOS build NOT executed here.')

if __name__=='__main__':
    p=argparse.ArgumentParser();p.add_argument('--self-test',action='store_true');p.add_argument('--build-only-missing-tools',action='store_true');args=p.parse_args()
    if args.self_test:selftest()
    else:sys.exit(main(args))

GG_R7R3_PY

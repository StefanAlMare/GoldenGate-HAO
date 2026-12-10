#!/bin/bash
# GG-ARCH-2.3 / E0. Read-only target; private Cryptex candidate only.
set -euo pipefail
umask 077
if [[ "${1:-}" == --self-test ]]; then
  PY="$(command -v python3)"
  LAUNCH=("$PY")
else
  PY=/opt/local/bin/python3.14
  [[ -x "$PY" ]] || PY=/opt/local/bin/python3
  [[ -x "$PY" ]] || { echo 'GG HOLD: MacPorts Python indisponibil.' >&2; exit 69; }
  LAUNCH=("$PY")
  if [[ "${1:-}" == --prepare-cryptex ]]; then
    # Authorization is only for a new local scratch APFS image, not the USB.
    LAUNCH=(/usr/bin/sudo "$PY")
  fi
fi
exec "${LAUNCH[@]}" -I -B -u - "$@" <<'GG_R7R5_PY'
import argparse, contextlib, datetime, gzip, hashlib, json, os, plistlib, re, shutil, stat, struct, subprocess as sp, sys, tarfile, tempfile, urllib.request
from pathlib import Path, PurePosixPath

ID = 'GG-E-R7R5-CACHE-RECONCILE'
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
            rows=self.pl(H,'attach','-readonly','-nobrowse','-owners','on','-plist',path).get('system-entities',[])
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




W_JSON = '{"receipt_archive_sha256":"1b8af6bd3b03f6041361a29c1cb4d6f04c74e9b831c3cfcffc63c8179e2dfb75","receipt_status":"GG_E_R7R4R1_ISOLATED_CACHE_VERIFIED","family_path":"GG-E-R7R4R1-ASSEMBLY-RESUME-20261203-201331-67868/family","family_files":{"build.json":{"bytes":13502,"sha256":"a24598add7c507f48029f1a8f01ee5e443b43291a04067ef4fd92783798cf531"},"dyld_shared_cache_x86_64":{"bytes":921649152,"sha256":"c426466ef536aa9746e0c767163c1ad2ffea5811acab0c401c1be323e29581bf"},"dyld_shared_cache_x86_64.01":{"bytes":1015922688,"sha256":"6de7a4832bb570a279708e9cf28189572c7f7fd5e24f1b66d9460f2caa025a41"},"dyld_shared_cache_x86_64.02":{"bytes":994820096,"sha256":"8eb982bb274d6ba908c249e9f7338bebb0c211a153b654ceb86e2fae0afe3df2"},"dyld_shared_cache_x86_64.03":{"bytes":948043776,"sha256":"1663526719df22e714d474397bdcdb6a5a9d310db09028dadf7ea7e115bad83b"},"dyld_shared_cache_x86_64.04":{"bytes":895401984,"sha256":"01253350b3cd99dee2725457d9f304786d5130355f79fe8b5a3ba5913993715d"},"dyld_shared_cache_x86_64.05":{"bytes":1050001408,"sha256":"f6177f0292b27611581a0ce5673969d7b513b78f37ed2c9e8a40ae9336f418be"},"dyld_shared_cache_x86_64.06":{"bytes":1076133888,"sha256":"556efd8a514acc27b91f962f9538324f3d232be03889285028004d6f8848a675"},"dyld_shared_cache_x86_64.07":{"bytes":704512,"sha256":"e970efef136223f58e6d0c4b6f7bf85ff7dc76962c94ae1e683aedabe073d6d2"},"dyld_shared_cache_x86_64.08":{"bytes":458481664,"sha256":"bc91de8d51b3ed5fbc250af19eb62aec34936cd38730549e086a8adc300766da"},"dyld_shared_cache_x86_64.atlas":{"bytes":2081959,"sha256":"9c8bd04a30c6596e0fcd2e119d743729ac798b2ecc0d3fc7219333eea7b9fa07"},"dyld_shared_cache_x86_64.map":{"bytes":1266966,"sha256":"7ae3034b4c31b7c574bbb77904906b56336a99ba8c3e126ba2b67a227cabbf77"},"optimizations.json":{"bytes":5146,"sha256":"b5e2be05aab77b457b68ecd82044179c1bcd303d2d84b4c20db98cbdf079c93c"},"provider-provenance.json":{"bytes":375,"sha256":"6954f38770be705a65e2597a6b7f2ad2c8077ec222a9c938bde52505aeec31ba"},"retired-roots.txt":{"bytes":32,"sha256":"7f2376185a3df0986ae9a2f5dc350f369dc3241b7116e1bd2941ee02f338630f"}},"protected":{"usr/lib/hao/libhao.dylib":"4a05c081f726630693ba7da9615043d2bf8f9d7c59d0de6ab97292c07cd6d620","usr/lib/hao/libhao_identity.dylib":"f476cd2a811a0a87f85cf0097118d58e31eb6630c85c919b40aa1029c774522b","usr/lib/hao/libGGMetalABIIngress.dylib":"97fe0a540ffe7b5dc5f7b0d41377d287cbf98ff72ff00405bf8be5a21d0a4ef7","usr/lib/dss_shim.dylib":"95be6e60f42873f4e666d6c75dbc1db02524efd17d6c6462ea0ec2f18f46c80d","usr/lib/dyld":"2fc4e0d5fe06b1b3cdbdf9337bc1fe3588f3367a2d22d97bfc99655b587b9d04","System/Library/PrivateFrameworks/SkyLight.framework/Versions/A/Resources/WindowServer":"2914fa4b03a5d35bf2790a4f479cbe07f8eaf9786796ff5ea2026ed9d9e1b932","System/Library/PrivateFrameworks/MTLCompiler.framework/Versions/3802/Libraries/libMTL3802DriverCompat.dylib":"7414df0982cc32d0dd8451524f0363a624f803ec71cfd884807f0409665c199a","System/Library/Extensions/AppleIntelHD4000GraphicsMTLDriver.bundle/Contents/MacOS/AppleIntelHD4000GraphicsMTLDriver":"da6b05f5ae9737524a5a91de90996b07cc6aad747489593fa17b04916c7ebda0","System/Library/Extensions/GeForceMTLDriver.bundle/Contents/MacOS/GeForceMTLDriver":"ef7b365bd3e65e502b93b8bb87679bff38f60c46fd66f45c95c230b46008204d","System/Library/Extensions/GeForceAIRPlugin.bundle/Contents/MacOS/GeForceAIRPlugin":"bcb45dc429a7632a0496b4d9f6f2d8df20f170ff1481a0a67979a9ad266d123e","System/Library/Extensions/GeForceAIRPlugin.bundle/Contents/MacOS/GeForceAIRPlugin_real.dylib":"062ce12e7f293136882eb98a50e450057d5d138d7d72410f0c568f793382cb62"},"snapshot":"4FFA8E76-B054-4654-873A-67DC31C7E305","old_cache":"262fa161f25b34f2b18bc7ed4369d620","new_cache":"8b9def43660a3542b571a0fc6927bd84","old_images":3945,"new_images":3946,"provider_uuid":"bac8cc00a717302dbe1280dcc1524b96","patch_slots":[{"symbol":"_MTLCopyAllDevices","location":"0x7ffa405dc638","target":"0x7ff82804dc30","original":"0x7ff817611631"},{"symbol":"_MTLCreateSystemDefaultDevice","location":"0x7ffa405dc640","target":"0x7ff82804db50","original":"0x7ff817627824"},{"symbol":"_MTLCopyAllDevices","location":"0x7ff840020a40","target":"0x7ff82804dc30","original":"0x7ff817611631"},{"symbol":"_MTLCopyAllDevices","location":"0x7ff840020a48","target":"0x7ff82804dc30","original":"0x7ff817611631"},{"symbol":"_MTLCopyAllDevices","location":"0x7ff940025208","target":"0x7ff82804dc30","original":"0x7ff817611631"},{"symbol":"_MTLCopyAllDevices","location":"0x7ffa40020be0","target":"0x7ff82804dc30","original":"0x7ff817611631"},{"symbol":"_MTLCopyAllDevices","location":"0x7ffb40021410","target":"0x7ff82804dc30","original":"0x7ff817611631"},{"symbol":"_MTLCopyAllDevices","location":"0x7ffc4001dcd8","target":"0x7ff82804dc30","original":"0x7ff817611631"},{"symbol":"_MTLCopyAllDevices","location":"0x7ffc4001dce0","target":"0x7ff82804dc30","original":"0x7ff817611631"},{"symbol":"_MTLCopyAllDevices","location":"0x7ffd4001e6c8","target":"0x7ff82804dc30","original":"0x7ff817611631"},{"symbol":"_MTLCopyAllDevices","location":"0x7ffd4001e6d0","target":"0x7ff82804dc30","original":"0x7ff817611631"},{"symbol":"_MTLCopyAllDevices","location":"0x7ffe40017bf0","target":"0x7ff82804dc30","original":"0x7ff817611631"},{"symbol":"_MTLCreateSystemDefaultDevice","location":"0x7ff840020a60","target":"0x7ff82804db50","original":"0x7ff817627824"},{"symbol":"_MTLCreateSystemDefaultDevice","location":"0x7ff840020a68","target":"0x7ff82804db50","original":"0x7ff817627824"},{"symbol":"_MTLCreateSystemDefaultDevice","location":"0x7ff940025210","target":"0x7ff82804db50","original":"0x7ff817627824"},{"symbol":"_MTLCreateSystemDefaultDevice","location":"0x7ff940025218","target":"0x7ff82804db50","original":"0x7ff817627824"},{"symbol":"_MTLCreateSystemDefaultDevice","location":"0x7ffa40020bf0","target":"0x7ff82804db50","original":"0x7ff817627824"},{"symbol":"_MTLCreateSystemDefaultDevice","location":"0x7ffa40020bf8","target":"0x7ff82804db50","original":"0x7ff817627824"},{"symbol":"_MTLCreateSystemDefaultDevice","location":"0x7ffb40021420","target":"0x7ff82804db50","original":"0x7ff817627824"},{"symbol":"_MTLCreateSystemDefaultDevice","location":"0x7ffc4001dd00","target":"0x7ff82804db50","original":"0x7ff817627824"},{"symbol":"_MTLCreateSystemDefaultDevice","location":"0x7ffc4001dd08","target":"0x7ff82804db50","original":"0x7ff817627824"},{"symbol":"_MTLCreateSystemDefaultDevice","location":"0x7ffd4001e6e8","target":"0x7ff82804db50","original":"0x7ff817627824"},{"symbol":"_MTLCreateSystemDefaultDevice","location":"0x7ffd4001e6f0","target":"0x7ff82804db50","original":"0x7ff817627824"},{"symbol":"_MTLCreateSystemDefaultDevice","location":"0x7ffe40017c08","target":"0x7ff82804db50","original":"0x7ff817627824"}],"own_original_slots":[{"symbol":"_MTLCreateSystemDefaultDevice","slot":"0x7ff828050098","target":"0x7ff817627824"},{"symbol":"_MTLCopyAllDevices","slot":"0x7ff828050090","target":"0x7ff817611631"}],"renderbox_routes":[{"symbol":"_MTLCopyAllDevices","pc":"0x7ff81a11dda1","stub":"0x7ff81a287a82","slot":"0x7ff840020a40","target":"0x7ff82804dc30"},{"symbol":"_MTLCreateSystemDefaultDevice","pc":"0x7ff81a11e0f7","stub":"0x7ff81a287a88","slot":"0x7ff840020a68","target":"0x7ff82804db50"}],"source_tree":"GG-E-R7R4-LOCAL-CACHE-BUILD-20261203-194509-66656/producer"}'
PINS_JSON = '{"generated.lock":"070e76a74e4cbf8fc5363ce714db7516f5e0c13d","tools/hao_catalog_gate.py":"aa74a8b0455c6709d40709c154a63fc50e4ded92","tools/hao_fat.py":"6c8a568110911c4d2bcadcdd96bf234b7b0dee9b","tools/hao_ifunit.py":"c79a961735bbbd4c9feeeee7e839d5224eda6640","tools/hao_macho.py":"9e613ee33f513ade5e6c9d9014cc5badfe99dffc","tools/value-contracts/optional-data-26A428.json":"511b335fb965513510008b8f1be2aea2fac3c188","tools/value-contracts/optional-data-26B131-7c4bc5cb.json":"d920f2d51b53aeb691b8653c2797b75a44eac303","tools/value-contracts/optional-data-26B131-b3c88154.json":"d39bc67909eb5b9e522a20658139d24f284630b9","tools/value-contracts/optional-data-26B131.json":"2d27a66950bfe2751f91dc4c4fa58a5c84b0a2e0"}'

import ast, pwd, traceback
W = json.loads(W_JSON)
RUNTIME_PINS = json.loads(PINS_JSON)
RTREF='5277488223fffc73a5a88ccdbd0d2121ad4150a2'
PB='4520424B-43D7-4A07-B659-58025D3D2237'
R2='GoldenGate-BuildE-R0/R2-Foundation-20261202-155003-39289'
CRYPTEX_SRC='patches/golden-gate-userspace/src/cryptex.py'
FOLD_SRC='patches/golden-gate-shared-cache/src/fold.py'
SWIFT_SRC='patches/golden-gate-userspace/src/swift_refs.py'
SOURCE_PINS={CRYPTEX_SRC:'b2a5822b5b9e076c79130434430debaaf0209a91',FOLD_SRC:'90f4cb3834e76b7a2c8fee3485b8a55457d7a05b',SWIFT_SRC:'4d8b4216913fc28b8e5170b40409513cb9bafa57'}
FAMILY_PREFIX=BASE
SOURCE_UUID=W['old_cache']
CANDIDATE_UUID=W['new_cache']

def blob_id(b):return hashlib.sha1(b'blob '+str(len(b)).encode()+b'\0'+b).hexdigest()

def validate_family(family):
    need(family.is_dir() and not family.is_symlink(),'Missing prior verified family')
    expected=W['family_files']
    need({p.name for p in family.iterdir()}==set(expected),'Unexpected files in verified family')
    for n,v in expected.items():
        f=secure_rel(family,n);need(f.stat().st_size==v['bytes'] and sha(f)==v['sha256'],'Candidate family drift: '+n)
    need(source_cache_id(family/BASE)==CANDIDATE_UUID,'Candidate UUID differs')
    return {n:v for n,v in expected.items() if n.startswith(BASE)}

def pinned_source(repo,rel,pin,ref,upstream,roots):
    # Reuse actual source files first, then git objects; only tiny missing source
    # files may be retrieved from the exact public commit, never a new runtime.
    for root in roots:
        q=root/rel
        try:
            if q.is_file() and q.stat().st_size<=8*1024**2:
                b=q.read_bytes()
                if blob_id(b)==pin:return b,'local:'+str(q)
        except OSError:pass
        if (root/'.git').exists():
            try:
                cp=sp.run([GIT,'-C',str(root),'show',ref+':'+rel],capture_output=True,timeout=20)
                if cp.returncode==0 and blob_id(cp.stdout)==pin:return cp.stdout,'git:'+str(root)
            except (OSError,sp.TimeoutExpired):pass
    # Pinned source recovery, not an artifact download/rebuild.
    url=f'https://raw.githubusercontent.com/{upstream}/{ref}/{rel}'
    q=sp.run(['/usr/bin/curl','-fLsS','--connect-timeout','10','--max-time','60',url],capture_output=True,timeout=65)
    need(q.returncode==0 and blob_id(q.stdout)==pin,'Exact source unavailable: '+rel)
    return q.stdout,'exact-upstream:'+url

def runtime_roots(root,home):
    choices=[root/'hao-runtime',root/'hao-runtime-mbp91',home/'Desktop/Hao/hao-runtime-main']
    for d in (root,root/R2,root/'GoldenGate-BuildE-R0',home/'Desktop/Hao'):
        if not d.is_dir():continue
        for p in d.iterdir():
            if p.is_dir() and not p.is_symlink() and ('runtime' in p.name.lower() or p.name.lower() in ('sources','source','repos')):
                choices.append(p)
                if p.name.lower() in ('sources','source','repos'):
                    choices.extend(x for x in p.iterdir() if x.is_dir() and 'runtime' in x.name.lower())
    return list(dict.fromkeys(x for x in choices if x.is_dir()))

def setup_runtime_sources(root,home,out,rec):
    rr=runtime_roots(root,home);dst=out/'runtime-oracles';dst.mkdir()
    used={}
    for rel,pin in RUNTIME_PINS.items():
        b,where=pinned_source(None,rel,pin,RTREF,'lythka/hao-runtime',rr)
        q=dst/rel;q.parent.mkdir(parents=True,exist_ok=True);q.write_bytes(b);used[rel]={'git_blob':pin,'source':where}
    rec['runtime_source_provenance']=used
    return dst

def digest_range(c,a,n):
    h=hashlib.sha256()
    for off in range(0,n,1<<20):
        k=min(1<<20,n-off);b=c.read_vm(a+off,k);need(len(b)==k,'Short executable section read');h.update(b)
    return h.hexdigest()

def compare_images(old,new,hm):
    need(old.uuid.lower()==SOURCE_UUID and new.uuid.lower()==CANDIDATE_UUID,'Wrong cache pair')
    a=dict(old.paths);b=dict(new.paths)
    need(len(a)==W['old_images'] and len(b)==W['new_images'] and set(b)-set(a)=={'/'+REL} and set(a)<=set(b),'Cache image inventory changed')
    need(new.image('/'+REL).uuid.lower()==W['provider_uuid'],'Folded provider identity differs')
    # Original image LC_UUID, base, full export trie (semantic fallback),
    # dependency ordinals, instruction section layout and executable bytes.
    rows=[];bad=[];nsections=0;nbytes=0;exports=0;semantic=0
    for i,(path,addr) in enumerate(old.paths,1):
        try:
            x=old.image(path);y=new.image(path);need(x and y,'Missing Mach-O image')
            changed=[]
            if x.uuid!=y.uuid or not x.uuid:changed.append('LC_UUID')
            if a[path]!=b[path] or x.base!=y.base:changed.append('base')
            if x.deps!=y.deps or x.id!=y.id or x.rpaths!=y.rpaths:changed.append('dependencies/identity')
            # Exports are image-relative. A different trie encoding is allowed
            # only if the upstream reader yields exactly the same export map.
            tx=x.linkedit(*x.trie) if x.trie else b''
            ty=y.linkedit(*y.trie) if y.trie else b''
            if (x.trie and len(tx)!=x.trie[1]) or (y.trie and len(ty)!=y.trie[1]):changed.append('truncated export trie')
            elif tx!=ty:
                semantic+=1
                if x.exports()!=y.exports():changed.append('exports')
            exports+=1
            # Compare actual instructions, not headers rewritten by the cache builder.
            def code_sections(im):
                return sorted((sg,sn,lo,hi) for lo,hi,sg,sn in im.sects if hi>lo and hm.SECT_INSTR.get(sg+','+sn,False))
            sx,sy=code_sections(x),code_sections(y)
            if sx!=sy:changed.append('instruction section geometry')
            else:
                for sg,sn,lo,hi in sx:
                    h1=digest_range(old,lo,hi-lo);h2=digest_range(new,lo,hi-lo)
                    nsections+=1;nbytes+=hi-lo
                    if h1!=h2:changed.append({'code':sg+','+sn,'address':hex(lo),'bytes':hi-lo,'before':h1,'after':h2})
            if changed:bad.append({'image':path,'changes':changed})
        except Exception as e:bad.append({'image':path,'error':str(e)})
        finally:
            old._img.pop(path,None);new._img.pop(path,None)
        if i%500==0:say('Native differential',i,'/',len(a),'differences',len(bad))
    return {'images':len(a),'added_provider':'/'+REL,'export_checks':exports,'semantic_trie_comparisons':semantic,'instruction_sections':nsections,'instruction_bytes':nbytes,'differences':bad,'pass':not bad}

def inventory_hao(system,data,out,hm,ifmod,old,new,rec):
    root=system/'usr/lib/hao';need(root.is_dir(),'HAO root missing')
    rows={}
    for n in ('install.json','libhao.dylib','libhao_identity.dylib','libhao_swift_compat.dylib','libGGMetalABI.dylib','libGGMetalABIIngress.dylib'):
        q=root/n
        if q.is_file() and not q.is_symlink():
            st=q.stat();rows[n]={'sha256':sha(q),'mode':oct(stat.S_IMODE(st.st_mode)),'bytes':st.st_size}
    need('install.json' in rows,'Installed HAO receipt absent')
    install=json.loads((root/'install.json').read_text())
    ident=install.get('payload',{})
    rec['installed_payload_identity']=ident
    rec['hao_files']=rows
    lib=root/'libhao.dylib';gen=ifmod.macho_uuid(lib)
    # Runtime IFs are per image UUID, not the outer cache UUID. Validate
    # exact installed files, including definitions carrying embedded IF rows.
    unit_dir=root/'if';units=[]
    if unit_dir.exists():
        need(unit_dir.is_dir() and not unit_dir.is_symlink(),'Unsafe IF directory')
        for q in sorted(unit_dir.iterdir()):
            if not q.is_file() or q.is_symlink():continue
            if re.fullmatch(r'[0-9a-f]{32}',q.name):
                u,records=ifmod.read(q.read_bytes(),q.name)
                units.append({'uuid':u,'records':len(records),'sha256':sha(q)})
    oldids={};newids={}
    for c,idx in ((old,oldids),(new,newids)):
        for path,_ in c.paths:
            im=c.image(path)
            if im and im.uuid:idx.setdefault(im.uuid.lower(),[]).append(path)
            c._img.pop(path,None)
    import base64
    defs=[]
    d=root/'definitions'
    if d.exists():
        need(d.is_dir() and not d.is_symlink(),'Unsafe definitions directory')
        for q in sorted(d.iterdir()):
            if not q.is_file() or q.is_symlink() or q.suffix!='.haodefs':continue
            b=q.read_bytes();lines=b.split(b'\n',2)
            need(len(lines)==3 and lines[1].startswith(b'sha256 '),'Malformed definitions header: '+q.name)
            need(lines[1][7:].decode()==hashlib.sha256(lines[2]).hexdigest(),'Definitions checksum mismatch: '+q.name)
            req=[];embedded=[]
            for line in lines[2].decode('ascii').splitlines():
                fields=line.split()
                if not fields or fields[0].startswith('#'):continue
                if fields[0]=='ifunit':
                    need(len(fields)==3,'Malformed embedded IF');u,rr=ifmod.read(base64.b64decode(fields[2],validate=True),fields[1]);embedded.append({'uuid':u,'records':len(rr)})
                elif fields[0]=='require' and len(fields)==4:
                    req.append({'key':fields[1],'image':fields[2],'uuid':fields[3]})
            defs.append({'name':q.name,'sha256':sha(q),'requires':req,'embedded_if':embedded})
    stale=[]
    for u in units+[z for row in defs for z in row['embedded_if']]:
        v=u['uuid'].replace('-','').lower()
        if v in oldids and sorted(oldids[v])!=sorted(newids.get(v,[])):stale.append({'uuid':v,'old':oldids[v],'new':newids.get(v,[])})
        u['cache_images']=newids.get(v,[])
        if v not in oldids and v not in newids:u['scope']='disk-provider-or-unresolved; not accepted as cache match'
    for row in defs:
        for req in row['requires']:
            v=req['uuid'].replace('-','').lower();path=req['image']
            if path in dict(old.paths) and path not in newids.get(v,[]):stale.append(req)
    # Only inventory headers; never pretend these are validated AOT code.
    aot_roots=[root/'aot',data/'private/var/db/hao']
    users=data/'Users'
    if users.is_dir() and not users.is_symlink():
        for u in users.iterdir():
            if u.is_dir() and not u.is_symlink():
                cache=u/'Library/Caches/hao'
                if cache.is_dir() and cache.resolve().is_relative_to(data.resolve()):aot_roots.append(cache)
    aot_counts={'headers':0,'matching_generation':0,'other_generation':0,'unknown':0}
    for d in aot_roots:
        if not d.is_dir() or d.is_symlink():continue
        for dp,dirs,files in os.walk(d,followlinks=False):
            dirs[:]=[n for n in dirs if not (Path(dp)/n).is_symlink()]
            for n in files:
                q=Path(dp)/n
                if not n.endswith('.aot') or q.is_symlink():continue
                with q.open('rb') as f:h=f.read(144)
                aot_counts['headers']+=1
                if len(h)<144 or h[:8]!=b'HAOAOT2\0' or struct.unpack_from('<I',h,8)[0]!=8:aot_counts['unknown']+=1
                elif h[32:48].hex().lower()==gen.lower():aot_counts['matching_generation']+=1
                else:aot_counts['other_generation']+=1
    return {'runtime_generation':gen,'interface_units':units,'definitions':defs,'changed_bindings':stale,'aot_inventory':aot_counts,'aot_policy':'Reuse only after original HAO guest/CPU/format/trust checks; no cache relabel, no host execution of target guest','binding_identity_pass':not stale}

def contract_proof(sources,old,new):
    docs=[]
    for q in sorted((sources/'tools/value-contracts').glob('*.json')):
        j=json.loads(q.read_text());t=j.get('targets',{}).get('x86_64')
        if not t:continue
        target=t.get('cache_uuid','').lower().replace('-','')
        hits=[]
        for path,_ in old.paths:
            im=old.image(path)
            if im and im.uuid and im.uuid.lower()==t.get('image_uuid','').lower().replace('-',''):hits.append(path)
            old._img.pop(path,None)
        checks=[]
        for a in t.get('anchors',[]):
            addr=a['address'];addr=int(addr,0) if isinstance(addr,str) else addr
            size=a['size'];b1=old.read_vm(addr,size);b2=new.read_vm(addr,size)
            checks.append({'role':a['role'],'address':hex(addr),'size':size,'source_matches':len(b1)==size and digest_bytes(b1)==a['sha256'],'candidate_matches':len(b2)==size and digest_bytes(b2)==a['sha256']})
        docs.append({'name':q.name,'source_cache_uuid':target,'images':hits,'anchors':checks,'applicable_source':target==SOURCE_UUID and bool(hits)})
    lock=json.loads((sources/'generated.lock').read_text())
    cache_rows=[{'path':x['path'],'sha256':x['sha256'],'cache_uuid':x['cache_uuid'],'checked_cache_uuids':x.get('checked_cache_uuids',[])} for x in lock['files'] if x.get('input_kind')=='cache']
    # Preserve upstream provenance: NEVER restamp old generated tables.
    return {'contracts':docs,'cache_derived_tables':cache_rows,'upstream_lock_reconciliation_required':any(x['cache_uuid'].lower()!=CANDIDATE_UUID for x in cache_rows),'applicable_anchors_pass':all(all(a['source_matches'] and a['candidate_matches'] for a in x['anchors']) for x in docs if x['applicable_source'])}

def selected_functions(raw,names,extra):
    tree=ast.parse(raw.decode('utf-8'));found={n.name:n for n in tree.body if isinstance(n,ast.FunctionDef) and n.name in names}
    need(set(found)==set(names),'Upstream method set differs')
    namespace=dict(extra)
    exec(compile(ast.Module(body=[found[n] for n in names],type_ignores=[]),'<verified-upstream-methods>','exec'),namespace)
    return namespace

def private_cryptex(run,srcroot,source_image,family,family_rows,repo,out,rec):
    # Use the exact upstream copy, compact, seal and cache replacement functions,
    # never its install/retire functions. The only writable mount belongs to a
    # newly created scratch image.
    need(os.geteuid()==0,'Private Cryptex formatting requires explicit --prepare-cryptex')
    raw={}
    for rel,expected in SOURCE_PINS.items():
        b=(repo/rel).read_bytes();need(blob_id(b)==expected,'Cryptex producer source drift: '+rel);raw[rel]=b
    scratch=out/'cryptex-stage';scratch.mkdir(mode=0o700)
    image=scratch/'os.dmg';need(not image.exists(),'Private image must be fresh')
    # Guard every upstream raw image attach/format against host or target disks.
    # Only scratch images and the exact read-only source are permitted.
    initial={x.get('dev-entry') for row in run.pl(H,'info','-plist').get('images',[]) for x in row.get('system-entities',[])}
    owned={}
    mounts=set()
    image_paths={image.resolve(),image.with_name('os.built.dmg').resolve()}
    def guardpath(v):
        q=Path(v).resolve();return any(q==m or q.is_relative_to(m) for m in mounts)
    def upstream_run(*args,output=False):
        a=list(map(str,args));cmd=Path(a[0]).name
        if cmd=='hdiutil':
            op=a[1]
            if op=='attach':
                img=Path(a[-1]).resolve();need(img in image_paths,'Refusing nonprivate attach')
                info=run.pl(H,*a[1:]);entities=info.get('system-entities',[])
                devs={e.get('dev-entry') for e in entities if e.get('dev-entry')}
                whole=[v for v in devs if re.fullmatch(r'/dev/disk\d+',v or '')]
                need(len(whole)==1 and not (devs & initial),'Private attachment identity not unique')
                owned[whole[0]]=devs
                for e in entities:
                    if e.get('mount-point'):
                        mp=Path(e['mount-point']).resolve();need(mp.is_relative_to(scratch),'Private mount outside scratch');mounts.add(mp)
                return plistlib.dumps(info) if output else None
            if op=='detach':
                dev=a[-1];need(dev in owned,'Refusing detach of nonowned disk');run.cmd(H,'detach',dev,timeout=180);del owned[dev];return b'' if output else None
            raise RuntimeError('Unexpected hdiutil operation')
        if cmd in ('newfs_apfs','apfs_prepare_cryptex'):
            device=a[-1];need(any(device in ds for ds in owned.values()),'Refusing format/seal outside private disk')
            whole=next(w for w,ds in owned.items() if device in ds)
            info=run.pl(D,'info','-plist',whole)
            need(info.get('VirtualOrPhysical')=='Virtual' or info.get('DiskImage') is True,'Cannot prove private virtual disk')
        elif cmd=='ditto':
            need(guardpath(a[-1]),'Refusing copy outside private mount')
        elif cmd=='chflags':
            need(guardpath(a[-1]) or Path(a[-1]).resolve() in image_paths,'Refusing flag change outside private image')
        elif cmd=='diskutil':
            need(a[1]=='info','Read-only diskutil only')
        else:raise RuntimeError('Unexpected upstream command: '+cmd)
        q=run.cmd(*a,timeout=7200)
        return q.stdout if output else None
    names=['disk_info','image_mount','protected','ancestor','remove','copy_path','restore_special_modes','replace_tree','logical_size','new_image','seal_image','used_bytes','fitted_size','built_path','compact_image']
    ctx={'contextmanager':contextlib.contextmanager,'Path':Path,'os':os,'stat':stat,'shutil':shutil,'plistlib':plistlib,'run':upstream_run,'APFS_RESOURCES':'/System/Library/Filesystems/apfs.fs/Contents/Resources','CRYPTEX_KEEP':{'.fseventsd','.Spotlight-V100','.Trashes'}}
    m=selected_functions(raw[CRYPTEX_SRC],names,ctx)
    f=selected_functions(raw[FOLD_SRC],['cache_files','replace_cache'],{'Path':Path,'PREFIX':BASE,'os':os,'shutil':shutil})
    rel=Path('System/Library/dyld')
    meta=srcroot.stat()
    # Read old cryptex, create new raw scratch image with the actual replacement
    # size. Reuse Lit's compact/seal method; no resize or modification of USB.
    size=m['logical_size'](srcroot)+sum(v['bytes'] for v in family_rows.values())+(2<<30)
    need(shutil.disk_usage(scratch).free>=2*size+4*(1<<30),'Insufficient iMac scratch space for private copy/compact')
    try:
        say('Create private OS Cryptex (not target Preboot)')
        m['new_image'](image,size,srcroot)
        with m['image_mount'](image,scratch/'folded-os',writable=True) as mp:
            need(mp.resolve() in mounts and (mp/rel).resolve().is_relative_to(mp.resolve()),'Unverified private writable mount')
            m['replace_tree'](srcroot,mp,m['CRYPTEX_KEEP'])
            oldnames,newnames=f['replace_cache'](mp/rel,family,sorted(family_rows))
            need(set(newnames)==set(family_rows),'Private cache inventory differs')
            for n,v in family_rows.items():need(sha(secure_rel(mp/rel,n))==v['sha256'],'Private copy differs: '+n)
            os.chmod(mp,stat.S_IMODE(meta.st_mode));os.chflags(mp,meta.st_flags)
        say('Compact private Cryptex using original upstream routine')
        rec['private_image_geometry']=m['compact_image'](image,scratch,meta)
        rec['private_seal']=m['seal_image'](image)
        # Read back sealed image, verify family and compare every noncache file
        # without touching the old image. The source remains read-only.
        with m['image_mount'](image,scratch/'sealed-readback') as mp:
            inf=m['disk_info'](mp);need(inf.get('Sealed') in ('Yes',True),'Private Cryptex not sealed')
            need(source_cache_id(mp/rel/BASE)==CANDIDATE_UUID,'Private sealed cache identity differs')
            for n,v in family_rows.items():need(sha(secure_rel(mp/rel,n))==v['sha256'],'Sealed family bytes drift: '+n)
            def inventory(root):
                rows={}
                for dp,dirs,files in os.walk(root,followlinks=False):
                    dp=Path(dp);dirs[:]=sorted(n for n in dirs if not (dp==root and n in m['CRYPTEX_KEEP']))
                    for n in sorted(files+ [n for n in dirs if (dp/n).is_symlink()]):
                        q=dp/n;key=str(q.relative_to(root))
                        if q.parent==root/rel and n.startswith(BASE):continue
                        st=q.lstat()
                        if q.is_symlink():rows[key]=('link',os.readlink(q),st.st_uid,st.st_gid)
                        elif stat.S_ISREG(st.st_mode):
                            rows[key]=('file',st.st_size,sha(q),stat.S_IMODE(st.st_mode),st.st_uid,st.st_gid)
                        else:rows[key]=('special',stat.S_IFMT(st.st_mode))
                return rows
            before,after=inventory(srcroot),inventory(mp)
            delta=[k for k in sorted(set(before)|set(after)) if before.get(k)!=after.get(k)]
            rec['private_noncache_readback']={'source_entries':len(before),'candidate_entries':len(after),'differences':delta}
            need(not delta,'Noncache Cryptex contents changed: '+str(delta[:8]))
        return {'path':str(image),'bytes':image.stat().st_size,'sha256':sha(image),'cache_uuid':CANDIDATE_UUID,'sealed':True,'activated':False}
    finally:
        # Never force-detach; report any owned image still attached.
        for dev in list(owned):
            try:run.cmd(H,'detach',dev,timeout=120);del owned[dev]
            except Exception as e:rec['warnings'].append('Private attachment remains '+dev+': '+str(e))

def test():
    # Test the new logic without Apple tools. Reused hardware witnesses are not rerun.
    import types
    checks=[]
    def ck(name,ok):need(ok,'Self-test '+name);checks.append(name)
    ck('exact receipt accepted',W['receipt_status']=='GG_E_R7R4R1_ISOLATED_CACHE_VERIFIED')
    ck('family has nine cache Mach-O files',len([k for k in W['family_files'] if k==BASE or re.fullmatch(re.escape(BASE)+r'\.\d\d',k)])==9)
    ck('24 routes and two original slots',len(W['patch_slots'])==24 and len(W['own_original_slots'])==2)
    ck('source/derived identities distinct',SOURCE_UUID!=CANDIDATE_UUID)
    ck('one added provider',W['new_images']==W['old_images']+1)
    ck('blob id verifies exact bytes',blob_id(b'')=='e69de29bb2d1d6434b8b29ae775ad8c2e48c5391')
    class C:
        def read_vm(self,a,n):return b'x'*n
    ck('streamed section digest',digest_range(C(),0,1048577)==hashlib.sha256(b'x'*1048577).hexdigest())
    class Bad(C):
        def read_vm(self,a,n):return b'x'*(n-1)
    try:digest_range(Bad(),0,32);raise AssertionError('short read accepted')
    except RuntimeError as e:ck('short read refused','Short executable' in str(e))
    n=selected_functions(b'def ok(x):\n return x+1\ndef excluded():\n raise Exception()\n',['ok'],{})
    ck('exact method extraction',n['ok'](2)==3 and 'excluded' not in n)
    try:selected_functions(b'def ok(): pass\n',['missing'],{});raise AssertionError('missing accepted')
    except RuntimeError:ck('missing method refused',True)
    ck('no upstream lock rewrite',len(RUNTIME_PINS)==9)
    print(f'{len(checks)}/{len(checks)} local tests PASS')
    for k in checks:print('PASS',k)
    return 0

def main():
    arg=argparse.ArgumentParser();arg.add_argument('--prepare-cryptex',action='store_true');arg.add_argument('--self-test',action='store_true');args=arg.parse_args()
    if args.self_test:return test()
    need(sys.platform=='darwin','Run on iMac macOS')
    os.environ['PATH']='/usr/bin:/bin:/usr/sbin:/sbin'
    for key in list(os.environ):
        if key.startswith(('DYLD_','PYTHON')):os.environ.pop(key,None)
    uid0=int(os.environ.get('SUDO_UID',os.getuid()));need(uid0>0,'Run from regular iMac account')
    acct=pwd.getpwuid(uid0);home=Path(acct.pw_dir);root=home/'Desktop/Golden'
    need(root.is_dir() and not root.is_symlink(),'Golden workspace missing')
    out=root/(ID+'-'+datetime.datetime.now().strftime('%Y%m%d-%H%M%S')+'-'+str(os.getpid()));out.mkdir(mode=0o700)
    rec={'id':ID,'contract':'GG-ARCH-2.3 + E0','canonical_commit':HEAD,'status':'GG_E_R7R5_HOLD','commands':[],'warnings':[],'target_writes':0,'PSP_writes':0,'OCLP_writes':0,'EFI_writes':0,'snapshot_writes':0,'runtime_writes':0,'cache_rebuilt':False,'activation_authorized':False,'physical_boot_validated':False,'production_eligible':False,'history_preflight':{'R7R4R1':W['receipt_archive_sha256'],'reused':'24 native patch slots; two callthroughs; two RenderBox calls; signed 3946-image family; R7R4 host tools; original R4 Cryptex','GG-I07':'AOT tied to runtime generation, guest and CPU; IF tied to image UUID; upstream cache-derived tables need explicit reproof','upstream':'hao-runtime 5277488 tools/hao_catalog_gate.py and hao-runtime-fold; cryptex.py and fold.py at dde50c38','avoid':'no recompile, no fold.install or retire, no snapshot write, no new runtime, no restamping generated.lock'}}
    run=Run(out,rec);target=None;before=None;system=None;data=None;srcroot=None;candidate=None
    def protected():
        rows={k:sha(secure_rel(system,k)) for k in W['protected']}
        need(rows==W['protected'],'Protected component drift');need(sha(secure_rel(system,REL))==ORIGINAL_ABI,'Disk converter is no longer R4R1');return rows
    try:
        target=run.target();system=run.volume(target['system'],SYS);data=run.volume(target['data'],DATA)
        need(version(system)=='26B131','Wrong target build')
        before=selection(run.pl(D,'apfs','listSnapshots',target['system'],'-plist'));need(before[0]==W['snapshot'],'Snapshot not R7R1')
        rec['protected_before']=protected();rec['target']=target;rec['snapshot_before']=before[0]
        family=root/W['family_path'];family_rows=validate_family(family)
        adapter=secure_rel(root,CANDIDATE_DIR+'/libGGMetalABI.dylib');need(sha(adapter)==CANDIDATE_SHA,'Compiled provider changed')
        rec['candidate_verified']={'family':str(family),'files':family_rows,'cache_uuid':CANDIDATE_UUID,'provider_sha256':CANDIDATE_SHA}
        repo=root/W['source_tree']
        need(run.cmd(GIT,'-C',repo,'rev-parse','HEAD').stdout.decode().strip()==REF,'Wrong prior builder source')
        source=secure_rel(root,OS_SUBDIR+'/os.dmg')
        need(source.stat().st_size==DMGS['os.dmg'][0] and sha(source)==DMGS['os.dmg'][1],'Original R4 Cryptex differs')
        srcroot=run.image(source);need(srcroot.stat().st_uid==0 and srcroot.stat().st_gid==0,'R4 Cryptex owner view is not root:wheel');source_main=secure_rel(srcroot,'System/Library/dyld/'+BASE)
        need(source_cache_id(source_main)==SOURCE_UUID,'Original native cache differs')
        # Actual Preboot size and original OS/clone identity: compare to the
        # R4 source, no updates to Preboot, no snapshots.
        ap=run.pl(D,'apfs','list','-plist');container=next(c for c in ap['Containers'] if c['ContainerReference']==target['container'])
        pvs=[v for v in container['Volumes'] if uuid(v)==PB and 'Preboot' in v.get('Roles',[])]
        need(len(pvs)==1,'Preboot role/identity differs');pb=run.volume(pvs[0]['DeviceIdentifier'],PB)
        cur=pb/DATA/'cryptex1/current';need(cur.is_dir() and cur.resolve().is_relative_to(pb.resolve()),'Preboot current directory absent')
        originals={}
        for n in ('os.dmg','os.clone.dmg','app.dmg'):
            path=secure_rel(cur,n);expected=DMGS['app.dmg' if n=='app.dmg' else 'os.dmg']
            need(path.stat().st_size==expected[0] and sha(path)==expected[1],'Installed Cryptex differs: '+n)
            originals[n]={'sha256':expected[1],'bytes':expected[0],'mode':oct(stat.S_IMODE(path.stat().st_mode)),'uid':path.stat().st_uid,'gid':path.stat().st_gid,'flags':getattr(path.stat(),'st_flags',0)}
        rec['current_cryptex']=originals;rec['container_free_bytes']=container.get('CapacityFree')
        sources=setup_runtime_sources(root,home,out,rec)
        sys.path.insert(0,str(sources/'tools'))
        import hao_macho as hm,hao_ifunit as ifmod
        old=hm.Cache(str(source_main));new=hm.Cache(str(family/BASE))
        rec['native_differential']=compare_images(old,new,hm)
        save(out/'Native-differential.json',rec['native_differential'])
        rec['hao_dependency_reconcile']=inventory_hao(system,data,out,hm,ifmod,old,new,rec)
        rec['contract_reproof']=contract_proof(sources,old,new)
        save(out/'HAO-dependencies.json',rec['hao_dependency_reconcile']);save(out/'Contract-reproof.json',rec['contract_reproof'])
        # Run original upstream gate unchanged on candidate. It must not be
        # bypassed by passing an empty lock or relabelled contract.
        ga=[sys.executable,'-I','-B',str(sources/'tools/hao_catalog_gate.py'),str(family/BASE),'--base-cache',str(source_main),'--json',str(out/'Upstream-catalog-gate.json')]
        if (system/'usr/lib/hao/if').is_dir():ga+=['--units',str(system/'usr/lib/hao/if')]
        q=run.cmd(*ga,check=False,timeout=3600);rec['upstream_catalog_gate_rc']=q.returncode
        cg=out/'Upstream-catalog-gate.json'
        if cg.is_file():rec['upstream_catalog_gate']=json.loads(cg.read_text())
        else:rec['warnings'].append('Original catalog gate did not emit JSON; inspect exact command log')
        candidate_gate=rec.get('upstream_catalog_gate',{})
        candidate_optional=candidate_gate.get('optional',{})
        optional_regression_free=candidate_optional.get('pass') is True
        if not optional_regression_free:
            # Distinguish an inherited Optional failure from a new regression.
            # Do not suppress the failure or change the upstream verifier.
            bg=out/'Baseline-catalog-gate.json'
            ba=[sys.executable,'-I','-B',str(sources/'tools/hao_catalog_gate.py'),str(source_main),'--json',str(bg)]
            bq=run.cmd(*ba,check=False,timeout=3600);rec['baseline_catalog_gate_rc']=bq.returncode
            if bg.is_file():
                rec['baseline_catalog_gate']=json.loads(bg.read_text())
                prior_optional=rec['baseline_catalog_gate'].get('optional',{})
                optional_regression_free=(candidate_optional.get('pass') is False and prior_optional.get('pass') is False and candidate_optional.get('other_witnesses')==prior_optional.get('other_witnesses'))
        rec['optional_no_new_regression']=optional_regression_free
        # Extra upstream Swift pointer oracle: original patcher source exact blob.
        spath=repo/SWIFT_SRC;need(blob_id(spath.read_bytes())==SOURCE_PINS[SWIFT_SRC],'Swift ref checker drift')
        q=run.cmd(sys.executable,'-I','-B',spath,family,'--arch','x86_64',check=False,timeout=3600)
        rec['swift_references_rc']=q.returncode
        # Different original text / stale real bindings / anchor changes mean
        # do not spend time building a private image until these are resolved.
        sem=rec['native_differential']['pass'] and rec['hao_dependency_reconcile']['binding_identity_pass'] and rec['contract_reproof']['applicable_anchors_pass'] and q.returncode==0
        rec['native_structural_compatibility']=sem
        need(sem and optional_regression_free,'Real differential/Swift or Optional regression gate not PASS; no speculative image')
        # A strict stale provenance gate remains recorded. A private sealed
        # candidate is safe; it is not an active cache or a boot authorization.
        if args.prepare_cryptex:
            rec['private_candidate']=private_cryptex(run,srcroot,source,family,family_rows,repo,out,rec)
            candidate=rec['private_candidate']
        if candidate:
            rec['container_space_check']={'free_bytes':container.get('CapacityFree'),'candidate_bytes':candidate['bytes'],'coexistence_minimum_one_copy':candidate['bytes'],'coexistence_sufficient':bool(container.get('CapacityFree',0)>candidate['bytes']+(1<<30)),'resize_authorized':False}
        rec['activation_plan']={'status':'not-authorized','original_os':originals['os.dmg'],'original_os_clone':originals['os.clone.dmg'],'original_recoverable_source':str(source),'app_unchanged':True,'candidate':candidate,'HAO_disk_provider':{'path':'/'+REL,'before':ORIGINAL_ABI,'folded':CANDIDATE_SHA,'plan':'retire only own redundant disk root after proving absolute-path imports and native/translated routes; no automatic removal'},'required_before_activation':['resolve upstream generated.lock/value-contract provenance through real reproof; no restamp','verify dyld lookup of the added cache provider and legacy override compatibility','verify adequate target Preboot space and reversible copy transaction; do not resize automatically','explicit owner approval of concrete derived Cryptex replacement','verify exact selected snapshot only if HAO disk root changes; preserve every snapshot','physical boot only after separate activation receipt']}
        rec['status']='GG_E_R7R5_PRIVATE_CRYPTEX_STAGED' if candidate else 'GG_E_R7R5_NATIVE_DIFFERENTIAL_PASS'
        if q.returncode:rec['status']='GG_E_R7R5_HOLD'
    except (Exception,KeyboardInterrupt) as e:
        rec['failure']=str(e) or type(e).__name__;rec['status']='GG_E_R7R5_HOLD';(out/'failure.log').write_text(traceback.format_exc());say('HOLD',rec['failure'])
    finally:
        if target is not None and before is not None:
            try:
                need(run.target()==target,'Target identity changed');after=selection(run.pl(D,'apfs','listSnapshots',target['system'],'-plist'));need(after==before,'Snapshot inventory changed');rec['protected_after']=protected();rec['snapshot_after']=after[0]
            except Exception as e:rec['warnings'].append(str(e));rec['status']='GG_E_R7R5_HOLD'
        run.cleanup();save(out/'Result.json',rec)
        # Report only, never export Apple files or private system contents.
        dest=home/'Desktop'/(out.name+'.tar.gz')
        with tarfile.open(dest,'x:gz') as t:
            for f in sorted(out.iterdir()):
                if f.is_file() and not f.is_symlink() and f.suffix in ('.json','.log') and f.stat().st_size<=16*1024**2:t.add(f,arcname=f.name,recursive=False)
        if os.geteuid()==0:
            os.chown(dest,uid0,acct.pw_gid)
            # Make root-owned private results inspectable by this developer;
            # only change ownership of newly created report files, not images
            # or mounted target paths.
            for f in out.iterdir():
                if f.is_file() and f.suffix in ('.json','.log'):os.chown(f,uid0,acct.pw_gid)
            os.chown(out,uid0,acct.pw_gid)
        say(rec['status']);say('Raport:',dest);say('Build E unchanged. NU BOOTA.')
    return 0 if rec['status']!='GG_E_R7R5_HOLD' else 2

if __name__=='__main__':sys.exit(main())

GG_R7R5_PY

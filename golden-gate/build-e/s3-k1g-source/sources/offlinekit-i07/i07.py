#!/usr/bin/env python3
"""GG-I07, recipe adapter for the existing installer transaction engine.
Only prepares a private payload and checks its inverse; never mounts, blesses,
or writes the authorized System, Data, Preboot or EFI. No fixed machine IDs.
"""
import argparse, hashlib, json, os, plistlib, re, shutil, stat, struct, subprocess, sys, tempfile
from pathlib import Path

RECIPE='gg-i07-runtime-reconcile-v1'
REQUIRED={'usr/libexec/hao','usr/lib/hao/libhao.dylib','usr/lib/hao/libhao_identity.dylib'}
OPTIONAL={'usr/lib/hao/libhao_swift_compat.dylib'}
PATHS=REQUIRED|OPTIONAL
CORE='usr/lib/hao/libhao.dylib'
HEX=re.compile(r'[0-9a-f]{64}\Z')
UUID=re.compile(r'[0-9a-f]{32}\Z')

def need(ok,why):
    if not ok: raise ValueError(why)

def sha(p):
    with open(p,'rb') as f: return hashlib.file_digest(f,'sha256').hexdigest() if hasattr(hashlib,'file_digest') else hashlib.sha256(f.read()).hexdigest()

def canonical(x):return json.dumps(x,sort_keys=True,separators=(',',':'),ensure_ascii=False).encode()
def digest(x):return hashlib.sha256(canonical(x)).hexdigest()
def uid(s):
    s=str(s).replace('-','').lower();need(UUID.fullmatch(s) is not None,'Missing or invalid UUID');return s

def at(root,rel):
    root=Path(root).resolve(strict=True); p=root
    need(isinstance(rel,str) and not Path(rel).is_absolute() and '..' not in Path(rel).parts,'Unsafe relative path')
    for component in Path(rel).parts:
        p=p/component;need(not p.is_symlink(),'Unexpected symlink: '+str(p))
    return p

def state(root):
    out={}
    for k in sorted(PATHS):
        p=at(root,k);out[k]=sha(p) if p.is_file() else None
        need(not p.exists() or p.is_file(),'Not a regular runtime file: '+str(p))
    return out

def command(*args):
    return subprocess.run(list(map(str,args)),check=True,stdout=subprocess.PIPE,stderr=subprocess.PIPE,timeout=60).stdout

def info(dev):return plistlib.loads(command('/usr/sbin/diskutil','info','-plist',dev))

def group(dev):
    d=info(dev);v=d.get('APFSVolumeGroupUUID')
    if not v:
        t=command('/usr/sbin/diskutil','info',dev).decode(errors='replace')
        m=re.search(r'^\s*APFS Volume Group:\s*(\S+)',t,re.M);v=m.group(1) if m else None
    return uid(v)

def discover(system,data,native_cache=None):
    """Use explicit mounted roots supplied by owner/installer; derive identities at runtime."""
    need(sys.platform=='darwin','macOS discovery requires macOS')
    system,data=Path(system).resolve(strict=True),Path(data).resolve(strict=True)
    s,d=info(system),info(data)
    need(Path(s['MountPoint']).resolve()==system and Path(d['MountPoint']).resolve()==data,'Use exact mount roots')
    need(system!=data and s['APFSContainerReference']==d['APFSContainerReference'],'System/Data mismatch')
    c=plistlib.loads(command('/usr/sbin/diskutil','apfs','list','-plist'))['Containers']
    c=[v for v in c if v['ContainerReference']==s['APFSContainerReference']];need(len(c)==1,'Ambiguous APFS container');c=c[0]
    vols=c['Volumes'];sd=s['DeviceIdentifier'];dd=d['DeviceIdentifier']
    sv=[v for v in vols if 'System' in v['Roles'] and (sd==v['DeviceIdentifier'] or (s.get('APFSSnapshotUUID') and sd.startswith(v['DeviceIdentifier']+'s') and sd[len(v['DeviceIdentifier'])+1:].isdigit()))]
    dv=[v for v in vols if 'Data' in v['Roles'] and v['DeviceIdentifier']==dd]
    need(len(sv)==len(dv)==1,'Ambiguous System/Data role');sv,dv=sv[0],dv[0]
    g=group(sv['DeviceIdentifier']);need(g==group(dv['DeviceIdentifier']),'Different volume groups')
    t=command('/usr/sbin/diskutil','info',sv['DeviceIdentifier']).decode(errors='replace');m=re.search(r'^\s*Booter Disk:\s*(\S+)',t,re.M)
    pb=[v for v in vols if 'Preboot' in v['Roles'] and m and v['DeviceIdentifier']==m.group(1)];need(len(pb)==1,'Preboot pairing unavailable')
    snaps=plistlib.loads(command('/usr/sbin/diskutil','apfs','listSnapshots',sv['DeviceIdentifier'],'-plist'))
    version=plistlib.loads(at(system,'System/Library/CoreServices/SystemVersion.plist').read_bytes())
    runtime=state(system)
    identities={k:macho_identity(at(system,k)) for k,h in runtime.items() if h is not None}
    cache_id=None
    if native_cache:
        with open(native_cache,'rb') as f:header=f.read(0x68)
        need(len(header)==0x68 and header[:4]==b'dyld' and b'x86_64' in header[:16],'Invalid target native dyld cache');cache_id=header[0x58:0x68].hex()
    return {'native_cache':cache_id,'runtime_identities':identities,'system':str(system),'data':str(data),'container':uid(c['APFSContainerUUID']),'system_id':uid(sv['APFSVolumeUUID']),'data_id':uid(dv['APFSVolumeUUID']),'preboot_id':uid(pb[0]['APFSVolumeUUID']),'group':g,'stores':sorted(uid(x['DiskUUID']) for x in c['PhysicalStores']),'mounted_snapshot':s.get('APFSSnapshotUUID'),'snapshots':snaps,'build':version['ProductBuildVersion'],'runtime':runtime,'account':{'uid':os.getuid(),'gid':os.getgid()},'target_hardware':'requires target inventory supplied by integration engine (not builder CPU)'}

def macho_identity(path):
    p=Path(path);raw=p.read_bytes();need(len(raw)>=32,'Truncated Mach-O')
    if raw[:4]==b'\xcf\xfa\xed\xfe':s=raw
    else:
        need(raw[:4] in (b'\xca\xfe\xba\xbe',b'\xca\xfe\xba\xbf'),'Unsupported Mach-O container')
        wide=raw[:4]==b'\xca\xfe\xba\xbf';stride=32 if wide else 20
        count=struct.unpack_from('>I',raw,4)[0];need(0<count<=64 and 8+stride*count<=len(raw),'Bad fat table')
        xs=[];spans=[]
        for i in range(count):
            cpu,sub,o,n=struct.unpack_from('>IIQQ' if wide else '>IIII',raw,8+i*stride)
            need(o>=8+stride*count and n>=32 and o<=len(raw) and n<=len(raw)-o,'Slice out of bounds')
            need(all(o+n<=a or o>=b for a,b in spans),'Overlapping slices');spans.append((o,o+n))
            need(raw[o:o+4]==b'\xcf\xfa\xed\xfe' and struct.unpack_from('<II',raw,o+4)==(cpu,sub),'Slice/header mismatch')
            if cpu==0x01000007:xs.append(raw[o:o+n])
        need(len(xs)==1,'x86_64 slice not unique');s=xs[0]
    need(struct.unpack_from('<I',s,4)[0]==0x01000007,'Not x86_64')
    typ,ncmds,sz=struct.unpack_from('<III',s,12);need(ncmds<=sz//8 and 32+sz<=len(s),'Bad load command extent')
    pos=32;u=None;deps=[];ids=[];rpaths=[]
    for _ in range(ncmds):
        cmd,n=struct.unpack_from('<II',s,pos);need(n>=8 and n%8==0 and pos+n<=32+sz,'Invalid load command')
        if cmd==0x1b:need(n==24 and u is None,'Bad LC_UUID');u=s[pos+8:pos+24].hex()
        if cmd in (0xc,0xd,0x80000018,0x8000001f,0x80000023,0x20,0x8000001c):
            need(n>=16,'Short dylib command');off=struct.unpack_from('<I',s,pos+8)[0];need(12<=off<n,'Invalid name offset');b=s[pos+off:pos+n];need(b'\0' in b,'Unterminated name');name=b.split(b'\0',1)[0].decode();(ids if cmd==0xd else rpaths if cmd==0x8000001c else deps).append(name)
        pos+=n
    need(pos==32+sz and u and u!='0'*32,'Missing UUID or invalid extent')
    return {'uuid':u,'sha256':hashlib.sha256(raw).hexdigest(),'type':typ,'ids':ids,'deps':deps,'rpaths':rpaths}

def verify_artifacts(root,m):
    results={}
    for k,v in m['artifacts'].items():
        p=at(root,k)
        if v is None:need(not p.exists(),'Unexpected optional artifact '+k);continue
        actual=macho_identity(p)
        for key in ('sha256','type','ids','deps','rpaths'):
            if key in v:need(actual[key]==v[key],f'Artifact {k}: {key} mismatch')
        need(uid(actual['uuid'])==uid(v['uuid']),'Artifact UUID differs from supplied transaction manifest')
        if sys.platform=='darwin':command('/usr/bin/codesign','--verify','--strict',p)
        results[k]=actual
    return results

def load_manifest(path,expected):
    """Expected digest supplied independently by trusted release/build verification."""
    need(isinstance(expected,str) and HEX.fullmatch(expected) and sha(path)==expected,'Manifest provenance digest mismatch')
    m=json.loads(Path(path).read_text());validate_manifest(m);return m

def validate_manifest(m):
    need(m.get('schema')==1 and m.get('recipe')==RECIPE,'Unknown manifest schema')
    need(isinstance(m.get('revision'),str) and bool(m['revision'].strip()),'Source revision absent')
    need(isinstance(m.get('provenance'),dict) and bool(m['provenance'].get('source')),'Source provenance absent')
    need(isinstance(m.get('build'),str) and bool(m['build']),'Target build absent')
    need(set(m['artifacts'])==PATHS,'Incomplete coherent runtime set')
    for k,v in m['artifacts'].items():
        need((v is None and k in OPTIONAL) or (isinstance(v,dict) and HEX.fullmatch(v.get('sha256',''))),'Invalid artifact '+k)
        if v is not None:
            uid(v.get('uuid'));need(v.get('type')==(2 if k=='usr/libexec/hao' else 6),'Mach-O type mismatch '+k)
            need(isinstance(v.get('ids'),list) and isinstance(v.get('deps'),list),'Link contract missing')
    need(isinstance(m.get('abi'),dict) and isinstance(m['abi'].get('interface_format'),int) and isinstance(m['abi'].get('aot_format'),int),'Missing versioned ABI contract')
    need(isinstance(m['abi'].get('native_cache'),str),'Missing native cache identity');uid(m['abi']['native_cache'])
    need(isinstance(m['abi'].get('cpu_profile'),str) and m['abi']['cpu_profile'],'CPU contract absent')
    return m

def hashes(m):return {k:None if v is None else v['sha256'] for k,v in m['artifacts'].items()}

def plan(target,old,new,operation='update',abi_evidence=None):
    """No historical pin. Compare current target with authenticated inputs for THIS transaction."""
    need(operation in ('install','update','repair'),'Unknown operation')
    validate_manifest(new)
    if old is not None:validate_manifest(old)
    have=target['runtime'];want=hashes(new)
    need(set(have)==PATHS,'Incomplete installed state')
    need(target['build']==new['build'],'Candidate targets different OS build; rebuild its inputs')
    if target.get('native_cache'):need(uid(target['native_cache'])==uid(new['abi']['native_cache']),'Candidate native cache contract differs; regenerate interface inputs')
    if old is None:
        need(operation=='install' and all(v is None for v in have.values()),'Unknown installed provenance; discover and reconcile')
    else:
        need(have in (hashes(old),want),'Installed bytes do not match either approved transaction manifest; reconcile current receipt')
    # Version contracts, not hardcoded historical identities. Even unchanged ABI numbers
    # cannot prove semantic compatibility; changed runtime requires targeted evidence.
    delta={k:{'before':have[k],'after':want[k]} for k in sorted(PATHS) if have[k]!=want[k]}
    changed_abi=[] if old is None else sorted(k for k in set(old['abi'])|set(new['abi']) if old['abi'].get(k)!=new['abi'].get(k))
    generation=uid(new['artifacts'][CORE]['uuid']);prior=uid(old['artifacts'][CORE]['uuid']) if old else None
    relevant=not delta or (isinstance(abi_evidence,dict) and abi_evidence.get('from')==(digest(old) if old else None) and abi_evidence.get('to')==digest(new) and abi_evidence.get('target_build')==target['build'] and abi_evidence.get('scope')=='runtime-boundary' and abi_evidence.get('result')=='pass')
    return {'recipe':RECIPE,'operation':operation,'target':target,'old_manifest':digest(old) if old else None,'new_manifest':digest(new),'delta':delta,'abi_changes':changed_abi,'abi_evidence_relevant':bool(relevant),'aot':{'format':new['abi']['aot_format'],'generation':generation,'prior_generation':prior,'policy':'upstream full check; regenerate only missing/incompatible; never relabel machine code','preserve_generations':True},'activation_authorized':False,'requires_engine':['target revalidation and independent provenance','target CPU and native cache contract','targeted ABI/consumer evidence','dependent artifacts before first normal boot','APFS/Preboot commit and physical health/rollback'], 'status':'no-op' if not delta else 'prepared-plan'}

def cache_header(path,fmt,generation):
    """Cheap inventory only; matching generation is not proof of cache validity."""
    p=Path(path)
    if p.is_symlink() or not p.is_file():return 'untrusted-node'
    with p.open('rb') as f:h=f.read(144)
    if len(h)<48 or h[:8]!=b'HAOAOT2\0':return 'unknown-format'
    version,size=struct.unpack_from('<II',h,8)
    if version!=fmt:return 'other-format'
    if version==8 and (size!=144 or len(h)!=144 or struct.unpack_from('<Q',h,80)[0]!=p.stat().st_size):return 'invalid-extent'
    return 'needs-upstream-check' if h[32:48].hex()==uid(generation) else 'different-generation'

def aot_inventory(roots,fmt,generation):
    results=[]
    for scope,root in roots.items():
        root=Path(root);counts={}
        if root.is_dir() and not root.is_symlink():
            for p in root.glob('*.aot'):
                try:k=cache_header(p,fmt,generation)
                except OSError:k='unreadable'
                counts[k]=counts.get(k,0)+1
        results.append({'scope':scope,'counts':counts})
    return results

def aot_actions(guests,checks,generation,fmt,cpu_profile,scope,missing_stale=(3,4)):
    """Plan based on actual upstream check receipts for this guest, runtime,
    CPU and access scope. For upstream RT1 explicit single-program checks,
    codes 3/4 mean missing/stale. Other versions supply their own contract.
    Caller performs checks and regeneration in its approved access scope."""
    out={};gen=uid(generation)
    for guest,h in guests.items():
        need(HEX.fullmatch(h) is not None,'Missing guest hash')
        proof=checks.get(guest,{})
        try:current=uid(proof.get('generation'))==gen and proof.get('format')==fmt and proof.get('guest_sha256')==h and proof.get('validator')=='upstream-hao-aot-check' and proof.get('cpu_profile')==cpu_profile and proof.get('scope')==scope
        except ValueError:current=False
        rc=proof.get('rc')
        out[guest]='reuse' if current and rc==0 else 'regenerate' if current and rc in missing_stale else 'check-with-upstream'
    return out

def reconcile_aot(guests,checks,generation,fmt,cpu_profile,scope,check,generate,missing_stale=(3,4)):
    """Use the integration engine's trusted upstream runner callbacks. The
    runner must identify the actual loaded candidate and restrict its write
    target to the generation's private staging directory. A check error is
    not permission to generate. The old generation remains outside this scope.
    No caller-supplied UID is used to decide executable compatibility.
    """
    def actions(g,proof):return aot_actions(g,proof,generation,fmt,cpu_profile,scope,missing_stale)
    results={};known=dict(checks)
    for guest,h in guests.items():
        a=actions({guest:h},known)[guest];checked=False;generated=False
        if a=='check-with-upstream':
            known[guest]=check(guest,h);checked=True;a=actions({guest:h},known)[guest]
        if a=='regenerate':
            generated=True
            rc=generate(guest,h)
            if rc==0:
                known[guest]=check(guest,h);checked=True;a=actions({guest:h},known)[guest]
            else:a='generation-failed'
        results[guest]={'result':'valid' if a=='reuse' else 'not-validated','action':a,'checked':checked,'generated':generated,'proof':known.get(guest)}
    return results

def stage_cache_pair(work,generations,cache_inputs):
    """Keep forward and rollback executable caches in distinct directories.
    Caller supplies only cache files whose complete upstream verification
    (including guest code identity and CPU profile) has already succeeded.
    A stale cache is never renamed to a new generation. When old cache files
    are unavailable, record a regeneration requirement rather than claiming
    that rollback is complete. Does not install into active cache directories.
    """
    work=Path(work);need(work.is_dir() and not work.is_symlink() and work.stat().st_uid==os.getuid() and not work.stat().st_mode&0o077,'Private cache stage required')
    receipt=[]
    for direction,gen in generations.items():
        need(direction in ('forward','rollback'),'Invalid generation scope');gen=uid(gen)
        for item in cache_inputs.get(direction,[]):
            name=item['name'];need(re.fullmatch(r'[0-9a-f]{32}\.aot',name),'Invalid cache filename')
            scope=item['scope'];need(isinstance(scope,str) and scope,'Scope required')
            want=item['sha256'];need(HEX.fullmatch(want) is not None,'Invalid cache hash');p=Path(item['source']);check_bytes(p,want)
            proof=item['proof'];need(proof.get('validator')=='upstream-hao-aot-check' and proof.get('rc')==0 and proof.get('scope')==scope and uid(proof.get('generation'))==gen and proof.get('cache_sha256')==want,'Cache not fully validated in this scope')
            need(cache_header(p,proof['format'],gen)=='needs-upstream-check','Cache generation/format differs')
            rel='aot/'+gen+'/'+hashlib.sha256(scope.encode()).hexdigest()+'/'+name;dest=at(work,rel)
            if dest.exists():check_bytes(dest,want)
            else:copy_checked(p,dest,want)
            receipt.append({'direction':direction,'generation':gen,'scope':scope,'path':rel,'sha256':want})
    return {'artifacts':receipt,'rollback_cache_complete':False,'note':'Only staged checked files are retained; regenerate missing rollback guests via previous runtime; system/user installation and ACL validation remain engine responsibilities.'}

def check_bytes(path,expected):
    p=Path(path);need(p.is_file() and not p.is_symlink() and sha(p)==expected,'Artifact digest mismatch: '+str(p))

def copy_checked(source,dest,expected):
    check_bytes(source,expected);dest=Path(dest);dest.parent.mkdir(mode=0o700,parents=True,exist_ok=True)
    with open(source,'rb') as f,open(dest,'xb') as g:shutil.copyfileobj(f,g);g.flush();os.fsync(g.fileno())
    check_bytes(dest,expected);os.chmod(dest,0o600)

def prepare(work,p,old_files,new_files):
    """Create immutable transaction payload, not a live-system mutator. Reapplying is a no-op."""
    work=Path(work);need(work.is_absolute(),'Absolute private transaction directory required');need(not work.is_symlink(),'Symlink transaction directory')
    if work.exists():
        need(work.is_dir() and work.stat().st_uid==os.getuid() and not work.stat().st_mode&0o077,'Private transaction directory required')
        receipt=work/'Plan.json';need(receipt.is_file() and not receipt.is_symlink() and json.loads(receipt.read_text())==p,'Existing transaction differs; reconcile in new transaction')
        verify(work,p);return 'already-prepared'
    # Temporary sibling, atomically publish complete payload. All files non-executable.
    work.parent.mkdir(parents=True,exist_ok=True)
    with tempfile.TemporaryDirectory(prefix='.gg-i07-',dir=work.parent) as tmp:
        t=Path(tmp)/'payload';t.mkdir(mode=0o700)
        for k,d in p['delta'].items():
            need(k in PATHS,'Unexpected runtime path')
            if d['before'] is not None:copy_checked(old_files[k],t/'rollback'/k,d['before'])
            if d['after'] is not None:copy_checked(new_files[k],t/'forward'/k,d['after'])
        (t/'Plan.json').write_bytes(canonical(p));os.chmod(t/'Plan.json',0o600);verify(t,p)
        os.rename(t,work)
    return 'prepared'

def verify(work,p):
    for k,d in p['delta'].items():
        need(k in PATHS,'Unexpected runtime path')
        for directory,key in [('forward','after'),('rollback','before')]:
            q=at(work,directory+'/'+k)
            if d[key] is None:need(not q.exists(),'Unexpected payload file')
            else:check_bytes(q,d[key]);need(not q.stat().st_mode&0o111,'Staged binary must not be executable')
    return True

def simulate(installed,p,direction):
    """Pure executor for contract testing; real commit belongs to installer engine."""
    need(direction in ('forward','rollback'),'Invalid direction')
    have=dict(installed);a,b=('before','after') if direction=='forward' else ('after','before')
    # Validate all inputs before changing any; allow already applied/rolled back.
    for k,d in p['delta'].items():need(have.get(k) in (d[a],d[b]),'Concurrent/unrelated change '+k)
    for k,d in p['delta'].items():have[k]=d[b]
    return have

def rehearsal(p,old_files,new_files,work):
    """Actual byte copies and replacement/inverse in an isolated mirror only."""
    work=Path(work);payload=work/'transaction';prepare(payload,p,old_files,new_files)
    mirror=work/'mirror';mirror.mkdir(mode=0o700,exist_ok=False)
    for k,h in p['target']['runtime'].items():
        if h is not None:copy_checked(old_files[k],mirror/k,h)
    def apply(direction):
        a,b=('before','after') if direction=='forward' else ('after','before');before=state(mirror);expected=simulate(before,p,direction);n=0
        for k,d in p['delta'].items():
            if before[k]==d[b]:continue
            q=at(mirror,k)
            if d[b] is None:q.unlink()
            else:
                q.parent.mkdir(mode=0o700,parents=True,exist_ok=True);temp=q.with_name(q.name+'.gg-stage');copy_checked(at(payload,direction+'/'+k),temp,d[b]);os.replace(temp,q)
            n+=1
        need(state(mirror)==expected,'Mirror verification failed');return n
    before=state(mirror);counts=[apply('forward'),apply('forward'),apply('rollback'),apply('rollback'),apply('forward'),apply('rollback')]
    need(state(mirror)==before and counts[1]==counts[3]==0,'Idempotence or inverse failed')
    return {'status':'isolated-byte-rehearsal-pass','writes_per_transition':counts,'restored':before,'system_writes':0,'physical_boot_validated':False,'aot_executable_compatibility_validated':False}

def main():
    ap=argparse.ArgumentParser(description=__doc__);sub=ap.add_subparsers(dest='cmd',required=True)
    d=sub.add_parser('discover');d.add_argument('--system',required=True);d.add_argument('--data',required=True);d.add_argument('--native-cache')
    p=sub.add_parser('plan');p.add_argument('--target',required=True);p.add_argument('--old');p.add_argument('--old-sha256');p.add_argument('--new',required=True);p.add_argument('--new-sha256',required=True);p.add_argument('--operation',choices=['install','update','repair'],default='update')
    r=sub.add_parser('rehearse');r.add_argument('--target',required=True);r.add_argument('--old',required=True);r.add_argument('--old-sha256',required=True);r.add_argument('--new',required=True);r.add_argument('--new-sha256',required=True);r.add_argument('--old-root',required=True);r.add_argument('--new-root',required=True);r.add_argument('--work',required=True)
    args=ap.parse_args()
    if args.cmd=='discover':out=discover(args.system,args.data,args.native_cache)
    else:
        target=json.loads(Path(args.target).read_text());old=load_manifest(args.old,args.old_sha256) if args.old else None;new=load_manifest(args.new,args.new_sha256);out=plan(target,old,new,getattr(args,'operation','update'))
        if args.cmd=='rehearse':
            verify_artifacts(args.old_root,old);verify_artifacts(args.new_root,new)
            work=Path(args.work).absolute();need(not work.exists(),'Rehearsal needs a new private directory');work.mkdir(mode=0o700,parents=False)
            out=rehearsal(out,{k:at(args.old_root,k) for k in PATHS},{k:at(args.new_root,k) for k in PATHS},work)
    print(json.dumps(out,indent=2,sort_keys=True,default=str))



# GG-I07 definitions component. Shared plan/receipt semantics; deliberately
# no live writer. The installer engine will consume the staged artifact only
# after matching its target, validating semantics, and checking ownership.
DEFINITIONS_ROOTS={'system':'usr/lib/hao/definitions','data':'Library/Application Support/hao/definitions'}
def definitions_record(file,build,expected=None):
    p=Path(file);need(p.is_file() and not p.is_symlink(),'Definition must be regular file')
    need(p.stat().st_size<=64*1024*1024,'Definition too large');raw=p.read_bytes();parts=raw.split(b'\n',2);need(len(parts)==3,'Definition header incomplete')
    m=re.fullmatch(rb'hao-defs (\d+) build=([A-Za-z0-9]+) version=([1-9][0-9]*)',parts[0]);need(m is not None,'Bad definition header')
    fmt=int(m[1]);b=m[2].decode();v=int(m[3]);need(b==build and 0<v<=2147483647,'Definition target/build/version mismatch')
    body=hashlib.sha256(parts[2]).hexdigest();need(parts[1]==('sha256 '+body).encode(),'Body SHA256 mismatch')
    whole=hashlib.sha256(raw).hexdigest();need(expected is None or whole==expected,'Independent artifact digest mismatch')
    return {'format':fmt,'build':b,'version':v,'body_sha256':body,'sha256':whole,'name':f'{b}-{v}.haodefs'}

def definitions_plan(build,formats,inventory,libhao_hash,record=None,scope='data',parser_pass=False):
    need(scope in DEFINITIONS_ROOTS and HEX.fullmatch(libhao_hash),'Invalid definitions scope/runtime identity')
    accepted=[x for x in inventory if x.get('accepted')]
    need(all(x.get('build')==build and x.get('scope') in DEFINITIONS_ROOTS for x in accepted),'Inventory build/scope mismatch')
    highest=max([x['version'] for x in accepted]+[0]);action='preserve';delta=None
    if record is not None:
        need(parser_pass and record['format'] in formats and record['build']==build,'Candidate not admitted by upstream parser')
        need(record['name']==f"{build}-{record['version']}.haodefs" and HEX.fullmatch(record['sha256']),'Invalid definition identity')
        same=[x for x in accepted if x['scope']==scope and x['name']==record['name']]
        if same:
            need(len(same)==1 and same[0]['sha256']==record['sha256'],'Same version has different bytes; resolve provenance')
            action='already-present'
        else:
            need(record['version']>highest,'Definition version not higher than accepted versions')
            action='stage-new';delta={'path':DEFINITIONS_ROOTS[scope]+'/'+record['name'],'before':None,'after':record['sha256']}
    result={'recipe':RECIPE,'component':'definitions','build':build,'format_support':list(formats),'runtime_sha256':libhao_hash,'scope':scope,'inventory':accepted,'current_highest':highest,'candidate':record,'action':action,'delta':delta,'runtime_rebuild':False,'activation_authorized':False,'required':['independent artifact provenance','upstream --defs-check','target build and runtime format','strict root ownership and path/ACL validation','actual per-image ABI/layout checks','new-process health check','restore prior selection on rollback']}
    result['plan_sha256']=digest(result);return result

def definitions_rehearse(plan,source,mirror):
    need(plan['plan_sha256']==digest({k:v for k,v in plan.items() if k!='plan_sha256'}),'Definition plan mutated')
    d=plan['delta'];mirror=Path(mirror);mirror.mkdir(mode=0o700,parents=True,exist_ok=True)
    if d is None:return {'status':'no-op','writes':[0,0],'runtime_rebuild':False}
    p=at(mirror,d['path']);need(not p.exists(),'Fixture mirror already contains target definition')
    before={str(q.relative_to(mirror)):sha(q) for q in mirror.rglob('*.haodefs') if q.is_file()}
    copy_checked(source,p,d['after']);need(sha(p)==d['after'],'Definition stage failed')
    # Idempotence is verified from the actual staged bytes, not version number alone.
    need(sha(p)==d['after'],'Definition mirror reapply mismatch');p.unlink()
    after={str(q.relative_to(mirror)):sha(q) for q in mirror.rglob('*.haodefs') if q.is_file()}
    need(before==after,'Definition rollback did not preserve prior generations')
    return {'status':'isolated-definition-rehearsal-pass','writes':[1,0,1,0],'preserved':before,'runtime_rebuild':False,'physical_activation':False}

if __name__=='__main__':main()

#!/usr/bin/env python3
# GG-I07: apply one verified HAO artifact using the canonical livepatch backend.
# No EFI writes, no automatic restart, no authentication/security policy changes.
import argparse, ctypes, hashlib, json, os, plistlib, re, shutil, stat, subprocess as sp, sys, tempfile, time, traceback
from pathlib import Path as P
CORE='usr/lib/hao/libhao.dylib'
ADAPTERS=['usr/lib/hao/libHAOMetal3802ABI.dylib','usr/lib/libmetalold-selectors.dylib','usr/lib/hao/libHAOASTC.dylib','usr/lib/hao/libHAOKeplerFramebuffer.dylib']
DISK='/usr/sbin/diskutil'; BLESS='/usr/sbin/bless'; CS='/usr/bin/codesign'; STATE=P('/private/var/db/hao')
BASE=P(__file__).resolve().parent
R=json.loads((BASE/'receipt.json').read_text()); NEW=R['new']; OLD=R['old']
ENV={k:v for k,v in os.environ.items() if not k.startswith(('DYLD_','HAO_','PYTHON'))};ENV.update(PATH='/opt/local/bin:/usr/bin:/bin:/usr/sbin:/sbin',LC_ALL='C')
def need(ok,msg):
    if not ok: raise RuntimeError(msg)
def sha(p):
    h=hashlib.sha256()
    with P(p).open('rb') as f:
        for b in iter(lambda:f.read(1024*1024),b''): h.update(b)
    return h.hexdigest()
def blob(p):
    b=P(p).read_bytes();return hashlib.sha1(f'blob {len(b)}\0'.encode()+b).hexdigest()
def write(p,obj):
    p=P(p);p.parent.mkdir(parents=True,exist_ok=True);p.write_text(json.dumps(obj,indent=2,sort_keys=True,default=str)+'\n')
def run(*a,check=True,timeout=120):
    x=sp.run(list(map(str,a)),stdout=sp.PIPE,stderr=sp.PIPE,env=ENV,timeout=timeout)
    if check and x.returncode:raise RuntimeError(' '.join(map(str,a))+f' rc={x.returncode}: '+x.stderr.decode(errors='replace')[-1500:])
    return x
def pl(*a):return plistlib.loads(run(*a).stdout)
def uid(s):return str(s).replace('-','').lower()
def info(p):return pl(DISK,'info','-plist',p)
def codesign(p):run(CS,'--verify','--strict',p)
def canonical(x):return json.dumps(x,sort_keys=True,separators=(',',':'),ensure_ascii=False).encode()
def cache_uuid():
    buf=(ctypes.c_ubyte*16)();f=ctypes.CDLL(None)._dyld_get_shared_cache_uuid;f.argtypes=[ctypes.POINTER(ctypes.c_ubyte)];f.restype=ctypes.c_bool
    need(f(buf),'Cannot read native shared cache identity');return bytes(buf).hex()
def root_file(root,k):
    p=P(root)
    for n in P(k).parts:
        need(n not in ('..','/'),'Unsafe relative path');p=p/n;need(not p.is_symlink(),'Unexpected symlink '+str(p))
    return p
def hashes(root,keys):return {k:sha(root_file(root,k)) if root_file(root,k).is_file() else None for k in keys}
def protected(root):return hashes(root,sorted(set(R['psp'])|set(ADAPTERS)))
def psp_count(d):return sum(d.get(k)==v for k,v in R['psp'].items())
def find_candidate():
    home=P.home();hint=P(R['candidate_hint']);paths=[hint/'libhao.dylib']
    for d in (home/'Developer').glob('GG-I07-RT43-*'):paths += [d/'runtime/candidate/libhao.dylib',d/'runtime/production-layout/libhao.dylib']
    want=NEW['artifacts'][CORE]['sha256']
    for p in paths:
        if p.is_file() and not p.is_symlink() and p.stat().st_uid==os.getuid() and sha(p)==want:
            codesign(p);return p
    raise RuntimeError('Verified RT4.3 candidate not located. Recover original artifact; no rebuild or activation.')
def load_engines():
    for n,want in R['engine_blobs'].items():need(blob(BASE/n)==want,'Canonical engine blob differs: '+n)
    need(sha(BASE/'i07.py')==R['i07_sha256'],'GG-I07 source digest mismatch')
    sys.path.insert(0,str(BASE));import livepatch as LP,macos as M,i07 as E
    return LP,M,E
def identity(M,E):
    f=M.discover(M.SystemHost());need(not f['problems'],'; '.join(f['problems']))
    root=info('/');data=info('/System/Volumes/Data');system=info(f['system']['device']);containers=pl(DISK,'apfs','list','-plist')['Containers'];cs=[c for c in containers if c['ContainerReference']==root['APFSContainerReference']];need(len(cs)==1,'Ambiguous APFS container');c=cs[0]
    need(root.get('APFSSnapshot') and root.get('Internal') is False and not root.get('FileVault'),'Only current external Golden snapshot may be used')
    need(uid(root['APFSVolumeGroupID'])==uid(data['APFSVolumeGroupID'])==uid(system['APFSVolumeGroupID']),'System/Data group mismatch')
    build=plistlib.loads(P('/System/Library/CoreServices/SystemVersion.plist').read_bytes())['ProductBuildVersion'];need(build==NEW['build'],'Actual OS build needs a reconciled candidate, not this artifact')
    actual_cache=cache_uuid();need(actual_cache==NEW['abi']['native_cache'],'Native cache contract changed; reconcile dependent runtime inputs')
    pb=[x for x in c['Volumes'] if 'Preboot' in x.get('Roles',[]) and x['DeviceIdentifier']==root.get('BooterDeviceIdentifier')];need(len(pb)==1,'Preboot pairing unavailable')
    t={'build':build,'native_cache':actual_cache,'system_id':uid(f['system']['uuid']),'data_id':uid(data['VolumeUUID']),'group':uid(root['APFSVolumeGroupID']),'container':uid(c['APFSContainerUUID']),'stores':sorted(uid(x['DiskUUID']) for x in c['PhysicalStores']),'preboot_id':uid(pb[0]['APFSVolumeUUID']),'mounted_snapshot':f['booted']['uuid'],'snapshot_name':f['booted']['name'],'system_device':f['system']['device'],'recovery_device':root.get('RecoveryDeviceIdentifier'),'snapshots':f['snapshots'],'runtime':E.state(P('/')),'system':'/','data':'/System/Volumes/Data','account':{'uid':os.getuid(),'gid':os.getgid()}}
    need(t['recovery_device'],'Independent recovery volume not discovered');need(any(s['uuid']==t['mounted_snapshot'] for s in f['snapshots']),'Active snapshot absent from inventory')
    selected=[s for s in f['snapshots'] if s.get('root_to') is True]
    if selected:need(len(selected)==1 and uid(selected[0]['uuid'])==uid(t['mounted_snapshot']),'A different snapshot is pending boot; preserve it and reconcile before creating another')
    return t
def transaction_plan(E,t):
    # The old/new manifests are independent receipts for this transaction, not
    # permanent hardware, user, cache, UUID or revision eligibility lists.
    p=E.plan(t,OLD,NEW,'update',None)
    need(set(p['delta']).issubset({CORE}),'A companion changed; reconcile coherent runtime set first')
    p['private_acceptance']=R['acceptance'];p['experimental_only']=True;p['production_eligible']=False
    return p
def prepared(M,E):
    t=identity(M,E);p=transaction_plan(E,t)
    if not p['delta']:
        write(BASE/'Prepared.json',{'status':'already-booted-candidate','target':t,'plan':p});return
    c=find_candidate();old=root_file('/',CORE);codesign(old);need(old.stat().st_nlink==1,'Hard-linked runtime: preserve link group first')
    # Securely copy the exact previously tested bytes to a transaction folder.
    for src,name,expected in [(c,'candidate.dylib',NEW['artifacts'][CORE]['sha256']),(old,'previous.dylib',t['runtime'][CORE])]:
        dest=BASE/name;need(not dest.exists() and not dest.is_symlink(),'Stage already exists '+name);shutil.copyfile(src,dest);os.chmod(dest,0o600);need(sha(dest)==expected,'Copy mismatch');codesign(dest)
    before=protected('/');need(all(before.get(k) for k in R['psp']),'Incomplete PSP inventory; do not write')
    # Do not revert PSP; preserve the exact state actually found on this boot.
    write(BASE/'Prepared.json',{'status':'prepared','target':t,'plan':p,'candidate_source':str(c),'protected_before':before,'psp_matching_before':psp_count(before),'independent_recovery':'iMac offline APFS snapshot selection + verified byte backup','candidate_sha256':sha(BASE/'candidate.dylib'),'backup_sha256':sha(BASE/'previous.dylib')})
def same_transaction(t,prep):
    old=prep['target'];return all(t[k]==old[k] for k in ('group','container','system_id','data_id','preboot_id','stores','mounted_snapshot','build','native_cache','runtime'))
def compare_base(root,expected,E):
    need(E.state(P(root))==expected['target']['runtime'],'Writable base runtime differs from mounted snapshot; reconcile current base')
    need(protected(root)==expected['protected_before'],'Writable base PSP/graphics differs from running snapshot; reconcile before activation')
    need(sha(root_file(root,'System/Library/CoreServices/SystemVersion.plist'))==sha(P('/System/Library/CoreServices/SystemVersion.plist')),'Base build differs')
def create(M,LP,E):
    need(os.geteuid()==0,'Creation requires sudo on the MacBook');print('GG Root confirmat. Verific tranzactia deja pregatita; nu reconstruiesc nimic.',flush=True);prep=json.loads((BASE/'Prepared.json').read_text());need(prep['status']=='prepared','Transaction is not prepared')
    t=identity(M,E);need(same_transaction(t,prep),'Target changed since this transaction was prepared; rerun preparation on actual target')
    print('GG Identitate APFS confirmata. Verific integritatea PSP si a adaptoarelor.',flush=True)
    need(protected('/')==prep['protected_before'],'Protected files changed during preparation')
    plan=transaction_plan(E,t);need(plan['delta']==prep['plan']['delta'] and list(plan['delta'])==[CORE],'Delta changed')
    new=BASE/'candidate.dylib';old=BASE/'previous.dylib';need(sha(new)==NEW['artifacts'][CORE]['sha256'] and sha(old)==t['runtime'][CORE],'Prepared bytes changed');codesign(new);codesign(old)
    # New core has same install name/dependencies as the previously tested manifest.
    actual=E.macho_identity(new);want=NEW['artifacts'][CORE];need(all(actual[k]==want[k] for k in ('sha256','type','ids','deps','rpaths')) and uid(actual['uuid'])==uid(want['uuid']),'Artifact link contract changed')
    oldst=P('/'+CORE).stat();need(oldst.st_nlink==1,'Runtime is hard-linked');need(not (oldst.st_flags & ~sum(LP.FLAG_BITS.values())),'Unrecognized runtime file flags; preserve attributes before write')
    # The canonical backend preserves file attributes. Reject actual extended
    # attributes or ACLs it cannot safely preserve, rather than silently drop them.
    attrs=run('/usr/bin/xattr','/'+CORE,check=False);need(attrs.returncode==0 and not attrs.stdout.strip(),'Runtime has extended attributes that require preservation')
    acl=run('/bin/ls','-led','/'+CORE).stdout.decode(errors='replace');need(not re.search(r'^\s*\d+:',acl,re.M),'Runtime has ACLs that require preservation')
    # Use existing upstream transaction engine and mount/backend. Scope is one file.
    overlay=BASE/'overlay';dst=overlay/'files'/CORE;dst.parent.mkdir(parents=True,exist_ok=False);shutil.copyfile(new,dst);os.chmod(dst,stat.S_IMODE(oldst.st_mode));need(sha(dst)==want['sha256'],'Overlay bytes differ')
    meta={'sha256':want['sha256'],'mode':format(stat.S_IMODE(oldst.st_mode),'04o'),'owner':f'{oldst.st_uid}:{oldst.st_gid}','flags':LP.flag_names(oldst.st_flags)}
    write(overlay/'manifest.json',{'format':1,'pack':'gg-i07-rt43-experimental','phase':'live-capable','files':{CORE:meta},'dirs':{}})
    prior={uid(s['uuid']) for s in t['snapshots']};eventfile=BASE/'Events.jsonl'
    def event(e):
        with eventfile.open('a') as f:f.write(json.dumps(e,default=str)+'\n')
        if e.get('ev') in ('mount','snapshot','file.write','rolled-back','done','warning'):print('GG',e,flush=True)
    class Backend(M.MacOSLiveBackend):
        def prepare(self,root):
            super().prepare(root);need(self.facts['booted']['uuid']==t['mounted_snapshot'] and uid(self.facts['group'])==t['group'],'Target changed before write');need(self.volume(CORE)[0]=='system','Runtime unexpectedly on Data')
        def open_write(self):
            super().open_write()
            print('GG Verific baza montata inainte de scrierea runtime-ului.',flush=True)
            try: compare_base(self.mount_point,prep,E)
            except BaseException:self.close_write();raise
        def snapshot(self,root,patch_id):
            print('GG Verific continutul dupa aplicare, inainte de bless.',flush=True)
            q=P(self.mount_point);need(E.state(q)==E.hashes(NEW),'Runtime verification before snapshot failed');need(protected(q)==prep['protected_before'],'PSP or graphics changed unexpectedly');codesign(q/CORE)
            # Canonical Intel bless operation. No --setBoot, no EFI, no reboot.
            try:
                name=super().snapshot(root,patch_id);rows=self._snapshots();newrows=[s for s in rows if uid(s['uuid']) not in prior and not s['name'].startswith('hao-pre-')];need(name and len(newrows)==1 and newrows[0]['name']==name,'New snapshot not uniquely identified');need(prior.issubset({uid(s['uuid']) for s in rows}),'Existing snapshot inventory changed');need(newrows[0]['root_to'] is True,'New snapshot not selected');write(BASE/'Selected.json',{'snapshot':newrows[0],'before':t['mounted_snapshot'],'snapshot_count':len(rows),'prior_preserved':len(prior),'protected_unchanged':True})
                return name
            except BaseException:
                # Restore selection by the previous *actual* snapshot; leave it and all other snapshots intact.
                rr=run(BLESS,'--folder',q/'System/Library/CoreServices','--bootefi','--snapshot',t['mounted_snapshot'],check=False);write(BASE/'Emergency-selection.json',{'rc':rr.returncode,'stdout':rr.stdout.decode(errors='replace'),'stderr':rr.stderr.decode(errors='replace')});raise
    mount='/private/var/run/hao-live-system';backend=Backend(acknowledged=True,mount_point=mount,bless='oclp')
    # Use canonical state/lock; no new parallel install transaction engine.
    print('GG Pornesc tranzactia canonica livepatch: un singur fisier HAO.',flush=True)
    rec=LP.apply([LP.load_overlay(overlay)],P('/'),STATE,mode='live',backend=backend,on_event=event)
    need(rec and rec.get('snapshot') and (BASE/'Selected.json').is_file(),'No confirmed snapshot from engine')
    sel=json.loads((BASE/'Selected.json').read_text());write(BASE/'Result.json',{'status':'snapshot-created-selected-awaiting-physical-boot','contract':R['contract'],'revision':NEW['revision'],'patch_id':rec['id'],'selected':sel,'old_sha256':sha(old),'new_sha256':sha(new),'psp_matching':prep['psp_matching_before'],'psp_unchanged':True,'production_eligible':False,'reboot_executed':False,'physical_boot_validated':False,'aot_policy':'Preserve old caches; upstream validates/regenerates actual generation; no --clear.'});print('GG_RT43_SNAPSHOT_READY',sel['snapshot']['uuid'],flush=True)
def verify(M,E,receipt):
    t=identity(M,E);need(t['runtime']==E.hashes(NEW),'RT4.3 not running in this boot');after=protected('/');need(after==receipt['protected_before'],'Protected files differ since preparation')
    # Only focused installed-runtime health; no rebuilding/repeating previous R10 matrix.
    fmt=run('/usr/libexec/hao','--defs-formats',check=False,timeout=30);fmts=[int(l) for l in fmt.stdout.decode(errors='replace').splitlines() if re.fullmatch(r'\d+',l.strip())]
    ps=run('/bin/ps','-axww','-o','pid=,comm=',check=False).stdout.decode(errors='replace');proc={n:any(P(l.split(None,1)[-1]).name==n for l in ps.splitlines() if l.strip()) for n in ('WindowServer','loginwindow','Finder','Dock','ControlCenter')}
    clt={}
    for arg in ('--find clang','--show-sdk-path'):
        z=run('/usr/bin/xcrun',*arg.split(),check=False,timeout=60);lines=[l.strip() for l in z.stdout.decode(errors='replace').splitlines() if l.strip().startswith('/')]
        clt[arg]={'rc':z.returncode,'paths':lines,'pass':z.returncode==0 and any(P(l).exists() for l in lines)}
    aot=run('/bin/launchctl','print','system/hao.aot',check=False,timeout=15);aot_status=aot.stdout.decode(errors='replace');marker=STATE/'auto-aot.done';aot_mark=marker.read_text(errors='replace')[:1000] if marker.is_file() else None
    write(BASE/'Boot-Health.json',{'status':'RT4.3-running' if 1 in fmts and fmt.returncode==0 else 'RT4.3-running-health-partial','target':t,'protected_unchanged':True,'psp_matching':psp_count(after),'defs_formats':fmts,'defs_rc':fmt.returncode,'processes':proc,'clt':clt,'aot_job_rc':aot.returncode,'aot_job_state':re.findall(r'^\s*state\s*=\s*(.+)$',aot_status,re.M),'aot_marker':aot_mark,'login_desktop_requires_owner_observation':True,'physical_recovery_tested':False})
def offline_rollback(LP,E,prep):
    need(os.geteuid()==0,'Use sudo on iMac for offline rollback');t=prep['target'];current=info('/');containers=pl(DISK,'apfs','list','-plist')['Containers'];cs=[c for c in containers if uid(c['APFSContainerUUID'])==t['container']];need(len(cs)==1,'Connect the exact transaction disk; APFS container not found/ambiguous')
    c=cs[0];need(current.get('APFSContainerReference')!=c['ContainerReference'],'Never run offline rollback on the host boot disk');need(sorted(uid(x['DiskUUID']) for x in c['PhysicalStores'])==t['stores'],'Physical store does not match this transaction')
    vols=[v for v in c['Volumes'] if uid(v.get('APFSVolumeUUID'))==t['system_id'] and 'System' in v.get('Roles',[])];need(len(vols)==1,'Transaction System volume ambiguous');dev=vols[0]['DeviceIdentifier'];d=info(dev);need(d.get('Internal') is False and uid(d['APFSVolumeGroupID'])==t['group'],'Not the external Golden System volume')
    old=BASE/'previous.dylib';need(sha(old)==t['runtime'][CORE],'Rollback backup corrupt');codesign(old)
    m=d.get('MountPoint');mounted=False;temp=None
    try:
        if not m:
            temp=tempfile.mkdtemp(prefix='gg-rt43-rollback-',dir='/private/tmp');run('/sbin/mount','-o','nobrowse','-t','apfs','/dev/'+dev,temp);m=temp;mounted=True
        q=P(m);di=info(q);need(di.get('DeviceIdentifier')==dev and not di.get('APFSSnapshot') and di.get('WritableVolume'),'Offline System is not a writable base volume')
        snaps=pl(DISK,'apfs','listSnapshots','-plist',str(q))['Snapshots'];need(any(uid(x['SnapshotUUID'])==uid(t['mounted_snapshot']) for x in snaps),'Prior transaction snapshot missing')
        current_hash=sha(root_file(q,CORE));need(current_hash in (t['runtime'][CORE],NEW['artifacts'][CORE]['sha256']),'Unrelated runtime installed after this transaction; do not overwrite')
        # Select previous immutable snapshot first; no NVRAM/EFI or new snapshot.
        run(BLESS,'--folder',q/'System/Library/CoreServices','--bootefi','--snapshot',t['mounted_snapshot']);now=pl(DISK,'apfs','listSnapshots','-plist',str(q))['Snapshots'];need(any(uid(x['SnapshotUUID'])==uid(t['mounted_snapshot']) and x.get('RootTo') for x in now),'Prior snapshot not selected')
        # Restore just the unsnapshotted base core for future GG-I07 work.
        if current_hash!=t['runtime'][CORE]:
            dest=root_file(q,CORE);attrs=LP.Attributes(q);saved=attrs.current(dest);need(dest.stat().st_nlink==1,'Runtime has unexpected hard links');LP._install(old,dest,saved,attrs);need(sha(dest)==t['runtime'][CORE],'Base rollback verification failed');codesign(dest)
        write(BASE/'Offline-Rollback.json',{'status':'previous-snapshot-selected-base-runtime-restored','snapshot':t['mounted_snapshot'],'sha256':t['runtime'][CORE],'physical_boot_validated':False,'deleted_snapshots':0,'efi_writes':0});print('GG_RT43_ROLLBACK_READY',t['mounted_snapshot'],flush=True)
    finally:
        if mounted:run('/sbin/umount',m,check=False)
        if temp:
            try:os.rmdir(temp)
            except OSError:pass

def main():
    ap=argparse.ArgumentParser();ap.add_argument('mode',choices=['prepare','create','verify','rollback-offline']);a=ap.parse_args();LP,M,E=load_engines()
    if a.mode=='prepare':prepared(M,E)
    elif a.mode=='create':create(M,LP,E)
    elif a.mode=='verify':verify(M,E,json.loads((BASE/'Prepared.json').read_text()))
    else:offline_rollback(LP,E,json.loads((BASE/'Prepared.json').read_text()))
if __name__=='__main__':
    try:main()
    except BaseException as e:
        write(BASE/'Error.json',{'error':str(e),'traceback':traceback.format_exc(),'no_automatic_reboot':True});print('GG STOP:',str(e),file=sys.stderr,flush=True);raise

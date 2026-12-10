#!/opt/local/bin/python3
"""Resume the existing SimpleBCM candidate. No USB, EFI, kernel or system writes."""
import gzip
import hashlib
import json
import os
import platform
import plistlib
import re
import struct
import subprocess
import sys
import time
import traceback
import zipfile
from pathlib import Path

ROOT = Path('/Users/OWNER/Documents/Codex/2026-11-27/vad-c-nu-reu-e-ti/work/simplebcm-native-ox7bgobf')
REPO = ROOT / 'SimpleBCM'
REFERENCE = ROOT / 'reference/GoldenGate'
KC = REFERENCE / 'System/Library/KernelCollections/BootKernelExtensions.kc'
PROFILE = ROOT / 'Profile-D.json'
PIN = 'cb1086d5ff4f908d81fc6637f63af6f094a34da76fa14d4c145717edb75ec42f'
UPSTREAM = 'fcec84c2afb00d28ff85d33e241afd826dfb5ae0'
BASE = '1EE06AEB-88A8-4D1D-BCD4-7775A31AD448'
EXPECTED = {'kernel': 27, 'version': '27.2.1', 'build': '26B131',
            'skywalk': 'A6EDB8DB-175B-3A49-8919-5769FCDB6BED',
            'wireless': '4C2B4969-2B92-3646-9512-C1769BE0F9A4',
            'ethernetSize': 288, 'poolSize': 192, 'ethernetSlots': 353}
RESOURCE = 'Resources/GoldenGate/EAPOLKernelABI.hpp.gz'

def require(ok, message):
    if not ok:
        raise RuntimeError(message)

def log(*args):
    print(*args, flush=True)

def sha(path):
    with Path(path).open('rb') as f:
        return hashlib.file_digest(f, 'sha256').hexdigest()

def git(*args, binary=False):
    return subprocess.check_output(['/usr/bin/git', *args], cwd=REPO,
                                   text=not binary)

def get_header(raw):
    s = gzip.decompress(raw).decode()
    def number(name):
        m = re.search(r'\b'+name+r'\s*=\s*(-?(?:0x[\da-fA-F]+|\d+))\s*;', s)
        require(m is not None, 'Constanta lipsa: '+name)
        return int(m.group(1), 0)
    def array(name):
        m = re.search(r'\b'+name+r'\s*\[\s*\]\s*=\s*\{([^}]+)\}', s, re.S)
        require(m is not None, 'Vector lipsa: '+name)
        return bytes(int(x.strip(), 0) for x in m.group(1).split(',') if x.strip())
    return {n: number(n) for n in ('kernelMountDelta','initCallOffset','initCallOriginal')} | {
        n: array(n) for n in ('mountEntryBytes','kernelMountBytes','initCallBytes')}

def direct_call(address, data):
    require(len(data)==5 and data[0]==0xe8,'Nu este CALL rel32.')
    return address + 5 + struct.unpack_from('<i', data, 1)[0]

def report_insns(insns, data, address):
    return [{'offset': a-address, 'length': length, 'asm': asm, 'hex': raw.hex()}
            for a, length, asm, raw in insns(data,address)]

def norm_asm(s):
    # Permit only relocation-like differences; never normalize ordinary constants,
    # stack/member offsets or register operands.
    s = re.sub(r'(?<![\w])[-+]?(?:0x[0-9a-fA-F]+|\d+)(?=\(%rip\))', 'DISP', s)
    if re.match(r'^(?:callq?|j[a-z]+)\s+[-+]?(?:0x[0-9a-fA-F]+|\d+)$',s):
        s = s.split()[0] + ' REL'
    return s

def compare_prefix(insns, old, new, address):
    a = report_insns(insns,old,address)
    b = report_insns(insns,new,address)
    diffs=[]
    require(len(a)==len(b),'Numar instructiuni diferit in kernel_mount.')
    for x,y in zip(a,b):
        if x['hex']==y['hex']:
            continue
        same_layout=x['offset']==y['offset'] and x['length']==y['length']
        same_ops=norm_asm(x['asm'])==norm_asm(y['asm'])
        reloc=('(%rip)' in x['asm'] and '(%rip)' in y['asm']) or (
            norm_asm(x['asm']).endswith(' REL') and norm_asm(y['asm']).endswith(' REL'))
        diffs.append({'old':x,'new':y,'relocation_only':bool(same_layout and same_ops and reloc)})
    return a,b,diffs

def regenerate(stage, oldraw):
    from kernel_collection import KernelCollection
    from native_abi import insns
    import prepare_goldengate as upstream
    old = get_header(oldraw)
    c=KernelCollection(KC)
    try:
        k=c.kernel
        require(c.version().split('.')[0]=='27','Kernel major diferit.')
        profile=json.loads(PROFILE.read_text())
        require(k.uuid==profile['kernel_uuid'],'UUID kernel diferit de captura.')
        entry=k.symbols['_vfs_mount_at_path']
        task=k.symbols['_bsdinit_task']
        load=k.symbols['_load_init_program']
        old_entry=old['mountEntryBytes']
        code=k.read(entry,len(old_entry))
        # The entire previously validated wrapper ends precisely with the call.
        require(code==old_entry,'Wrapperul de montare nu mai coincide cu upstream.')
        call=len(code)-5
        require(call>=8 and code[call-8:call]==bytes.fromhex('4c 8b 45 c8 41 56 41 57'),
                'Argumentele wrapperului nu coincid cu referinta.')
        wrapper=report_insns(insns,code,entry)
        require(wrapper[-1]['offset']==call and wrapper[-1]['length']==5,
                'CALL nu este o instructiune intreaga.')
        private=direct_call(entry+call,code[call:])
        delta=private-entry
        require(-65536<=delta<=65536 and delta==old['kernelMountDelta'],
                'Destinatie CALL diferita de rutina verificata upstream.')
        if '_kernel_mount' in k.symbols:
            require(k.symbols['_kernel_mount']==private,'Simbol kernel_mount diferit de CALL.')
        require(len(old['kernelMountBytes'])==0xa6,'Lungimea guardului upstream s-a schimbat.')
        mount=k.read(private,0xa6)
        (stage/'EAPOL-raw.json').write_text(json.dumps({
            'kernel_uuid':k.uuid,'entry':hex(entry),'target':hex(private),
            'old_mount_prefix':old['kernelMountBytes'].hex(),'new_mount_prefix':mount.hex(),
            'bsdinit_task':hex(task),'load_init_program':hex(load),
            'bsdinit_prefix':k.read(task,0xa0).hex(),
            'upstream_init_call':old['initCallBytes'].hex()},indent=2)+'\n')
        patterns=((0x14,bytes.fromhex('44 89 cb 4c 89 85 28 fe ff ff')),
                  (0x2e,bytes.fromhex('4c 8b 7d 18')),
                  (0xa2,bytes.fromhex('44 8b 7d 10')))
        require(all(mount[o:o+len(p)]==p for o,p in patterns),
                'Conventia kernel_mount cu opt argumente nu coincide.')
        before,after,diffs=compare_prefix(insns,old['kernelMountBytes'],mount,private)
        body=k.read(task,0xa0)
        matches=[]
        for i in range(3,len(body)-15):
            if (body[i-3:i+1]==b'\x48\x89\xdf\xe8' and body[i+5:i+7]==b'\xc7\x05'
                and body[i+11:i+15]==b'\x01\x00\x00\x00' and (task+i+1)%4==0
                and direct_call(task+i,body[i:i+5])==load):
                matches.append(i)
        require(len(matches)==1,'Apelul catre load_init_program nu este unic: '+str(matches))
        i=matches[0]
        init_bytes=body[i-3:i+15]
        instructions=report_insns(insns,body[:i+15],task)
        require(any(x['offset']==i and x['length']==5 for x in instructions),
                'Apel init nealiniat la instructiune.')
        relative=load-(task+i+5)
        require(-(1<<31)<=relative<(1<<31),'Displacement init in afara rel32.')
        # Independent comparison with the upstream verified call-site form.
        ib,ia,idiffs=compare_prefix(insns,old['initCallBytes'],init_bytes,task+i-3)
        evidence={'kernel_uuid':k.uuid,'kernel_version':c.version(),
                  'mount_entry':hex(entry),'mount_target':hex(private),
                  'private_symbol_present':'_kernel_mount' in k.symbols,
                  'mount_delta':delta,'mount_before':before,'mount_after':after,
                  'mount_changes':diffs,'init_before':ib,'init_after':ia,
                  'init_changes':idiffs,'init_offset_old':old['initCallOffset'],
                  'init_offset_new':i,'init_relative_old':old['initCallOriginal'],
                  'init_relative_new':relative,'init_target':hex(load),
                  'mount_wrapper_identical':True,'calling_convention_patterns_verified':True}
        (stage/'EAPOL-Evidence.json').write_text(json.dumps(evidence,indent=2)+'\n')
        log('Modificari instructiuni kernel_mount:',len(diffs),'init:',len(idiffs))
        require(all(x['relocation_only'] for x in diffs+idiffs),
                'Diferente de instructiuni care nu sunt doar relocari. Verifica EAPOL-Evidence.json.')
        # Reproduce the upstream header format; runtime memcmp guards stay intact.
        out=stage/'EAPOLKernelABI.hpp'
        out.write_text(upstream.header(out.name)+
            f'static constexpr intptr_t kernelMountDelta = {delta};\n'+
            'static const uint8_t mountEntryBytes[] = {\n'+upstream.initializer(code)+'\n};\n'+
            'static const uint8_t kernelMountBytes[] = {\n'+upstream.initializer(mount)+'\n};\n'+
            f'static constexpr size_t initCallOffset = {i};\n'+
            f'static constexpr int32_t initCallOriginal = {relative};\n'+
            'static const uint8_t initCallBytes[] = {\n'+upstream.initializer(init_bytes)+'\n};\n')
        packed=gzip.compress(out.read_bytes(),compresslevel=9,mtime=0)
        h=get_header(packed)
        require(h['mountEntryBytes']==k.read(entry,len(code)) and
                h['kernelMountBytes']==k.read(private,len(mount)) and
                h['initCallBytes']==k.read(task+i-3,len(init_bytes)) and
                h['initCallOriginal']==relative and h['kernelMountDelta']==delta and
                h['initCallOffset']==i,'Recitirea guardurilor regenerate a esuat.')
        (stage/'EAPOL-Guard.json').write_text(json.dumps({'mountEntry':True,'kernelMount':True,'initCall':True,
            'validation':'exact BootKC, upstream argument guards, instruction-level relocation comparison; no matching KDK independent verification'},indent=2)+'\n')
        log('GG_EAPOL_GUARDS_PASS',k.uuid)
        return packed
    finally:
        c.close()

def main():
    require(os.geteuid()!=0 and platform.system()=='Darwin' and platform.machine()=='x86_64',
            'Ruleaza pe iMac Intel, fara sudo.')
    require(ROOT.is_dir() and ROOT.resolve()==ROOT and ROOT.stat().st_uid==os.getuid(),'Director de lucru invalid.')
    require(sha(KC)==PIN,'BootKC nu coincide cu copia verificata.')
    profile=json.loads(PROFILE.read_text())
    require(profile['snapshot']==BASE and profile['upstream']==UPSTREAM and profile['measured_d']==EXPECTED,
            'Profil diferit de etapa verificata.')
    require(git('rev-parse','HEAD').strip()==UPSTREAM,'Revizie SimpleBCM diferita.')
    # Only the intended local profile should have been changed in tracked source.
    tracked=git('diff','--name-only').splitlines()
    require(set(tracked)<= {'Tools/system_profiles.py', RESOURCE},'Alte surse modificate: '+str(tracked))
    require('Tools/system_profiles.py' in tracked,'Profilul generat lipseste.')
    sys.path.insert(0,str(REPO/'Tools'))
    from system_profiles import SYSTEMS
    require(SYSTEMS['GoldenGate']==EXPECTED,'Profilul din sursa nu coincide cu profilul masurat.')
    os.environ.update(SIMPLEBCM_NATIVE_SOURCE='snapshot',SIMPLEBCM_NATIVE_REFRESH='GoldenGate',
                      SIMPLEBCM_REFERENCE_ROOT=str(ROOT/'reference'))
    os.environ.pop('PYTHONPATH',None)
    os.chdir(REPO)
    stage=ROOT/('resume-'+time.strftime('%Y%m%d-%H%M%S'))
    stage.mkdir(mode=0o700)
    log('Reiau:',ROOT,'\nRezultate:',stage)
    status='STOP';error=None
    try:
        oldraw=git('show',UPSTREAM+':'+RESOURCE,binary=True)
        (stage/'EAPOLKernelABI-upstream.hpp.gz').write_bytes(oldraw)
        packed=regenerate(stage,oldraw)
        resource=REPO/RESOURCE
        require(resource.read_bytes() in (oldraw,packed),'Resursa EAPOL a fost modificata de alta interventie.')
        resource.write_bytes(packed)
        require(resource.read_bytes()==packed,'Scrierea resursei locale nu a trecut.')
        args=[sys.executable,'-B','Tools/build.py','build','--configuration','Debug']
        log('>',*args)
        with (stage/'Build.log').open('w') as f:
            proc=subprocess.Popen(args,cwd=REPO,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,
                                  text=True,encoding='utf-8',errors='replace',bufsize=1)
            try:
                for line in proc.stdout:
                    print(line,end='',flush=True); f.write(line);f.flush()
                rc=proc.wait()
            except KeyboardInterrupt:
                proc.terminate();proc.wait();raise
            require(rc==0,'Build sau validare upstream esuata: '+str(rc))
        product=REPO/'build/DerivedData/Build/Products/Debug/SimpleBCM.kext'
        binary=product/'Contents/MacOS/SimpleBCM'
        meta=plistlib.loads((product/'Contents/Info.plist').read_bytes())
        require(meta['CFBundleIdentifier']=='cn.laobamac.SimpleBCM','Bundle ID diferit.')
        require(binary.is_file(),'Executabil lipsa.')
        log('GG_SIMPLEBCM_CANDIDATE',meta.get('CFBundleVersion'),sha(binary),product)
        status='CANDIDATE_BUILT_NOT_INSTALLED'
    except (Exception,KeyboardInterrupt) as exc:
        error=str(exc);log('STOP:',error)
        (stage/'Error.txt').write_text(traceback.format_exc())
    finally:
        (stage/'Result.json').write_text(json.dumps({'status':status,'error':error,'snapshot':BASE,
            'bootkc_sha256':PIN,'system_or_efi_modified':False,'candidate_dir':str(REPO)},indent=2)+'\n')
        out=Path.home()/'Desktop'/('GoldenGate-SimpleBCM-EAPOL-'+stage.name+'.zip')
        with zipfile.ZipFile(out,'x',zipfile.ZIP_DEFLATED) as z:
            for p in sorted(stage.iterdir()):
                if p.is_file():z.write(p,p.name)
            z.write(PROFILE,'Profile-D.json')
            for pattern in ('build/**/Validation*.json','build/**/manifest.json','build/Analysis-*.json'):
                for p in REPO.glob(pattern):
                    if p.is_file() and p.stat().st_size<5*1024*1024:
                        z.write(p,str(p.relative_to(REPO)))
        log('GG_RESULT_ARCHIVE:',out)
    return 0 if status=='CANDIDATE_BUILT_NOT_INSTALLED' else 1

if __name__=='__main__':
    sys.exit(main())

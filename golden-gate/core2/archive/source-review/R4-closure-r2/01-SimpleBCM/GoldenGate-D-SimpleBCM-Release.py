#!/opt/local/bin/python3
"""Build RELEASE from the locally validated DEBUG sources; no EFI or System access."""
import gzip
import hashlib
import json
import os
import platform
import plistlib
import subprocess
import sys
import time
from pathlib import Path

ROOT = Path.home() / 'Documents/Codex/2026-11-27/vad-c-nu-reu-e-ti/work/simplebcm-native-ox7bgobf'
REPO = ROOT / 'SimpleBCM'
KC = ROOT / 'reference/GoldenGate/System/Library/KernelCollections/BootKernelExtensions.kc'
REV = 'fcec84c2afb00d28ff85d33e241afd826dfb5ae0'
KC_SHA = 'cb1086d5ff4f908d81fc6637f63af6f094a34da76fa14d4c145717edb75ec42f'
DEBUG_SHA = '4968ddacfe4aecada70d675f63db44ae78923c87106c0168ece053bb28836034'
FINGERPRINT = 'ae3ef4959982c66d53bbbc94f4512a882f54924b9ba1fa220c410678a08692bd'
EAPOL_SHA = 'c04c9f020a231c6c6a408cd57bed794540cea7044d08f6aaa32cda94878fd752'
REPORT_SHA = '60ba0f8443905dfd1b1cbb3e763aa293a7718159afc19e538fd20468566ab3c9'
RESOURCE = 'Resources/GoldenGate/EAPOLKernelABI.hpp.gz'
PRODUCTS = REPO / 'build/DerivedData/Build/Products'

def require(ok, message):
    if not ok:
        raise RuntimeError(message)

def digest(path):
    with Path(path).open('rb') as f:
        return hashlib.file_digest(f, 'sha256').hexdigest()

def fingerprint():
    # Exact source fingerprint algorithm from the pinned upstream Tools/build.py.
    files = [REPO / name for name in ('README.md', 'README.en.md', 'NOTICE.md')]
    for folder in ['SimpleBCM', 'SimpleBCM.xcodeproj', 'Config', 'Tools', 'Probe', 'Docs', 'Resources', '.github']:
        files.extend(p for p in (REPO / folder).rglob('*') if p.is_file() and '__pycache__' not in p.parts and 'xcuserdata' not in p.parts and p.name != '.DS_Store')
    hashes = {str(p.relative_to(REPO)): digest(p) for p in sorted(files)}
    return hashlib.sha256(json.dumps(hashes, sort_keys=True).encode()).hexdigest()

def verify_report(debug, release, binary_sha):
    require(release['version'] == '1.2.2' and release['configuration'] == 'Release', 'Raportul nu este RELEASE 1.2.2.')
    require(release['sourceFingerprint'] == FINGERPRINT and release['sha256'] == binary_sha, 'Amprente RELEASE diferite.')
    require(release['systemProfiles'] == debug['systemProfiles'], 'Profilurile ABI s-au schimbat.')
    require(release['skywalkBackend'] == 'native' and release['driverLoading'] == 'embedded', 'Backend diferit.')
    for field in ('payloads', 'payloadStorage', 'nativeAdapter'):
        require(release[field] == debug[field], 'Payload sau adaptor diferit: '+field)
    d = {p['system']:p for p in debug['nativeTargets']}
    r = {p['system']:p for p in release['nativeTargets']}
    require(set(r)==set(d), 'Tinte de validare diferite.')
    for name, target in r.items():
        require(not target['unmatchedImports'], 'Importuri nerezolvate: '+name)
        for key in ('build','referenceKind','kernel','uuid','nativeVtableGuards','runtimeVtableGuards','runtimeClassGuards'):
            require(target[key]==d[name][key], 'Validare diferita: '+name+'/'+key)
    require(release['relocationValidation']==debug['relocationValidation'], 'Verificarile de relocare difera.')
    for name in d:
        require(release['nativeABIValidation'][name]['checks']==debug['nativeABIValidation'][name]['checks'], 'Verificari ABI diferite: '+name)
    require(release['radioPolicyValidation']['passed'], 'Validarea radio a esuat.')

def main():
    require(os.geteuid()!=0 and platform.system()=='Darwin' and platform.machine()=='x86_64', 'Ruleaza pe iMac Intel, fara sudo.')
    require(REPO.is_dir() and REPO.resolve()==REPO and REPO.stat().st_uid==os.getuid(), 'Directorul de lucru verificat nu a fost gasit.')
    head = subprocess.check_output(['/usr/bin/git','-C',str(REPO),'rev-parse','HEAD'],text=True).strip()
    require(head==REV,'Revizie upstream diferita.')
    require(digest(KC)==KC_SHA, 'BootKC de referinta diferit.')
    require(hashlib.sha256(gzip.decompress((REPO/RESOURCE).read_bytes())).hexdigest()==EAPOL_SHA,'Corectia EAPOL nu coincide cu cea validata.')
    require(fingerprint()==FINGERPRINT,'Sursele difera fata de DEBUG. Nu construiesc.')
    debug_bin = PRODUCTS/'Debug/SimpleBCM.kext/Contents/MacOS/SimpleBCM'
    debug_report = REPO/'build/Validation-Debug.json'
    require(digest(debug_bin)==DEBUG_SHA,'Binarul DEBUG de referinta difera.')
    require(digest(debug_report)==REPORT_SHA,'Raportul DEBUG de referinta difera.')
    debug = json.loads(debug_report.read_text())
    env = os.environ.copy()
    env.pop('PYTHONPATH',None)
    env.pop('PYTHONOPTIMIZE',None)
    env.update(SIMPLEBCM_NATIVE_SOURCE='snapshot',SIMPLEBCM_NATIVE_REFRESH='GoldenGate',SIMPLEBCM_REFERENCE_ROOT=str(ROOT/'reference'))
    stamp = time.strftime('%Y%m%d-%H%M%S')
    log = ROOT/('Release-'+stamp+'.log')
    print('Surse, profil ABI, EAPOL si DEBUG: identice cu referinta verificata.',flush=True)
    print('Construiesc RELEASE si rulez validarile upstream. Jurnal:',log,flush=True)
    with log.open('x') as f:
        result = subprocess.run([sys.executable,'-B','Tools/build.py','build','--configuration','Release'],cwd=REPO,env=env,stdout=f,stderr=subprocess.STDOUT)
    if result.returncode:
        print('\n'.join(log.read_text(errors='replace').splitlines()[-35:]),flush=True)
        raise RuntimeError('Compilarea sau validarea RELEASE a esuat; vezi jurnalul.')
    product=PRODUCTS/'Release/SimpleBCM.kext'
    binary=product/'Contents/MacOS/SimpleBCM'
    report_path=REPO/'build/Validation-Release.json'
    release=json.loads(report_path.read_text())
    binary_sha=digest(binary)
    verify_report(debug,release,binary_sha)
    require(fingerprint()==FINGERPRINT and digest(debug_bin)==DEBUG_SHA,'Sursele sau DEBUG s-au modificat in timpul construirii.')
    info=plistlib.loads((product/'Contents/Info.plist').read_bytes())
    require(info['CFBundleIdentifier']=='cn.laobamac.SimpleBCM' and info['CFBundleVersion']=='1.2.2','Identitate kext diferita.')
    subprocess.run(['/usr/bin/lipo','-verify_arch','x86_64',str(binary)],check=True)
    print('GG_SIMPLEBCM_RELEASE_READY',binary_sha,flush=True)
    print('Kext:',product,flush=True)
    print('Raport:',report_path,flush=True)
    print('EFI si System nemodificate. Pastreaza DEBUG ca backup.',flush=True)
    subprocess.run(['/usr/bin/open','-R',str(product)],check=False)

if __name__=='__main__':
    try:
        main()
    except (Exception,KeyboardInterrupt) as e:
        print('STOP:',e,file=sys.stderr,flush=True)
        sys.exit(1)

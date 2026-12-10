#!/usr/bin/env python3
"""Rebuild stable SimpleBCM 1.2.1 with the previously validated local MBP91 adaptation.
No EFI, System, OCLP, PSP, or original 1.2.2 source writes. No sudo.
"""
import argparse
import gzip
import hashlib
import json
import os
import platform
import plistlib
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

ALPHA = 'fcec84c2afb00d28ff85d33e241afd826dfb5ae0'
STABLE = 'ced5aa3795023e2a5698ed2e70fd95536377995e'
FINGERPRINT = 'ae3ef4959982c66d53bbbc94f4512a882f54924b9ba1fa220c410678a08692bd'
KC_SHA = 'cb1086d5ff4f908d81fc6637f63af6f094a34da76fa14d4c145717edb75ec42f'
EAPOL_SHA = 'c04c9f020a231c6c6a408cd57bed794540cea7044d08f6aaa32cda94878fd752'
EAPOL = 'Resources/GoldenGate/EAPOLKernelABI.hpp.gz'
FOLDERS = ('SimpleBCM', 'SimpleBCM.xcodeproj', 'Config', 'Tools', 'Probe', 'Docs', 'Resources', '.github')
TOP_FILES = ('README.md', 'README.en.md', 'NOTICE.md')
# Exact reverse of the eight one-line changes in upstream fcec84c,
# verified against its commit diff and the official v1.2.1 tag.
EDITS = {
    'Config/Kernel.xcconfig': ('MODULE_VERSION = 1.2.2', 'MODULE_VERSION = 1.2.1'),
    'README.en.md': ('badge/version-1.2.2-2563eb', 'badge/version-1.2.1-2563eb'),
    'README.md': ('badge/version-1.2.2-2563eb', 'badge/version-1.2.1-2563eb'),
    'SimpleBCM/Bridge.cpp': ('service->setProperty("AdapterVersion", "1.2.2");', 'service->setProperty("AdapterVersion", "1.2.1");'),
    'SimpleBCM/Info.plist': ('<key>OSBundleCompatibleVersion</key>\n\t<string>1.2.2</string>', '<key>OSBundleCompatibleVersion</key>\n\t<string>1.2.1</string>'),
    'SimpleBCM/RadioPolicy.hpp': ('RadioPolicyVersion = "1.2.2";', 'RadioPolicyVersion = "1.2.1";'),
    'Tools/clm_policy.py': ("POLICY_VERSION = '1.2.2'", "POLICY_VERSION = '1.2.1'"),
    'Tools/embed.py': ("VERSION = '1.2.2'", "VERSION = '1.2.1'"),
}
PRODUCT = 'build/DerivedData/Build/Products/Release/SimpleBCM.kext'
REPORT = 'build/Validation-Release.json'
DEFAULT_REPO = Path.home() / 'Documents/Codex/2026-11-27/vad-c-nu-reu-e-ti/work/simplebcm-native-ox7bgobf/SimpleBCM'


def require(ok, message):
    if not ok:
        raise RuntimeError(message)


def digest(path):
    h = hashlib.sha256()
    with Path(path).open('rb') as f:
        for chunk in iter(lambda: f.read(1024 * 1024), b''):
            h.update(chunk)
    return h.hexdigest()


def file_map(root):
    files = [root / n for n in TOP_FILES]
    for folder in FOLDERS:
        files.extend(p for p in (root / folder).rglob('*') if p.is_file() and
                     '__pycache__' not in p.parts and 'xcuserdata' not in p.parts and p.name != '.DS_Store')
    return {str(p.relative_to(root)): digest(p) for p in sorted(files)}


def fingerprint(mapping):
    return hashlib.sha256(json.dumps(mapping, sort_keys=True).encode()).hexdigest()


def reverse_release(root, baseline):
    expected = dict(baseline)
    for rel, (old, new) in EDITS.items():
        path = root / rel
        require(path.is_file() and not path.is_symlink(), 'Fisier de versiune invalid: ' + rel)
        content = path.read_bytes()
        require(content.count(old.encode()) == 1, 'Declaratie upstream diferita: ' + rel)
        updated = content.replace(old.encode(), new.encode(), 1)
        path.write_bytes(updated)
        expected[rel] = hashlib.sha256(updated).hexdigest()
    after = file_map(root)
    require(after == expected, 'Modificari neasteptate in sursele 1.2.1.')
    require({k for k in baseline if baseline[k] != after[k]} == set(EDITS), 'Diferenta nu coincide cu cele opt modificari upstream.')
    return after


def eapol_sha(root):
    return hashlib.sha256(gzip.decompress((root / EAPOL).read_bytes())).hexdigest()


def read_json(path):
    return json.loads(path.read_text())


def compare_validation(old, new):
    # Versioned radio-policy metadata may legitimately differ; check validation
    # and functional payload/ABI data, not the version-specific report hash.
    require(new['version'] == '1.2.1' and new['configuration'] == 'Release', 'Raportul nou nu este RELEASE 1.2.1.')
    for key in ('systemProfiles', 'nativeAdapter', 'payloads', 'payloadStorage', 'skywalkBackend', 'driverLoading', 'relocationValidation'):
        require(new[key] == old[key], 'Regresie fata de adaptarea validata: ' + key)
    require(new['skywalkBackend'] == 'native' and new['driverLoading'] == 'embedded', 'Backend neasteptat.')
    d = {t['system']: t for t in old['nativeTargets']}
    r = {t['system']: t for t in new['nativeTargets']}
    require(d.keys() == r.keys() and 'GoldenGate' in r, 'Tinte ABI diferite.')
    for name in d:
        for key in ('build', 'referenceKind', 'kernel', 'uuid', 'nativeVtableGuards', 'runtimeVtableGuards', 'runtimeClassGuards'):
            require(d[name][key] == r[name][key], 'Profil diferit: ' + name + '/' + key)
        require(r[name]['unmatchedImports'] == [], 'Importuri nerezolvate: ' + name)
        require(new['nativeABIValidation'][name]['checks'] == old['nativeABIValidation'][name]['checks'], 'Verificari ABI diferite: ' + name)
    require(new['radioPolicyValidation']['passed'] is True, 'Validarea radio a esuat.')
    return r['GoldenGate']


def self_test():
    # Exercise exact reverse edits and rejection paths without macOS build inputs.
    with tempfile.TemporaryDirectory() as td:
        root = Path(td)
        for folder in FOLDERS:
            (root / folder).mkdir(parents=True, exist_ok=True)
        for name in TOP_FILES:
            (root / name).write_bytes(b'unchanged\n')
        for name, (old, new) in EDITS.items():
            (root / name).parent.mkdir(parents=True, exist_ok=True)
            (root / name).write_bytes(('prefix\n' + old + '\nsuffix\n').encode())
        resource = root / EAPOL
        resource.parent.mkdir(parents=True, exist_ok=True)
        resource.write_bytes(gzip.compress(b'unchanged EAPOL fixture'))
        before = file_map(root)
        after = reverse_release(root, before)
        assert len(set(k for k in before if before[k] != after[k])) == 8
        assert before[EAPOL] == after[EAPOL]
        for name, (_, new) in EDITS.items():
            assert (root / name).read_bytes() == ('prefix\n' + new + '\nsuffix\n').encode()
        try:
            reverse_release(root, after)
        except RuntimeError:
            pass
        else:
            raise AssertionError('Repeated reverse should be rejected')
    import copy
    old = dict(version='1.2.2', configuration='Release', systemProfiles=[{'build': '26B131'}],
               nativeAdapter={'a': 1}, payloads=[{'p': 1}], payloadStorage={'size': 1},
               skywalkBackend='native', driverLoading='embedded', relocationValidation=[{'passed': True}],
               nativeTargets=[dict(system='GoldenGate', build='26B131', referenceKind='kernel-collection', kernel='27.2.0',
                                   uuid='fixture', nativeVtableGuards=353, runtimeVtableGuards=1, runtimeClassGuards=1,
                                   unmatchedImports=[])], nativeABIValidation={'GoldenGate': {'checks': ['test']}},
               radioPolicyValidation={'passed': True})
    new = copy.deepcopy(old)
    new['version'] = '1.2.1'
    assert compare_validation(old, new)['build'] == '26B131'
    for key, value in [('systemProfiles', []), ('payloads', []), ('nativeABIValidation', {'GoldenGate': {'checks': []}}),
                       ('radioPolicyValidation', {'passed': False}), ('version', '1.2.2')]:
        damaged = copy.deepcopy(new)
        damaged[key] = value
        try:
            compare_validation(old, damaged)
        except RuntimeError:
            pass
        else:
            raise AssertionError('Unexpected acceptance of ' + key)
    print('SELF_TEST PASS: exact eight-file reverse, unchanged EAPOL, repeated-edit rejection, validation parity, five regression rejections.')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--repo', type=Path, default=DEFAULT_REPO)
    parser.add_argument('--self-test', action='store_true')
    args = parser.parse_args()
    if args.self_test:
        self_test()
        return
    require(platform.system() == 'Darwin' and platform.machine() == 'x86_64' and os.geteuid() != 0,
            'Ruleaza pe iMac Intel, fara sudo.')
    require(sys.version_info >= (3, 11), 'Este necesar Python 3.11 sau mai nou (MacPorts).')
    src = args.repo.expanduser().resolve(strict=True)
    require(src.is_dir() and src.stat().st_uid == os.getuid(), 'Sursa nu apartine utilizatorului.')
    head = subprocess.check_output(['/usr/bin/git', '-C', str(src), 'rev-parse', 'HEAD'], text=True).strip()
    require(head == ALPHA, 'Revizia sursei difera de adaptarea alpha verificata.')
    base = file_map(src)
    require(fingerprint(base) == FINGERPRINT, 'Sursele locale nu coincid cu adaptarea originala validata.')
    require(eapol_sha(src) == EAPOL_SHA, 'Corectia EAPOL difera de cea validata.')
    reference = src.parent / 'reference'
    kc = reference / 'GoldenGate/System/Library/KernelCollections/BootKernelExtensions.kc'
    require(digest(kc) == KC_SHA, 'Referinta BootKC difera de cea folosita pentru adaptare.')
    old = read_json(src / REPORT)
    old_bin = src / PRODUCT / 'Contents/MacOS/SimpleBCM'
    require(old['version'] == '1.2.2' and old['configuration'] == 'Release' and
            old['sourceFingerprint'] == fingerprint(base) and old['sha256'] == digest(old_bin),
            'Artefactul/raportul 1.2.2 nu corespunde surselor de referinta.')
    require((src / '.research').is_dir(), 'Dependintele de compilare locale .research lipsesc.')
    out = Path(tempfile.mkdtemp(prefix='SimpleBCM-1.2.1-MBP91-', dir=Path.home() / 'Desktop'))
    stage = out / 'source'
    stage.mkdir()
    print('Director nou:', out, flush=True)
    print('GG_SOURCE_122_VERIFIED: cod, EAPOL, referinta si RELEASE existente.', flush=True)
    # Independent copies: never run build or reverse-release in the old tree.
    for folder in (*FOLDERS, '.research'):
        require((src / folder).is_dir(), 'Director lipsa: ' + folder)
        shutil.copytree(src / folder, stage / folder, symlinks=False,
                        ignore=shutil.ignore_patterns('__pycache__', 'xcuserdata', '.DS_Store'))
    for name in TOP_FILES:
        shutil.copy2(src / name, stage / name)
    require(file_map(stage) == base, 'Copia surselor nu coincide cu originalul.')
    after = reverse_release(stage, base)
    require(eapol_sha(stage) == EAPOL_SHA, 'Corectia EAPOL nu a fost conservata.')
    print('GG_STABLE_SOURCE_READY base=' + STABLE + ' changes=8 adaptation_preserved=1', flush=True)
    env = os.environ.copy()
    for k in tuple(env):
        if k.startswith('SIMPLEBCM_') or k in ('PYTHONPATH', 'PYTHONHOME', 'PYTHONOPTIMIZE'):
            env.pop(k, None)
    env.update(SIMPLEBCM_NATIVE_SOURCE='snapshot', SIMPLEBCM_NATIVE_REFRESH='GoldenGate',
               SIMPLEBCM_REFERENCE_ROOT=str(reference), PYTHONDONTWRITEBYTECODE='1')
    env['PATH'] = '/opt/local/bin:/usr/bin:/bin:/usr/sbin:/sbin:' + env.get('PATH', '')
    log = out / 'Build-Release.log'
    print('Compilare RELEASE 1.2.1 si validare upstream; jurnal:', log, flush=True)
    with log.open('x') as stream:
        rc = subprocess.run([sys.executable, '-B', 'Tools/build.py', 'build', '--configuration', 'Release'],
                            cwd=stage, env=env, stdout=stream, stderr=subprocess.STDOUT).returncode
    if rc:
        print('\n'.join(log.read_text(errors='replace').splitlines()[-40:]), flush=True)
        raise RuntimeError('Compilare sau validare esuata. Nu exista kext validat pentru instalare.')
    report_path = stage / REPORT
    new = read_json(report_path)
    kext = stage / PRODUCT
    binary = kext / 'Contents/MacOS/SimpleBCM'
    sha = digest(binary)
    require(new['sourceFingerprint'] == fingerprint(after) and new['sha256'] == sha, 'Raport nou neconcordant.')
    require(file_map(stage) == after and file_map(src) == base and digest(old_bin) == old['sha256'],
            'Sursele sau binarul original s-au modificat.')
    target = compare_validation(old, new)
    info = plistlib.loads((kext / 'Contents/Info.plist').read_bytes())
    require(info['CFBundleIdentifier'] == 'cn.laobamac.SimpleBCM' and
            all(info.get(k) == '1.2.1' for k in ('CFBundleVersion', 'CFBundleShortVersionString', 'OSBundleCompatibleVersion')),
            'Identitate/versiune kext diferita.')
    subprocess.run(['/usr/bin/lipo', str(binary), '-verify_arch', 'x86_64'], check=True)
    uuid = subprocess.check_output(['/usr/bin/dwarfdump', '--uuid', str(binary)], text=True).strip()
    dest = out / 'SimpleBCM.kext'
    subprocess.run(['/usr/bin/ditto', str(kext), str(dest)], check=True)
    require(digest(dest / 'Contents/MacOS/SimpleBCM') == sha and
            (dest / 'Contents/Info.plist').read_bytes() == (kext / 'Contents/Info.plist').read_bytes(), 'Copia finala difera.')
    shutil.copy2(report_path, out / 'Validation-Release.json')
    receipt = {'version': '1.2.1', 'configuration': 'Release', 'stable_upstream': STABLE, 'adapted_source_upstream': ALPHA,
               'reversed_upstream_paths': sorted(EDITS), 'source_fingerprint': fingerprint(after),
               'eapol_sha256': EAPOL_SHA, 'reference_bootkc_sha256': KC_SHA,
               'sha256': sha, 'uuid': uuid, 'golden_target': target,
               'original_122_sha256': old['sha256'], 'hardware_validation': 'not-run',
               'system_efi_writes': False}
    (out / 'GG-Receipt.json').write_text(json.dumps(receipt, indent=2) + '\n')
    print('GG_SIMPLEBCM_121_MBP91_READY', flush=True)
    print('SHA256:', sha, '\n' + uuid, '\nKext:', dest, '\nValidare:', out / 'Validation-Release.json', flush=True)
    print('Hardware PASS ramane de verificat. Versiunea 1.2.2, EFI si System nemodificate.', flush=True)
    subprocess.run(['/usr/bin/open', '-R', str(dest)], check=False)


if __name__ == '__main__':
    try:
        main()
    except (Exception, KeyboardInterrupt) as exc:
        print('STOP:', exc, file=sys.stderr, flush=True)
        sys.exit(1)

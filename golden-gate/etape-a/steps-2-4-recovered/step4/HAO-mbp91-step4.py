#!/usr/bin/env python3
"""HAO MacBookPro9,1 step 4: pinned OCLP sources, Python wheels and base EFI.

Run in the checkout completed by step 3, using Python 3.14, without sudo.
Downloads are checked against the existing pinned rows. No pip/global installs.
The generated EFI is a BASE only: Hao's image-specific kernel/runtime additions
are not made here. This program does not run install, bless or disk utilities.
"""
from __future__ import annotations

import argparse
import datetime as dt
import hashlib
import json
import os
from pathlib import Path, PurePosixPath
import plistlib
import re
import shlex
import shutil
import subprocess
import sys
import tarfile
import tempfile
import traceback
from urllib.parse import quote, urlparse
import zipfile

PIN = '6bd75aab112d1078acd8e75180eb510672461365'
OCLP_PIN = 'e2107e05d9ce574e9ac3fd8b223e20a2edb7ba53'
OCLP_TREE = '77b788410c4d5d73029d1c3845305eecd8d169eb'
BUILDER_BLOB = '58c4f0ec493f9b72806da2f2da4e006211b5e94f'
OC_SHA = '2608743afe81001114a85b6fba6555edbc43813b82538e1f70220aeb0662d8be'
OC_FILE = 'OpenCore-1.0.5-RELEASE.zip'
OC_URL = 'https://github.com/acidanthera/OpenCorePkg/releases/download/1.0.5/' + OC_FILE
PY312_NAME = 'cpython-3.12.14+20260924-x86_64-apple-darwin-install_only.tar.gz'
PY312_SHA = '0d6a4a299908123f00bc844df737603f047ff9eba14fda6cad83f3cf3cb3a2af'
PY312_URL = ('https://github.com/astral-sh/python-build-standalone/releases/download/'
             '20260924/cpython-3.12.14%2B20260924-x86_64-apple-darwin-install_only.tar.gz')
MARK = 'hao-mbp91-step4-v1'
MODEL, BOARD = 'MacBookPro9,1', 'Mac-4B7AC7E43945597E'
BUILDER = 'pipeline/stages/build-efi.py'
TARGET = 'pipeline/targets/mbp91.json'
EFI_REL = 'store/artifacts/mbp91-base-efi-v1'
SOURCE_REL = 'store/artifacts/mbp91-oclp-source-v1'
WIFI_OVERRIDE = {'vendor_id': '0x14e4', 'device_id': '0x43ba',
                 'oclp_chipset': 'AirportBrcmNIC'}

WIFI_HELPER = '''
# BEGIN HAO-MBP91-WIFI-V1
# The build host is never probed. The override is restricted to the measured
# MBP9,1 + BCM43602 combination; OCLP itself selects the corresponding kexts.
def _mbp91_wireless_override(recipe, device_probe, smbios_data):
    value = recipe.get('efi_build', {}).get('wireless_override')
    if value is None:
        return None
    expected = {'vendor_id': '0x14e4', 'device_id': '0x43ba',
                'oclp_chipset': 'AirportBrcmNIC'}
    if (recipe.get('model') != 'MacBookPro9,1' or
            recipe.get('board_id') != 'Mac-4B7AC7E43945597E' or value != expected):
        raise ValueError('unreviewed target wireless override')
    pci = recipe.get('oclp_hardware_profile', {}).get('pci', [])
    if not any(str(d.get('vendor_id', '')).lower() == '0x14e4' and
               str(d.get('device_id', '')).lower() == '0x43ba' and
               str(d.get('class_code', '')).lower() == '0x028000' for d in pci):
        raise ValueError('BCM43602 missing from the recorded target hardware')
    model = recipe['model']
    previous = smbios_data.smbios_dictionary[model]
    replacement = dict(previous)
    replacement['Wireless Model'] = device_probe.Broadcom.Chipsets.AirportBrcmNIC
    smbios_data.smbios_dictionary[model] = replacement
    return previous
# END HAO-MBP91-WIFI-V1

'''


def jbytes(value):
    return (json.dumps(value, indent=2, ensure_ascii=False) + '\n').encode('utf-8')


def sha_file(path):
    h = hashlib.sha256()
    with Path(path).open('rb') as stream:
        for part in iter(lambda: stream.read(1 << 20), b''):
            h.update(part)
    return h.hexdigest()


def blob_sha(data):
    return hashlib.sha1(b'blob ' + str(len(data)).encode() + b'\0' + data).hexdigest()


def atomic(path, data, mode=None):
    path = Path(path)
    path.parent.mkdir(parents=True, exist_ok=True)
    if path.is_symlink():
        raise ValueError('Nu suprascriu un link simbolic: ' + str(path))
    if mode is None:
        mode = (path.stat().st_mode & 0o777) if path.exists() else 0o644
    fd, temporary = tempfile.mkstemp(prefix='.hao-step4-', dir=path.parent)
    try:
        with os.fdopen(fd, 'wb') as stream:
            stream.write(data)
        os.chmod(temporary, mode)
        os.replace(temporary, path)
    finally:
        if os.path.exists(temporary):
            os.unlink(temporary)


def patch_builder(original):
    """A small target-data extension; leaves every unmodified model unchanged."""
    text = original.decode('utf-8')
    replacements = [
        ('\ndef build(source, site, target, revision, opencore, out):',
         '\n' + WIFI_HELPER + 'def build(source, site, target, revision, opencore, out):'),
        ('    from opencore_legacy_patcher.efi_builder.build import BuildOpenCore',
         '    from opencore_legacy_patcher.efi_builder.build import BuildOpenCore\n'
         '    from opencore_legacy_patcher.datasets import smbios_data'),
        ("        BuildOpenCore(recipe['model'], configuration)",
         "        previous_model_data = _mbp91_wireless_override(recipe, device_probe, smbios_data)\n"
         "        try:\n"
         "            BuildOpenCore(recipe['model'], configuration)\n"
         "        finally:\n"
         "            if previous_model_data is not None:\n"
         "                smbios_data.smbios_dictionary[recipe['model']] = previous_model_data"),
        ("        config['#Revision']['OpenCore-Version'] = selected[1]+' - '+selected[2]",
         "        config['#Revision']['OpenCore-Version'] = selected[1]+' - '+selected[2]\n"
         "        if recipe.get('efi_build', {}).get('wireless_override'):\n"
         "            config['#Revision']['Hardware-Wifi'] = '0x14e4:0x43ba'"),
        ("                      scope='base EFI; image-specific hao additions are applied during image assembly')",
         "                      wireless_override=recipe.get('efi_build', {}).get('wireless_override'),\n"
         "                      scope='base EFI; image-specific hao additions are applied during image assembly')"),
    ]
    for old, new in replacements:
        if text.count(old) != 1:
            raise ValueError('Constructorul EFI nu corespunde versiunii analizate; modificarea a fost oprita.')
        text = text.replace(old, new, 1)
    compile(text, BUILDER, 'exec')
    return text.encode('utf-8')


def parse_row(text):
    lines = [s.split('#', 1)[0].strip() for s in text.splitlines()]
    lines = [s for s in lines if s]
    if len(lines) != 1:
        raise ValueError('Intrarea de build trebuie sa aiba o singura linie de date.')
    parts = lines[0].split(None, 1)
    if len(parts) != 2 or not re.fullmatch(r'[a-f0-9]{64}', parts[0]):
        raise ValueError('Intrarea nu are un SHA-256 fixat: ' + lines[0])
    rel = PurePosixPath(parts[1])
    if rel.is_absolute() or '..' in rel.parts or not rel.parts or rel.parts[0] != 'store':
        raise ValueError('Cale de build neacceptata: ' + str(rel))
    return parts[0], str(rel)


def wheel_coordinates(filename):
    if not filename.endswith('.whl'):
        raise ValueError('Nu este un wheel: ' + filename)
    parts = filename[:-4].split('-')
    if len(parts) not in (5, 6):
        raise ValueError('Nume wheel neasteptat: ' + filename)
    dist, version = parts[:2]
    if not re.fullmatch(r'[A-Za-z0-9_.]+', dist + version):
        raise ValueError('Identitate wheel invalida.')
    python_tag, abi, platform_tag = parts[-3:]
    if platform_tag != 'any' and not any(
            t.startswith('macosx_') and t.endswith(('_universal2', '_x86_64'))
            for t in platform_tag.split('.')):
        raise ValueError('Wheel-ul fixat nu este pentru macOS Intel: ' + filename)
    # These are OCLP's *kit* dependencies. They run under the pinned 3.12,
    # not the user's Python 3.14 that orchestrates the build.
    if abi not in ('none', 'abi3') and not (python_tag == 'cp312' and abi == 'cp312'):
        raise ValueError('ABI incompatibil cu interpretul OCLP 3.12: ' + filename)
    if abi == 'abi3':
        match = re.fullmatch(r'cp3([0-9]+)', python_tag)
        if not match or int(match[1]) > 12:
            raise ValueError('ABI stabil prea nou pentru Python 3.12: ' + filename)
    return dist.replace('_', '-'), version


def wifi_in_target(target):
    if target.get('model') != MODEL or target.get('board_id') != BOARD:
        raise ValueError('Tinta nu este MacBookPro9,1 asteptata.')
    return any(d.get('vendor_id') == '0x14e4' and d.get('device_id') == '0x43ba'
               and d.get('class_code') == '0x028000'
               for d in target.get('oclp_hardware_profile', {}).get('pci', []))


def inside(root, rel):
    p = PurePosixPath(str(rel).replace('\\', '/'))
    if p.is_absolute() or '..' in p.parts:
        raise ValueError('Cale relativa invalida: ' + str(rel))
    result = Path(root).joinpath(*p.parts)
    if not result.resolve().is_relative_to(Path(root).resolve()):
        raise ValueError('Calea iese din EFI: ' + str(rel))
    return result


def inspect_efi(root):
    root = Path(root)
    oc = root / 'EFI/OC'
    config = plistlib.loads((oc / 'config.plist').read_bytes())
    if config.get('#Revision', {}).get('Hardware-Wifi') != '0x14e4:0x43ba':
        raise ValueError('EFI nu inregistreaza selectia BCM43602.')
    active = {x['BundlePath']: x for x in config['Kernel']['Add'] if x.get('Enabled')}
    required = ('IOSkywalkFamily.kext', 'IO80211FamilyLegacy.kext',
                'IO80211FamilyLegacy.kext/Contents/PlugIns/AirPortBrcmNIC.kext',
                'AirPortBrcmNIC-Tahoe.kext')
    for name in required:
        if name not in active:
            raise ValueError('Kext Wi-Fi necesar neactivat: ' + name)
    forbidden = ('corecaptureElCap.kext', 'IO80211ElCap.kext')
    if any(n.startswith(forbidden) for n in active):
        raise ValueError('EFI inca selecteaza componentele BCM4331.')
    blocks = [x for x in config['Kernel']['Block'] if x.get('Enabled') and
              x.get('Identifier') == 'com.apple.iokit.IOSkywalkFamily']
    if not blocks:
        raise ValueError('Lipseste blocarea IOSkywalkFamily nativ, ceruta de profilul OCLP.')
    for name, item in active.items():
        bundle = inside(oc / 'Kexts', name)
        if not bundle.is_dir():
            raise ValueError('Kext lipsa: ' + name)
        for key in ('PlistPath', 'ExecutablePath'):
            rel = item.get(key)
            if rel and not inside(bundle, rel).is_file():
                raise ValueError('Fisier kext lipsa: ' + name + '/' + rel)
    for item in config.get('ACPI', {}).get('Add', []):
        if item.get('Enabled') and not inside(oc / 'ACPI', item['Path']).is_file():
            raise ValueError('ACPI lipsa: ' + item['Path'])
    for item in config.get('UEFI', {}).get('Drivers', []):
        if isinstance(item, dict) and item.get('Enabled') and not inside(oc / 'Drivers', item['Path']).is_file():
            raise ValueError('Driver UEFI lipsa: ' + item['Path'])
    if not (oc / 'OpenCore.efi').is_file():
        raise ValueError('OpenCore.efi lipseste.')
    bootstrap = [p for p in (root / 'EFI/BOOT/BOOTx64.efi', root / 'EFI/BOOT/BOOTX64.EFI',
                             root / 'System/Library/CoreServices/boot.efi') if p.is_file()]
    if not bootstrap:
        raise ValueError('Lipseste executabilul de bootstrap.')
    return {
        'active_kexts': list(active),
        'wireless_kexts': {n: {k: active[n].get(k) for k in ('Enabled', 'MinKernel', 'MaxKernel')}
                          for n in required},
        'wireless_block': blocks,
        'bootstrap': [str(p.relative_to(root)) for p in bootstrap],
        'scope': 'base EFI file structure, OCLP Wi-Fi selection and config validation only',
    }


class Job:
    def __init__(self, root):
        self.root = Path(root).resolve()
        self.local = self.root / 'local/mbp91'
        self.stamp = dt.datetime.now().strftime('%Y%m%d-%H%M%S-%f')
        self.backup = self.local / 'backups' / ('step4-' + self.stamp)
        self.changed = {}
        self.result = {'schema': MARK, 'upstream_commit': PIN, 'model': MODEL,
                       'sources_ready': False, 'python_site_ready': False,
                       'base_efi_built': False, 'ocvalidate_ok': False,
                       'image_built': False, 'final_golden_efi_ready': False,
                       'boot_validated': False, 'error': None,
                       'remaining': ['Golden Gate/Tahoe/runtime inputs and target-aware image assembly',
                                     'Image-specific Hao additions to the base EFI',
                                     'Kepler/GMUX/Wi-Fi validation on actual Golden Gate boot']}
        self.downloads = []
        self.env = dict(os.environ)
        for key in ('PYTHONPATH', 'PYTHONHOME'):
            self.env.pop(key, None)
        self.env.update(PYTHONDONTWRITEBYTECODE='1', GIT_TERMINAL_PROMPT='0')

    def logrun(self, args, name, timeout=900, env=None):
        args = list(map(str, args))
        path = self.local / ('step4-' + name + '.txt')
        self.local.mkdir(parents=True, exist_ok=True)
        with path.open('a') as log:
            log.write('$ ' + shlex.join(args) + '\n'); log.flush()
            p = subprocess.run(args, cwd=self.root, stdout=log, stderr=subprocess.STDOUT,
                               timeout=timeout, env=env or self.env)
        if p.returncode:
            tail = path.read_text(errors='replace')[-4500:]
            raise RuntimeError(f'{name}: cod {p.returncode}.\n{tail}')
        return path

    def text(self, args, cwd=None, timeout=60):
        p = subprocess.run(list(map(str, args)), cwd=cwd or self.root,
                           capture_output=True, text=True, timeout=timeout, env=self.env)
        if p.returncode:
            raise RuntimeError(' '.join(map(str, args)) + '\n' + p.stderr + p.stdout)
        return p.stdout.strip()

    def pinned(self, rel):
        p = subprocess.run(['git', 'show', f'{PIN}:{rel}'], cwd=self.root,
                           capture_output=True, timeout=30, env=self.env)
        if p.returncode:
            raise RuntimeError('Fisier absent din commitul de referinta: ' + rel)
        return p.stdout

    def write(self, rel, data, mode=None):
        p = self.root / rel
        if p.is_file() and p.read_bytes() == data:
            self.changed[rel] = hashlib.sha256(data).hexdigest()
            return
        if p.exists():
            b = self.backup / rel
            b.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(p, b)
        atomic(p, data, mode)
        self.changed[rel] = hashlib.sha256(data).hexdigest()

    def row(self, name):
        for folder in ('pipeline/inputs/golden/26B131', 'pipeline/inputs/25G342', 'pipeline/inputs/common'):
            rel = folder + '/' + name
            p = self.root / rel
            if p.is_file():
                raw = self.pinned(rel)
                if raw != p.read_bytes():
                    raise ValueError('Intrare upstream modificata: ' + rel)
                sha, dest = parse_row(raw.decode())
                return sha, self.root / dest
        raise ValueError('Lipseste intrarea: ' + name)

    def curl_json(self, url):
        host = urlparse(url).hostname
        if urlparse(url).scheme != 'https' or host != 'pypi.org':
            raise ValueError('Sursa metadatelor nu este PyPI HTTPS.')
        p = subprocess.run(['/usr/bin/curl', '--fail', '--silent', '--show-error', '--location',
                            '--proto', '=https', '--proto-redir', '=https', '--retry', '2',
                            '--connect-timeout', '15', '--max-time', '60', url],
                           capture_output=True, timeout=200, env=self.env)
        if p.returncode:
            raise RuntimeError('Metadate PyPI inaccesibile: ' + p.stderr.decode(errors='replace'))
        return json.loads(p.stdout)

    def download(self, url, dest, sha, size=None):
        dest = Path(dest)
        if dest.is_symlink():
            raise ValueError('Destinatia download este un link: ' + str(dest))
        if dest.is_file():
            if sha_file(dest) != sha or (size is not None and dest.stat().st_size != size):
                raise ValueError('Fisier existent cu hash gresit (nu il inlocuiesc automat): ' + str(dest))
            print('  Reutilizat: ' + dest.name, flush=True)
        else:
            cached = Path.home() / 'Downloads' / dest.name
            dest.parent.mkdir(parents=True, exist_ok=True)
            if cached.is_file() and sha_file(cached) == sha:
                shutil.copy2(cached, dest)
                print('  Copiat din Downloads: ' + dest.name, flush=True)
            else:
                host = urlparse(url).hostname
                if urlparse(url).scheme != 'https' or host not in ('github.com', 'files.pythonhosted.org'):
                    raise ValueError('Sursa de download neacceptata: ' + url)
                part = dest.with_name(dest.name + '.partial')
                print('  Descarc: ' + dest.name, flush=True)
                self.logrun(['/usr/bin/curl', '--fail', '--location', '--proto', '=https',
                             '--proto-redir', '=https', '--retry', '2', '--connect-timeout', '20',
                             '--max-time', '1800', '--speed-limit', '1024', '--speed-time', '60',
                             '--output', part, url], 'downloads', timeout=5500)
                if sha_file(part) != sha or (size is not None and part.stat().st_size != size):
                    raise ValueError('Download cu integritate gresita: ' + dest.name)
                os.replace(part, dest)
        self.downloads.append({'file': str(dest.relative_to(self.root)), 'sha256': sha,
                               'bytes': dest.stat().st_size, 'source': url})

    def prepare_python(self):
        sha, archive = self.row('python_x86_64')
        if sha != PY312_SHA or archive.name != PY312_NAME:
            raise ValueError('Interpretul Python al kitului nu este versiunea analizata.')
        self.download(PY312_URL, archive, sha)
        output = self.root / 'store/tools/mbp91-python-3.12.14-20260924'
        marker = output / 'hao-origin.json'
        exe = output / 'python/bin/python3.12'
        if output.exists():
            if not marker.is_file() or not exe.is_file():
                raise ValueError('Interpret local incomplet: ' + str(output))
            record = json.loads(marker.read_text())
            if (record.get('archive_sha256') != sha or
                    record.get('executable_sha256') != sha_file(exe)):
                raise ValueError('Provenienta interpretului local nu corespunde.')
        else:
            partial = output.with_name(output.name + '.partial-' + self.stamp)
            partial.mkdir(parents=True)
            with tarfile.open(archive, 'r:gz') as t:
                t.extractall(partial, filter='data')
            built = partial / 'python/bin/python3.12'
            if not built.is_file():
                raise ValueError('Arhiva CPython nu contine python/bin/python3.12.')
            atomic(partial / 'hao-origin.json', jbytes({
                'archive_sha256': sha, 'executable_sha256': sha_file(built),
                'purpose': 'CPython 3.12 kit runtime for OCLP cp312 wheels'}))
            os.replace(partial, output)
        actual = json.loads(self.text([exe, '-I', '-B', '-c',
                                      'import json,sys,platform; print(json.dumps([list(sys.version_info[:3]),platform.machine()]))']))
        if actual != [[3, 12, 14], 'x86_64']:
            raise ValueError('Versiune/arhitectura CPython neasteptata: ' + repr(actual))
        self.runtime_python = exe
        self.result['oclp_python'] = str(exe.relative_to(self.root))
        self.result['oclp_python_version'] = '3.12.14 x86_64'

    def prepare_wheels(self):
        print('1/4 Pregatesc Python 3.12 al kitului si dependentele OCLP fixate.', flush=True)
        self.prepare_python()
        common = self.root / 'pipeline/inputs/common'
        rows = sorted(p for p in common.glob('python_site_*') if p.is_file())
        if not rows or len(rows) > 100:
            raise ValueError('Lista de wheels fixate lipseste sau nu este cea asteptata.')
        for row in rows:
            sha, path = self.row(row.name)
            dist, version = wheel_coordinates(path.name)
            if not path.is_file():
                meta = self.curl_json('https://pypi.org/pypi/' + quote(dist) + '/' + quote(version) + '/json')
                found = [x for x in meta.get('urls', []) if x.get('filename') == path.name
                         and x.get('digests', {}).get('sha256') == sha]
                if len(found) != 1:
                    raise ValueError('PyPI nu furnizeaza wheel-ul cu hash-ul fixat: ' + path.name)
                item = found[0]
                self.download(item['url'], path, sha, item.get('size'))
            elif sha_file(path) != sha:
                raise ValueError('Wheel local cu integritate gresita: ' + path.name)
            else:
                print('  Reutilizat: ' + path.name, flush=True)
        want, site = self.row('python_site')
        tool = 'pipeline/python-site'
        if (self.root / tool).read_bytes() != self.pinned(tool):
            raise ValueError('pipeline/python-site are modificari neanalizate.')
        if not site.exists():
            if site.parent.exists():
                raise ValueError('Director partial existent: ' + str(site.parent))
            self.logrun([sys.executable, '-I', '-B', tool, 'make', site.parent, common], 'python-site')
        self.logrun([sys.executable, '-I', '-B', tool, 'check', site, common], 'python-site-check')
        have = self.text([sys.executable, '-I', '-B', 'pipeline/lock.py', 'hash', site], timeout=300)
        if have != want:
            raise ValueError('Hash python_site diferit de cel fixat: ' + have)
        self.result.update(python_site_ready=True, python_wheels=len(rows),
                           python_site=str(site.relative_to(self.root)), python_site_sha256=have)
        return site

    def prepare_source(self):
        print('2/4 Reconstitui sursa OCLP folosita de Hao si verific arborele Git.', flush=True)
        output = self.root / SOURCE_REL
        source = output / 'source'
        if output.exists():
            if not (source / '.git').exists():
                raise ValueError('Director OCLP incomplet: ' + str(output))
        else:
            cache = self.root / 'store/sources' / ('oclp-upstream-' + OCLP_PIN[:12])
            if not (cache / '.git').exists():
                if cache.exists():
                    raise ValueError('Cache OCLP incomplet: ' + str(cache))
                cache.mkdir(parents=True)
                self.logrun(['git', 'init', str(cache)], 'source-fetch')
                self.logrun(['git', '-C', cache, 'remote', 'add', 'origin',
                             'https://github.com/dortania/OpenCore-Legacy-Patcher.git'], 'source-fetch')
            if self.text(['git', '-C', cache, 'rev-parse', '--is-inside-work-tree']) != 'true':
                raise ValueError('Cache Git invalid.')
            check = subprocess.run(['git', '-C', str(cache), 'cat-file', '-e', OCLP_PIN + '^{commit}'],
                                   capture_output=True, env=self.env)
            if check.returncode:
                self.logrun(['git', '-C', cache, 'fetch', '--depth=1', 'origin', OCLP_PIN],
                            'source-fetch', timeout=1800)
            self.logrun(['git', '-C', cache, 'checkout', '--detach', OCLP_PIN], 'source-fetch')
            for rel in ('tools/oclp-integration/make', 'tools/oclp-integration/target.patch'):
                if (self.root / rel).read_bytes() != self.pinned(rel):
                    raise ValueError('Integrarea OCLP a fost modificata: ' + rel)
            env = dict(self.env)
            env.update(GIT_AUTHOR_NAME='HAO local build', GIT_AUTHOR_EMAIL='hao-local@localhost',
                       GIT_COMMITTER_NAME='HAO local build', GIT_COMMITTER_EMAIL='hao-local@localhost',
                       GIT_CONFIG_COUNT='1', GIT_CONFIG_KEY_0='commit.gpgsign', GIT_CONFIG_VALUE_0='false')
            partial = output.with_name(output.name + '.partial-' + self.stamp)
            output.parent.mkdir(parents=True, exist_ok=True)
            self.logrun([sys.executable, '-I', '-B', 'tools/oclp-integration/make', partial,
                         '--upstream', cache], 'source-integration', timeout=1800, env=env)
            os.replace(partial, output)
        tree = self.text(['git', '-C', source, 'rev-parse', 'HEAD^{tree}'])
        if tree != OCLP_TREE:
            raise ValueError('Arbore OCLP diferit: ' + tree)
        dirty = self.text(['git', '-C', source, 'status', '--porcelain', '--untracked-files=no'])
        if dirty:
            raise ValueError('Sursa OCLP contine modificari locale: ' + dirty)
        revision = self.text(['git', '-C', source, 'rev-parse', 'HEAD'])
        if not (source / 'payloads/Config/config.plist').is_file():
            raise ValueError('Lipseste payloads/Config/config.plist din sursa OCLP.')
        self.result.update(sources_ready=True, oclp_source=str(source.relative_to(self.root)),
                           oclp_reconstructed_commit=revision, oclp_tree=tree,
                           equivalent_reference_commit='fd83bda09bdebc6d128287f5c599b5e0d679b8de')
        return source, revision

    def prepare_builder(self):
        target = json.loads((self.root / TARGET).read_text())
        if not wifi_in_target(target):
            raise ValueError('Tinta nu contine identificarea reala BCM43602.')
        original = self.pinned(BUILDER)
        if blob_sha(original) != BUILDER_BLOB:
            raise ValueError('Versiunea constructorului EFI nu corespunde analizei.')
        edited = patch_builder(original)
        current = (self.root / BUILDER).read_bytes()
        if current not in (original, edited):
            raise ValueError('Constructorul EFI are alte modificari; nu le suprascriu.')
        target['efi_build']['wireless_override'] = dict(WIFI_OVERRIDE)
        self.write(TARGET, jbytes(target))
        self.write(BUILDER, edited, (self.root / BUILDER).stat().st_mode & 0o777)
        return target

    def build_efi(self, site, source, revision):
        print('3/4 Generez EFI-ul de baza pentru 9,1, cu selectia BCM43602.', flush=True)
        self.prepare_builder()
        sha, oc = self.row('opencore_release')
        if sha != OC_SHA or oc.name != OC_FILE:
            raise ValueError('Versiune OpenCore diferita de cea analizata.')
        self.download(OC_URL, oc, sha)
        output = self.root / EFI_REL
        record_path = self.local / 'step4-base-efi-record.json'
        if output.exists():
            previous = json.loads(record_path.read_text()) if record_path.is_file() else {}
            if (previous.get('target_sha256') != sha_file(self.root / TARGET) or
                    previous.get('builder_sha256') != sha_file(self.root / BUILDER) or
                    previous.get('source_revision') != revision or
                    previous.get('opencore_archive_sha256') != sha):
                raise ValueError('Exista deja un EFI de alta provenienta: ' + str(output))
            for rel, checksum in previous.get('files', {}).items():
                p = inside(output, rel)
                if not p.is_file() or sha_file(p) != checksum:
                    raise ValueError('EFI anterior modificat sau incomplet: ' + rel)
            if not previous.get('files'):
                raise ValueError('Inventarul EFI anterior lipseste.')
            print('  Reutilizez EFI-ul deja construit si verificat.', flush=True)
        else:
            partial = output.with_name(output.name + '.partial-' + self.stamp)
            temporary_record = self.local / ('step4-base-efi-' + self.stamp + '.json')
            self.logrun([self.runtime_python, '-I', '-B', BUILDER, '--source', source, '--site', site,
                         '--target', TARGET, '--revision', revision, '--opencore', oc,
                         '--out', partial, '--record', temporary_record], 'efi-build', timeout=1800)
            inspect_efi(partial)
            os.replace(partial, output)
            os.replace(temporary_record, record_path)
        self.result['base_efi_built'] = True
        self.result['efi_path'] = EFI_REL
        self.result['efi_checks'] = inspect_efi(output)
        return output, oc

    def validate(self, output, oc):
        print('4/4 Verific fisierele EFI si config.plist cu ocvalidate 1.0.5.', flush=True)
        tool = self.root / 'store/tools/mbp91-opencore-1.0.5/ocvalidate'
        with zipfile.ZipFile(oc) as z:
            names = [n for n in z.namelist() if n.endswith('Utilities/ocvalidate/ocvalidate')]
            if len(names) != 1:
                raise ValueError('Nu am gasit un singur ocvalidate macOS in arhiva OpenCore.')
            data = z.read(names[0])
        atomic(tool, data, 0o755)
        self.logrun([tool, output / 'EFI/OC/config.plist'], 'ocvalidate')
        self.result['ocvalidate_ok'] = True
        self.result['base_efi_record_sha256'] = sha_file(self.local / 'step4-base-efi-record.json')
        self.logrun([sys.executable, '-I', '-B', 'pipeline/patches.py', 'check'], 'patches-check')

    def finish(self):
        self.result['downloads'] = self.downloads
        self.result['written_files'] = self.changed
        atomic(self.local / 'step4-result.json', jbytes(self.result))
        config = self.root / EFI_REL / 'EFI/OC/config.plist'
        if config.is_file():
            atomic(self.local / 'step4-base-config.plist', config.read_bytes())
        record = self.root / SOURCE_REL / 'build.json'
        if record.is_file():
            atomic(self.local / 'step4-oclp-source-build.json', record.read_bytes())
        files = [self.root / rel for rel in self.changed]
        files += sorted(self.local.glob('step4-*'))
        files += [self.local / 'profile.json', self.root / 'pipeline/assemblies/mbp91-26B131.json',
                  self.root / 'tools/oclp-hardware/profiles/mbp91.json']
        archive = Path.home() / 'Desktop/HAO-mbp91-step4.zip'
        archive.parent.mkdir(parents=True, exist_ok=True)
        temporary = archive.with_suffix('.zip.partial')
        with zipfile.ZipFile(temporary, 'w', zipfile.ZIP_DEFLATED) as z:
            seen = set()
            for p in files:
                if p.is_file() and not p.is_symlink() and p.is_relative_to(self.root):
                    rel = str(p.relative_to(self.root))
                    if rel not in seen:
                        z.write(p, rel); seen.add(rel)
            z.write(Path(__file__).resolve(), 'local/mbp91/HAO-mbp91-step4.py')
        os.replace(temporary, archive)
        print('\nArhiva MICA de trimis: ' + str(archive), flush=True)
        print('Nu contine sursele OCLP voluminoase, wheels sau binarele EFI.', flush=True)
        return archive


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--repo', type=Path, default=Path.cwd())
    args = parser.parse_args()
    root = args.repo.expanduser().resolve()
    if os.geteuid() == 0:
        print('Ruleaza fara sudo.', file=sys.stderr); return 2
    if sys.platform != 'darwin' or sys.version_info[:2] != (3, 14):
        print('Acest pas se executa pe macOS cu Python 3.14.', file=sys.stderr); return 2
    if not (root / '.git').exists() or not (root / 'local/mbp91/step3-result.json').is_file():
        print('Ruleaza in copia Hao in care pasul 3 a reusit.', file=sys.stderr); return 2
    job = Job(root)
    rc = 0
    try:
        if job.text(['git', 'rev-parse', 'HEAD']) != PIN:
            raise ValueError('Commit Hao diferit; acest script este pentru 6bd75aab.')
        step3 = json.loads((job.local / 'step3-result.json').read_text())
        if not step3.get('hardware_artifact_built') or not step3.get('planner_ok'):
            raise ValueError('Pasul 3 nu este complet.')
        if not wifi_in_target(json.loads((root / TARGET).read_text())):
            raise ValueError('Identificarea reala BCM43602 lipseste din tinta.')
        job.logrun([sys.executable, '-I', '-B', 'pipeline/lock.py', 'path',
                    'pipeline/inputs/golden/26B131', 'oclp_hardware_mbp91'], 'hardware-integrity')
        site = job.prepare_wheels()
        source, revision = job.prepare_source()
        output, oc = job.build_efi(site, source, revision)
        job.validate(output, oc)
        print('\nRezultat: PASUL 4 INCHEIAT.', flush=True)
        print('Sursa OCLP si dependentele: DA', flush=True)
        print('EFI de baza MacBookPro9,1 + BCM43602: DA', flush=True)
        print('ocvalidate: DA', flush=True)
        print('EFI Golden Gate final: NU (se completeaza impreuna cu imaginea).', flush=True)
        print('Imagine construita: NU. Boot validat: NU.', flush=True)
        print('EFI de baza local: ' + str(output), flush=True)
    except Exception as exc:
        rc = 1
        job.result['error'] = str(exc)
        atomic(job.local / 'step4-error.txt', traceback.format_exc().encode())
        print('\nOPRIT: ' + str(exc), file=sys.stderr, flush=True)
        print('Rezultatele reusite sunt pastrate; raportul contine blocajul exact.', flush=True)
    finally:
        job.finish()
    return rc


if __name__ == '__main__':
    raise SystemExit(main())

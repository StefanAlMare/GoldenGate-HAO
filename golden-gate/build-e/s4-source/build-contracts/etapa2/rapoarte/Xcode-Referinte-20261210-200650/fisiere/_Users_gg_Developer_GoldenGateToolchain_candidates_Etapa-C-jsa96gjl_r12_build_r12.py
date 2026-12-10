"""Stage the pinned HD 4000 r12 row in a private directory on Golden Gate C."""
from contextlib import contextmanager
import hashlib
import json
import os
from pathlib import Path
import plistlib
import runpy
import shlex
import shutil
import struct
import subprocess
import tempfile

HERE = Path(__file__).resolve().parent
SOURCE = HERE / 'upstream'
GL = Path('/System/Library/Extensions/AppleIntelHD4000GraphicsGLDriver.bundle/Contents/MacOS')
MTL = Path('/System/Library/Extensions/AppleIntelHD4000GraphicsMTLDriver.bundle/Contents/MacOS')
DEV = Path('/Applications/Xcode-27.2.app/Contents/Developer')
SDK = DEV / 'Platforms/MacOSX.platform/Developer/SDKs/MacOSX27.2.sdk'
TOOLS = DEV / 'Toolchains/XcodeDefault.xctoolchain/usr/bin'
LD = Path('/Library/Developer/CommandLineTools/usr/bin/ld')
ROW = '3b7d403238bab0979798b8ebece175f1c08c32719bb8f3c42d7cb52c6b74d3b6'
WRAPPER = 'f18394a28177edfb4d65c0e91a90a8fdc5d478460ce524624529a422d88dd1d2'
DEVICE = 'd991fe8d3b6dde10a7f167a541b7024e0e0863c63765277ba964a4e9b92b0b56'
REAL = '25ea0603466f802f83f1521d0e9132bd3a7bc2ed82b9679e99a80f8aae0a59c0'
STUB_ID = '/Library/Caches/com.apple.xbs/Binaries/GPUDriversIntel/install/Symbols/Release-ivb/iCBE.dylib'


def require(value, message):
    if not value:
        raise ValueError(message)


def sha(path):
    with path.open('rb') as f:
        return hashlib.file_digest(f, 'sha256').hexdigest()


def verify_inputs():
    manifest = json.loads((HERE/'manifest.json').read_bytes())
    for name, expected in manifest['files'].items():
        payload = (SOURCE/name).read_bytes()
        ident = hashlib.sha1(b'blob ' + str(len(payload)).encode() + b'\0' + payload).hexdigest()
        require(ident == expected, 'Source differs from the pinned Git object: ' + name)
    return manifest['commit']


def macho_metadata(path):
    """Read library identity, link tools and signing data without executing the product."""
    with path.open('rb') as f:
        data = f.read(32)
        magic, cpu, _, kind, count, size, _, _ = struct.unpack('<8I', data)
        require((magic, cpu, kind) == (0xfeedfacf, 0x01000007, 6), 'Expected x86_64 dylib')
        require(0 < count < 8192 and 8*count <= size <= 4<<20, 'Invalid Mach-O load commands')
        data = f.read(size)
    at = 0
    info = {'reexports':[], 'file_sha256':sha(path)}
    for _ in range(count):
        cmd, length = struct.unpack_from('<II',data,at)
        require(length >= 8 and at + length <= len(data), 'Mach-O command outside range')
        if cmd == 0x8000001f:  # LC_REEXPORT_DYLIB
            offset, = struct.unpack_from('<I',data,at+8)
            require(24 <= offset < length, 'Invalid Mach-O re-export')
            info['reexports'].append(data[at+offset:at+length].split(b'\0',1)[0].decode())
        elif cmd == 0x1b and length == 24:
            info['uuid'] = data[at+8:at+24].hex()
        elif cmd == 0x32 and length >= 24:
            platform,minimum,sdk,n = struct.unpack_from('<4I',data,at+8)
            require(24+8*n<=length,'Invalid LC_BUILD_VERSION tools')
            info['build_version'] = dict(platform=platform, minimum=minimum, sdk=sdk,
                                         tools=[struct.unpack_from('<II',data,at+24+8*i) for i in range(n)])
        elif cmd == 0x1d and length == 16:
            start,n = struct.unpack_from('<II',data,at+8)
            require(start<=32<<20 and n<=8<<20 and start+n<=path.stat().st_size,'Invalid signature range')
            with path.open('rb') as f:
                info['prefix_before_signature_sha256'] = hashlib.sha256(f.read(start)).hexdigest()
                info['signature_sha256'] = hashlib.sha256(f.read(n)).hexdigest()
            info['signature_offset_size'] = [start,n]
        at += length
    require(at == size, 'Truncated Mach-O load commands')
    return info


def xcode_command(path):
    with path.open('rb') as f:
        header = f.read(8)
    if header == struct.pack('<II',0xfeedfacf,0x0100000c):
        return ['/usr/libexec/hao','--',str(path)]
    return [str(path)]


def compile_libraries(work, log):
    version = plistlib.loads((DEV.parent/'version.plist').read_bytes())
    require((version.get('CFBundleShortVersionString'),version.get('ProductBuildVersion')) ==
            ('27.2','27B52') and SDK.is_dir(), 'Reference Xcode 27.2 (27B52) / SDK unavailable')
    require(sha(LD) == '07d3d026b2241a7758cd5735d5c65b99a2868a5950a713e27f040b82d97d684e',
            'Installed Apple CLT linker differs from the verified Xcode setup')
    env = {'HOME':str(Path.home()), 'PATH':'/usr/bin:/bin:/usr/sbin:/sbin', 'TMPDIR':str(work),
           'DEVELOPER_DIR':str(DEV), 'SDKROOT':str(SDK), 'LC_ALL':'C'}
    def command(argv):
        args = list(map(str,argv))
        print(shlex.join(args),file=log,flush=True)
        subprocess.run(args,cwd=work,env=env,stdin=subprocess.DEVNULL,stdout=log,
                       stderr=subprocess.STDOUT,timeout=180,check=True)

    # The upstream asset builder links only against this empty import library.
    # Its install name and versions reproduce the original Apple linker inputs.
    clang = [*xcode_command(TOOLS/'clang'), '--ld-path='+str(LD), '-isysroot',str(SDK),
             '-arch','x86_64','-mmacosx-version-min=11.7']
    stub = work/'iCBE-real.dylib'
    (work/'empty.c').write_text('\n')
    command([*clang,'-dynamiclib',work/'empty.c','-install_name',STUB_ID,'-current_version','0',
             '-compatibility_version','0','-o',stub])
    compiler = SOURCE/'tools/metal-argbuf/src/compiler'
    out = work/'iCBE.dylib'
    command([*clang,'-O1','-Wall','-dynamiclib',*(compiler/n for n in
             ('icbe_wrap.c','igil_rewrite.c','air_hook.c','air_pass.c')),
             '-Wl,-not_for_dyld_shared_cache','-Wl,-reexport_library,'+str(stub),
             '-install_name',GL/'iCBE.dylib','-o',out])
    expected_name = str(GL/'iCBE-real.dylib')
    require(macho_metadata(out)['reexports'] == [STUB_ID], 'Unexpected re-export before relocation')
    editor = next((q for q in (TOOLS/'install_name_tool',DEV/'usr/bin/install_name_tool',
                              Path('/Library/Developer/CommandLineTools/usr/bin/install_name_tool'))
                   if q.is_file()),None)
    require(editor, 'install_name_tool unavailable')
    command([*xcode_command(editor),'-change',STUB_ID,expected_name,out])
    command(['/usr/bin/codesign','-f','-s','-',out])
    require(macho_metadata(out)['reexports'] == [expected_name], 'Final Apple companion re-export differs')
    device_sources = SOURCE/'tools/metal-argbuf/src/device'
    device = work/'libargbuf.dylib'
    command([*clang,'-fobjc-arc','-O1','-Wall','-Wextra','-Wno-unused-parameter','-Wno-protocol',
             '-Wno-mismatched-parameter-types','-Wl,-no_warn_inits','-dynamiclib',
             *(device_sources/n for n in ('argbuf.m','astc.m','heap.m','argbuf_tramp.s')),
             '-framework','Foundation','-framework','Metal','-late','-install_name',MTL/device.name,'-o',device])
    command(['/usr/bin/codesign','-f','-s','-',device])
    return out,device


@contextmanager
def keep_failed_binaries(work, root, result):
    try:
        yield
    except (OSError,ValueError,struct.error,subprocess.SubprocessError):
        for name in ('iCBE.dylib','libargbuf.dylib'):
            f = work/name
            if f.is_file():
                dest=root/'diagnostic'
                dest.mkdir(mode=0o700,exist_ok=True)
                retained=dest/name
                shutil.copyfile(f,retained)
                retained.chmod(0o600)
                try:
                    result.setdefault('diagnostic',{})[name]=macho_metadata(retained)
                except (OSError,ValueError,struct.error) as err:
                    result.setdefault('diagnostic',{})[name]={'error':str(err),'sha256':sha(retained)}
        raise


def stage(parent=None):
    require(os.getuid() != 0 and os.uname().sysname=='Darwin' and os.uname().machine=='x86_64',
            'Requires the Intel MacBook user session')
    model = subprocess.check_output(['/usr/sbin/sysctl','-n','hw.model'],text=True,timeout=10).strip()
    build = subprocess.check_output(['/usr/bin/sw_vers','-buildVersion'],text=True,timeout=10).strip()
    require((model,build)==('MacBookPro9,1','26B131'),'Expected MacBookPro9,1 with Golden Gate C')
    disk = plistlib.loads(subprocess.check_output(['/usr/sbin/diskutil','info','-plist','/'],timeout=12))
    require(str(disk.get('APFSVolumeGroupID','')).upper()=='75CEB988-0000-0000-0000-000000000000',
            'Booted volume group does not match the verified Golden Gate C group')
    require(sha(Path('/usr/lib/hao/libhao.dylib'))=='59e5fdf95a166a5b30dbc6250eb3842400c3d24818d858fe69a16878c9021fcc',
            'Unexpected HAO runtime on booted volume')
    commit = verify_inputs()
    parent = Path(parent) if parent is not None else Path.home()/'Developer/GoldenGateToolchain/candidates'
    parent.mkdir(parents=True,exist_ok=True)
    root = Path(tempfile.mkdtemp(prefix='GoldenGate-C-r12-',dir=parent))
    result = {'directory':str(root),'upstream_commit':commit,'status':'failed','row_sha256_expected':ROW}
    print('Dosar privat:',root,flush=True)
    try:
        with tempfile.TemporaryDirectory(dir=root,prefix='compilare-') as td, (root/'Build.log').open('x') as log, keep_failed_binaries(Path(td),root,result):
            work = Path(td)
            wrapper, device = compile_libraries(work,log)
            hashes = {p.name:sha(p) for p in (wrapper,device)}
            result['reproduced_sha256'] = hashes
            require(hashes=={'iCBE.dylib':WRAPPER,'libargbuf.dylib':DEVICE},
                    'Rebuilt files differ from the pinned release; see Build.log and reproduced_sha256')
            # File modes and the real local Apple companion participate in the release row hash.
            candidate = work/'row';candidate.mkdir()
            for name,path in [('iCBE.dylib',wrapper),('libargbuf.dylib',device),
                              ('iCBE-real.dylib',GL/'iCBE-real.dylib')]:
                require(path.is_file() and not path.is_symlink(), 'Missing regular file: '+str(path))
                f = candidate/name
                shutil.copyfile(path,f); f.chmod(0o755)
                result.setdefault('component_sha256',{})[name]=sha(f)
            require(result['component_sha256']['iCBE-real.dylib']==REAL,'Apple companion differs from r12')
            lock = runpy.run_path(str(SOURCE/'pipeline/lock.py'))
            got = lock['row_hash'](str(SOURCE/'pipeline/inputs/25G342'),'metal_argbuf',str(candidate))
            result['row_sha256'] = got
            require(got==ROW,'Full row with the local Apple companion differs from the donor')
            candidate.rename(root/'metal_argbuf')
            result['status'] = 'complete_row_verified'
    except (OSError,ValueError,struct.error,subprocess.SubprocessError) as e:
        result['error']=str(e)
        with (root/'Build.log').open('rb') as f:
            f.seek(max(0,f.seek(0,os.SEEK_END)-3200))
            result['log_tail']=f.read().decode(errors='replace')
    (root/'Rezultat.json').write_text(json.dumps(result,indent=2)+'\n')
    print(json.dumps(result,ensure_ascii=False,indent=2),flush=True)
    return result


if __name__=='__main__':
    raise SystemExit(0 if stage()['status']=='complete_row_verified' else 1)

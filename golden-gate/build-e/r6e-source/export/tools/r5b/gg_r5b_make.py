#!/usr/bin/env python3
"""GG-R5B — rulează producătorul R7R4 (cc58e60b, neschimbat pe disc) pentru familia x86_64 cu adaptorul G5.

Două adaptări exterioare, aplicate doar în acest proces (fișierele producătorului nu se modifică):
 1. uneltele gazdă: în locul gg_local_host_tools.prepare (care reconstruiește toolchain-ul dyld-1378 și refuză
    suprascrierea helperilor deja instalați) se refolosesc exact uneltele construite la R7R4: objc-writer 76a7453c,
    swift-conformance-writer 2602f827 (verificate prin rândurile pipeline/inputs/common ale producătorului) și
    toolchain-ul host-tools/dyld-toolchain; decodorul = libLTO din Xcode, cu aceeași probă de instrucțiuni.
 2. rețeta globală ObjC: se omit doar bazinele de nume GOALE și nefolosite (class_names, protocol_names,
    selector_names: 0 B, SHA-256 gol), exact normalizarea R7R4R1 care a ocolit eroarea assemble-cache.py:77.
Folosire: python3.14 -I -B -u gg_r5b_make.py PRODUCER HOSTTOOLS RAPORT.json -- <argumentele lui make>
"""
import hashlib
import json
import os
from pathlib import Path
import runpy
import subprocess
import sys

sep = sys.argv.index('--')
PRODUCER, HOSTTOOLS, REPORT = (Path(a).resolve() for a in sys.argv[1:sep])
MAKE_ARGS = sys.argv[sep + 1:]
MAKE = PRODUCER / 'tools/shared-cache/make'
sys.path.insert(0, str(MAKE.parent / 'src'))

from dyld_rebuild import producer, run_assembly, gg_local_host_tools  # noqa: E402
from dyld_rebuild.exports import require  # noqa: E402
from dyld_rebuild.run_inputs import pin  # noqa: E402
from dyld_rebuild.run_prepare import _json  # noqa: E402

EMPTY = 'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855'
NAME_POOLS = {'class_names', 'protocol_names', 'selector_names'}
HELPERS = {'objc-writer': '76a7453c520214349d2496564a26842098d0f00ed2818532142c5068fe4ee98f',
           'swift-conformance-writer': '2602f827f6528fa84e2ed5724876626e99b9d372bee6833c77dc394a0eed0fd9'}
record = dict(schema=1, kind='GG-R5B/make-adaptations', producer=str(PRODUCER), host_tools=str(HOSTTOOLS))


def save():
    REPORT.write_text(json.dumps(record, indent=2, sort_keys=True) + '\n')


def sha(path):
    with open(path, 'rb') as stream:
        return hashlib.file_digest(stream, 'sha256').hexdigest()


def reuse_host_tools(work):
    require(os.geteuid() != 0, 'uneltele gazdă rulează ca utilizator obișnuit')
    dev = Path('/Applications/Xcode.app/Contents/Developer')
    if not (dev / 'usr/bin/xcodebuild').is_file():
        dev = Path(subprocess.check_output(['/usr/bin/xcode-select', '-p'], text=True).strip())
    require((dev / 'usr/bin/xcodebuild').is_file(), 'Xcode complet lipsește')
    os.environ['DEVELOPER_DIR'] = str(dev)
    lto = (dev / 'Toolchains/XcodeDefault.xctoolchain/usr/lib/libLTO.dylib').resolve(strict=True)
    subprocess.run(['/usr/bin/codesign', '--verify', '--strict', str(lto)], check=True)
    from dyld_rebuild.x86 import Disassembler
    dis = Disassembler(lto)
    try:
        a = dis.decode(b'\xe8\x00\x00\x00\x00', 0x1000)
        b = dis.decode(b'\xff\x25\x00\x00\x00\x00', 0x2000)
        require(a and a.direct_target == 0x1005 and b and b.rip_target == 0x2006, 'decodorul LLVM a picat proba')
    finally:
        dis.close()
    os.environ['SHARED_CACHE_DISASM'] = str(lto)
    os.environ['SHARED_CACHE_DEVELOPER_BUILD'] = '1'
    toolchain = HOSTTOOLS / 'dyld-toolchain'
    require(toolchain.is_dir(), 'lipsește toolchain-ul R7R4: ' + str(toolchain))
    os.environ['CACHE_TOOLCHAIN'] = str(toolchain)
    from dyld_rebuild.artifacts import helper
    helpers = {}
    for name, expected in HELPERS.items():
        path = helper(name)
        require(path is not None and sha(path) == expected, 'helper diferit de R7R4: ' + name)
        helpers[name] = dict(path=str(path), sha256=expected)
    record['host_tools_reused'] = dict(developer_dir=str(dev), decoder=dict(path=str(lto), sha256=sha(lto)),
                                       toolchain=str(toolchain), helpers=helpers,
                                       xcode=subprocess.check_output(['/usr/bin/xcodebuild', '-version'], text=True).strip())
    save()
    print('GG R5B: unelte gazdă R7R4 refolosite (fără reconstruire)', flush=True)


original_global = run_assembly.prepare_global_objc


def global_normalized(preparation_report, metadata_report, structural_manifest, output, **kw):
    result = original_global(preparation_report, metadata_report, structural_manifest, output, **kw)
    stage_path = Path(result['report']['path'])
    stage = json.loads(stage_path.read_text())
    recipe_pin = stage['results']['global_recipe']
    recipe = json.loads(Path(recipe_pin['path']).read_text())
    keep, dropped = [], []
    for blob in recipe['blobs']:
        empty = blob.get('size') == 0 and blob.get('sha256') == EMPTY and blob.get('reservation') in NAME_POOLS
        (dropped if empty else keep).append(blob)
    for blob in dropped:
        require(Path(blob['path']).stat().st_size == 0, 'bazin de nume declarat gol, dar nevid: ' + blob['path'])
    record['global_recipe_original'] = recipe_pin
    record['omitted_empty_name_pools'] = dropped
    if not dropped:
        record['normalized_global_recipe'] = None
        save()
        return result
    recipe['blobs'] = keep
    folder = Path(output).resolve().parent / 'global-normalized'
    folder.mkdir()
    normalized = folder / 'recipe-normalized.json'
    normalized.write_text(json.dumps(recipe, indent=2, sort_keys=True) + '\n')
    stage['results']['global_recipe'] = pin(normalized)
    report = _json(folder / 'stage.json', stage)
    record['normalized_global_recipe'] = stage['results']['global_recipe']
    record['normalized_global_stage'] = report
    save()
    print(f'GG R5B: rețeta globală normalizată ({len(dropped)} bazine de nume goale omise)', flush=True)
    return dict(report=report, **stage['results'])


gg_local_host_tools.prepare = reuse_host_tools
producer.prepare_global_objc = global_normalized
record['make_argv'] = [str(MAKE), *MAKE_ARGS]
save()
sys.argv = [str(MAKE), *MAKE_ARGS]
runpy.run_path(str(MAKE), run_name='__main__')

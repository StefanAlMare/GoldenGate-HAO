"""resultproof_run.py MODE: MODE=validate proves every result-only-v1 record of the 26B131 units on the 26B131 caches;
MODE=redo proves the dropped result-only rows on MBP91 repair paths on the 26C62 caches."""
import sys, os, json, collections
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, '/path/to/installer/r2-26c62/runtime-26C62/tools')
import codeid_x86 as C, vc_regen as V, resultproof as R, hao_ifunit as U
I = '/path/to/installer/R4.1/hao/store/artifacts/hao-runtime-26B131-7332c3b87332-gg-local-r1/payload/root/usr/lib/hao/if/'
mode = sys.argv[1]
if mode == 'validate':
    X = C.Side('exports-b131-x86_64.json', '../b131/cache/dyld_shared_cache_x86_64'); A = C.Side('exports-b131-arm64e.json', '../b131-arm64e/dyld_shared_cache_arm64e')
else:
    X = C.Side('exports-c62-x86_64.json', '../c62/cache/dyld_shared_cache_x86_64'); A = C.Side('exports-c62-arm64e.json', '../../r2-metal/c62-arm64e/dyld_shared_cache_arm64e')
byuuid = {im.get('uuid'): p for p, im in C.Side.__new__(C.Side).__dict__.items()} if False else None
bx = json.load(open('exports-b131-x86_64.json')) if mode == 'validate' else None
rep = json.load(open('units-26C62-report.json'))['libraries']
jobs = []
if mode == 'validate':
    for p, x in rep.items():
        _, recs = U.read(open(I + x['old_uuid'], 'rb').read(), x['old_uuid'])
        jobs += [(p, r[0]) for r in recs if r[7].startswith(U.RESULT_PROOF_PREFIX)]
else:
    for p, x in rep.items():
        if not any(k in p for k in ('/SkyLight.', '/CoreWiFi.', '/SpotlightIndex.')): continue
        jobs += [(p, n) for n, v in x['dropped_names'] if v == 'code-changed-proof']
res = collections.Counter(); out = {}
def one(side, arch, p, n):
    im = side.ix.get(p)
    if not im or n not in im.get('exports', {}): return False, 'not exported'
    ins = V.extent(side, arch, p, im['base'] + im['exports'][n])
    return R.prove(arch, ins)
for p, n in jobs:
    a = one(A, 'arm64e', p, n); x = one(X, 'x86_64', p, n)
    ok = a[0] and x[0]; res['proved' if ok else 'not proved'] += 1; out['%s %s' % (p, n)] = dict(arm64e=a, x86_64=x)
print(mode, len(jobs), dict(res))
for k, v in list(out.items())[:8]:
    if not (v['arm64e'][0] and v['x86_64'][0]): print(' ', k.rsplit('/', 1)[-1], v)
json.dump(out, open('resultproof-%s.json' % mode, 'w'), indent=1)

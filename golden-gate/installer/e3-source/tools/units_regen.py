"""units_regen.py OLD-UNITS OLD-INDEX OLD-CACHE NEW-INDEX NEW-CACHE OUT-DIR REPORT.json [JOBS]: the interface units of
OLD (one per x86_64 library of the old cache, named by its LC_UUID) carried to the new cache by the rule of the
regenerated tables: a unit goes to the library at the same path, under its new LC_UUID; a record is kept only when
- its name is not exported by the library in either cache (the runtime binds records by export name: inert), or
- its class is REFUSED or UNKNOWN (a refusal or a reason: never a wrong call), or
- the export's x86_64 code is the same in both caches, instruction by instruction with PC-relative operands by target
  (codeid_x86), or, for a record without a code proof, the argument registers and stack slots it reads are the same
  (abi_footprint);
otherwise it is left out, and the call it described goes unbound (refused), not guessed."""
import json, os, sys, collections, multiprocessing as mp
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
sys.path.insert(0, '/path/to/installer/r2-26c62/runtime-26C62/tools')
import codeid_x86 as C, abi_footprint as F, hao_ifunit as U
PAD = {'addb %al, (%rax)', 'int3', 'nop', 'ud2'}
G = {}


def trimmed(ins, last=False):
    if last:
        for k, t in enumerate(ins):
            if t.startswith(('ret', 'ud2')) or (t.startswith('jmp') and 'self+' not in t):
                ins = ins[:k + 1]; break
    while ins and (ins[-1] in PAD or ins[-1].startswith('nop')): ins = ins[:-1]
    return ins


def verdict(job):
    path, name, proven = job
    old, new = G['old'], G['new']
    fo, eo = old.function(name, path); fn, en = new.function(name, path)
    if eo or en: return job, 'not-a-function-start'
    a = C.disasm(fo[2], fo[1], old)[0]; b = C.disasm(fn[2], fn[1], new)[0]
    if trimmed(a, fo[3]) == trimmed(b, fn[3]): return job, 'same-code'
    if not proven and F.footprint(a) == F.footprint(b): return job, 'same-arguments'
    return job, 'code-changed-proof' if proven else 'arguments-changed'


def main():
    ou, oi, oc, ni, nc, out, rep = sys.argv[1:8]; jobs = int(sys.argv[8]) if len(sys.argv) > 8 else 10
    old, new = C.Side(oi, oc), C.Side(ni, nc); G.update(old=old, new=new)
    byuuid = {im.get('uuid'): p for p, im in old.ix.items() if im.get('uuid')}
    units, todo = {}, []
    for f in sorted(os.listdir(ou)):
        if len(f) != 32: continue
        uu, recs = U.read(open(os.path.join(ou, f), 'rb').read(), f)
        p = byuuid.get(f); units[f] = (p, recs)
        if not p or p not in new.ix: continue
        oe, ne = old.ix[p].get('exports', {}), new.ix[p].get('exports', {})
        for r in recs:
            name, cls = r[0], r[1]
            if cls in (U.CLASSES['REFUSED'], U.CLASSES['UNKNOWN']) or (name not in oe and name not in ne): continue
            if name in oe and name in ne: todo.append((p, name, bool(r[3] & U.F_PROVEN)))
    print(len(units), 'units,', len(todo), 'exported records to compare', flush=True)
    ctx = mp.get_context('fork')
    with ctx.Pool(jobs) as pool:
        got = dict(pool.imap_unordered(verdict, todo, chunksize=64))
    os.makedirs(out, exist_ok=False); report = dict(libraries={}, not_found=[])
    for f, (p, recs) in units.items():
        if not p or p not in new.ix:
            report['not_found'].append(dict(uuid=f, path=p, records=len(recs))); continue
        nu = new.ix[p]['uuid']; oe, ne = old.ix[p].get('exports', {}), new.ix[p].get('exports', {})
        keep, why = {}, collections.Counter(); dropped = []
        for r in recs:
            name, cls, kind, flags, am, rm, enc, w, thunk = r
            if cls in (U.CLASSES['REFUSED'], U.CLASSES['UNKNOWN']): v = 'refusal-or-reason'
            elif name not in oe and name not in ne: v = 'not-exported (inert)'
            elif name not in ne: v = 'export-gone'
            elif name not in oe: v = 'export-new'
            else: v = got[(p, name, bool(flags & U.F_PROVEN))]
            why[v] += 1
            if v in ('refusal-or-reason', 'not-exported (inert)', 'same-code', 'same-arguments'):
                keep[name] = (cls, kind, flags, am, rm, enc, w, thunk)
            else: dropped.append((name, v))
        open(os.path.join(out, nu), 'wb').write(U.build(nu, keep))
        report['libraries'][p] = dict(old_uuid=f, new_uuid=nu, records=len(recs), kept=len(keep), dropped=len(dropped),
                                      verdicts=dict(why), dropped_names=dropped)
    json.dump(report, open(rep, 'x'), indent=1)
    L = report['libraries'].values()
    print('kept %d, dropped %d of %d records; libraries not found: %d' % (sum(x['kept'] for x in L), sum(x['dropped'] for x in L), sum(x['records'] for x in L), len(report['not_found'])))


if __name__ == '__main__':
    main()

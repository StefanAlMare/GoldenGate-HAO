"""archdiff_dump.py CACHE OUT.json: the field records of every struct and enum in __swift5_types of every image
(names and mangled field types, symbolic references resolved to qualified names; tools/fields.py) and the case
counts: {install name: {"uuid", "types": {offset: [kind, qualified name, payload cases, empty cases, [records]]}}}."""
import json, sys
sys.path.insert(0, __file__.rsplit('/', 1)[0])
import mpenum_dump as M, swift_types as S, hao_macho, types as _t
F = _t.ModuleType('fields')            # fields.py's mangled() and records(); its script part is not run
_src = open(__file__.rsplit('/', 1)[0] + '/fields.py').read()
F.__file__ = __file__.rsplit('/', 1)[0] + '/fields.py'
exec(compile(_src[:_src.index('def image_of')], F.__file__, 'exec'), F.__dict__)



def records(v, d):
    """fields.py records(), except that a zero relative offset is no field descriptor, type or name (fields.py read
    whatever followed it: for a type without a field descriptor, its code bytes, which differ by architecture)"""
    fo = v.i32(d + 16)
    if not fo: return [], []
    fd = d + 16 + fo
    n = v.u32(fd + 12); recs = []
    for k in range(n):
        r = fd + 16 + 12 * k
        to, no = v.i32(r + 4), v.i32(r + 8)
        ty = F.mangled(v, r + 4 + to)[0] if to else ''
        recs.append((v.u32(r), v.cstr(r + 8 + no) if no else '', ty))
    return recs, []


memo = {}
_name = S.name_of
def name_of(v, d, depth=0):
    if depth: return _name(v, d, depth)
    if d not in memo: memo[d] = _name(v, d)
    return memo[d]
S.name_of = name_of


def dump(path):
    c = hao_macho.Cache(path); v = M.View(c); out = {}
    for p, _ in c.paths:
        im = c.image(p); types = {}
        for a, e, sg, sn in im.sects:
            if sn != '__swift5_types': continue
            for q in range(a, e, 4):
                off = v.i32(q); t = q + (off & ~3)
                d = v.ptr(t) if off & 1 else t
                if not d: continue
                kind = v.u32(d) & 0x1f
                if kind not in (17, 18): continue
                try:
                    recs, _ = records(v, d)
                    recs = ['%x|%s|%s' % r for r in recs]
                except Exception as x:
                    recs = ['unreadable: %s' % str(x)[:60]]
                P = v.u32(d + 20) & 0xFFFFFF if kind == 18 else 0
                E_ = v.u32(d + 24) if kind == 18 else 0
                types[d - im.base] = [kind, name_of(v, d), P, E_, recs]
        if types: out[p] = dict(uuid=(im.uuid or '').lower(), types=types)
    return v.arch, out


if __name__ == '__main__':
    arch, out = dump(sys.argv[1])
    json.dump(dict(arch=arch, cache=sys.argv[1], images=out), open(sys.argv[2], 'x'), separators=(',', ':'))
    print(arch, len(out), 'images,', sum(len(x['types']) for x in out.values()), 'types')

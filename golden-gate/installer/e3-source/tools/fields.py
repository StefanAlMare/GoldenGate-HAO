"""fields.py REMAP.json OLD-CACHE NEW-CACHE OUT.json: for each remapped row, the type's field records (field names and
mangled field types, symbolic references resolved to qualified names), followed into the types they name in the same
image, compared between the old and the new x86_64 cache. Same records => same declaration => same layout inputs."""
import json, struct, sys
sys.path.insert(0, __file__.rsplit('/', 1)[0]); import swift_types as S


def mangled(v, a):
    """the mangled name at A, symbolic references written as <qualified name> (or <kind:?>), plus the descriptors"""
    out, refs, i = [], [], 0
    b = bytes(v.read(a, 1024))
    while i < len(b) and b[i]:
        c = b[i]
        if 1 <= c <= 0x17:
            off = struct.unpack('<i', b[i + 1:i + 5])[0]; t = a + i + 1 + off
            if c in (1, 2):
                d = v.ptr(t) if c == 2 else t
                out.append('<%s>' % S.name_of(v, d)); refs.append(d)
            else:
                out.append('<ref%d>' % c)
            i += 5
        elif 0x18 <= c <= 0x1f:
            out.append('<abs%d>' % c); i += 9
        else:
            out.append(chr(c)); i += 1
    return ''.join(out), refs


def records(v, d):
    """[(flags, field name, field type)] of descriptor D (struct 17 / enum 18 / class 16), and the descriptors named"""
    kind = v.u32(d) & 0x1f
    if kind not in (16, 17, 18):
        return None, []
    fd = v.rel(d + 16)
    if not fd:
        return [], []
    n = v.u32(fd + 12); size = v.u32(fd + 8) >> 16; size = size or 12
    recs, refs = [], []
    for k in range(n):
        r = fd + 16 + 12 * k
        flags = v.u32(r)
        t = v.rel(r + 4); nm = v.rel(r + 8)
        ty, rr = mangled(v, t) if t else ('', [])
        recs.append((flags, v.cstr(nm) if nm else '', ty)); refs += rr
    return recs, refs


def image_of(v, d):
    return v.images.owner(d) if hasattr(v.images, 'owner') else None


def print_(v, d, depth=0, seen=None):
    seen = set() if seen is None else seen
    if d in seen or depth > 6:
        return []
    seen.add(d)
    try:
        recs, refs = records(v, d)
    except Exception as e:        # a reference this reader cannot follow: recorded, so the row counts as unproven
        return [(depth, 'unreadable', 0, [str(e)[:80]])]
    out = [(depth, S.name_of(v, d), v.u32(d) & 0xffff, recs)]
    home = image_of(v, d)
    for r in refs:
        if image_of(v, r) == home:
            out += print_(v, r, depth + 1, seen)
    return out


remap, old_p, new_p, out_p = sys.argv[1:5]
old, new = S.load(old_p), S.load(new_p)
ob = {}; nb = {}
def base(v, memo, path):
    if path not in memo: memo[path] = v.images.base(path)
    return memo[path]
rows = json.load(open(remap))['rows']
res, stats = {}, dict(compared=0, same=0, differ=0, skipped=0, unreadable=0)
for i, r in rows.items():
    if 'new_offset' not in r:
        stats['skipped'] += 1; continue
    a = print_(old, base(old, ob, r['path']) + r['old_offset'])
    b = print_(new, base(new, nb, r['path']) + r['new_offset'])
    stats['compared'] += 1
    if 'unreadable' in json.dumps(a + b):
        stats['unreadable'] += 1; res[i] = dict(name=r['name'], path=r['path'], unreadable=True, old=a, new=b); continue
    same = json.dumps(a) == json.dumps(b)
    stats['same' if same else 'differ'] += 1
    if not same:
        res[i] = dict(name=r['name'], path=r['path'], old=a, new=b)
json.dump(dict(stats=stats, differ=res), open(out_p, 'x'), indent=1)
print(remap.rsplit('/', 1)[-1], stats)

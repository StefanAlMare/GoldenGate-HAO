"""swift_types.py: Swift nominal type descriptors of an x86_64 dyld shared cache, read as a file.

index(cache_path) -> {install name: {"uuid": hex, "types": {offset: (kind, qualified name)}}} for images whose
names are asked for. Qualified names follow the runtime tables' comments: Module.Outer.Inner, extensions add
nothing, anonymous contexts are "(private)"."""
import struct, sys
sys.path.insert(0, '/path/to/installer/R4.1/hao/runtime/tools')
import hao_catalog_gate as G

KINDS = {0: 'module', 1: 'extension', 2: 'anonymous', 16: 'class', 17: 'struct', 18: 'enum'}


def open_cache(path):
    return G.open_cache(path)


def indirectable(v, a):
    """a relative indirectable pointer at A"""
    off = v.i32(a)
    t = a + (off & ~1)
    return v.ptr(t) if off & 1 else t


def name_of(v, d, depth=0):
    if depth > 32 or not d:
        return None
    flags = v.u32(d); kind = flags & 0x1f
    parent = indirectable(v, d + 4)
    if kind == 0:
        return v.cstr(v.rel(d + 8))
    if kind == 1:          # extension: the extended type's own path is what the tables print
        got = extended(v, v.rel(d + 8), depth)
        return got if got else name_of(v, parent, depth + 1)
    if kind == 2:
        up = name_of(v, parent, depth + 1)
        return (up + '.' if up else '') + '(private)'
    if kind in (16, 17, 18):
        up = name_of(v, parent, depth + 1)
        return (up + '.' if up else '') + v.cstr(v.rel(d + 8))
    return None


def extended(v, m, depth):
    """the qualified name of an extension's extended context, from its mangled name: a symbolic reference to a
    descriptor, or a plain nominal path (So/s/module, then length-prefixed identifiers, a kind letter)."""
    b = bytes(v.read(m, 512))
    if b[:1] in (b'\x01', b'\x02'):
        off = struct.unpack('<i', b[1:5])[0]; t = m + 1 + off
        return name_of(v, v.ptr(t) if b[:1] == b'\x02' else t, depth + 1)
    s = b.split(b'\0', 1)[0].decode('latin1'); i = 0; parts = []
    if s.startswith('So'): parts.append('__C'); i = 2
    elif s.startswith('s') and not s[1:2].isdigit() is False and s[1:2].isdigit(): parts.append('Swift'); i = 1
    while i < len(s) and s[i].isdigit():
        j = i
        while j < len(s) and s[j].isdigit(): j += 1
        n = int(s[i:j]); parts.append(s[j:j + n]); i = j + n
        if i < len(s) and s[i] in 'CVOP' and (i + 1 == len(s) or s[i + 1].isdigit()): i += 1
    if i != len(s) and s[i:] not in ('C', 'V', 'O', 'P', 'Mp'): return None
    return '.'.join(parts) if parts else None


def types(v, path):
    im = G.open_cache.__globals__  # noqa
    base = v.images.base(path)
    import hao_macho
    c = v._c if hasattr(v, '_c') else None
    out = {}
    img = CACHE[v.path].image(path)
    for a, e, seg, sect in img.sects:
        if sect != '__swift5_types':
            continue
        for p in range(a, e, 4):
            off = v.i32(p); t = p + (off & ~3)
            d = v.ptr(t) if off & 1 else t
            if not d:
                continue
            kind = v.u32(d) & 0x1f
            if kind in (16, 17, 18):
                out[d - base] = (KINDS[kind], name_of(v, d))
    return img.uuid.lower(), out


CACHE = {}


def load(path):
    import hao_macho
    v = G.open_cache(path)
    CACHE[v.path] = hao_macho.Cache(v.path)
    return v

"""export_index.py CACHE OUT.json: every image's exports (defined, from the trie) and function starts:
{install name: {"base", "uuid", "exports": {name: offset}, "starts": [offsets, sorted]}}."""
import json, struct, sys
sys.path.insert(0, '/path/to/installer/R4.1/hao/runtime/tools')
import hao_macho


def uleb(b, i):
    v = s = 0
    while True:
        c = b[i]; i += 1; v |= (c & 0x7f) << s; s += 7
        if c < 0x80: return v, i


def starts(im):
    h = bytes(im.read(im.base_off, 32)); n, size = struct.unpack_from('<II', h, 16)
    lc = bytes(im.read(im.base_off + 32, size)); p = 0
    for _ in range(n):
        cmd, sz = struct.unpack_from('<II', lc, p)
        if cmd == 0x26:
            off, ln = struct.unpack_from('<II', lc, p + 8)
            b = bytes(im.linkedit(off, ln)); a = 0; i = 0; out = []
            while i < len(b) and b[i]:
                d, i = uleb(b, i); a += d; out.append(a)
            return out
        p += sz
    return []


c = hao_macho.Cache(sys.argv[1]); out = {}
for p, _ in c.paths:
    im = c.image(p)
    try:
        ex = {n: v[2] for n, v in im.exports().items() if v[0] == 'def'}
        st = starts(im)
    except (ValueError, IndexError, struct.error) as e:
        out[p] = dict(error=str(e)); continue
    out[p] = dict(base=im.base, uuid=(im.uuid or '').lower(), exports=ex, starts=st)
json.dump(out, open(sys.argv[2], 'x'), separators=(',', ':'))
print(len(out), 'images')

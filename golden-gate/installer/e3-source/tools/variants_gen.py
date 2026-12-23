"""variants_gen.py ARM64E-INDEX X86-INDEX ARM64E-CACHE [TABLE.inc]: variants_gen.inc rows from the export tries of both
caches (tools/export_index.py): an arm64e export S of a library whose x86_64 twin exports S$INODE64 (I), S$1050 (V) or
S$UNIX2003 (U) and the arm64e library does not; or an arm64e-only suffixed export S$LEGACYMAC whose base S the x86_64
library exports (L). The count after a row: arm64e images of the cache with S among their undefined symbols. With
TABLE, compares."""
import json, re, struct, sys
sys.path.insert(0, '/path/to/installer/R4.1/hao/runtime/tools')
import hao_macho
A, X = json.load(open(sys.argv[1])), json.load(open(sys.argv[2]))
SUFFIX = {'$INODE64': 'I', '$1050': 'V', '$UNIX2003': 'U'}
rows = []
for p, im in A.items():
    if 'exports' not in im or 'exports' not in X.get(p, {}): continue
    a, x = set(im['exports']), set(X[p]['exports'])
    for s in a:
        for suf, k in SUFFIX.items():
            if s + suf in x and s + suf not in a and not s.endswith(suf): rows.append((s, s + suf, p, k))
        if s.endswith('$LEGACYMAC') and s not in x and s[:-len('$LEGACYMAC')] in x: rows.append((s, s[:-len('$LEGACYMAC')], p, 'L'))
rows.sort()
want = {r[0] for r in rows}; importers = dict.fromkeys(want, 0)
c = hao_macho.Cache(sys.argv[3]); strs_cache = {}
for p, _ in c.paths:                      # undefined symbols; the cache's images share one string pool: read it once
    im = c.image(p)
    if not (im.symtab and im.dysymtab) or not im.dysymtab[5]: continue
    symoff, nsyms, stroff, strsize = im.symtab; iu, nu = im.dysymtab[4], im.dysymtab[5]
    key = (stroff, strsize)
    if key not in strs_cache: strs_cache[key] = bytes(im.linkedit(stroff, strsize))
    strs = strs_cache[key]; st = bytes(im.linkedit(symoff + 16 * iu, 16 * nu)); seen = set()
    for k in range(nu):
        strx = struct.unpack_from('<I', st, 16 * k)[0]
        n = strs[strx:strs.index(b'\0', strx)].decode('latin1')
        if n in importers and n not in seen: importers[n] += 1; seen.add(n)
lines = ['{"%s", "%s", "%s", \'%s\'},  /* %d */' % (a, b, p, k, importers[a]) for a, b, p, k in rows]
print('%d rows' % len(rows), file=sys.stderr)
if len(sys.argv) > 4:
    ROW = re.compile(r'^\{"([^"]+)", "([^"]+)", "([^"]+)", \'(.)\'\},\s*/\* (\d+) \*/')
    tw = {m.groups()[:4]: int(m.group(5)) for l in open(sys.argv[4]) if (m := ROW.match(l))}
    got = {r: importers[r[0]] for r in rows}
    print('table %d, generated %d, both %d, same count %d' % (len(tw), len(got), len(tw.keys() & got.keys()),
          sum(tw[k] == got[k] for k in tw.keys() & got.keys())), file=sys.stderr)
    for k in sorted(tw.keys() - got.keys()): print('only in table:', k, file=sys.stderr)
    for k in sorted(got.keys() - tw.keys()): print('only generated:', k, file=sys.stderr)
    for k in sorted(k for k in tw.keys() & got.keys() if tw[k] != got[k])[:8]: print('count:', k[0], tw[k], got[k], file=sys.stderr)
print('\n'.join(lines))

"""drop-changed.py TABLE: drop from gen-26C62/TABLE_gen.inc the rows whose type's declaration (fields.py) changed
between 26B131 and 26C62 or could not be read; they are listed in gen-26C62/TABLE-dropped.txt with the reason."""
import json, re, sys
t = sys.argv[1]
remap = json.load(open('remap-%s.json' % t))['rows']
f = json.load(open('fields-%s.json' % t))['differ']
bad = {}
for i, r in f.items():
    m = remap[i]
    bad[(m['new_uuid'], m['new_offset'])] = (m['name'], 'unreadable reference' if r.get('unreadable') else 'declaration changed in 26C62')
p = 'gen-26C62/%s_gen.inc' % t
row = re.compile(r'^\s*\{"([0-9a-f]{32})",\s*(0x[0-9a-f]+)')
keep, dropped = [], []
for l in open(p):
    m = row.match(l)
    if m and (m.group(1), int(m.group(2), 16)) in bad:
        dropped.append('%s %s  %s: %s' % (m.group(1), m.group(2), *bad[(m.group(1), int(m.group(2), 16))])); continue
    keep.append(l)
assert len(dropped) == len(bad), (len(dropped), len(bad))
open(p, 'w').writelines(keep)
open('gen-26C62/%s-dropped.txt' % t, 'a').write(''.join(x + '\n' for x in dropped))
print(t, 'dropped', len(dropped))

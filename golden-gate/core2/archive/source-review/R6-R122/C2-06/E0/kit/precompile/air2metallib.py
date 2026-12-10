#!/usr/bin/env python3
# GG-C2-50 (iMac): din pcap.txt (captura r2) reface fișierele .air (bitcode AIR) și perechile vertex+fragment ale cererilor marcate; scrie pairs.tsv.
import re, sys, os, hashlib, binascii
src, out = sys.argv[1], sys.argv[2]; os.makedirs(out, exist_ok=True)
rx = re.compile(r'WebKit\.GPU\[(\d+):\w+\] \[ro\.goldengate\.pipeline:capture\] (GG_\w+) (.*)$')
hexp, meta, marked, desc = {}, {}, [], {}
for line in open(src, encoding='utf-8', errors='replace'):
    m = rx.search(line.rstrip('\n'))
    if not m: continue
    pid, kind, rest = m.groups()
    if kind == 'GG_PAIRHEX':
        seq, tag, part, hx = rest.split(' ', 3); hexp.setdefault((pid, seq, tag), {})[int(part)] = hx.strip()
    elif kind == 'GG_PAIR' and ' len=' in rest:
        seq, tag, r = rest.split(' ', 2); d = dict(x.split('=', 1) for x in r.split() if '=' in x); meta[(pid, seq, tag)] = d
    elif kind == 'GG_PCAP' and 'scriu AIR' in rest:
        marked.append((pid, rest.split()[0]))
    elif kind == 'GG_PCAP':
        p = rest.split(' ', 2)
        if len(p) > 2 and p[1].startswith(('VERT[0]', 'FRAG[0]')): desc[(pid, p[0], p[1][:4])] = p[2].split()[0].replace('name=', '')
byname = {}
for k, d in meta.items():
    parts = hexp.get(k, {}); n = int(d['len'])
    if not parts or sorted(parts) != list(range(len(parts))): print('INCOMPLET', k, d.get('name'), len(parts)); continue
    b = binascii.unhexlify(''.join(parts[i] for i in range(len(parts))))
    if len(b) != n: print('LUNGIME', k, len(b), n); continue
    f = os.path.join(out, d['name'] + ('.v' if k[2].startswith('VERT') else '.f') + '.air'); open(f, 'wb').write(b)
    byname[(d['name'], k[2][:4])] = f; print('AIR', d['name'], k[2], n, hashlib.sha256(b).hexdigest()[:16])
seen = []
for pid, seq in marked:
    v, f = desc.get((pid, seq, 'VERT')), desc.get((pid, seq, 'FRAG'))
    if v and f and (v, 'VERT') in byname and (f, 'FRAG') in byname:
        if (v, f) not in seen: seen.append((v, f)); print('PERECHE', pid, seq, v, f)
    else: print('PERECHE-INCOMPLETĂ', pid, seq, v, f)
open(os.path.join(out, 'pairs.tsv'), 'w').write(''.join(f'{v}\t{f}\n' for v, f in seen))

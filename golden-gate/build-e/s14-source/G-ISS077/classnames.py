import json, sys, struct, mmap, os, bisect
exec(open('conf_index.py').read().split("main = mm['dyld_shared_cache_x86_64']")[0].replace("B = sys.argv[1]; OUT = sys.argv[2]", "B = sys.argv[1]"))
d = json.load(open('index.json'))
targets = sys.argv[2:]
allnames = set(d['objc_names'])
for t in targets:
    sa, sz = d['secs_classlist'][t]
    names = []
    for e in range(sa, sa + sz, 8):
        c = ptr(e)
        if not c: continue
        bits = ptr(c + 32) & ~7
        if not bits: continue
        np_ = ptr(bits + 24)
        names.append(cstr(np_) if np_ else None)
    hit = sorted(n for n in names if n in allnames)
    print(t.split('/')[-1], 'clase', len(names), 'referite prin nume de conformanțe din cache:', len(hit))
    for n in hit[:30]: print('    ', n, '<-', [x.split('/')[-1] for x in d['objc_names'][n]][:6])

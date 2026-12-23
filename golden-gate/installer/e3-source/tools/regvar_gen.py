"""regvar_gen.py ARM64E-CACHE X86-CACHE [TABLE.inc]: regvar_gen.inc rows: arm64-only register-variant entry points
of libobjc and libswiftCore (exports _NAME_xN, argument in xN, and _NAME_preservemost, argument in x0) whose base _NAME
the x86_64 library exports and the arm64e one exports too. Last field: 1 when the base returns its argument (the retain
family: objc-abi.h / RuntimeFunctions.def), else 0. With TABLE, compares."""
import re, sys
sys.path.insert(0, '/path/to/installer/R4.1/hao/runtime/tools')
import hao_macho
LIBS = ('/usr/lib/libobjc.A.dylib', '/usr/lib/swift/libswiftCore.dylib')
arm, x86 = hao_macho.Cache(sys.argv[1]), hao_macho.Cache(sys.argv[2])
rows, per = [], {}
for lib in LIBS:
    A, X = set(arm.image(lib).exports()), set(x86.image(lib).exports())
    for s in A:
        m = re.fullmatch(r'_(\w+?)_(?:x(\d+)|preservemost)', s)
        if not m or s in X: continue
        base = m.group(1)
        if '_' + base not in X or '_' + base not in A: continue
        reg = int(m.group(2)) if m.group(2) else 0
        rows.append((s, base, reg, 1 if 'etain' in base else 0, lib)); per[lib] = per.get(lib, 0) + 1
rows.sort(key=lambda r: (LIBS.index(r[4]), r[1], not r[0].endswith('preservemost'), r[2]))
print('%d rows: %s' % (len(rows), per), file=sys.stderr)
if len(sys.argv) > 3:
    ROW = re.compile(r'^\s*\{"([^"]+)", "([^"]+)", (\d+), (\d+)\}')
    want = [m.groups() for l in open(sys.argv[3]) if (m := ROW.match(l))]
    got = [(a, b, str(c), str(d)) for a, b, c, d, _ in rows]
    print('table %d, generated %d, same set %s, same order %s' % (len(want), len(got), set(want) == set(got), want == got), file=sys.stderr)
    for r in sorted(set(want) ^ set(got)): print('differs:', r, r in set(want), file=sys.stderr)
print('\n'.join('    {"%s", "%s", %d, %d},' % r[:4] for r in rows))

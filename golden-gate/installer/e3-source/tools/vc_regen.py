"""vc_regen.py CONTRACT.json ARCH INDEX CACHE [--check]: the anchors of an optional-data value contract, found again in a
cache by how they hang together, not by address: the setter and the getter are exports; the CoW mutation helper is the
setter's first direct call; the Optional<Data> release is the setter's tail call; the setter anchor runs through the body
closure the setter passes (its address taken inside the setter's code). Each anchor ends at its function's last
instruction (the padding before the next function start is not in it). --check: the anchors found must equal the
contract's own (address, size, sha256) in that cache; otherwise prints the new target."""
import bisect, hashlib, json, re, subprocess, sys
sys.path.insert(0, __file__.rsplit('/', 1)[0])
import codeid_x86 as C
MC = '/opt/local/bin/llvm-mc-mp-22'
TRIPLE = {'x86_64': 'x86_64-apple-macosx', 'arm64e': 'arm64e-apple-macosx'}


def insns(side, arch, a, size):
    code = bytes(side.c.read_vm(a, size))
    r = subprocess.run([MC, '--disassemble', '-triple=' + TRIPLE[arch], '--show-encoding'] + (['-mattr=+v8.5a,+pauth'] if arch == 'arm64e' else []),
                       input=' '.join('0x%02x' % b for b in code), capture_output=True, text=True)
    out, pc = [], a
    for line in r.stdout.splitlines():
        m = re.match(r'\s*(.*?)\s*(?:##|//|;) encoding: \[(.*)\]', line)
        if not m: continue
        n = len(m.group(2).split(',')); out.append((pc, n, re.sub(r'\s+', ' ', m.group(1)))); pc += n
    return out


def target(arch, pc, n, text):
    """the direct branch/call target of one instruction, and its kind"""
    if arch == 'x86_64':
        m = re.match(r'(callq|jmp)\s+(-?\d+)$', text)
        if m: return ('call' if m.group(1) == 'callq' else 'jmp'), pc + n + int(m.group(2))
        m = re.match(r'leaq (-?\d+)\(%rip\)', text)
        if m: return 'addr', pc + n + int(m.group(1))
    else:
        m = re.match(r'(bl|b)\s+#(-?\d+)$', text)
        if m: return ('call' if m.group(1) == 'bl' else 'jmp'), pc + int(m.group(2))
        m = re.match(r'adr \w+, #(-?\d+)$', text)
        if m: return 'addr', pc + int(m.group(1))
    return None, None


def targets(arch, ins):
    """target() over a function, with arm64 adrp + add pairs resolved to the address they make"""
    page, out = {}, []
    for pc, n, text in ins:
        if arch == 'arm64e':
            m = re.match(r'adrp (x\d+), #(-?\d+)$', text)
            if m: page[m.group(1)] = (pc & ~0xfff) + int(m.group(2)); out.append((None, None)); continue
            m = re.match(r'add (x\d+), (x\d+), #(\d+)$', text)
            if m and m.group(2) in page: out.append(('addr', page.pop(m.group(2)) + int(m.group(3)))); continue
        out.append(target(arch, pc, n, text))
    return out


def extent(side, arch, path, a):
    """function A's bytes up to its last instruction before the next function start (padding left out)"""
    im = side.ix[path]; st = im['starts']; o = a - im['base']; i = bisect.bisect_right(st, o)
    assert st[i - 1] == o, 'not a function start: %#x' % a
    end = st[i] - o if i < len(st) else 4096
    ins = insns(side, arch, a, end)
    PAD = ('int3', 'nop', 'udf', 'brk', 'addb %al, (%rax)', '<unknown>')
    while ins and ins[-1][2].startswith(PAD): ins.pop()
    return ins


def find(side, arch, k):
    path = k['install_name']; im = side.ix[path]; sym = k['symbol']; base = im['base']
    setter = base + im['exports'][sym]; getter = base + im['exports'][sym[:-1] + 'g']
    s = extent(side, arch, path, setter)
    ts = targets(arch, s)
    calls = [t for t in ts if t[0] == 'call']
    tails = [t for t in ts if t[0] == 'jmp' and not (setter <= t[1] < s[-1][0] + s[-1][1])]
    addrs = [t[1] for t in ts if t[0] == 'addr']
    closure = [x for x in addrs if x > setter and x - setter < 4096]
    assert len(closure) == 1, closure
    c = extent(side, arch, path, closure[0]) if closure[0] - base in im['starts'] else None
    end = (c or s)[-1]; setter_size = end[0] + end[1] - setter
    if c is None:   # the closure is inside the setter's own function range
        setter_size = s[-1][0] + s[-1][1] - setter
    cow = calls[0][1]; rel = tails[-1][1]
    def anchor(role, a, size): return dict(role=role, address=a, size=size, sha256=hashlib.sha256(bytes(side.c.read_vm(a, size))).hexdigest())
    def whole(role, a):
        ins = extent(side, arch, next(p for p, x in side.ix.items() if 'base' in x and x['base'] <= a and (p == path or True) and a - x['base'] in x.get('starts', [])) , a)
        return anchor(role, a, ins[-1][0] + ins[-1][1] - a)
    g = extent(side, arch, path, getter)
    return dict(address=setter, anchors=[anchor('setter-and-body-closure', setter, setter_size), whole('cow-mutation-helper', cow),
                                         whole('optional-data-release', rel), anchor('getter-nil-constructor', getter, g[-1][0] + g[-1][1] - getter)])


def main():
    kf, arch, index, cache = sys.argv[1:5]
    k = json.load(open(kf)); side = C.Side(index, cache)
    got = find(side, arch, k)
    if '--check' in sys.argv:
        want = k['targets'][arch]; ok = True
        for w, g in zip(want['anchors'], got['anchors']):
            same = w == g; ok &= same
            print('%-26s %s' % (w['role'], 'SAME' if same else 'DIFF want %s got %s' % ((w['address'], w['size']), (g['address'], g['size']))))
        print('reproduced' if ok and want['address'] == got['address'] else 'NOT reproduced'); sys.exit(0 if ok else 1)
    print(json.dumps(got, indent=2))


if __name__ == '__main__':
    main()

"""abi_footprint.py OLD-INDEX OLD-CACHE NEW-INDEX NEW-CACHE SYMBOLS.txt OUT.json: the argument footprint of each
exported x86_64 function, read from its code in both caches: the SysV argument registers it reads before writing them
(straight-line code from the entry, through conditional jumps, up to the first call, ret or jmp), %al (the vector-register count of a variadic call), and the stack
arguments it reads (N(%rbp), N >= 16, in a function with a frame pointer). Same footprint => the code still takes the
same arguments where the table says (an aggregate passed in memory shows as its stack offsets)."""
import json, re, sys
sys.path.insert(0, __file__.rsplit('/', 1)[0])
import codeid_x86 as C

FAM = {}
for base, names in {'rdi': 'rdi edi di dil', 'rsi': 'rsi esi si sil', 'rdx': 'rdx edx dx dl', 'rcx': 'rcx ecx cx cl',
                    'r8': 'r8 r8d r8w r8b', 'r9': 'r9 r9d r9w r9b', 'al': 'al ax eax rax'}.items():
    for n in names.split(): FAM[n] = base
for k in range(8): FAM['xmm%d' % k] = 'xmm%d' % k
WRITE_ONLY = re.compile(r'^(mov\w*|lea\w?|pop\w?|set\w+|cvt\w+|vmov\w*)$')


def regs(text):
    return [FAM[r] for r in re.findall(r'%(\w+)', text) if r in FAM]


def footprint(ins):
    written, read = set(), set()
    for t in ins:
        op, _, rest = t.partition(' ')
        ops = [o.strip() for o in re.split(r',(?![^(]*\))', rest)] if rest else []
        if op.startswith(('call', 'ret')) or op == 'jmp': break      # conditional jumps: fall through
        if op in ('xorl', 'xorq', 'pxor', 'xorps', 'xorpd', 'vxorps', 'vxorpd', 'vpxor', 'subl', 'subq') and len(ops) == 2 and ops[0] == ops[1]:
            for r in regs(ops[1]): written.add(r)
            continue
        srcs, dst = (ops[:-1], ops[-1]) if ops else ([], '')
        used = [r for o in srcs for r in regs(o)]
        if '(' in dst or not WRITE_ONLY.match(op): used += regs(dst)
        read |= {r for r in used if r not in written}
        if '(' not in dst: written |= set(regs(dst))
    stack = sorted({int(n) for t in ins for n in re.findall(r'(?<![-\w])(\d+)\(%rbp\)', t) if int(n) >= 16})
    frame = any(t == 'movq %rsp, %rbp' for t in ins[:6])
    return dict(registers=sorted(read), stack=stack if frame else None)


def main():
    oi, oc, ni, nc, syms, out = sys.argv[1:7]
    old, new = C.Side(oi, oc), C.Side(ni, nc); res = {}
    for sym in [l.strip() for l in open(syms) if l.strip()]:
        paths = sorted(set(old.where.get(sym, [])) & set(new.where.get(sym, [])))
        per = {}
        for p in paths:
            fo, _ = old.function(sym, p); fn, _ = new.function(sym, p)
            a = footprint(C.disasm(fo[2], fo[1], old)[0]); b = footprint(C.disasm(fn[2], fn[1], new)[0])
            per[p] = dict(same=a == b, old=a, new=b)
        res[sym] = dict(same=bool(per) and all(v['same'] for v in per.values()), images=per)
    json.dump(res, open(out, 'x'), indent=1)
    for k, v in res.items(): print('%-60s %s' % (k, 'SAME' if v['same'] else 'DIFFERS'))


if __name__ == '__main__':
    main()

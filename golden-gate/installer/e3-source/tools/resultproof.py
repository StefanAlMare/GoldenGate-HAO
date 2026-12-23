"""resultproof.py: the result-only-v1 / arm-narrow-v1 rule checked again on a function's own code, both slices:
- arm64e: at every exit (ret, retab) the value in w0 comes, on every path back from the exit, from an instruction that
  leaves 0 or 1 in it (cset, csinc wzr,wzr, mov #0/#1, and #1, ubfx/lsr to one bit), with no call in between;
- x86_64: at every exit (ret) the low byte of the result register was written, on every path back, by the function's
  own code after its last call.
A tail branch out of the function, an indirect branch, or a path that reaches the entry fails the proof (refuse)."""
import re, sys
sys.path.insert(0, __file__.rsplit('/', 1)[0])
import vc_regen as V

ARM_CLEAN = [re.compile(p) for p in (r'^cset w0,', r'^cset x0,', r'^csinc w0, wzr, wzr,', r'^mov w0, #[01]$', r'^mov x0, #[01]$',
             r'^and w0, w\w+, #0x1$', r'^ubfx w0, w\w+, #\d+, #1$', r'^lsr w0, w\w+, #31$', r'^mov w0, wzr$', r'^movz w0, #[01]$')]
ARM_W0 = re.compile(r'^\w+(\.\w+)? [wx]0\b')
X86_AL = re.compile(r'%(al|ax|eax|rax)$')


def cfg(arch, ins):
    pcs = [p for p, n, t in ins]; idx = {p: i for i, p in enumerate(pcs)}; preds = {i: [] for i in range(len(ins))}
    lo, hi = pcs[0], ins[-1][0] + ins[-1][1]
    bad = False
    for i, (pc, n, text) in enumerate(ins):
        kind, t = V.target(arch, pc, n, text)
        op = text.split(' ', 1)[0]
        uncond = op in ('jmp', 'b', 'ret', 'retab', 'retq', 'braa', 'br', 'brab', 'jmpq') or op.startswith('ret')
        if kind in ('jmp',) or (kind is None and (op.startswith('j') or op.startswith('b.') or op in ('cbz', 'cbnz', 'tbz', 'tbnz'))):
            m = re.search(r'#(-?\d+)$', text) if arch == 'arm64e' else None
            if arch == 'arm64e' and m and kind is None: t = pc + int(m.group(1))
            if arch == 'x86_64' and kind is None:
                mm = re.match(r'j\w+ (-?\d+)$', text)
                if mm: t = pc + n + int(mm.group(1))
            if t is not None and lo <= t < hi and t in idx: preds[idx[t]].append(i)
        if i + 1 < len(ins) and not uncond: preds[i + 1].append(i)
    return preds


def writes(arch, text):
    if arch == 'x86_64':
        op = text.split(' ', 1)[0]; ops = text.split(' ', 1)[1] if ' ' in text else ''
        if op.startswith('call'): return 'call'
        if op in ('xorl', 'xorq') and ops in ('%eax, %eax', '%rax, %rax'): return 'ok'
        if op.startswith(('set', 'mov', 'and', 'or', 'xor', 'sete', 'cmov', 'lea', 'add', 'sub', 'pop', 'sbb', 'adc', 'neg', 'not', 'shr', 'shl', 'sar')) and X86_AL.search(ops):
            return 'ok'
        return None
    op = text.split(' ', 1)[0]
    if op in ('bl', 'blr', 'blraa', 'blraaz', 'blrab', 'blrabz'): return 'call'
    if ARM_W0.match(text):
        return 'ok' if any(p.match(text) for p in ARM_CLEAN) else 'dirty'
    return None


def prove(arch, ins):
    preds = cfg(arch, ins); exits = []
    for i, (pc, n, text) in enumerate(ins):
        op = text.split(' ', 1)[0]
        if op in ('ret', 'retq', 'retab', 'retaa'): exits.append(i)
        elif op in ('br', 'braa', 'brab', 'braaz', 'brabz') or (op in ('jmpq',) and '*' in text): return False, 'indirect branch at +%d' % (pc - ins[0][0])
        elif op in ('b', 'jmp') and V.target(arch, pc, n, text)[1] is not None and not (ins[0][0] <= V.target(arch, pc, n, text)[1] < ins[-1][0] + ins[-1][1]):
            return False, 'tail branch at +%d' % (pc - ins[0][0])
    if not exits: return False, 'no exit'
    for e in exits:
        seen, stack = set(), [e]
        while stack:
            i = stack.pop()
            if i in seen: continue
            seen.add(i)
            for p in preds[i]:
                w = writes(arch, ins[p][2])
                if w == 'ok': continue
                if w in ('call', 'dirty'): return False, '%s at +%d' % (w, ins[p][0] - ins[0][0])
                stack.append(p)
            if not preds[i] and i == 0: return False, 'entry reached'
            if i == 0: return False, 'entry reached'
    return True, 'every exit'

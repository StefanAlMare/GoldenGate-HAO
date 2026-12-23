"""codeid_x86.py OLD-INDEX OLD-CACHE NEW-INDEX NEW-CACHE SYMBOLS.txt OUT.json: for each exported function, its x86_64
code in the old and the new cache compared instruction by instruction (llvm-mc), with every PC-relative operand
replaced by what it reaches: an exported function of the cache by name, a place inside the same function by its
offset, anything else as 'data'/'code' of the image. Same sequence => same x86_64 code, layout aside."""
import bisect, json, re, subprocess, sys
sys.path.insert(0, '/path/to/installer/R4.1/hao/runtime/tools')
import hao_macho
MC = '/opt/local/bin/llvm-mc-mp-22'


class Side:
    def __init__(self, index, cache):
        self.ix = json.load(open(index)); self.c = hao_macho.Cache(cache)
        self.where, self.byaddr = {}, {}
        for p, im in self.ix.items():
            if 'exports' not in im: continue
            for n, o in im['exports'].items():
                self.where.setdefault(n, []).append(p); self.byaddr[im['base'] + o] = n
        self.ranges = sorted((im['base'], p) for p, im in self.ix.items() if 'base' in im)
        self.rstarts = [a for a, _ in self.ranges]

    def function(self, sym, path):
        im = self.ix[path]; o = im['exports'][sym]; st = im['starts']
        i = bisect.bisect_right(st, o)
        if not st or st[i - 1] != o: return None, 'not a function start'
        end = st[i] if i < len(st) else None      # the image's last function: no next start
        a = im['base'] + o
        return (path, a, bytes(self.c.read_vm(a, (end - o) if end else 4096)), end is None), None


def disasm(code, start, side):
    r = subprocess.run([MC, '--disassemble', '-triple=x86_64-apple-macosx', '--show-encoding'],
                       input=' '.join('0x%02x' % b for b in code), capture_output=True, text=True)
    out, pc, pending = [], start, None
    for line in r.stdout.splitlines():
        if line.lstrip().startswith('##') or not line.strip() or line.lstrip().startswith('.'):
            continue
        m = re.match(r'\s*(.*?)\s*## encoding: \[(.*)\]', line)
        if not m: continue
        text, enc = m.group(1), m.group(2).split(',')
        n = len(enc); nxt = pc + n
        def target(disp):
            t = nxt + disp
            if start <= t < start + len(code): return 'self+%d' % (t - start)
            if t in side.byaddr: return side.byaddr[t]
            return 'elsewhere'
        mm = re.match(r'(j\w+|call\w*)\s+(-?\d+)$', text.replace('\t', ' '))
        if mm: text = mm.group(1) + ' ' + target(int(mm.group(2)))
        text = re.sub(r'(-?\d+)\(%rip\)', lambda x: '[%s](%%rip)' % target(int(x.group(1))), text)
        out.append(re.sub(r'\s+', ' ', text)); pc = nxt
    return out, r.returncode


def main():
    global old, new
    oi, oc, ni, nc, syms, out = sys.argv[1:7]
    old, new = Side(oi, oc), Side(ni, nc)
    PAD = {'addb %al, (%rax)', 'int3', 'nop', 'ud2'}


    def trimmed(ins, last=False):
        """without the padding after the function's last instruction (zero bytes, int3, nops); for an image's last
        function (no next start: 4 KiB were read), up to its first ret, ud2 or jump out of it"""
        if last:
            for k, t in enumerate(ins):
                if t.startswith(('ret', 'ud2')) or (t.startswith('jmp') and 'self+' not in t):
                    ins = ins[:k + 1]; break
        while ins and (ins[-1] in PAD or ins[-1].startswith('nop')): ins = ins[:-1]
        return ins


    res = {}
    for sym in [l.strip() for l in open(syms) if l.strip()]:
        po, pn = set(old.where.get(sym, [])), set(new.where.get(sym, []))
        if not po or not pn: res[sym] = dict(verdict='unknown', why='exported by %d / %d images' % (len(po), len(pn))); continue
        if po != pn: res[sym] = dict(verdict='moved', old=sorted(po), new=sorted(pn)); continue
        per = {}
        for path in sorted(po):
            fo, eo = old.function(sym, path); fn, en = new.function(sym, path)
            if eo or en: per[path] = dict(verdict='unknown', why=eo or en); continue
            io, inn = trimmed(disasm(fo[2], fo[1], old)[0], fo[3]), trimmed(disasm(fn[2], fn[1], new)[0], fn[3])
            if io == inn: per[path] = dict(verdict='same', instructions=len(io))
            else:
                k = next((i for i, (a, b) in enumerate(zip(io, inn)) if a != b), min(len(io), len(inn)))
                per[path] = dict(verdict='different', old_len=len(io), new_len=len(inn), first=k, old=io[k:k + 3], new=inn[k:k + 3])
        vs = {v['verdict'] for v in per.values()}
        res[sym] = dict(verdict='same' if vs == {'same'} else 'different' if 'different' in vs else 'unknown', images=per)
    json.dump(res, open(out, 'x'), indent=1)
    from collections import Counter
    print(Counter(v['verdict'] for v in res.values()))


if __name__ == '__main__':
    main()

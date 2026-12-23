"""port_auto.py TSV TREE OUT.tsv FROM-NR: continues the chain; a patch that fails at fuzz 0 is regenerated with
port_fuzz.py and taken as 'portat (context)' only when (1) the ported patch adds and removes exactly the same lines as
the original and (2) none of its added code lines already exists in the file it goes into (which would mean upstream
has the change: decided by hand). Otherwise it stops at that patch with nothing of it applied."""
import csv, sys, subprocess, re, os, collections
tsv, tree, out, start = sys.argv[1:5]
import json
DEC = json.load(open(os.path.join(os.path.dirname(os.path.abspath(out)), 'decisions.json')))
H = os.path.dirname(os.path.abspath(__file__)); PY = sys.executable
rows = [r for r in csv.DictReader(open(tsv), delimiter='\t') if r['stare'].strip() == 'APLICAT']
rows = rows[[r['nr'] for r in rows].index(start):]
def changes(text):
    c = collections.Counter()
    for l in text.splitlines():
        if (l.startswith('+') and not l.startswith('+++')) or (l.startswith('-') and not l.startswith('---')): c[l] += 1
    return c
while rows:
    nr = rows[0]['nr']
    t = subprocess.run([PY, '-I', '-B', H + '/port_chain.py', tsv, tree, out, nr], capture_output=True, text=True)
    print(t.stdout.strip()[-400:])
    if t.returncode == 0: print('chain done'); break
    stop = re.search(r'STOP at (\S+)', t.stdout).group(1)
    s = next(x for x in rows if x['nr'] == stop)
    if stop in DEC:
        d = DEC[stop]; pp = d['patch'] if d['patch'] == '-' else os.path.join(os.path.dirname(os.path.abspath(out)), d['patch'])
        subprocess.run([PY, '-I', '-B', H + '/port_one.py', tree, out, stop, s['nume'], s['sha256'], d['result'], pp, d['note']], check=True)
        rows = rows[[x['nr'] for x in rows].index(stop) + 1:]
        if not rows: print('chain done')
        continue
    pp = os.path.join(os.path.dirname(os.path.abspath(out)), 'ported', '%s-d255.patch' % stop)
    f = subprocess.run([PY, '-I', '-B', H + '/port_fuzz.py', tree, s['cale'], pp], capture_output=True, text=True)
    if f.returncode or 'True' not in f.stdout: print('MANUAL', stop, f.stdout[-600:]); sys.exit(1)
    orig = open(s['cale']).read(); new = open(pp).read()
    if changes(orig) != changes(new): print('MANUAL', stop, 'ported changes differ from the original'); sys.exit(1)
    dup = []
    for part in re.split(r'(?m)^(?=diff |--- )', new):
        m = re.search(r'(?m)^\+\+\+ b/(\S+)', part)
        if not m: continue
        cur = open(os.path.join(tree, m.group(1)), errors='ignore').read().splitlines() if os.path.exists(os.path.join(tree, m.group(1))) else []
        cs = [x.strip() for x in cur]; text = '\n'.join(cs)
        for h in re.split(r'(?m)^(?=@@ )', part)[1:]:
            blocks, b = [], []
            for l in h.splitlines()[1:]:
                if l.startswith('+'): b.append(l[1:].strip())
                elif b: blocks.append(b); b = []
            if b: blocks.append(b)
            for b in blocks:
                code = [c for c in b if c and not c.startswith(('/*', '*', '//'))]
                if not code: continue
                if (len(code) >= 2 and '\n'.join(b) in text) or (len(code) == 1 and len(code[0]) > 40 and code[0] in cs):
                    dup.append((m.group(1), b[0][:80]))
    if dup: print('MANUAL', stop, 'added lines already present:', dup[:6]); sys.exit(1)
    subprocess.run([PY, '-I', '-B', H + '/port_one.py', tree, out, stop, s['nume'], s['sha256'], 'portat (context)', pp,
                    'regenerated against moved context; same added/removed lines; no added line already present'], check=True)
    nxt = [x['nr'] for x in rows].index(stop) + 1
    rows = rows[nxt:]
    if not rows: print('chain done')

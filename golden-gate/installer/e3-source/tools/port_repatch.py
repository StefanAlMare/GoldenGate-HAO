#!/opt/local/bin/python3.14 -I -B
"""port_repatch.py PORTDIR NR EDIT.py: rewrite the ported patch NR of a port (PORTDIR/PORT-L18-d25585f7.tsv order).

Rebuilds the tree before NR from git archive 7332c3b8 (each earlier row: PORTDIR/ported/<nr>-d255.patch when
it exists, else the original patch from the MBP91 chain; 'acoperit de upstream' rows skipped), copies it,
applies NR's current patch (ported or original), runs EDIT.py with the copy as its working directory, and
writes the difference as PORTDIR/ported/NR-d255.patch. Every patch call: --forward --batch --fuzz=0.
Scratch goes under $TMPDIR (env.sh) and is removed."""
import csv, os, shutil, subprocess, sys, tempfile, runpy

REPO = '/path/to/installer/repos/hao-runtime-gg-local'
CHAIN = '/path/to/MBP91/L18/lant/LANT-LIBHAO-L18.tsv'
port, nr, edit = os.path.abspath(sys.argv[1]), sys.argv[2], os.path.abspath(sys.argv[3])
rows = {r[0]: r for r in csv.reader(open(os.path.join(port, 'PORT-L18-d25585f7.tsv')), delimiter='\t') if r[0][:1].isdigit()}
orig = {r[1]: r[5] for r in csv.reader(open(CHAIN), delimiter='\t')}
order = [r[1] for r in csv.reader(open(CHAIN), delimiter='\t') if r[1] in rows]


def patch_of(n):
    p = os.path.join(port, 'ported', n + '-d255.patch')
    return p if os.path.exists(p) else orig[n]


def apply(tree, p):
    subprocess.run(['patch', '-p1', '--forward', '--batch', '--fuzz=0', '-s', '--no-backup-if-mismatch', '-i', p], cwd=tree, check=True)


w = tempfile.mkdtemp()
try:
    a, b = os.path.join(w, 'a'), os.path.join(w, 'b')
    os.mkdir(a)
    subprocess.run('git -C "%s" archive 7332c3b8 | tar -x -C "%s"' % (REPO, a), shell=True, check=True)
    for n in order:
        if n == nr: break
        if rows[n][3].startswith('acoperit'): continue
        apply(a, patch_of(n))
    shutil.copytree(a, b, symlinks=True)
    apply(b, patch_of(nr))
    here = os.getcwd(); os.chdir(b)
    try: runpy.run_path(edit, run_name='__main__')
    finally: os.chdir(here)
    out = []
    for root, _, files in os.walk(b):
        for f in files:
            rel = os.path.relpath(os.path.join(root, f), b)
            fa = os.path.join(a, rel)
            if os.path.exists(fa) and open(fa, 'rb').read() == open(os.path.join(b, rel), 'rb').read(): continue
            d = subprocess.run(['diff', '-u', '--label', 'a/' + rel if os.path.exists(fa) else '/dev/null', '--label', 'b/' + rel,
                                fa if os.path.exists(fa) else '/dev/null', os.path.join(b, rel)], capture_output=True, text=True)
            out.append((rel, d.stdout))
    for root, _, files in os.walk(a):   # files the patch removes
        for f in files:
            rel = os.path.relpath(os.path.join(root, f), a)
            if not os.path.exists(os.path.join(b, rel)):
                d = subprocess.run(['diff', '-u', '--label', 'a/' + rel, '--label', '/dev/null', os.path.join(a, rel), '/dev/null'],
                                   capture_output=True, text=True)
                out.append((rel, d.stdout))
    open(os.path.join(port, 'ported', nr + '-d255.patch'), 'w').write(''.join(t for _, t in sorted(out)))
    print('wrote ported/%s-d255.patch: %d files' % (nr, len(out)))
finally:
    shutil.rmtree(w)

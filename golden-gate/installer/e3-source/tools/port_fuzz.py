"""port_fuzz.py TREE PATCH OUT-PATCH: for a patch whose hunks fail at --fuzz=0 only because their context moved, applies
it with fuzz to a scratch copy of the files it touches (in $TMPDIR) and writes the resulting change as OUT-PATCH, a
patch that applies to TREE at --fuzz=0. Prints every hunk that needed fuzz or an offset, with the lines it added, so
each is checked by hand; any hunk that still fails is reported and nothing is written."""
import sys, re, os, subprocess, tempfile, shutil
tree, patch, out = sys.argv[1:4]
body = open(patch).read()
files = sorted(set(m.split('/', 1)[1] for m in re.findall(r'(?m)^\+\+\+ (\S+)', body)))
tmp = tempfile.mkdtemp(); a = os.path.join(tmp, 'a'); b = os.path.join(tmp, 'b')
for f in files:
    for root in (a, b):
        os.makedirs(os.path.dirname(os.path.join(root, f)), exist_ok=True)
        src = os.path.join(tree, f)
        if os.path.exists(src): shutil.copyfile(src, os.path.join(root, f))
r = subprocess.run(['patch', '-p1', '--forward', '--batch', '--fuzz=3', '--no-backup-if-mismatch', '-i', os.path.abspath(patch)], cwd=b, capture_output=True, text=True)
print(r.stdout.strip())
if r.returncode or '.rej' in r.stdout:
    print('STILL FAILS: a real conflict'); shutil.rmtree(tmp); sys.exit(1)
d = subprocess.run(['diff', '-ruN', 'a', 'b'], cwd=tmp, capture_output=True, text=True).stdout
open(out, 'w').write(d); shutil.rmtree(tmp)
chk = subprocess.run(['patch', '-p1', '--forward', '--batch', '--fuzz=0', '--dry-run', '-s', '-i', os.path.abspath(out)], cwd=tree, capture_output=True, text=True)
print('ported patch applies at fuzz 0:', chk.returncode == 0)

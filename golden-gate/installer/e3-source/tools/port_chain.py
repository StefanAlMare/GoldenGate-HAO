"""port_chain.py TSV TREE OUT.tsv [FROM-NR]: applies the APLICAT patches of the MBP91 L18 chain list, in order, to TREE
(patch -p1 --fuzz=0, dry run first) and appends a row to OUT.tsv per patch: nr, name, sha256, result, files, tree digest.
It stops at the first patch that does not apply cleanly, with nothing of it applied, so that patch is triaged by hand
(applied/ported/covered upstream/stopped) and the run resumed with FROM-NR = the next one."""
import csv, hashlib, subprocess, sys, re, os
tsv, tree, out = sys.argv[1:4]; start = sys.argv[4] if len(sys.argv) > 4 else None
def dig():
    return subprocess.run("find . -type f ! -path './build*' -print0 | sort -z | xargs -0 shasum -a 256 | shasum -a 256",
                          shell=True, cwd=tree, capture_output=True, text=True).stdout[:64]
rows = [r for r in csv.DictReader(open(tsv), delimiter='\t') if r['stare'].strip() == 'APLICAT']
# decisions.json beside OUT.tsv: an entry with "force": true is taken even when the original applies (a port that
# changes what the patch does on purpose, recorded with its reason), so the chain stops there for port_auto.py
_dp = os.path.join(os.path.dirname(os.path.abspath(out)), 'decisions.json')
FORCE = {k for k, v in (__import__('json').load(open(_dp)) if os.path.exists(_dp) else {}).items() if v.get('force')}
if start: rows = rows[[r['nr'] for r in rows].index(start):]
new = not os.path.exists(out); f = open(out, 'a')
if new: f.write('nr\tnume\tsha256\trezultat\tfisiere\tarbore_dupa\tnota\n')
for r in rows:
    body = open(r['cale'], 'rb').read()
    if hashlib.sha256(body).hexdigest() != r['sha256']: sys.exit('sha mismatch ' + r['nr'])
    files = sorted(set(m.split('/', 1)[1] for m in re.findall(rb'^\+\+\+ (\S+)', body, re.M) for m in [m.decode()] if '/' in m))
    if r['nr'] in FORCE:
        print('STOP at %s %s\n(forced decision)' % (r['nr'], r['nume'])); f.close(); sys.exit(1)
    d = subprocess.run(['patch', '-p1', '--forward', '--batch', '--fuzz=0', '--dry-run', '-i', r['cale']], cwd=tree, capture_output=True, text=True)
    if d.returncode:
        print('STOP at %s %s\n%s' % (r['nr'], r['nume'], d.stdout[-3000:])); f.close(); sys.exit(1)
    subprocess.run(['patch', '-p1', '--forward', '--batch', '--fuzz=0', '-s', '--no-backup-if-mismatch', '-i', r['cale']], cwd=tree, check=True)
    t = dig()[:8]; f.write('\t'.join([r['nr'], r['nume'], r['sha256'][:8], 'aplicat curat', ' '.join(files), t, '']) + '\n'); f.flush()
    print(r['nr'], 'clean', t)
print('chain done')

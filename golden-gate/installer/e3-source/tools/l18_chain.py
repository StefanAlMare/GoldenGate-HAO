"""l18_chain.py TSV TREE: applies the APLICAT patches of the MBP91 L18 chain list in order (patch -p1 --fuzz=0),
checking each patch's sha256 and, where the list gives one, the tree digest after it (the L18 build script's dig)."""
import csv, hashlib, subprocess, sys
tsv, tree = sys.argv[1:3]
def dig():
    out = subprocess.run("find . -type f ! -path './build*' -print0 | sort -z | xargs -0 shasum -a 256 | shasum -a 256",
                         shell=True, cwd=tree, capture_output=True, text=True).stdout
    return out[:64]
print('base', dig()[:8])
for r in csv.DictReader(open(tsv), delimiter='\t'):
    if r['stare'].strip() != 'APLICAT': print('skip', r['nr'], r['stare']); continue
    if hashlib.sha256(open(r['cale'], 'rb').read()).hexdigest() != r['sha256']: sys.exit('sha mismatch ' + r['nr'])
    p = subprocess.run(['patch', '-p1', '--fuzz=0', '-s', '--no-backup-if-mismatch', '-i', r['cale']], cwd=tree, capture_output=True, text=True)
    if p.returncode: sys.exit('FAIL %s: %s' % (r['nr'], p.stdout + p.stderr))
    d = dig()[:8]; want = r['arbore_dupa'].split(' ')[0] if r['arbore_dupa'] else ''
    print(r['nr'], d, ('ok' if d == want else 'EXPECTED ' + want) if want else '')
print('final', dig()[:8])

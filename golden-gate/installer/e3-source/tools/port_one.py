"""port_one.py TREE OUT.tsv NR NAME ORIG-SHA RESULT PATCH NOTE: applies PATCH (a ported or upstream-covered decision)
with --fuzz=0 and appends its row to OUT.tsv; RESULT 'acoperit de upstream' applies nothing."""
import sys, subprocess, re
tree, out, nr, name, sha, result, patch, note = sys.argv[1:9]
files = ''
if result != 'acoperit de upstream':
    body = open(patch, 'rb').read()
    files = ' '.join(sorted(set(m.decode().split('/', 1)[1] for m in re.findall(rb'^\+\+\+ (\S+)', body, re.M))))
    subprocess.run(['patch', '-p1', '--forward', '--batch', '--fuzz=0', '-s', '--no-backup-if-mismatch', '-i', patch], cwd=tree, check=True)
t = subprocess.run("find . -type f ! -path './build*' -print0 | sort -z | xargs -0 shasum -a 256 | shasum -a 256",
                   shell=True, cwd=tree, capture_output=True, text=True).stdout[:8]
open(out, 'a').write('\t'.join([nr, name, sha[:8], result, files, t, note]) + '\n'); print(nr, result, t)

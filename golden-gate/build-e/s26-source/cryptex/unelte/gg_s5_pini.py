#!/usr/bin/env python3
"""MBP91 - Cryptex S5: verifica SHA-256 al tuturor intrarilor si uneltelor din PINI.txt (cai fata de MBP91) si al producatorului. Doar citire.
Folosire: gg_s5_pini.py MBP91 PINI.txt PRODUCER producer-sha-inregistrate.json"""
import hashlib
import json
import sys
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
R, PINI, P, REC = map(Path, sys.argv[1:5])


def sha(p):
    try:
        with open(p, 'rb') as f: return hashlib.file_digest(f, 'sha256').hexdigest()
    except OSError as e: return 'lipsa (%s)' % e.strerror


rows = [(R / l[66:], l[:64], l[66:]) for l in PINI.read_text().splitlines() if l and l[0] != '#']
rows += [(P / n, v[0] if isinstance(v, list) else v, 'producator: ' + n) for n, v in json.loads(REC.read_text()).items()]
with ThreadPoolExecutor(6) as ex: got = list(ex.map(lambda r: sha(r[0]), rows))
bad = [(n, w[:12], g[:40]) for (_, w, n), g in zip(rows, got) if g != w]
for b in bad: print('DIFERA  %s: asteptat %s, gasit %s' % b)
print('intrari si unelte verificate: %d, diferite %d' % (len(rows), len(bad))); print('GG_S5_PINI=' + ('FAIL' if bad else 'PASS')); sys.exit(bool(bad))

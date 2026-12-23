"""run-make-on-mac.py [--dry-run] ROW...: release/make-on-mac's own steps for golden 26C62 (lock folders golden/26C62,
25G342, common), only ROWS, with every attach and detach through release/ownimage (journal: OWNIMAGE_JOURNAL)."""
import runpy, sys, time
from pathlib import Path
TOP = Path('/path/to/installer/R4.1/hao')
M = runpy.run_path(str(TOP / 'release/make-on-mac'))
dry = '--dry-run' in sys.argv
rows = [a for a in sys.argv[1:] if not a.startswith('--')]
fs = [TOP / 'release/inputs/golden/26C62', TOP / 'release/inputs/25G342', TOP / 'release/inputs/common']
a = {'golden_build': '26C62', 'donor_build': '25G342'}
work = Path('/path/to/installer/r2-26c62/make-on-mac-work'); work.mkdir(exist_ok=True)
with open(work / 'make-on-mac.log', 'a') as log:
    r = M['Run'](fs, work, log, dry)
    try:
        failed = []
        for made, fn in M['steps'](r, fs, a):    # a first make: no pin to check yet, so each step is called itself
            if not set(made) & set(rows):
                continue
            t = time.time(); print('make %s' % ', '.join(made), flush=True)
            try:
                fn()
                print('made %s (%.0f s)' % (', '.join(made), time.time() - t), flush=True)
            except Exception as e:
                print('  STOPPED: %s: %s' % (type(e).__name__, e), flush=True); failed += made; break
    finally:
        r.close()
print('failed:', failed)
sys.exit(1 if failed else 0)

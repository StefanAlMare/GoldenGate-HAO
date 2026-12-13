#!/usr/bin/env python3
"""gg_lint_bash32 — găsește în scripturile bash locurile unde o variabilă fără acolade e urmată direct de un caracter
non-ASCII (de ex. „$NI×”). Bash 3.2 din macOS poate lua octeții UTF-8 drept parte din nume („NI?: unbound variable”,
GG-S13-Dupa linia 116). Corect: „${NI}×”. Folosire: gg_lint_bash32.py fișier... ; cod 1 dacă găsește ceva."""
import re, sys
pat = re.compile(rb'\$([A-Za-z_][A-Za-z0-9_]*)(?=[\x80-\xff])')
bad = 0
for fn in sys.argv[1:]:
    with open(fn, 'rb') as f:
        for n, line in enumerate(f, 1):
            for m in pat.finditer(line):
                bad += 1
                print(f"{fn}:{n}: ${m.group(1).decode()} urmat de non-ASCII: {line.decode('utf-8', 'replace').strip()[:160]}")
print(f"GG_LINT_BASH32 {'OK' if bad == 0 else 'GASIT=' + str(bad)} ({len(sys.argv) - 1} fișiere)")
sys.exit(1 if bad else 0)

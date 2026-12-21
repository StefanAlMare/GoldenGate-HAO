#!/usr/bin/env python3
"""MBP91 - Cryptex S5, pasul 4 (root): gg_r5b_pack.py, neschimbat, cu baza = os.dmg S4 in loc de os.dmg Apple (care nu e pe Mac Pro).
Continutul din afara cache-ului al lui S4 e identic cu baza folosita la S4 (CRYPTEX-S4/baza-28.11-vs-S4.json, 8159 intrari, 0 diferente), iar familia
x86_64 se inlocuieste intreaga. O singura adaptare: fold.match_input verifica de regula ca familia s-a construit din cache-ul bazei; aici baza
are deja cache-ul S4, deci verificarea se face fata de dosarul de intrare folosit la construire.
Folosire: gg_s5_pack.py R5B_PACK INTRARE/System/Library/dyld PRODUCER BAZA_os.dmg FAMILIE STAGE RAPORT.json"""
import runpy
import sys
from pathlib import Path
PACK, INPUT = sys.argv[1], Path(sys.argv[2]).resolve()
P = Path(sys.argv[3]).resolve()
sys.path[:0] = [str(P / 'patches/golden-gate-userspace/src'), str(P / 'patches/golden-gate-shared-cache/src')]
import fold  # noqa: E402
original = fold.match_input


def match_input(directory, inputs, workspace, resign, edits=None):
    if fold.PREFIX not in fold.cache_files(directory): raise fold.Refused('baza nu are cache x86_64')
    return original(INPUT, inputs, workspace, resign, edits)


fold.match_input = match_input
sys.argv = [PACK, *sys.argv[3:]]
runpy.run_path(PACK, run_name='__main__')

#!/usr/bin/env python3
"""MBP91 - Cryptex S5, pasul 1: cache-ul de intrare, identic cu cel din care s-a construit S4.
Fisierele .01-.06, .atlas si .map de pe Mac Pro sunt deja identice cu intrarea S4 (SHA). Fisierul principal difera numai prin purtatorul de
identitate a codului (codeid): pe disc e o versiune mai veche. Aici se ia purtatorul din familia S4 construita (__TEXT 8 KiB la aceeasi
pozitie; __DATA la pozitia mutata cu 0x40000, cat a crescut fisierul S4), se re-semneaza cu cache_pages.py al producatorului si se cere
SHA-256 exact al intrarii S4. Orice alt rezultat = STOP; nimic nu merge mai departe.
Folosire: gg_s5_intrare.py PRODUCER INTRARE_S4/System/Library/dyld FAMILIE_S4 IESIRE/System/Library/dyld"""
import hashlib
import subprocess
import sys
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
P, SRC, S4, OUT = map(Path, sys.argv[1:5])
sys.path.insert(0, str(P / 'patches/golden-gate-userspace/src'))
from cache_pages import resign_file  # noqa: E402

B = 'dyld_shared_cache_x86_64'
WANT = {B: '66de4ac02ffdd5be951dac3d741572d397ec6be340dbae7bdbe7461f879a9923',
        B + '.01': 'e227537f23dfa1c52edf50ec873d9e7b001b1f0159f0b762f49f4babbe1b4854', B + '.02': '08139596f48c7ffc74fa659adc8d0840231e5e1086164b8073938c6140e67f84',
        B + '.03': 'bec91790c52feb6bd14d4c807d016ccb76db8edbf44ff3375d1ce7a2ed313fae', B + '.04': 'd7820f06d528aac1878216d952a102ea65409fc71080c551e0cac13e22d5211d',
        B + '.05': 'a197e696fb0d123c5df13060c2b492f98d765611e20ffe97aa8452d02606ea98', B + '.06': '18b1d76939fa79c4d540d8d8c55590172cca3cca8b2ddc0e0a3c4e26c359f0f4',
        B + '.atlas': '74b7a020bc5ba8c9650feebb2fb1d0feb35035d2dad472d5482bf242cc0cf295', B + '.map': '888888eadb0c2e7adbaa8403ae20dd6c3202b8d6114036c01739a17807a412bb'}
OLD = '58af8b8d06049a0b92b5d910ab9098dd2094703a072e2dc35e10f86b93a1572f'
ZONE = [(0x27f72000, 0x27f72000, 0x2000), (0x2c508000, 0x2c548000, 0x8000)]      # pozitia in intrare, in familia S4, marimea


def sha(p):
    with open(p, 'rb') as f: return hashlib.file_digest(f, 'sha256').hexdigest()


def stop(t): sys.exit('GG_S5_INTRARE=FAIL ' + t)


if OUT.exists(): stop('exista deja: %s' % OUT)
OUT.mkdir(parents=True)
for n in WANT:
    if subprocess.run(['/bin/cp', '-c', str(SRC / n), str(OUT / n)], capture_output=True).returncode: subprocess.run(['/bin/cp', str(SRC / n), str(OUT / n)], check=True)
with ThreadPoolExecutor(5) as ex: got = dict(zip(WANT, ex.map(lambda n: sha(OUT / n), WANT)))
if got[B] != OLD: stop('fisierul principal de pornire difera: ' + got[B])
bad = [n for n in WANT if n != B and got[n] != WANT[n]]
if bad: stop('fisiere diferite de intrarea S4: %s' % bad)
changed = 0
with open(S4 / B, 'rb') as s, open(OUT / B, 'r+b') as f:
    for at, s4, n in ZONE:
        s.seek(s4); new = s.read(n); f.seek(at); old = f.read(n); f.seek(at); f.write(new); changed += sum(a != b for a, b in zip(old, new))
resign_file(OUT / B, force=True)
h = sha(OUT / B)
if h != WANT[B]: stop('fisierul principal rezultat %s nu e intrarea S4' % h)
print('cache de intrare: 9 fisiere identice cu intrarea S4 (principal %s, %d octeti ai purtatorului adusi la zi)' % (h[:8], changed))
print('GG_S5_INTRARE=PASS')

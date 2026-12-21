#!/usr/bin/env python3
"""MBP91 - proba in memorie a etapei comune S4+S5 si a recitirii, fara constructie si fara scrierea vreunui cache.
 A. familia S4 dinaintea etapei exporturilor + garda asezata in memorie: planul S4 si planul S5 impreuna, aplicate, recitite.
 B. recitirea S5 (familie()) pe familia S4 instalata + garda + editari: PASS; apoi stricaciuni pe rand: refuz.
Folosire: gg_s5_proba2.py PRODUCER ISS042 UNELTE_S3 ETAPA_S4 FAMILIE_S4 GARDA.dylib SLOTURI_S4"""
import copy
import json
import runpy
import sys
from pathlib import Path
P, X42, S3, STAGE, FAM, GUARD, SLOTS = sys.argv[1:8]
here = Path(__file__).resolve().parent
sys.path[:0] = [str(here), S3, X42, P + '/tools/shared-cache/src']
import gg_s3r2_exports as x  # noqa: E402
import gg_s5_edits as e  # noqa: E402
import gg_s5_make as mk  # noqa: E402
import gg_s5_readback as rb  # noqa: E402
import gg_iss042_exports  # noqa: E402
gg_iss042_exports.OPTIONAL = {}
A_UUID = '4DEF3949-BEF5-3069-9BE1-4CAF83C95737'
src = (here / 'gg_s5_proba.py').read_text(); src = src[:src.index("uuid = subprocess")]
def copie(folder):
    old = sys.argv; sys.argv = ['x', P, X42, folder, GUARD]
    ns = {'__file__': str(here / 'gg_s5_proba.py'), '__name__': 'proba'}; exec(compile(src, 'gg_s5_proba.py', 'exec'), ns); sys.argv = old
    return ns
import subprocess  # noqa: E402
uuid = subprocess.check_output(['/usr/bin/dwarfdump', '--uuid', GUARD], text=True).split()[1]; bad = 0
def da(nume, f):
    global bad
    try: r = f(); print('PASS ', nume); return r
    except BaseException as r: print('FAIL ', nume, type(r).__name__, str(r)[:600]); bad += 1
def nu(nume, f):
    global bad
    try: f(); print('FAIL  acceptat:', nume); bad += 1
    except (rb.Fail, e.Refuz) as r: print('PASS  refuz la', nume + ':', str(r)[:150])
    except BaseException as r: print('FAIL  alta eroare la', nume, type(r).__name__, str(r)[:300]); bad += 1
a = copie(STAGE); A = a['Copie'](); mk.leaga(x, e, uuid)
got = da('A1 planul S4 + S5 in aceeasi etapa', lambda: x.plan(A, A_UUID))
if got:
    edits, rep = got; print('INFO  editari in total', len(edits)); A.scrie(edits); da('A2 recitirea comuna S4 + S5', lambda: x.plan_check(A, rep))
b = copie(FAM); ref = b['fam']; N = b['Copie'](); N.scrie(e.plan(N, uuid)[0])
r = da('B1 recitirea S5 fata de S4 instalat', lambda: rb.familie(N, ref, uuid, GUARD)); print('INFO ', json.dumps(r)[:700])
if got: r = da('B2 etapa S4+S5 din memorie fata de S4 instalat', lambda: rb.familie(A, ref, uuid, GUARD)); print('INFO ', json.dumps(r)[:900])
for nume, at in [('un octet de cod Apple (CoreFoundation)', 0x7ff807a69000 + 0x50000), ('un octet in adaptorul S4', 0x7ff828048000 + 0x3000), ('un octet in datele VideoProcessing', 0x7ffa405dc638)]:
    M = b['Copie'](); M.over = dict(N.over); M.rau = [(at, bytes([ref.read(at, 1)[0] ^ 1]))]; nu(nume, lambda: rb.familie(M, ref, uuid, GUARD))
nu('familie fara garda', lambda: rb.familie(ref, ref, uuid, GUARD))
s = json.loads(Path(SLOTS).read_text()); da('B3 sloturi identice', lambda: rb.sloturi(s, s))
t = copy.deepcopy(s); t[3]['implementation'] += 8; nu('un slot cu alta tinta', lambda: rb.sloturi(t, s)); nu('un slot lipsa', lambda: rb.sloturi(s[1:], s))
print('GG_S5_PROBA2=' + ('FAIL' if bad else 'PASS')); sys.exit(bad != 0)

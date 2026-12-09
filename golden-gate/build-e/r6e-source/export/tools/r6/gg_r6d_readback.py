#!/usr/bin/env python3
"""GG-R6D readback (R6C fără redirecționarea _MTLCopyAllDevicesWithObserver: exportul trebuie să rămână identic cu referința) = verificarea R5B (gg_r5b_readback.py bf14b41e, NESCHIMBAT: aceleași imagini Apple la aceleași adrese,
codul Apple identic octet cu octet, o singură imagine /usr/lib/hao, cele 24 de sloturi Metal spre gg_native_* din adaptorul
NOU) cu UUID-ul adaptorului R6C, PLUS verificarea GG-ISS042 (gg_iss042_exports.readback): în trie-ul de exporturi al Metal,
exact cele 3 exporturi de creare a dispozitivului duc la învelișurile adaptorului R6C; celelalte exporturi Metal sunt
identice cu familia instalată de referință (R7R4R1).
Folosire: python3.14 -I -B gg_r6d_readback.py R5B_READBACK ISS042_TOOLS PRODUCER ADAPTOR_UUID \\
          FAMILIE_NOUA FAMILIE_VECHE R7R4R1_Result.json ADAPTOR_NOU ADAPTOR_VECHI RAPORT.json
"""
import importlib.util
import json
from pathlib import Path
import sys

R5B, ISS042, PRODUCER, UUID = sys.argv[1:5]
NEW, OLD, RESULT, NEW_AD, OLD_AD, REPORT = sys.argv[5:11]
WANT = {'_MTLCreateSystemDefaultDevice', '_MTLCopyAllDevices'}
NOT = '_MTLCopyAllDevicesWithObserver'

spec = importlib.util.spec_from_file_location('gg_r5b_readback', R5B)
rb = importlib.util.module_from_spec(spec)
spec.loader.exec_module(rb)
rb.G5_UUID = UUID.replace('-', '').lower()[:8]          # adaptorul așteptat în familia nouă = R6C
rc = rb.main(NEW, OLD, RESULT, NEW_AD, OLD_AD, REPORT)
data = json.loads(Path(REPORT).read_text())
data['kind'] = 'GG-R6D/family-readback'
data['adapter_expected'] = UUID
if rc == 0:
    sys.path.insert(0, str(Path(PRODUCER).resolve() / 'tools/shared-cache/src'))
    sys.path.insert(0, str(Path(ISS042).resolve()))
    import gg_iss042_exports as x
    x.OPTIONAL = {}
    from dyld_rebuild.candidate import CandidateFamily
    fam_new, fam_old = rb.Family(NEW), rb.Family(OLD)
    counts = [(len(f.images), len(f.names) - 1) for f in (fam_new, fam_old)]
    a = CandidateFamily(str(Path(NEW) / rb.BASE), image_count=counts[0][0], subcache_count=counts[0][1])
    b = CandidateFamily(str(Path(OLD) / rb.BASE), image_count=counts[1][0], subcache_count=counts[1][1])
    try:
        res = x.readback(a, b, UUID)
        missing = sorted(WANT - set(res['redirected']))
        if missing:
            raise RuntimeError('exporturi Metal neredirecționate: ' + ', '.join(missing))
        if NOT in res['redirected'] or set(res['redirected']) != WANT:
            raise RuntimeError('redirecționări neașteptate: ' + ', '.join(res['redirected']))
        res['not_redirected'] = NOT
        data['checks']['6_metal_native_exports'] = res
        print('6_metal_native_exports', json.dumps(res)[:600])
        print('GG_ISS042_READBACK=PASS')
    except Exception as error:                       # require() din producător sau verificarea de mai sus
        data['checks']['6_metal_native_exports'] = dict(error=str(error))
        data['verdict'] = 'FAIL'
        data['reason'] = 'GG-ISS042: ' + str(error)
        print('GG_ISS042_READBACK=FAIL', error)
        rc = 1
    finally:
        a.close(); b.close()
Path(REPORT).write_text(json.dumps(data, indent=2) + '\n')
print('GG_R6D_READBACK=' + data['verdict'])
sys.exit(rc)

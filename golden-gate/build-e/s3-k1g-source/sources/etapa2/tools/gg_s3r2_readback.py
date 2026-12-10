#!/usr/bin/env python3
"""GG-S3 readback r2 (10.12) — gg_s3_readback.py + verificarea MTLCompiler 32023/32024 (gg_s3r2_exports.readback): în fiecare,
_MTLCodeGenServiceBuildRequest duce la garda compilatorului din adaptorul NOU, exportul nou _gg_mtlc_build_request_orig = funcția
originală, toate celelalte exporturi identice cu referința, trie-ul nou în coada nulă a LINKEDIT-ului (fără suprapuneri), comenzile de
încărcare schimbate doar în câmpurile exporturilor. Restul (de aici în jos), neschimbat față de r1:
GG-S3 readback (etapa 3 = S2 + GG-LEGACY-GL-TSD-GUARD r5, intrarea prin libSystem.B) — derivat din gg_s2_readback.py 7ae669dd.
Ca S2: verificarea R5B (gg_r5b_readback.py bf14b41e, NESCHIMBAT: aceleași
imagini Apple la aceleași adrese, codul Apple identic octet cu octet, o singură imagine /usr/lib/hao, cele 24 de sloturi Metal spre
gg_native_* din adaptorul NOU S2), PLUS verificarea trie-urilor (gg_s2_exports.readback): exact _MTLCreateSystemDefaultDevice,
_MTLCopyAllDevices (Metal), _pthread_key_create, _pthread_key_delete (libsystem_pthread, inert cât timp biblioteca vine de pe
disc) duc la adaptorul S2; toate celelalte exporturi ale celor două biblioteci identice cu familia de referință (R7R4R1); PLUS
libSystem.B (gg_s3_exports.readback): exact 2 exporturi NOI, _pthread_key_create și _pthread_key_delete, spre gg_glpin_pthread_key_*
din adaptor; trie-ul nou în coada nulă a LINKEDIT-ului referinței; trie-ul vechi neatins; comenzile de încărcare schimbate doar în
offsetul și mărimea exporturilor; PLUS sloturile de interpunere = exact cele 24 R7R4
și cele 4 sloturi GOT WithObserver identice cu referința (ca R6E).
Folosire: python3.14 -I -B gg_s3r2_readback.py R5B_READBACK ISS042_TOOLS PRODUCER ADAPTOR_UUID \\
          FAMILIE_NOUA FAMILIE_VECHE R7R4R1_Result.json ADAPTOR_NOU ADAPTOR_VECHI RAPORT.json POINTER_EDITS_NOU POINTER_EDITS_R7R4
"""
import importlib.util
import json
from pathlib import Path
import sys

R5B, ISS042, PRODUCER, UUID = sys.argv[1:5]
NEW, OLD, RESULT, NEW_AD, OLD_AD, REPORT = sys.argv[5:11]
PE_NEW, PE_REF = sys.argv[11:13]
# cele 4 sloturi GOT _MTLCopyAllDevicesWithObserver din R6C/R6D (run-r6d-20261208-225146/work/build/patch/patch/pointer-edits.json)
OBS_GOT = (140704202492496, 140725677319896, 140729972259832, 140729972259840)
WANT = {'_MTLCreateSystemDefaultDevice', '_MTLCopyAllDevices', '_pthread_key_create', '_pthread_key_delete'}
NOT = '_MTLCopyAllDevicesWithObserver'
ADDED = {'_pthread_key_create', '_pthread_key_delete'}   # libSystem.B, noi
MTLC = {'32023', '32024'}                              # MTLCompiler: redirecționare + original

spec = importlib.util.spec_from_file_location('gg_r5b_readback', R5B)
rb = importlib.util.module_from_spec(spec)
spec.loader.exec_module(rb)
rb.G5_UUID = UUID.replace('-', '').lower()[:8]          # adaptorul așteptat în familia nouă = S2
rc = rb.main(NEW, OLD, RESULT, NEW_AD, OLD_AD, REPORT)
data = json.loads(Path(REPORT).read_text())
data['kind'] = 'GG-S3/family-readback'
data['kind_revision'] = 'r2 (MTLCompiler 32023/32024)'
data['adapter_expected'] = UUID
if rc == 0:
    sys.path.insert(0, str(Path(PRODUCER).resolve() / 'tools/shared-cache/src'))
    sys.path.insert(0, str(Path(ISS042).resolve()))
    sys.path.insert(0, str(Path(__file__).resolve().parent))
    import gg_iss042_exports
    gg_iss042_exports.OPTIONAL = {}
    import gg_s3r2_exports as x
    from dyld_rebuild.candidate import CandidateFamily
    fam_new, fam_old = rb.Family(NEW), rb.Family(OLD)
    counts = [(len(f.images), len(f.names) - 1) for f in (fam_new, fam_old)]
    a = CandidateFamily(str(Path(NEW) / rb.BASE), image_count=counts[0][0], subcache_count=counts[0][1])
    b = CandidateFamily(str(Path(OLD) / rb.BASE), image_count=counts[1][0], subcache_count=counts[1][1])
    try:
        res = x.readback(a, b, UUID)
        missing = sorted(WANT - set(res['redirected']))
        if missing:
            raise RuntimeError('exporturi neredirecționate: ' + ', '.join(missing))
        if NOT in res['redirected'] or set(res['redirected']) != WANT:
            raise RuntimeError('redirecționări neașteptate: ' + ', '.join(res['redirected']))
        if set(res.get('added', [])) != ADDED:
            raise RuntimeError('exporturile noi din libSystem.B nu sunt exact %s: %s' % (sorted(ADDED), res.get('added')))
        got = {m['library'].split('/Versions/')[1].split('/')[0] for m in res.get('mtlc', [])}
        if got != MTLC:
            raise RuntimeError('MTLCompiler verificate: %s, nu %s' % (sorted(got), sorted(MTLC)))
        res['not_redirected'] = NOT
        data['checks']['6_s3_exports'] = res
        print('6_s3_exports', json.dumps(res)[:1200])
        print('GG_S3_EXPORTS_READBACK=PASS')
        pe_new, pe_ref = json.loads(Path(PE_NEW).read_text()), json.loads(Path(PE_REF).read_text())
        key = lambda L: sorted({(e['symbol'], e['location'], e['kind']) for e in L})
        if len(pe_new) != len(pe_ref) or key(pe_new) != key(pe_ref) or len(pe_ref) != 24:
            extra = sorted(set(key(pe_new)) - set(key(pe_ref)))
            raise RuntimeError('sloturile de interpunere diferă de referința R7R4 (%d față de %d; în plus: %s)' % (len(pe_new), len(pe_ref), extra[:6]))
        if any(NOT in json.dumps(e) for e in pe_new):
            raise RuntimeError('pointer-edits.json conține încă ' + NOT)
        same = []
        for loc in OBS_GOT:
            n, o = bytes(a.read(loc, 8)), bytes(b.read(loc, 8))
            if n != o:
                raise RuntimeError('slotul GOT %#x diferă de referință (%s față de %s)' % (loc, n.hex(), o.hex()))
            same.append(hex(loc))
        slots = dict(edits=len(pe_new), symbols=sorted({e['symbol'] for e in pe_new}), equals_reference=True,
                     observer_got_slots_identical=same)
        data['checks']['7_interpose_slots'] = slots
        print('7_interpose_slots', json.dumps(slots))
        print('GG_S3_SLOTS=PASS')
    except Exception as error:                       # require() din producător sau verificarea de mai sus
        data['checks']['6_s3_exports'] = dict(error=str(error))
        data['verdict'] = 'FAIL'
        data['reason'] = 'GG-S3: ' + str(error)
        print('GG_S3_EXPORTS_READBACK=FAIL', error)
        rc = 1
    finally:
        a.close(); b.close()
Path(REPORT).write_text(json.dumps(data, indent=2) + '\n')
print('GG_S3_READBACK=' + data['verdict'])
sys.exit(rc)

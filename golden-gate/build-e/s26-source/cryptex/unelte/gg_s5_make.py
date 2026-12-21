#!/usr/bin/env python3
"""MBP91 - Cryptex S5, pasul 2: constructorul S4 (gg_s3r2_make.py, neschimbat) + editarile S5 in aceeasi etapa si aceeasi semnare.
gg_s3r2_exports.apply_stage cheama planul si recitirea prin numele din modul; aici planul lui se continua cu gg_s5_edits.plan si recitirea
cu gg_s5_edits.check. Nimic nu se schimba pe disc in uneltele vechi.
Folosire: gg_s5_make.py UNELTE_S3 UUID_GARDA RAPORT_EDITARI.json ISS042 UUID_ADAPTOR R5B_MAKE PRODUCER HOSTTOOLS RAPORT.json -- <make>"""
import json
import runpy
import sys
from pathlib import Path


def leaga(x, e, uuid, report=None):
    plan, check = x.plan, x.plan_check

    def plan_s5(family, adapter_uuid):
        edits, rep = plan(family, adapter_uuid)
        mine, r = e.plan(family, uuid)
        spans = sorted((a[0], a[0] + len(a[2])) for a in edits + mine)
        if any(p[1] > q[0] for p, q in zip(spans, spans[1:])): raise e.Refuz('GG S5: editarile S5 se suprapun cu cele S4')
        if report: Path(report).write_text(json.dumps(dict(r, producator='in aceeasi etapa cu ' + x.VERSION), indent=1) + '\n')
        print('GG S5: %s: %d editari in plus (%d octeti)' % (e.VERSION, len(mine), sum(len(m[2]) for m in mine)), flush=True)
        return edits + mine, dict(rep, gg_s5=r)

    def check_s5(family, rep):
        out = check(family, rep)
        print('GG S5: recitirea editarilor: ' + e.check(family, uuid), flush=True)
        return out
    x.plan, x.plan_check = plan_s5, check_s5


if __name__ == '__main__':
    S3, UUID, REPORT = Path(sys.argv[1]).resolve(), sys.argv[2], sys.argv[3]
    here = Path(__file__).resolve().parent
    sys.path[:0] = [str(here), str(S3), str(Path(sys.argv[4]).resolve()), str(Path(sys.argv[7]).resolve() / 'tools/shared-cache/src')]
    import gg_s3r2_exports
    import gg_s5_edits
    leaga(gg_s3r2_exports, gg_s5_edits, UUID, REPORT)
    sys.argv = [str(S3 / 'gg_s3r2_make.py'), *sys.argv[4:]]
    runpy.run_path(sys.argv[0], run_name='__main__')

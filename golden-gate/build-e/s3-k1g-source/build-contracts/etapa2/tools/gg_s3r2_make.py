#!/usr/bin/env python3
"""GG-S3 make r2 (10.12, etapa 3 r2): ca gg_s3_make.py (S2 + GG-LEGACY-GL-TSD-GUARD r5), cu adaptorul S3 (GG-METAL-COMPILER-GUARD r1 +
GG-METAL-ABI-DIAG-QUIET r1) și etapa exporturilor gg_s3r2_exports.py (S3 r1 neschimbat + MTLCompiler 32023/32024: redirecționarea
_MTLCodeGenServiceBuildRequest spre gardă + exportul nou _gg_mtlc_build_request_orig). Restul, neschimbat față de r1: Același producător R7R4 prin driverul R5B (gg_r5b_make.py
ae1fe9f2, NESCHIMBAT), aceeași scoatere a INTERPUNERII _MTLCopyAllDevicesWithObserver ca R6E/S2 (rămân cele 24 de sloturi de
referință R7R4), același adaptor S2 (17B4A9E9, neschimbat), dar etapa exporturilor e GG-ETAPA2/tools/gg_s3_exports.py: etapa S2
neschimbată (Metal 2 + libsystem_pthread 2) + 2 exporturi noi în libSystem.B (_pthread_key_create/_delete → gg_glpin_pthread_key_*,
trie relocat în coada LINKEDIT), legată după regenerarea conformance-urilor Swift și înainte de finalizare.
Folosire: python3.14 -I -B -u gg_s3r2_make.py ISS042_TOOLS ADAPTOR_UUID R5B_MAKE PRODUCER HOSTTOOLS RAPORT.json -- <argumentele lui make>
"""
from pathlib import Path
import runpy
import sys

ISS042, UUID, R5B_MAKE = sys.argv[1], sys.argv[2], Path(sys.argv[3]).resolve()
PRODUCER = Path(sys.argv[4]).resolve()
sys.path.insert(0, str(PRODUCER / 'tools/shared-cache/src'))
sys.path.insert(0, str(Path(ISS042).resolve()))
sys.path.insert(0, str(Path(__file__).resolve().parent))
import gg_iss042_exports  # noqa: E402  (unelte: image_info, walk, serialize, used_ranges)
import gg_s3r2_exports  # noqa: E402

gg_iss042_exports.OPTIONAL = {}
from dyld_rebuild import run_prepare  # noqa: E402
DROP = '_MTLCopyAllDevicesWithObserver'
_interpositions = run_prepare.interpositions
DROPPED = []


def interpositions_without_observer(*args, **kwargs):
    hooks = _interpositions(*args, **kwargs)
    keep = {k: v for k, v in hooks.items() if v['symbol'] != DROP}
    dropped = [v['interposer'] for v in hooks.values() if v['symbol'] == DROP]
    if len(dropped) != 1 or dropped[0] != '/usr/lib/hao/libGGMetalABI.dylib':
        sys.exit('GG S3: interpunerea %s trebuia găsită exact o dată, în adaptor (găsit %r)' % (DROP, dropped))
    DROPPED.append(dropped[0])
    print('GG S3: interpunerea %s scoasă (%d cârlige → %d: %s)' % (DROP, len(hooks), len(keep),
          ', '.join(sorted(v['symbol'] for v in keep.values()))), flush=True)
    return keep


run_prepare.interpositions = interpositions_without_observer

gg_s3r2_exports.install(UUID)
from dyld_rebuild import swift_conformance  # noqa: E402
if swift_conformance.regenerate.__name__ != 'regenerate_then_exports':
    sys.exit('GG S3: etapa exporturilor nu s-a legat de swift_conformance.regenerate')
print(f'GG S3: etapa {gg_s3r2_exports.VERSION} (Metal 2 + libsystem_pthread 2 + libSystem.B 2 noi + MTLCompiler 32023/32024 → adaptorul {UUID}) legată după conformance; interpunerea WithObserver va fi scoasă la prepare', flush=True)
sys.argv = [str(R5B_MAKE), *sys.argv[4:]]
runpy.run_path(str(R5B_MAKE), run_name='__main__')
if not DROPPED:
    sys.exit('GG S3: interpunerea WithObserver nu a fost întâlnită la prepare')

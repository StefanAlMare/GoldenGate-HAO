#!/usr/bin/env python3
"""GG-S2 make (09.12, etapa 2): R6E + GG-LEGACY-GL-TSD-GUARD r3. Același producător R7R4 prin driverul R5B (gg_r5b_make.py
ae1fe9f2, NESCHIMBAT), aceeași scoatere a INTERPUNERII _MTLCopyAllDevicesWithObserver ca R6E (rămân cele 24 de sloturi de
referință R7R4), dar etapa exporturilor e GG-ETAPA2/tools/gg_s2_exports.py: Metal (_MTLCreateSystemDefaultDevice,
_MTLCopyAllDevices, ca R6E) + libsystem_pthread (_pthread_key_create, _pthread_key_delete către gg_glpin_pthread_key_*),
legată după regenerarea conformance-urilor Swift și înainte de finalizare. Adaptorul = S2 (R6C + gl_tsd_pin.h r3), admis de r5f.
Folosire: python3.14 -I -B -u gg_s2_make.py ISS042_TOOLS ADAPTOR_UUID R5B_MAKE PRODUCER HOSTTOOLS RAPORT.json -- <argumentele lui make>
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
import gg_s2_exports  # noqa: E402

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
        sys.exit('GG S2: interpunerea %s trebuia găsită exact o dată, în adaptor (găsit %r)' % (DROP, dropped))
    DROPPED.append(dropped[0])
    print('GG S2: interpunerea %s scoasă (%d cârlige → %d: %s)' % (DROP, len(hooks), len(keep),
          ', '.join(sorted(v['symbol'] for v in keep.values()))), flush=True)
    return keep


run_prepare.interpositions = interpositions_without_observer

gg_s2_exports.install(UUID)
from dyld_rebuild import swift_conformance  # noqa: E402
if swift_conformance.regenerate.__name__ != 'regenerate_then_exports':
    sys.exit('GG S2: etapa exporturilor nu s-a legat de swift_conformance.regenerate')
print(f'GG S2: etapa {gg_s2_exports.VERSION} (Metal 2 + libsystem_pthread 2 → adaptorul {UUID}) legată după conformance; interpunerea WithObserver va fi scoasă la prepare', flush=True)
sys.argv = [str(R5B_MAKE), *sys.argv[4:]]
runpy.run_path(str(R5B_MAKE), run_name='__main__')
if not DROPPED:
    sys.exit('GG S2: interpunerea WithObserver nu a fost întâlnită la prepare')

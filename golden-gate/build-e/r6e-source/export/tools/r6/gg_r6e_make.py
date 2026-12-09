#!/usr/bin/env python3
"""GG-R6E make (09.12 00:30): R6D + fără INTERPUNEREA _MTLCopyAllDevicesWithObserver. R6D a scos doar redirecționarea din trie-ul
Metal, dar tuplul __interpose al adaptorului (al treilea) devenea în producător 4 sloturi GOT în cache (VideoToolbox e în cache)
→ același _tlv_bootstrap_error. Aici run_prepare.interpositions pierde exact acel cârlig: rămân cele 24 de sloturi de referință
(R7R4: _MTLCopyAllDevices + _MTLCreateSystemDefaultDevice); importul propriu al adaptorului spre WithObserver se leagă normal la Metal.
Adaptorul binar NESCHIMBAT (ea40049d / 41549E3B, admis de r5e). — producătorul R7R4 prin driverul R5B (gg_r5b_make.py ae1fe9f2, NESCHIMBAT) pentru familia x86_64 cu
adaptorul R6C, plus etapa GG-METAL-ABI-NATIVE-EXPORTS (GG-ISS042-R1/tools/gg_iss042_exports.py 1b8a8dc5) legată după
regenerarea conformance-urilor Swift și înainte de finalizare (producer.py o importă la apel: `from .swift_conformance
import regenerate`, deci vede etapa legată aici).
Folosire: python3.14 -I -B -u gg_r6e_make.py ISS042_TOOLS ADAPTOR_UUID R5B_MAKE PRODUCER HOSTTOOLS RAPORT.json -- <argumentele lui make>
"""
from pathlib import Path
import runpy
import sys

ISS042, UUID, R5B_MAKE = sys.argv[1], sys.argv[2], Path(sys.argv[3]).resolve()
PRODUCER = Path(sys.argv[4]).resolve()
sys.path.insert(0, str(PRODUCER / 'tools/shared-cache/src'))
sys.path.insert(0, str(Path(ISS042).resolve()))
import gg_iss042_exports  # noqa: E402

gg_iss042_exports.OPTIONAL = {}   # R6D: doar _MTLCreateSystemDefaultDevice și _MTLCopyAllDevices
from dyld_rebuild import run_prepare  # noqa: E402
DROP = '_MTLCopyAllDevicesWithObserver'
_interpositions = run_prepare.interpositions
DROPPED = []


def interpositions_without_observer(*args, **kwargs):
    hooks = _interpositions(*args, **kwargs)
    keep = {k: v for k, v in hooks.items() if v['symbol'] != DROP}
    dropped = [v['interposer'] for v in hooks.values() if v['symbol'] == DROP]
    if len(dropped) != 1 or dropped[0] != '/usr/lib/hao/libGGMetalABI.dylib':
        sys.exit('GG R6E: interpunerea %s trebuia găsită exact o dată, în adaptor (găsit %r)' % (DROP, dropped))
    DROPPED.append(dropped[0])
    print('GG R6E: interpunerea %s scoasă (%d cârlige → %d: %s)' % (DROP, len(hooks), len(keep),
          ', '.join(sorted(v['symbol'] for v in keep.values()))), flush=True)
    return keep


run_prepare.interpositions = interpositions_without_observer

gg_iss042_exports.install(UUID)
from dyld_rebuild import swift_conformance  # noqa: E402
if swift_conformance.regenerate.__name__ != 'regenerate_then_exports':
    sys.exit('GG R6E: etapa GG-ISS042 nu s-a legat de swift_conformance.regenerate')
print(f'GG R6E: etapa GG-ISS042 FĂRĂ _MTLCopyAllDevicesWithObserver (exporturile Metal → adaptorul {UUID}) legată după conformance; interpunerea WithObserver va fi scoasă la prepare', flush=True)
sys.argv = [str(R5B_MAKE), *sys.argv[4:]]
runpy.run_path(str(R5B_MAKE), run_name='__main__')
if not DROPPED:
    sys.exit('GG R6E: interpunerea WithObserver nu a fost întâlnită la prepare')

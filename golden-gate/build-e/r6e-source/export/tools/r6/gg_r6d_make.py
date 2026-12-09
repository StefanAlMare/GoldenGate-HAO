#!/usr/bin/env python3
"""GG-R6D make (regresie selectivă 08.12 22:40: fără redirecționarea _MTLCopyAllDevicesWithObserver, al cărei înveliș folosește
variabile __thread neinițializate în procesele care ating adaptorul doar prin trie → abort _tlv_bootstrap_error în VideoToolbox) — producătorul R7R4 prin driverul R5B (gg_r5b_make.py ae1fe9f2, NESCHIMBAT) pentru familia x86_64 cu
adaptorul R6C, plus etapa GG-METAL-ABI-NATIVE-EXPORTS (GG-ISS042-R1/tools/gg_iss042_exports.py 1b8a8dc5) legată după
regenerarea conformance-urilor Swift și înainte de finalizare (producer.py o importă la apel: `from .swift_conformance
import regenerate`, deci vede etapa legată aici).
Folosire: python3.14 -I -B -u gg_r6d_make.py ISS042_TOOLS ADAPTOR_UUID R5B_MAKE PRODUCER HOSTTOOLS RAPORT.json -- <argumentele lui make>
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

gg_iss042_exports.install(UUID)
from dyld_rebuild import swift_conformance  # noqa: E402
if swift_conformance.regenerate.__name__ != 'regenerate_then_exports':
    sys.exit('GG R6D: etapa GG-ISS042 nu s-a legat de swift_conformance.regenerate')
print(f'GG R6D: etapa GG-ISS042 FĂRĂ _MTLCopyAllDevicesWithObserver (exporturile Metal → adaptorul {UUID}) legată după conformance', flush=True)
sys.argv = [str(R5B_MAKE), *sys.argv[4:]]
runpy.run_path(str(R5B_MAKE), run_name='__main__')

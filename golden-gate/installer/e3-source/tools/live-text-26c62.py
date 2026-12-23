"""live-text-26c62.py: live_text_inputs for 26C62 (metal/live-text/live-text inputs) from the 26C62 System image,
attached read-only through release/ownimage, and the MBP91 OCLP 3.0.0 + PSP 2.0.10 overlay."""
import subprocess, sys, tempfile
from pathlib import Path
TOP = Path('/path/to/installer/R4.1/hao')
sys.path.insert(0, str(TOP / 'release')); import ownimage
img = TOP / 'store/artifacts/golden-gate-userspace-26C62-20261220-4a7db30fe135/payload/filesystem.dmg'
out = TOP / 'store/artifacts/live-text-inputs-26C62-20261220'
mnt = Path(tempfile.mkdtemp(prefix='live-text-system-'))
with ownimage.held(img, mnt, ('-noverify', '-noautoopen')):
    subprocess.run([sys.executable, '-I', str(TOP / 'metal/live-text/live-text'), 'inputs', '--system', str(mnt),
                    '--oclp-hardware', str(TOP / 'store/artifacts/oclp-hardware-mbp91-psp2.0.10'), '--output', str(out)],
                   cwd=TOP, check=True)
mnt.rmdir()

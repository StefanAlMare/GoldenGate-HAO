#!/bin/bash
# PUBLIC HISTORICAL REFERENCE: embedded binary archive removed.
echo "Source-only historical reference; not runnable." >&2
exit 2
set -euo pipefail
umask 077
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
mode="${1:---audit}"
if [[ $# -gt 1 ]]; then echo "Folosește --audit, --apply, --restore, --self-test sau --sources."; exit 64; fi
case "$mode" in
  --audit|--apply|--restore|--self-test|--sources) ;;
  *) echo "Folosește --audit, --apply, --restore, --self-test sau --sources."; exit 64;;
esac
py=/opt/local/bin/python3.14
[[ -x "$py" ]] || py=/usr/bin/python3
if [[ "$mode" != --self-test && $EUID -eq 0 ]]; then
  echo "Pornește comanda din contul tău. Comanda solicită sudo când verifică discul."
  exit 64
fi
stage=$(/usr/bin/mktemp -d /private/tmp/GG-E-Cache-GPU.XXXXXXXX)
trap '/bin/rm -rf -- "$stage"' EXIT
"$py" -I -B - "$0" "$stage" <<'EXTRACT'
from pathlib import Path
import base64,hashlib,io,sys,tarfile
raw=Path(sys.argv[1]).read_bytes().split(b'\n__GG_ARCHIVE__\n',1)[1]
payload=base64.b64decode(b''.join(raw.splitlines()),validate=True)
if hashlib.sha256(payload).hexdigest() != 'af1bceb6defde8324568e92f776cdcf86be26c1f32683205af578b574f6ec476': raise SystemExit('Arhiva nu corespunde pachetului publicat.')
stage=Path(sys.argv[2])
with tarfile.open(fileobj=io.BytesIO(payload),mode='r:gz') as archive:
    for m in archive:
        path=Path(m.name)
        if path.is_absolute() or '..' in path.parts or not m.isfile() or m.size>1024*1024: raise SystemExit('Membru invalid.')
        dest=stage/path
        dest.parent.mkdir(parents=True,exist_ok=True)
        with dest.open('xb') as f: f.write(archive.extractfile(m).read())
        dest.chmod(m.mode & 0o755)
EXTRACT
if [[ "$mode" == --self-test ]]; then
  "$py" -I -B "$stage/install.py" --self-test
  /usr/bin/codesign --verify --strict "$stage/libGGMetalABIIngress.dylib"
  exit 0
fi
reports="$HOME/Desktop/Golden"
[[ -d "$reports" ]] || { echo "Lipsește directorul de proiect $reports"; exit 1; }
if [[ "$mode" == --sources ]]; then
  out=$(/usr/bin/mktemp -d "$reports/GG-E-CacheGPU-surse.XXXXXXXX")
  /usr/bin/ditto "$stage" "$out"
  echo "Sursele HAO și registrul intervenției: $out"
  exit 0
fi
report=$(/usr/bin/mktemp "$reports/GG-E-CacheGPU-${mode#--}.XXXXXXXX")
echo "Jurnal pe iMac: $report"
echo "Verific discul extern, fișierele originale și metadatele față de starea dinaintea cercetării AIR."
set +e
/usr/bin/sudo "$py" -I -B -u "$stage/install.py" "$mode" 2>&1 | /usr/bin/tee -a "$report"
status=( "${PIPESTATUS[@]}" )
set -e
if [[ ${status[0]} -ne 0 || ${status[1]} -ne 0 ]]; then
  echo "Operația necesită verificare. Lasă SSD-ul la iMac. Jurnal: $report"
  exit 2
fi
if [[ "$mode" == --apply ]]; then
  echo "GG_E_PREGATIT_PENTRU_BOOT_DE_TEST" | /usr/bin/tee -a "$report"
fi
exit 0
__GG_ARCHIVE__
REDACTED_SOURCE_ONLY

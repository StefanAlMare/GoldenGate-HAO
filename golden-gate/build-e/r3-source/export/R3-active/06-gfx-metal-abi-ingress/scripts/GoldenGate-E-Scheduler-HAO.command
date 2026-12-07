#!/bin/bash
# PUBLIC HISTORICAL REFERENCE: embedded binary archive removed.
echo "Source-only historical reference; not runnable." >&2
exit 2
set -euo pipefail
umask 077
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
mode="${1:---audit}"
[[ $# -le 1 && $EUID -ne 0 ]] || { echo "Rulează din contul tău, fără sudo în fața comenzii."; exit 64; }
case "$mode" in --audit|--apply|--restore|--self-test|--sources) ;; *) echo "Folosește --audit, --apply, --restore, --self-test sau --sources."; exit 64;; esac
py=/opt/local/bin/python3.14
[[ -x "$py" ]] || py=/usr/bin/python3
stage_run(){
  "$@" -I -B -u - "$0" "$mode" <<'GGSTAGE'
import base64, gzip, hashlib, io, os, pwd, subprocess, sys, tarfile, tempfile
from pathlib import Path
src,mode=Path(sys.argv[1]),sys.argv[2]
assert (os.geteuid()==0)==(mode in ("--audit","--apply","--restore"))
data=src.read_bytes()
parts=data.split(b"\n__GG_ARCHIVE__\n",1)
if len(parts)!=2 or len(parts[1])>9*1024*1024:raise SystemExit("Pachet nevalid.")
blob=base64.b64decode(b"".join(parts[1].splitlines()),validate=True)
if hashlib.sha256(blob).hexdigest()!="81ddfee128e7a33fbeb3f5d4dd38df5d135c2420ad53f6245c2bd075b8186b11":raise SystemExit("Amprenta pachetului diferă.")
tmp=None
try:
    if mode=="--sources":
        parent=Path(pwd.getpwuid(os.getuid()).pw_dir)/"Desktop/Golden"
        work=Path(tempfile.mkdtemp(prefix="GG-E-Scheduler-surse-",dir=parent))
    else:
        tmp=tempfile.TemporaryDirectory(prefix="GG-E-Scheduler-",dir="/private/tmp")
        work=Path(tmp.name)
    with tarfile.open(fileobj=io.BytesIO(blob),mode="r:gz") as t:
        for member in t:
            path=Path(member.name)
            if path.is_absolute() or ".." in path.parts or not member.isfile() or not 0<=member.size<=1024*1024:
                raise SystemExit("Membru nevalid.")
            out=work/path
            out.parent.mkdir(mode=0o700,parents=True,exist_ok=True)
            with out.open("xb") as f:f.write(t.extractfile(member).read())
            out.chmod(member.mode&0o755)
    if mode=="--sources":
        print(work)
    else:
        subprocess.run([sys.executable,"-I","-B","-u",work/"install.py",mode],check=True,cwd=work)
        if mode=="--self-test":
            subprocess.run([sys.executable,"-I","-B",work/"transaction_fixture.py"],check=True,cwd=work)
            subprocess.run(["/usr/bin/codesign","--verify","--strict",work/"libGGMetalABIIngress.dylib"],check=True)
finally:
    if tmp:tmp.cleanup()
GGSTAGE
}
if [[ "$mode" == --self-test || "$mode" == --sources ]]; then
  stage_run "$py"; exit 0
fi
root="$HOME/Desktop/Golden"
log=$(/usr/bin/mktemp "$root/GG-E-Scheduler-${mode#--}.XXXXXXXX")
echo "Jurnal pe iMac: $log"
stage_run /usr/bin/sudo "$py" 2>&1 | /usr/bin/tee -a "$log"
exit 0
__GG_ARCHIVE__
REDACTED_SOURCE_ONLY

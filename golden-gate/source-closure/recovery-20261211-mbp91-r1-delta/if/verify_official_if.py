#!/usr/bin/env python3
"""Verify official historical release archive and the complete 1899-file IF set without extraction."""
import argparse, hashlib, re, tarfile
from pathlib import Path, PurePosixPath
HERE=Path(__file__).resolve().parent
REPO=HERE.parents[3]
MAN=REPO/'golden-gate/build-e/s3-k1g-source/evidence/registry/if-497f126-units.sha256'
EXPECTED_RELEASE='d5b3f8dddb30cb289810624240411ae6d6a28448ed3597404fb92edfaacfbdc2'
EXPECTED_MANIFEST='13af23c9c55ff797de5492c07a65f51f39568ff5ec432da19414e459fb3187b7'
def sha(b):return hashlib.sha256(b).hexdigest()
def main():
    p=argparse.ArgumentParser(description=__doc__);p.add_argument('archive',type=Path);a=p.parse_args()
    if sha(a.archive.read_bytes())!=EXPECTED_RELEASE:raise SystemExit('Release archive SHA-256 mismatch')
    raw=MAN.read_bytes()
    if sha(raw)!=EXPECTED_MANIFEST:raise SystemExit('Manifest SHA-256 mismatch')
    expected={}
    for l in raw.decode().splitlines():
        h,n=l.split(None,1);n=n.strip().removeprefix('./');q=PurePosixPath(n)
        if q.is_absolute() or '..' in q.parts or n in expected:raise SystemExit('Unsafe/duplicate manifest path')
        expected[n]=h
    if len(expected)!=1899:raise SystemExit('Unexpected manifest count')
    seen={};root=None
    with tarfile.open(a.archive,'r:gz') as t:
        for m in t:
            q=PurePosixPath(m.name)
            if q.is_absolute() or '..' in q.parts:raise SystemExit('Unsafe archive path')
            parts=q.parts; indices=[i for i in range(len(parts)-3) if parts[i:i+4]==('usr','lib','hao','if')]
            if not indices:continue
            i=indices[0];prefix=parts[:i+4];rel='/'.join(parts[i+4:]);
            if root is None:root=prefix
            if prefix!=root:raise SystemExit('Multiple IF roots')
            if m.isdir():continue
            if not rel or not m.isfile() or rel not in expected or rel in seen:raise SystemExit('Unexpected IF member: '+rel)
            with t.extractfile(m) as f:seen[rel]=hashlib.file_digest(f,'sha256').hexdigest()
    if seen!=expected:raise SystemExit('IF manifest mismatch (missing, extra, or changed unit)')
    print('PASS 1899/1899 exact IF unit set; official release digest verified. No extraction or installation.')
if __name__=='__main__':main()

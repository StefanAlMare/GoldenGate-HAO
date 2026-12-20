#!/usr/bin/env python3
"""Replay the metadata-only S22 to S23 filter offline, with no volume access."""
import gzip
import hashlib
from pathlib import Path
import re
import sys

INPUT = "5c103c8a39591773cb4574f97e41c1f09582d11efd4c435aa7a1edec20d833e7"
OUTPUT = "d3153dfa394c3663fa13ed082131ff3179bced30f9e3a4b094950fa64066460b"
IGNORE = re.compile(rb"^\./\.(fseventsd|Spotlight-V100|Trashes|DS_Store|DocumentRevisions-V100)|^\./System/Library/CoreServices/(boot\.efi|[^|]*\.im4m|[^|]*\.efires|PlatformSupport\.plist|bootbase)")
ROWS = (b"./System/Library/PrivateFrameworks/CoreWiFi.framework/Versions/A/CoreWiFi|Regular File|5926288|1797695057|0755|0:0",
        b"./usr/lib/hao/libGGCWFGap.dylib|Regular File|28016|1797695056|0755|0:0")


def transform(raw):
    changed = tuple(row.split(b"|", 1)[0] + b"|" for row in ROWS)
    keep = [line for line in raw.removesuffix(b"\n").split(b"\n")
            if b"|Directory|" not in line and not IGNORE.match(line) and not line.startswith(changed)]
    return b"\n".join(sorted(keep + list(ROWS))) + b"\n"


def main():
    if sys.argv[1:] == ["--test"]:
        sample = b"./z|File|1\n./a|File|2\n./d|Directory|3\n./.Trashes|File|4\n./System/Library/CoreServices/boot.efi|File|5\n"
        sample += b"\n".join(r.split(b"|")[0] + b"|old" for r in ROWS) + b"\n"
        if transform(sample) != b"\n".join([ROWS[0], b"./a|File|2", ROWS[1], b"./z|File|1", b""]):
            raise SystemExit("Synthetic filter failed")
        print("Synthetic filter OK")
        return
    if len(sys.argv) != 3:
        raise SystemExit("usage: list-s23.py PRIVATE_S22[.gz] NEW_S23.gz")
    data = Path(sys.argv[1]).read_bytes()
    if data.startswith(b"\x1f\x8b"):
        data = gzip.decompress(data)
    if hashlib.sha256(data).hexdigest() != INPUT:
        raise SystemExit("Unexpected S22 metadata")
    plain = transform(data)
    if hashlib.sha256(plain).hexdigest() != OUTPUT or plain.count(b"\n") != 335159:
        raise SystemExit("Unexpected S23 metadata")
    with open(sys.argv[2], "xb", opener=private_open) as f:
        with gzip.GzipFile(filename="", fileobj=f, mode="wb", compresslevel=9, mtime=0) as stream:
            stream.write(plain)
    print("S23 uncompressed SHA-256", OUTPUT)


def private_open(name, flags):
    import os
    return os.open(name, flags, 0o600)


if __name__ == "__main__":
    main()

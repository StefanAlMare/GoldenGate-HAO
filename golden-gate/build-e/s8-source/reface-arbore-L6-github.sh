#!/usr/bin/env bash
# Verify and replay the recorded L6 source tree from a prepared upstream cache.
set -euo pipefail

root="$(cd "$(dirname "$0")/../../.." && pwd -P)"
dest="${1:?Use a new output directory outside the checkout}"
if [[ -e "$dest" || -L "$dest" ]]; then
    echo "Output already exists: $dest" >&2
    exit 2
fi
parent="$(cd "$(dirname "$dest")" && pwd -P)"
dest="$parent/$(basename "$dest")"
patch="$root/golden-gate/build-e/s8-source/MBP91/patches/libhao/26-HAO-STACKWORDS-L1-r1.patch"
test "$(shasum -a 256 "$patch" | cut -d' ' -f1)" = 59b5d58fd209b61212a766cc92381066b9d2f4ec1af223db7982921ec26c9f97
work="$(mktemp -d "$parent/.gg-l6.XXXXXXXX")"
trap 'rm -rf "$work"' EXIT
source="$work/arbore/hao-runtime-e0422273"
python3 "$root/golden-gate/build-e/reproduction/replay_runtime.py" L1 "$source"
git -C "$source" apply --check "$patch"
git -C "$source" apply "$patch"
python3 -B - "$root/golden-gate/build-e/reproduction" "$source" <<'PY'
from pathlib import Path
import sys
sys.path.insert(0, sys.argv[1])
from replay_runtime import tree_hash
digest = tree_hash(Path(sys.argv[2]))
assert digest == "9c35a9bb3520c504ac06931129d3ae6e724fabd81de85a1f6f96686155ad5ff3", digest
print("L6 source SHA-256:", digest)
PY
mv "$work/arbore" "$dest"
echo "GG_L6_ARBORE=PASS $dest/hao-runtime-e0422273"

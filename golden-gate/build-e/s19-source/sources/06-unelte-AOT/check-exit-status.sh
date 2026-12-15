#!/bin/bash
set -euo pipefail

here=$(cd "$(dirname "$0")" && pwd)
scratch=$(mktemp -d)
trap 'rm -rf -- "$scratch"' EXIT
export TMPDIR="$scratch"

patch -s -o "$scratch/test-fixed.sh" "$here/test-r3.sh" < "$here/test-r3-exit-status.patch"
classifier="$here/gg-aot-clasificare.pl"
python3 - "$classifier" "$scratch/classifier-negative.pl" <<'PY'
from pathlib import Path
import sys

source = Path(sys.argv[1]).read_bytes()
label = b'print "ORFAN '
if source.count(label) != 1:
    raise SystemExit("Expected one ORFAN output label")
Path(sys.argv[2]).write_bytes(source.replace(label, b'print "ORFAN_CONTROL '))
PY

check() {
    local name=$1 test_script=$2 candidate=$3 expected_status=$4 verdict=$5
    local status=0 output="$scratch/$name.out"
    bash "$test_script" "$candidate" > "$output" 2>&1 || status=$?
    if [[ $status != "$expected_status" ]] || ! grep -Fxq "TEST r3: $verdict" "$output"; then
        cat "$output" >&2
        printf '%s: expected %s / exit %s, got exit %s\n' "$name" "$verdict" "$expected_status" "$status" >&2
        return 1
    fi
    if [[ $verdict == PASS ]]; then
        [[ $(grep -c '^PASS ' "$output") == 5 ]]
    else
        grep -Fxq 'FAIL nume' "$output"
        [[ $(grep -c '^FAIL ' "$output") == 1 ]]
    fi
    printf '%s: %s / exit %s\n' "$name" "$verdict" "$status"
}

check original-normal "$here/test-r3.sh" "$classifier" 0 PASS
check original-negative "$here/test-r3.sh" "$scratch/classifier-negative.pl" 0 FAIL
check fixed-normal "$scratch/test-fixed.sh" "$classifier" 0 PASS
check fixed-negative "$scratch/test-fixed.sh" "$scratch/classifier-negative.pl" 1 FAIL

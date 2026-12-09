#!/bin/bash
# CORE2: one self-contained probe script from a template and a kit directory.
#   gg_c2_probe_make.sh TEMPLATE KIT_DIR KIT_TGZ OUT_SH
# The kit goes in as a base64 tar.gz (@@KIT_B64@@); @@KIT_SHA@@ is the tar.gz's sha256.
set -eu
TPL=$1; K=$(cd "$2" && pwd); TGZ=$3; OUT=$4
tar -czf "$TGZ" -C "$K" .
SHA=$(shasum -a 256 "$TGZ" | cut -d' ' -f1)
python3 -I - "$TPL" "$TGZ" "$OUT" "$SHA" <<'PY'
import sys, base64
tpl, tgz, out, sha = sys.argv[1:5]
s = open(tpl).read()
assert s.count('@@KIT_B64@@') == 1 and s.count('@@KIT_SHA@@') == 1
s = s.replace('@@KIT_SHA@@', sha).replace('@@KIT_B64@@', base64.b64encode(open(tgz, 'rb').read()).decode())
open(out, 'w').write(s)
PY
chmod 755 "$OUT"; bash -n "$OUT"
echo "$OUT: kit_sha256=$SHA script_sha256=$(shasum -a 256 "$OUT" | cut -d' ' -f1) bytes=$(wc -c < "$OUT" | tr -d ' ')"

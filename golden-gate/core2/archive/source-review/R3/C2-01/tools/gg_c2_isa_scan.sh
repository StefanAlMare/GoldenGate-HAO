#!/bin/bash
# GG-C2-ISA-SCAN R1 (CORE2) — read-only. Lists, per x86_64 Mach-O and per function,
# the instructions a Penryn (Core 2, 45 nm: up to SSE4.1, no SSE4.2/POPCNT/AVX/AES/PCLMUL) cannot run.
# Usage: gg_c2_isa_scan.sh FILE_OR_DIR...   (output on stdout, TSV: file  function  mnemonic  count)
# Notes: tzcnt is reported apart: clang emits it as "rep bsf" where a zero input is undefined;
# it then runs as BSF on Penryn with the same result. VEX/EVEX sites must be checked for a CPU guard.
export LC_ALL=C
BAD='^(popcnt[wlq]?|crc32[bwlq]?|pcmpgtq|pcmp[ei]str[im]|lzcnt[wlq]?|movbe[wlq]?|andn[lq]?|pdep[lq]?|pext[lq]?|bzhi[lq]?|sarx[lq]?|shlx[lq]?|shrx[lq]?|rorx[lq]?|blsr[lq]?|blsi[lq]?|blsmsk[lq]?|aes[a-z]+|pclmul[a-z]*|rdrand[wlq]?|rdseed[wlq]?|xgetbv|xsave[a-z0-9]*|xrstor[a-z0-9]*|adcx[lq]?|adox[lq]?|sha[0-9a-z]+|kmov[bwdq]|v[a-z0-9]+|tzcnt[wlq]?)$'
scan_one() {
  local f="$1"
  lipo -archs "$f" 2>/dev/null | grep -qw x86_64 || return 0
  otool -arch x86_64 -tvV "$f" 2>/dev/null | awk -v F="$f" -v RE="$BAD" '
    /^[^ \t].*:$/ { fn=$0; sub(/:$/,"",fn); next }
    { m=$2; if (m ~ /^(lock|rep|repne|rex64|data16)$/) m=$3; if (m ~ RE) c[fn "\t" m]++ }
    END { for (k in c) print F "\t" k "\t" c[k] }'
}
for a in "$@"; do
  if [ -d "$a" ]; then
    find "$a" -type f \( -perm -u+x -o -name '*.dylib' -o -name '*.o' -o -name '*.a' -o -name '*.so' \) -print0 |
      while IFS= read -r -d '' f; do file -b "$f" | grep -q 'Mach-O\|ar archive' && scan_one "$f"; done
  else scan_one "$a"; fi
done | sort

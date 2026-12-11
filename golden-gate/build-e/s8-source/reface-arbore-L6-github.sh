set -euo pipefail
export LC_ALL=C
[ $# -eq 1 ] || { echo "Utilizare: $0 <destinatie-noua>"; exit 2; }
DEST=$1
[ -e "$DEST" ] && { echo "STOP: $DEST există deja; aleg doar o destinație nouă (nu suprascriu nimic)"; exit 2; }
P=$(pwd)
S="$P/golden-gate/build-e/r3-source/export/R3-active/00-hao-core"
[ -d "$S/series" ] || { echo "Run from Git checkout root"; exit 2; }
[ ! -L "$DEST" ] || exit 2
if command -v gpatch >/dev/null 2>&1; then PATCH=gpatch; else PATCH=patch; fi
"$PATCH" --version | grep -q 'GNU patch' || { echo "GNU patch required (macOS: install gpatch)"; exit 2; }
sort -z </dev/null >/dev/null || { echo "sort -z required"; exit 2; }
if command -v sha256sum >/dev/null 2>&1; then SH(){ sha256sum "$@"; }; else SH(){ shasum -a 256 "$@"; }; fi
h(){ SH "$1" | cut -c1-64; }
pin(){ local f=$1 want=$2; [ -f "$f" ] || { echo "STOP: lipsește ${f#$P/}"; exit 1; }
       [ "$(h "$f")" = "$want" ] || { echo "STOP: ${f#$P/} are sha256 $(h "$f"), aștept $want"; exit 1; }; }
dig(){ find . -type f ! -path './build/*' -print0 | sort -z | xargs -0 "${SHC[@]}" | "${SHC[@]}" | cut -c1-64; }
if command -v sha256sum >/dev/null 2>&1; then SHC=(sha256sum); else SHC=(shasum -a 256); fi
chk(){ local d; d=$(dig); [ "$d" = "$2" ] && echo "OK   $1 = ${2:0:8} (digest complet verificat)" || { echo "FAIL $1: $d ≠ $2"; exit 1; }; }
ap(){ "$PATCH" -p1 --fuzz=0 --no-backup-if-mismatch --batch --forward -s < "$1"; }

mkdir "$DEST"; DEST=$(cd "$DEST" && pwd)
mkdir "$DEST/arbore"
cat "$P/golden-gate/build-e/r3-source/export/R3-active/00-hao-core/upstream/hao-runtime-e0422273.tar.gz.parts/part-000" "$P/golden-gate/build-e/r3-source/export/R3-active/00-hao-core/upstream/hao-runtime-e0422273.tar.gz.parts/part-001" "$P/golden-gate/build-e/r3-source/export/R3-active/00-hao-core/upstream/hao-runtime-e0422273.tar.gz.parts/part-002" "$P/golden-gate/build-e/r3-source/export/R3-active/00-hao-core/upstream/hao-runtime-e0422273.tar.gz.parts/part-003" "$P/golden-gate/build-e/r3-source/export/R3-active/00-hao-core/upstream/hao-runtime-e0422273.tar.gz.parts/part-004" "$P/golden-gate/build-e/r3-source/export/R3-active/00-hao-core/upstream/hao-runtime-e0422273.tar.gz.parts/part-005" "$P/golden-gate/build-e/r3-source/export/R3-active/00-hao-core/upstream/hao-runtime-e0422273.tar.gz.parts/part-006" "$P/golden-gate/build-e/r3-source/export/R3-active/00-hao-core/upstream/hao-runtime-e0422273.tar.gz.parts/part-007" "$P/golden-gate/build-e/r3-source/export/R3-active/00-hao-core/upstream/hao-runtime-e0422273.tar.gz.parts/part-008" "$P/golden-gate/build-e/r3-source/export/R3-active/00-hao-core/upstream/hao-runtime-e0422273.tar.gz.parts/part-009" > "$DEST/upstream.tar.gz"
pin "$DEST/upstream.tar.gz"           be131f4c53cc6230a53c22d1419fceae5d9004ed7e1096524b2c3c610a3c3683
pin "$S/series/01-XCRUN-MAIN+DYLD-IMAGE-VERSIONS.diff"   22212cb29089b197df299d2a5d0bf7707e2ac191bde3a20da2411b733903c446
pin "$S/series/02-MODA-R1R2-ROUTED-DYLD.patch"           64bd83ffc58ba75043036d8bc31bf95f0c0837911bca52178fb05a761c03cf3d
pin "$S/series/03-AGGSPI-ORDER-r1.patch"                 64ec82fb093fca1ed47130d040b7b5e31f75b22f4d70d002ee52718e7d544376
pin "$S/series/04-UNRESOLVED-DATA-r1.patch"              60bfdd2301fbf0556754911f96ec174188ecc1c76de4214b0b77258d96f0c00a
pin "$S/series/05-SPAWN-ARMPREF-r1.patch"                4d7b10f836aa1e2e8a2fff72fc4a83927c706b2a81b06f2e6f1ae7eb6ab6633e
PATCHES=(
 "$P/golden-gate/build-e/r6e-source/export/libhao/instalat/06-GENRES-BARE-r1.patch 62e038eb05bc1229f10f4205071ebf5f89a55a491aeda3b5b48725474414dee0"
 "$P/golden-gate/build-e/r6e-source/export/libhao/candidati/07-STUB-BINDER-QUIET-r1.patch 44704b34272aee4da8c7c71edd16b4be39fe3eb820cb98317e705797e41835a0"
 "$P/golden-gate/build-e/r6e-source/export/libhao/ramura-usdz/08-CXXSTR-VEC-r1.patch 14ca3a53b1112f0c02c3a56196751403f49ffea4904dde243115af0994738a4d"
 "$P/golden-gate/build-e/r6e-source/export/libhao/ramura-usdz/09-CXX-TYPEINFO-r1.patch d5cf2fddaa60c1704f40c26226b368a5b5a97ac8f074c7f6cda212276126ee59"
 "$P/golden-gate/build-e/r6e-source/export/libhao/ramura-usdz/10-USD-GUEST-r4.patch 1e4488cd78ba7d9bed5ec34192e86af9cfb133f7711b115239c5a70ef414ab9c"
 "$P/golden-gate/build-e/r6e-source/export/libhao/ramura-usdz/11-SWIFT-LAYOUT-STATE-r1.patch 56a6c23677ed7d6d1ca8b9c98230cb58eaca0a84173b7766a731e2d5c9345127"
 "$P/golden-gate/build-e/r6e-source/export/libhao/ramura-usdz/12-OBJC-DATA-MASK-r1.patch cedcc8363844c7326332204f53372123641854a107d554e7a5fb5e36fd0c14ea"
 "$P/golden-gate/build-e/r6e-source/export/libhao/ramura-usdz/13-DYLD-IMAGE-NOTIFY-r1.patch 4a4519664afc6b4b243d9a1ed6e523339897644095a98e379876c9c65d37bfec"
 "$P/golden-gate/build-e/r6e-source/export/libhao/ramura-usdz/14-OBJC-BATCH-PREPARE-r1.patch 063f1b6f20ec5b304d81f7585d7f8ce39ee1b316b56150b871185fa49b647298"
 "$P/golden-gate/build-e/s3-k1g-source/patches/etapa2/libhao/15-DSC-TLV-TEMPLATE-r2.patch f24f92db71b40126d5d0dd3ee0e19549ff7c34482d0200b73c8ae7aed57b1872"
 "$P/golden-gate/build-e/s3-k1g-source/patches/etapa2/libhao/16-GUEST-DLOPEN-PLACEMENT-r2.patch 1d8d7acc842ac6d584959f32baf988e4e0f8a878bc3a568ef8275f61de572beb"
 "$P/golden-gate/build-e/r6e-source/export/libhao/ramura-airdrop/08-ERRBOX-XI-r1.patch 597a63fb50b62756c6b7998a0d0fb23421ddba0a6977e76e647d5e82db1aecac"
 "$P/golden-gate/build-e/s3-k1g-source/patches/etapa2/libhao/18-GUEST-DLSYM-DEPENDENTS-r1.patch e491740ac96d3816443ef2e895fa34c560d6cf4ecce4f11ba8f011608809effa"
 "$P/golden-gate/build-e/s3-k1g-source/patches/etapa2/libhao/19-DSC-A64-PAC-DECODE-r1.patch 62c550ec62592b8ac78fe2bb9fb8c4cd80441d7027331fdf89ff9330bc870e92"
 "$P/golden-gate/build-e/s3-k1g-source/patches/etapa2/libhao/20-OBJC-SEL-BOUNDARY-r1.patch 01768c084bcd471c2fec65f577b747573d462201a5ab3f1e8c1bee46c33b1509"
 "$P/golden-gate/build-e/s3-k1g-source/patches/etapa2/libhao/21-OBJC-IMP-EMPTY-TYPES-r1.patch f8466977746cdd698ae459d64624c68bd474f47d8ae8d28e8cda783133d76a26"
 "$P/golden-gate/build-e/s8-source/MBP91/patches/libhao/26-HAO-STACKWORDS-L1-r1.patch 59b5d58fd209b61212a766cc92381066b9d2f4ec1af223db7982921ec26c9f97")
for e in "${PATCHES[@]}"; do pin "${e% *}" "${e##* }"; done
echo "intrări: 23 fișiere verificate cu sha256 complet"
tar -xzf "$DEST/upstream.tar.gz" -C "$DEST/arbore"; cd "$DEST/arbore/hao-runtime-e0422273"
chk "upstream e0422273 (base)" 4cf65e7619c891dfa7e546cfe5e6b8dc9b36401c0f4c2b9b2c415223d7750b53
for p in 01-XCRUN-MAIN+DYLD-IMAGE-VERSIONS.diff 02-MODA-R1R2-ROUTED-DYLD.patch 03-AGGSPI-ORDER-r1.patch; do ap "$S/series/$p"; done
chk "R3 core (01-03)" d8036ee6be3dd5a95d0cbd8b7ef322ae32fdd46de780cb68a6da9b95dd5c6e70
for p in 04-UNRESOLVED-DATA-r1.patch 05-SPAWN-ARMPREF-r1.patch; do ap "$S/series/$p"; done
chk "R3 full (01-05)" c8fca352a21aae9354fcf1e467a64e8424784d891e626fc353e5ce88752c4a6f
for i in 0 1 2 3 4 5 6 7 8 9 10 11; do e=${PATCHES[$i]}; ap "${e% *}"; done
chk "06..16 + 17 ERRBOX" 6db41e1f923271cda663f1f3734eb77c32c2dcdeab9e1bea4d3f4dbbe53b736a
e=${PATCHES[12]}; ap "${e% *}"; chk "+ 18" e333f4dacf9297665c0594e5e712823d141d19b5a46ccff9fd6b45c8a8b298d7
for i in 13 14 15; do e=${PATCHES[$i]}; ap "${e% *}"; done
chk "L1 (R3 + 06..21)" c3c1143584e4b32e069b23b253ad59e0787673cb5e4eec64a16ba6a0c8970bba
e=${PATCHES[16]}; ap "${e% *}"
chk "L6 (L1 + 26 STACKWORDS-L1)" 9c35a9bb3520c504ac06931129d3ae6e724fabd81de85a1f6f96686155ad5ff3
[ -z "$(find . \( -name '*.rej' -o -name '*.orig' \) -print -quit)" ] || { echo "FAIL: au rămas .rej/.orig"; exit 1; }
echo "GG_L6_ARBORE=PASS $DEST/arbore/hao-runtime-e0422273"

#!/bin/bash
# GG-XCRUN-PAYLOAD-R1 — ruleaza pe iMac; se executa pe MacBook. NU scrie in sistem: scrie doar in ~/Developer/GoldenGate-XCRUN-R1 (Data).
# Construieste un payload HAO minimal (formatul hao-install.py) pentru E:
#   root/usr/lib/hao/{libhao.dylib, trusted-cdhashes, stub-identities}  (listele = cele instalate + randurile noi)
#   embed/  stub-uri de sistem (hao-stub legat de /usr/lib/hao) pentru cele 3 programe-shim (xcrun, ar-grup, actool-grup; hard-link-urile impart inode-ul)
# apoi face un DRY-RUN al instalatorului (embed_programs write=False + comparatie fisiere root/) pe sistemul viu, fara nicio scriere.
set -u
MB=OWNER@<IP-LAN>; R="$HOME/Desktop/GG-Rapoarte-Toolchain"; mkdir -p "$R"
LOG="$R/Payload-R1-$(date +%Y%m%d-%H%M%S).txt"; exec > >(tee -a "$LOG") 2>&1
CM="/tmp/ggpl-$$"; SSH="ssh -o ControlMaster=auto -o ControlPath=$CM -o ControlPersist=600 -o ConnectTimeout=10"
echo "-- parola MacBook (o data)"
$SSH -T $MB 'bash -s' <<'REMOTE'
set -u
D="$HOME/Developer/GoldenGate-XCRUN-R1"; SRC="$D/source"; B="$SRC/build"; BS="$SRC/build-sys"; TL="$SRC/tools"
CLT=/Library/Developer/CommandLineTools; PY=/opt/local/bin/python3.14; INST=/usr/lib/hao
CACHE=/System/Volumes/Preboot/Cryptexes/OS/System/Library/dyld; P="$D/payload"; W="$D/payload-work"
die(){ echo "STOP: $*"; exit 1; }
[ -x "$PY" ] || die "python MacPorts lipsa"; [ -f "$B/libhao.dylib" ] || die "lipseste libhao candidat"
[ -f "$D/shimtest/shims.txt" ] && [ -x "$D/shimtest/tc/clang" ] && [ -x "$D/bin/ar" ] && [ -x "$D/toolchain/clang" ] || die "lipsesc fisiere de la testele anterioare (ruleaza Shim-Test R1)"
H0=$(shasum -a 256 $INST/libhao.dylib | cut -c1-64); echo "HAO instalat inainte: $H0"
echo "== 1. build-sys: acelasi libhao, hao-stub/hao legate de /usr/lib/hao (nu de directorul de build)"
cd "$SRC" || die "cd"; rm -rf "$BS" "$D/payload" "$W"; cp -Rp "$B" "$BS" || die "copie build"; rm -f "$BS/hao-stub" "$BS/hao"
export PATH="$D/bin:$PATH"
$CLT/usr/bin/make -j2 CC="$D/toolchain/clang" B=build-sys HAO_LIBDIR=/usr/lib/hao build-sys/hao-stub build-sys/hao > "$D/make-sys.log" 2>&1; rc=$?
echo "make rc=$rc"; [ $rc -eq 0 ] || { tail -8 "$D/make-sys.log" | cut -c1-250; die "build-sys"; }
echo "libhao build vs build-sys: $(shasum -a 256 $B/libhao.dylib | cut -c1-16) / $(shasum -a 256 $BS/libhao.dylib | cut -c1-16)"
echo "rpath hao-stub: $($CLT/usr/bin/otool -l $BS/hao-stub | /usr/bin/grep -A2 LC_RPATH | /usr/bin/grep path | tr -s ' ' | tr '\n' ' ')"
echo; echo "== 2. embed de sistem pentru cate un reprezentant per inode (hard-link-urile impart fisierul)"
mkdir -p "$P/embed" "$P/root/usr/lib/hao" "$W"
awk '{c[$1]++; if(!($1 in r)) r[$1]=$2} END{for(i in r) print r[i]}' "$D/shimtest/shims.txt" | sort > "$W/programs.txt"; cat "$W/programs.txt"
export PATH="$D/shimtest/tc:$PATH"
(cd "$SRC" && $PY tools/hao-embed --stub "$BS/hao-stub" --stubs "$P/embed" --root / --x86-cache "$CACHE" \
   --allow-dropped-constraints releases/dropped-constraints.txt --translate --require-embedded --list "$W/programs.txt" > "$P/embed/embed.log" 2> "$W/embed.err"); rc=$?
echo "hao-embed rc=$rc"; cut -f1 "$P/embed/embed.log" | sort | uniq -c; [ $rc -eq 0 ] || { tail -6 "$W/embed.err" | cut -c1-250; head -5 "$P/embed/embed.log" | cut -c1-250; die "hao-embed"; }
ls "$P/embed" "$P/embed/stubs" | head -12
echo; echo "== 3. liste: cele instalate + randurile noi (hao sorteaza la incarcare)"
(cd "$SRC" && $PY tools/hao-trust-list / "$W/programs.txt" > "$W/new-trusted.txt" 2> "$W/trust.err"); echo "trust-list: $(wc -l < $W/new-trusted.txt) randuri noi; stderr: $(head -c 300 $W/trust.err)"
cat $INST/trusted-cdhashes "$W/new-trusted.txt" | awk '!s[$0]++' > "$P/root/usr/lib/hao/trusted-cdhashes"
(cd "$SRC" && $PY tools/hao-trust-list --stubs "$P/embed" "$P/root/usr/lib/hao/trusted-cdhashes" / > "$W/new-stubids.txt" 2> "$W/stubids.err"); echo "stub-identities: $(wc -l < $W/new-stubids.txt) randuri noi; stderr: $(head -c 300 $W/stubids.err)"
cat $INST/stub-identities "$W/new-stubids.txt" | awk '!s[$0]++' > "$P/root/usr/lib/hao/stub-identities"
echo "trusted: $(wc -l < $INST/trusted-cdhashes) -> $(wc -l < $P/root/usr/lib/hao/trusted-cdhashes);  stub-identities: $(wc -l < $INST/stub-identities) -> $(wc -l < $P/root/usr/lib/hao/stub-identities)"
[ -s "$W/new-stubids.txt" ] || die "niciun rand nou in stub-identities (cdhash-ul slice-ului arm lipseste din lista de incredere?)"
cat "$W/new-stubids.txt" | cut -c1-200
echo; echo "== 4. fisierele payload-ului si manifestul"
cp "$BS/libhao.dylib" "$P/root/usr/lib/hao/libhao.dylib"; chmod 755 "$P/root/usr/lib/hao/libhao.dylib"; chmod 644 "$P/root/usr/lib/hao/trusted-cdhashes" "$P/root/usr/lib/hao/stub-identities"
cp "$TL/hao-install.py" "$TL/hao_fat.py" "$TL/hao_codesig.py" "$P/"
$PY -I "$P/hao-install.py" --installed / > "$W/installed.json" 2>"$W/installed.err"; head -c 600 "$W/installed.json"; echo
$PY -I - "$P" "$W/installed.json" "$SRC" <<'PYEOF'
import hashlib, json, os, sys
p, inst, src = sys.argv[1:]
i = json.load(open(inst))
head = open(os.path.join(src, ".git", "HEAD")).read().strip()
def sha(f): return hashlib.sha256(open(f, "rb").read()).hexdigest()
files = {}
for b, _, ns in os.walk(p):
    for n in ns:
        f = os.path.join(b, n); r = os.path.relpath(f, p)
        if r != "payload-manifest.json": files[r] = sha(f)
pay = (i.get("payload") or {})
m = {"version": "%s-gg-xcrun-r1" % i.get("os_build"), "commit": "%s+gg-xcrun-r1-patches" % head, "clean": False,
     "os_build": i.get("os_build"), "cache_uuid": i.get("cache_uuid") or pay.get("cache_uuid"),
     "layout_version": pay.get("layout_version", 1), "units_version": None, "units_sha256": None, "aot": None, "files": files}
json.dump(m, open(os.path.join(p, "payload-manifest.json"), "w"), indent=1, sort_keys=True)
print("manifest: %d fisiere; os_build=%s cache_uuid=%s layout=%s" % (len(files), m["os_build"], m["cache_uuid"], m["layout_version"]))
PYEOF
echo; echo "== 5. DRY-RUN al instalatorului pe sistemul viu (fara scriere): fisiere root/ care s-ar schimba + embed write=False"
$PY -I - "$P" <<'PYEOF'
import importlib.util, hashlib, os, sys
p = sys.argv[1]
spec = importlib.util.spec_from_file_location("hi", os.path.join(p, "hao-install.py")); hi = importlib.util.module_from_spec(spec); spec.loader.exec_module(hi)
system = os.path.realpath("/")
adm = hi.payload_inventory(p); st = hi.Staging()
try:
    manifest, replace, rec = hi.load_payload(system, p, adm, st)
    print("payload admis: %d fisiere; embed: %d intrari, required=%s" % (len(adm), len(manifest["files"]), manifest.get("required")))
    for r in sorted(x for x in adm if x.startswith("root/")):
        t = os.path.join(system, r[len("root/"):]); old = hashlib.sha256(open(t, "rb").read()).hexdigest() if os.path.exists(t) else None
        print("  root %-48s %s" % (r[5:], "NOU" if old is None else ("schimbat" if old != adm[r][0] else "identic")))
    errors, targets = [], []
    emb = hi.embed_programs(system, manifest, st, targets, errors, write=False)
    print("embed (dry-run):", {k: len(v) for k, v in emb.items() if hasattr(v, "__len__")})
    for k in ("done", "already", "native", "missing", "restubbed", "kept_stubs"):
        if emb.get(k): print("  %s: %s" % (k, emb[k][:5]))
    print("erori instalator:", errors[:10] if errors else "niciuna")
    hi.close_all(targets)
finally:
    st.close()
PYEOF
H1=$(shasum -a 256 $INST/libhao.dylib | cut -c1-64); [ "$H0" = "$H1" ] && echo "HAO instalat: neschimbat" || echo "ATENTIE: HAO instalat schimbat!"
echo "payload: $P  ($(du -sh $P | cut -f1))"; echo "GG_XCRUN_PAYLOAD_R1_TERMINAT"
REMOTE
echo "rc=$?  jurnal: $LOG"; $SSH -O exit $MB 2>/dev/null

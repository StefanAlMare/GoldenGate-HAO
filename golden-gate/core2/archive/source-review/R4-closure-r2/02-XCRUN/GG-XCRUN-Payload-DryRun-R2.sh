#!/bin/bash
# GG-XCRUN-PAYLOAD-DRYRUN-R2 — ruleaza pe iMac; se executa pe MacBook. NU scrie in sistem. Repeta doar DRY-RUN-ul din Payload R1
# (R1 a construit payload-ul corect; dry-run-ul a cazut pentru ca importul mi-a lasat un __pycache__ in payload — sters acum, import cu bytecode oprit).
set -u
MB=OWNER@<IP-LAN>; R="$HOME/Desktop/GG-Rapoarte-Toolchain"; mkdir -p "$R"
LOG="$R/Payload-DryRun-R2-$(date +%Y%m%d-%H%M%S).txt"; exec > >(tee -a "$LOG") 2>&1
CM="/tmp/ggdr-$$"; SSH="ssh -o ControlMaster=auto -o ControlPath=$CM -o ControlPersist=600 -o ConnectTimeout=10"
echo "-- parola MacBook (o data)"
$SSH -T $MB 'bash -s' <<'REMOTE'
set -u
D="$HOME/Developer/GoldenGate-XCRUN-R1"; P="$D/payload"; PY=/opt/local/bin/python3.14; INST=/usr/lib/hao
[ -f "$P/payload-manifest.json" ] || { echo "STOP: lipseste payload (ruleaza Payload R1)"; exit 1; }
H0=$(shasum -a 256 $INST/libhao.dylib | cut -c1-64); echo "HAO instalat inainte: $H0"
rm -rf "$P/__pycache__"; find "$P" -name '*.pyc' -delete
echo "fisiere payload:"; (cd "$P" && find . -type f | sort | sed 's|^\./||')
$PY -B -I - "$P" <<'PYEOF'
import sys
sys.dont_write_bytecode = True
import importlib.util, hashlib, os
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
    for k in ("done", "already", "native", "missing", "restubbed", "kept_stubs", "bound"):
        if emb.get(k): print("  %s: %s" % (k, emb[k][:5]))
    print("erori instalator:", errors[:10] if errors else "niciuna")
    hi.close_all(targets)
finally:
    st.close()
PYEOF
echo "rc=$?"
echo "-- hard-link: inode/nlink ale celor 3 programe si numarul de nume"
for f in /usr/bin/ar /usr/bin/actool /usr/bin/xcrun; do stat -f '%N inode=%i nlink=%l' $f; done
H1=$(shasum -a 256 $INST/libhao.dylib | cut -c1-64); [ "$H0" = "$H1" ] && echo "HAO instalat: neschimbat" || echo "ATENTIE: HAO instalat schimbat!"
echo "GG_XCRUN_DRYRUN_TERMINAT"
REMOTE
echo "rc=$?  jurnal: $LOG"; $SSH -O exit $MB 2>/dev/null

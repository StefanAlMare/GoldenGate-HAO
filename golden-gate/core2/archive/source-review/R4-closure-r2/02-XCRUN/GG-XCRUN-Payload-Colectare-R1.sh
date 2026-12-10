#!/bin/bash
# GG-XCRUN-PAYLOAD-COLECTARE-R1 — rulează pe iMac (MacBook-ul încă pornit). Copiază payload-ul xcrun/HAO de pe MacBook pe iMac,
# în ~/Desktop/Golden/GG-XCRUN-Payload, și îl verifică hash cu hash față de payload-manifest.json. NU scrie nimic pe discul Golden și nu schimbă nimic pe MacBook.
set -u
MB=OWNER@<IP-LAN>; R="$HOME/Desktop/GG-Rapoarte-Toolchain"; mkdir -p "$R"
LOG="$R/Payload-Colectare-R1-$(date +%Y%m%d-%H%M%S).txt"; exec > >(tee -a "$LOG") 2>&1
DEST="$HOME/Desktop/Golden/GG-XCRUN-Payload"; mkdir -p "$HOME/Desktop/Golden"
CM="/tmp/ggco-$$"; SSH="ssh -o ControlMaster=auto -o ControlPath=$CM -o ControlPersist=600 -o ConnectTimeout=10"
if [ -e "$DEST" ]; then mv "$DEST" "$DEST.vechi-$(date +%H%M%S)" && echo "payload anterior mutat lângă: $DEST.vechi-*"; fi
mkdir -p "$DEST" || { echo "STOP: nu pot crea $DEST"; exit 1; }
echo "-- parola MacBook (o dată): verificare sursă"
$SSH -T $MB 'P="$HOME/Developer/GoldenGate-XCRUN-R1/payload"; [ -f "$P/payload-manifest.json" ] || { echo LIPSA; exit 1; }; rm -rf "$P/__pycache__"; find "$P" -name "*.pyc" -delete; (cd "$P" && find . -type f | wc -l); shasum -a 256 "$P/payload-manifest.json" | cut -c1-64; shasum -a 256 "$P/root/usr/lib/hao/libhao.dylib" | cut -c1-64' > "$DEST.src" 2>&1 || { cat "$DEST.src"; echo "STOP: payload lipsă pe MacBook (rulează Payload R1)."; rm -rf "$DEST" "$DEST.src"; exit 1; }
NF=$(sed -n 1p "$DEST.src" | tr -d ' '); MSHA=$(sed -n 2p "$DEST.src"); LSHA=$(sed -n 3p "$DEST.src"); rm -f "$DEST.src"
echo "MacBook: $NF fișiere; manifest ${MSHA:0:12}; libhao ${LSHA:0:12}"
$SSH -T $MB 'cd "$HOME/Developer/GoldenGate-XCRUN-R1/payload" && tar -cf - .' | tar -xf - -C "$DEST" || { echo "STOP: copierea a eșuat"; exit 1; }
find "$DEST" -name '__pycache__' -prune -exec rm -rf {} \; 2>/dev/null; find "$DEST" -name '.DS_Store' -delete
NI=$(cd "$DEST" && find . -type f | wc -l | tr -d ' ')
echo "iMac: $NI fișiere în $DEST"
M2=$(shasum -a 256 "$DEST/payload-manifest.json" | cut -c1-64); L2=$(shasum -a 256 "$DEST/root/usr/lib/hao/libhao.dylib" | cut -c1-64)
[ "$NI" = "$NF" ] && [ "$M2" = "$MSHA" ] && [ "$L2" = "$LSHA" ] && echo "număr fișiere, manifest și libhao: identice cu sursa ✓" || { echo "STOP: copia diferă de sursă (fișiere $NI/$NF, manifest ${M2:0:12}/${MSHA:0:12}, libhao ${L2:0:12}/${LSHA:0:12})"; exit 1; }
PYV=""; for c in /opt/local/bin/python3.14 /opt/local/bin/python3 /usr/bin/python3; do [ -x "$c" ] && { PYV=$c; break; }; done
"$PYV" -B -I - "$DEST" <<'PY'
import hashlib, json, os, sys
p = sys.argv[1]; m = json.load(open(p + "/payload-manifest.json")); bad = 0
for r, d in sorted(m["files"].items()):
    f = os.path.join(p, r)
    ok = os.path.isfile(f) and hashlib.sha256(open(f, "rb").read()).hexdigest() == d
    print("  %-52s %s" % (r, "ok" if ok else "DIFERIT/LIPSĂ")); bad |= (not ok)
have = {os.path.relpath(os.path.join(b, n), p) for b, _, ns in os.walk(p) for n in ns} - {"payload-manifest.json"}
extra = have - set(m["files"])
if extra: print("NELISTATE:", sorted(extra)); bad = 1
print("os_build=%s commit=%s" % (m.get("os_build"), m.get("commit")))
sys.exit(1 if bad else 0)
PY
rc=$?
$SSH -O exit $MB 2>/dev/null
[ $rc = 0 ] && echo "GG_XC_COLECTARE=PASS — payload verificat pe iMac. Poți opri MacBook-ul." || echo "GG_XC_COLECTARE=FAIL (rc=$rc) — NU opri MacBook-ul; trimite raportul."
echo "jurnal: $LOG"; exit $rc

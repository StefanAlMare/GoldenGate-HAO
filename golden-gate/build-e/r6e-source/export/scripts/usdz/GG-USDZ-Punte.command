#!/bin/bash
# GG-USDZ-Punte r7 (09.12, GG-ISS-032, Alex 16:00: „nu amânăm, să investigheze în continuare”) — PROBĂ PRIVATĂ, NIMIC INSTALAT.
# /usr/lib/hao, /usr/libexec/hao, Cryptex, macOS, OCLP, PSP, EFI neatinse. MacBook prin SSH, fără sudo, o singură parolă.
# Pe MacBook se lucrează doar în ~/Developer/GG-USDZP (șters la final; datele rămân pe iMac). Durată ~8–12 min.
#   0  MĂRIME REALĂ, doar citire, ÎNAINTE de compilare (gg_usd_world.py r2): regula 10 r4 pe cache-ul arm64e real și pe
#      cache-ul nativ x86_64 real (citit din memoria procesului python, ca libhao), lumea USD pe toate aplicațiile, apoi
#      simularea încărcărilor lui Preview cu regula veche (r3) și cu cea nouă (r4). r3 trebuie să prezică dublurile
#      văzute în r4/r5 (SceneKit, ModelIO, libusd_ms) și cine le aduce; r4 trebuie să prezică 0 dubluri și să nu mute pe
#      cod oaspete niciun cadru de bază (AppKit, Foundation, SwiftUI, PDFKit …). Altfel proba se OPREȘTE aici, fără compilare.
#   1  libhao S2f = S2e (R3 full + 06 + 07 + 08 + 09 + 10 r4 + 11) + 12 OBJC-DATA-MASK + 13 DYLD-IMAGE-NOTIFY
#      + 14 OBJC-BATCH-PREPARE, + T-GUEST-STIVA (doar probă: lanțul de cadre oaspete în raportul de cădere), cu hao-r privat
#   2  Preview cu cubul USDZ, 120 s: fereastră? cădere? copii duble (clase ObjC duble + paza 10 r4 la încărcarea nativă
#      a unui membru, cu cine o aduce), ce imagini trec pe cod oaspete; la cădere, cadrele oaspete numite (gg_dsc_sym.py)
# r6 (15:55): SIGSEGV după 37 s în prepare_class (libhao+0x52fb0): cuvântul data al unei clase deja realizate (bitul 63)
#   citit cu „& ~7” (→ 12), clasă realizată înaintea pregătirii la dependențe circulare QuickLookUI ↔ VisionKitCore (→ 14).
# r5: „(TfDiagnosticType)… [libArch]”: constructorii OpenUSD (pxrctor) nu rulau, funcția lor înregistrată la dyld nu
#   primea imaginile oaspete (→ 13).
# r5 (15:12): 11 a reparat SIGILL; Preview cade la 21 s (vsnprintf cu format NULL în libusd_ms oaspete) și ține două
# copii ale SceneKit, ModelIO și libusd_ms (336 de clase ObjC duble; contorul r4/r5 bazat pe sample nu le-a văzut).
# Linia de verdict: GG_USDZ_PUNTE=FEREASTRA|VIU-FARA-FEREASTRA|CADE|OPRIT ... ; ultima: GG_USDZ_PUNTE_END.
# Rezultatele: GG-ETAPA2/usdz/punte-<ora>/ (raport.txt + keep/); libhao S2fT în GG-ETAPA2/build/ (doar artefact de probă).
set -u
G="$HOME/Desktop/Golden"; D="$G/GG-ETAPA2"; U="$D/usdz"; S=$(date +%Y%m%d-%H%M%S); OUT="$U/punte-$S"; mkdir -p "$OUT" "$D/build"
P6="$G/GG-AIRDROP-R1/GENRES-BARE-r1/06-GENRES-BARE-r1.patch"; P7="$G/GG-AIRDROP-R1/GENRES-BARE-r1/07-STUB-BINDER-QUIET-r1.patch"
P8="$D/libhao/08-CXXSTR-VEC-r1.patch"; P9="$D/libhao/09-CXX-TYPEINFO-r1.patch"; P10="$D/libhao/10-USD-GUEST-r4.patch"; P11="$D/libhao/11-SWIFT-LAYOUT-STATE-r1.patch"; P12="$D/libhao/12-OBJC-DATA-MASK-r1.patch"; P13="$D/libhao/13-DYLD-IMAGE-NOTIFY-r1.patch"; P14="$D/libhao/14-OBJC-BATCH-PREPARE-r1.patch"; PT="$U/T-GUEST-STIVA-r1.patch"
PW="$U/gg_usd_world.py"; PS="$U/gg_dsc_sym.py"
CUB="$G/GG-MBP91-R49/gg-cub.usdz"; WIN="$G/GG-MBP91-R49/gg-win.c"; CP="/tmp/gg-usdzp-%C"
ts(){ while IFS= read -r l; do printf '[%s] %s\n' "$(date +%T)" "$l"; done; }
{
echo "GG_USDZ_PUNTE r7 start $(date '+%F %T')"
for f in "$P6" "$P7" "$P8" "$P9" "$P10" "$P11" "$P12" "$P13" "$P14" "$PT" "$PW" "$PS" "$CUB" "$WIN"; do [ -f "$f" ] || { echo "STOP: lipsește $f"; exit 1; }; done
pin(){ [ "$(shasum -a 256 "$1" | cut -c1-8)" = "$2" ] || { echo "STOP: $1 nu are sha256 $2…"; exit 1; }; }
pin "$P6" 62e038eb; pin "$P7" 44704b34; pin "$P8" 14ca3a53; pin "$P9" d5cf2fdd; pin "$P10" 1e4488cd; pin "$P11" 56a6c236; pin "$P12" cedcc836; pin "$P13" 4a451966; pin "$P14" 063f1b6f; pin "$PT" 78895fc9; pin "$PW" 261942d1; pin "$PS" 459023f0
xcrun clang -arch x86_64 -O1 "$WIN" -framework CoreGraphics -framework CoreFoundation -o "$OUT/gg-win" 2>"$OUT/g.log" && codesign -f -s - "$OUT/gg-win" >/dev/null 2>&1 || { tail -4 "$OUT/g.log"; echo "STOP: gg-win"; exit 1; }
rm -f "$OUT/g.log"
. "$G/GG-RETEA/gg-macbook.sh" || { echo "STOP: lipsește GG-RETEA/gg-macbook.sh"; exit 1; }
gg_mb_gaseste "${1:-}" || { echo "STOP: MacBook-ul nu a fost găsit în rețea"; exit 1; }; TARGET="$GG_MB_TINTA"
SSH=(ssh -o ControlPath="$CP" -o ConnectTimeout=30 -o ServerAliveInterval=15 -o ServerAliveCountMax=40 "${GG_MB_SSHID[@]}" "$TARGET")
SCP=(scp -q -o ControlPath="$CP" "${GG_MB_SSHID[@]}")
echo "=== conexiune MacBook (singura parolă)"
ssh -o ControlMaster=yes -o ControlPath="$CP" -o ControlPersist=90m -o ConnectTimeout=30 "${GG_MB_SSHID[@]}" -fN "$TARGET" || { echo "STOP: SSH"; exit 1; }
busy=$("${SSH[@]}" 'pgrep -f "Developer/GG-[A-Z0-9]+[-/]" | tr "\n" " "; pgrep -x make | tr "\n" " "' 2>/dev/null)
[ -z "${busy// /}" ] || { echo "STOP: pe MacBook rulează altă probă sau o compilare (pid $busy). N-o întrerup; rulează din nou după ce se termină."; ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1; exit 1; }
"${SSH[@]}" 'rm -rf "${HOME:?}/Developer/GG-USDZP"; mkdir -p "${HOME:?}/Developer/GG-USDZP/in"' && \
"${SCP[@]}" "$P6" "$P7" "$P8" "$P9" "$P10" "$P11" "$P12" "$P13" "$P14" "$PT" "$PW" "$PS" "$CUB" "$OUT/gg-win" "$TARGET:Developer/GG-USDZP/in/" || { echo "STOP: copierea pe MacBook"; exit 1; }
echo "  (Preview se deschide pe ecranul MacBook-ului o dată, cel mult ~2 min)"
perl -e 'alarm 5400; exec @ARGV' "${SSH[@]}" 'bash -s' <<'REMOTE'
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C
exec 3>&1
M="$HOME/Developer/GG-USDZP"; R3="$HOME/Developer/GG-R3"; A="$M/arbore/hao-runtime-e0422273"; PV="$M/priv"; W="$M/t"; KP="$M/keep"
PY=/opt/local/bin/python3.14; DR="$HOME/Library/Logs/DiagnosticReports"; PB=/System/Applications/Preview.app/Contents/MacOS/Preview
caffeinate -ims -w $$ &
t(){ perl -e 'my $s=shift; my $p=fork; if(!$p){setpgrp(0,0); exec @ARGV or exit 127} $SIG{ALRM}=sub{kill "KILL",-$p; exit 124}; alarm $s; waitpid $p,0; my $r=$?; exit(($r & 127) ? 128+($r & 127) : $r>>8)' "$@"; }
sig(){ case $1 in 0) echo "rc=0";; 124) echo "TIMEOUT";; 134) echo "SIGABRT";; 13[0-9]|14[0-9]) echo "semnal $(( $1-128 ))";; *) echo "rc=$1";; esac; }
lung(){ local lim=$1 desc=$2; shift 2; local s=$(date +%s) m=0; t $lim "$@" < /dev/null & local k=$!
  while kill -0 $k 2>/dev/null; do sleep 5; local e=$(( $(date +%s)-s )); [ $((e/60)) -gt $m ] && { m=$((e/60)); kill -0 $k 2>/dev/null && echo "  [$(date +%T)] $desc: $m min (limită $((lim/60)) min)" >&3; }; done
  wait $k; local r=$?; echo "  $desc: $(sig $r) în $(( $(date +%s)-s )) s" >&3; return $r; }
dig(){ find . -type f ! -path './build/*' -print0 | sort -z | xargs -0 shasum -a 256 | shasum -a 256 | cut -c1-64; }
VERDICT=""
fin(){ pkill -f "$M/" 2>/dev/null; cd "$HOME" && rm -rf "${W:?}" "${M:?}/arbore" "${M:?}/in" "${M:?}/priv"
  echo "GG_USDZ_PUNTE=${VERDICT:-NEDETERMINAT}"; echo "GG_USDZ_PUNTE_REMOTE_END"; exit 0; }
stop(){ echo "  STOP: $1"; VERDICT="OPRIT ($1)"; fin; }
ipsum(){ "$PY" -I - "$1" <<'PYX' 2>&1 | cut -c1-240
import json, sys
p = sys.argv[1]
raw = open(p, encoding='utf-8', errors='replace').read()
nl = raw.find('\n')
try:
    hdr = json.loads(raw[:nl]); b = json.loads(raw[nl + 1:])
except Exception as e:
    print('    (raport ilizibil:', e, ')'); sys.exit(0)
print('    proces', b.get('procName'), 'pid', b.get('pid'), '|', b.get('procPath'), '| lansat', b.get('procLaunch'), '| cădere', b.get('captureTime'))
ex = b.get('exception', {}); print('    excepție', ex.get('type'), ex.get('signal'), ex.get('subtype'), ex.get('codes'))
te = b.get('termination', {}); print('    terminare', te.get('indicator'), te.get('byProc'), te.get('reasons'))
if b.get('vmRegionInfo'): print('    regiune', ' / '.join(str(b['vmRegionInfo']).split('\n')[:4]))
for img, lines in (b.get('asi') or {}).items():
    for l in (lines if isinstance(lines, list) else [lines])[:40]:
        for x in str(l).split('\n')[:40]: print('    asi', img, '|', x)
imgs = b.get('usedImages', [])
th = b.get('threads', [])
ft = b.get('faultingThread', 0)
def frames(t, n):
    for fr in t.get('frames', [])[:n]:
        ii = fr.get('imageIndex'); im = imgs[ii] if isinstance(ii, int) and ii < len(imgs) else {}
        nm = im.get('name') or str(im.get('path', '?')).split('/')[-1]
        loc = ('+%d' % fr['symbolLocation']) if 'symbolLocation' in fr else ''
        print('      %s +0x%x %s%s' % (nm, fr.get('imageOffset', 0), fr.get('symbol', ''), loc))
if ft < len(th):
    t = th[ft]; print('    firul', ft, t.get('name') or '', t.get('queue') or '')
    frames(t, 30)
    st = t.get('threadState', {})
    print('    registre', ' '.join('%s=%s' % (r, hex(st[r]['value'])) for r in ('rip', 'rsp', 'rbp', 'rdi', 'rsi', 'rdx', 'rcx', 'rax', 'rbx', 'r8', 'r12', 'r13', 'r14', 'r15', 'cr2') if isinstance(st.get(r), dict) and 'value' in st[r]))
if b.get('lastExceptionBacktrace'):
    print('    lastExceptionBacktrace'); frames({'frames': b['lastExceptionBacktrace']}, 20)
print('    imagini', len(imgs), '| HAO/USD:', ' '.join(sorted({str(i.get('name')) for i in imgs if any(k in str(i.get('path', '')) for k in ('/hao', 'usd', 'USD', 'Preview', 'priv/'))}))[:200])
PYX
}
mkdir -p "$KP" "$W/q" "$PV"
echo "=== 0: mărime reală, doar citire, înainte de compilare: regula 10 r4 pe cache-ul arm64e și pe cache-ul nativ reale, lumea USD, simularea lui Preview"
C=""; for c in /System/Cryptexes/OS/System/Library/dyld/dyld_shared_cache_arm64e /System/Volumes/Preboot/Cryptexes/OS/System/Library/dyld/dyld_shared_cache_arm64e /System/Library/dyld/dyld_shared_cache_arm64e; do [ -r "$c" ] && { C=$c; break; }; done
[ -n "$C" ] || stop "cache-ul arm64e nu e lizibil în niciuna din cele 3 căi ale HAO"
t 600 "$PY" -I "$M/in/gg_usd_world.py" "$C" "$KP/lumea-usd.txt" < /dev/null > "$KP/lumea-usd.out" 2>&1; echo "  rc=$?"
cut -c1-240 "$KP/lumea-usd.out" | sed 's/^/  /'
R4=$(grep -m1 -o 'GG_USD_R4=.*' "$KP/lumea-usd.txt" 2>/dev/null)
case "$R4" in GG_USD_R4=PASS*) echo "  PASS pasul 0: ${R4#GG_USD_R4=}";; *) stop "pasul 0: ${R4:-recensământul nu a dat verdict} — nu compilez";; esac
echo "=== 1: libhao S2fT = R3 full + 06 + 07 + 08 + 09 + 10 r4 + 11 + 12 (OBJC-DATA-MASK) + 13 (DYLD-IMAGE-NOTIFY) + 14 (OBJC-BATCH-PREPARE) + T-GUEST-STIVA (doar probă)"
[ -d "$R3/arbore/hao-runtime-e0422273" ] || stop "lipsește arborele R3 (~/Developer/GG-R3/arbore)"
mkdir -p "$M/arbore" && cp -Rp "$R3/arbore/hao-runtime-e0422273" "$M/arbore/" && cd "$A" || stop "copierea arborelui"
rm -f ./idexp.txt; rm -rf ./tools/__pycache__
[ "$(dig)" = c8fca352a21aae9354fcf1e467a64e8424784d891e626fc353e5ce88752c4a6f ] || stop "digestul bazei R3 diferă"
for p in 06-GENRES-BARE-r1.patch 07-STUB-BINDER-QUIET-r1.patch 08-CXXSTR-VEC-r1.patch; do
  patch -p1 --dry-run < "$M/in/$p" > "$M/p-$p.log" 2>&1 && patch -p1 --no-backup-if-mismatch < "$M/in/$p" >> "$M/p-$p.log" 2>&1 || { cat "$M/p-$p.log"; stop "$p nu se aplică"; }; done
find . -name '*.orig' ! -path './build/*' -delete
[ "$(dig)" = 79f636f121ce67a400ecd19cf7a2f82aea9458961467abeeb7bf6288ca46e7e9 ] || stop "digestul arborelui etapei 2 (R3+06+07+08) diferă"
p=09-CXX-TYPEINFO-r1.patch
patch -p1 --dry-run < "$M/in/$p" > "$M/p-09.log" 2>&1 && patch -p1 --no-backup-if-mismatch < "$M/in/$p" >> "$M/p-09.log" 2>&1 || { cat "$M/p-09.log"; stop "09 nu se aplică"; }
find . -name '*.orig' ! -path './build/*' -delete
[ "$(dig)" = f677e2f2d6bc569a5ded9bc677281c2597d52b2865ac657d1ffe0a0443f2305d ] && echo "  PASS arborele S2b (R3+06+07+08+09): digest f677e2f2" || stop "digestul arborelui S2b diferă"
p=10-USD-GUEST-r4.patch
patch -p1 --dry-run < "$M/in/$p" > "$M/p-10.log" 2>&1 && patch -p1 --no-backup-if-mismatch < "$M/in/$p" >> "$M/p-10.log" 2>&1 || { cat "$M/p-10.log"; stop "10 r4 nu se aplică"; }
find . -name '*.orig' ! -path './build/*' -delete
[ "$(dig)" = 53342be905272858bc1edf90966eb5faf9414bd805f4c4673a3c57b6aa14e7c1 ] && echo "  PASS arborele S2c r4 (R3+06+07+08+09+10 r4): digest 53342be9" || stop "digestul arborelui S2c r4 diferă"
p=11-SWIFT-LAYOUT-STATE-r1.patch
patch -p1 --dry-run < "$M/in/$p" > "$M/p-11.log" 2>&1 && patch -p1 --no-backup-if-mismatch < "$M/in/$p" >> "$M/p-11.log" 2>&1 || { cat "$M/p-11.log"; stop "11 nu se aplică"; }
find . -name '*.orig' ! -path './build/*' -delete
[ "$(dig)" = d49a6880d37f9e6ccab0c5b20d5fc219d08c9685031624f6545f8f3debd82cbc ] && echo "  PASS arborele S2e (R3+06+07+08+09+10 r4+11): digest d49a6880" || stop "digestul arborelui S2e diferă"
for p in 12-OBJC-DATA-MASK-r1.patch 13-DYLD-IMAGE-NOTIFY-r1.patch 14-OBJC-BATCH-PREPARE-r1.patch; do
  patch -p1 --dry-run < "$M/in/$p" > "$M/p-$p.log" 2>&1 && patch -p1 --no-backup-if-mismatch < "$M/in/$p" >> "$M/p-$p.log" 2>&1 || { cat "$M/p-$p.log"; stop "$p nu se aplică"; }; done
find . -name '*.orig' ! -path './build/*' -delete
[ "$(dig)" = 498bb74b69ff8a724c6eb6093f5f7c520a9beef23190f9d3fd2fd33193eab9a0 ] && echo "  PASS arborele S2f (S2e+12+13+14): digest 498bb74b" || stop "digestul arborelui S2f diferă"
p=T-GUEST-STIVA-r1.patch
patch -p1 --dry-run < "$M/in/$p" > "$M/p-T.log" 2>&1 && patch -p1 --no-backup-if-mismatch < "$M/in/$p" >> "$M/p-T.log" 2>&1 || { cat "$M/p-T.log"; stop "T-GUEST-STIVA nu se aplică"; }
find . -name '*.orig' ! -path './build/*' -delete
[ "$(dig)" = ca8333e96d2a3e457c2cf4b8153df93da3e85b08b19770ad1c736c92251cc468 ] && echo "  PASS arborele de probă S2fT (S2f + T-GUEST-STIVA): digest ca8333e9" || stop "digestul arborelui S2fT diferă"
X="$HOME/Developer/GoldenGate-XCRUN-R1"; if [ -x "$X/toolchain/clang" ]; then CC="$X/toolchain/clang"; export PATH="$X/bin:$PATH"; else CC="xcrun --sdk macosx clang"; fi
rm -f build/libhao.dylib build/hao
lung 3600 "compilare libhao S2fT" make CC="$CC" B=build HAO_LIBDIR="$PV" build/libhao.dylib > "$M/make-libhao.log" 2>&1 || { grep -E 'error' "$M/make-libhao.log" | head -8; stop "libhao S2fT nu se compilează"; }
w=$(grep -E '(runtime|dsc|macho|Recipe|objc|interpose|main)\.c:[0-9]+:[0-9]+: warning' "$M/make-libhao.log" | grep -c -E 'tn_|type_names|store_ptr|bound_hook|usd_|layout_field|lf_|fault_diag|class_data|prepare_image|prepared|claim_image|dn_|dyld_notify|guest_image_added'); echo "  avertismente în codul 09+10+11+12+13+14+T: $w"
cp build/libhao.dylib "$PV/" && cp /usr/lib/hao/libhao_identity.dylib "$PV/" || stop "copierea în priv"
lung 1200 "compilare hao-r" make CC="$CC" B=build HAO_LIBDIR="$PV" FRONT_LD="-Wl,-rpath,$PV -Wl,-sectcreate,__RESTRICT,__restrict,/dev/null" build/hao > "$M/make-hao.log" 2>&1 && cp build/hao "$PV/hao-r" || stop "hao-r"
N="$PV/libhao.dylib"; H="$PV/hao-r"; cp "$N" "$KP/libhao-S2fT.dylib"
echo "  libhao S2fT: sha $(shasum -a 256 "$N" | cut -d' ' -f1) uuid $(dwarfdump --uuid "$N" 2>/dev/null | awk '{print $2; exit}') $(stat -f %z "$N") B"
nm "$N" 2>/dev/null | grep -q '_hao_type_names_canon$' && echo "  PASS 09 e în libhao S2fT (hao_type_names_canon)" || stop "09 lipsește din libhao S2fT"
nm "$N" 2>/dev/null | grep -q '_hao_dsc_usd_members$' && echo "  PASS 10 r4 e în libhao S2fT (hao_dsc_usd_members)" || stop "10 r4 lipsește din libhao S2fT"
strings -a "$N" 2>/dev/null | grep -q 'through the native cache' && echo "  PASS 10 r4: închiderea pe ambele cache-uri" || stop "10 r4 (închiderea nativă) lipsește"
strings -a "$N" 2>/dev/null | grep -q '^swift_getTypeByMangledNameInContextInMetadataState2$' && echo "  PASS 11 e în libhao S2fT (cererea la starea LayoutComplete)" || stop "11 lipsește din libhao S2fT"
nm "$N" 2>/dev/null | grep -q '_hao_objc_prepare_image$' && echo "  PASS 14 e în libhao S2fT (hao_objc_prepare_image)" || stop "14 lipsește din libhao S2fT"
strings -a "$N" 2>/dev/null | grep -q 'objc: %s: %zu classes prepared with its batch' && echo "  PASS 14: pregătirea pe lot" || stop "14 (pregătirea pe lot) lipsește"
nm "$N" 2>/dev/null | grep -q '_hao_dyld_guest_image_added$' && strings -a "$N" 2>/dev/null | grep -q 'guest images now, later ones as they initialize' && echo "  PASS 13 e în libhao S2fT (imaginile oaspete date funcțiilor înregistrate la dyld)" || stop "13 lipsește din libhao S2fT"
strings -a "$N" 2>/dev/null | grep -q 'guest frames (x29 chain)' && echo "  PASS T-GUEST-STIVA e în libhao S2fT (doar probă)" || stop "T-GUEST-STIVA lipsește"
cp "$M/in/gg-cub.usdz" "$W/q/GG-cub.usdz"; cp "$M/in/gg-win" "$W/gg-win"; chmod +x "$W/gg-win"
# o rulare Preview: env suplimentar în $3; stderr întreg păstrat, jurnalul unificat al pid-ului, .ips-ul așteptat ≤60 s
pvd(){ local n=$1 h=$2 xe=$3 lim=${4:-75} s T pid e=0 rc win; s=$(date +%s); T=$(date '+%F %T'); touch "$W/.s-$n"; sleep 1
  env HAO_NO_AOT=1 $xe "$h" -- "$PB" "$W/q/GG-cub.usdz" < /dev/null > "$KP/pv-$n.out" 2> "$KP/pv-$n.err" &
  pid=$!
  while [ $e -lt $lim ] && kill -0 $pid 2>/dev/null; do sleep 5; e=$(( $(date +%s)-s )); done
  LAST_VIU=0; kill -0 $pid 2>/dev/null && LAST_VIU=1
  win=$("$W/gg-win" 2>/dev/null | grep " pid=$pid " | head -3 | sed 's/^WIN //' | tr '\n' ';'); LAST_WIN=${win:+1}
  [ $LAST_VIU = 1 ] && t 40 sample $pid 1 -file "$KP/sample-$n.txt" < /dev/null > /dev/null 2>&1   # imaginile native ale procesului viu
  kill $pid 2>/dev/null; sleep 2; kill -9 $pid 2>/dev/null; wait $pid 2>/dev/null; rc=$?
  [ $LAST_VIU = 1 ] && rc="în viață la $e s (oprit de probă)" || rc="$(sig $rc) după $e s"; LAST_RC=$rc
  echo "  [$n] pid $pid: $rc | ferestre: ${win:-niciuna} | stderr $(wc -l < "$KP/pv-$n.err" | tr -d ' ') linii"
  t 60 log show --start "$T" --style compact --predicate "processID == $pid" < /dev/null 2>/dev/null | grep -v -E '^(Timestamp|Filtering)' > "$KP/jurnal-$n.txt"
  echo "      jurnal unificat: $(grep -c . "$KP/jurnal-$n.txt") linii, refuzuri HAO: $(grep -c 'hao-refusal' "$KP/jurnal-$n.txt")"
  grep -i -E 'hao-refusal|usd|fault' "$KP/jurnal-$n.txt" | tail -6 | cut -c1-230 | sed 's/^/      jurnal: /'
  LAST_IPS=""
  if [ $LAST_VIU = 0 ]; then local w=0 f=""
    while [ $w -lt 60 ] && [ -z "$f" ]; do sleep 5; w=$((w+5)); f=$(grep -l -E "\"pid\" *: *$pid[^0-9]" $(find "$DR" -maxdepth 1 -name '*.ips' -newer "$W/.s-$n" 2>/dev/null) /dev/null 2>/dev/null | head -1); done
    if [ -n "$f" ]; then echo "      .ips $(basename "$f") (după $w s)"; ipsum "$f"; cp "$f" "$KP/"; LAST_IPS=$f; else echo "      .ips: niciunul în 60 s"; fi
  fi; }
echo "=== 2: Preview + cubul USDZ sub hao-r + libhao S2fT (120 s; HAO_VERBOSE=1 ca să se vadă 09, 10 r4, 11, 13 și paza la lucru)"
pvd c10 "$H" "HAO_VERBOSE=1 HAO_BRIDGE_STATS=1" 120; V09=$LAST_VIU; W09=${LAST_WIN:-}; RC09=$LAST_RC
E="$KP/pv-c10.err"
echo "  10 r4, decizia lumii USD: $(grep -m1 -o 'hao: USD world: .*' "$E" | cut -c1-230 || true)"
grep -q 'hao: USD world:' "$E" || echo "    (nicio decizie: nicio imagine din închidere cerută de cod oaspete)"
echo "  13: funcții oaspete înregistrate la dyld care primesc imaginile oaspete: $(grep -c 'hao: dyld image callback 0x' "$E")"
grep 'hao: dyld image callback 0x' "$E" | head -6 | cut -c1-220 | sed 's/^/    /'
echo "  13: OpenUSD inițializat? mesaje „[libArch]” (r5: da = constructorii nu rulaseră): $(grep -c 'libArch\]' "$E"), „TfDiagnosticType”: $(grep -c 'TfDiagnosticType' "$E")"
grep -m3 -E 'libArch\]|TfDiagnosticType' "$E" | cut -c1-220 | sed 's/^/    /'
echo "  14: imagini ObjC cerute a doua oară la citire (ignorate): $(grep -c 'was read already' "$E")"
echo "  11: structuri Swift cu numărul de locuitori arm64 pus la așezare: $(grep -c 'extra inhabitants .* (arm64 field layout)' "$E")"
grep '^hao: dsc: USD closure: /' "$E" | sed 's/^hao: dsc: USD closure: //' > "$KP/inchidere-usd.txt"
echo "  10 r4: închiderea USD: $(grep -c . "$KP/inchidere-usd.txt") imagini | $(grep -m1 -o 'images reach /usr/lib/usd/ (.*' "$E" | cut -c1-200)"
grep -E 'through its native copy|native-only' "$KP/inchidere-usd.txt" | sed 's/^/    membru nou r4: /' | head -60
grep 'hao: USD closure: .* runs as guest code' "$E" | sed 's/^hao: USD closure: //; s/ runs as guest code.*//' > "$KP/usd-oaspete.txt"
grep 'hao: USD closure: .* stays native' "$E" | sed 's/^hao: USD closure: //; s/ stays native.*//' > "$KP/usd-nativ.txt"
echo "  10 la lucru: $(grep -c . "$KP/usd-oaspete.txt") imagini USD trecute pe cod oaspete, $(grep -c . "$KP/usd-nativ.txt") rămase native (copia nativă era deja încărcată)"
sed 's/^/    oaspete: /' "$KP/usd-oaspete.txt" | head -40
sed 's/^/    NATIV (deja încărcat): /' "$KP/usd-nativ.txt" | head -20
grep -o 'Class [^ ]* is implemented in both [^ ]*' "$E" | awk '{print $7}' | sort | uniq -c | sort -rn > "$KP/clase-duble.txt"
DUP=$(grep -c 'is implemented in both' "$E")
echo "  COPII DUBLE: $DUP clase ObjC duble (r5: 336) $(awk '{printf "%s %s; ", $1, $2}' "$KP/clase-duble.txt" | cut -c1-200)"
grep -E '^hao: USD world: (watching|native copy of .* before the decision|NATIVE copy of)' "$E" | cut -c1-260 > "$KP/paza-usd.txt"
echo "  paza 10 r4: $(grep -c 'NATIVE copy of' "$KP/paza-usd.txt") copii native încărcate după decizie, $(grep -c 'before the decision' "$KP/paza-usd.txt") încărcate înainte"
grep -v 'watching' "$KP/paza-usd.txt" | head -8 | sed 's/^/    /'
grep -A12 -m2 'NATIVE copy of' "$E" | grep '^hao: USD world:   #' | head -24 | cut -c1-200 | sed 's/^/    /'
cue=$(grep -n -m1 -E 'hao: mapped .*CoreUSDEdit\.framework/Versions/A/CoreUSDEdit ' "$E" | cut -d: -f1)
la=$(head -n $(( ${cue:-999999} - 1 )) "$E" | grep -c 'hao: USD closure: .* runs as guest code')
echo "  la lansarea Preview (înainte ca .usdz să ceară CoreUSDEdit, linia ${cue:-—}): $la imagini USD oaspete; restul vin odată cu .usdz"
grep -E 'guest dylib not loaded' "$E" | head -5 | cut -c1-220 | sed 's/^/    ATENȚIE /'
echo "  09 la lucru: $(grep -c 'non-unique names made one per type' "$E") imagini cu nume unificate; total: $(grep 'non-unique names made one per type' "$E" | tail -1 | sed 's/.*process: //' | tr -d ')')"
grep 'non-unique names made one per type' "$E" | grep -E 'libusd|USDKit|USDSync|CoreUSDEdit' | sed 's/^hao: type names: //' | cut -c1-200 | head -6 | sed 's/^/    /'
grep -E 'type_info names with the non-unique bit left' "$E" | head -3 | cut -c1-200 | sed 's/^/    ATENȚIE /'
grep -E 'bridge: REFUSED call|hao-refusal' "$E" | head -2 | cut -c1-300 | sed 's/^/    refuz: /'
grep -E "hao: bridge Preview\[" "$E" | tail -1 | cut -c1-260 | sed 's/^/    /'
grep -E '^ *#[0-9]+ ' "$E" | head -14 | cut -c1-200 | sed 's/^/    stivă: /'
if grep -q 'host fault sig=' "$E"; then
  t 300 "$PY" -I "$M/in/gg_dsc_sym.py" "$C" "$E" "$KP/stiva-oaspete.txt" < /dev/null > /dev/null 2>&1
  echo "  cadrele oaspete la cădere (numite din cache-ul arm64e): $(head -1 "$KP/stiva-oaspete.txt" 2>/dev/null)"
  grep -E 'host fault sig=|^  g#[0-9]+ ' "$KP/stiva-oaspete.txt" 2>/dev/null | head -30 | cut -c1-260 | sed 's/^/    /'
fi
grep -v -E '^hao: (dsc|type names|bind|load|guest|C\+\+|libc)|^ *#[0-9]+ |^GG_' "$E" | grep -v '^[[:space:]]*$' | tail -12 | cut -c1-220 | sed 's/^/    stderr: /'
NB=$(grep -c -E '^hao: (dsc bind|lazy-loaded|mapped) ' "$E"); BLOC=""
if [ "$V09" = 1 ] && [ -z "$W09" ] && [ -f "$KP/sample-c10.txt" ]; then
  echo "  firul principal (sample, primele cadre):"
  awk '/^Call graph:/{f=1;next} f&&/^ *[0-9]+ Thread_/{n++} f&&n==1' "$KP/sample-c10.txt" | head -24 | sed -E 's/^ +//; s/^[+!:| ]+//' | cut -c1-150 | sed 's/^/    /'
  awk '/^Call graph:/{f=1;next} f&&/^ *[0-9]+ Thread_/{n++} f&&n==1' "$KP/sample-c10.txt" | grep -q -E 'hao_load_main_image|load_image ' && [ "$NB" -lt 3 ] && BLOC=1
fi
if [ -n "$BLOC" ]; then VERDICT="BLOCAT (Preview nu termină încărcarea imaginilor în 120 s; stiva în raport)"
elif [ "$V09" = 1 ] && [ -n "$W09" ]; then VERDICT="FEREASTRA (Preview ține fereastra cu cubul 120 s sub libhao S2fT)"
elif [ "$V09" = 1 ]; then VERDICT="VIU-FARA-FEREASTRA (Preview trăiește 120 s, fără fereastră)"
else
  why=$(grep -m1 -o -E 'REFUSED call to [^ ]+|call to unresolved import [^ ]+|guest dylib not loaded: .{0,120}' "$E" | cut -c1-200)
  VERDICT="CADE ($RC09${why:+; $why})"
fi
grep -E 'bridge: REFUSED call' "$E" | sed 's/.*REFUSED call to //' | awk '{print $1}' | sort -u > "$KP/refuzuri.txt"
echo "  importuri refuzate de punte în rulare: $(grep -c . "$KP/refuzuri.txt") (fără 10: 206; cu 10: 0)"
VERDICT="$VERDICT; clase ObjC duble: $DUP"
echo "  verdict: $VERDICT"
fin
REMOTE
mkdir -p "$OUT" && "${SCP[@]}" -r "$TARGET:Developer/GG-USDZP/keep" "$OUT/" 2>/dev/null && echo "  date pe iMac: $OUT/keep ($(ls "$OUT/keep" 2>/dev/null | wc -l | tr -d ' ') fișiere)" || echo "  INFO datele nu au venit pe iMac"
[ -f "$OUT/keep/libhao-S2fT.dylib" ] && cp "$OUT/keep/libhao-S2fT.dylib" "$D/build/libhao-S2fT.dylib" && echo "  libhao S2fT (artefact de probă, cu T, neinstalat): $D/build/libhao-S2fT.dylib sha $(shasum -a 256 "$D/build/libhao-S2fT.dylib" | cut -d' ' -f1)"
"${SSH[@]}" 'rm -rf "${HOME:?}/Developer/GG-USDZP"; [ -e "$HOME/Developer/GG-USDZP" ] && echo "ATENȚIE: a rămas GG-USDZP" || echo "ZERO LEFTOVERS"'
ssh -O exit -o ControlPath="$CP" "$TARGET" >/dev/null 2>&1
rm -f "$OUT/gg-win"
echo "GG_USDZ_PUNTE_END $(date '+%F %T')"
} 2>&1 | ts | tee "$OUT/raport.txt"
echo; echo "Raport: $OUT/raport.txt"; grep -m1 -o 'GG_USDZ_PUNTE=.*' "$OUT/raport.txt"

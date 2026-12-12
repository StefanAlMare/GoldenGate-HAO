# mk_dupa11.py r2 — GG-S11-Dupa din GG-S10-Dupa: libhao L9 activ, AOT refăcut pentru L9, log stream viu (GG-ISS-071),
# GG-ISS-068 (bluetoothd/RPIdentity, inventarul XPC-USERSESSION, AirDrop o singură dată pe iMac, iPhone și la redeschidere, _xpc_api_misuse),
# restul ca în S10 (fără sudo). (r1 verifica L8 9d6e9f36; neinstalat.)
import hashlib, os, re
SRC = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'GG-S10', 'tranzactie', 'GG-S10-Dupa.command')
s = open(SRC, encoding='utf-8').read()
def rep(a, b, n=1):
    global s
    c = s.count(a); assert c == n, (a[:90], c); s = s.replace(a, b)
old_hdr = s[s.index('# GG-S10-Dupa r1'):s.index('set -u')]
new_hdr = '''# GG-S11-Dupa r2 — acceptanța S11 (libhao L9 666f6f2a = L6 + MAINSTACK-KEEP r1 [ISS-071] + XPC-USERSESSION r2 [ISS-068]; K1n, r5i neschimbate),
# după pornirea din snapshotul S11. Fără sudo, fără parolă: nu se instalează și nu se schimbă nimic.
# Rulează pe iMac; MacBook-ul e găsit singur.
#   pas 0  ce a pornit: snapshotul S11, libhao L9 (cu marcajul XPC-USERSESSION), K1n, r5i și celelalte componente neschimbate
#   pas 0b modelmanagerd rămâne dezactivat (din S10; doar citire)
#   pas 1  AOT: libhao nou, hao.aot --auto reface cache-urile pentru L9 după login (aștept marcajul); pas 1b log stream viu 12 s (GG-ISS-071)
#   pas 2  (Alex) Găsire; pas 2a GG-ISS-068: AirDrop o singură dată (iMac, iPhone, fereastra redeschisă), bluetoothd/RPIdentity, inventarul redirecționărilor;
#          AirDrop în ambele sensuri (SHA-256); Vremea; Control Center, Preview, Finder → Rețea
#   pas 2b GT 650M cu K1n-ul instalat: scriere/citire .i16 și MPS Bilinear/Lanczos trebuie PASS (regresie)
#   pas 3  opririle de memorie: modelmanagerd 0; findmylocateagent (informativ, GG-ISS-053)
#   pas 4  rapoarte de crash (și bluetoothd, rapportd, _xpc_api_misuse); pas 5 jurnalul și colectarea
# Revenire libhao: GG-S11-Instalare.command --revenire (discul la iMac). Linia finală: GG_S11_DUPA=PASS|FAIL.
'''
assert old_hdr.count('\n') == new_hdr.count('\n'), (old_hdr.count('\n'), new_hdr.count('\n'))
s = s.replace(old_hdr, new_hdr)
rep('OUT="$R/rapoarte/Dupa-S10-$S.txt"', 'OUT="$R/rapoarte/Dupa-S11-$S.txt"')
rep('TXJ="$G/GG-SNAPSHOT-S10/GG-S10-tranzactie.json"', 'TXJ="$G/GG-SNAPSHOT-S11/GG-S11-tranzactie.json"')
rep('L6SHA8=1758a308; GEN="libhao c8a4caeee893309185f8d02464790787"', 'L9SHA8=666f6f2a; GEN="libhao fc8bc121efbb301a8c353b483d5624e7"')
rep('CP="/tmp/gg-s10dupa-%C"', 'CP="/tmp/gg-s11dupa-%C"')
rep('nv "snapshotul nou GG-SNAPSHOT-S10 nu e înregistrat ($TXJ)"', 'nv "snapshotul nou GG-SNAPSHOT-S11 nu e înregistrat ($TXJ)"')
rep('ok "pornit din snapshotul nou S10 ${WANT:0:8}"', 'ok "pornit din snapshotul nou S11 ${WANT:0:8}"')
rep('eq /usr/lib/hao/libhao.dylib "$L6SHA8" "libhao L6 neschimbat (cu 06 GENRES-BARE, necesar; fără PLANWORD-GUARD și LOWLIMIT)"',
    'eq /usr/lib/hao/libhao.dylib "$L9SHA8" "libhao L9 activ (L6 + MAINSTACK-KEEP r1 + XPC-USERSESSION r2; cu 06 GENRES-BARE; fără PLANWORD-GUARD și LOWLIMIT)"')
SW = 'ok "STACKWORDS r5 e în libhao-ul pornit (reparația GG-ISS-056 păstrată)" || ko "STACKWORDS r5 lipsește din libhao-ul pornit"'
rep(SW, SW + r'''
nl=$(r 30 "grep -a -c 'GG-HAO-XPC-USERSESSION' /usr/lib/hao/libhao.dylib"); [ "${nl:-0}" -ge 1 ] && ok "XPC-USERSESSION r2 e în libhao-ul pornit (GG-ISS-068)" || ko "marcajul GG-HAO-XPC-USERSESSION lipsește din libhao-ul pornit"''')
rep('eq /usr/lib/hao/libGGKeplerFramebuffer.dylib a9e66d03 "K1n activ (K1m + AIR-I16)"', 'eq /usr/lib/hao/libGGKeplerFramebuffer.dylib a9e66d03 "K1n neschimbat (K1m + AIR-I16)"')
a = s.index('echo "=== pas 0b: modelmanagerd'); b = s.index('echo "=== pas 1: cache-urile AOT')
s = s[:a] + '''echo "=== pas 0b: modelmanagerd rămâne dezactivat (din S10; doar citire)"
DIS=$(r 30 "launchctl print-disabled system 2>/dev/null | grep -F '\\"com.apple.modelmanagerd\\"' | tr -s ' \\t' ' '")
case "$DIS" in *disabled*|*true*) ok "modelmanagerd dezactivat în domeniul system ($DIS)";; *) ko "modelmanagerd: nu apare dezactivat (${DIS:-fără intrare})";; esac
[ -z "$(r 20 'pgrep -x modelmanagerd')" ] && ok "modelmanagerd nu rulează" || ko "modelmanagerd rulează"
MMD="$BS"

''' + s[b:]
rep('echo "=== pas 1: cache-urile AOT pentru L6 (hao.aot --auto, după login)"', 'echo "=== pas 1: cache-urile AOT pentru L9 (hao.aot --auto, după login)"')
rep('hao.aot reface cache-urile pentru L6 (marcaj', 'hao.aot reface cache-urile pentru L9 (marcaj')
rep('ok "AOT refăcut pentru L6:', 'ok "AOT refăcut pentru L9:')
rep('nv "AOT pentru L6 nu s-a terminat', 'nv "AOT pentru L9 nu s-a terminat')
a = s.index('echo "=== pas 2: verificările tale pe MacBook"')
s = s[:a] + '''echo "=== pas 1b: GG-ISS-071 — log stream trebuie să rămână viu 12 s (pe L6 murea înainte de 8 s)"
LS=$(r 40 "t0=\\$(date +%s); perl -e 'alarm 12; exec qw(/usr/bin/log stream --style compact)' > /tmp/gg-s11-ls.txt 2>&1; rc=\\$?; t1=\\$(date +%s); echo \\"rc=\\$rc dur=\\$((t1-t0)) linii=\\$(wc -l < /tmp/gg-s11-ls.txt | tr -d ' ')\\"; rm -f /tmp/gg-s11-ls.txt")
LRC=$(printf '%s' "$LS" | sed -n 's/.*rc=\\([0-9]*\\).*/\\1/p'); LDU=$(printf '%s' "$LS" | sed -n 's/.*dur=\\([0-9]*\\).*/\\1/p'); LLN=$(printf '%s' "$LS" | sed -n 's/.*linii=\\([0-9]*\\).*/\\1/p')
if [ "${LRC:-x}" = 142 ] && [ "${LDU:-0}" -ge 11 ] && [ "${LLN:-0}" -gt 0 ]; then ok "log stream viu 12 s ($LLN linii; oprit de ceas, nu de o eroare)"
else ko "log stream: ${LS:-fără răspuns} (așteptat rc=142 după 12 s, cu linii)"; fi
LSC=$(r 30 "find ~/Library/Logs/DiagnosticReports /Library/Logs/DiagnosticReports -maxdepth 1 -type f -name 'log-*.ips' -newer /tmp/gg-s11-tb 2>/dev/null | wc -l | tr -d ' '")
[ "${LSC:-x}" = 0 ] && ok "niciun raport de crash pentru log de la pornire" || ko "rapoarte de crash pentru log de la pornire: ${LSC:-?}"

''' + s[a:]
s = s.replace('~/Developer/GG-S10-D', '~/Developer/GG-S11-D').replace('/tmp/gg-s10-tb', '/tmp/gg-s11-tb').replace('/tmp/gg-s10-hm-$$', '/tmp/gg-s11-hm-$$').replace('S10-diag-$S', 'S11-diag-$S')
s = s.replace('deschide folderul Developer/GG-S10-D din', 'deschide folderul Developer/GG-S11-D din')
a = s.index('a=$(ask "AirDrop iMac → MacBook:')
s = s[:a] + r'''echo "=== pas 2a: GG-ISS-068 — AirDrop după pornire, înainte de orice transfer (MacBook pe „Toată lumea”)"
NBP=$(rs 120 "'$BS'" <<'RS'
/usr/bin/log show --start "$1" --style compact --predicate 'process == "sharingd" AND eventMessage CONTAINS "advertising request of type 16"' 2>/dev/null | grep -a -o 'bytes = 0x[0-9a-f]*' | sed 's/bytes = 0x\(....\).*/\1/' | sort | uniq -c | tr '\n' ' '
RS
)
inf "anunțul NearbyInfo al MacBook-ului de la pornire (primii 2 octeți, nr.): ${NBP:-niciunul}; dublura din 12.12 01:06 avea 4d1d/461d, fără dublură 461c/4a1c"
a=$(ask "Pe iMac deschide AirDrop (Finder → AirDrop): MacBook-ul apare O SINGURĂ dată (doar computerul, fără persoana „Alex” în plus)?")
case "$a" in d*) ok "GG-ISS-068: MacBook-ul apare o singură dată pe iMac după pornire (Alex)";; n*) ko "GG-ISS-068: dublura apare din nou pe iMac după pornire (Alex)";; *) nv "GG-ISS-068: AirDrop pe iMac după pornire";; esac
a=$(ask "Pe iPhone: Partajează (de pe o poză) → AirDrop. MacBook-ul apare O SINGURĂ dată?")
case "$a" in d*) ok "GG-ISS-068: MacBook-ul apare o singură dată pe iPhone (Alex)";; n*) ko "GG-ISS-068: dublura apare pe iPhone (Alex)";; *) nv "GG-ISS-068: AirDrop pe iPhone";; esac
a=$(ask "Pe iMac închide fereastra AirDrop, așteaptă 30 de secunde și deschide-o din nou. MacBook-ul apare tot O SINGURĂ dată?")
case "$a" in d*) ok "GG-ISS-068: tot o singură dată după redeschiderea ferestrei AirDrop (Alex)";; n*) ko "GG-ISS-068: dublura apare după redeschiderea ferestrei AirDrop (Alex)";; *) nv "GG-ISS-068: AirDrop redeschis";; esac
DG="$R/rapoarte/S11-diag-$S"; mkdir -p "$DG"; XU="$DG/xpc-usersession.txt"; BTF="$DG/bluetoothd-rpidentity.txt"
rs 300 "'$BS'" > "$XU" <<'RS'
/usr/bin/log show --start "$1" --style compact --predicate 'eventMessage CONTAINS "GG-HAO-XPC-USERSESSION" OR eventMessage CONTAINS "RPIdentity"' 2>/dev/null | grep -a -v -E ' log\[[0-9]+:' | grep -a -v '^Timestamp' | head -50000
RS
LGE=$(r 20 'stat -f %c /dev/console'); LGS=$(date -r "${LGE:-0}" '+%F %T')
grep -a ' bluetoothd\[' "$XU" > "$BTF"
NRG=$(grep -a -c 'GG-HAO-XPC-USERSESSION: com\.apple\.rapport -> user session ' "$BTF")
R1=$(grep -a -m1 'GG-HAO-XPC-USERSESSION: com\.apple\.rapport -> user session ' "$BTF" | cut -c1-23)
NFT=$(grep -a -c 'RPIdentity: fetch failed' "$BTF"); NAT=$(grep -a -c 'RPIdentity: cannot update auth tag' "$BTF")
NFL=$(awk -v w="$LGS" 'substr($0,1,19) >= w' "$BTF" | grep -a -c 'RPIdentity: fetch failed')
NFA=0; NAA=0
if [ -n "$R1" ]; then
  NFA=$(awk -v w="$R1" 'substr($0,1,23) > w' "$BTF" | grep -a -c 'RPIdentity: fetch failed')
  NAA=$(awk -v w="$R1" 'substr($0,1,23) > w' "$BTF" | grep -a -c 'RPIdentity: cannot update auth tag')
fi
inf "bluetoothd (WirelessProximity) de la pornire: login la $LGS; „RPIdentity: fetch failed” $NFT ($NFL după login), „cannot update auth tag” $NAT; com.apple.rapport cerut în sesiunea consolei: $NRG (prima ${R1:-niciuna})"
grep -a 'RPIdentity' "$BTF" | tail -4 | cut -c1-200 | sed 's/^/    /'
if [ "$NRG" -gt 0 ]; then
  ok "GG-ISS-068: bluetoothd (root) ajunge la com.apple.rapport în sesiunea consolei ($NRG, prima la ${R1:11:8})"
  [ "$NFA" = 0 ] && ok "GG-ISS-068: 0 „RPIdentity: fetch failed” după redirecționare" || ko "GG-ISS-068: $NFA „RPIdentity: fetch failed” după redirecționare"
  [ "$NAA" = 0 ] && ok "GG-ISS-068: 0 „cannot update auth tag” după redirecționare" || ko "GG-ISS-068: $NAA „cannot update auth tag” după redirecționare"
elif [ "$NFL" -gt 0 ]; then ko "GG-ISS-068: $NFL „RPIdentity: fetch failed” după login și nicio redirecționare com.apple.rapport în bluetoothd"
else nv "GG-ISS-068: bluetoothd nu a mai cerut identitatea după login (nicio redirecționare, niciun eșec după $LGS)"; fi
NUS=$(grep -a -c 'GG-HAO-XPC-USERSESSION: ' "$XU"); NLA=$(grep -a -c 'GG-HAO-XPC-USERSESSION: .* left as is ' "$XU")
inf "XPC-USERSESSION în tot sistemul de la pornire: $NUS linii (primele 16 pe proces, apoi una la 1024), tabel plin: $NLA; pe proces → serviciu:"
grep -a 'GG-HAO-XPC-USERSESSION: ' "$XU" | sed -E 's/^[^ ]+ [^ ]+ +[^ ]+ +([^[]+)\[.*GG-HAO-XPC-USERSESSION: ([^ ]+) (->|left).*/\1 → \2 \3/; s/ ->$//; s/ left$/ (lăsat, tabel plin)/' | sort | uniq -c | sort -rn | head -40 | sed 's/^/    /'
[ "$NLA" = 0 ] && ok "XPC-USERSESSION: tabelul de conexiuni nu s-a umplut în niciun proces" || inf "XPC-USERSESSION: tabelul s-a umplut de $NLA ori (conexiunile în plus rămân neschimbate): $(grep -a 'left as is' "$XU" | sed -E 's/^[^ ]+ [^ ]+ +[^ ]+ +([^[]+)\[.*/\1/' | sort | uniq -c | tr -s ' ' | tr '\n' ',')"
''' + s[a:]
rep('ok "Vremea: hărțile, precipitațiile și fundalul animat ca în S9 (Alex)"', 'ok "Vremea: hărțile, precipitațiile și fundalul animat ca în S10 (Alex)"')
rep('echo "=== pas 2b: GG-ISS-069 — GT 650M cu K1n-ul INSTALAT', 'echo "=== pas 2b: GG-ISS-069 (regresie) — GT 650M cu K1n-ul instalat')
rep('echo "=== rezumat S10: PASS $PASS / FAIL $FAIL / NOT_VERIFIED $NV"', 'echo "=== rezumat S11: PASS $PASS / FAIL $FAIL / NOT_VERIFIED $NV"')
rep('echo "GG_S10_ISS069: AIR-I16 armat', 'echo "GG_S11_ISS068: bluetoothd rapport redirecționat $NRG (prima ${R1:-niciuna}); fetch failed după redirecționare $NFA, după login $NFL, total $NFT; auth tag după $NAA, total $NAT; XPC-USERSESSION $NUS linii, tabel plin $NLA; _xpc_api_misuse ${XMM:-?}"\necho "GG_S11_ISS071: log stream ${LS:-?}"\necho "GG_S11_ISS069: AIR-I16 armat')
s = s.replace('GG_S10_ISS070:', 'GG_S11_ISS070:').replace('GG_S10_ISS053:', 'GG_S11_ISS053:')
rep('echo "GG_S10_DUPA=$V  (snapshot ${SNAP:0:8}; K1n a9e66d03; L6 $L6SHA8; r5i 68cacc08)"', 'echo "GG_S11_DUPA=$V  (snapshot ${SNAP:0:8}; libhao L9 $L9SHA8; K1n a9e66d03; r5i 68cacc08)"')
rep('for p in sharingd AirDropUIAgent ControlCenter MTLCompilerService symptomsd WindowServer loginwindow WallpaperAgent Dock Weather; do',
    'for p in sharingd AirDropUIAgent ControlCenter MTLCompilerService symptomsd WindowServer loginwindow WallpaperAgent Dock Weather bluetoothd rapportd; do')
XP = "for p in findmylocateagent searchpartyuseragent modelmanagerd logd_reporter; do"
rep(XP, r'''XM=$(rs 120 <<'RS'
n=0; m=0; u=0
for f in $(find ~/Library/Logs/DiagnosticReports /Library/Logs/DiagnosticReports -maxdepth 1 -type f -name '*.ips' -newer /tmp/gg-s11-tb 2>/dev/null); do
  n=$((n+1)); if [ -r "$f" ]; then grep -a -q -E '_xpc_api_misuse|XPC API Misuse' "$f" && { m=$((m+1)); echo "F ${f##*/}"; }; else u=$((u+1)); fi
done
echo "N $n $m $u"
RS
)
read -r _ XN XMM XMU <<< "$(printf '%s\n' "$XM" | grep '^N ' | tail -1)"
printf '%s\n' "$XM" | grep '^F ' | sed 's/^F /    _xpc_api_misuse: /'
if [ -z "${XN:-}" ]; then nv "_xpc_api_misuse: căutarea în rapoartele de crash nu a răspuns"
elif [ "$XMM" = 0 ]; then ok "0 rapoarte _xpc_api_misuse de la pornire (libxpc n-a oprit niciun proces; $XN rapoarte, $XMU necitibile fără sudo)"
else ko "$XMM rapoarte _xpc_api_misuse de la pornire (libxpc a oprit procese)"; fi
''' + XP)
rep('echo "GG_S10_DUPA r1 start', 'echo "GG_S10_DUPA r2 start')
s = s.replace('GG_S10_DUPA', 'GG_S11_DUPA')
rest = [l for l in s.split('\n')[13:] if re.search(r'S10|L6SHA8|L8|gg-s10|S9', l)]
for l in rest: print('DUPA:', l[:220])
open('GG-S11-Dupa.command', 'w', encoding='utf-8').write(s)
print('dupa', hashlib.sha256(s.encode()).hexdigest()[:8])

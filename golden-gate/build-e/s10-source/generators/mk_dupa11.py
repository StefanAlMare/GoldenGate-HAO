# mk_dupa11.py — GG-S11-Dupa din GG-S10-Dupa: libhao L8 activ, AOT refăcut pentru L8, log stream viu (GG-ISS-071), restul ca în S10 (fără sudo).
import hashlib, os, re
SRC = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'GG-S10', 'tranzactie', 'GG-S10-Dupa.command')
s = open(SRC, encoding='utf-8').read()
def rep(a, b, n=1):
    global s
    c = s.count(a); assert c == n, (a[:90], c); s = s.replace(a, b)
old_hdr = s[s.index('# GG-S10-Dupa r1'):s.index('set -u')]
new_hdr = '''# GG-S11-Dupa r1 — acceptanța S11 (libhao L8 9d6e9f36 = L6 + GG-HAO-MAINSTACK-KEEP r1, GG-ISS-071; K1n și identitatea r5i neschimbate),
# după pornirea din snapshotul S11. Fără sudo, fără parolă: nu se instalează și nu se schimbă nimic.
# Rulează pe iMac; MacBook-ul e găsit singur.
#   pas 0  ce a pornit: snapshotul S11, libhao L8, K1n, r5i și celelalte componente neschimbate
#   pas 0b modelmanagerd rămâne dezactivat (din S10; doar citire)
#   pas 1  AOT: libhao nou, hao.aot --auto reface cache-urile pentru L8 după login (aștept marcajul); pas 1b log stream viu 12 s (GG-ISS-071)
#   pas 2  (Alex) Găsire; AirDrop în ambele sensuri (SHA-256); Vremea; Control Center, Preview, Finder → Rețea
#   pas 2b GT 650M cu K1n-ul instalat: scriere/citire .i16 și MPS Bilinear/Lanczos trebuie PASS (regresie)
#   pas 3  opririle de memorie: modelmanagerd 0; findmylocateagent (informativ, GG-ISS-053)
#   pas 4  rapoarte de crash; pas 5 jurnalul (AIR-I16, garda de meniuri, ARCHIVE, PLANWORD) și colectarea
#   (MacBook-ul trebuie să fie pornit din snapshotul S11)
# Revenire libhao: GG-S11-Instalare.command --revenire (discul la iMac). Linia finală: GG_S11_DUPA=PASS|FAIL.
'''
assert old_hdr.count('\n') == new_hdr.count('\n'), (old_hdr.count('\n'), new_hdr.count('\n'))
s = s.replace(old_hdr, new_hdr)
rep('OUT="$R/rapoarte/Dupa-S10-$S.txt"', 'OUT="$R/rapoarte/Dupa-S11-$S.txt"')
rep('TXJ="$G/GG-SNAPSHOT-S10/GG-S10-tranzactie.json"', 'TXJ="$G/GG-SNAPSHOT-S11/GG-S11-tranzactie.json"')
rep('L6SHA8=1758a308; GEN="libhao c8a4caeee893309185f8d02464790787"', 'L8SHA8=9d6e9f36; GEN="libhao bd6fb2542c883bd99c8b3acd598e27f7"')
rep('CP="/tmp/gg-s10dupa-%C"', 'CP="/tmp/gg-s11dupa-%C"')
rep('nv "snapshotul nou GG-SNAPSHOT-S10 nu e înregistrat ($TXJ)"', 'nv "snapshotul nou GG-SNAPSHOT-S11 nu e înregistrat ($TXJ)"')
rep('ok "pornit din snapshotul nou S10 ${WANT:0:8}"', 'ok "pornit din snapshotul nou S11 ${WANT:0:8}"')
rep('eq /usr/lib/hao/libhao.dylib "$L6SHA8" "libhao L6 neschimbat (cu 06 GENRES-BARE, necesar; fără PLANWORD-GUARD și LOWLIMIT)"',
    'eq /usr/lib/hao/libhao.dylib "$L8SHA8" "libhao L8 activ (L6 + MAINSTACK-KEEP r1; cu 06 GENRES-BARE; fără PLANWORD-GUARD și LOWLIMIT)"')
rep('eq /usr/lib/hao/libGGKeplerFramebuffer.dylib a9e66d03 "K1n activ (K1m + AIR-I16)"', 'eq /usr/lib/hao/libGGKeplerFramebuffer.dylib a9e66d03 "K1n neschimbat (K1m + AIR-I16)"')
a = s.index('echo "=== pas 0b: modelmanagerd'); b = s.index('echo "=== pas 1: cache-urile AOT')
s = s[:a] + '''echo "=== pas 0b: modelmanagerd rămâne dezactivat (din S10; doar citire)"
DIS=$(r 30 "launchctl print-disabled system 2>/dev/null | grep -F '\\"com.apple.modelmanagerd\\"' | tr -s ' \\t' ' '")
case "$DIS" in *disabled*|*true*) ok "modelmanagerd dezactivat în domeniul system ($DIS)";; *) ko "modelmanagerd: nu apare dezactivat (${DIS:-fără intrare})";; esac
[ -z "$(r 20 'pgrep -x modelmanagerd')" ] && ok "modelmanagerd nu rulează" || ko "modelmanagerd rulează"
MMD="$BS"

''' + s[b:]
rep('echo "=== pas 1: cache-urile AOT pentru L6 (hao.aot --auto, după login)"', 'echo "=== pas 1: cache-urile AOT pentru L8 (hao.aot --auto, după login)"')
rep('hao.aot reface cache-urile pentru L6 (marcaj', 'hao.aot reface cache-urile pentru L8 (marcaj')
rep('ok "AOT refăcut pentru L6:', 'ok "AOT refăcut pentru L8:')
rep('nv "AOT pentru L6 nu s-a terminat', 'nv "AOT pentru L8 nu s-a terminat')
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
rep('ok "Vremea: hărțile, precipitațiile și fundalul animat ca în S9 (Alex)"', 'ok "Vremea: hărțile, precipitațiile și fundalul animat ca în S10 (Alex)"')
rep('echo "=== pas 2b: GG-ISS-069 — GT 650M cu K1n-ul INSTALAT', 'echo "=== pas 2b: GG-ISS-069 (regresie) — GT 650M cu K1n-ul instalat')
rep('echo "=== rezumat S10: PASS $PASS / FAIL $FAIL / NOT_VERIFIED $NV"', 'echo "=== rezumat S11: PASS $PASS / FAIL $FAIL / NOT_VERIFIED $NV"')
rep('echo "GG_S10_ISS069: AIR-I16 armat', 'echo "GG_S11_ISS071: log stream ${LS:-?}"\necho "GG_S11_ISS069: AIR-I16 armat')
s = s.replace('GG_S10_ISS070:', 'GG_S11_ISS070:').replace('GG_S10_ISS053:', 'GG_S11_ISS053:')
rep('echo "GG_S10_DUPA=$V  (snapshot ${SNAP:0:8}; K1n a9e66d03; L6 $L6SHA8; r5i 68cacc08)"', 'echo "GG_S11_DUPA=$V  (snapshot ${SNAP:0:8}; libhao L8 $L8SHA8; K1n a9e66d03; r5i 68cacc08)"')
s = s.replace('GG_S10_DUPA', 'GG_S11_DUPA')
rest = [l for l in s.split('\n')[13:] if re.search(r'S10|L6SHA8|gg-s10|S9', l)]
for l in rest: print('DUPA:', l[:220])
open('GG-S11-Dupa.command', 'w', encoding='utf-8').write(s)
print('dupa', hashlib.sha256(s.encode()).hexdigest()[:8])

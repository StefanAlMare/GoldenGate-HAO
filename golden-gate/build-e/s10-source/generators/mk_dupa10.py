# mk_dupa10.py — GG-S10-Dupa din GG-S9-Dupa: K1n activ, AIR-I16 pe GT 650M cu K1n-ul instalat, modelmanagerd dezactivat permanent (Data, sudo).
import hashlib, os
SRC = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'GG-S9', 'tranzactie', 'GG-S9-Dupa.command')
s = open(SRC, encoding='utf-8').read()
def rep(a, b, n=1):
    global s
    c = s.count(a); assert c == n, (a[:90], c); s = s.replace(a, b)
old_hdr = s[s.index('# GG-S9-Dupa r1'):s.index('set -u')]
new_hdr = '''# GG-S10-Dupa r1 — acceptanța S10 (K1n a9e66d03 = K1m + GG-KEPLER-AIR-I16 r1, GG-ISS-069; identitatea r5i și libhao L6 neschimbate) și
# dezactivarea permanentă a modelmanagerd (decizia lui Alex 11.12 22:48: Apple Intelligence nu e posibilă pe Intel), după pornirea din snapshotul S10.
# Rulează pe iMac; MacBook-ul e găsit singur. Parola MacBook-ului O DATĂ (sudo, doar pentru dezactivarea modelmanagerd, pasul 0b).
#   pas 0  ce a pornit: snapshotul S10, K1n, r5i, libhao L6 și celelalte componente neschimbate
#   pas 0b modelmanagerd: launchctl disable + bootout în domeniul system (pe Data, permanent; revenire: launchctl enable)
#   pas 1  AOT: libhao neschimbat, cache-urile L6 rămân valabile
#   pas 2  (Alex) Găsire; AirDrop în ambele sensuri (SHA-256); Vremea; Control Center, Preview, Finder → Rețea
#   pas 2b GT 650M cu K1n-ul INSTALAT: scriere/citire .i16 și MPS Bilinear/Lanczos trebuie PASS (HD 4000 martor)
#   pas 3  opririle de memorie: modelmanagerd 0 după dezactivare; findmylocateagent (informativ)
#   pas 4  rapoarte de crash; pas 5 jurnalul (AIR-I16 armat, 0 refuzuri; garda de meniuri; ARCHIVE; PLANWORD) și colectarea
#   (MacBook-ul trebuie să fie pornit din snapshotul S10; în afara dezactivării modelmanagerd nu se instalează nimic)
# Revenire K1: GG-S10-Instalare.command --revenire (discul la iMac). Linia finală: GG_S10_DUPA=PASS|FAIL.
'''
assert old_hdr.count('\n') == new_hdr.count('\n'), (old_hdr.count('\n'), new_hdr.count('\n'))
s = s.replace(old_hdr, new_hdr)
rep('OUT="$R/rapoarte/Dupa-S9-$S.txt"', 'OUT="$R/rapoarte/Dupa-S10-$S.txt"')
rep('TXJ="$G/GG-SNAPSHOT-S9/GG-S9-tranzactie.json"', 'TXJ="$G/GG-SNAPSHOT-S10/GG-S10-tranzactie.json"; I16SRC="$G/GG-S10/src/gg_kepler_i16k.m"')
rep('CP="/tmp/gg-s9dupa-%C"', 'CP="/tmp/gg-s10dupa-%C"')
rep('if [ -z "$WANT" ]; then nv "snapshotul nou GG-SNAPSHOT-S9 nu e înregistrat ($TXJ)"', 'if [ -z "$WANT" ]; then nv "snapshotul nou GG-SNAPSHOT-S10 nu e înregistrat ($TXJ)"')
rep('ok "pornit din snapshotul nou S9 ${WANT:0:8}"', 'ok "pornit din snapshotul nou S10 ${WANT:0:8}"')
rep('eq /usr/lib/hao/libGGKeplerFramebuffer.dylib a03a3876 "K1m activ (K1h + garda de meniuri)"', 'eq /usr/lib/hao/libGGKeplerFramebuffer.dylib a9e66d03 "K1n activ (K1m + AIR-I16)"')
rep('nl=$(r 30 "grep -a -c \'GG_MENUGUARD\' /usr/lib/hao/libGGKeplerFramebuffer.dylib");',
    'nl=$(r 30 "grep -a -c \'GG_KEPLER_AIR_I16\' /usr/lib/hao/libGGKeplerFramebuffer.dylib"); [ "${nl:-0}" -ge 1 ] && ok "AIR-I16 e în K1-ul pornit" || ko "GG_KEPLER_AIR_I16 lipsește din K1-ul pornit"\nnl=$(r 30 "grep -a -c \'GG_MENUGUARD\' /usr/lib/hao/libGGKeplerFramebuffer.dylib");')
# pas 0b: modelmanagerd
a = s.index('echo "=== pas 1: cache-urile AOT')
s = s[:a] + '''echo "=== pas 0b: modelmanagerd — dezactivare permanentă (decizia lui Alex; Apple Intelligence nu e posibilă pe Intel)"
printf '  Parola MacBook-ului (sudo, o dată; nu se afișează și nu se salvează): ' > /dev/tty
PW=""; SOK=0
for n in 1 2 3; do IFS= read -r -s PW < /dev/tty; echo > /dev/tty
  printf '%s\\n' "$PW" | perl -e 'alarm 60; exec @ARGV' "${SSH[@]}" "sudo -S -p '' -k -v" > /dev/null 2>&1 && { SOK=1; break; }; echo "  sudo a refuzat (încercarea $n)"; done
if [ $SOK = 1 ]; then
  MMK0=$(r 120 "log show --last 2m --style compact --predicate 'process == \\"kernel\\" AND eventMessage CONTAINS \\"[modelmanagerd]\\"' 2>/dev/null | grep -a -c killing_specific_process")
  printf '%s\\n' "$PW" | perl -e 'alarm 60; exec @ARGV' "${SSH[@]}" "sudo -S -p '' sh -c 'launchctl disable system/com.apple.modelmanagerd; launchctl bootout system/com.apple.modelmanagerd 2>/dev/null; true'" > /dev/null 2>&1
  PW=""
  DIS=$(r 30 "launchctl print-disabled system 2>/dev/null | grep -F '\\"com.apple.modelmanagerd\\"' | tr -s ' \\t' ' '")
  case "$DIS" in *disabled*|*true*) ok "modelmanagerd dezactivat permanent în domeniul system ($DIS)";; *) ko "modelmanagerd: nu apare dezactivat (${DIS:-fără intrare})";; esac
  MMD=$(date '+%F %T'); sleep 20
  [ -z "$(r 20 'pgrep -x modelmanagerd')" ] && ok "modelmanagerd nu mai rulează (20 s după dezactivare; în ultimele 2 min dinainte: $MMK0 opriri)" || ko "modelmanagerd încă rulează după dezactivare"
else PW=""; MMD=""; nv "modelmanagerd: sudo indisponibil, nedezactivat"; fi

''' + s[a:]
rep('r 20 "touch -t \\$(date -r ${BOOT:-0} +%Y%m%d%H%M.%S) /tmp/gg-s9-tb" >/dev/null', 'r 20 "touch -t \\$(date -r ${BOOT:-0} +%Y%m%d%H%M.%S) /tmp/gg-s10-tb" >/dev/null')
s = s.replace('~/Developer/GG-S9-D', '~/Developer/GG-S10-D').replace('/tmp/gg-s9-tb', '/tmp/gg-s10-tb').replace('/tmp/gg-s9-hm-$$', '/tmp/gg-s10-hm-$$').replace('S9-diag-$S', 'S10-diag-$S')
rep('ok "Vremea: hărțile, precipitațiile și fundalul animat ca în S8 (Alex)"', 'ok "Vremea: hărțile, precipitațiile și fundalul animat ca în S9 (Alex)"')
# pas 2b
a = s.index('echo "=== pas 3: GG-ISS-053/071')
s = s[:a] + '''echo "=== pas 2b: GG-ISS-069 — GT 650M cu K1n-ul INSTALAT (proba încarcă /usr/lib/hao/libGGKeplerFramebuffer.dylib, ≤3 min)"
r 20 'mkdir -p ~/Developer/GG-S10-D/i16' >/dev/null
"${SSH[@]}" 'cat > ~/Developer/GG-S10-D/i16/t.m' < "$I16SRC"
b=$(r 240 'cd ~/Developer/GG-S10-D/i16 && xcrun clang -arch x86_64 -fobjc-arc -O1 t.m -framework Foundation -framework Metal -framework MetalPerformanceShaders -o t > b.log 2>&1 && codesign -f -s - t >/dev/null 2>&1 && echo ok || head -3 b.log')
if [ "$b" = ok ]; then
  lst=$(r 60 'cd ~/Developer/GG-S10-D/i16 && GG_KEPLER_DISABLE=1 ./t list'); printf '%s\\n' "$lst" | sed 's/^/  /'
  for i in $(printf '%s\\n' "$lst" | sed -n 's/^GPU \\([0-9]*\\) .*/\\1/p'); do
    gn=$(printf '%s\\n' "$lst" | sed -n "s/^GPU $i \\(.*\\) lowPower.*/\\1/p")
    for t in w32 w16 r16 mpsb mpsl; do
      o=$(r 120 "cd ~/Developer/GG-S10-D/i16 && GG_KEPLER_DISABLE=1 GG_K1N=/usr/lib/hao/libGGKeplerFramebuffer.dylib perl -e 'alarm 90; exec @ARGV' ./t $t $i 2>/dev/null; echo rc=\\$?")
      l=$(printf '%s\\n' "$o" | grep -a '^REZULTAT' | head -1)
      case "$l" in "REZULTAT $t PASS"*) ok "$gn $t: ${l#REZULTAT }";; *) ko "$gn $t: ${l:-fără rezultat} $(printf '%s' "$o" | grep -a -E '^(K1N|rc=)' | tr '\\n' ' ')";; esac
    done
  done
else nv "GG-ISS-069: proba nu se construiește pe MacBook: $b"; fi

''' + s[a:]
# pas 3: modelmanagerd după dezactivare
rep('inf "findmylocateagent: $KF opriri de la pornire ($((KF-KFW)) înainte de sfârșitul AOT, când rula fără cache); modelmanagerd: $KMM de la pornire, $KMW în fereastră"',
    '''inf "findmylocateagent: $KF opriri de la pornire ($((KF-KFW)) înainte de sfârșitul AOT, când rula fără cache); modelmanagerd: $KMM de la pornire, $KMW în fereastră"
if [ -n "$MMD" ]; then KMD=$(grep -a 'killing_specific_process' "$KM" | awk -v w="$MMD" 'substr($0,1,19) >= w' | grep -a -c '\\[modelmanagerd\\]')
  [ "$KMD" = 0 ] && ok "modelmanagerd: 0 opriri de memorie după dezactivare ($MMD)" || ko "modelmanagerd: $KMD opriri după dezactivare"; fi''')
# pas 5: AIR-I16
rep('''rs 300 "'$BS'" > "$DG/texview.txt" <<'RS\'''', '''rs 300 "'$BS'" > "$DG/air-i16.txt" <<'RS'
log show --start "$1" --style compact --predicate 'eventMessage CONTAINS "GG_KEPLER_AIR_I16"' 2>/dev/null | grep -a -v -E ' log\\[[0-9]+:' | grep -a 'GG_KEPLER_AIR_I16' | head -5000
RS
nia=$(grep -a -c 'GG_KEPLER_AIR_I16 armed r1' "$DG/air-i16.txt"); nil=$(grep -a -c 'GG_KEPLER_AIR_I16 r1 legalized' "$DG/air-i16.txt"); nir=$(grep -a -c 'GG_KEPLER_AIR_I16 r1 refused' "$DG/air-i16.txt")
[ "$nia" -gt 0 ] && ok "AIR-I16 armat în $nia procese de la pornire" || ko "AIR-I16: nicio linie „armed r1” în jurnal (K1n nu s-a armat în procesele GUI)"
[ "$nir" = 0 ] && ok "AIR-I16: 0 funcții refuzate de la pornire ($nil legalizate)" || ko "AIR-I16: $nir funcții refuzate ($nil legalizate): $(grep -a -m3 'GG_KEPLER_AIR_I16 r1 refused' "$DG/air-i16.txt" | cut -c1-200 | tr '\\n' ' ')"
rs 300 "'$BS'" > "$DG/texview.txt" <<'RS\'''')
rep('inf "TEXVIEW (pentru S9, doar citire):', 'inf "TEXVIEW (doar citire):')
rep('echo "=== rezumat S9: PASS $PASS / FAIL $FAIL / NOT_VERIFIED $NV"', 'echo "=== rezumat S10: PASS $PASS / FAIL $FAIL / NOT_VERIFIED $NV"')
rep('echo "GG_S9_ISS070: menu action eșuate $nm; intervenții gardă $ngc (renunțări $ngg); ARCHIVE r5i $nr5; GG_S9_ISS053: findmylocateagent opriri $KFW după AOT, $KF de la pornire; modelmanagerd $KMW după AOT, $KMM de la pornire"',
    'echo "GG_S10_ISS069: AIR-I16 armat $nia, legalizate $nil, refuzate $nir; GG_S10_ISS070: menu action eșuate $nm, intervenții $ngc; GG_S10_ISS053: findmylocateagent $KFW după AOT; modelmanagerd după dezactivare ${KMD:-?}"')
rep('echo "GG_S9_DUPA=$V  (snapshot ${SNAP:0:8}; K1m a03a3876; L6 $L6SHA8; r5i 68cacc08)"', 'echo "GG_S10_DUPA=$V  (snapshot ${SNAP:0:8}; K1n a9e66d03; L6 $L6SHA8; r5i 68cacc08)"')
s = s.replace('GG_S9_DUPA', 'GG_S10_DUPA')
s = s.replace('deschide folderul Developer/GG-S9-D din', 'deschide folderul Developer/GG-S10-D din')
s = s.replace('(informativ în S9; findmylocateagent și modelmanagerd)', '(findmylocateagent informativ; modelmanagerd trebuie 0 după dezactivare)')
s = s.replace('s = s.replace', 's = s.replace')
import re
rest = [l for l in s.split('\n')[12:] if re.search(r'S9|K1m|a03a3876|gg-s9', l)]
for l in rest: print('DUPA:', l[:200])
open('GG-S10-Dupa.command', 'w', encoding='utf-8').write(s)
print('dupa', hashlib.sha256(s.encode()).hexdigest()[:8])

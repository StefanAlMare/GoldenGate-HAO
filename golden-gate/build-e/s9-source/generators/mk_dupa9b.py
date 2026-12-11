# mk_dupa9b.py — GG-S9-Dupa.command din GG-S8-Dupa r3, varianta fără libhao nou (06 GENRES-BARE necesar). Folosire: python3 mk_dupa9b.py R5I_SHA
import sys, os
R5I = sys.argv[1]
K1M8 = 'a03a3876'
SRC = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'GG-ISS070', 'S8', 'GG-S8-Dupa.command')
s = open(SRC, encoding='utf-8').read()
def rep(a, b, n=1):
    global s
    c = s.count(a); assert c == n, (a[:90], c); s = s.replace(a, b)
old_hdr = s[s.index('# GG-S8-Dupa r3'):s.index('set -u')]
new_hdr = f'''# GG-S9-Dupa r1 — acceptanța S9 (K1m {K1M8} = K1h + garda de meniuri GG-ISS-070; libhao L6 1758a308 neschimbat, 06 necesar; identitatea
# r5i {R5I[:8]} fără copia ARCHIVE), după pornirea MacBook-ului din snapshotul nou GG-SNAPSHOT-S9. Acceptanță DIFERENȚIALĂ, fără reproduceri manuale.
# Rulează pe iMac; MacBook-ul e găsit singur (GG-RETEA/gg-macbook.sh). Parola MacBook-ului: doar pentru SSH, dacă o cere; fără sudo.
#   pas 0  ce a pornit: snapshotul S9, K1m, r5i (fără copia ARCHIVE), libhao L6 cu 06 și celelalte componente neschimbate
#          plus, doar citire, identitatea plăcii Wi-Fi/Bluetooth și a driverului SimpleBCM încărcat (pentru profilul MBP91; EFI nu se citește)
#   pas 1  AOT: libhao neschimbat, cache-urile L6 rămân valabile (marcajul auto-aot.done = generația L6, fără refacere)
#   pas 2  (Alex) Găsire; AirDrop iMac → MacBook ȘI MacBook → iMac (SHA-256); Vremea; Control Center, Preview, Finder → Rețea
#          (meniurile NU se mai probează manual: ISS-070 se judecă din jurnal — garda armată în Finder, 0 meniuri agățate)
#   pas 3  GG-ISS-053/071 (informativ): opririle kernelului pe procese (findmylocateagent, modelmanagerd), de la pornire și după AOT
#   pas 4  rapoarte de crash de la pornire
#   pas 5  jurnalul: GG_MENUGUARD (armată, intervenții cu dovezi), „Failed to trigger menu action”, GG_E_R5I_ARCHIVE = 0, garda ARCHIVE a adaptorului activă
# Revenire: GG-S9-Instalare.command --revenire (discul la iMac). Linia finală: GG_S9_DUPA=PASS|FAIL (FAIL dacă orice pas are FAIL).
'''
s = s.replace(old_hdr, new_hdr)
rep('TXJ="$G/GG-SNAPSHOT-S8/GG-S8-tranzactie.json"; L6SHA8=1758a308; GEN="libhao c8a4caeee893309185f8d02464790787";',
    'TXJ="$G/GG-SNAPSHOT-S9/GG-S9-tranzactie.json"; L6SHA8=1758a308; GEN="libhao c8a4caeee893309185f8d02464790787";')
s = s.replace('Dupa-S8-', 'Dupa-S9-').replace('GG_S8_DUPA', 'GG_S9_DUPA').replace('gg-s8dupa', 'gg-s9dupa').replace('GG-S8-D', 'GG-S9-D').replace('gg-s8-tb', 'gg-s9-tb').replace('S8-diag-', 'S9-diag-')
rep('nv "snapshotul nou GG-SNAPSHOT-S8 nu e înregistrat ($TXJ)"', 'nv "snapshotul nou GG-SNAPSHOT-S9 nu e înregistrat ($TXJ)"')
rep('ok "pornit din snapshotul nou S8 ${WANT:0:8}"', 'ok "pornit din snapshotul nou S9 ${WANT:0:8}"')
rep('eq /usr/lib/hao/libhao.dylib "$L6SHA8" "libhao L6 activ (STACKWORDS r5, fără PLANWORD-GUARD și LOWLIMIT)"', 'eq /usr/lib/hao/libhao.dylib "$L6SHA8" "libhao L6 neschimbat (cu 06 GENRES-BARE, necesar; fără PLANWORD-GUARD și LOWLIMIT)"')
rep('eq /usr/lib/hao/libGGKeplerFramebuffer.dylib d879e3c6 "K1h neschimbat"', f'eq /usr/lib/hao/libGGKeplerFramebuffer.dylib {K1M8} "K1m activ (K1h + garda de meniuri)"')
rep('eq /usr/lib/hao/libhao_identity.dylib 3e5e48fd "identitatea r5h neschimbată"', f'eq /usr/lib/hao/libhao_identity.dylib {R5I[:8]} "identitatea r5i activă (fără copia ARCHIVE)"')
a = s.index('for m in GG_HAO_PLANWORD GG_HAO_LOWLIMIT; do'); b = s.index('\n', a)
s = s[:a] + '''for m in GG_HAO_PLANWORD GG_HAO_LOWLIMIT; do nl=$(r 30 "grep -a -c '$m' /usr/lib/hao/libhao.dylib"); [ "${nl:-x}" = 0 ] && ok "$m nu e în libhao-ul pornit" || ko "$m: ${nl:-?} potriviri în libhao-ul pornit (trebuia 0)"; done
nl=$(r 30 "grep -a -c '_hao_swift_genres_bare_demangled' /usr/lib/hao/libhao.dylib"); [ "${nl:-0}" -ge 1 ] && ok "06 GENRES-BARE e în libhao-ul pornit (necesar)" || ko "06 GENRES-BARE lipsește din libhao-ul pornit"
nl=$(r 30 "grep -a -c 'GG_E_R2_ARCHIVE' /usr/lib/hao/libhao_identity.dylib"); [ "${nl:-x}" = 0 ] && ok "copia gărzii ARCHIVE nu e în identitatea pornită" || ko "identitatea pornită conține încă GG_E_R2_ARCHIVE (${nl:-?})"
nl=$(r 30 "grep -a -c 'GG_MENUGUARD' /usr/lib/hao/libGGKeplerFramebuffer.dylib"); [ "${nl:-0}" -ge 1 ] && ok "garda de meniuri e în K1-ul pornit" || ko "GG_MENUGUARD lipsește din K1-ul pornit"''' + s[b:]
# pas 2: fără proba manuală a meniurilor; AirDrop în ambele sensuri
a = s.index('a=$(ask "Meniurile Finder:'); b = s.index('a=$(ask "Pe MacBook deschide aplicația Găsire')
s = s[:a] + s[b:]
a = s.index('a=$(ask "Vremea pe MacBook:')
s = s[:a] + '''FM="GG-AirDrop-MacBook-$S.bin"
r 30 "head -c 3145728 /dev/urandom > ~/Developer/GG-S9-D/$FM; shasum -a 256 ~/Developer/GG-S9-D/$FM | cut -c1-64" > /tmp/gg-s9-hm-$$.txt; HM=$(head -1 /tmp/gg-s9-hm-$$.txt); rm -f /tmp/gg-s9-hm-$$.txt
if [ -n "$HM" ]; then
  a=$(ask "AirDrop MacBook → iMac: pe MacBook, în Finder deschide folderul Developer/GG-S9-D din dosarul tău, clic dreapta pe $FM → Partajează → AirDrop → iMac-ul; pe iMac acceptă. A ajuns pe iMac?")
  case "$a" in
    d*) GM=""; for i in 1 2 3 4 5 6 7 8 9 10; do GM=$(shasum -a 256 "$HOME/Downloads/$FM" 2>/dev/null | cut -c1-64); [ -n "$GM" ] && break; sleep 3; done
        if [ -z "$GM" ]; then ko "AirDrop MacBook → iMac: $FM nu e în Descărcări pe iMac"
        elif [ "$GM" = "$HM" ]; then ok "AirDrop MacBook → iMac: fișierul a ajuns întreg (SHA-256 identic ${HM:0:16})"
        else ko "AirDrop MacBook → iMac: fișierul a ajuns diferit (${GM:0:16} ≠ ${HM:0:16})"; fi;;
    n*) ko "AirDrop MacBook → iMac: fișierul nu a ajuns (Alex)";;
    *) nv "AirDrop MacBook → iMac";;
  esac
else nv "AirDrop MacBook → iMac: nu am putut crea fișierul de probă pe MacBook"; fi
''' + s[a:]
rep('ok "Vremea: hărțile, precipitațiile și fundalul animat ca în S7 (Alex)"', 'ok "Vremea: hărțile, precipitațiile și fundalul animat ca în S8 (Alex)"')
rep('echo "=== pas 3: GG-ISS-053 — opririle kernelului la limita de memorie (informativ în S8)"', 'echo "=== pas 3: GG-ISS-053/071 — opririle kernelului la limita de memorie (informativ în S9; findmylocateagent și modelmanagerd)"')
rep('echo "  opriri de la pornire, pe procese (S6: findmylocateagent 33 în 56 min, modelmanagerd 1):"', 'echo "  opriri de la pornire, pe procese (S8: findmylocateagent 37, modelmanagerd 380 din care 377 după AOT):"')
# pas 5
rep('echo "=== pas 5: jurnalul (PLANWORD, meniuri, STACKWORDS, K1h, CPUGUARD) și colectarea"', 'echo "=== pas 5: jurnalul (garda de meniuri, meniuri, ARCHIVE, PLANWORD, STACKWORDS, K1, CPUGUARD) și colectarea"')
rep('''else ko "PLANWORD: r1 $n1, r2 $n2 linii de la pornire (în L6 trebuia 0)"; fi''', '''else ko "PLANWORD: r1 $n1, r2 $n2 linii de la pornire (trebuia 0)"; fi''')
a = s.index('[ "$nm" = 0 ] && ok "GG-ISS-070: 0'); b = s.index('\n', a)
s = s[:a] + '''rs 300 "'$BS'" > "$DG/garda-meniuri.txt" <<'RS'
log show --start "$1" --style compact --predicate 'eventMessage CONTAINS "GG_MENUGUARD"' 2>/dev/null | grep -a -v -E ' log\\[[0-9]+:' | grep -a 'GG_MENUGUARD' | head -5000
RS
GMF="$DG/garda-meniuri.txt"; FP=$(r 20 'pgrep -x Finder | head -1')
nga=$(grep -a -c 'GG_MENUGUARD armed r1' "$GMF"); ngc=$(grep -a -c 'GG_MENUGUARD cancel step=1' "$GMF"); ng2=$(grep -a -c 'GG_MENUGUARD cancel step=2' "$GMF"); ngg=$(grep -a -c 'GG_MENUGUARD give_up' "$GMF")
inf "garda de meniuri: armată în $nga procese; procese: $(grep -a 'GG_MENUGUARD armed r1' "$GMF" | grep -a -o -E '[A-Za-z0-9_. -]+\\[[0-9]+:' | sed 's/\\[.*//' | sort -u | head -20 | tr '\\n' ',')"
grep -a 'GG_MENUGUARD armed r1' "$GMF" | grep -a -q -E "pid=$FP( |$)|Finder\\[" && ok "garda de meniuri armată în Finder (pid ${FP:-?}, bucla de meniu agățată: $(grep -a 'GG_MENUGUARD armed r1' "$GMF" | grep -a -E "pid=$FP( |$)|Finder\\[" | grep -a -o 'loop=[01]' | head -1))" || ko "garda de meniuri nu apare armată în Finder (pid ${FP:-?})"
grep -a -q 'GG_MENUGUARD first_visible' "$GMF" && inf "garda vede meniurile reale: $(grep -a 'GG_MENUGUARD first_visible' "$GMF" | head -1 | grep -a -o -E '[A-Za-z0-9_. -]+\\[[0-9]+:|after_ms=[0-9]+|L101' | tr '\\n' ' ')"
if [ "$nm" = 0 ] && [ "$ngc" = 0 ]; then ok "GG-ISS-070: 0 „Failed to trigger menu action” și 0 intervenții ale gărzii de la pornire"
elif [ "$ngc" -gt 0 ] && [ "$ngg" = 0 ]; then inf "GG-ISS-070: defectul a apărut și garda l-a închis de $ngc ori (pas 2: $ng2); „Failed to trigger”: $nm; dovezile (ferestre WindowServer + AppKit) în $GMF"
  ok "GG-ISS-070: nicio sesiune de meniu rămasă agățată (renunțări 0)"
else ko "GG-ISS-070: $nm „Failed to trigger menu action”, intervenții $ngc, renunțări $ngg (primul eșec: $(grep -a -m1 'Failed to trigger menu action' "$DG/meniuri.txt" | cut -c1-23))"; fi''' + s[b:]
a = s.index('rs 300 "\'$BS\'" > "$DG/arhiva-garda.txt" <<\'RS\'')
b = s.index('rs 120 "\'$W0S\'" > "$DG/findmy-fereastra.txt"')
s = s[:a] + '''rs 300 "'$BS'" > "$DG/arhiva-garda.txt" <<'RS'
log show --start "$1" --style compact --predicate 'eventMessage CONTAINS "GG_E_R2_ARCHIVE" OR eventMessage CONTAINS "GG_E_R5I_ARCHIVE"' 2>/dev/null | grep -a -v -E ' log\\[[0-9]+:' | grep -a -E 'GG_E_R2_ARCHIVE|GG_E_R5I_ARCHIVE' | head -3000
RS
naa=$(grep -a -c 'GG_E_R2_ARCHIVE' "$DG/arhiva-garda.txt"); nai=$(grep -a -c '(libhao_identity.dylib).*GG_E_R2_ARCHIVE' "$DG/arhiva-garda.txt"); nr5=$(grep -a -c 'GG_E_R5I_ARCHIVE' "$DG/arhiva-garda.txt")
[ "$nr5" = 0 ] && ok "ARCHIVE (acceptanța diferențială r5i): 0 linii GG_E_R5I_ARCHIVE — garda adaptorului confirmată peste tot, niciun provider neadmis" \\
  || ko "ARCHIVE: $nr5 linii GG_E_R5I_ARCHIVE (garda adaptorului neconfirmată sau provider neadmis): $(grep -a 'GG_E_R5I_ARCHIVE' "$DG/arhiva-garda.txt" | grep -a -o -E '[A-Za-z0-9_. -]+\\[[0-9]+:|unconfirmed variant=[0-9]+|provider_not_admitted' | sort | uniq -c | head -6 | tr -s ' ' | tr '\\n' ',')"
[ "$nai" = 0 ] && ok "ARCHIVE: 0 linii din copia identității (scoasă)" || ko "ARCHIVE: $nai linii din copia identității (trebuia 0)"
[ "$naa" -gt 0 ] && ok "ARCHIVE: garda adaptorului activă ($naa linii GG_E_R2_ARCHIVE de la pornire)" || inf "ARCHIVE: nicio linie GG_E_R2_ARCHIVE de la pornire (nicio aplicație n-a folosit încă arhive Metal)"
''' + s[b:]
rep('r 20 "mkdir -p ~/Developer/GG-S9-D; mv ~/Downloads/$FI ~/Developer/GG-S9-D/ 2>/dev/null; rm -rf ~/Developer/GG-S9-D; rm -f /tmp/gg-s9-tb" >/dev/null',
    'r 20 "mkdir -p ~/Developer/GG-S9-D; mv ~/Downloads/$FI ~/Developer/GG-S9-D/ 2>/dev/null; rm -rf ~/Developer/GG-S9-D; rm -f /tmp/gg-s9-tb" >/dev/null\nmv "$HOME/Downloads/${FM:-niciunul}" "$DG/" 2>/dev/null')
rep('echo "=== rezumat S8: PASS $PASS / FAIL $FAIL / NOT_VERIFIED $NV"', 'echo "=== rezumat S9: PASS $PASS / FAIL $FAIL / NOT_VERIFIED $NV"')
rep('echo "GG_S8_ISS070: menu action eșuate $nm; PLANWORD $((n1+n2)); GG_S8_ISS053: findmylocateagent opriri $KFW după AOT, $KF de la pornire"',
    'echo "GG_S9_ISS070: menu action eșuate $nm; intervenții gardă $ngc (renunțări $ngg); ARCHIVE r5i $nr5; GG_S9_ISS053: findmylocateagent opriri $KFW după AOT, $KF de la pornire; modelmanagerd $KMW după AOT, $KMM de la pornire"')
rep('echo "GG_S9_DUPA=$V  (snapshot ${SNAP:0:8}; L6 $L6SHA8)"', f'echo "GG_S9_DUPA=$V  (snapshot ${{SNAP:0:8}}; K1m {K1M8}; L6 $L6SHA8; r5i {R5I[:8]})"')
s = s.replace('GG_S9_DUPA r3 start', 'GG_S9_DUPA r1 start')
left = [l for l in s.split('\n')[14:] if ('S8' in l or 'L7' in l) and 'S8:' not in l and 'ca în S8' not in l]
for l in left: print('RAMAS:', l[:160])
open('GG-S9-Dupa.command', 'w', encoding='utf-8').write(s)
print('ok')

#!/usr/bin/env python3
# mkdupa18.py r2 (15.12.2026 11:20; r1 04:47) — generează GG-S18-Dupa.command (acceptanța S18, automată, doar citire) din GG-S17-Dupa r2 0228332d (PASS 38/0/0 pe S17).
# Ce e nou față de S17: libhao L13 și K1q pe disc; clasificatorul r3 (numele <uuid>-<guest_id>.aot); VoiceOver Utility (GG-ISS-080) cu ambele copii
#   valabile; garda de meniuri r3 armată în Finder (GG-ISS-070, comutatorul K1q onorat), refacerile legăturii și renunțările; bugetul de cod (34);
#   memoria findmylocateagent față de S17 (media 20 593 KB din 11 opriri, Dupa-S17-20261215-022617). Fereastra istorică S16 01:05–01:30 (pasul 2c) iese.
# Folosire: python3 mkdupa18.py <GG-S17-Dupa.command> <L13-candidat.txt> <numele raportului L13-Construire-….txt> <ieșire GG-S18-Dupa.command>
#          [<numele raportului L13-DSC2-….txt>]   (r2: când criteriul DSC al L13 vine din GG-L13-DSC2; se schimbă doar comentariul de proveniență)
import hashlib, re, sys, time, os
SRC, CAND, LRNAME, DST = sys.argv[1:5]; D2NAME = sys.argv[5] if len(sys.argv) > 5 else ''
b = open(SRC, 'rb').read(); assert hashlib.sha256(b).hexdigest() == '0228332d44713dc46f8392497535cf267cebd0eacced5e891b4e365b5a0d5089', 'baza nu e GG-S17-Dupa r2 0228332d'
kv = dict(l.split('=', 1) for l in open(CAND, encoding='utf-8').read().splitlines() if '=' in l)
LSHA = kv['GG_L13_LIBHAO_SHA256'].strip(); LU = kv['GG_L13_LIBHAO_UUID'].strip().upper()
assert re.fullmatch(r'[0-9a-f]{64}', LSHA) and re.fullmatch(r'[0-9A-F]{8}(-[0-9A-F]{4}){3}-[0-9A-F]{12}', LU) and LU != '43C31318-2AC6-3590-9B55-A02C5EF267EE'
assert re.fullmatch(r'L13-Construire-\d{8}-\d{6}\.txt', LRNAME), LRNAME
assert not D2NAME or re.fullmatch(r'L13-DSC2-\d{8}-\d{6}\.txt', D2NAME), D2NAME
LPROV = ('GG_L13_VERDICT=PASS (%s)' % LRNAME) if not D2NAME else ('GG-L13-Construire cu un singur FAIL = criteriul DSC vechi (%s); GG-L13-DSC2 PASS (%s)' % (LRNAME, D2NAME))
GEN = LU.replace('-', '').lower()
VO = 'd91748a9fec03379a2e744c359677a93'; CLSHA = '9b120e96b30f8596ea68f9d8973332516e29280f32d9c9983e8bf14973d4997b'
FMS17 = 20593; FMPRAG = FMS17 - 2048
ORA = os.environ.get('GG_ORA') or time.strftime('%H:%M')

class T:
    def __init__(s, txt): s.s = txt; s.ph = {}; s.k = 0
    def prot(s, old, new, count=1):
        c = s.s.count(old); assert c == count, 'înlocuire: așteptat %d, găsit %d: %r' % (count, c, old[:100])
        s.k += 1; key = '\x00P%d\x00' % s.k; s.ph[key] = new; s.s = s.s.replace(old, key)
    def pline(s, prefix, new):
        L = [l for l in s.s.split('\n') if l.startswith(prefix)]
        assert len(L) == 1, 'linia %r: găsite %d' % (prefix, len(L)); s.prot(L[0], new)
    def shift(s, MAP):
        keys = sorted(MAP, key=len, reverse=True)
        pat = re.compile(r'(?<![0-9])(' + '|'.join(keys) + r')(?![0-9])')
        n = len(pat.findall(s.s)); s.s = pat.sub(lambda m: MAP[m.group(1)], s.s); return n
    def done(s):
        for k, v in s.ph.items(): s.s = s.s.replace(k, v)
        assert '\x00' not in s.s; return s.s

t = T(b.decode('utf-8'))
L = t.s.split('\n'); assert L[1].startswith('# GG-S17-Dupa r2') and L[16] == 'set -u', (L[1][:30], L[16])
t.s = '\n'.join(L[16:])
HEAD = f'''#!/bin/bash
# GG-S18-Dupa r1 (15.12.2026 {ORA}) — acceptanța S18 (libhao L13 {LSHA[:8]} = L12 + 34 CODE-BUDGET, 35 AOT-GUEST-INDEX r2, 36 USD-TABLES-RELEASE,
#   37 AOT-NAME-GUESTID; K1q 288fa158 = K1o + garda de meniuri r3; cache-urile AOT v11 ale L13, inclusiv numele <uuid>-<guest_id>), după pornirea
#   din snapshotul S18 și câteva ore de folosire normală. DOAR CITIRE, fără sudo, fără întrebări (doar parola SSH o dată); nu schimbă nimic în sistemul
#   MacBook-ului (verdictul HAO lucrează într-un dosar temporar ~/Developer/GG-S18D, șters la sfârșit). Derivată din GG-S17-Dupa r2 0228332d prin mkdupa18.py.
# Credit: KGP / HAO-X299 (kgp-macPro/HAO-X299 @ 5f82c2ee, patch 0004); lythka / HAO și contributorii.
#   pas 0   ce a pornit: snapshotul S18 din GG-S18-tranzactie.json; libhao L13 pe disc și folosit de sharingd; K1q pe disc; identitatea r5j, garda AVC r2,
#           avconferenced, ingress, OBJC-GAP, symptomsd, lansatorul neschimbate; cache-ul Cryptex 72C64D87 neatins
#   pas 0a  usr/lib/hao/aot = manifestul S18 (sha256 fiecare fișier, și numele <uuid>-<guest_id>); pas 0c verdictul HAO L13 (clasificatorul r3): toate
#           valabile, VoiceOver Utility ({VO[:8]}) cu ambele copii valabile, fiecare cu cache-ul ei (GG-ISS-080), 0 nume greșite
#   pas 0d  garda G6 a arhivelor Metal (în K1q): ADMISSION r1 mask=0x3f; pas 0e marcajul --auto (informativ); pas 0b modelmanagerd dezactivat
#   pas 1–3 jurnalul și căderile de la pornire (boot-arg-ul, GG-ISS-053, GG-ISS-063, PLANWORD/STACKWORDS, procesele de bază); pas 2b refuzuri sandbox
#   pas 2c  bugetul de cod HAO (34): procesele care au oprit traducerea nouă lângă limita lor de memorie (informativ)
#   meniul  GG-ISS-070: garda r3 armată în Finder (comutatorul K1q onorat); intervenții, refaceri ale legăturii, renunțări (PASS: 0 renunțări)
#   memorie GG-ISS-053: findmylocateagent la oprirea jetsam față de S17 (L12: media 20,1 MB din 11 opriri în 22 min, Dupa-S17-20261215-022617; limita 15 MB).
#           PASS: media cu cel puțin 2 MB sub S17 (≤ 18,1 MB), sau nicio oprire cu procesul pornit. Ținta finală: nicio oprire.
# Linii finale: GG_DUPA18_AOT, _HAO, _VOICEOVER, _K1Q, _MENIU, _BUGET, _MEMORIE, _SANDBOX, _BOOTARG, _ISS053, _JETSAM, _CADERI, _ISS063, _ISS070; GG_S18_DUPA=PASS|FAIL.
# Raport: ~/Desktop/Golden/GG-ETAPA2/rapoarte/Dupa-S18-<ora>.txt (+ dosar). Revenire: GG-S18-Instalare.command --revenire (discul la iMac) sau pornire din S17 A2783EA0.'''

# variabilele
t.pline('L12=ddf1cae9; GEN12=', f'L13={LSHA[:8]}; GEN13={GEN}; K1Q=288fa158   # {LPROV}; GG_K1Q_CONSTRUIRE=PASS (K1q-Construire-20261215-033207.txt)\n'
        f'VO={VO}   # VoiceOver Utility: două programe cu același LC_UUID (GG-ISS-080)')
t.pline('CL="$G/GG-S16/unelte/gg-aot-clasificare.pl"', f'CL="$G/GG-S18/unelte/gg-aot-clasificare.pl"; CLSHA={CLSHA}   # clasificatorul r3 (recunoaște și <uuid>-<guest_id>.aot)')
t.pline('FMS16=32768; FMPRAG=28672', f'FMS17={FMS17}; FMPRAG={FMPRAG}   # KB: findmylocateagent la oprirea jetsam în S17 (media din 11 opriri) și pragul S18 (cu 2 MB mai puțin)')
t.prot('VK1O="?"; VMEM="?"; VSB="?"; VM16="?"', 'VK1Q="?"; VMEM="?"; VSB="?"; VBU="?"; VVO="?"; VMEN="?"')
t.pline('  echo "GG_DUPA17_AOT=', '  echo "GG_DUPA18_AOT=${VAOT}"; echo "GG_DUPA18_HAO=${VHAO}"; echo "GG_DUPA18_VOICEOVER=${VVO}"; echo "GG_DUPA18_K1Q=${VK1Q}"; echo "GG_DUPA18_MENIU=${VMEN}"; echo "GG_DUPA18_BUGET=${VBU}"; echo "GG_DUPA18_MEMORIE=${VMEM}"; echo "GG_DUPA18_SANDBOX=${VSB}"')
t.prot('echo "GG_S17_DUPA r2 start', 'echo "GG_S18_DUPA r1 start')
# ce nu trebuie să ruleze în paralel
t.prot("GG-S1[1-6]-(Dupa|", "GG-S1[1-7]-(Dupa|")
t.prot("GG-L1[0-9]-Construire\\.command|", "GG-L1[0-9]-Construire\\.command|GG-SPM-R3\\.command|GG-K1q-Construire\\.command|")
t.prot('/tmp/gg-(a28|dif|s8|s9|s10|s16|s17|avcq)', '/tmp/gg-(a28|dif|s8|s9|s10|s16|s17|s18|avcq)')
# pas 0: binarele
t.pline('eq /usr/lib/hao/libhao.dylib ', 'eq /usr/lib/hao/libhao.dylib "$L13" "libhao L13 instalat (L12 + 34 CODE-BUDGET, 35 AOT-GUEST-INDEX r2, 36 USD-TABLES-RELEASE, 37 AOT-NAME-GUESTID)"')
t.pline('eq /usr/lib/hao/libGGKeplerFramebuffer.dylib ', 'eq /usr/lib/hao/libGGKeplerFramebuffer.dylib "$K1Q" "K1q instalat (K1o + garda de meniuri GG-HAO-MENUGUARD r3)"')
# pas 0a: numele guest și VoiceOver Utility în inventarul sistemului
DIRL = '  case "$(av DIR)" in drwxr-xr-x*root*wheel*) ok "dosarul usr/lib/hao/aot: root:wheel 755";; *) ko "dosarul usr/lib/hao/aot: $(av DIR)";; esac'
t.prot(DIRL, DIRL + '''
  NGS=$(grep -c '^F [0-9a-f]\\{32\\}-[0-9a-f]\\{16\\}\\.aot ' "$DG/aot-sistem.txt"); NGM=$(grep -c '^[0-9a-f]\\{64\\}  [0-9]*  [0-9a-f]\\{32\\}-[0-9a-f]\\{16\\}\\.aot$' "$MF")
  NVO=$(grep -c "^F $VO\\(-[0-9a-f]\\{16\\}\\)\\{0,1\\}\\.aot " "$DG/aot-sistem.txt")
  [ "$NGS" = "$NGM" ] && [ "${NGM:-0}" -ge 1 ] && ok "numele <uuid>-<guest_id>.aot din usr/lib/hao/aot: $NGS, ca în manifest (patch 37)" || ko "numele <uuid>-<guest_id>.aot: $NGS în sistem, $NGM în manifest"
  [ "$NVO" = 2 ] && ok "VoiceOver Utility (${VO:0:8}): două cache-uri în usr/lib/hao/aot (cel cu numele UUID-ului și unul <uuid>-<guest_id>)" || ko "VoiceOver Utility (${VO:0:8}): $NVO cache-uri în usr/lib/hao/aot (așteptat 2)"''')
# pas 0c: grupul VoiceOver Utility și numele guest în clasificarea r3
FTL = '''    for a in FaceTime Phone; do x=$(H APP | grep -F "/$a.app/Contents/MacOS/$a: ")'''
t.prot(FTL, '''    gvo=$(H CL | grep "^GRUP $VO " | head -1)
    case "$gvo" in *"2 programe: valid "*"| valid "*) ok "VoiceOver Utility: ambele copii valabile, fiecare cu cache-ul ei (GG-ISS-080): ${gvo#GRUP $VO }"; VVO="ambele copii valabile";;
      '') ko "VoiceOver Utility (${VO:0:8}) nu apare ca grup de programe în clasificare"; VVO="nu apare";;
      *) ko "VoiceOver Utility: ${gvo#GRUP $VO }"; VVO="FAIL: ${gvo#GRUP $VO }";; esac
    ng=$(kz "$rz" nume_guest); nb=$(kz "$rz" nume_gresite); NGM=$(grep -c '^[0-9a-f]\\{64\\}  [0-9]*  [0-9a-f]\\{32\\}-[0-9a-f]\\{16\\}\\.aot$' "$MF")
    [ "${nb:-x}" = 0 ] && [ "${ng:-x}" = "$NGM" ] && ok "clasificarea r3: $ng nume <uuid>-<guest_id> (= manifestul), 0 nume greșite" || ko "clasificarea r3: nume_guest=${ng:-?} (manifestul: $NGM), nume_gresite=${nb:-?}"
''' + FTL)
# pas 0d: garda G6 e în K1q
t.prot('echo "=== pas 0d: garda G6 a arhivelor Metal în K1o (GG-ISS-079)"', 'echo "=== pas 0d: garda G6 a arhivelor Metal în K1q (GG-ISS-079)"')
t.prot('ok "K1o încărcat în $KL programe', 'ok "K1q încărcat în $KL programe')
t.prot('VK1O="ADMISSION', 'VK1Q="ADMISSION')
# pas 2c: fereastra istorică S16 iese; intră bugetul de cod (34)
c0 = t.s.index('echo "=== pas 2c: blocajul meniului Apple raportat de Alex în S16'); c1 = t.s.index('echo "=== pas 3: analiza"')
t.prot(t.s[c0:c1], '''echo "=== pas 2c: bugetul de cod HAO (34) de la pornire: procesele care au oprit traducerea nouă lângă limita lor de memorie (informativ)"
rs 300 "'$BS'" > "$D/buget.txt" <<'RS'
/usr/bin/log show --start "$1" --style compact --predicate 'eventMessage CONTAINS "GG_HAO_CODE_BUDGET"' 2>/dev/null | grep -a -v -E ' log\\[[0-9]+:' | grep -a -E '^[0-9]{4}-' | head -20000
RS
NBU=$(grep -a -c 'GG_HAO_CODE_BUDGET r1 stop' "$D/buget.txt")
PBU=$(perl -ne 'print "$1\\n" if /\\s([^\\s\\[]+)\\[\\d+:[0-9a-f]+\\].*GG_HAO_CODE_BUDGET r1 stop/' "$D/buget.txt" | sort | uniq -c | sort -rn | head -8 | awk '{printf "%s(%s) ", $2, $1}')
inf "bugetul de cod: $NBU opriri ale traducerii noi de la pornire: ${PBU:-niciuna} (restul codului acelor procese rulează prin interpretor)"
grep -a 'GG_HAO_CODE_BUDGET r1 stop' "$D/buget.txt" | head -3 | cut -c1-220 | sed 's/^/    /'
VBU="$NBU opriri: ${PBU:-niciuna}"

''')
# analiza: garda r3 în Finder, refacerile legăturii
t.prot("""    if 'GG_MENUGUARD give_up' in l: gu += 1
""", """    if 'GG_MENUGUARD give_up' in l: gu += 1
    if 'GG_MENUGUARD armed r3 ' in l:
        m = re.search(r'\\s(\\S+)\\[\\d+:', l); arm3.add(m.group(1) if m else '?')
    if 'GG_MENUGUARD relink ' in l: rl += 1; rb += (' back=1 ' in l)
""")
t.prot('arm = set(); c1 = c2 = gu = 0; fv = 0', 'arm = set(); arm3 = set(); c1 = c2 = gu = 0; fv = 0; rl = rb = 0')
t.prot("pw = sum(1 for l in J if 'GG_HAO_PLANWORD' in l)",
       "print('KV MENIU=%s %d %d %d %d' % ('da' if 'Finder' in arm3 else 'nu', len(arm3), rl, rb, gu))\n"
       "pw = sum(1 for l in J if 'GG_HAO_PLANWORD' in l)")
# verdictul meniului, după PLANWORD
PWL = '''[ "$(kv PLANWORD)" = 0 ] && ok "PLANWORD: 0 linii de la pornire" || ko "PLANWORD: $(kv PLANWORD) linii de la pornire (trebuia 0)"'''
t.prot(PWL, '''read -r MF3 MN3 MRL MRB MGU <<< "$(kv MENIU)"
case "${MF3:-}" in
  da) ok "garda de meniuri r3 armată în Finder (și în ${MN3:-?} procese în total): K1q e cel încărcat (GG-ISS-070)";;
  nu) ko "garda de meniuri r3 nu apare armată în Finder (${MN3:-0} procese cu r3): K1q nu e cel încărcat sau Finder nu a pornit după S18";;
  *) ko "garda de meniuri: analiza nu a dat rezultat";; esac
[ "${MGU:-x}" = 0 ] && ok "garda de meniuri: 0 renunțări de la pornire" || ko "garda de meniuri: ${MGU:-?} renunțări (meniul invizibil a rămas deschis)"
[ "${MRL:-0}" = "${MRB:-0}" ] && inf "refaceri ale legăturii meniului: ${MRL:-0}, toate cu aplicația înapoi în față" || inf "refaceri ale legăturii meniului: ${MRL:-0}, cu aplicația înapoi în față: ${MRB:-0} (restul: un clic pe aplicație reface legătura)"
VMEN="r3 în Finder: ${MF3:-?}; procese ${MN3:-?}; refaceri ${MRL:-?} (înapoi ${MRB:-?}); renunțări ${MGU:-?}"
''' + PWL)
# memoria față de S17
m0 = t.s.index('echo "=== memoria GG-ISS-053:'); m1 = t.s.index('\nfin', m0)
t.prot(t.s[m0:m1], '''echo "=== memoria GG-ISS-053: findmylocateagent la oprirea jetsam, față de S17 (media ${FMS17} KB; pragul ${FMPRAG} KB; limita fatală 15 MB)"
read -r FN FM FMIN FMAX <<< "$(kv FMLA)"
mb(){ perl -e 'my $s = sprintf "%.1f", $ARGV[0] / 1024; $s =~ tr/./,/; print $s' "${1:-0}"; }
FR=$(r 20 'pgrep -x findmylocateagent | head -1' < /dev/null)
case "${FN:-}" in
  ''|*[!0-9]*) ko "memoria findmylocateagent: analiza nu a dat rezultat"; VMEM="neanalizat";;
  0) if [ -n "$FR" ]; then ok "findmylocateagent rulează (pid $FR) și nu a fost oprit de memorie de la pornire (în S17: 11 opriri în 22 min): sub limita de 15 MB"; VMEM="0 opriri, procesul pornit (ținta atinsă)"
     else nv "findmylocateagent: nicio oprire de memorie și procesul nu rulează acum (nu se poate compara)"; VMEM="nemăsurat (0 opriri, proces oprit)"; fi;;
  *) if [ "$FM" -le "$FMPRAG" ]; then ok "findmylocateagent: media la oprire $(mb "$FM") MB din $FN opriri (min $(mb "$FMIN"), max $(mb "$FMAX")); S17: 20,1 MB; S16: 32,0 MB"
     else ko "findmylocateagent: media la oprire $(mb "$FM") MB din $FN opriri (min $(mb "$FMIN"), max $(mb "$FMAX")); trebuia cel mult $(mb "$FMPRAG") MB (S17: 20,1 MB)"; fi
     VMEM="findmylocateagent media $(mb "$FM") MB din $FN opriri (S17 20,1 MB)"
     [ "${MIN:-0}" -gt 0 ] && inf "ritm: $(( FN * 60 / MIN )) opriri pe oră (S17: 30 pe oră); limita fatală de 15 MB e încă depășită, ținta finală rămâne nicio oprire"
     [ "$FN" -ge 3 ] || inf "eșantion mic ($FN opriri): verdictul se confirmă după mai multă folosire";;
esac''')
NSH = t.shift({'S17': 'S18', 's17': 's18', 'L12': 'L13', 'GEN12': 'GEN13', 'k17': 'k18', 'DUPA17': 'DUPA18'})
OUT = HEAD + '\n' + t.done()
body = OUT.split('\n', HEAD.count('\n') + 1)[-1]
for bad in ('S16', 's16-', 'K1o', 'K1O', 'L11', 'GEN12', 'DUPA17', 'VM16', 'MENIU_S16', 'FMS16', '830043a2', 'GG-S16/unelte', 'GG_S17_', 'gg-s17dupa', 'Dupa-S17'):
    if bad == 'S16':
        rest = [l for l in body.split('\n') if 'S16' in l and 'S16: 32,0 MB' not in l and 'GG-S1[1-7]' not in l]
        assert not rest, 'rest S16: %r' % rest[:2]; continue
    if bad == 'K1o':
        rest = [l for l in body.split('\n') if 'K1o' in l and 'K1o + garda' not in l]
        assert not rest, 'rest K1o: %r' % rest[:2]; continue
    assert bad not in body, 'rest S17 în Dupa: ' + bad
for good in ('GG_S18_DUPA=PASS', 'L13=' + LSHA[:8], 'GEN13=' + GEN, 'CLSHA=' + CLSHA, 'GG_DUPA18_VOICEOVER', 'GG_DUPA18_MENIU', 'GG_DUPA18_BUGET', 'Dupa-S18-$S',
             'GG-SNAPSHOT-S18/GG-S18-tranzactie.json', 'GG-S18-AOT-manifest-', 'Developer/GG-S18D', "KV MENIU="):
    assert good in OUT, 'lipsește: ' + good
open(DST, 'wb').write(OUT.encode())
print('scris', DST, 'deplasări', NSH, 'sha', hashlib.sha256(OUT.encode()).hexdigest())

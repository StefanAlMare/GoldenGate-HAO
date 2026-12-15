#!/usr/bin/env python3
# mkdupa17.py r2 (r1 + pas 2c, blocajul de meniu din S16 15.12 01:16) — generează GG-S17-Dupa.command (acceptanța S17, automată) din:
#   GG-S16-Urmarire.command r1 a9fa89a6 (jurnalul și căderile de la pornire, boot-arg, meniuri, PLANWORD/STACKWORDS)
#   GG-S16-Dupa.command    r1 2e12a40c (pașii 0a, 0c, 0d, 0b: cache-urile de sistem, verdictul HAO, garda G6, modelmanagerd)
# Utilizare: python3 mkdupa17.py <GG-S16-Urmarire.command> <GG-S16-Dupa.command> <ieșire GG-S17-Dupa.command>
import hashlib, re, sys

URM_SHA = 'a9fa89a6d292cd7faa31f80741487ae01a17853674da809388a4583be01fa913'
DUP_SHA = '2e12a40ce59c62b7753bbed6c0efd297802c1d815426bb7bb39d1203136a67c7'


def load(p, want):
    b = open(p, 'rb').read()
    h = hashlib.sha256(b).hexdigest()
    assert h == want, '%s: sha256 %s, așteptat %s' % (p, h, want)
    return b.decode('utf-8').split('\n')


U = load(sys.argv[1], URM_SHA)
Dp = load(sys.argv[2], DUP_SHA)


def block(L, a, b, first, last):
    """liniile a..b (numerotate de la 1), cu verificarea primei și ultimei linii"""
    x = L[a - 1:b]
    assert x[0].startswith(first), 'linia %d: %r' % (a, x[0][:80])
    assert x[-1].startswith(last), 'linia %d: %r' % (b, x[-1][:80])
    return '\n'.join(x)


def rep(t, old, new, n):
    c = t.count(old)
    assert c == n, '%r: %d apariții, așteptat %d' % (old, c, n)
    return t.replace(old, new)


# ---------- blocurile din GG-S16-Dupa ----------
p0a = block(Dp, 100, 139, 'echo "=== pas 0a:', 'else ko "manifestul fixat')
p0a = rep(p0a, 'din manifestul S16 ', 'din manifestul S17 ', 1)
assert not re.search(r'S16|L11|L10|k16', p0a), 'resturi în 0a'

p0c = block(Dp, 141, 176, 'echo "=== pas 0c:', 'else ko "clasificatorul')
SH = {'S16': 'S17', 'L11': 'L12', 'k16': 'k17'}
p0c, nsh = re.subn(r'S16|L11|k16', lambda m: SH[m.group(0)], p0c)
assert nsh == 21, 'pas 0c: %d înlocuiri' % nsh
p0c, nkv = re.subn(r'\bkv\b', 'kz', p0c)   # kv() de mai jos (analiza) are alt sens
assert nkv == 10, 'pas 0c: %d kv' % nkv

p0d = block(Dp, 178, 192, 'echo "=== pas 0d:', 'VK1O="ADMISSION')
assert not re.search(r'S16|L11|L10', p0d), 'resturi în 0d'

p0b = block(Dp, 198, 200, 'echo "=== pas 0b:', 'case "$DIS" in')

psb = block(Dp, 380, 383, 'r 170 "/usr/bin/log show', '[ "$NFP" = 0 ]')

# GG-ISS-070: blocajul meniului Apple raportat de Alex în S16 (15.12 01:16), din jurnalul păstrat pe disc; informativ, fără probă separată
MEN16 = r'''echo "=== pas 2c: blocajul meniului Apple raportat de Alex în S16 (15.12 ~01:16): fereastra 01:05–01:30 din jurnalul păstrat pe disc (GG-ISS-070; informativ)"
W0='2026-12-15 01:05:00'; W1='2026-12-15 01:30:00'; mkdir -p "$D/ips-s16"
rs 300 "'$W0'" "'$W1'" > "$D/meniu-s16-0116.txt" <<'RS'
/usr/bin/log show --start "$1" --end "$2" --style compact --predicate '(process == "kernel" AND (eventMessage CONTAINS "killing_specific_process" OR eventMessage CONTAINS "crossed memory")) OR eventMessage CONTAINS "GG_MENUGUARD" OR eventMessage CONTAINS "Failed to trigger menu action" OR eventMessage CONTAINS "GG_HAO_PLANWORD"' 2>/dev/null | grep -a -v -E ' log\[[0-9]+:' | grep -a -E '^[0-9]{4}-' | head -50000
RS
rs 60 "'$W0'" "'$W1'" > "$D/meniu-s16-ips.txt" <<'RS'
a=$(date -j -f '%Y-%m-%d %H:%M:%S' "$1" +%s 2>/dev/null); b=$(date -j -f '%Y-%m-%d %H:%M:%S' "$2" +%s 2>/dev/null)
[ -n "$a" ] && [ -n "$b" ] || exit 0
find "$HOME/Library/Logs/DiagnosticReports" /Library/Logs/DiagnosticReports -maxdepth 1 -type f -name '*.ips' 2>/dev/null | GGA="$a" GGB="$b" perl -ne 'chomp; my @s = stat($_); print "$_\n" if @s && -r $_ && $s[9] >= $ENV{GGA} && $s[9] <= $ENV{GGB}'
RS
n=0; while IFS= read -r p <&3; do n=$((n+1)); [ $n -le 15 ] || break; "${SCP[@]}" "$T:$p" "$D/ips-s16/" 2>/dev/null; done 3< "$D/meniu-s16-ips.txt"
NLW=$(grep -a -c . "$D/meniu-s16-0116.txt"); NMW=$(grep -a -c 'GG_MENUGUARD' "$D/meniu-s16-0116.txt"); NFW=$(grep -a -c 'Failed to trigger menu action' "$D/meniu-s16-0116.txt")
NCW=$(grep -a -c -E 'GG_MENUGUARD (cancel|give_up)' "$D/meniu-s16-0116.txt"); NIW=$(grep -c . "$D/meniu-s16-ips.txt")
KW=$(perl -ne 'print "$1\n" if /killing_specific_process.*?\[([^\]]+)\]/' "$D/meniu-s16-0116.txt" | sort | uniq -c | sort -rn | head -8 | awk '{printf "%s(%s) ", $2, $1}')
IW=$(sed 's#.*/##; s/[-_][0-9]\{4\}-[0-9][0-9]-[0-9][0-9]-[0-9]\{6\}.*$//' "$D/meniu-s16-ips.txt" | sort | uniq -c | sort -rn | head -8 | awk '{printf "%s(%s) ", $2, $1}')
if [ "${NLW:-0}" = 0 ]; then nv "fereastra S16 01:05–01:30 a venit goală (jurnalul nu mai are ora aceea, sau log show nu a răspuns)"; VM16="fereastra goală"
else inf "fereastra S16 01:05–01:30: $NLW linii; garda de meniuri: $NMW linii, din care intervenții/renunțări: $NCW; „Failed to trigger menu action”: $NFW; opriri de memorie: ${KW:-niciuna}; rapoarte de crash: $NIW ${IW:-}"
  VM16="garda $NMW linii (intervenții $NCW), Failed to trigger $NFW, opriri ${KW:-niciuna}, crash $NIW ${IW:-}"; fi
grep -a -E 'GG_MENUGUARD (cancel|give_up)|Failed to trigger menu action|killing_specific_process' "$D/meniu-s16-0116.txt" | tail -15 | cut -c1-220 | sed 's/^/    /'
'''

# ---------- blocurile din GG-S16-Urmarire ----------
uhelp = block(U, 19, 21, 'ok(){', 'rs(){')
uout = block(U, 29, 34, 'exec > >(', '  while [ $i -lt 80 ]')
uout = rep(uout, 'echo "GG_S16_URMARIRE r1 start', 'echo "GG_S17_DUPA r2 start', 1)
ucon = block(U, 37, 47, '[ -x "$PY" ]', '[ -z "${busy// /}" ]')
ucon = rep(ucon, "DP=$(pgrep -f 'GG-S1[1-6]-(Dupa|Restart|Instalare|Pregatire|Final|AirDrop|Sonda[A-Z0-9-]*|Test-[A-Z]+)\\.command|",
           "DP=$(pgrep -f 'GG-S1[1-6]-(Dupa|Restart|Instalare|Pregatire|Final|AirDrop|Urmarire|Sonda[A-Z0-9-]*|Test-[A-Z]+)\\.command|GG-S17-(Instalare|Pregatire)\\.command|GG-L1[0-9]-Construire\\.command|", 1)
ucon = rep(ucon, 'GG_S16_URMARIRE_END (MacBook negăsit)', 'GG_S17_DUPA_END (MacBook negăsit)', 1)
uboot = block(U, 51, 55, 'BSEC=$(r 20', 'printf \'%s\\n\' "$BSEC"')
u13 = block(U, 57, 145, 'echo "=== pas 1:', 'grep -a -v \'^KV \'')
# analiza: memoria findmylocateagent la oprirea jetsam (GG-ISS-053) și căderile proceselor de bază
u13 = rep(u13, "print('KV JETSAM=%s' % ('; '.join('%s %d' % kv for kv in K.most_common(8)) or 'nicio oprire de memorie de la pornire'))\n",
          "print('KV JETSAM=%s' % ('; '.join('%s %d' % kv for kv in K.most_common(8)) or 'nicio oprire de memorie de la pornire'))\n"
          "fm = KB.get('findmylocateagent', [])\n"
          "print('KV FMLA=%d %d %d %d' % ((len(fm), sum(fm) // len(fm), min(fm), max(fm)) if fm else (0, 0, 0, 0)))\n", 1)
u13 = rep(u13, "print('KV ISS053=",
          "CRIT = ['sharingd', 'coreauthd', 'authd', 'SecurityAgent', 'bluetoothd', 'airportd', 'rapportd', 'identityservicesd', 'avconferenced', 'FaceTime', 'Phone',\n"
          "        'callservicesd', 'NotificationCenter', 'Dock', 'Finder', 'SystemUIServer', 'ControlCenter', 'symptomsd', 'MTLAssetUpgraderD', 'hao']\n"
          "print('KV CRITICE=%s' % ('; '.join('%s %d' % (p, proc[p]) for p in CRIT if proc.get(p)) or '0'))\n"
          "print('KV ISS053=", 1)
# refuzurile sandbox pe /usr/lib/hao, între pasul 2 și analiză
u13 = rep(u13, 'echo "=== pas 3: analiza"\n',
          'echo "=== pas 2b: refuzuri sandbox pe /usr/lib/hao de la pornire (cache-urile L12 citite din sistem, și cu sandbox)"\n'
          + psb.replace("'$BS'", "'$BS'") + '\n'
          'VSB="${NU:-?} refuzuri pe /usr/lib/hao, FaceTime/Telefon pe /private/var/db/hao: ${NFP:-?}"\n\n'
          + MEN16 + '\n\n'
          'echo "=== pas 3: analiza"\n', 1)
uver = block(U, 146, 154, 'kv(){', 'case "$V53" in')
uver = rep(uver, 'case "$VC" in *WindowServer*|*loginwindow*) ko "WindowServer sau loginwindow a căzut de la pornire: $VC";; *) ok "WindowServer și loginwindow: 0 căderi de la pornire";; esac',
           'case "$VC" in *WindowServer*|*loginwindow*) ko "WindowServer sau loginwindow a căzut de la pornire: $VC";; *) ok "WindowServer și loginwindow: 0 căderi de la pornire";; esac\n'
           'CR=$(kv CRITICE); [ "$CR" = 0 ] && ok "procesele de bază (sharingd, autentificarea, Bluetooth, Wi-Fi, FaceTime, Telefon, Dock, Finder, hao …): 0 căderi de la pornire" || ko "căderi ale proceselor de bază de la pornire: ${CR:-?}"', 1)

HDR = r'''#!/bin/bash
# GG-S17-Dupa r2 (15.12.2026 01:25) — acceptanța S17 (libhao L12 ddf1cae9 = L11 + GG-HAO-WX-VERIFY-ON-ENTRY r1, cele 958 de cache-uri AOT ale L12), după pornirea
# din snapshotul S17 și câteva ore de folosire normală. DOAR CITIRE, fără sudo, fără întrebări (doar parola SSH o dată); nu schimbă nimic în sistemul MacBook-ului
# (verdictul HAO lucrează într-un dosar temporar ~/Developer/GG-S17D, șters la sfârșit).
# Derivată din GG-S16-Urmarire r1 a9fa89a6 (pașii 1–3) și GG-S16-Dupa r1 2e12a40c (pașii 0a, 0b, 0c, 0d), prin mkdupa17.py.
# Credit: KGP / HAO-X299 (kgp-macPro/HAO-X299 @ 5f82c2ee, patch 0004); lythka / HAO și contributorii.
#   pas 0   ce a pornit: snapshotul S17 din GG-S17-tranzactie.json; libhao L12 pe disc și folosit de sharingd; K1o, identitatea r5j, garda AVC r2, avconferenced,
#           ingress, OBJC-GAP, symptomsd, lansatorul neschimbate; cache-ul Cryptex 72C64D87 neatins
#   pas 0a  usr/lib/hao/aot = manifestul S17 (sha256 fiecare fișier); pas 0c verdictul HAO L12 pe usr/lib/hao/aot (ca utilizator, cu clasificarea coliziunilor de nume)
#   pas 0d  garda G6 a arhivelor Metal (K1o): ADMISSION r1 mask=0x3f de la pornire; pas 0e marcajul --auto (informativ); pas 0b modelmanagerd dezactivat
#   pas 1–3 jurnalul și căderile de la pornire (boot-arg-ul, GG-ISS-053, GG-ISS-063, GG-ISS-070, PLANWORD/STACKWORDS, procesele de bază); pas 2b refuzuri sandbox
#   pas 2c  GG-ISS-070: blocajul meniului Apple raportat de Alex în S16 (15.12 ~01:16), fereastra 01:05–01:30 din jurnalul păstrat pe disc (informativ)
#   memorie GG-ISS-053: findmylocateagent la oprirea jetsam față de S16 (L11: media 32,0 MB din 32 de opriri, S16-wx2-20261214-211948; L10: 21,0 MB; limita 15 MB).
#           PASS: media cu cel puțin 4 MB sub S16 (≤ 28 MB), sau nicio oprire cu procesul pornit. Ținta de 15 MB rămâne pentru libhao-ul următor (4b, 4c).
# Linii finale: GG_DUPA17_AOT, _HAO, _K1O, _MEMORIE, _SANDBOX, _MENIU_S16, _BOOTARG, _ISS053, _JETSAM, _CADERI, _ISS063, _ISS070, apoi GG_S17_DUPA=PASS|FAIL.
# Raport: ~/Desktop/Golden/GG-ETAPA2/rapoarte/Dupa-S17-<ora>.txt (+ dosar). Revenire: GG-S17-Instalare.command --revenire (discul la iMac) sau pornire din S16 C799C184.'''

PRE = r'''set -u
G="$HOME/Desktop/Golden"; R="$G/GG-ETAPA2"; mkdir -p "$R/rapoarte"; T="${1:-}"
S=$(date +%Y%m%d-%H%M%S); OUT="$R/rapoarte/Dupa-S17-$S.txt"; D="$R/rapoarte/Dupa-S17-$S"; DG="$D"; mkdir -p "$D/ips"
PY=/opt/local/bin/python3.14; [ -x "$PY" ] || PY=/usr/bin/python3
TXJ="$G/GG-SNAPSHOT-S17/GG-S17-tranzactie.json"; CU=72c64d87de8e31d1a1af5ac8a8a381b8
L12=ddf1cae9; GEN12=43c313182ac635909b55a02c5ef267ee; K1O=4519ed48   # GG_L12_VERDICT=PASS (L12-Construire-20261214-234953.txt); K1o neschimbat din S16
CL="$G/GG-S16/unelte/gg-aot-clasificare.pl"; CLSHA=830043a2a1dede3acaacd2f38c81f119af2031c9e5d0dad8474e9227428e5651   # clasificatorul r2 (GG-ISS-080)
R5J=3f3fa2282dbcf742497433f978eaba9710704d45b4cc4fec4689a5adc62e8800   # GG_ISS075_R5J=PASS (ISS075-Identitate-r5j-20261214-032201.txt)
FMS16=32768; FMPRAG=28672   # KB: findmylocateagent la oprirea jetsam în S16 (media) și pragul S17 (cu 4 MB mai puțin)
. "$G/GG-RETEA/gg-macbook.sh" || { echo "STOP: lipsește ~/Desktop/Golden/GG-RETEA/gg-macbook.sh"; exit 1; }; GG_MB_ORA=0
CP="/tmp/gg-s17dupa-%C"; PASS=0; FAIL=0; NV=0; VJ=""; VC=""; V63=""; V70=""; VB=""; V53=""; VAOT="?"; VHAO="?"; VK1O="?"; VMEM="?"; VSB="?"; VM16="?"'''

PRE2 = r'''rb(){ perl -e 'alarm shift; exec @ARGV' "$1" "${SSH[@]}" "export PATH=/usr/bin:/bin:/usr/sbin:/sbin; /bin/bash -s" 2>/dev/null <<< "$2"; }
jv(){ "$PY" -I -c 'import json,sys; d=json.load(open(sys.argv[1]))
for k in sys.argv[2].split("."): d=d[k]
print(d)' "$1" "$2" 2>/dev/null; }
fin(){ echo "=== rezumat S17-Dupa: PASS $PASS / FAIL $FAIL / NOT_VERIFIED $NV"
  echo "GG_DUPA17_AOT=${VAOT}"; echo "GG_DUPA17_HAO=${VHAO}"; echo "GG_DUPA17_K1O=${VK1O}"; echo "GG_DUPA17_MEMORIE=${VMEM}"; echo "GG_DUPA17_SANDBOX=${VSB}"; echo "GG_DUPA17_MENIU_S16=${VM16}"
  echo "GG_DUPA17_BOOTARG=${VB:-?}"; echo "GG_DUPA17_ISS053=${V53:-?}"; echo "GG_DUPA17_JETSAM=${VJ:-?}"; echo "GG_DUPA17_CADERI=${VC:-?}"; echo "GG_DUPA17_ISS063=${V63:-?}"; echo "GG_DUPA17_ISS070=${V70:-?}"
  [ "$FAIL" = 0 ] && echo "GG_S17_DUPA=PASS" || echo "GG_S17_DUPA=FAIL"
  echo "Raport: $OUT"; echo "GG_S17_DUPA_END $(date '+%F %T')"; echo "Spune-mi „gata S17”."; ssh -O exit -o ControlPath="$CP" "$T" >/dev/null 2>&1
  exec >/dev/null 2>&1; i=0
  if [ -n "${OP:-}" ]; then while kill -0 "$OP" 2>/dev/null && [ $i -lt 150 ]; do sleep 0.1; i=$((i+1)); done; else sleep 3; fi; }
stop(){ ko "$*"; fin; exit 1; }'''

P0B = r'''WANT=$(jv "$TXJ" snapshot_nou); MSHA=$(jv "$TXJ" aot_sistem.manifest); ON=$(jv "$TXJ" aot_sistem.fisiere); OG=$(jv "$TXJ" aot_sistem.generatie_libhao)
MF="$R/build/GG-S17-AOT-manifest-${MSHA:0:8}.txt"
[ -n "$WANT" ] || stop "tranzacția S17 nu e înregistrată ($TXJ): GG-S17-Instalare n-a ajuns la capăt"
[ "$OG" = "$GEN12" ] && ok "tranzacția S17: cache-urile de sistem sunt generația L12 (${GEN12:0:8}), ${ON:-?} fișiere, manifestul ${MSHA:0:8}" || ko "tranzacția S17: generația cache-urilor ${OG:-?} (așteptat L12 ${GEN12:0:8})"
SNAP=$(r 20 'diskutil info / | awk -F": *" "/Snapshot UUID/{print \$2; exit}"' < /dev/null)
[ "$SNAP" = "$WANT" ] && ok "MacBook pornit din snapshotul S17 (${WANT:0:8})" || stop "MacBook-ul nu e pornit din S17 ${WANT:0:8} (snapshot ${SNAP:-?})"'''

P0C = r'''MIN=$(( (${NOW:-$BSEC} - BSEC) / 60 )); BOOT=$BSEC
[ "$MIN" -ge 120 ] || inf "folosit doar $MIN min de la pornire: verdictul de memorie e mai sigur după câteva ore de folosire normală"
h(){ r 20 "shasum -a 256 $1 2>/dev/null | cut -c1-8" < /dev/null; }
eq(){ local v; v=$(h "$1"); [ "$v" = "$2" ] && ok "$3 ($2)" || ko "$1: ${v:-lipsă} (așteptat $3 $2)"; }
eq /usr/lib/hao/libhao.dylib "$L12" "libhao L12 instalat (L11 + GG-HAO-WX-VERIFY-ON-ENTRY r1)"
eq /usr/lib/hao/libGGKeplerFramebuffer.dylib "$K1O" "K1o neschimbat (K1n + garda G6 a arhivelor Metal)"
eq /usr/lib/hao/libhao_identity.dylib "${R5J:0:8}" "identitatea r5j (GG-HAO-IDENTITY-AKS57 r2) neschimbată"
eq /usr/lib/hao/libGGAVCGuard.dylib 83589c26 "garda AVC r2 neschimbată"
eq /usr/libexec/avconferenced 0761d373 "avconferenced neschimbat"
eq /usr/lib/hao/libGGMetalABIIngress.dylib c79544cf "ingress neschimbat"
eq /usr/lib/hao/libGGX86ObjCGap.dylib e047a436 "OBJC-GAP r1 neschimbat"
eq /usr/libexec/symptomsd 6acdb231 "symptomsd neschimbat"
eq /usr/libexec/hao d838eee0 "lansatorul neschimbat"
[ "$(r 20 'readlink /usr/lib/hao/libGGGap.dylib' < /dev/null)" = libGGX86ObjCGap.dylib ] && ok "legătura libGGGap -> libGGX86ObjCGap.dylib" || ko "legătura libGGGap: $(r 20 'ls -l /usr/lib/hao/libGGGap.dylib 2>&1' < /dev/null)"
[ -z "$(r 20 'ls /usr/lib/hao/libGGMetalABI.dylib 2>/dev/null' < /dev/null)" ] && ok "rootul libGGMetalABI.dylib absent (adaptorul doar în cache)" || ko "rootul libGGMetalABI.dylib e pe disc (dublă instanță)"
MU=$(r 20 'od -An -tx1 -j88 -N16 /System/Volumes/Preboot/Cryptexes/OS/System/Library/dyld/dyld_shared_cache_x86_64 | tr -d " \n"' < /dev/null)
if [ -z "$MU" ]; then nv "UUID-ul cache-ului Cryptex montat"; elif [ "$MU" = "$CU" ]; then ok "cache-ul Cryptex montat = 72C64D87 (S4, neatins)"; else ko "cache-ul Cryptex montat ${MU:0:8} ≠ 72C64D87"; fi
for p in WindowServer loginwindow sharingd; do [ -n "$(r 20 "pgrep -x $p" < /dev/null)" ] && ok "$p rulează" || ko "$p nu rulează"; done
SDH=$(r 30 'for p in $(pgrep -x sharingd); do lsof -p $p 2>/dev/null | grep -c "/usr/lib/hao/libhao.dylib"; done | sort -n | tail -1' < /dev/null)
case "${SDH:-}" in ''|0) nv "lsof nu arată /usr/lib/hao/libhao.dylib în sharingd (${SDH:-fără răspuns})";; *) ok "sharingd rulează prin /usr/lib/hao/libhao.dylib (= L12 $L12 pe disc, pornit după S17: comutatorul onorat)";; esac
SDL=$(r 30 'for p in $(pgrep -x sharingd); do lsof -p $p 2>/dev/null | grep -c "/usr/lib/hao/libhao_identity.dylib"; done | sort -n | tail -1' < /dev/null)
case "${SDL:-}" in ''|0) nv "lsof nu arată /usr/lib/hao/libhao_identity.dylib în sharingd (${SDL:-fără răspuns})";; *) ok "sharingd are încărcată /usr/lib/hao/libhao_identity.dylib (= r5j ${R5J:0:8} pe disc)";; esac
OFF=$(r 20 'defaults read com.apple.conference GGAVCGroupGuardOff 2>/dev/null' < /dev/null)
[ -z "$OFF" ] || [ "$OFF" = 0 ] && ok "comutatorul gărzii AVC nu e pus" || ko "comutatorul gărzii e pus (GGAVCGroupGuardOff=$OFF)"'''

P0E = r'''echo "=== pas 0e: HAO --auto după schimbarea libhao (informativ)"
AU=$(r 20 'head -1 /private/var/db/hao/auto-aot.done 2>&1' < /dev/null)
case "$AU" in *"${GEN12}"*) inf "marcajul /private/var/db/hao/auto-aot.done: $AU (--auto a terminat cu L12)";; *) inf "marcajul /private/var/db/hao/auto-aot.done: ${AU:-fără răspuns} (după S17 devine „libhao ${GEN12:0:8}…” când --auto termină)";; esac'''

MEM = r'''echo "=== memoria GG-ISS-053: findmylocateagent la oprirea jetsam, față de S16 (media ${FMS16} KB; pragul ${FMPRAG} KB; limita fatală 15 MB)"
read -r FN FM FMIN FMAX <<< "$(kv FMLA)"
mb(){ perl -e 'my $s = sprintf "%.1f", $ARGV[0] / 1024; $s =~ tr/./,/; print $s' "${1:-0}"; }
FR=$(r 20 'pgrep -x findmylocateagent | head -1' < /dev/null)
case "${FN:-}" in
  ''|*[!0-9]*) ko "memoria findmylocateagent: analiza nu a dat rezultat"; VMEM="neanalizat";;
  0) if [ -n "$FR" ]; then ok "findmylocateagent rulează (pid $FR) și nu a fost oprit de memorie de la pornire (în S16: 32 de opriri)"; VMEM="0 opriri, procesul pornit"
     else nv "findmylocateagent: nicio oprire de memorie și procesul nu rulează acum (nu se poate compara)"; VMEM="nemăsurat (0 opriri, proces oprit)"; fi;;
  *) if [ "$FM" -le "$FMPRAG" ]; then ok "findmylocateagent: media la oprire $(mb "$FM") MB din $FN opriri (min $(mb "$FMIN"), max $(mb "$FMAX")); S16: 32,0 MB; L10: 21,0 MB"
     else ko "findmylocateagent: media la oprire $(mb "$FM") MB din $FN opriri (min $(mb "$FMIN"), max $(mb "$FMAX")); trebuia cel mult $(mb "$FMPRAG") MB (S16: 32,0 MB)"; fi
     VMEM="findmylocateagent media $(mb "$FM") MB din $FN opriri (S16 32,0 MB)"
     [ "$FN" -ge 3 ] || inf "eșantion mic ($FN opriri): verdictul se confirmă după mai multă folosire";;
esac'''

out = '\n'.join([
    HDR, PRE, uhelp, PRE2, uout, '',
    'echo "=== pas 0: ce a pornit"', ucon, P0B, uboot, P0C, '',
    p0a, '', p0c, '', p0d, '', P0E, '', p0b, '',
    u13, uver, '', MEM, 'fin', ''])

# resturi care nu au voie să rămână
for bad in ['S16-Urmarire', 'GG_S16_', 'GG_URM_', 'L11SHA8', 'GG-S16D', 'gg-urm16', 'gg-s16-tb', '"$S16"', 'GG-SNAPSHOT-S16', 'Dupa-S16', 'S16-diag',
            '/dev/tty', 'ask ', 'enter ']:
    assert bad not in '\n'.join(l for l in out.split('\n') if not l.startswith('#')), 'rest: %r' % bad
# S16 apare doar ca referință (antet, comparația de memorie, revenire, comentarii)
for ln in out.split('\n'):
    if 'S16' in ln:
        assert (ln.startswith('#') or 'față de S16' in ln or 'S16: 32' in ln or '(S16 32' in ln or 'în S16' in ln or 'S16 (media' in ln
                or 'neschimbat din S16' in ln or 'fereastra S16' in ln or 'MENIU_S16' in ln or 'ips-s16' in ln or 'meniu-s16' in ln or 'GG-S16/unelte' in ln or 'GG-S1[1-6]' in ln), 'S16 nepermis: ' + ln[:160]
open(sys.argv[3], 'w').write(out)
print('scris %s: %d linii, sha256 %s' % (sys.argv[3], out.count('\n'), hashlib.sha256(out.encode()).hexdigest()))

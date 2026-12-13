# mk14.py r2 — S14 = S13 + garda AVC r2 (GG-ISS-034) + copia de sistem a cache-urilor HAO în usr/lib/hao/aot (GG-ISS-076/073).
#   A: usr/lib/hao/libGGAVCGuard.dylib r1 3ca93b44 -> r2 (versiunea 1.0.0; conversia Apple +streamGroupIDFromStreamGroup:).
#   O: usr/lib/hao/aot = exact setul manifestului (cache-urile libhao L10 de pe Data, verificate fișier cu fișier); ce nu e în manifest se
#      scoate (fără resturi); revenirea readuce directorul ca în referință. Decizia proprietar 13.12 18:05 („Da, toate cele 958 (3,7 GB)”).
#   avconferenced 0761d373 (cu LC_LOAD_DYLIB al gărzii, din S13), libhao L10, K1n, r5i și restul rămân, doar verificate.
# Generează GG-SNAPSHOT-S14.command și GG-S14-Instalare.command din cele S13 (motor 52f85594 / instalare 447610e8).
# Valorile (garda, manifestul) se citesc din raportul GG-S14-Pregatire (comanda 26) și din manifest, nu se tastează.
# Folosire: python3 mk14.py <dosar cu fișierele S13> <dosar de ieșire> <raportul S14-Pregatire> <manifestul AOT>
import hashlib, os, re, sys
SRC, DST, PPATH, MPATH = sys.argv[1], sys.argv[2], sys.argv[3], sys.argv[4]
L10 = '752866dd6884ae1005d9a7643127b3ab5053f2de4f7f3a83c35c0197e2e052e7'; L10U = '0B960629-8BE2-3460-8C17-19E2DEC3E8D9'
S13SNAP = '0B3BFE8B-BA2A-483B-9D04-17C16886CD20'; S12SNAP = '3DA267B4-0905-4FF0-8D53-01AF23D44D0F'
V13 = '0761d37396ec4c447b17e3337e670004d37106f7e100b950ee9cc0368b87bc36'   # avconferenced din S13 (LC_LOAD_DYLIB al gărzii), rămâne
VAPPLE = '3c6e0c08a672a597971e531d5bbd56fa960c187e4ba5bbefc36349978446cc00'
A1 = '3ca93b44964e77159f37b73b4cf1b6b67ada6dada4c922ba0e53b9a75f9e2fc9'; A1U = 'E5BD6321-38D0-3E8C-A9FA-3AAFD0DEAF11'
ENGSHA_S13 = '52f8559445000cf2c3de5e00fd24b19c8d00650bfb124eddb1a325abbab26f98'
INSSHA_S13 = '447610e8f1060d3e2f83be63b1c63ec7d0153b8f750a1ca9f37466b650e90d46'
GSRC = '512c2e68'   # sursa gărzii r2
OGEN = L10U.replace('-', '').lower()

# ---------------------------------------------------------------- 0. raportul GG-S14-Pregatire (comanda 26) și manifestul
PB = open(PPATH, 'rb').read(); PREPSHA = hashlib.sha256(PB).hexdigest(); PREP = os.path.basename(PPATH)
q = PB.decode('utf-8')
assert PREP.startswith('S14-Pregatire-') and PREP.endswith('.txt'), PREP
assert 'GG_S14_PREGATIRE r1 start' in q, 'nu e un raport GG-S14-Pregatire r1'
assert re.search(r'^\[[0-9:]{8}\] GG_S14_PREGATIRE=PASS$', q, re.M), 'pregătirea nu e PASS'
m = re.search(r'^\[[0-9:]{8}\] REZULTAT: PASS=(\d+) FAIL=0$', q, re.M); assert m and int(m.group(1)) == 21, 'REZULTAT nu e PASS 21 / FAIL 0'
NPASS = int(m.group(1))
m = re.search(r'^\[[0-9:]{8}\] GG_GAVC_BUILD=libGGAVCGuard\.dylib sha256 ([0-9a-f]{64}) UUID ([0-9A-F-]{36}); ', q, re.M); assert m, 'GG_GAVC_BUILD'
ANEW, AUUID = m.group(1), m.group(2)
assert ANEW != A1 and AUUID != A1U, 'garda e tot r1'
assert re.search(rf'^\[[0-9:]{{8}}\] GG_GAVC_V=avconferenced {V13} \(S13, neschimbat; LC_LOAD_DYLIB /usr/lib/hao/libGGAVCGuard\.dylib compat 1\.0\.0\)$', q, re.M), 'GG_GAVC_V'
m = re.search(rf'^\[[0-9:]{{8}}\] GG_GAVC_CANDIDAT=garda r2 libGGAVCGuard\.dylib sha256 {ANEW} UUID {AUUID}; în (/[^ ]*)/out \(neinstalat\); în S14 înlocuiește r1 3ca93b44, avconferenced rămâne 0761d373$', q, re.M)
assert m, 'GG_GAVC_CANDIDAT'
assert f'surse: garda {GSRC}' in q, 'sursa gărzii nu e r2 512c2e68'
assert re.search(r'^\[[0-9:]{8}\] PASS  garda r2 se încarcă prin aceeași comandă: cale /usr/lib/hao/libGGAVCGuard\.dylib, x86_64, compatibilitate 1\.0\.0 ≥ 1\.0\.0$', q, re.M), 'versiunea 1.0.0'
m = re.search(r'^\[[0-9:]{8}\] GG_AOT_MANIFEST=(/[^ ]*/GG-S14/aot/(GG-S14-AOT-manifest-[0-9-]+\.txt)) sha256 ([0-9a-f]{64}); (\d+) fișiere, (\d+) octeți; generația libhao ([0-9a-f]{32})$', q, re.M)
assert m, 'GG_AOT_MANIFEST'
MPATHMB, MNAME, MSHA, ON, OB, GEN = m.group(1), m.group(2), m.group(3), int(m.group(4)), int(m.group(5)), m.group(6)
assert GEN == OGEN, ('generația manifestului nu e L10', GEN)
assert re.search(r'^\[[0-9:]{8}\] GG_AOT_SANDBOX=refuzuri pe /usr/lib/hao în 3 h: 0; ', q, re.M), 'refuzuri pe /usr/lib/hao'
MB_ = open(MPATH, 'rb').read(); assert hashlib.sha256(MB_).hexdigest() == MSHA and os.path.basename(MPATH) == MNAME, 'manifestul nu e cel din raport'
ML = MB_.decode('ascii').split('\n')
assert ML[1] == f'# generatie libhao {OGEN}; fisiere {ON}; octeti {OB}', ML[1]
ent = [l for l in ML if l and not l.startswith('#')]
assert all(re.fullmatch(r'[0-9a-f]{64}  [0-9]+  [0-9a-f]{32}\.aot', l) for l in ent), 'linie nevalidă în manifest'
assert len(ent) == ON and len({l.split()[2] for l in ent}) == ON and sum(int(l.split()[1]) for l in ent) == OB, 'manifest: număr/nume/mărimi'
assert ON >= 900
OMB = OB // 1048576
print('pregatire', PREP, PREPSHA[:8], 'PASS', NPASS, 'garda', ANEW[:8], AUUID, 'manifest', MSHA[:8], ON, OB)

def rd(n, want):
    s = open(os.path.join(SRC, n), encoding='utf-8').read(); assert hashlib.sha256(s.encode()).hexdigest() == want, (n, 'nu e', want[:8]); return s
class T:
    def __init__(self, s): self.s = s
    def rep(self, a, b, n=1):
        c = self.s.count(a); assert c == n, (a[:100], c, n); self.s = self.s.replace(a, b)
    def lines(self, i, j, new):   # înlocuiește liniile i..j (1-based, inclusiv)
        L = self.s.split('\n'); L[i - 1:j] = new.split('\n'); self.s = '\n'.join(L)

# ---------------------------------------------------------------- 1. motorul GG-SNAPSHOT-S14
e = T(rd('GG-SNAPSHOT-S13.command', ENGSHA_S13))
n13 = e.s.count('S13'); n13l = e.s.count('s13')
e.s = e.s.replace('S13', 'S14').replace('s13', 's14')
assert e.s.split('\n')[1].startswith('# GG-SNAPSHOT-S14 r1') and e.s.split('\n')[17] == 'set -u'
e.lines(2, 17, f'''# GG-SNAPSHOT-S14 r1 — tranzacția de sistem a S14 (garda AVC r2 înlocuiește r1 [ISS-034]; cache-urile HAO în usr/lib/hao/aot [ISS-076/073];
# avconferenced, libhao L10, K1n, r5i rămân), pentru Golden Gate E (MacBook Pro 9,1), pe discul E atașat la iMac (MacBook oprit). Motorul S8–S13:
#   1. referința = snapshotul S13 0B3BFE8B (RootTo; GG-S13-Instalare 13.12 04:37; sistemul pornit acum pe MacBook), fixat aici; lanțul păstrat:
#      0B3BFE8B, 3DA267B4 (S12), 41290CA7 (S11), 84C69357 (S10), C717523B, 77A5E856, B5383CCA, 45D942CC, 852213D1, 79F146C4, 46BA8228, CC484768,
#      F237AE10, 46C43500, 473967BD, 224990E0, AC9DC9AB, 0EAC206B, 3E52E2F0, 90FEAB55, BE08ECE5.
#   2. module: A  usr/lib/hao/libGGAVCGuard.dylib  r1 {A1[:8]} -> r2 {ANEW[:8]} (UUID {AUUID[:8]}; versiunea 1.0.0, cea cerută de LC_LOAD_DYLIB din
#                 avconferenced; sursa {GSRC}: grupul blobului prin conversia Apple +streamGroupIDFromStreamGroup:; comutator GGAVCGroupGuardOff)
#              O  usr/lib/hao/aot = cele {ON} cache-uri HAO ({OMB} MB) ale libhao L10 (generația {OGEN[:8]}), copiate de pe Data (/private/var/db/hao,
#                 doar citit) printr-o copie temporară pe iMac, fiecare verificat cu manifestul {MSHA[:8]}. Directorul de sistem e citibil și de
#                 procesele cu sandbox (FaceTime, Telefon, Mail etc. nu pot citi Data: ISS-073). Exact setul manifestului: ce nu e în el se scoate.
#      avconferenced {V13[:8]} (din S13), libhao L10 752866dd, K1n a9e66d03, identitatea r5i 68cacc08, OBJC-GAP r1, symptomsd, libGGGap, Spotlight,
#      ingress, definițiile, if/, lansatorul, trusted-cdhashes: neschimbate, doar verificate. Data: doar citit (definițiile și sursa cache-urilor).
#   3. rootul usr/lib/hao/libGGMetalABI.dylib trebuie să LIPSEASCĂ; 4. Cryptex-ul NU se atinge (perechea S4 7cf929cb, adaptorul 4DEF3949).
# NU atinge: Data (doar citit), OCLP, PSP, EFI (necitit, al proprietarului), KC, Cryptex, libhao, K1, identitatea, avconferenced, macOS în afara
#   căii A și a dosarului usr/lib/hao/aot. Moduri (pe iMac): --selftest (fără disc) · --preflight (citire, dă TOKEN) · --apply --approve TOKEN
#   · --verify · --rollback --approve RTOKEN (A ca în 0B3BFE8B = r1, usr/lib/hao/aot gol ca în 0B3BFE8B; snapshot nou). Niciun snapshot nu se șterge.
# Rapoarte Snap-S14--<mod>-<oră>.txt în ~/Desktop/Golden/GG-SNAPSHOT-S14/rapoarte/. Apelat de GG-ETAPA2/GG-S14-Instalare.command.''')
# a) referința S12 -> S13 și textele etapelor
e.rep('(garda AVC: libGGAVCGuard nou + avconferenced cu LC_LOAD_DYLIB; libhao L10, K1n, identitate r5i neschimbate; referința 3DA267B4 = S12; OBJC-GAP, symptomsd, ingress, definiții, AOT, Data și Cryptex neatinse)',
      f'(garda AVC r2 înlocuiește r1 în libGGAVCGuard; cele {ON} cache-uri HAO în usr/lib/hao/aot; avconferenced 0761d373, libhao L10, K1n, identitate r5i neschimbate; referința 0B3BFE8B = S13; OBJC-GAP, symptomsd, ingress, definiții, Cryptex neatinse; Data doar citit)')
e.rep("echo \"[$(ts)] etape: 0 payload (hash, Mach-O, codesign, exporturi) · fără disc, nimic scris pe disc\"",
      "echo \"[$(ts)] etape: 0 payload (hash, Mach-O, codesign, exporturi, manifestul AOT, autotestul sincronizării AOT) · fără disc, nimic scris pe disc\"")
e.rep('B referința (3DA267B4) + volum viu + Data (doar citire) + inventare', f'B referința (0B3BFE8B) + volum viu + Data (doar citire; cele {ON} cache-uri față de manifest) + inventare')
e.rep('C sistem (libGGAVCGuard + avconferenced)', f'C copia temporară a cache-urilor pe iMac, sistem (libGGAVCGuard r1 -> r2, cele {ON} cache-uri în usr/lib/hao/aot)')
e.rep('C avconferenced și libGGAVCGuard ca în 3DA267B4', 'C libGGAVCGuard ca în 0B3BFE8B (r1), usr/lib/hao/aot ca în 0B3BFE8B (gol)')
e.rep(f'REF_UUID={S12SNAP}     # snapshotul S12 (instalat 13.12 01:47, Dupa-S12 PASS; referința acceptată de proprietar), RootTo acum',
      f'REF_UUID={S13SNAP}     # snapshotul S13 (instalat 13.12 04:37; sistemul pornit acum pe MacBook), RootTo acum')
e.rep('KEEP_SNAPS="3DA267B4:S12 ', 'KEEP_SNAPS="0B3BFE8B:S13 3DA267B4:S12 ')
# b) A: r1 -> r2 (înlocuire); V: rămâne, doar verificat
e.rep('# --- A: garda AVC r1 (GG-HAO-AVC-GROUPGUARD, sursa gg_avc_groupguard.c c7654657), NOUĂ; calificată de GG-S12-GardaAVC-Calificare r2\n'
      'A_REL=usr/lib/hao/libGGAVCGuard.dylib; A_OLD=""\n'
      f'A_NEW={A1}   # FIXAT: GG_GAVC_BUILD\n'
      f'A_SRC="$UH/Desktop/Golden/GG-ETAPA2/build/libGGAVCGuard-{A1[:8]}.dylib"   # copie fixată (o face GG-S14-Instalare din ieșirea calificării)\n'
      f'A_UUID_NEW={A1U}; A_ID=/usr/lib/hao/libGGAVCGuard.dylib; A_NAME=garda-avc-r1\n',
      f'# --- A: garda AVC r1 {A1[:8]} (din S13) -> r2 (GG-HAO-AVC-GROUPGUARD, sursa gg_avc_groupguard.c {GSRC}, versiunea 1.0.0); calificată de GG-S14-Pregatire\n'
      f'A_REL=usr/lib/hao/libGGAVCGuard.dylib; A_OLD={A1}   # r1, UUID {A1U}\n'
      f'A_NEW={ANEW}   # FIXAT: GG_GAVC_BUILD ({PREP})\n'
      f'A_SRC="$UH/Desktop/Golden/GG-ETAPA2/build/libGGAVCGuard-{ANEW[:8]}.dylib"   # copie fixată (o face GG-S14-Instalare din ieșirea pregătirii)\n'
      f'A_UUID_NEW={AUUID}; A_ID=/usr/lib/hao/libGGAVCGuard.dylib; A_NAME=garda-avc-r2\n')
e.rep('# --- V: avconferenced Apple -> + LC_LOAD_DYLIB al gărzii în felia x86_64 (rețeta nr. 12), resemnat ad hoc (identificator, drepturi, flaguri păstrate)\n'
      f'V_REL=usr/libexec/avconferenced; V_OLD={VAPPLE}\n'
      f'V_NEW={V13}   # FIXAT: GG_GAVC_CANDIDAT\n'
      f'V_SRC="$UH/Desktop/Golden/GG-ETAPA2/build/avconferenced-gavc-{V13[:8]}"   # copie fixată (o face GG-S14-Instalare din ieșirea calificării)\n',
      f'# --- V: avconferenced {V13[:8]} (Apple {VAPPLE[:8]} + LC_LOAD_DYLIB /usr/lib/hao/libGGAVCGuard.dylib, din S13) RĂMÂNE: doar verificat\n'
      f'V_REL=usr/libexec/avconferenced; V_OLD={V13}\n'
      'V_NEW=""\n'
      'V_SRC=""\n')
e.rep('A_LIBADD=""; V_LIBADD="> lib /usr/lib/hao/libGGAVCGuard.dylib "', 'A_LIBADD=""; V_LIBADD=""')
e.rep('[[ -n $A_NEW && -n $V_NEW ]] && MODS="${MODS:+$MODS }A V"                          # S14: garda AVC (A înaintea lui V)',
      '[[ -n $A_NEW ]] && MODS="${MODS:+$MODS }A"                                        # S14: garda AVC r2 (doar A; V rămâne, verificat)\n'
      '[[ -n $V_NEW ]] && MODS="${MODS:+$MODS }V"                                        # S14: nu (avconferenced 0761d373 rămâne)')
# c) O: variabilele modulului AOT (setul de fișiere, separat de MODS: are propriile funcții)
e.rep('CUR_IDENT=$I_OLD\n',
      'CUR_IDENT=$I_OLD\n'
      '# --- O: copia de sistem a cache-urilor HAO (AOT v10) ale libhao L10 în usr/lib/hao/aot (GG-ISS-076/073; decizia proprietar 13.12 18:05)\n'
      '#     HAO caută întâi în usr/lib/hao/aot (HAO_AOT_SYS_RO_DIR, aot_policy.c), apoi în /private/var/db/hao; sandbox-ul aplicațiilor permite /usr/lib.\n'
      'O_DIR=usr/lib/hao/aot\n'
      f'O_MAN_SHA={MSHA}   # FIXAT: GG_AOT_MANIFEST ({PREP})\n'
      f'O_MAN="$UH/Desktop/Golden/GG-ETAPA2/build/GG-S14-AOT-manifest-{MSHA[:8]}.txt"   # copie fixată (o face GG-S14-Instalare din {MNAME})\n'
      f'O_N={ON}; O_BYTES={OB}; O_GEN={OGEN}   # generația = LC_UUID libhao L10 (fără cratime), ca în auto-aot.done\n'
      'O_REF_N=0                      # usr/lib/hao/aot în referința S13: gol\n'
      'O_SRC_REL=private/var/db/hao   # sursa: volumul Data al discului E (doar citit)\n')
# d) O: funcțiile (sincronizare exactă fără resturi, verificare, revenire, sursa de pe Data, autotest) + restore_all le folosește
AOTF = r'''# ---- O: cache-urile HAO în usr/lib/hao/aot = exact setul manifestului (fără resturi); sursa: Data (doar citit), printr-o copie temporară pe iMac ----
alog() { [[ ${AOT_Q:-0} == 1 ]] || log "$@"; }
alogf() { if [[ ${AOT_Q:-0} == 1 ]]; then /bin/cat > /dev/null; else logf; fi; }
aot_man_parse() {  # MANIFEST IEȘIRE: „sha mărime nume” pe linie, validat (generația din antet, număr, nume unice, suma mărimilor)
  /usr/bin/grep -qx "# generatie libhao $O_GEN; fisiere $O_N; octeti $O_BYTES" "$1" || { log "  antetul manifestului nu e: generația libhao $O_GEN, $O_N fișiere, $O_BYTES octeți"; return 1; }
  [[ $(/usr/bin/grep -v '^#' "$1" | /usr/bin/grep -c -v -E '^[0-9a-f]{64}  [0-9]+  [0-9a-f]{32}\.aot$') == 0 ]] || { log '  manifestul are linii nevalide'; return 1; }
  /usr/bin/grep -v '^#' "$1" | /usr/bin/awk '{print $1, $2, $3}' > "$2"
  [[ $(/usr/bin/grep -c . "$2") == "$O_N" ]] || { log "  manifestul nu are $O_N cache-uri"; return 1; }
  [[ $(/usr/bin/awk '{print $3}' "$2" | /usr/bin/sort -u | /usr/bin/grep -c .) == "$O_N" ]] || { log '  manifestul are nume duplicate'; return 1; }
  [[ $(/usr/bin/awk '{s+=$2} END{printf "%.0f", s}' "$2") == "$O_BYTES" ]] || { log "  suma mărimilor din manifest nu e $O_BYTES"; return 1; }
}
aot_list() {  # DOSAR -> „sha  nume” pentru fiecare intrare (și cele ascunse), sortat după nume
  ( cd "$1" 2>/dev/null && /bin/ls -A | /usr/bin/tr '\n' '\0' | /usr/bin/xargs -0 /usr/bin/shasum -a 256 2>/dev/null ) | /usr/bin/grep -v '  -$' | /usr/bin/sort -k2
}
aot_check() {  # DOSAR MANIFEST_PARSAT -> 0 dacă DOSAR are exact cache-urile manifestului (sha256), fișiere obișnuite root:wheel 644, fără flags, ACL, xattr
  local d=$1 w n
  w=$(/usr/bin/mktemp -d "$TMPD/ac.XXXXXX") || return 1
  /usr/bin/awk '{print $1 "  " $3}' "$2" | /usr/bin/sort -k2 > "$w/want"
  aot_list "$d" > "$w/have"
  if ! /usr/bin/cmp -s "$w/want" "$w/have"; then
    /usr/bin/diff "$w/want" "$w/have" | /usr/bin/grep '^[<>]' | /usr/bin/head -5 | /usr/bin/sed 's/^/    /' | alogf
    alog "  $d: setul de cache-uri diferă de manifest ($(/usr/bin/grep -c . "$w/have") prezente, $(/usr/bin/grep -c . "$w/want") în manifest)"; return 1
  fi
  n=$(/usr/bin/grep -c . "$w/want"); [[ $n == 0 ]] && return 0
  ( cd "$d" && /bin/ls -A | /usr/bin/tr '\n' '\0' | /usr/bin/xargs -0 /usr/bin/stat -f '%HT|%u:%g|%Lp|%Sf' 2>/dev/null ) | /usr/bin/sed -E 's/\|$/|-/' | /usr/bin/sort | /usr/bin/uniq -c | /usr/bin/sed -E 's/^ +//' > "$w/st"
  [[ $(/usr/bin/grep -c . "$w/st") == 1 ]] && /usr/bin/grep -qx "$n Regular File|0:0|644|-" "$w/st" \
    || { /usr/bin/sed 's/^/    /' "$w/st" | alogf; alog "  $d: atribute neașteptate (așteptat fișiere obișnuite root:wheel 644, fără flags)"; return 1; }
  /bin/ls -le@ "$d" | /usr/bin/grep -E $'^ [0-9]+: |^\t' > "$w/ax"
  [[ ! -s $w/ax ]] || { /usr/bin/head -3 "$w/ax" | /usr/bin/sed 's/^/    /' | alogf; alog "  $d: ACL sau xattr pe cache-uri"; return 1; }
}
aot_src_check() {  # SURSĂ MANIFEST_PARSAT [COPIE]: fiecare cache din manifest e în SURSĂ cu mărimea și sha-ul lui; cu COPIE îl copiază acolo și verifică copia
  local s=$1 c=${3:-} h z n f bad=0
  [[ -z $c ]] || /bin/mkdir -p "$c" || return 1
  while read -r h z n; do
    f="$s/$n"
    if [[ ! -f $f || -L $f || $(/usr/bin/stat -f %z "$f" 2>/dev/null) != "$z" ]]; then bad=$((bad + 1)); [[ $bad -le 5 ]] && alog "    lipsește sau are altă mărime: $n"; continue; fi
    if [[ -n $c ]]; then /bin/cat "$f" > "$c/$n" || { bad=$((bad + 1)); continue; }; f="$c/$n"; fi
    [[ $(sha "$f") == "$h" ]] || { bad=$((bad + 1)); [[ $bad -le 5 ]] && alog "    sha diferit de manifest: $n"; }
  done < "$2"
  [[ $bad == 0 ]] || { alog "  $bad cache-uri din manifest lipsesc sau diferă în $s"; return 1; }
}
aot_put() {  # ȚINTĂ SURSĂ MANIFEST_PARSAT: ȚINTA devine exact setul manifestului: ce nu e în manifest se scoate (fără resturi), ce lipsește sau diferă se scrie
  local d=$1 s=$2 m=$3 f h z n t nw=0 nr=0 nk=0
  [[ -d $d ]] || { log "  lipsește $d"; return 1; }
  /usr/bin/awk '{print $3}' "$m" | /usr/bin/sort > "$TMPD/aot-want.names"
  /bin/ls -A "$d" | /usr/bin/sort > "$TMPD/aot-have.names"
  while IFS= read -r f; do [[ -n $f ]] || continue
    /usr/bin/chflags -h 0 "$d/$f" 2>/dev/null; /bin/rm -f "$d/$f"
    [[ ! -e $d/$f && ! -L $d/$f ]] || { log "  nu pot scoate $f din $d"; return 1; }
    nr=$((nr + 1)); alog "  scos (nu e în manifest): $f"
  done < <(/usr/bin/comm -23 "$TMPD/aot-have.names" "$TMPD/aot-want.names")
  while read -r h z n; do
    if [[ -f $d/$n && ! -L $d/$n && $(sha "$d/$n") == "$h" ]]; then nk=$((nk + 1)); continue; fi
    t=$(/usr/bin/mktemp "$d/.gg-aot-XXXXXX") || { log "  nu pot crea un temporar în $d"; return 1; }
    { /bin/cat "$s/$n" > "$t" && /usr/sbin/chown 0:0 "$t" && /bin/chmod 644 "$t"; } || { /bin/rm -f "$t"; log "  nu pot scrie temporarul pentru $n"; return 1; }
    /usr/bin/xattr -c "$t" 2>/dev/null
    [[ $(sha "$t") == "$h" ]] || { /bin/rm -f "$t"; log "  temporarul pentru $n nu are sha-ul din manifest"; return 1; }
    [[ -e $d/$n || -L $d/$n ]] && /usr/bin/chflags -h 0 "$d/$n" 2>/dev/null
    /bin/mv -f "$t" "$d/$n" || { /bin/rm -f "$t"; log "  nu pot pune $n (mv refuzat)"; return 1; }
    nw=$((nw + 1))
  done < "$m"
  /bin/sync
  alog "  $O_DIR: $nw cache-uri scrise, $nk deja corecte, $nr scoase (nu erau în manifest)"
}
aot_restore() {  # ȚINTĂ REFERINȚĂ: ȚINTA ca dosarul din referință (ce e în plus se scoate, inclusiv temporarele; ce lipsește sau diferă se pune din referință)
  local d=$1 r=$2 f t rc=0 nr=0 np=0
  [[ -d $d ]] || { log "  lipsește $d"; return 1; }
  /bin/ls -A "$r" 2>/dev/null | /usr/bin/sort > "$TMPD/aot-ref.names"
  /bin/ls -A "$d" | /usr/bin/sort > "$TMPD/aot-cur.names"
  while IFS= read -r f; do [[ -n $f ]] || continue
    /usr/bin/chflags -h 0 "$d/$f" 2>/dev/null; /bin/rm -f "$d/$f"
    if [[ -e $d/$f || -L $d/$f ]]; then log "  nu pot scoate $f din $d"; rc=1; else nr=$((nr + 1)); fi
  done < <(/usr/bin/comm -23 "$TMPD/aot-cur.names" "$TMPD/aot-ref.names")
  while IFS= read -r f; do [[ -n $f ]] || continue
    [[ -f $d/$f && ! -L $d/$f && $(sha "$d/$f") == "$(sha "$r/$f")" && "$(attr_sig "$d/$f")" == "$(attr_sig "$r/$f")" ]] && continue
    t=$(/usr/bin/mktemp "$d/.gg-aot-XXXXXX") || { rc=1; continue; }
    if /bin/cat "$r/$f" > "$t" && copy_attrs "$r/$f" "$t" && [[ $(sha "$t") == "$(sha "$r/$f")" ]] && /bin/mv -f "$t" "$d/$f"; then np=$((np + 1)); else /bin/rm -f "$t"; log "  nu pot pune la loc $f"; rc=1; fi
  done < "$TMPD/aot-ref.names"
  /bin/sync
  alog "  $O_DIR ca în referință: $nr scoase, $np puse la loc din referință ($(nfiles "$r") în referință)"
  return $rc
}
mech_aot() {  # autotest pe dosare sintetice: aot_put (scoate ce nu e în manifest și temporarele, scrie restul), aot_check (respinge un cache schimbat), aot_restore
  local AOT_Q=1 w rc=0 a=00000000000000000000000000000001.aot b=00000000000000000000000000000002.aot c=0000000000000000000000000000000f.aot
  w=$(/usr/bin/mktemp -d /private/tmp/gg-snapaot.XXXXXX) || return 1
  /bin/mkdir -p "$w/src" "$w/viu" "$w/ref" && /bin/chmod 755 "$w/viu" "$w/ref" || rc=1
  printf 'A' > "$w/src/$a"; printf 'BB' > "$w/src/$b"; printf 'vechi' > "$w/ref/$c"; /usr/sbin/chown 0:0 "$w/ref/$c"; /bin/chmod 644 "$w/ref/$c"
  /bin/cat "$w/ref/$c" > "$w/viu/$c"; copy_attrs "$w/ref/$c" "$w/viu/$c" || rc=1
  printf 'x' > "$w/viu/.gg-aot-rest"
  { printf '%s 1 %s\n' "$(sha "$w/src/$a")" "$a"; printf '%s 2 %s\n' "$(sha "$w/src/$b")" "$b"; } > "$w/man"
  aot_put "$w/viu" "$w/src" "$w/man" || rc=1
  aot_check "$w/viu" "$w/man" || rc=1
  [[ ! -e $w/viu/$c && ! -e $w/viu/.gg-aot-rest && $(nfiles "$w/viu") == 2 ]] || rc=1
  printf 'X' > "$w/viu/$a"; aot_check "$w/viu" "$w/man" && rc=1
  /bin/chmod 664 "$w/viu/$b"; aot_put "$w/viu" "$w/src" "$w/man" || rc=1; aot_check "$w/viu" "$w/man" && rc=1
  /bin/chmod 644 "$w/viu/$b"; aot_check "$w/viu" "$w/man" || rc=1
  aot_restore "$w/viu" "$w/ref" || rc=1
  [[ "$(aot_list "$w/viu")" == "$(aot_list "$w/ref")" && $(nfiles "$w/viu") == 1 ]] || rc=1
  /bin/rm -rf "${w:?}"; return $rc
}
restore_all() {  # MOUNT REFMOUNT: fișierele tranzacției ca în referință'''
e.rep('restore_all() {  # MOUNT REFMOUNT: fișierele tranzacției ca în referință', AOTF)
e.rep('''  for r in $SYSF; do if [[ -n $(old_of "$r") ]]; then swap_from_ref "$1" "$r" "$2" || ok=0; else remove_new "$1" "$r" || ok=0; fi; done\n''',
      '''  for r in $SYSF; do if [[ -n $(old_of "$r") ]]; then swap_from_ref "$1" "$r" "$2" || ok=0; else remove_new "$1" "$r" || ok=0; fi; done\n'''
      '''  [[ -n $O_MAN_SHA ]] && { aot_restore "$1/$O_DIR" "$2/$O_DIR" || ok=0; }\n''')
# e) [0]: manifestul (toate modurile) și autotestul sincronizării AOT
e.rep('''  log 'autotest mecanisme (atribute pe fișiere sintetice)...'; mech_attr || die 'autotestul atributelor a eșuat.'; log 'autotest: ✓'\nfi\n''',
      '''  log 'autotest mecanisme (atribute pe fișiere sintetice)...'; mech_attr || die 'autotestul atributelor a eșuat.'; log 'autotest: ✓'\nfi\n'''
      '''if [[ -n $O_MAN_SHA ]]; then
  if [[ -f $O_MAN && $(sha "$O_MAN") == "$O_MAN_SHA" ]] && aot_man_parse "$O_MAN" "$TMPD/aot-man.txt"; then
    log "AOT: manifestul ${O_MAN_SHA:0:12} ($(/usr/bin/basename "$O_MAN")): $O_N cache-uri, $((O_BYTES / 1048576)) MB, generația libhao $O_GEN ✓"
  elif [[ $MODE == --rollback ]]; then log "AOT: manifestul lipsește sau diferă (informativ: la revenire $O_DIR se aduce ca în referință, fără manifest)"
  else die "manifestul AOT $O_MAN lipsește, diferă de ${O_MAN_SHA:0:8} sau nu e valid."; fi
  [[ $(printf '%s' "$CUR_LIB_UUID" | /usr/bin/tr -d '-' | /usr/bin/tr 'A-F' 'a-f') == "$O_GEN" ]] || die "generația manifestului ($O_GEN) nu e LC_UUID-ul libhao $CUR_LIB_UUID."
  if [[ $MODE == --selftest || $MODE == --preflight || $MODE == --apply ]]; then
    log 'autotest sincronizare AOT (scoate ce nu e în manifest, respinge un cache schimbat, revine exact la referință) pe dosare sintetice...'
    mech_aot || die 'autotestul sincronizării AOT a eșuat.'; log 'autotest AOT: ✓'
  fi
fi
''')
# f) [B] referința: absențele (fără cache-uri în referință, starea S13) și dosarul aot
e.rep('''[[ -z $bad ]] && log 'absențe: hao-cache-provider, *.region, *.swmd, *.aot9 și cache-uri în usr/lib/hao/aot — niciunul ✓' || { printf '%s\\n' "$bad" | /usr/bin/sed 's/^/    /' | logf; die 'găsit sidecar / regiune / AOT în sistem: în afara planului R5.'; }\n''',
      '''[[ -z $bad ]] && log 'absențe în referință: hao-cache-provider, *.region, *.swmd, *.aot9 și cache-uri în usr/lib/hao/aot — niciunul ✓ (starea S13)' || { printf '%s\\n' "$bad" | /usr/bin/sed 's/^/    /' | logf; die 'găsit sidecar / regiune / AOT în referință: nu e starea S13.'; }\n'''
      '''[[ -d $sm/$O_DIR && $(/usr/bin/stat -f '%u:%g %Lp' "$sm/$O_DIR") == '0:0 755' && $(nfiles "$sm/$O_DIR") == "$O_REF_N" && -z $(/bin/ls -lde "$sm/$O_DIR" | /usr/bin/grep -E '^ [0-9]+: ') ]] \\
  && log "$O_DIR în referință: root:wheel 755, fără ACL, $O_REF_N fișiere ✓" || die "$O_DIR din referință nu e root:wheel 755 fără ACL cu $O_REF_N fișiere."\n''')
# g) [B] volumul viu: dosarul aot ca în referință, spațiul pe discul E și pe iMac
e.rep('''  log "  lansator usr/libexec/hao (neatins): $(sha "$sm/usr/libexec/hao" | /usr/bin/cut -c1-12)"\n''',
      '''  log "  lansator usr/libexec/hao (neatins): $(sha "$sm/usr/libexec/hao" | /usr/bin/cut -c1-12)"\n'''
      '''  if [[ -n $O_MAN_SHA ]]; then
    [[ -d $mpt/$O_DIR && $(/usr/bin/stat -f '%u:%g %Lp' "$mpt/$O_DIR") == '0:0 755' && "$(aot_list "$mpt/$O_DIR")" == "$(aot_list "$sm/$O_DIR")" && -z $(/bin/ls -lde "$mpt/$O_DIR" | /usr/bin/grep -E '^ [0-9]+: ') ]] \\
      && log "  $O_DIR pe volumul viu: root:wheel 755, fără ACL, ca în referință ($O_REF_N fișiere) ✓" || die "$O_DIR pe volumul viu nu e ca în referință."
    EF=$(/bin/df -k "$mpt" | /usr/bin/awk 'NR==2{print $4}'); EN=$(( O_BYTES / 1024 + 4194304 ))
    [[ -n $EF && $EF -ge $EN ]] && log "  spațiu liber pe discul E: $((EF / 1048576)) GB ≥ $((EN / 1048576)) GB (cache-urile + 4 GB) ✓" || die "spațiu liber pe discul E ${EF:-?} KB < $EN KB."
    TF=$(/bin/df -k /private/tmp | /usr/bin/awk 'NR==2{print $4}'); TN=$(( O_BYTES / 1024 + 2097152 ))
    [[ -n $TF && $TF -ge $TN ]] && log "  spațiu liber pe iMac pentru copia temporară: $((TF / 1048576)) GB ≥ $((TN / 1048576)) GB ✓" || die "spațiu liber pe iMac ${TF:-?} KB < $TN KB (copia temporară a cache-urilor)."
  fi\n''')
# h) [B] Data: cache-urile față de manifest (preflight: doar citire; apply: copia temporară pe iMac, verificată)
e.rep('''  log "  AOT (informativ, neatins): $(/usr/bin/find "$DMP/private/var/db/hao" -maxdepth 1 -name '*.aot' 2>/dev/null | /usr/bin/wc -l | /usr/bin/tr -d ' ') cache-uri în private/var/db/hao"\n  # handover''',
      '''  log "  AOT pe Data (neatins): $(/usr/bin/find "$DMP/private/var/db/hao" -maxdepth 1 -name '*.aot' 2>/dev/null | /usr/bin/wc -l | /usr/bin/tr -d ' ') cache-uri în private/var/db/hao"\n'''
      '''  if [[ -n $O_MAN_SHA ]]; then
    AD="$DMP/$O_SRC_REL"
    /usr/bin/grep -q "^libhao $O_GEN" "$AD/auto-aot.done" 2>/dev/null && log "  AOT pe Data: auto-aot.done = generația libhao $O_GEN ✓" || die "auto-aot.done de pe Data nu e al generației libhao $O_GEN."
    if [[ $MODE == --preflight ]]; then
      step 1800 "cele $O_N cache-uri de pe Data față de manifest (sha256, doar citire)" aot_src_check "$AD" "$TMPD/aot-man.txt" || die "cache-urile de pe Data nu corespund manifestului ${O_MAN_SHA:0:8}: refă GG-S14-Pregatire."
    else
      step 1800 "copiez cele $O_N cache-uri de pe Data într-un dosar temporar pe iMac (fiecare verificat cu sha256)" aot_src_check "$AD" "$TMPD/aot-man.txt" "$TMPD/aot" || die "copia temporară a cache-urilor nu corespunde manifestului ${O_MAN_SHA:0:8}."
    fi
    log "  AOT: cele $O_N cache-uri de pe Data = manifestul ${O_MAN_SHA:0:8} ✓ (pe Data în afara manifestului: $(( $(/usr/bin/find "$AD" -maxdepth 1 -name '*.aot' 2>/dev/null | /usr/bin/wc -l) - O_N )); Data rămâne neatins)"
  fi
  # handover''')
# i) L: textul despre AOT când libhao nu se schimbă
e.rep('else log "L: libhao neschimbat ${CUR_LIBHAO:0:12} (UUID $CUR_LIB_UUID); AOT neatins (cache-urile rămân valabile)"; fi',
      'else log "L: libhao neschimbat ${CUR_LIBHAO:0:12} (UUID $CUR_LIB_UUID); cache-urile AOT rămân valabile (aceeași generație), copia lor de sistem: modulul O"; fi')
# j) căile așteptate: + cache-urile manifestului și cele din referință (dacă ar exista, ar fi scoase)
e.rep('''  for r in $SYSF; do echo "/$r"; done > "$CK/expected-paths.txt"\n''',
      '''  for r in $SYSF; do echo "/$r"; done > "$CK/expected-paths.txt"\n'''
      '''  [[ -n $O_MAN_SHA ]] && { /usr/bin/awk -v d="/$O_DIR" '{print d "/" $3}' "$TMPD/aot-man.txt"; /bin/ls -A "$sm/$O_DIR" 2>/dev/null | /usr/bin/sed "s|^|/$O_DIR/|"; } >> "$CK/expected-paths.txt"\n''')
# k) TOKEN-urile includ manifestul
e.rep(':$MODS:$(news):$Y_LINK:', ':$MODS:$(news):aot=$O_MAN_SHA:$Y_LINK:', n=2)
# l) [C]: cache-urile după fișierele modulelor; verificarea înainte de bless
e.rep('''  for x in $MODS; do case $x in C|D) ;; *) put_new "$(mv_ $x REL)" || die "scrierea $(mv_ $x REL) a eșuat.";; esac; done\n''',
      '''  for x in $MODS; do case $x in C|D) ;; *) put_new "$(mv_ $x REL)" || die "scrierea $(mv_ $x REL) a eșuat.";; esac; done\n'''
      '''  if [[ -n $O_MAN_SHA ]]; then SYS_TOUCHED=1
    step 1800 "cele $O_N cache-uri în $O_DIR (exact setul manifestului, fără resturi)" aot_put "$mpt/$O_DIR" "$TMPD/aot" "$TMPD/aot-man.txt" || die "scrierea cache-urilor în $O_DIR a eșuat."
  fi\n''')
e.rep('''  refif_ok "$mpt" && log '    if/: cele 9 unități neatinse ✓' || die 'if/ s-a schimbat.'\n''',
      '''  refif_ok "$mpt" && log '    if/: cele 9 unități neatinse ✓' || die 'if/ s-a schimbat.'\n'''
      '''  if [[ -n $O_MAN_SHA ]]; then step 1200 "$O_DIR față de manifest" aot_check "$mpt/$O_DIR" "$TMPD/aot-man.txt" \\
    && log "    $O_DIR: exact cele $O_N cache-uri din manifest (sha256, root:wheel 644, fără flags, ACL, xattr) ✓" || die "$O_DIR nu corespunde manifestului."; fi\n''')
# m) [E]: snapshotul nou (cache-urile) și revenirea (dosarul ca în referință); referința intactă
e.rep('''    refif_ok "$ns" && log '  if/: cele 9 unități ca în referință ✓' || { log '  if/ diferit ✗'; ok=0; }\n''',
      '''    refif_ok "$ns" && log '  if/: cele 9 unități ca în referință ✓' || { log '  if/ diferit ✗'; ok=0; }\n'''
      '''    if [[ -n $O_MAN_SHA ]]; then
      if [[ -s $TMPD/aot-man.txt ]] && step 1200 "$O_DIR în snapshotul nou față de manifest" aot_check "$ns/$O_DIR" "$TMPD/aot-man.txt"; then
        log "  $O_DIR: exact cele $O_N cache-uri din manifestul ${O_MAN_SHA:0:8} (sha256, root:wheel 644, fără flags, ACL, xattr) ✓"
      else log "  $O_DIR diferit de manifest ✗"; ok=0; fi
      [[ $(/usr/bin/stat -f '%u:%g %Lp' "$ns/$O_DIR") == '0:0 755' && -z $(/bin/ls -lde "$ns/$O_DIR" | /usr/bin/grep -E '^ [0-9]+: ') ]] && log "  $O_DIR: root:wheel 755, fără ACL ✓" || { log "  $O_DIR: proprietar, mod sau ACL greșit ✗"; ok=0; }
    fi\n''')
e.rep('''    for r in $SYSF $L_REL $G_REL; do [[ $(sha "$ns/$r") == "$(sha "$sm/$r")" ]] && log "  $r = $REF_SHORT ✓" || { log "  $r ≠ $REF_SHORT ✗"; ok=0; }; done\n''',
      '''    for r in $SYSF $L_REL $G_REL; do [[ $(sha "$ns/$r") == "$(sha "$sm/$r")" ]] && log "  $r = $REF_SHORT ✓" || { log "  $r ≠ $REF_SHORT ✗"; ok=0; }; done\n'''
      '''    [[ -z $O_MAN_SHA || "$(aot_list "$ns/$O_DIR")" == "$(aot_list "$sm/$O_DIR")" ]] && log "  $O_DIR = $REF_SHORT ($(nfiles "$ns/$O_DIR") fișiere) ✓" || { log "  $O_DIR ≠ $REF_SHORT ✗"; ok=0; }\n''')
e.rep('''&& $(sha "$sm/$V_REL") == "$V_OLD" && ! -e $sm/$A_REL && -L $sm/$Y_REL && $(/usr/bin/readlink "$sm/$Y_REL") == "$Y_LINK" ]] && refif_ok "$sm"''',
      '''&& $(sha "$sm/$V_REL") == "$V_OLD" && $(sha "$sm/$A_REL") == "$A_OLD" && -L $sm/$Y_REL && $(/usr/bin/readlink "$sm/$Y_REL") == "$Y_LINK" && $(nfiles "$sm/$O_DIR") == "$O_REF_N" ]] && refif_ok "$sm"''')
# n) [E] după aplicare: avconferenced neschimbat, explicit
e.rep('''    if [[ " $MODS " != *" L "* ]]; then [[ $(sha "$ns/$L_REL") == "$CUR_LIBHAO" ]] && log "  libhao = ${CUR_LIBHAO:0:8} (neschimbat) ✓" || { log '  libhao schimbat ✗'; ok=0; }; fi\n''',
      '''    if [[ " $MODS " != *" L "* ]]; then [[ $(sha "$ns/$L_REL") == "$CUR_LIBHAO" ]] && log "  libhao = ${CUR_LIBHAO:0:8} (neschimbat) ✓" || { log '  libhao schimbat ✗'; ok=0; }; fi\n'''
      '''    if [[ " $MODS " != *" V "* ]]; then [[ $(sha "$ns/$V_REL") == "$V_OLD" ]] && log "  avconferenced = ${V_OLD:0:8} (neschimbat, încarcă garda) ✓" || { log '  avconferenced schimbat ✗'; ok=0; }; fi\n''')
# o) textele referinței
e.rep('log "=== GG-SNAPSHOT-S14 (S14, peste S12) $MODE', 'log "=== GG-SNAPSHOT-S14 (S14, peste S13) $MODE')
e.rep('referința = snapshotul S12 $REF_SHORT;', 'referința = snapshotul S13 $REF_SHORT;')
e.rep('log "module în S14: ${MODS:-niciunul};', 'log "module în S14: ${MODS:-niciunul}$([[ -n $O_MAN_SHA ]] && echo " + O ($O_N cache-uri în $O_DIR)");')
e.rep('(S12) ---"', '(S13) ---"')
e.rep('nu $REF_SHORT = S12 (starea', 'nu $REF_SHORT = S13 (starea')
e.rep('(starea S12; gol = absent)', '(starea S13; gol = absent)')
e.rep('(starea S12)."', '(starea S13)."')
e.rep('# --- copii independente pe iMac ale fișierelor S12 peste care scrie S14 (referința de rollback rămâne snapshotul 3DA267B4)',
      '# --- copii independente pe iMac ale fișierelor S13 peste care scrie S14 (referința de rollback rămâne snapshotul 0B3BFE8B)')
e.rep('CP4="$OUT/copii-S12"', 'CP4="$OUT/copii-S13"')
e.rep('log "copie S12 pe iMac', 'log "copie S13 pe iMac')
e.rep('die "copia $b din S12 nu', 'die "copia $b din S13 nu')
e.rep("niciun snapshot de dinainte șters (3DA267B4, ", "niciun snapshot de dinainte șters (0B3BFE8B, 3DA267B4, ")
# p) dovada JSON: AOT
e.rep('LJ=$CUR_LIBHAO; AJ=neatins; fi', 'LJ=$CUR_LIBHAO; AJ="Data neatinsa (sursa copiei de sistem, doar citita); copia de sistem: vezi aot_sistem"; fi')
e.rep('''        printf '},\\n'\n''',
      '''        printf '},\\n'\n'''
      '''        printf '  "aot_sistem": {"cale": "/%s", "manifest": "%s", "fisiere": %s, "octeti": %s, "generatie_libhao": "%s", "sursa": "Data /%s (neatinsa)", "inainte": "%s fisiere (referinta)", "regula": "exact setul manifestului; ce nu e in manifest se scoate la fiecare tranzactie (fara resturi)"},\\n' "$O_DIR" "$O_MAN_SHA" "$O_N" "$O_BYTES" "$O_GEN" "$O_SRC_REL" "$O_REF_N"\n''')
e.rep('"GG-S14-Instalare --revenire (GG-SNAPSHOT-S14 --rollback: libGGAVCGuard scos, avconferenced din 3DA267B4, snapshot nou cu continutul S12); Cryptex si Data neatinse de S14"',
      '"GG-S14-Instalare --revenire (GG-SNAPSHOT-S14 --rollback: libGGAVCGuard r1 din 0B3BFE8B, usr/lib/hao/aot gol ca in 0B3BFE8B, snapshot nou cu continutul S13); Cryptex si Data neatinse de S14"')
# q) liniile de verdict
e.rep('log \'\'; log "GG_SNAP_S14_PREFLIGHT=PASS (S14: module $MODS; libhao L10, K1n, identitate r5i, OBJC-GAP, symptomsd, libGGGap, Spotlight, ingress, definiții, AOT, Cryptex neatinse;',
      'log \'\'; log "GG_SNAP_S14_PREFLIGHT=PASS (S14: module $MODS + O (cele $O_N cache-uri de pe Data = manifestul ${O_MAN_SHA:0:8}); avconferenced ${V_OLD:0:8}, libhao L10, K1n, identitate r5i, OBJC-GAP, symptomsd, libGGGap, Spotlight, ingress, definiții, Cryptex neatinse;')
a = e.s.index('log "GG_SNAP_S14_APLICARE=PASS (S14; snapshot nou $rt selectat pentru pornire;'); b = e.s.index('\n', a)
e.s = e.s[:a] + ('log "GG_SNAP_S14_APLICARE=PASS (S14; snapshot nou $rt selectat pentru pornire; module $MODS (garda AVC: $A_NAME ${A_OLD:0:8} -> ${A_NEW:0:8}) + O ($O_DIR: exact cele $O_N cache-uri din manifestul ${O_MAN_SHA:0:8}); '
                 'avconferenced ${V_OLD:0:8}, libhao L10 ${CUR_LIBHAO:0:8}, K1n ${K_OLD:0:8}, identitate r5i ${I_OLD:0:8}, OBJC-GAP r1, symptomsd, libGGGap, Spotlight, ingress, definiții, Data și Cryptex neatinse; '
                 '0B3BFE8B, 3DA267B4, 41290CA7, 84C69357, C717523B, 77A5E856, B5383CCA, 45D942CC, 852213D1, 79F146C4, 46BA8228, CC484768, F237AE10, 46C43500, 473967BD, 224990E0, AC9DC9AB, 0EAC206B, 3E52E2F0, 90FEAB55 și BE08ECE5 păstrate; niciun snapshot șters; OCLP/PSP neschimbate)."') + e.s[b:]
e.rep('NOT_VERIFIED (nm indisponibil pe iMac; calificate de GG-S12-GardaAVC-Calificare)"', 'NOT_VERIFIED (nm indisponibil pe iMac; testate de GG-S14-Pregatire)"')
# r) audit: orice S12/S13 rămas trebuie să fie istoric legitim; nimic din r1/S13 nu rămâne activ
REFOK = ('0B3BFE8B:S13 3DA267B4:S12', '(S12), 41290CA7', 'Motorul S8–S13', 'GG-S13-Instalare 13.12', 'snapshotul S13', 'peste S13', '(S13) ---', '= S13 (starea',
         '(starea S13', 'fișierelor S13 peste', 'copii-S13', 'copie S13 pe', 'din S13 nu', 'continutul S13', '= S13;', 'instalat în S12', 'fixată de GG-S12-Instalare',
         'din S12, doar', 'din S13)', '(din S13)', 'referința S13: gol', 'nu e starea S13', '(starea S13)')
for l in e.s.split('\n'):
    if 'S12' in l or 'S13' in l: assert any(k in l for k in REFOK), l
for bad in ('A_OLD=""', '}A V"', 'garda-avc-r1', 'V_LIBADD="> lib', 'libGGAVCGuard scos', 'ca în 3DA267B4', '! -e $sm/$A_REL', f'V_NEW={V13}', 'AJ=neatins', 'AOT neatins (cache'):
    assert bad not in e.s, bad
assert e.s.count('aot=$O_MAN_SHA') == 2 and e.s.count('aot_restore "$1/$O_DIR"') == 1
ENG = e.s
os.makedirs(DST, exist_ok=True)
open(os.path.join(DST, 'GG-SNAPSHOT-S14.command'), 'w', encoding='utf-8').write(ENG)
ESHA = hashlib.sha256(ENG.encode('utf-8')).hexdigest()
print('motor', ESHA[:8], 'S13->S14:', n13, n13l)

# ---------------------------------------------------------------- 2. GG-S14-Instalare
i = T(rd('GG-S13-Instalare.command', INSSHA_S13))
n13i = i.s.count('S13')
i.s = i.s.replace('S13', 'S14').replace('s13', 's14')
assert i.s.split('\n')[1].startswith('# GG-S14-Instalare r1') and i.s.split('\n')[14] == 'set -u'
i.lines(2, 14, f'''# GG-S14-Instalare r1 — instalarea S14, pe iMac, din contul obișnuit, cu MacBook-ul OPRIT și discul E atașat. Parola iMac-ului O DATĂ.
#   Pornirea comenzii = GO-ul fizic unic. Două reparații într-o singură tranzacție GG-SNAPSHOT-S14 (--selftest fără disc, --preflight, apoi NUMAI
#   la PASS --apply cu TOKEN-ul lui), snapshot nou peste S13 0B3BFE8B:
#   - GG-ISS-076/073 (apelul apare pe MacBook după 11–15 s: FaceTime și Telefon pornesc fără cache-ul HAO, pe care sandbox-ul nu le lasă să-l
#     citească din /private/var/db/hao): cele {ON} cache-uri ale libhao L10 se copiază în usr/lib/hao/aot (exact manifestul {MSHA[:8]}; Data doar citit).
#   - GG-ISS-034 (FaceTime cu iPhone-ul fără sunet și imagine): usr/lib/hao/libGGAVCGuard.dylib r1 {A1[:8]} -> r2 {ANEW[:8]} (versiunea 1.0.0).
#   avconferenced {V13[:8]}, libhao L10, K1n, identitatea r5i, Cryptex (perechea S4 7cf929cb), KC, OBJC-GAP, symptomsd, ingress, definițiile: neatinse.
#   Precondiție: GG-S14-Pregatire PASS 21/0 ({PREP}), fixat prin sha, cu exact garda și manifestul de mai sus.
# NU atinge: Cryptex, Data (doar citit), KC, OCLP, PSP, EFI (necitit); niciun snapshot nu se șterge (0B3BFE8B … BE08ECE5 rămân).
# Revenire la S13 (disc tot la iMac): bash ~/Desktop/Golden/GG-ETAPA2/GG-S14-Instalare.command --revenire
#   (GG-SNAPSHOT-S14 --rollback: snapshot nou cu conținutul S13 0B3BFE8B, selectat pentru pornire). Comutator fără reinstalare: GGAVCGroupGuardOff.
# După pornire: GG-S14-Dupa (întârzierea apelurilor FaceTime și de mobil, garda r2, regresii).
# Raport: ~/Desktop/Golden/GG-ETAPA2/rapoarte/Instalare-S14-<ora>.txt. Linia finală: GG_S14_INSTALARE=PASS|FAIL.''')
i.rep('S="$G/GG-SNAPSHOT-S14/GG-SNAPSHOT-S14.command"; SSHA=52f8559445000cf2c3de5e00fd24b19c8d00650bfb124eddb1a325abbab26f98',
      f'S="$G/GG-SNAPSHOT-S14/GG-SNAPSHOT-S14.command"; SSHA={ESHA}')
a = i.s.index('QREP="$R/rapoarte/GardaAVC-Calificare-20261213-042741.txt"'); b = i.s.index('SYS_UUID=')
i.s = i.s[:a] + (f'PREP="$R/rapoarte/{PREP}"; PREPSHA={PREPSHA}\n'
                 f'ASHA={ANEW}; AUUID={AUUID}; VAVC={V13}\n'
                 'AF="$R/build/libGGAVCGuard-${ASHA:0:8}.dylib"\n'
                 f'MSRC="$G/GG-S14/aot/{MNAME}"; MSHA={MSHA}; ON={ON}; OB={OB}; OGEN={OGEN}\n'
                 'MF="$R/build/GG-S14-AOT-manifest-${MSHA:0:8}.txt"\n') + i.s[b:]
i.rep(f'REF_SNAP={S12SNAP}', f'REF_SNAP={S13SNAP}')
i.rep('KEEP="3DA267B4 ', 'KEEP="0B3BFE8B 3DA267B4 ')
i.rep('echo "=== revenire: GG-SNAPSHOT-S14 --rollback (avconferenced Apple și fără gardă, ca în S12 3DA267B4, snapshot nou)"',
      'echo "=== revenire: GG-SNAPSHOT-S14 --rollback (garda r1 și usr/lib/hao/aot gol, ca în S13 0B3BFE8B, snapshot nou)"')
i.rep('nimic de revenit (MacBook-ul e pe S12)"', 'nimic de revenit (MacBook-ul e pe S13)"')
i.rep('fin "PASS revenire: snapshot nou cu conținutul S12 3DA267B4 (libhao L10, avconferenced Apple, fără libGGAVCGuard), selectat pentru pornire"',
      'fin "PASS revenire: snapshot nou cu conținutul S13 0B3BFE8B (garda r1 3ca93b44, avconferenced 0761d373, libhao L10, usr/lib/hao/aot gol), selectat pentru pornire"')
i.rep('# precondițiile: cele trei probe private, pe exact sha-urile de mai sus; copiile fixate', '# precondiția: GG-S14-Pregatire PASS pe exact garda și manifestul de mai sus; copiile fixate')
a = i.s.index('[[ -f $QREP && $(sha "$QREP") == "$QREPSHA" ]]'); b = i.s.index('parola\nsnapl "$DEV"')
i.s = i.s[:a] + '''[[ -f $PREP && $(sha "$PREP") == "$PREPSHA" ]] || stop "raportul pregătirii $(basename "$PREP") lipsește sau diferă (așteptat ${PREPSHA:0:8}); nu instalez nimic"
grep -q 'GG_S14_PREGATIRE r1 start' "$PREP" && grep -q '] GG_S14_PREGATIRE=PASS$' "$PREP" && grep -q '] REZULTAT: PASS=21 FAIL=0$' "$PREP" \\
  && grep -qF "GG_GAVC_BUILD=libGGAVCGuard.dylib sha256 $ASHA UUID $AUUID; " "$PREP" \\
  && grep -qF "GG_GAVC_V=avconferenced $VAVC (S13, neschimbat; LC_LOAD_DYLIB /usr/lib/hao/libGGAVCGuard.dylib compat 1.0.0)" "$PREP" \\
  && grep -qF "GG_GAVC_CANDIDAT=garda r2 libGGAVCGuard.dylib sha256 $ASHA UUID $AUUID; în " "$PREP" \\
  && grep -qF "/GG-S14/aot/$(basename "$MSRC") sha256 $MSHA; $ON fișiere, $OB octeți; generația libhao $OGEN" "$PREP" \\
  && grep -qF '] GG_AOT_SANDBOX=refuzuri pe /usr/lib/hao în 3 h: 0; ' "$PREP" \\
  || stop "pregătirea nu e PASS 21/0 pe garda r2 ${ASHA:0:8} și manifestul ${MSHA:0:8} (vezi $(basename "$PREP")); nu instalez nimic"
QB=$(sed -n 's/.*GG_GAVC_CANDIDAT=garda r2 .* \\(\\/[^ ]*\\)\\/out (neinstalat); .*/\\1/p' "$PREP" | tail -1)   # regex ASCII (calea fără spații)
[[ -n $QB && -d $QB/out ]] || stop "dosarul pregătirii nu e găsit ($QB)"
echo "  pregătirea: $(basename "$PREP") PASS 21/0 (garda r2 versiunea 1.0.0 testată pe MacBook; manifestul cache-urilor; 0 refuzuri sandbox pe /usr/lib/hao) ✓"
pin_copy garda-r2 "$QB/out/libGGAVCGuard.dylib" "$ASHA" "$AF"
pin_copy manifest-aot "$MSRC" "$MSHA" "$MF"
[[ $(grep -c '^[0-9a-f]\\{64\\}  [0-9]*  [0-9a-f]\\{32\\}\\.aot$' "$MF") == "$ON" ]] || stop "manifestul fixat nu are $ON cache-uri"
''' + i.s[b:]
i.rep('stop "snapshotul selectat pentru pornire e ${RT:-niciunul}, nu 3DA267B4 (S12); nu schimb nimic"', 'stop "snapshotul selectat pentru pornire e ${RT:-niciunul}, nu 0B3BFE8B (S13); nu schimb nimic"')
i.rep('selectat pentru pornire 3DA267B4 (S12) ✓', 'selectat pentru pornire 0B3BFE8B (S13) ✓')
i.rep('echo "=== 2. verificarea discului (~3 min, doar citire)"', f'echo "=== 2. verificarea discului (~6 min, doar citire; include cele {ON} cache-uri de pe Data)"')
i.rep('nimic scris pe disc, MacBook-ul pornește ca înainte (S12)"', 'nimic scris pe disc, MacBook-ul pornește ca înainte (S13)"')
i.rep('echo "=== 3. aplicarea (~3 min): garda AVC (libGGAVCGuard + avconferenced) în snapshotul nou"',
      f'echo "=== 3. aplicarea (~10 min): garda AVC r2 și cele {ON} cache-uri HAO în usr/lib/hao/aot, în snapshotul nou"')
i.rep('referința restaurată. MacBook-ul pornește ca înainte (S12)"', 'referința restaurată. MacBook-ul pornește ca înainte (S13)"')
i.rep('echo "  Snapshot nou: garda AVC r1 (libGGAVCGuard ${ASHA:0:8}, avconferenced ${VSHA:0:8}; grupul video nedecodabil local se omite, ISS-034); libhao L10, K1n, identitatea r5i, Cryptex S4, Data, KC, OBJC-GAP, symptomsd: neatinse."',
      'echo "  Snapshot nou: cele $ON cache-uri HAO în usr/lib/hao/aot (manifestul ${MSHA:0:8}, ISS-076/073); garda AVC r2 (libGGAVCGuard ${ASHA:0:8}, ISS-034); avconferenced ${VAVC:0:8}, libhao L10, K1n, identitatea r5i, Cryptex S4, KC, OBJC-GAP, symptomsd: neatinse; Data doar citit."')
rest = [l for l in i.s.split('\n') if 'S12' in l or 'S13' in l]
for l in rest: assert ('0B3BFE8B' in l or 'conținutul S13' in l or '(S13)' in l or 'pe S13' in l or 'Revenire la S13' in l or '(S13, neschimbat; ' in l), l
for bad in ('VSHA', 'VOLD', 'VF=', 'avconferenced-gavc', 'r2 start', 'PASS=16', '3DA267B4 (S12)', '042741', 'QREP'):
    assert bad not in i.s, bad
open(os.path.join(DST, 'GG-S14-Instalare.command'), 'w', encoding='utf-8').write(i.s)
print('instalare', hashlib.sha256(i.s.encode()).hexdigest()[:8], 'S13 înainte:', n13i)

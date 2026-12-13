# mk13.py — S13 = S12 + garda AVC r1 (GG-HAO-AVC-GROUPGUARD, GG-ISS-034): usr/lib/hao/libGGAVCGuard.dylib (nou) și
# usr/libexec/avconferenced (Apple 3c6e0c08 -> același binar + LC_LOAD_DYLIB al gărzii în felia x86_64, resemnat ad hoc cu
# identificatorul, cele 86 de drepturi și flagurile păstrate; rețeta Build E nr. 12). libhao L10, K1n, r5i și restul rămân.
# Generează GG-SNAPSHOT-S13.command și GG-S13-Instalare.command din cele S12 (r1 c9a61e53 / r2 0a4c8bdb), schimbând doar
# parametrii, modulele și textele. GG-S13-Dupa.command e scris separat (acceptanța GG-ISS-034).
# Folosire: python3 mk13.py <dosar cu fișierele S12> <dosar de ieșire> <raportul calificării r2 (nume)> <sha256 raport>
import hashlib, os, sys
SRC, DST, QREP, QREPSHA = sys.argv[1], sys.argv[2], sys.argv[3], sys.argv[4]
L10 = '752866dd6884ae1005d9a7643127b3ab5053f2de4f7f3a83c35c0197e2e052e7'; L10U = '0B960629-8BE2-3460-8C17-19E2DEC3E8D9'
L9 = '666f6f2a9cb33061160a19697bf7ff2e267a507808241d6f421d95cbc846fc0f'; L9U = 'FC8BC121-EFBB-301A-8C35-3B483D5624E7'
S12SNAP = '3DA267B4-0905-4FF0-8D53-01AF23D44D0F'; S11SNAP = '41290CA7-AA27-416A-A77B-EAB55C3806CB'
VOLD = '3c6e0c08a672a597971e531d5bbd56fa960c187e4ba5bbefc36349978446cc00'   # avconferenced Apple (Sonda16, calificarea 04:07)
VNEW = '0761d37396ec4c447b17e3337e670004d37106f7e100b950ee9cc0368b87bc36'   # candidatul (calificarea: determinist, verify, 86 drepturi identice)
ANEW = '3ca93b44964e77159f37b73b4cf1b6b67ada6dada4c922ba0e53b9a75f9e2fc9'   # libGGAVCGuard.dylib r1 (sursa c7654657)
AUUID = 'E5BD6321-38D0-3E8C-A9FA-3AAFD0DEAF11'
ENGSHA_S12 = 'c9a61e53fc9ae54a72bb34b2891b607fb6402842665cd3771394c597c93a6296'
assert len(QREPSHA) == 64 and QREP.startswith('GardaAVC-Calificare-') and QREP.endswith('.txt'), 'raportul calificării r2 (nume, sha256)'

def rd(n): return open(os.path.join(SRC, n), encoding='utf-8').read()
class T:
    def __init__(self, s): self.s = s
    def rep(self, a, b, n=1):
        c = self.s.count(a); assert c == n, (a[:100], c, n); self.s = self.s.replace(a, b)
    def lines(self, i, j, new):   # înlocuiește liniile i..j (1-based, inclusiv)
        L = self.s.split('\n'); L[i - 1:j] = new.split('\n'); self.s = '\n'.join(L)

# ---------------------------------------------------------------- 1. motorul GG-SNAPSHOT-S13
src = rd('GG-SNAPSHOT-S12.command'); assert hashlib.sha256(src.encode()).hexdigest() == ENGSHA_S12, 'motorul S12 nu e c9a61e53'
e = T(src)
n12 = e.s.count('S12'); n12l = e.s.count('s12')
e.s = e.s.replace('S12', 'S13').replace('s12', 's13')
assert e.s.split('\n')[1].startswith('# GG-SNAPSHOT-S13 r1') and e.s.split('\n')[17] == 'set -u'
e.lines(2, 17, f'''# GG-SNAPSHOT-S13 r1 — tranzacția de sistem a S13 (garda AVC r1 = GG-HAO-AVC-GROUPGUARD [ISS-034]; libhao L10, K1n, r5i rămân),
# pentru Golden Gate E (MacBook Pro 9,1), pe discul E atașat la iMac (MacBook oprit). Motorul S8–S12 (același mecanism):
#   1. referința = snapshotul S12 3DA267B4 (RootTo; GG-S12-Instalare 13.12 01:47; Dupa-S12 PASS, „S12 devine referința” — proprietar),
#      fixat aici; lanțul păstrat: 3DA267B4, 41290CA7 (S11), 84C69357 (S10), C717523B, 77A5E856, B5383CCA, 45D942CC, 852213D1, 79F146C4,
#      46BA8228, CC484768, F237AE10, 46C43500, 473967BD, 224990E0, AC9DC9AB, 0EAC206B, 3E52E2F0, 90FEAB55, BE08ECE5.
#   2. module: A  usr/lib/hao/libGGAVCGuard.dylib  NOU {ANEW[:8]} (UUID {AUUID[:8]}; garda: grupul video pe care negociatorul AVConference îl
#                 declară nedecodabil local — cam2 doar HEVC — se omite în loc să respingă participantul; comutator GGAVCGroupGuardOff)
#              V  usr/libexec/avconferenced  Apple {VOLD[:8]} -> {VNEW[:8]} (același binar + LC_LOAD_DYLIB /usr/lib/hao/libGGAVCGuard.dylib
#                 în felia x86_64, rețeta nr. 12; ad hoc, identificator com.apple.avconferenced, 86 drepturi și flaguri păstrate; arm64e neschimbat)
#      libhao L10 752866dd, K1n a9e66d03, identitatea r5i 68cacc08, OBJC-GAP r1, symptomsd, libGGGap, Spotlight, ingress, definițiile, if/,
#      lansatorul, trusted-cdhashes: neschimbate, doar verificate. AOT: neatins (libhao neschimbat). Nu se șterge niciun snapshot.
#   3. rootul usr/lib/hao/libGGMetalABI.dylib trebuie să LIPSEASCĂ; 4. Cryptex-ul NU se atinge (perechea S4 7cf929cb, adaptorul 4DEF3949).
# NU atinge: Data, OCLP, PSP, EFI (necitit, al proprietarului), KC, Cryptex, libhao, K1, identitatea, macOS în afara căilor A și V.
# Moduri (pe iMac): --selftest (fără disc) · --preflight (citire, dă TOKEN) · --apply --approve TOKEN · --verify
#   · --rollback --approve RTOKEN (A scos, V ca în 3DA267B4; snapshot nou cu conținutul referinței).
# Rapoarte Snap-S13--<mod>-<oră>.txt în ~/Desktop/Golden/GG-SNAPSHOT-S13/rapoarte/. Apelat de GG-ETAPA2/GG-S13-Instalare.command.''')
# a) referința S11 -> S12
e.rep('echo "[$(ts)] GG-SNAPSHOT-S13 $MODE (libhao L10; K1n și identitate r5i neschimbate; referința 41290CA7 = S11; OBJC-GAP, symptomsd, ingress, definiții, Data și Cryptex neatinse)"',
      'echo "[$(ts)] GG-SNAPSHOT-S13 $MODE (garda AVC: libGGAVCGuard nou + avconferenced cu LC_LOAD_DYLIB; libhao L10, K1n, identitate r5i neschimbate; referința 3DA267B4 = S12; OBJC-GAP, symptomsd, ingress, definiții, AOT, Data și Cryptex neatinse)"')
e.rep('B referința (41290CA7)', 'B referința (3DA267B4)')
e.rep('C sistem (libhao L10)', 'C sistem (libGGAVCGuard + avconferenced)')
e.rep('C calea libhao din 41290CA7', 'C avconferenced și libGGAVCGuard ca în 3DA267B4')
e.rep(f'REF_UUID={S11SNAP}     # snapshotul S11 (instalat 12.12 16:47, Dupa-S11 74/5/0: doar GG-ISS-068), RootTo acum',
      f'REF_UUID={S12SNAP}     # snapshotul S12 (instalat 13.12 01:47, Dupa-S12 PASS; referința acceptată de proprietar), RootTo acum')
e.rep('KEEP_SNAPS="41290CA7:S11 ', 'KEEP_SNAPS="3DA267B4:S12 41290CA7:S11 ')
e.rep(f'CUR_LIBHAO={L9}; CUR_LIB_UUID={L9U}   # L9, instalat în S11', f'CUR_LIBHAO={L10}; CUR_LIB_UUID={L10U}   # L10, instalat în S12')
e.rep('CUR_LIB_COPY="$UH/Desktop/Golden/GG-ETAPA2/build/libhao-L9-666f6f2a.dylib"   # copia L9 de pe iMac (fixată de GG-S11-Instalare; baza exporturilor la --selftest)',
      'CUR_LIB_COPY="$UH/Desktop/Golden/GG-ETAPA2/build/libhao-L10-752866dd.dylib"   # copia L10 de pe iMac (fixată de GG-S12-Instalare; doar informativ în S13)')
# b) L: libhao L10 RĂMÂNE (doar verificat)
e.rep('# --- L: libhao L9 666f6f2a -> L10 (GG-ETAPA2/build/L10-candidat.txt: L9 + 29 SWIFT-ACFUNCS r1; proba privată GG-L10-Construire)',
      '# --- L: libhao L10 752866dd RĂMÂNE (din S12, doar verificat)')
e.rep(f'L_NEW={L10}   # FIXAT: GG_L10_LIBHAO_SHA256', 'L_NEW=""')
e.rep('L_SRC="$UH/Desktop/Golden/GG-ETAPA2/build/libhao-L10-752866dd.dylib"   # copie fixată (o face GG-S13-Instalare din build/libhao-L10.dylib)', 'L_SRC=""')
e.rep(f'L_UUID_NEW={L10U}', 'L_UUID_NEW=""')
# c) modulele noi A și V (după Y, înainte de tipurile Mach-O)
e.rep('Y_REL=usr/lib/hao/libGGGap.dylib; Y_OLD=$X_OLD; Y_NEW=""; Y_LINK=libGGX86ObjCGap.dylib; Y_NAME=libGGGap-legatura   # sha() urmează legătura: = OBJC-GAP r1\n',
      'Y_REL=usr/lib/hao/libGGGap.dylib; Y_OLD=$X_OLD; Y_NEW=""; Y_LINK=libGGX86ObjCGap.dylib; Y_NAME=libGGGap-legatura   # sha() urmează legătura: = OBJC-GAP r1\n'
      '# --- A: garda AVC r1 (GG-HAO-AVC-GROUPGUARD, sursa gg_avc_groupguard.c c7654657), NOUĂ; calificată de GG-S12-GardaAVC-Calificare r2\n'
      'A_REL=usr/lib/hao/libGGAVCGuard.dylib; A_OLD=""\n'
      f'A_NEW={ANEW}   # FIXAT: GG_GAVC_BUILD\n'
      f'A_SRC="$UH/Desktop/Golden/GG-ETAPA2/build/libGGAVCGuard-{ANEW[:8]}.dylib"   # copie fixată (o face GG-S13-Instalare din ieșirea calificării)\n'
      f'A_UUID_NEW={AUUID}; A_ID=/usr/lib/hao/libGGAVCGuard.dylib; A_NAME=garda-avc-r1\n'
      'A_EXP="_gg_avc_guard_omit_group _gg_avc_guard_state"\n'
      '# --- V: avconferenced Apple -> + LC_LOAD_DYLIB al gărzii în felia x86_64 (rețeta nr. 12), resemnat ad hoc (identificator, drepturi, flaguri păstrate)\n'
      f'V_REL=usr/libexec/avconferenced; V_OLD={VOLD}\n'
      f'V_NEW={VNEW}   # FIXAT: GG_GAVC_CANDIDAT\n'
      f'V_SRC="$UH/Desktop/Golden/GG-ETAPA2/build/avconferenced-gavc-{VNEW[:8]}"   # copie fixată (o face GG-S13-Instalare din ieșirea calificării)\n'
      'V_ID=-; V_NAME=avconferenced+garda-avc\n')
e.rep('K_FT=6; I_FT=6; M_FT=6; X_FT=6; C_FT=2; D_FT=2; L_FT=6; S_FT=2      # tipul Mach-O al feliei x86_64: 6 dylib, 2 executabil',
      'K_FT=6; I_FT=6; M_FT=6; X_FT=6; C_FT=2; D_FT=2; L_FT=6; S_FT=2; A_FT=6; V_FT=2      # tipul Mach-O al feliei x86_64: 6 dylib, 2 executabil')
e.rep('K_LIBADD=""; I_LIBADD=""; M_LIBADD=""; X_LIBADD=""; L_LIBADD=""; S_LIBADD=""',
      'K_LIBADD=""; I_LIBADD=""; M_LIBADD=""; X_LIBADD=""; L_LIBADD=""; S_LIBADD=""; A_LIBADD=""; V_LIBADD="> lib /usr/lib/hao/libGGAVCGuard.dylib "')
e.rep('ALLX="K I M X C D L S Y"', 'ALLX="K I M X C D L S Y A V"')
e.rep('[[ -n $L_NEW ]] && MODS="${MODS:+$MODS }L"                                        # S13: libhao L10',
      '[[ -n $L_NEW ]] && MODS="${MODS:+$MODS }L"                                        # S13: nu (libhao L10 rămâne)\n'
      '[[ -n $A_NEW && -n $V_NEW ]] && MODS="${MODS:+$MODS }A V"                          # S13: garda AVC (A înaintea lui V)')
# d) payload: exporturile gărzii exact cele două; LC_UUID-ul gărzii = cel calificat
e.rep('''  if [[ " $MODS " == *" L "* && -s $TMPD/ex-L1 && -f $CUR_LIB_COPY && $(sha "$CUR_LIB_COPY") == "$CUR_LIBHAO" ]]; then''',
      '''  if [[ " $MODS " == *" A "* && -s $TMPD/ex-A1 ]]; then
    [[ "$(/usr/bin/tr '\\n' ' ' < "$TMPD/ex-A1" | /usr/bin/sed 's/ *$//')" == "$A_EXP" ]] && log "  $A_NAME: exporturi exact [$A_EXP] ✓" || die "$A_NAME: exporturi [$(/usr/bin/tr '\\n' ' ' < "$TMPD/ex-A1")], așteptat exact [$A_EXP]."; fi
  if [[ " $MODS " == *" L "* && -s $TMPD/ex-L1 && -f $CUR_LIB_COPY && $(sha "$CUR_LIB_COPY") == "$CUR_LIBHAO" ]]; then''')
e.rep('''  log 'autotest mecanisme (atribute pe fișiere sintetice)...'; mech_attr || die 'autotestul atributelor a eșuat.'; log 'autotest: ✓\'''',
      '''  if [[ " $MODS " == *" A "* ]]; then ua=$(/usr/bin/sed -n '1s/.* uuid=\\([^ ]*\\) .*/\\1/p' "$TMPD/mo-libGGAVCGuard.dylib.txt")
    [[ $ua == "$A_UUID_NEW" ]] && log "  $A_NAME: LC_UUID $ua = cel calificat ✓" || die "$A_NAME: LC_UUID ${ua:-lipsă} ≠ cel calificat ($A_UUID_NEW)."; fi
  log 'autotest mecanisme (atribute pe fișiere sintetice)...'; mech_attr || die 'autotestul atributelor a eșuat.'; log 'autotest: ✓\'''')
# e) textele referinței
e.rep('log "=== GG-SNAPSHOT-S13 (S13, peste S11) $MODE', 'log "=== GG-SNAPSHOT-S13 (S13, peste S12) $MODE')
e.rep('referința = snapshotul S11 $REF_SHORT;', 'referința = snapshotul S12 $REF_SHORT;')
e.rep('(S11) ---"', '(S12) ---"')
e.rep('nu $REF_SHORT = S11 (starea', 'nu $REF_SHORT = S12 (starea')
e.rep('(starea S11; gol = absent)', '(starea S12; gol = absent)')
e.rep('(starea S11)."', '(starea S12)."')
e.rep('# --- copii independente pe iMac ale fișierelor S11 peste care scrie S13 (referința de rollback rămâne snapshotul 41290CA7)',
      '# --- copii independente pe iMac ale fișierelor S12 peste care scrie S13 (referința de rollback rămâne snapshotul 3DA267B4)')
e.rep('CP4="$OUT/copii-S11"', 'CP4="$OUT/copii-S12"')
e.rep('log "copie S11 pe iMac', 'log "copie S12 pe iMac')
e.rep('die "copia $b din S11 nu', 'die "copia $b din S12 nu')
e.rep('verificate privat de GG-L10-Construire)', 'calificate de GG-S12-GardaAVC-Calificare)')
e.rep("niciun snapshot de dinainte șters (41290CA7, ", "niciun snapshot de dinainte șters (3DA267B4, 41290CA7, ")
e.rep('"GG-S13-Instalare --revenire (GG-SNAPSHOT-S13 --rollback: libhao din 41290CA7, snapshot nou cu continutul S11); Cryptex si Data neatinse de S13"',
      '"GG-S13-Instalare --revenire (GG-SNAPSHOT-S13 --rollback: libGGAVCGuard scos, avconferenced din 3DA267B4, snapshot nou cu continutul S12); Cryptex si Data neatinse de S13"')
# f) [E]: referința intactă include A (absent) și V (Apple)
e.rep('''&& $(sha "$sm/$S_REL") == "$S_OLD" && -L $sm/$Y_REL''', '''&& $(sha "$sm/$S_REL") == "$S_OLD" && $(sha "$sm/$V_REL") == "$V_OLD" && ! -e $sm/$A_REL && -L $sm/$Y_REL''')
# g) liniile de verdict
e.rep('log \'\'; log "GG_SNAP_S13_PREFLIGHT=PASS (S13: module $MODS; K1n, identitate r5i, OBJC-GAP, symptomsd, libGGGap, Spotlight, ingress, definiții, AOT, Cryptex neatinse; nimic scris pe discul E; referințe în $CK)"',
      'log \'\'; log "GG_SNAP_S13_PREFLIGHT=PASS (S13: module $MODS; libhao L10, K1n, identitate r5i, OBJC-GAP, symptomsd, libGGGap, Spotlight, ingress, definiții, AOT, Cryptex neatinse; nimic scris pe discul E; referințe în $CK)"')
a = e.s.index('log "GG_SNAP_S13_APLICARE=PASS (S13; snapshot nou $rt selectat pentru pornire;'); b = e.s.index('\n', a)
e.s = e.s[:a] + ('log "GG_SNAP_S13_APLICARE=PASS (S13; snapshot nou $rt selectat pentru pornire; module $MODS (garda AVC r1: $A_NAME ${A_NEW:0:8} nou, $V_NAME ${V_OLD:0:8} -> ${V_NEW:0:8}); '
                 'libhao L10 ${CUR_LIBHAO:0:8}, K1n ${K_OLD:0:8}, identitate r5i ${I_OLD:0:8}, OBJC-GAP r1, symptomsd, libGGGap, Spotlight, ingress, definiții, AOT, Data și Cryptex neatinse; '
                 '3DA267B4, 41290CA7, 84C69357, C717523B, 77A5E856, B5383CCA, 45D942CC, 852213D1, 79F146C4, 46BA8228, CC484768, F237AE10, 46C43500, 473967BD, 224990E0, AC9DC9AB, 0EAC206B, 3E52E2F0, 90FEAB55 și BE08ECE5 păstrate; niciun snapshot șters; OCLP/PSP neschimbate)."') + e.s[b:]
REFOK = ('41290CA7:S11', '41290CA7 (S11)', 'Motorul S8–S12', 'GG-S12-Instalare 13.12', 'Dupa-S12 PASS', 'peste S12', 'snapshotul S12', '(S12) ---', '= S12 (starea', '(starea S12', 'fișierelor S12 peste',
         'copii-S12', 'copie S12 pe', 'din S12 nu', 'continutul S12', '= S12;', 'snapshotul S12 (instalat', 'instalat în S12', 'fixată de GG-S12-Instalare', 'din S12, doar', 'GG-S12-GardaAVC-Calificare')
for l in e.s.split('\n'):
    if 'S12' in l or 'S11' in l: assert any(k in l for k in REFOK), l
for bad in (L9, L9U, 'libhao-L9', 'L_NEW=752866dd', 'calea libhao din'):
    assert bad not in e.s, bad
ENG = e.s
os.makedirs(DST, exist_ok=True)
open(os.path.join(DST, 'GG-SNAPSHOT-S13.command'), 'w', encoding='utf-8').write(ENG)
ESHA = hashlib.sha256(ENG.encode('utf-8')).hexdigest()
print('motor', ESHA[:8], 'S12->S13:', n12, n12l)

# ---------------------------------------------------------------- 2. GG-S13-Instalare
i = T(rd('GG-S12-Instalare.command'))
assert i.s.split('\n')[1].startswith('# GG-S12-Instalare r2') and i.s.split('\n')[13] == 'set -u'
i.lines(2, 13, f'''# GG-S13-Instalare r1 — instalarea S13 (garda AVC r1 = GG-HAO-AVC-GROUPGUARD [ISS-034: apelul video FaceTime cu iPhone-ul respins
# pentru că grupul cam2 e doar HEVC]), pe iMac, din contul obișnuit, cu MacBook-ul OPRIT și discul E atașat. Parola iMac-ului O DATĂ.
# Pornirea comenzii = GO-ul fizic unic.
#   O singură tranzacție GG-SNAPSHOT-S13 (--selftest fără disc, --preflight, apoi NUMAI la PASS --apply cu TOKEN-ul lui), snapshot nou peste
#   S12 3DA267B4: + usr/lib/hao/libGGAVCGuard.dylib {ANEW[:8]}; usr/libexec/avconferenced Apple {VOLD[:8]} -> {VNEW[:8]} (+ LC_LOAD_DYLIB al gărzii,
#   ad hoc, identificator/drepturi/flaguri păstrate). libhao L10, K1n, identitatea r5i, Cryptex (perechea S4 7cf929cb), Data, KC, OBJC-GAP,
#   symptomsd, ingress, definițiile, AOT: neatinse.
#   Precondiție: calificarea GG-S12-GardaAVC-Calificare r2 PASS ({QREP}) pe exact garda și candidatul de mai sus (raport fixat prin sha).
# NU atinge: Cryptex, Data, KC, OCLP, PSP, EFI (necitit), macOS în afara celor 2 căi; niciun snapshot nu se șterge (3DA267B4 … BE08ECE5 rămân).
# Revenire la S12 (disc tot la iMac): bash ~/Desktop/Golden/GG-ETAPA2/GG-S13-Instalare.command --revenire
#   (GG-SNAPSHOT-S13 --rollback: snapshot nou cu conținutul S12 3DA267B4, selectat pentru pornire). Comutator fără reinstalare: GGAVCGroupGuardOff.
# După pornire: GG-S13-Dupa (garda încărcată în avconferenced, microfon/cameră, apel video FaceTime cu iPhone-ul, regresii).
# Raport: ~/Desktop/Golden/GG-ETAPA2/rapoarte/Instalare-S13-<ora>.txt. Linia finală: GG_S13_INSTALARE=PASS|FAIL.''')
i.rep('S="$G/GG-SNAPSHOT-S12/GG-SNAPSHOT-S12.command"; SSHA=c9a61e53fc9ae54a72bb34b2891b607fb6402842665cd3771394c597c93a6296',
      f'S="$G/GG-SNAPSHOT-S13/GG-SNAPSHOT-S13.command"; SSHA={ESHA}')
a = i.s.index('L10B="$R/build/libhao-L10.dylib"'); b = i.s.index('SYS_UUID=')
i.s = i.s[:a] + (f'QREP="$R/rapoarte/{QREP}"; QREPSHA={QREPSHA}\n'
                 f'ASHA={ANEW}; VSHA={VNEW}; VOLD={VOLD}\n'
                 'AF="$R/build/libGGAVCGuard-${ASHA:0:8}.dylib"; VF="$R/build/avconferenced-gavc-${VSHA:0:8}"\n') + i.s[b:]
i.rep(f'REF_SNAP={S11SNAP}', f'REF_SNAP={S12SNAP}')
i.rep('KEEP="41290CA7 ', 'KEEP="3DA267B4 41290CA7 ')
i.rep('echo "=== revenire: GG-SNAPSHOT-S12 --rollback (libhao ca în S11 41290CA7, snapshot nou)"', 'echo "=== revenire: GG-SNAPSHOT-S12 --rollback (avconferenced Apple și fără gardă, ca în S12 3DA267B4, snapshot nou)"')
i.rep('nimic de revenit (MacBook-ul e pe S11)"', 'nimic de revenit (MacBook-ul e pe S12)"')
i.rep('fin "PASS revenire: snapshot nou cu conținutul S11 41290CA7 (K1n + identitatea r5i + libhao L9), selectat pentru pornire"',
      'fin "PASS revenire: snapshot nou cu conținutul S12 3DA267B4 (libhao L10, avconferenced Apple, fără libGGAVCGuard), selectat pentru pornire"')
a = i.s.index('[[ -f $L10C && $(sha "$L10C") == "$L10CSHA" ]]'); b = i.s.index('parola\nsnapl "$DEV"')
i.s = i.s[:a] + '''[[ -f $QREP && $(sha "$QREP") == "$QREPSHA" ]] || stop "raportul calificării $(basename "$QREP") lipsește sau diferă (așteptat ${QREPSHA:0:8}); nu instalez nimic"
grep -q 'GG_GAVC_CALIFICARE r2 start' "$QREP" && grep -q '] GG_GAVC_CALIFICARE=PASS$' "$QREP" && grep -q 'REZULTAT: PASS=16 FAIL=0$' "$QREP" \\
  && grep -q "GG_GAVC_BUILD=libGGAVCGuard.dylib sha256 $ASHA " "$QREP" && grep -q "GG_GAVC_CANDIDAT=avconferenced $VOLD → $VSHA " "$QREP" \\
  || stop "calificarea r2 nu e PASS 16/0 pe garda ${ASHA:0:8} și candidatul ${VSHA:0:8} (vezi $(basename "$QREP")); nu instalez nimic"
QB=$(sed -n 's/.*GG_GAVC_CANDIDAT=.* în \\(.*\\)\\/out (neinstalat)$/\\1/p' "$QREP" | tail -1)
[[ -n $QB && -d $QB/out ]] || stop "dosarul calificării nu e găsit ($QB)"
echo "  calificarea: $(basename "$QREP") PASS 16/0 (garda pe AVConference-ul real, candidatul determinist, drepturi identice) ✓"
pin_copy garda "$QB/out/libGGAVCGuard.dylib" "$ASHA" "$AF"
pin_copy avconferenced "$QB/out/avconferenced" "$VSHA" "$VF"
''' + i.s[b:]
i.rep('stop "snapshotul selectat pentru pornire e ${RT:-niciunul}, nu 41290CA7 (S11); nu schimb nimic"', 'stop "snapshotul selectat pentru pornire e ${RT:-niciunul}, nu 3DA267B4 (S12); nu schimb nimic"')
i.rep('selectat pentru pornire 41290CA7 (S11) ✓', 'selectat pentru pornire 3DA267B4 (S12) ✓')
i.rep('nimic scris pe disc, MacBook-ul pornește ca înainte (S11)"', 'nimic scris pe disc, MacBook-ul pornește ca înainte (S12)"')
i.rep('echo "=== 3. aplicarea (~3 min): libhao L10 în snapshotul nou"', 'echo "=== 3. aplicarea (~3 min): garda AVC (libGGAVCGuard + avconferenced) în snapshotul nou"')
i.rep('referința restaurată. MacBook-ul pornește ca înainte (S11)"', 'referința restaurată. MacBook-ul pornește ca înainte (S12)"')
i.rep('echo "  Snapshot nou: libhao L10 ${L10SHA:0:8} (țintele actorilor Swift distributed din cod oaspete vizibile pentru runtime-ul nativ, ISS-068); K1n, identitatea r5i, Cryptex S4, Data, KC, OBJC-GAP, symptomsd: neatinse."',
      'echo "  Snapshot nou: garda AVC r1 (libGGAVCGuard ${ASHA:0:8}, avconferenced ${VSHA:0:8}; grupul video nedecodabil local se omite, ISS-034); libhao L10, K1n, identitatea r5i, Cryptex S4, Data, KC, OBJC-GAP, symptomsd: neatinse."')
n12i = i.s.count('S12')
i.s = i.s.replace('GG-SNAPSHOT-S12', 'GG-SNAPSHOT-S13').replace('Snap-S12', 'Snap-S13').replace('GG_SNAP_S12', 'GG_SNAP_S13') \
    .replace('GG_S12_INSTALARE', 'GG_S13_INSTALARE').replace('Instalare-S12-', 'Instalare-S13-').replace('gg-s12-', 'gg-s13-') \
    .replace('GG-S12-Instalare.command --revenire   (RTOKEN', 'GG-S13-Instalare.command --revenire   (RTOKEN') \
    .replace('GG-ETAPA2/GG-S12-Dupa.command"', 'GG-ETAPA2/GG-S13-Dupa.command"').replace('tranzacția S12 înregistrată', 'tranzacția S13 înregistrată')
rest = [l for l in i.s.split('\n') if 'S12' in l or 'S11' in l]
for l in rest: assert ('3DA267B4' in l or 'conținutul S12' in l or '(S12)' in l or 'pe S12' in l or 'Revenire la S12' in l or 'GG-S12-GardaAVC-Calificare' in l), l
for bad in ('L10SHA', 'L10REP', 'L10C', 'L10B', 'L10F', '41290CA7 (S11)', 'libhao-L9-666f6f2a'):
    assert bad not in i.s, bad
open(os.path.join(DST, 'GG-S13-Instalare.command'), 'w', encoding='utf-8').write(i.s)
print('instalare', hashlib.sha256(i.s.encode()).hexdigest()[:8], 'S12 înainte:', n12i)

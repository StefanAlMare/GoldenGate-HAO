# upd_s9z41.py — 13.12 01:00: GG-L10-Construire r1 pregătit (comanda 14, nerulată) + corectura orelor scrise în avans (s9z30–s9z40).
import ast

# 1) CORECTURA ORELOR: orele din intrările s9z30–s9z40 erau estimate și puse după momentul real al scrierii.
#    Ora corectă = mtime-ul scriptului de actualizare (ora României). Ordinea contează (00:45 → 00:37 înainte de 01:05 → 00:45).
CORR_DATA = [
    ('13.12 00:45', '13.12 00:37', 5),                       # s9z39 (scris 00:37)
    ('13.12 01:05', '13.12 00:45', 3),                       # s9z40 (scris 00:45)
    ('13.12 00:55 CAUZA', '13.12 00:28 CAUZA', 1),           # s9z37 (scris 00:28)
    ('13.12 00:35 PREGĂTIT', '13.12 00:32 PREGĂTIT', 1),     # s9z38 (scris 00:32)
    ('13.12 00:25 GG-S11-Sonda12', '13.12 00:14 GG-S11-Sonda12', 1),   # s9z36 (scris 00:14)
    ('13.12 00:05 DEFECT', '13.12 00:04 DEFECT', 1),         # s9z35 (scris 00:04)
    ('12.12 23:55 PROBĂ PREGĂTITĂ', '12.12 23:53 PROBĂ PREGĂTITĂ', 1),   # s9z34 (scris 23:53)
    ('12.12 22:15 PROBĂ PREGĂTITĂ', '12.12 21:54 PROBĂ PREGĂTITĂ', 1),   # s9z31 (scris 21:54)
    ('12.12 22:05', '12.12 21:52', 2),                       # s9z30 (scris 21:52)
]
CORR_PROF = [
    ('13.12 00:45', '13.12 00:37', 1),                       # s9z39p
    ('13.12 00:55', '13.12 00:28', 1),                       # s9z37
    ('13.12 00:25', '13.12 00:14', 1),                       # s9z36
    ('12.12 22:35', '12.12 22:19', 1),                       # s9z33 (checkpoint C1)
]
def corr(path, lst):
    s = open(path, encoding='utf-8').read()
    for a, b, n in lst:
        c = s.count(a)
        if c != n: raise SystemExit('%s: %r de %d ori, așteptat %d' % (path, a, c, n))
        s = s.replace(a, b)
    open(path, 'w', encoding='utf-8').write(s)
corr('data.py', CORR_DATA); corr('profile.py', CORR_PROF)

# 2) ISS-068 + rec GG-HAO-SWIFT-ACFUNCS
p = 'data.py'; s = open(p, encoding='utf-8').read(); lines = s.split('\n')
def upd(iid, fn):
    for i, l in enumerate(lines):
        if l.strip().startswith(("('%s'," % iid, '("%s",' % iid)):
            tt = list(ast.literal_eval(l.strip().rstrip(','))); fn(tt)
            lines[i] = l[:len(l) - len(l.lstrip())] + repr(tuple(tt)) + ','; return i
    raise SystemExit(iid)
P = lambda e: (lambda t: t.__setitem__(4, e + ' || ' + t[4]))
upd('GG-ISS-068', P('13.12 01:00 PREGĂTIT (nerulat) GG-ETAPA2/GG-L10-Construire.command r1 793c1381 = comanda 14; sursele în GG-S11/libhao/L10/ (scriptul, fixture-ul gg-acfuncs-dist.swift 2f517776, generatorul mk-L10.py ebfb4a4b). '
    'Probă privată pe MacBook, fără sudo, nimic instalat (~/Developer/GG-L10, șters la final): 0 intrări (20 patch-uri fixate prin sha256, inclusiv 29 4a50cf88) și fixture-ul ACFUNCS compilat pe iMac '
    '(un actor distributed apelat „de la distanță” printr-un sistem de actori care execută ținta cu executeDistributedTarget; oracol x86_64 nativ, oaspete arm64 -Onone și -O; oprire înainte de MacBook dacă nu se compilează); '
    '1 arborele R3 + 06..21, 26, 27, 28 r2 (= L9 4195ee07) + 29 (= c29c81e2, swift.c d87a09ca), compilarea L10 și hao-r privat; 2 față de L9 instalat (UUID nou, dependențe și exporturi identice, funcțiile 29 neexportate); '
    '3 ACFUNCS: martorul pe HAO instalat (L9) trebuie să reproducă ExecuteDistributedTargetError, L10 (JIT cu HAO_VERBOSE=1, -O, interpretor, AOT privat) = oracolul (7 linii REZ) și mesajul „bound … (1 slot”; GG_L10_ACF; '
    '4–10 regresiile din L9 pe L10 (ERRBOX, GENRES și 07, USDZ, STACKWORDS, jurnalul, MAINSTACK, XPC-USERSESSION r2 în binar). Linia finală GG_L10_CONSTRUIRE=PASS doar dacă ACFUNCS și regresiile sunt PASS. '
    'Verificat doar prin simulare: bash -n, lint bash 3.2 (curat), aplicarea lui 29 și sintaxa swift.c (gcc -Wall -Wextra, antete Mach simulate, fără avertismente în codul nou); fixture-ul Swift nu a putut fi compilat aici (fără Swift; imaginile Swift din registre sunt limitate). '
    'Limitare cunoscută r1 (de evaluat sistemic după test): legarea slotului se încearcă la fiecare imagine oaspete cu acfuncs; dacă libswiftDistributed s-ar încărca abia după ultima astfel de imagine, slotul rămâne nelegat (pasul 3 o arată). '
    'Pentru rapportd nu e de așteptat: dependențele native sunt legate înaintea inițializării imaginii (main.c hao_guest_image_init), de confirmat la instalare. '
    'CORECTURĂ: orele intrărilor s9z30–s9z40 (12.12 21:52 – 13.12 00:45) fuseseră scrise în avans cu 1–27 min; corectate la ora reală a scrierii (mtime-ul scripturilor de actualizare). Intrările mai vechi (până la s9z29) au ore rotunjite în sus la 5 min (abatere de până la 13 min) și rămân așa; ora exactă a fiecărei intrări = mtime-ul scriptului ei din generator/.'))
s = '\n'.join(lines)
k = s.index('rec(id="GG-HAO-SWIFT-ACFUNCS"'); j = s.index('stare="', k) + len('stare="')
OLD = 'STUDIU (13.12 00:45): scris, se aplică fără fuzz pe L9; verificat doar sintactic; urmează construirea L10 și testul privat pe MacBook; neinstalat'
if not s.startswith(OLD, j): raise SystemExit('stare ACFUNCS')
s = s[:j] + 'STUDIU (13.12 01:00): scris 00:45, se aplică fără fuzz pe L9, verificat doar sintactic; scriptul de construire și test privat GG-L10-Construire r1 793c1381 pregătit (comanda 14), nerulat; neinstalat' + s[j + len(OLD):]
open(p, 'w', encoding='utf-8').write(s); print('ok s9z41')

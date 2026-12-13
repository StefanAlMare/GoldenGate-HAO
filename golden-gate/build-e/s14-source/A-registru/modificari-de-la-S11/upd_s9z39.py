# upd_s9z39.py — 13.12 00:45: rezultatele GG-S11-Sonda13 r1 (FAIL = defect de sondă), r1b, retragerea releului, corectura ISS-034, justificarea 28 r2, întrebarea lui proprietar despre alte patch-uri.
import ast
p = 'data.py'; s = open(p, encoding='utf-8').read(); lines = s.split('\n')
def upd(iid, fn):
    for i, l in enumerate(lines):
        if l.strip().startswith(("('%s'," % iid, '("%s",' % iid)):
            tt = list(ast.literal_eval(l.strip().rstrip(','))); fn(tt)
            lines[i] = l[:len(l) - len(l.lstrip())] + repr(tuple(tt)) + ','; return i
    raise SystemExit(iid)
P = lambda e: (lambda t: t.__setitem__(4, e + ' || ' + t[4]))
upd('GG-ISS-068', P('13.12 00:45 REZULTAT GG-S11-Sonda13 r1 e5ac5f7e (00:32:48–00:32:57, rapoarte/Sonda13-20261213-003248.txt + dosar; doar citire; MacBook S11 41290CA7, L9 666f6f2a; PASS 5 / FAIL 1): '
    'FAIL-ul (pas 1, „libhao NU apare”) e DEFECT DE SONDĂ: lista lsof era tăiată la 60 de linii după sortare, iar toate 60 erau fișierele cache-ului arm64e (/System/Volumes/Preboot/Cryptexes/OS/System/Library/dyld/dyld_shared_cache_arm64e …59), deci /usr/lib/hao/libhao.dylib a căzut din listă. '
    'Traducerea rapportd 478 e totuși dovedită: un proces x86_64 nativ nu deschide cache-ul arm64e; /usr/libexec/rapportd de pe MacBook = fat cu arm64e 2700800 B + arm64e.x1 2667840 B + x86_64 52080 B (stub-ul HAO), sha256 c725c0ba. '
    'CONFIRMAT: __swift5_acfuncs din rapportd (felia arm64e) are 13 recorduri, toate distributed (flags 0x1), niciunul cu bitul 1 (izolare) ⇒ semnătura cu 9 argumente pe care o anticipează deja swiftmeta.c (K_DISTRIBUTED); ținta $s8rapportd25RPPairingDistributedActorC28startPairVerifyWithSessionID22createEncryptionStream10Foundation4UUIDVSb_tYaKFTE există, fără mediu generic; '
    'toate cele 13 sunt ale RPPairingDistributedActor: pairAndReceiveIdentity, pairAndReceiveTemporaryIdentities, shareIdentity, shareTemporaryIdentities, resolveBonjour, resolveBonjourEncryptedWithSessionID, resolveBonjourEncrypted, resolveBonjourCompleted, exchangePAKEIdentities, startPairVerifyWithSessionID, processPairVerifyDataWithSessionID, startPairVerify, processPairVerifyData ⇒ pe MacBook toată partea de server a împerecherii Rapport prin actori distributed pică, nu doar PairVerify; '
    'martor iMac (rapportd nativ 26.7.3, sha256 d0a94da6): aceleași 13 recorduri, aceleași flaguri; cache-ul dyld x86_64 instalat pe MacBook are UUID 72c64d87de8e31d1a1af5ac8a8a381b8 = cel analizat static (S4, 26B131). '
    'Sonda13 corectată în r1b 7ced0d72 (lista lsof fără liniile cache-ului, cache-ul numărat separat); NU se reia, dovada nu se schimbă. '
    'ÎNTREBAREA LUI proprietar (00:33: „poate să ajute și la ștergerea altor patch-uri”): niciuna dintre cele 54 de rețete active nu ocolește acest defect; cele care ating sharingd/AirDrop (GG-CORE-AGGSPI-ORDER, GG-CORE-GENRES-BARE, GG-CORE-ERRBOX-XI, GG-HAO-STACKWORDS-L1) repară alte mecanisme ABI, fiecare cu proba lui; '
    'GG-HAO-USERSERVICE-RELAY (candidat suspendat, neinstalat) rămâne fără obiect ⇒ RETRAS; GG-HAO-XPC-USERSESSION r2 rămâne (decizia proprietar 19:40, beneficiu Find My dovedit), dar motivul ISS-068 din titlul lui cade. Corectură ISS-034: daemonii Continuity NU sunt nativi doar pentru că au felie x86_64 (stub HAO). Răspuns lui proprietar 00:40.'))
upd('GG-ISS-034', P('13.12 00:45 CORECTURĂ (din GG-S11-Sonda13, ISS-068): concluzia R14 din 07.12 „toți daemonii cu slice x86_64 ⇒ NU sunt traduși de HAO” e greșită cel puțin pentru rapportd: felia lui x86_64 are 52080 B (stub-ul HAO), iar procesul rapportd 478 ține deschis cache-ul arm64e ⇒ rulează tradus. '
    'Ceilalți daemoni din R14 (identityservicesd, callservicesd, avconferenced, imagent, nearbyd, AirPlayXPCHelper, mediaremoted) trebuie reverificați după același criteriu (mărimea feliei x86_64 / cache-ul arm64e deschis). '
    'Concluzia despre negocierea video HEVC nu se schimbă prin asta; legătura posibilă: împerecherea Rapport prin actori distributed pică pe MacBook (GG-ISS-068, golul __swift5_acfuncs), de verificat după reparația GG-HAO-SWIFT-ACFUNCS.'))
s = '\n'.join(lines)
k = s.index('rec(id="GG-HAO-USERSERVICE-RELAY"'); j = s.index('stare="', k) + len('stare="')
s = s[:j] + 'RETRAS 13.12 00:45 (fără obiect: cauza GG-ISS-068 e golul __swift5_acfuncs din HAO, nu accesul root la serviciile din sesiunea utilizatorului; releul cerea și privilegii noi, suspendat de mandat; neinstalat niciodată, fără resturi pe MacBook; sursa ff4acbb2 și proba a24847f4 rămân în GG-S11/releu ca istoric) || ' + s[j:]
k = s.index('rec(id="GG-HAO-XPC-USERSESSION"'); j = s.index('stare="', k) + len('stare="')
s = s[:j] + 'NOTĂ 13.12 00:45: motivul GG-ISS-068 din titlu cade (cauza = golul __swift5_acfuncs); rămâne păstrat numai pentru beneficiul Find My dovedit (decizia proprietar 19:40) || ' + s[j:]
a = s.index('RETRASE = [\n') + len('RETRASE = [\n')
row = (' ("GG-HAO-USERSERVICE-RELAY r1 (GG-S11/releu/gg_userservice_relay.c ff4acbb2, proba GG-ISS068-Releu-Proba a24847f4; candidat 12.12 18:20)",'
       '"RETRAS 13.12 00:45: fără obiect — cauza GG-ISS-068 dovedită în altă parte (Sonda12/13: runtime-ul Swift nativ nu vede __swift5_acfuncs din imaginile oaspete); suspendat deja de mandat (privilegii noi)",'
       '"nu a fost instalat niciodată, proba nerulată; fără resturi pe MacBook; reparația propusă: GG-HAO-SWIFT-ACFUNCS"),\n')
s = s[:a] + row + s[a:]
open(p, 'w', encoding='utf-8').write(s); print('ok data')

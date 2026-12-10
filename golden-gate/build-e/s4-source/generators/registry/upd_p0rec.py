# P0 (handover GG-MBP91-SOURCE-CLOSURE-R1, 10.12 17:00): rețetele purtate de L1 fbafeff5 și de adaptorul S3 F68F36C2 erau încă CANDIDAT/OPRIT în registru.
# Sursa: build/L1-candidat.txt (GG_L1_TREE), GG-S3-tranzactie.json (libhao 17cf46cb → fbafeff5), inventarul măsurat al CC484768 (GG-SNAPSHOT-K1g, 10.12 14:47Z),
# S3-Adaptor-20261210-120222 (adaptor d76e4be4 / F68F36C2: GLPIN r5, garda r1c, LIVE r2, DIAG-QUIET), Construire-S3-20261210-120349 (os.dmg 5e52428f), Dupa-S3-20261210-135743 PASS 23/0/2.
p='data.py'; t=open(p,encoding='utf-8').read()
L1=('ACTIV în libhao L1 fbafeff5 (4.861.280 B, UUID E1F74400; arbore c3c11435 = R3 c8fca352 + 06 07 08 09 10 11 12 13 14 15 16r2 17 18 19 20 21, build/L1-candidat.txt), '
    'instalat în CC484768 (S3, GG-S3-Instalare 10.12 13:08–13:27 PASS) și purtat neschimbat în 46BA8228 (K1g); acceptanța sistemului GG-S3-Dupa 10.12 14:07 PASS 23/0/2; '
    'calificarea L1 (GG-L1-Calificare r2 01:27–01:49): defectul HAO al Preview reparat, Preview se oprește la limita hardware Placement heap ⇒ Preview/USDZ NU e declarat reparat%s || ')
ids={'GG-CORE-GENRES-BARE':'','GG-CORE-STUB-BINDER-QUIET':'','GG-CORE-CXXSTR-VEC':'','GG-CORE-CXX-TYPEINFO':'','GG-CORE-USD-GUEST':' (r4)',
 'GG-CORE-SWIFT-LAYOUT-STATE':'','GG-CORE-OBJC-DATA-MASK':'','GG-CORE-DYLD-IMAGE-NOTIFY':' (cod prezent, efect NERELEVANT pentru OpenUSD din macOS 27, vezi mai jos)',
 'GG-CORE-OBJC-BATCH-PREPARE':'','GG-CORE-DSC-TLV-TEMPLATE':' (r2)','GG-CORE-GUEST-DLOPEN-PLACEMENT':' (r2)','GG-CORE-ERRBOX-XI':' (patch 17)',
 'GG-CORE-GUEST-DLSYM-DEPENDENTS':'','GG-CORE-DSC-A64-PAC-DECODE':'','GG-CORE-OBJC-SEL-BOUNDARY':'','GG-CORE-OBJC-IMP-EMPTY-TYPES':''}
AD=('ACTIV în adaptorul S3 d76e4be4 (UUID F68F36C2, 114.352 B) din cache-ul Cryptex CFA34DA5 (os.dmg 5e52428f, run-s3-20261210-120349), instalat în CC484768 (S3) și purtat în 46BA8228; '
    'acceptanța GG-S3-Dupa 10.12 14:07 PASS 23/0/2%s || ')
ad={'GG-LEGACY-GL-TSD-PIN':' (r5: intrarea gărzii prin trie-ul libSystem.B; ISS-028 închisă pe S3)','GG-KEPLER-NATIVE-ADMIT':' (admiterea K instalat în procesele native care cer Metal; WindowServer exclus; GG_KEPLER_DISABLE = comutator)',
    'GG-METAL-ABI-NATIVE-EXPORTS':' (redirecționările Metal din etapa de exporturi S2, păstrate în S3 r2)'}
def pre(rid, txt):
    global t
    mk='rec(id="%s"'%rid; assert t.count(mk)>=1, rid
    i=t.rindex(mk) if t.count(mk)>1 else t.index(mk)
    j=t.index('stare="',i)+len('stare="'); nxt=t.find('rec(id=',i+5); nxt=len(t) if nxt<0 else nxt
    assert j<nxt, rid
    t=t[:j]+txt+t[j:]
    k=t.find('contabilizat=False',i)
    nxt=t.find('rec(id=',i+5); nxt=len(t) if nxt<0 else nxt
    if 0<=k<nxt: t=t[:k]+'contabilizat=True'+t[k+len('contabilizat=False'):]
for rid,s in ids.items(): pre(rid, L1%s)
for rid,s in ad.items(): pre(rid, AD%s)
open(p,'w',encoding='utf-8').write(t)

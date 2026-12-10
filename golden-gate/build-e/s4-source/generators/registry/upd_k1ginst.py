# K1g instalat 10.12 16:47–16:52 (GG-K1g-Instalare 7a9dd2ae, GO Alex 16:22 prin coordonator; rapoarte/Instalare-K1g-20261210-164741.txt)
import ast
p='data.py'; t=open(p,encoding='utf-8').read()
INST=('INSTALAT 10.12 16:47–16:52 (GG-VREME-R4/GG-K1g-Instalare 7a9dd2ae, rapoarte/Instalare-K1g-20261210-164741.txt, GG_K1G_INSTALARE=PASS; '
 'GG-SNAPSHOT-K1g d027a375: preflight PASS 16:47–16:49, aplicare PASS 16:49–16:52, snapshot nou 46BA8228-C855-4F7C-91FB-DCDFA7573076 (RootTo, 29 snapshoturi) peste S3 CC484768; '
 'un singur fișier scris: /usr/lib/hao/libGGKeplerFramebuffer.dylib a2a23150 → 275d24e9 (31 exporturi K1f-ds4 păstrate + 2 noi); diferența completă față de referință: 2 în setul așteptat, ALTELE 0; '
 'identitate dccce48d, libhao fbafeff5, ingress c79544cf, if/ 9, definiții 26B131-4, AOT, Data, Cryptex (mici SHA-256, imaginile mărime+mtime), OCLP/PSP 157 fișiere identice; EFI nescris, necitit; '
 'revenire: GG-K1g-Instalare --revert (disc la iMac) = GG-SNAPSHOT-K1g --rollback la CC484768); ACCEPTANȚA FIZICĂ ÎN CURS (privirea lui Alex în Vremea + GG-K1g-Dupa) || ')
for rid in ('GG-LEGACY-METAL-TEXVIEW','GG-LEGACY-METAL-ASTC'):
    mk='rec(id="%s"'%rid; i=t.index(mk); j=t.index('stare="',i)+len('stare="')
    t=t[:j]+INST+t[j:]
    k=t.index('contabilizat=False',i); nxt=t.index('rec(id=',i+5)
    assert k<nxt, rid
    t=t[:k]+'contabilizat=True'+t[k+len('contabilizat=False'):]
o='SNAP = "F237AE10-384D-4810-AD4C-DECF0CC74EED"   #'
assert t.count(o)==1
t=t.replace(o,'SNAP = "46BA8228-C855-4F7C-91FB-DCDFA7573076"   # K1g 10.12 16:52 (GG-SNAPSHOT-K1g aplicare PASS peste S3; doar libGGKeplerFramebuffer a2a23150 → 275d24e9); ÎNAINTE: CC484768-DCE5-4D4C-873D-14E4EA254383 (S3 10.12 13:27, ACCEPTAT 14:07); ÎNAINTE: F237AE10 #')
open(p,'w',encoding='utf-8').write(t)
lines=t.split('\n')
def upd(iid, pre, col=4):
    for i,l in enumerate(lines):
        if l.strip().startswith("('%s',"%iid) or l.strip().startswith('("%s",'%iid):
            tt=list(ast.literal_eval(l.strip().rstrip(','))); tt[col]=pre+tt[col]
            lines[i]=l[:len(l)-len(l.lstrip())]+repr(tuple(tt))+','; return
    raise SystemExit(iid)
n=('10.12 16:52: K1g 275d24e9 INSTALAT (GG_K1G_INSTALARE=PASS, snapshot 46BA8228 peste S3 CC484768; doar libGGKeplerFramebuffer schimbat). '
   'Urmează: discul în MacBook, o privire în Vremea (norii; miniatura cu precipitații), apoi GG-VREME-R4/GG-K1g-Dupa 02c88b75 (doar citire). Rămâne DESCHISĂ până la confirmare. || ')
upd('GG-ISS-060', n); upd('GG-ISS-061', n)
upd('GG-ISS-060', 'GG-LEGACY-METAL-TEXVIEW r1 în K1g 275d24e9, INSTALAT în 46BA8228 (neacceptat fizic) || ', col=5)
upd('GG-ISS-061', 'GG-LEGACY-METAL-ASTC r2 în K1g 275d24e9, INSTALAT în 46BA8228 (neacceptat fizic) || ', col=5)
open(p,'w',encoding='utf-8').write('\n'.join(lines))
q='profile.py'; s=open(q,encoding='utf-8').read()
o='"snapshot_pornire": "CC484768-DCE5-4D4C-873D-14E4EA254383 (S3,'
assert s.count(o)==1
s=s.replace(o,'"snapshot_pornire": "46BA8228-C855-4F7C-91FB-DCDFA7573076 (K1g, GG-K1g-Instalare 10.12 16:47–16:52, RootTo: S3 + libGGKeplerFramebuffer K1g 275d24e9 (UUID D95F5B19, 210064 B) în locul K1f-ds4 a2a23150; restul identic cu S3; acceptanța fizică în curs; rollback: GG-VREME-R4/GG-K1g-Instalare --revert = GG-SNAPSHOT-K1g --rollback la CC484768, disc la iMac). ÎNAINTE: CC484768-DCE5-4D4C-873D-14E4EA254383 (S3,')
open(q,'w',encoding='utf-8').write(s)

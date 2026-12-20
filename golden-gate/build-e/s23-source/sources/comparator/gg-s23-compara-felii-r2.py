#!/usr/bin/env python3
# gg-s23-compara-felii-r2.py - DOAR CITIRE. MBP91. Compara INTEGRAL un binar Apple original cu varianta GG (un LC_LOAD_DYLIB adaugat, resemnat).
# Folosire: gg-s23-compara-felii-r2.py ORIGINAL GG --dylib /cale/adaugata.dylib --felii 1000007/3[,...]
#   --felii = feliile in care s-a adaugat dylib-ul; celelalte trebuie sa aiba exact aceleasi comenzi. In fisier subtire felia se numeste "thin".
# Corectia fata de r1: r1 compara corpul de la offsetul fix 4096 si nu vedea zona dintre sfarsitul comenzilor si 4096.
# Aici fiecare octet din ambele fisiere intra in exact o zona, iar acoperirea se verifica. Zone:
#   fisier: antet fat | spatii intre felii | felii | coada.   felie: antet | comenzi | spatiu | corp | semnatura | coada.
# Diferente admise, toate verificate cu valoarea exacta asteptata; orice altceva = FAIL:
#   antet fat: marimea/offsetul feliilor; antet: ncmds+1, sizeofcmds+lungimea comenzii; comenzi: comanda noua, la sfarsit, cu dylib-ul cerut;
#   spatiu: octetii ocupati de comanda noua, care in original trebuie sa fie zero; LC_CODE_SIGNATURE si __LINKEDIT: doar marimile cerute de semnatura.
# Semnatura se raporteaza separat: e alta prin resemnare, dar trebuie sa fie valida pe continut (hash-urile de pagina) si cu aceleasi drepturi.
# Octetii ramasi dupa superblob: admisi numai daca sunt exact octetii vechii semnaturi Apple de la acelasi offset (codesign nu ii sterge).
# Ultima linie: GG_COMPARA_FELII=PASS|FAIL. Cod 0/1; 2 = fisier neinteles.
import sys, struct, hashlib
SIG, SEG, DYL, ID = 0x1d, 0x19, 0xc, {0xc:1,0x18:1,0x80000018:1,0x1f:1,0x20:1}
class Rau(Exception): pass
def u(f,b,o):
    if o<0 or o+struct.calcsize(f)>len(b): raise Rau('citire in afara fisierului la %d'%o)
    return struct.unpack_from(f,b,o)
def fat(b):
    if u('>I',b,0)[0]!=0xcafebabe: return None,[('thin',0,len(b),0)]
    n=u('>I',b,4)[0]
    if not 0<n<32: raise Rau('numar de felii %d'%n)
    r=[]
    for i in range(n):
        ct,cs,o,s,al=u('>IIIII',b,8+20*i)
        if o+s>len(b): raise Rau('felie in afara fisierului')
        r.append(('%x/%x'%(ct,cs),o,s,al))
    return 8+20*n, r
def macho(m):
    if u('<I',m,0)[0]!=0xfeedfacf: raise Rau('nu e Mach-O 64')
    nc,sc=u('<II',m,16); p=32; L=[]
    for _ in range(nc):
        c,s=u('<II',m,p)
        if s<8 or p+s>32+sc: raise Rau('comanda invalida')
        L.append((c,p,m[p:p+s])); p+=s
    if p!=32+sc: raise Rau('sizeofcmds nu corespunde')
    prim=len(m); sig=None
    for c,_,d in L:
        if c==SEG:
            ns=u('<I',d,64)[0]
            for i in range(ns):
                sz=u('<Q',d,72+80*i+40)[0]; off=u('<I',d,72+80*i+48)[0]; fl=u('<I',d,72+80*i+64)[0]&0xff
                if off and sz and fl not in (1,0xc,0x12): prim=min(prim,off)
        if c==SIG: sig=u('<II',d,8)
    if not sig: raise Rau('fara semnatura')
    if not p<=prim<=sig[0]<=sig[0]+sig[1]<=len(m): raise Rau('ordinea zonelor e gresita')
    return dict(L=L,cend=p,prim=prim,so=sig[0],ss=sig[1])
def nume(d): o=u('<I',d,8)[0]; return d[o:].split(b'\0')[0].decode('utf-8','replace')
def semn(m,z):
    """CodeDirectory-uri, drepturi, CMS; hash-urile paginilor recalculate peste continut"""
    b=m[z['so']:z['so']+z['ss']]; mg,ln,n=u('>III',b,0)
    if mg!=0xfade0cc0 or ln>len(b) or n>64: raise Rau('superblob invalid')
    r=dict(cd=[],ent={},cms=0,bad=[],fin=ln)
    for i in range(n):
        t,o=u('>II',b,12+8*i); bm,bl=u('>II',b,o); x=b[o:o+bl]
        if len(x)!=bl: raise Rau('blob trunchiat')
        if bm==0xfade0c02:
            _,_,ver,fl,ho,io,nsp,ncd,lim=u('>9I',x,0); hs,ht,_,pg=struct.unpack_from('4B',x,36)
            H={1:hashlib.sha1,2:hashlib.sha256,3:hashlib.sha256,4:hashlib.sha384}.get(ht); ps=1<<pg
            if not H: raise Rau('tip hash %d'%ht)
            if lim!=z['so']: r['bad'].append('codeLimit %d, nu %d'%(lim,z['so']))
            if ncd!=(lim+ps-1)//ps: r['bad'].append('numar de pagini')
            for k in range(ncd):
                if H(m[k*ps:min((k+1)*ps,lim)]).digest()[:hs]!=x[ho+k*hs:ho+(k+1)*hs]: r['bad'].append('pagina %d'%k)
            r['cd'].append(dict(id=x[io:].split(b'\0')[0].decode(),flags=fl,tip=ht,cdhash=H(x).hexdigest()[:40],speciale=(x,ho,hs,nsp,H)))
        elif bm in (0xfade7171,0xfade7172): r['ent'][bm]=x
        elif bm==0xfade0b01: r['cms']=bl-8
        r.setdefault('sl',{})[t]=x
    for c in r['cd']:
        x,ho,hs,nsp,H=c.pop('speciale')
        for s in range(1,nsp+1):
            h=x[ho-s*hs:ho-(s-1)*hs]
            if s in (2,5,7) and s in r['sl'] and H(r['sl'][s]).digest()[:hs]!=h: r['bad'].append('slot special %d'%s)
            if s in (2,5,7) and any(h) and s not in r['sl']: r['bad'].append('slot special %d lipsa'%s)
    return r
def compara(A,B,dylib,felii,out=print):
    bad=[]; F=lambda z,t:(bad.append((z,t)),out('FAIL  %-12s %s'%(z,t))); P=lambda t:out('PASS  '+t); acop=[0,0]
    ha,sa=fat(A); hb,sb=fat(B)
    if [x[0] for x in sa]!=[x[0] for x in sb] or (ha is None)!=(hb is None): F('antet-fat','feliile difera: %s / %s'%(sa,sb)); return bad
    if ha:
        acop[0]+=ha; acop[1]+=hb
        if [x[3] for x in sa]!=[x[3] for x in sb]: F('antet-fat','alinierea difera')
        for w,(b,s,n,h) in enumerate(((A,sa,'original',ha),(B,sb,'GG',hb))):
            p=h
            for k,o,z,al in sorted(s,key=lambda x:x[1]):
                if o<p: raise Rau('felii suprapuse')
                if o!=(p+(1<<al)-1)>>al<<al: F('antet-fat','%s: felia %s nu incepe la prima aliniere (%d)'%(n,k,o))
                if any(b[p:o]): F('intre-felii','%s: octeti nenuli in spatiul %d-%d'%(n,p,o))
                acop[w]+=o-p; p=o+z
            if any(b[p:]): F('coada-fisier','%s: octeti nenuli dupa ultima felie'%n)
            elif len(b)>p: F('coada-fisier','%s: %d octeti dupa ultima felie'%(n,len(b)-p))
            acop[w]+=len(b)-p
    if not set(felii)<=set(x[0] for x in sa): F('antet-fat','felia ceruta lipseste: %s'%felii)
    for (k,oa,za,_),(_,ob,zb,_) in zip(sa,sb):
        a,b=A[oa:oa+za],B[ob:ob+zb]; x,y=macho(a),macho(b); n0=len(bad); out('== felia %s: %d -> %d octeti'%(k,za,zb))
        # comenzi
        La=[(c,d) for c,_,d in x['L']]; Lb=[(c,d) for c,_,d in y['L']]; noi=Lb[len(La):]; nb=sum(len(d) for _,d in noi)
        if k not in felii:
            if noi or len(Lb)<len(La): F('comenzi',k+': numarul comenzilor difera, desi felia nu trebuia modificata')
        elif len(noi)!=1 or noi[0][0]!=DYL or nume(noi[0][1])!=dylib: F('comenzi',k+': comanda noua nu e exact LC_LOAD_DYLIB %s: %s'%(dylib,[(hex(c),nume(d) if c in ID else '') for c,d in noi]))
        elif any(noi[0][1][24+len(dylib):]) or u('<I',noi[0][1],8)[0]!=24: F('comenzi',k+': comanda noua are octeti in plus')
        for i,((ca,da),(cb,db)) in enumerate(zip(La,Lb)):
            if da==db: continue
            e=bytearray(da)
            if ca==cb==SIG: struct.pack_into('<II',e,8,y['so'],y['ss'])
            if ca==cb==SEG and da[8:24].rstrip(b'\0')==b'__LINKEDIT':
                fo,fs=u('<QQ',da,40); nf=y['so']+y['ss']-fo; struct.pack_into('<Q',e,48,nf)
                vb=u('<Q',db,32)[0]
                if vb>=nf and vb%4096==0 and vb-nf<32768: struct.pack_into('<Q',e,32,vb)
            if bytes(e)!=db: F('comenzi','%s: comanda %d (%#x) difera'%(k,i,ca))
        if x['so']!=y['so']: F('comenzi','%s: semnatura incepe in alt loc (%d / %d)'%(k,x['so'],y['so']))
        # antet
        e=bytearray(a[:32]); struct.pack_into('<II',e,16,len(La)+(k in felii),x['cend']-32+(nb if k in felii else 0))
        if bytes(e)!=b[:32]: F('antet',k+': antetul Mach-O difera in afara de ncmds/sizeofcmds')
        # spatiul dintre comenzi si prima sectiune
        if x['prim']!=y['prim']: F('spatiu','%s: prima sectiune e in alt loc'%k)
        elif y['cend']>x['prim']: F('spatiu',k+': comanda noua intra peste continut')
        else:
            if any(a[x['cend']:y['cend']]): F('spatiu',k+': originalul avea octeti nenuli unde s-a pus comanda noua')
            ga,gb=a[y['cend']:x['prim']],b[y['cend']:y['prim']]
            if ga!=gb: F('spatiu','%s: %d octeti diferiti, primul la %d'%(k,sum(p!=q for p,q in zip(ga,gb)),y['cend']+next(i for i,(p,q) in enumerate(zip(ga,gb)) if p!=q)))
        # corp
        ca,cb=a[x['prim']:x['so']],b[y['prim']:y['so']]
        if ca!=cb: F('corp',k+': corpul difera')
        # coada feliei
        for n,m,z in (('original',a,x),('GG',b,y)):
            if len(m)!=z['so']+z['ss']: F('coada-felie','%s %s: %d octeti dupa semnatura'%(k,n,len(m)-z['so']-z['ss']))
        acop[0]+=x['cend']+(x['prim']-x['cend'])+len(ca)+x['ss']+len(a)-x['so']-x['ss']; acop[1]+=y['cend']+(y['prim']-y['cend'])+len(cb)+y['ss']+len(b)-y['so']-y['ss']
        if len(bad)==n0: P('%s: antet 0-32, comenzi 32-%d (+%d), spatiu %d-%d, corp %d-%d: %s'%(k,x['cend'],nb,y['cend'],x['prim'],x['prim'],x['so'],'identice in afara dylib-ului adaugat' if k in felii else 'identice'))
        # semnatura, separat
        s1,s2=semn(a,x),semn(b,y)
        for n,s in (('original',s1),('GG',s2)):
            c=s['cd'][-1] if s['cd'] else F('semnatura','%s %s: fara CodeDirectory'%(k,n)) or {}
            out('INFO  semnatura %s: id=%s flags=%#x cdhash=%s CMS=%d octeti %s'%(n,c.get('id'),c.get('flags',0),c.get('cdhash'),s['cms'],'(adhoc)' if c.get('flags',0)&2 else ''))
            if s['bad']: F('semnatura','%s %s: nu corespunde continutului: %s'%(k,n,s['bad'][:4]))
        ta,tb=a[x['so']+s1['fin']:x['so']+x['ss']],b[y['so']+s2['fin']:y['so']+y['ss']]
        if any(ta): F('semnatura',k+' original: octeti nenuli dupa superblob')
        if any(tb):
            if tb==a[y['so']+s2['fin']:y['so']+s2['fin']+len(tb)]: out('INFO  dupa superblobul GG au ramas %d octeti din vechea semnatura Apple, neschimbati (inofensivi)'%sum(1 for q in tb if q))
            else: F('semnatura',k+' GG: octeti straini dupa superblob')
        if s1['cd'] and s2['cd'] and s1['cd'][-1]['id']!=s2['cd'][-1]['id']: F('semnatura',k+': identificatorul difera')
        if s1['ent']!=s2['ent']: F('semnatura',k+': drepturile (entitlements) difera')
        else: out('INFO  drepturi identice (%d blob-uri)'%len(s1['ent']))
    if acop==[len(A),len(B)]: P('acoperire: %d/%d si %d/%d octeti'%(acop[0],len(A),acop[1],len(B)))
    else: F('acoperire','%s din %s'%(acop,[len(A),len(B)]))
    return bad
if __name__=='__main__':
    v=sys.argv[1:]
    if len(v)!=6 or v[2]!='--dylib' or v[4]!='--felii': print('folosire: ORIGINAL GG --dylib CALE --felii LISTA'); sys.exit(2)
    A,B=(open(p,'rb').read() for p in v[:2])
    for n,p,d in (('original',v[0],A),('GG',v[1],B)): print('%s: %s  %d octeti  sha256 %s'%(n,p,len(d),hashlib.sha256(d).hexdigest()))
    try: r=compara(A,B,v[3],v[5].split(','))
    except (Rau,struct.error,StopIteration) as e: print('FAIL  fisier neinteles:',e); print('GG_COMPARA_FELII=FAIL'); sys.exit(2)
    print('GG_COMPARA_FELII='+('FAIL' if r else 'PASS')); sys.exit(1 if r else 0)

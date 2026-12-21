#!/usr/bin/env python3
# gg-s23-compara-felii.py r1 — DOAR CITIRE. Compară un binar Apple original cu varianta GG (LC_LOAD_DYLIB adăugat).
# Pentru fiecare felie: comenzile de încărcare diferite și octeții din afara antetului și a semnăturii.
import sys, struct
FAT=0xcafebabe; LCSIG=0x1d; LCLOAD=0xc
def slices(b):
    if struct.unpack('>I',b[:4])[0]!=FAT: return {'thin':(0,len(b))}
    n=struct.unpack('>I',b[4:8])[0]; r={}
    for i in range(n):
        ct,cs,off,sz,al=struct.unpack('>iiIII',b[8+20*i:28+20*i])
        r['%x/%x'%(ct&0xffffffff,cs&0xffffffff)]=(off,sz)
    return r
def lcs(m):
    ncmds,sizeofcmds=struct.unpack('<II',m[16:24]); p=32; out=[]
    for _ in range(ncmds):
        c,s=struct.unpack('<II',m[p:p+8]); out.append((c,m[p:p+s])); p+=s
    return out, 32+sizeofcmds
def info(m):
    L,hend=lcs(m); sig=None; dyl=[]
    for c,d in L:
        if c==LCSIG: sig=struct.unpack('<II',d[8:16])
        if c in (LCLOAD,0x18,0x80000018,0x1f):
            o=struct.unpack('<I',d[8:12])[0]; dyl.append(d[o:].split(b'\0')[0].decode())
    return L,hend,sig,dyl
a=open(sys.argv[1],'rb').read(); b=open(sys.argv[2],'rb').read()
sa,sb=slices(a),slices(b)
print('felii original:',sorted(sa),' GG:',sorted(sb))
for k in sorted(set(sa)|set(sb)):
    if k not in sa or k not in sb: print(k,'LIPSA intr-una'); continue
    ma=a[sa[k][0]:sa[k][0]+sa[k][1]]; mb=b[sb[k][0]:sb[k][0]+sb[k][1]]
    La,ha,siga,da=info(ma); Lb,hb,sigb,db=info(mb)
    extra=[x for x in db if x not in da]; lipsa=[x for x in da if x not in db]
    ea=siga[0] if siga else len(ma); eb=sigb[0] if sigb else len(mb)
    # zona dintre sfarsitul comenzilor si semnatura (prima pagina are spatiu liber de padding)
    corp_a=ma[4096:ea]; corp_b=mb[4096:eb]
    print('==',k,'ncmds',len(La),'->',len(Lb),'| dylib adaugate:',extra,'| scoase:',lipsa)
    print('   corp (de la 4096 pana la semnatura) identic:',corp_a==corp_b, len(corp_a),len(corp_b))
    ra=[c for c,_ in La if c!=LCSIG]; rb=[c for c,_ in Lb if c!=LCSIG]
    alte=[ (hex(c)) for (c,d) in Lb if c not in (LCSIG,) and (c,d) not in La and not (c==LCLOAD and any(e.encode() in d for e in extra))]
    print('   alte comenzi diferite in afara de semnatura si dylib-ul adaugat:',alte[:10])

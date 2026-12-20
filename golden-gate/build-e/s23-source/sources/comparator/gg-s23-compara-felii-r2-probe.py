#!/usr/bin/env python3
# Controale negative pentru gg-s23-compara-felii-r2.py. Folosire: ORIGINAL GG DOSAR_LUCRU. Scrie numai in DOSAR_LUCRU.
# Dupa fiecare alterare hash-urile de pagina se recalculeaza, deci zona trebuie prinsa prin comparatie, nu prin semnatura.
import sys,os,struct,subprocess,importlib.util
sys.dont_write_bytecode=True; D=os.path.dirname(os.path.abspath(__file__))
s=importlib.util.spec_from_file_location('c',D+'/gg-s23-compara-felii-r2.py'); c=importlib.util.module_from_spec(s); s.loader.exec_module(c)
synthetic = len(sys.argv) == 3 and sys.argv[1] == '--synthetic'
if not synthetic and len(sys.argv) != 4:
    sys.exit('usage: --synthetic NEW_DIR | ORIGINAL GG NEW_DIR')
W=os.path.abspath(sys.argv[-1])
os.mkdir(W, 0o700); N='/usr/lib/hao/libGGGap.dylib'; X='1000007/3'
def resemn(B):
    B=bytearray(B)
    for k,o,z,_ in c.fat(B)[1]:
        m=bytes(B[o:o+z])
        try: y=c.macho(m)
        except c.Rau: continue
        b=m[y['so']:]; n=c.u('>I',b,8)[0]
        for i in range(n):
            q=c.u('>II',b,12+8*i)[1]
            if c.u('>I',b,q)[0]!=0xfade0c02: continue
            _,_,_,_,ho,_,_,ncd,lim=c.u('>9I',b,q); hs,ht,ps=b[q+36],b[q+37],1<<b[q+39]; H={1:c.hashlib.sha1,2:c.hashlib.sha256}[ht]
            for p in range(ncd):
                a=o+y['so']+q+ho+p*hs; B[a:a+hs]=H(m[p*ps:min((p+1)*ps,lim)]).digest()[:hs]
    return bytes(B)
def flip(B,i): B=bytearray(B); B[i]^=1; return bytes(B)
rau=0; baza=None
def proba(nume,A,B,zona,felii,dylib=N,r1=True):
    """zona None = trebuie PASS; altfel FAIL numai in zona data"""
    global rau
    try: z=sorted({q for q,_ in c.compara(A,B,dylib,felii,out=lambda *_:None)})
    except (c.Rau,struct.error) as e: z=['neinteles']
    ok=(z==[]) if zona is None else z==sorted(zona.split('+')); rau+=not ok
    v=''
    if r1 and os.path.isfile(D+'/gg-s23-compara-felii.py'):
        def vechi(a,b):
            open(W+'/r1a','wb').write(a); open(W+'/r1b','wb').write(b)
            return subprocess.run([sys.executable,'-I',D+'/gg-s23-compara-felii.py',W+'/r1a',W+'/r1b'],capture_output=True,text=True).stdout
        v='  | r1: '+('NU vede' if vechi(A,B)==vechi(*baza) else 'vede')
    print('%s  %-58s asteptat %-14s gasit %s%s'%('OK  ' if ok else 'RAU ',nume,zona or 'PASS',','.join(z) or 'PASS',v if zona else ''))
if not synthetic:
    A,B=(open(p,'rb').read() for p in sys.argv[1:3]); baza=(A,B)
    proba('symptomsd real',A,B,None,[X])
    for k,o,z,_ in c.fat(B)[1]:
        y=c.macho(B[o:o+z]); sg=c.semn(B[o:o+z],y); e='x86_64' if k==X else 'arm64e '+k[-1]
        T=lambda n,i,zona: proba(e+': '+n,A,resemn(flip(B,o+i)),zona,[X])
        T('antet (flags)',24,'antet'); dy=[p for q,p,d in y['L'] if q==0xc][0]; T('comenzi (versiunea unui dylib Apple)',dy+16,'comenzi')
        if y['cend']<y['prim']: T('spatiul dintre comenzi si cod',y['cend']+(y['prim']-y['cend'])//2,'spatiu')
        T('corp, primul octet (%d, sub 4096)'%y['prim'],y['prim'],'corp'); T('corp, octetul 4095',4095,'corp'); T('corp, octetul 4096',4096,'corp'); T('corp, ultimul octet inainte de semnatura',y['so']-1,'corp')
        proba(e+': semnatura, hash de pagina',A,flip(B,o+y['so']+sg['fin']-1 if 0 else o+y['so']+c.u('>II',B[o+y['so']:],12)[1]+c.u('>5I',B[o+y['so']:],c.u('>II',B[o+y['so']:],12)[1])[4]),'semnatura',[X])
        proba(e+': octet strain dupa superblob',A,flip(B,o+y['so']+sg['fin']+9000),'semnatura',[X])
    hb=c.fat(B)[0]; o0=c.fat(B)[1][0]; proba('spatiul dintre antetul fat si prima felie',A,flip(B,hb+100),'intre-felii',[X]); proba('spatiul dintre doua felii',A,flip(B,o0[1]+o0[2]+50),'intre-felii',[X])
    proba('octeti adaugati la sfarsitul fisierului',A,B+b'\1','coada-fisier',[X]); proba('octeti zero adaugati la sfarsit',A,B+b'\0'*16,'coada-fisier',[X])
    proba('alinierea unei felii in antetul fat',A,flip(B,8+19),'antet-fat',[X]); proba('tipul unei felii',A,flip(B,8+7),'antet-fat',[X])
    proba('alt dylib decat cel cerut',A,B,'comenzi',[X],'/usr/lib/hao/altul.dylib'); proba('felie modificata nedeclarata',A,B,'antet+comenzi',[]); proba('original cu el insusi, dylib asteptat',A,A,'antet+comenzi',[X]); proba('original cu el insusi, nimic asteptat',A,A,None,[])
    proba('octet alterat in original (corp)',resemn(flip(A,c.fat(A)[1][0][1]+3000)),B,'corp',[X])
# fisier construit, cu spatiu real intre comenzi si cod (la symptomsd x86_64 dylib-ul ocupa exact tot spatiul)
src=W+'/t.c'; open(src,'w').write('#include <stdio.h>\nint main(void){puts("gg");return 0;}\n')
run=lambda *a: subprocess.run(a,check=True,capture_output=True)
run('/usr/bin/clang','-arch','x86_64','-Wl,-headerpad,0x600',src,'-o',W+'/o'); run('/usr/bin/codesign','-f','-s','-','-i','gg.proba',W+'/o'); O=open(W+'/o','rb').read()
def adauga(m):
    z=c.macho(m); d=struct.pack('<6I',0xc,56,24,2,0x10000,0x10000)+N.encode(); d+=b'\0'*(56-len(d)); m=bytearray(m)
    m[z['cend']:z['cend']+56]=d; struct.pack_into('<II',m,16,len(z['L'])+1,z['cend']-32+56); return bytes(m)
def semneaza(m): open(W+'/g','wb').write(m); os.chmod(W+'/g',0o755); run('/usr/bin/codesign','-f','-s','-','-i','gg.proba',W+'/g'); return open(W+'/g','rb').read()
G=semneaza(adauga(O)); y=c.macho(G); print('construit: comenzi pana la %d, cod de la %d, spatiu %d octeti'%(y['cend'],y['prim'],y['prim']-y['cend']))
baza=(O,G); proba('construit, corect',O,G,None,['thin'])
for n,i in (('primul octet',y['cend']),('mijloc',(y['cend']+min(y['prim'],4096))//2),('ultimul octet',y['prim']-1)): proba('construit: spatiul comenzi-cod, '+n+' (%d)'%i,O,semneaza(flip(G,i)),'spatiu',['thin'])
z=c.macho(O); proba('construit: originalul avea date unde intra comanda',semneaza(flip(O,z['cend']+30)),G,'spatiu',['thin'])
def doua(m): return adauga(m)
proba('construit: doua dylib-uri adaugate',O,semneaza(doua(G)),'antet+comenzi',['thin'])
print('GG_COMPARA_FELII_PROBE='+('FAIL (%d)'%rau if rau else 'PASS')); sys.exit(bool(rau))

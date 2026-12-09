#!/usr/bin/env python3
# GG-R49 recalificare STATICĂ (iMac, doar citire) a unităților if/ candidate pe baza R3/R6C (libhao e0422273+GG).
# Verifică: (1) parserul e0422273 (ifchk) acceptă fiecare unitate; (2) închiderea thunk: orice înregistrare THUNK fără
# echivalent SIG are cheia într-un .thunks din același set (altfel abort „required generated thunk pair not loaded”,
# cauza dovedită în R47 a familiei boot-loop ISS-021); (3) umbrirea definițiilor active 26B131-4 (if/ are prioritate).
import struct,sys,os,re,base64,subprocess
R32,UDIR,DEFS,LIST,IFCHK=sys.argv[1:6]
INST="0ce597f8a4db3f90a7248147a168bd48 3825ddec72013b968fe9ab77c58742cf 49108603ba403392aba48e7815296603 54f671eeb22d3f02930c2cc027116e14 710e7a8a45ae3a1ead5fbaac223c3dee a56d71461c963bb99fe47fa8b6a66c69 e6ffda98360b399e801cfb42cba208d6 e87ba82e89d6375fa93b64bde904a68d".split()
def keys_of(p): return set(m.decode() for m in re.findall(rb'_hao_gh_([A-Za-z0-9_]+)',open(p,'rb').read()))
def parse(b):
    mg,ver,hs,uu,nr,rs,so,ss,fs,ph=struct.unpack('<8sII16sIIIIQQ',b[:64]); st=b[so:so+ss]
    s=lambda o: st[o:st.index(b'\0',o)].decode('latin1'); recs={}
    for k in range(nr):
        name,enc,why,th,am,c,kind,fl,rm,rsv=struct.unpack('<IIIIHBBBBH',b[64+24*k:88+24*k])
        recs[s(name)]=(c,chr(kind) if kind else '-',bool(fl&2),bool(fl&4),s(enc) if enc else '',s(th) if th else '')
    return uu.hex(),recs
lib={}
for l in open(LIST):
    f=l.rstrip('\n').split('\t')
    if len(f)==3: lib[f[1]]=f[2]
X88=[f[1] for f in (l.rstrip('\n').split('\t') for l in open(LIST)) if len(f)==3 and f[0].startswith('NECESAR')]
U6=sorted(os.listdir(UDIR))
TK={t:keys_of(f'{R32}/if/{t}') for t in ('swift.thunks','thunks.thunks','optional-data-nil.thunks')}
SETS={'U (MenuBarAgent, 6)':(U6,['swift.thunks']),
      'X97 (88, doar swift.thunks instalat)':(X88,['swift.thunks']),
      'X97D (88 + thunks.thunks + optional-data-nil.thunks)':(X88,['swift.thunks','thunks.thunks','optional-data-nil.thunks']),
      'U+X97D':(sorted(set(U6)|set(X88)),['swift.thunks','thunks.thunks','optional-data-nil.thunks'])}
defs={}
t=open(DEFS,'rb').read().decode('ascii','replace')
for l in t.splitlines():
    if l.startswith('ifunit '):
        _,u,b64=l.split(); defs[u]=parse(base64.b64decode(b64))[1]
print('definiții active: %s, unități în definiții: %s'%(os.path.basename(DEFS),' '.join(sorted(defs))))
src=lambda u: (f'{UDIR}/{u}' if u in U6 else f'{R32}/if/{u}')
for name,(units,th) in SETS.items():
    print('\n== set %s: %d unități, thunk-uri %s'%(name,len(units),'+'.join(th)))
    r=subprocess.run([IFCHK]+[src(u) for u in units],capture_output=True,text=True).stdout.splitlines()
    rej=[x for x in r if not x.startswith('OK')]
    print('  (1) parser e0422273: %d OK, %d respinse'%(len(r)-len(rej),len(rej))); [print('     ',x) for x in rej[:5]]
    have=set().union(*(TK[x] for x in th)); miss=[]
    for u in units:
        if u in INST: continue
        _,rc=parse(open(src(u),'rb').read())
        for n,(c,k,sig,thk,enc,key) in rc.items():
            if thk and not sig and c!=3 and key not in have:
                miss.append((u,n,key,[f for f,ks in TK.items() if key in ks]))
    print('  (2) închidere thunk: %d chei lipsă'%len(miss))
    for u,n,key,w in miss[:8]: print('      %s %s: %s… cheia %s în %s'%(u[:8],lib.get(u,'?').split('/')[-1],n[:70],key,','.join(w) or 'NICĂIERI'))
    sh=0
    for u in units:
        if u in defs:
            _,rc=parse(open(src(u),'rb').read())
            for n,d in defs[u].items():
                x=rc.get(n); same=(x==d)
                if not same: sh+=1
                print('  (3) umbrire %s %s %s: %s'%(u[:8],lib.get(u,'?').split('/')[-1],n[:60],'IDENTIC' if same else 'DIFERIT defs=%s unit=%s'%(d,x)))
    if not any(u in defs for u in units): print('  (3) umbrire: nicio unitate din set nu are rând în definiții')
    print('  VERDICT static: %s'%('PASS' if not rej and not miss and sh==0 else ('PASS cu diferențe de umbrire de confirmat la rulare (%d)'%sh if not rej and not miss else 'FAIL')))

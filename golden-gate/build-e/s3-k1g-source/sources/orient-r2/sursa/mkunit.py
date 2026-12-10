import struct,sys
M=(1<<64)-1
def h64(b,seed=0):
    n=len(b); h=(seed ^ (0x9E3779B97F4A7C15*(n+1)))&M; i=0
    while n>=8:
        w=struct.unpack_from('<Q',b,i)[0]; h=((h^w)*0xff51afd7ed558ccd)&M; h^=h>>29; i+=8; n-=8
    w=int.from_bytes(b[i:i+n]+b'\0'*(8-n),'little')
    h=((h^w^((n<<56)&M))*0xc4ceb9fe1a85ec53)&M
    return h^(h>>32)
def parse(b):
    nrec,rs,so,ss=struct.unpack_from('<IIII',b,32); st=b[so:so+ss]
    s=lambda o: st[o:st.index(b'\0',o)].decode()
    recs=[]
    for k in range(nrec):
        n,e,w,t,am,cls,kind,fl,rm,rsv=struct.unpack_from('<IIIIHBBBBH',b,64+k*24)
        assert not(e or w or t or am or fl or rm or rsv)
        recs.append((s(n),cls,chr(kind)))
    return b[16:32],recs
def build(uuid,recs):
    recs=sorted(recs,key=lambda r:r[0].encode())
    st=b'\0'; offs=[]
    for n,_,_ in recs: offs.append(len(st)); st+=n.encode()+b'\0'
    body=b''.join(struct.pack('<IIIIHBBBBH',o,0,0,0,0,c,ord(k),0,0,0) for o,(n,c,k) in zip(offs,recs))+st
    so=64+24*len(recs); fs=so+len(st)
    hdr=b'HAOIF01\0'+struct.pack('<II',2,64)+uuid+struct.pack('<IIII',len(recs),24,so,len(st))+struct.pack('<QQ',fs,h64(body))
    return hdr+body
if __name__=='__main__':
    old=open(sys.argv[1],'rb').read(); uuid,recs=parse(old)
    assert build(uuid,recs)==old, "builder nu reproduce unitatea existentă"
    print("reproducere unitate existentă: OK", len(recs))
    have={r[0] for r in recs}
    add=[l.split() for l in open(sys.argv[2]) if l.strip() and not l.startswith('#')]
    for n,k in add:
        if n in have: print("deja:",n); continue
        recs.append((n,2,k))
    out=build(uuid,recs); open(sys.argv[3],'wb').write(out)
    print("candidat:",len(recs),"înregistrări,",len(out),"B")

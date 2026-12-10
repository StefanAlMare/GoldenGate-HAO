#!/usr/bin/env python3
# GG-C2-50b: scriitor minimal de metallib (format MTLB 2.x, cum îl scrie `metallib` Xcode 26) pentru bitcode AIR deja compilat.
# Necesar fiindcă unealta de pe iMac (AIR 2.8) refuză bitcode-ul AIR 2.9 din Golden 27. Validat prin reconstrucție octet-cu-octet.
import struct, hashlib, sys
def parse(b):
    assert b[:4]==b'MTLB'; fl,fs,pm,ps,pv,pvs,bc,bcs=struct.unpack_from('<QQQQQQQQ',b,0x18)[:8] if False else (None,)*8
    hdr=b[:0x18]; (size,)=struct.unpack_from('<Q',b,0x10)
    lo,ls,po,pz,qo,qz,bo,bz=struct.unpack_from('<8Q',b,0x18)
    (n,)=struct.unpack_from('<I',b,lo); p=lo+4; funcs=[]
    for _ in range(n):
        (esz,)=struct.unpack_from('<I',b,p); q=p+4; f={}
        while True:
            t=b[q:q+4]; q+=4
            if t==b'ENDT': break
            (l,)=struct.unpack_from('<H',b,q); q+=2; f[t]=b[q:q+l]; q+=l
        funcs.append(f); p+=esz
    out=[]
    for f in funcs:
        name=f[b'NAME'][:-1].decode(); typ=f[b'TYPE'][0]; (msz,)=struct.unpack('<Q',f[b'MDSZ']); o=struct.unpack('<3Q',f[b'OFFT'])
        out.append(dict(name=name,type=typ,bitcode=b[bo+o[2]:bo+o[2]+msz],vers=f[b'VERS'],hash=f[b'HASH']))
    return hdr,out
def build(hdr,funcs):
    # funcs: dict(name,type,bitcode,vers(8 bytes))
    ents=[]; bco=0
    for i,f in enumerate(funcs):
        body=b''
        for tag,val in ((b'NAME',f['name'].encode()+b'\0'),(b'TYPE',bytes([f['type']])),(b'HASH',hashlib.sha256(f['bitcode']).digest()),
                        (b'MDSZ',struct.pack('<Q',len(f['bitcode']))),(b'OFFT',struct.pack('<3Q',8*i,8*i,bco)),(b'VERS',f['vers'])):
            body+=tag+struct.pack('<H',len(val))+val
        body+=b'ENDT'; ents.append(struct.pack('<I',len(body)+4)+body); bco+=len(f['bitcode'])
    flist=struct.pack('<I',len(funcs))+b''.join(ents)+b'ENDT'
    pub=b''.join(struct.pack('<I',4)+b'ENDT' for _ in funcs); prv=pub
    bc=b''.join(f['bitcode'] for f in funcs)
    lo=0x58; po=lo+len(flist); qo=po+len(pub); bo=qo+len(prv); size=bo+len(bc)
    return hdr[:0x10]+struct.pack('<Q',size)+struct.pack('<8Q',lo,len(flist)-8,po,len(pub),qo,len(prv),bo,len(bc))+flist+pub+prv+bc
if __name__=='__main__':
    if sys.argv[1]=='test':
        b=open(sys.argv[2],'rb').read(); h,fs=parse(b); r=build(h,fs); print('round-trip identic' if r==b else 'DIFERIT', len(b), len(r), [(f['name'],len(f['bitcode']),f['vers'].hex(), f['hash']==hashlib.sha256(f['bitcode']).digest()) for f in fs])
    else:  # build <template.metallib> <out> <airMaj> <airMin> <langMaj> <langMin> name:type:file ...
        h,_=parse(open(sys.argv[2],'rb').read()); vers=struct.pack('<4H',*map(int,sys.argv[4:8]))
        fs=[dict(name=a.split(':')[0],type=int(a.split(':')[1]),bitcode=open(a.split(':',2)[2],'rb').read(),vers=vers) for a in sys.argv[8:]]
        open(sys.argv[3],'wb').write(build(h,fs)); print('scris',sys.argv[3])

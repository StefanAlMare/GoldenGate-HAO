import struct,sys,glob
base=sys.argv[1]; va=int(sys.argv[2],16); n=int(sys.argv[3])
for f in sorted(glob.glob(base+'*')):
    if f.endswith(('.map','.atlas')): continue
    b=open(f,'rb'); h=b.read(0x200)
    if not h.startswith(b'dyld_v1'): continue
    mo,mc=struct.unpack_from('<II',h,0x10)
    b.seek(mo); m=b.read(32*mc)
    for i in range(mc):
        a,s,o,_,_=struct.unpack_from('<QQQII',m,32*i)
        if a<=va<a+s:
            b.seek(o+va-a); sys.stdout.buffer.write(b.read(n)); print(f,hex(o+va-a),file=sys.stderr); sys.exit(0)
sys.exit('nu')

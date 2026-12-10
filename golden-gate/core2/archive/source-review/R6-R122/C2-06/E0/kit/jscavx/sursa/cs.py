import struct,sys
f=open(sys.argv[1],'rb'); h=f.read(0x200); cso,css=struct.unpack_from('<QQ',h,0x28); print('cs',hex(cso),css)
f.seek(cso); sb=f.read(css); mag,ln,cnt=struct.unpack_from('>III',sb,0); print(hex(mag),ln,cnt)
for i in range(cnt):
  t,o=struct.unpack_from('>II',sb,12+8*i); m,l=struct.unpack_from('>II',sb,o)
  if m==0xfade0c02:
    ver,flags,hoff,idoff,nspec,ncode,climit,hsize,htype,plat,psz=struct.unpack_from('>IIIIIIIBBBB',sb,o+8)
    print('CD type',t,'ver',hex(ver),'flags',hex(flags),'hoff',hoff,'ncode',ncode,'codelimit',hex(climit),'hsize',hsize,'htype',htype,'page',1<<psz, 'id',sb[o+idoff:o+idoff+60].split(b'\0')[0])
  else: print('blob',hex(m),t,l)
